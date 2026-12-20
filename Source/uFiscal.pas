unit uFiscal;

interface

uses System.Classes, System.SysUtils, Vcl.Forms, Vcl.StdCtrls, Vcl.Controls,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, Data.DB, Vcl.Grids, Vcl.DBGrids,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.ExtCtrls, Vcl.Graphics;

type
  TfrmFiscal = class(TForm)
    aviso: TPanel;
    le: TLabel;
    cert: TLabel;
    empresa: TComboBox;
    atualizar: TButton;
    status: TButton;
    lista: TFDQuery;
    origem: TDataSource;
    pedidos: TDBGrid;
    situacao: TLabel;
    dados: TLabel;
    chaveAcesso: TEdit;
    requisitos: TLabel;
    lh: TLabel;
    detalhes: TMemo;
    btnTestes: TButton;
    previa: TButton;
    gerar: TButton;
    enviar: TButton;
    consultar: TButton;
    exportar: TButton;
    danfe: TButton;
    cancelar: TButton;
    fechar: TButton;
    procedure Navegar(DataSet: TDataSet);
    procedure Recarregar(Sender: TObject);
    procedure Exibir(Sender: TObject);
    procedure Executar(Sender: TObject);
  private
    FAtualizando, FDemo: Boolean;
    FUF: string;
    FPedido, FEmitente, FNumero, FSerie, FCliente: Integer;
    FTotal: Currency;
    FEstado, FChave, FXML, FProtocolo: string;
    procedure Conferir;
    function Consulta(const SQL: string): TFDQuery;
    procedure Registrar(const Estado: string; Codigo: Integer; const Motivo,
      Resposta, XML, Chave, Protocolo: string);
    procedure Operar(Sender: TObject);
  end;

implementation

uses System.IniFiles, System.IOUtils,
  Vcl.Dialogs, ACBrNFe, ACBrNFeNotasFiscais, ACBrNFeDANFeFPDF,
  ACBrDFeSSL, ACBrDFe.Conversao, ACBrNFe.Conversao, pcnConversao,
  pcnConversaoNFe, uDMConexao, uConfirmacao, uGerarNFe, uPreviaXML, uTesteFiscal;

{$R *.dfm}

function TfrmFiscal.Consulta(const SQL: string): TFDQuery;
begin
  Result := TFDQuery.Create(Self);
  try
    Result.Connection := DataModule2.FDConnection1;
    Result.Open(SQL);
  except
    Result.Free;
    raise;
  end;
end;

function Selecionado(C: TComboBox): Integer;
begin
  Result := 0;
  if C.ItemIndex>=0 then Result := Integer(NativeInt(C.Items.Objects[C.ItemIndex]));
end;

procedure TfrmFiscal.Recarregar(Sender: TObject);
var
  Q: TFDQuery;
  ID: Integer;
begin
  ID := Selecionado(Empresa);
  FAtualizando := True;
  try
  Empresa.Clear;
  Lista.Close;
  Q := Consulta('select ID,NOME_RAZAO,CPF_CNPJ from PESSOAS where TIPO=''E'' and ATIVO=''S'' order by 2');
  try
    while not Q.Eof do
    begin
      Empresa.Items.AddObject(Q.Fields[1].AsString+'  |  '+Q.Fields[2].AsString,
        TObject(NativeInt(Q.Fields[0].AsInteger)));
      if Q.Fields[0].AsInteger=ID then Empresa.ItemIndex := Empresa.Items.Count-1;
      Q.Next;
    end;
    if Empresa.Items.Count=1 then Empresa.ItemIndex := 0;
  finally
    Q.Free;
  end;
  Lista.Connection := DataModule2.FDConnection1;
  Lista.Open('select v.ID,v.EMISSAO,v.CLIENTE,v.TOTAL,n.NUMERO,coalesce(n.SITUACAO,''SEM NOTA'') ESTADO '+
    'from VW_PEDIDOS_VENDA v join PEDIDOS_VENDA p on p.ID=v.ID '+
    'left join NFE_HOMOLOGACAO n on n.PEDIDO_ID=v.ID '+
    'where p.SITUACAO=''CONFIRMADO'' or n.PEDIDO_ID is not null order by v.ID desc');
  if Lista.FieldByName('TOTAL') is TNumericField then
    TNumericField(Lista.FieldByName('TOTAL')).DisplayFormat := '#,##0.00';
  if FPedido>0 then Lista.Locate('ID',FPedido,[]);
  finally
    FAtualizando := False;
  end;
  Exibir(Self);
