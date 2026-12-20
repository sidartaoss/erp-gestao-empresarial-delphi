unit uGerarNFe;

interface

uses ACBrNFe;

procedure MontarNota(Componente: TACBrNFe; Empresa, Cliente, Pedido, Serie,
  Numero: Integer; const UF: string; Total: Currency);

implementation

uses System.SysUtils, System.Math, Data.DB, FireDAC.Comp.Client, FireDAC.Stan.Param,
  ACBrNFeNotasFiscais, ACBrNFe.Classes, ACBrDFeUtil, ACBrDFe.Conversao,
  ACBrNFe.Conversao, pcnConversao, pcnConversaoNFe, uDMConexao, uDocumentos;

procedure MontarNota(Componente: TACBrNFe; Empresa, Cliente, Pedido, Serie,
  Numero: Integer; const UF: string; Total: Currency);
var
  Q: TFDQuery;
  Nota: NotaFiscal;
  Soma, Base, SomaICMS, Valor, Tributo: Currency;
  Seq: Integer;

  function Campo(const Nome: string): string;
  begin
    Result := Trim(Q.FieldByName(Nome).AsString);
  end;

  procedure Pessoa(ID: Integer; const Tipo: string);
  var
    Doc, NomeCampo: string;
  begin
    Q.Close;
    Q.SQL.Text := 'select p.NOME_RAZAO,p.CPF_CNPJ,p.IE,e.CEP,e.LOGRADOURO,'+
      'e.NUMERO,e.COMPLEMENTO,e.BAIRRO,m.UF,m.NOME,m.COD_IBGE from PESSOAS p '+
      'join ENDERECOS e on e.ID_PESSOA=p.ID and e.PRINCIPAL=1 '+
      'join MUNICIPIOS m on m.ID=e.ID_MUNICIPIO where p.ID=:id and p.TIPO=:tipo and p.ATIVO=''S''';
    Q.ParamByName('id').AsInteger := ID;
    Q.ParamByName('tipo').AsString := Tipo;
    Q.Open;
    if Q.IsEmpty then
      raise Exception.CreateFmt('Confira cadastro ativo e endereço principal da pessoa %d.',[ID]);
    for NomeCampo in TArray<string>.Create('CEP','LOGRADOURO','NUMERO','BAIRRO','NOME','COD_IBGE') do
      if Campo(NomeCampo)='' then
        raise Exception.CreateFmt('Preencha %s no endereço da pessoa %d.',[NomeCampo,ID]);
    if (Length(Campo('CEP'))<>8) or not SoDigitos(Campo('CEP')) or
       (Length(Campo('COD_IBGE'))<>7) or not SoDigitos(Campo('COD_IBGE')) or
       (Copy(Campo('COD_IBGE'),1,2)<>IntToStr(UFtoCUF(UF))) then
      raise Exception.CreateFmt('Confira CEP e código IBGE da pessoa %d.',[ID]);
    if Campo('UF')<>UF then
      raise Exception.Create('A UF configurada, do emitente e do cliente devem coincidir.');
    Doc := NormalizarDocumento(Campo('CPF_CNPJ'));
    if not DocumentoValido(Doc,Tipo='E') then
      raise Exception.CreateFmt('Confira CPF/CNPJ da pessoa %d.',[ID]);
    if Tipo='E' then
    begin
      if Campo('IE')='' then raise Exception.Create('Informe a IE do emitente.');
      Nota.NFe.Ide.cMunFG := StrToInt(Campo('COD_IBGE'));
      Nota.NFe.Emit.CNPJCPF := Doc;
      Nota.NFe.Emit.xNome := Campo('NOME_RAZAO');
      Nota.NFe.Emit.IE := Campo('IE');
      Nota.NFe.Emit.CRT := crtRegimeNormal;
    end
    else
    begin
      if Campo('IE')<>'' then raise Exception.Create('Perfil de teste apenas para cliente sem IE.');
      Nota.NFe.Dest.CNPJCPF := Doc;
      Nota.NFe.Dest.xNome := 'NF-E EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL';
      Nota.NFe.Dest.indIEDest := inNaoContribuinte;
    end;
    if Tipo='E' then
      with Nota.NFe.Emit.EnderEmit do
      begin
        xLgr := Campo('LOGRADOURO');
        nro := Campo('NUMERO');
        xCpl := Campo('COMPLEMENTO');
        xBairro := Campo('BAIRRO');
        CEP := StrToInt(Campo('CEP'));
        cMun := StrToInt(Campo('COD_IBGE'));
        xMun := Campo('NOME');
        UF := Campo('UF');
        cPais := 1058;
        xPais := 'BRASIL';
      end
    else
      with Nota.NFe.Dest.EnderDest do
      begin
        xLgr := Campo('LOGRADOURO');
        nro := Campo('NUMERO');
        xCpl := Campo('COMPLEMENTO');
        xBairro := Campo('BAIRRO');
        CEP := StrToInt(Campo('CEP'));
        cMun := StrToInt(Campo('COD_IBGE'));
        xMun := Campo('NOME');
        UF := Campo('UF');
        cPais := 1058;
        xPais := 'BRASIL';
      end;
  end;

begin
  Nota := Componente.NotasFiscais.Add;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := DataModule2.FDConnection1;
    Nota.NFe.Ide.serie := Serie;
    Nota.NFe.Ide.cUF := UFtoCUF(UF);
    with Nota.NFe.Ide do
    begin
      modelo := 55;
      nNF := Numero;
      cNF := GerarCodigoDFe(nNF);
      natOp := 'VENDA DE MERCADORIA';
      dEmi := Now;
      tpNF := tnSaida;
      tpEmis := teNormal;
      tpAmb := taHomologacao;
      tpImp := tiRetrato;
      finNFe := fnNormal;
      indFinal := cfConsumidorFinal;
      indPres := pcPresencial;
      verProc := 'ERP 2.0.0';
    end;
    Pessoa(Empresa,'E');
    Pessoa(Cliente,'C');
    Q.Close;
    Q.SQL.Text := 'select i.*,a.CODIGO,a.DESCRICAO,a.GTIN,a.NCM,a.CEST,a.ORIGEM,a.ATIVO,'+
      'u.SIGLA,r.CFOP,r.CST,r.ALIQUOTA from PEDIDOS_VENDA_ITENS i '+
      'join PRODUTOS a on a.ID=i.PRODUTO_ID join UNIDADES u on u.ID=a.UNIDADE_ID '+
      'left join VW_PRODUTO_TRIBUTACAO r on r.PRODUTO_ID=a.ID and r.REGIME=''NORMAL'' '+
      'and r.OPERACAO=''VENDA'' and r.UF_ORIGEM=:uf and r.UF_DESTINO=r.UF_ORIGEM '+
      'and r.INICIO<=current_date and (r.FIM is null or r.FIM>=current_date) '+
      'where i.PEDIDO_ID=:id order by i.SEQUENCIA';
    Q.ParamByName('uf').AsString := UF;
    Q.ParamByName('id').AsInteger := Pedido;
    Q.Open;
    Soma := 0;
    SomaICMS := 0;
    Seq := 0;
    while not Q.Eof do
    begin
      if (Campo('ATIVO')<>'1') or (Campo('CST')<>'00') or
         (Campo('CFOP')<>'5102') or (Campo('ORIGEM')<>'0') then
        raise Exception.Create('Confira produto ativo, nacional e regra vigente NORMAL 5102/CST 00 para '+Campo('CODIGO'));
      Inc(Seq);
      Valor := Q.FieldByName('TOTAL_ITEM').AsCurrency;
      Base := Q.FieldByName('ALIQUOTA').AsCurrency;
      Tributo := SimpleRoundTo(Valor*Base/100,-2);
      Soma := Soma + Valor;
      SomaICMS := SomaICMS + Tributo;
      with Nota.NFe.Det.New do
      begin
        Prod.nItem := Seq;
        Prod.cProd := Campo('CODIGO');
        Prod.xProd := Campo('DESCRICAO');
        Prod.cEAN := Campo('GTIN');
        if Prod.cEAN='' then Prod.cEAN := 'SEM GTIN';
        Prod.cEANTrib := Prod.cEAN;
        Prod.NCM := Campo('NCM');
        Prod.CEST := Campo('CEST');
        Prod.CFOP := Campo('CFOP');
        Prod.uCom := Campo('SIGLA');
        Prod.uTrib := Prod.uCom;
        Prod.qCom := Q.FieldByName('QUANTIDADE').AsCurrency;
        Prod.qTrib := Prod.qCom;
        Prod.vUnCom := Q.FieldByName('PRECO_UNITARIO').AsCurrency;
        Prod.vUnTrib := Prod.vUnCom;
        Prod.vProd := Valor;
        with Imposto.ICMS do
        begin
          orig := oeNacional;
          CST := cst00;
          modBC := dbiValorOperacao;
          vBC := Valor;
          pICMS := Base;
          vICMS := Tributo;
        end;
        Imposto.PIS.CST := pis99;
        Imposto.COFINS.CST := cof99;
      end;
      Q.Next;
    end;
    if (Soma<=0) or (Soma<>Total) then raise Exception.Create('Confira itens e valor do pedido.');
    with Nota.NFe.Total.ICMSTot do
    begin
      vBC := Soma;
      vICMS := SomaICMS;
      vProd := Soma;
      vNF := Soma;
    end;
    Nota.NFe.Transp.modFrete := mfSemFrete;
    with Nota.NFe.pag.New do
    begin
      indPag := ipVista;
      tPag := fpDinheiro;
      vPag := Soma;
    end;

  finally
    Q.Free;
  end;
end;

end.