end;

procedure TfrmFiscal.Exibir(Sender: TObject);
var
  Q: TFDQuery;
  Pode: Boolean;
begin
  if FAtualizando or (csDestroying in ComponentState) then Exit;
  Detalhes.Clear;
  FDemo := False;
  FUF := '';
  Dados.Caption := 'Número, série e protocolo disponíveis após a geração e o retorno da SEFAZ';
  ChaveAcesso.Text := 'Chave de acesso ainda não gerada';
  FEstado := '';
  FChave := '';
  FXML := '';
  FProtocolo := '';
  FPedido := 0;
  if Lista.Active and not Lista.IsEmpty then FPedido := Lista.FieldByName('ID').AsInteger;
  btnTestes.Enabled := FPedido>0;
  FEmitente := Selecionado(Empresa);
  Pode := False;
  if FEmitente=0 then Detalhes.Lines.Add('Cadastre ou selecione uma empresa ativa com IE e endereço principal.');
  if FPedido=0 then
    Detalhes.Lines.Add('Confirme um pedido em Comercial > Pedidos de venda (F7).')
  else
  begin
    Q := Consulta('select v.CLIENTE_ID,v.TOTAL,p.SITUACAO COMERCIAL,p.OBSERVACAO,n.* from VW_PEDIDOS_VENDA v '+
      'join PEDIDOS_VENDA p on p.ID=v.ID left join NFE_HOMOLOGACAO n on n.PEDIDO_ID=v.ID where v.ID='+IntToStr(FPedido));
    try
      FDemo := Pos('[DEMO-NFE-001]',Q.FieldByName('OBSERVACAO').AsString)=1;
      FCliente := Q.Fields[0].AsInteger;
      FTotal := Q.Fields[1].AsCurrency;
      FEstado := Q.FieldByName('SITUACAO').AsString;
      Pode := (FEmitente>0) and (Q.Fields[2].AsString='CONFIRMADO');
      if FEstado<>'' then
      begin
        FNumero := Q.FieldByName('NUMERO').AsInteger;
        FSerie := Q.FieldByName('SERIE').AsInteger;
        FChave := Q.FieldByName('CHAVE').AsString;
        FXML := Q.FieldByName('XML_NFE').AsString;
        FProtocolo := Q.FieldByName('PROTOCOLO').AsString;
        if FEmitente<>Q.FieldByName('EMITENTE_ID').AsInteger then
        begin
          Pode := False;
          Detalhes.Lines.Add('Selecione o emitente original desta nota.');
        end;
        Dados.Caption := Format('NF-e %d   |   Série %d   |   Protocolo %s',[FNumero,FSerie,FProtocolo]);
        ChaveAcesso.Text := 'Chave de acesso    '+FChave;
        Q.Close;
        Q.Open('select first 10 MOMENTO,SITUACAO,CSTAT,MOTIVO from NFE_HISTORICO where PEDIDO_ID='+IntToStr(FPedido)+' order by ID desc');
        while not Q.Eof do
        begin
          Detalhes.Lines.Add(Q.Fields[0].AsString+'   '+Q.Fields[1].AsString+'   '+
            Q.Fields[2].AsString+'   '+Q.Fields[3].AsString);
          Q.Next;
        end;
      end;
    finally
      Q.Free;
    end;
  end;
  Situacao.Caption := FEstado;
  Situacao.Font.Color := $00503118;
  if FEstado='' then Situacao.Caption := 'SEM NOTA'
  else if FEstado='AUTORIZADA' then Situacao.Font.Color := clGreen
  else if (FEstado='REJEITADA') or (FEstado='CANCELADA') then Situacao.Font.Color := clMaroon
  else Situacao.Font.Color := $00006DA6;
  if Detalhes.Lines.Count=0 then Detalhes.Lines.Add('Nenhuma transmissão registrada para este pedido.');
  Previa.Enabled := Pode and ((FEstado='') or (FEstado='REJEITADA'));
  Gerar.Enabled := Pode and ((FEstado='') or (FEstado='REJEITADA') or (FEstado='VALIDADA'));
  Enviar.Enabled := Pode and (FEstado='VALIDADA');
  Consultar.Enabled := Pode and ((FEstado='PENDENTE') or (FEstado='AUTORIZADA') or (FEstado='CANCELANDO'));
  Exportar.Enabled := FXML<>'';
  Danfe.Enabled := FEstado='AUTORIZADA';
  Cancelar.Enabled := Pode and (FEstado='AUTORIZADA');
  Conferir;
end;

procedure TfrmFiscal.Navegar(DataSet: TDataSet);
begin
  if Lista.Active and not (csLoading in ComponentState) then Exibir(Self);
end;

procedure TfrmFiscal.Conferir;
var
  Ini: TMemIniFile;
  Q: TFDQuery;
  N: TACBrNFe;
  Serial, UFConfig, Caminho: string;
  Pronto: Boolean;
begin
  Ini := TMemIniFile.Create(ExpandFileName(ExtractFilePath(ParamStr(0))+
    '..\..\..\config.ini'),TEncoding.UTF8);
  try
    Serial := Trim(Ini.ReadString('Fiscal','NumeroSerie',''));
    UFConfig := UpperCase(Trim(Ini.ReadString('Fiscal','UF','')));
    Caminho := Ini.ReadString('Fiscal','Schemas','C:\ACBr\Exemplos\ACBrDFe\Schemas\NFe');
    if FEstado='' then FSerie := Ini.ReadInteger('Fiscal','Serie',1);
  finally
    Ini.Free;
  end;
  Cert.Font.Color := clMaroon;
  Pronto := False;
  if Serial='' then Cert.Caption := 'Certificado não configurado   |   Prévia local sem assinatura'
  else if (Length(UFConfig)<>2) or (UFtoCUF(UFConfig)<=0) then Cert.Caption := 'Configure a UF em [Fiscal]'
  else if not FileExists(IncludeTrailingPathDelimiter(Caminho)+'leiauteNFe_v4.00.xsd') then
    Cert.Caption := 'Schemas não encontrados. Confira [Fiscal].'
  else
  begin
    Pronto := True;
    Cert.Caption := 'Certificado configurado   |   Validade ainda não verificada';
    Cert.Font.Color := $00503118;
  end;
  Status.Enabled := Pronto;
  Enviar.Enabled := Enviar.Enabled and Pronto;
  Consultar.Enabled := Consultar.Enabled and Pronto;
  Cancelar.Enabled := Cancelar.Enabled and Pronto;
  Requisitos.Font.Color := clMaroon;
  Requisitos.Caption := 'Selecione emitente e pedido confirmado.';
  if not Gerar.Enabled then
  begin
    if FEstado<>'' then Requisitos.Caption := 'Consulte o histórico e a situação da nota selecionada.';
    Exit;
  end;
  try
    Q := Consulta(Format('select m.UF,p.CPF_CNPJ,c.CPF_CNPJ DOC_CLIENTE from PESSOAS p '+
      'join PESSOAS c on c.ID=%d join ENDERECOS e on e.ID_PESSOA=p.ID and e.PRINCIPAL=1 '+
      'join MUNICIPIOS m on m.ID=e.ID_MUNICIPIO where p.ID=%d',[FCliente,FEmitente]));
    try
      FUF := Q.Fields[0].AsString;
      FDemo := FDemo or (Q.Fields[1].AsString='11222333000181') or (Q.Fields[2].AsString='52998224725');
    finally
      Q.Free;
    end;
    if Length(FUF)<>2 then raise Exception.Create('Confira o endereço principal do emitente e sua UF.');
    if (FSerie<1) or (FSerie>889) then raise Exception.Create('Confira a série em [Fiscal].');
    N := TACBrNFe.Create(nil);
    try
      N.Configuracoes.WebServices.Ambiente := taHomologacao;
      MontarNota(N,FEmitente,FCliente,FPedido,FSerie,1,FUF,FTotal);
    finally
      N.Free;
    end;
    Gerar.Enabled := Pronto and not FDemo and (UFConfig=FUF);
    Requisitos.Font.Color := clGreen;
    Requisitos.Caption := 'Cadastros, itens e regra fiscal conferidos. Venda interna em '+FUF+'.';
    if FDemo then Requisitos.Caption := 'Demonstração   |   Dados conferidos. Somente prévia local, sem assinatura ou envio.'
    else if Pronto and (UFConfig<>FUF) then
    begin
      Requisitos.Font.Color := clMaroon;
      Requisitos.Caption := 'A UF do config.ini diverge da empresa. Confira antes de assinar.';
    end;
  except
    on E: Exception do
    begin
      Requisitos.Caption := E.Message;
      Previa.Enabled := False;
      Gerar.Enabled := False;
    end;
  end;
end;

procedure TfrmFiscal.Registrar(const Estado: string; Codigo: Integer; const Motivo,
  Resposta, XML, Chave, Protocolo: string);
var
  C: TFDConnection;
  Q: TFDQuery;
begin
  C := DataModule2.FDConnection1;
  if C.InTransaction then raise Exception.Create('Finalize a operação em andamento.');
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := C;
    C.StartTransaction;
    try
      if (Estado='VALIDADA') or (Estado='PENDENTE') and (FEstado='VALIDADA') then
      begin
        Q.Open('select ID from PEDIDOS_VENDA where SITUACAO=''CONFIRMADO'' and ID='+IntToStr(FPedido)+' with lock');
        if Q.IsEmpty then raise Exception.Create('Pedido não confirmado.');
        Q.Close;
      end;
      if FEstado='' then
        Q.SQL.Text := 'insert into NFE_HOMOLOGACAO (PEDIDO_ID,EMITENTE_ID,SERIE,NUMERO,CHAVE,SITUACAO,XML_NFE,CSTAT,MOTIVO,PROTOCOLO) '+
          'values (:p,:e,:s,:n,:ch,:st,:xml,:cod,:msg,:prot)'
      else
      begin
        Q.SQL.Text := 'update NFE_HOMOLOGACAO set CHAVE=:ch,SITUACAO=:st,XML_NFE=:xml,CSTAT=:cod,MOTIVO=:msg,PROTOCOLO=:prot '+
          'where PEDIDO_ID=:p and EMITENTE_ID=:e and SERIE=:s and NUMERO=:n and SITUACAO=:anterior and CHAVE=:antch';
        Q.ParamByName('anterior').AsString := FEstado;
        Q.ParamByName('antch').AsString := FChave;
      end;
      Q.ParamByName('p').AsInteger := FPedido;
      Q.ParamByName('e').AsInteger := FEmitente;
      Q.ParamByName('s').AsInteger := FSerie;
      Q.ParamByName('n').AsInteger := FNumero;
      Q.ParamByName('ch').AsString := Chave;
      Q.ParamByName('st').AsString := Estado;
      Q.ParamByName('xml').DataType := ftWideMemo;
      Q.ParamByName('xml').Value := XML;
      Q.ParamByName('cod').AsInteger := Codigo;
      Q.ParamByName('msg').AsString := Copy(Motivo,1,500);
      Q.ParamByName('prot').AsString := Protocolo;
      Q.ExecSQL;
      if Q.RowsAffected<>1 then raise Exception.Create('A nota mudou. Atualize a consulta.');
      Q.SQL.Text := 'insert into NFE_HISTORICO (PEDIDO_ID,CHAVE,SITUACAO,CSTAT,MOTIVO,PROTOCOLO,RESPOSTA) '+
        'select PEDIDO_ID,CHAVE,SITUACAO,CSTAT,MOTIVO,PROTOCOLO,:resp from NFE_HOMOLOGACAO where PEDIDO_ID=:pedido';
      Q.ParamByName('resp').DataType := ftWideMemo;
      Q.ParamByName('resp').Value := Resposta;
      Q.ParamByName('pedido').AsInteger := FPedido;
      Q.ExecSQL;
      C.Commit;
    except
      C.Rollback;
      raise;
    end;
    FEstado := Estado;
  finally
    Q.Free;
  end;
end;

procedure TfrmFiscal.Operar(Sender: TObject);
var
  N: TACBrNFe;
  PDF: TACBrNFeDANFeFPDF;
  Ini: TMemIniFile;
  Pasta, UF, Serial, Schemas, Justificativa, Texto, Retorno, Novo, Prot, XML: string;
  Q: TFDQuery;
  Codigo, Inicio: Integer;
begin
  if Sender=btnTestes then
  begin
    Screen.Cursor := crDefault;
    HistoricoLocal(Self,FPedido);
    Exit;
  end;
  if Sender=Previa then
  begin
    if not Previa.Enabled then Exit;
    N := TACBrNFe.Create(nil);
    try
      N.Configuracoes.WebServices.Ambiente := taHomologacao;
      N.Configuracoes.WebServices.UF := FUF;
      N.Configuracoes.Geral.ModeloDF := moNFe;
      N.Configuracoes.Geral.VersaoDF := ve400;
      N.Configuracoes.Geral.IdentarXML := True;
      N.Configuracoes.Geral.Salvar := False;
      N.Configuracoes.Arquivos.Salvar := False;
      MontarNota(N,FEmitente,FCliente,FPedido,FSerie,1,FUF,FTotal);
      N.NotasFiscais.Items[0].NFe.InfAdic.infCpl := 'PREVIA LOCAL SEM ASSINATURA E SEM VALOR FISCAL';
      XML := N.NotasFiscais.Items[0].GerarXML;
      if Trim(XML)='' then raise Exception.Create('Não foi possível gerar a prévia.');
      Screen.Cursor := crDefault;
      Ini := TMemIniFile.Create(ExpandFileName(ExtractFilePath(ParamStr(0))+
        '..\..\..\config.ini'),TEncoding.UTF8);
      try
        Schemas := Ini.ReadString('Fiscal','Schemas','C:\ACBr\Exemplos\ACBrDFe\Schemas\NFe');
      finally
        Ini.Free;
      end;
      AbrirPreviaXML(XML,Schemas,FPedido,FEmitente);
    finally
      N.Free;
    end;
    Exit;
  end;
  if FDemo and ((Sender=Gerar) or (Sender=Enviar)) then
    raise Exception.Create('Dados de demonstração permitidos apenas na prévia.');
  Pasta := IncludeTrailingPathDelimiter(GetEnvironmentVariable('LOCALAPPDATA'))+
    'ERPFinanceiro\Homologacao\';
  if not ForceDirectories(Pasta) then raise Exception.Create('Confira a pasta de saída.');
  if Sender=Exportar then
  begin
    TFile.WriteAllText(Pasta+FChave+'.xml',FXML,TEncoding.UTF8);
    ShowMessage('XML salvo em '+Pasta+FChave+'.xml');
    Exit;
  end;
  Ini := TMemIniFile.Create(ExpandFileName(ExtractFilePath(ParamStr(0))+
    '..\..\..\config.ini'),TEncoding.UTF8);
  try
    UF := UpperCase(Trim(Ini.ReadString('Fiscal','UF','')));
    Serial := Trim(Ini.ReadString('Fiscal','NumeroSerie',''));
    Schemas := Ini.ReadString('Fiscal','Schemas','C:\ACBr\Exemplos\ACBrDFe\Schemas\NFe');
    Inicio := Ini.ReadInteger('Fiscal','NumeroInicial',1);
    if FEstado='' then FSerie := Ini.ReadInteger('Fiscal','Serie',1);
  finally
    Ini.Free;
  end;
  if (Length(UF)<>2) or (UFtoCUF(UF)<=0) or ((Serial='') and (Sender<>Danfe)) then
    raise Exception.Create('Configure UF e NumeroSerie do certificado Windows na seção [Fiscal] do config.ini.');
  if not FileExists(IncludeTrailingPathDelimiter(Schemas)+'leiauteNFe_v4.00.xsd') then
    raise Exception.Create('Confira o caminho Schemas no config.ini.');
  N := TACBrNFe.Create(nil);
  try
    PDF := TACBrNFeDANFeFPDF.Create(N);
    PDF.PathPDF := Pasta;
    N.DANFE := PDF;
    N.Configuracoes.Geral.SSLLib := libWinCrypt;
    N.Configuracoes.Geral.Salvar := False;
    N.Configuracoes.Arquivos.SalvarEvento := False;
    N.Configuracoes.Geral.ModeloDF := moNFe;
    N.Configuracoes.Geral.VersaoDF := ve400;
    N.Configuracoes.Certificados.NumeroSerie := Serial;
    N.Configuracoes.Arquivos.PathSchemas := Schemas;
    N.Configuracoes.Arquivos.PathSalvar := Pasta;
    N.Configuracoes.Arquivos.Salvar := False;
    N.Configuracoes.WebServices.UF := UF;
    N.Configuracoes.WebServices.Ambiente := taHomologacao;
    if Sender=Status then
    begin
      N.WebServices.StatusServico.Executar;
      with N.WebServices.StatusServico do
        ShowMessage(Format('SEFAZ %s • Homologação • %d - %s',[UF,cStat,xMotivo]));
      Exit;
    end;
    if Sender=Gerar then
    begin
      if (FSerie<1) or (FSerie>889) or (Inicio<1) then raise Exception.Create('Confira série e numeração inicial.');
      if FEstado='' then
      begin
        Q := Consulta(Format('select coalesce(max(NUMERO),0)+1 from NFE_HOMOLOGACAO where EMITENTE_ID=%d and SERIE=%d',[FEmitente,FSerie]));
        try
          FNumero := Q.Fields[0].AsInteger;
          if FNumero<Inicio then FNumero := Inicio;
        finally
          Q.Free;
        end;
      end;
      if FNumero>999999999 then raise Exception.Create('Número fora da faixa.');
      MontarNota(N,FEmitente,FCliente,FPedido,FSerie,FNumero,UF,FTotal);
      N.NotasFiscais.GerarNFe;
      N.NotasFiscais.Assinar;
      N.NotasFiscais.Validar;
      with N.NotasFiscais.Items[0] do
        Registrar('VALIDADA',0,'XML assinado e validado localmente.','',XMLAssinado,NumID,'');
      Exit;
    end;
    if not N.NotasFiscais.LoadFromString(FXML) then raise Exception.Create('Falha ao ler a NF-e.');
    if N.NotasFiscais.Count<>1 then raise Exception.Create('XML inválido.');
    with N.NotasFiscais.Items[0] do
      if (NFe.Ide.tpAmb<>taHomologacao) or (NFe.Ide.modelo<>55) or
         (NFe.Ide.cUF<>UFtoCUF(UF)) or (NumID<>FChave) then
        raise Exception.Create('Ambiente, modelo, UF ou chave incompatível com a nota.');
    if Sender=Danfe then
    begin
      N.NotasFiscais.ImprimirPDF;
      ShowMessage('DANFE de homologação gerado em '+Pasta);
      Exit;
    end;
    Prot := FProtocolo;
    XML := FXML;
    Codigo := 0;
    Texto := '';
    Retorno := '';
    if Sender=Cancelar then
    begin
      Justificativa := '';
      if not InputQuery('Cancelamento de NF-e','Justificativa (15 a 255 caracteres)',Justificativa) then Exit;
      Justificativa := Trim(Justificativa);
      if (Length(Justificativa)<15) or (Length(Justificativa)>255) then
        raise Exception.Create('Informe de 15 a 255 caracteres.');
      if not ConfirmarAcao('Cancelar NF-e','Enviar cancelamento à SEFAZ de homologação? '+FChave) then Exit;
      Registrar('CANCELANDO',0,Justificativa,'',XML,FChave,Prot);
      try
        N.Cancelamento(Justificativa,FPedido);
      except
        if N.WebServices.EnvEvento.EventoRetorno.retEvento.Count=0 then raise;
      end;
      if N.WebServices.EnvEvento.EventoRetorno.retEvento.Count=0 then
        raise Exception.Create('Evento sem retorno individual. Consulte a NF-e.');
      with N.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento do
      begin
        if chNFe<>FChave then raise Exception.Create('Chave divergente no evento.');
        Codigo := cStat;
        Texto := xMotivo+'  '+nProt;
      end;
      Retorno := N.WebServices.EnvEvento.RetornoWS;
      Novo := 'CANCELANDO';
      if (Codigo=135) or (Codigo=155) then Novo := 'CANCELADA';
    end
    else
    begin
      if Sender=Enviar then
      begin
        if not ConfirmarAcao('Enviar NF-e em homologação',
          Format('Enviar dados do pedido %d à SEFAZ de %s? R$ %.2f. Sem valor fiscal.',[FPedido,UF,FTotal])) then Exit;
        N.NotasFiscais.Validar;
        Registrar('PENDENTE',0,'Envio iniciado. Consulte antes de repetir.','',XML,FChave,Prot);
        try
          N.Enviar(FPedido,False,True);
        except
          if N.WebServices.Enviar.cStat=0 then raise;
        end;
        Codigo := N.WebServices.Enviar.cStat;
        Texto := N.WebServices.Enviar.xMotivo;
        Retorno := N.WebServices.Enviar.RetornoWS;
        with N.NotasFiscais.Items[0].NFe.procNFe do
          if cStat>0 then
          begin
            Codigo := cStat;
            Texto := xMotivo;
            Prot := nProt;
          end;
      end
      else if Sender=Consultar then
      begin
        try
          N.Consultar;
        except
          if N.WebServices.Consulta.cStat=0 then raise;
        end;
        Codigo := N.WebServices.Consulta.cStat;
        Texto := N.WebServices.Consulta.xMotivo;
        Retorno := N.WebServices.Consulta.RetornoWS;
        if (Codigo=100) or (Codigo=150) then Prot := N.WebServices.Consulta.Protocolo;
      end
      else Exit;
      Novo := FEstado;
      case Codigo of
        100,150:
          if (Prot<>'') and (Pos('nfeProc',N.NotasFiscais.Items[0].XMLOriginal)>0) then
          begin
            Novo := 'AUTORIZADA';
            XML := N.NotasFiscais.Items[0].XMLOriginal;
          end;
        101,151: Novo := 'CANCELADA';
        204,539,205,206,217,218,301,302,303: ; // Exigem conciliação.
      else
        if (Sender=Enviar) and (Codigo>=200) and (Codigo<1000) and
          (Pos('REJEI',UpperCase(Texto))>0) then Novo := 'REJEITADA';
      end;
    end;
    if Codigo=0 then raise Exception.Create('Sem retorno individual da SEFAZ.');
    Registrar(Novo,Codigo,Texto,Retorno,XML,FChave,Prot);
    ShowMessage(Format('%s • %d - %s',[Novo,Codigo,Texto]));
  finally
    N.Free;
  end;
end;

procedure TfrmFiscal.Executar(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  try
    try
      Operar(Sender);
    except
      on E: Exception do
      begin
        if (FEstado='PENDENTE') or (FEstado='CANCELANDO') then
          ShowMessage(E.Message+sLineBreak+'Resultado incerto. Consulte a NF-e antes de prosseguir.')
        else ShowMessage(E.Message);
      end;
    end;
    Recarregar(Self);
  finally
    Screen.Cursor := crDefault;
  end;
end;

end.
