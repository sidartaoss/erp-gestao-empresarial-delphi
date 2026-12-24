unit uFiscal;

interface

uses uNFeService, System.Classes, System.SysUtils, Vcl.Forms, Vcl.StdCtrls, Vcl.Controls,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, Data.DB, Vcl.Grids, Vcl.DBGrids,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.ExtCtrls, Vcl.Graphics;

type
  TAcaoCentral = (acGerenciar, acConsultar, acCancelar, acDanfe, acPrevia, acPDFDemo);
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
  public
    Servico: INFeService;
    procedure ExecutarCentral(IDPedido, IDEmpresa: Integer; const Chave, Estado: string;
      Acao: TAcaoCentral);
  private
    FAtualizando, FDemo, FPDFDemo: Boolean;
    FUF: string;
    FPedido, FEmitente, FNumero, FSerie, FCliente: Integer;
    FTotal: Currency;
    FEstado, FChave, FXML, FProtocolo: string;
    procedure Conferir;
    procedure Registrar(const Estado: string; Codigo: Integer; const Motivo,
      Resposta, XML, Chave, Protocolo: string);
    procedure Operar(Sender: TObject);
  end;

implementation

uses uNotaFiscal, uFiscalRepository, uConfiguracao, System.IOUtils, System.RegularExpressions,
  Vcl.Dialogs, ACBrNFe, ACBrNFeNotasFiscais, ACBrNFeDANFeFPDF,
  ACBrDFeSSL, ACBrDFe.Conversao, ACBrNFe.Conversao, pcnConversao,
  pcnConversaoNFe, uDMConexao, uConfirmacao, uGerarNFe, uPreviaXML, uTesteFiscal;

{$R *.dfm}

// A Central abre outro formulário. Guarde somente a última prévia na sessão.
var
  UltimoPedidoDemo, UltimoEmitenteDemo: Integer;
  UltimoXMLDemo, UltimoConteudoDemo: string;

function XMLDaSessao(const XML: string; Pedido, Emitente: Integer;
  ParaPDF: Boolean): string;
var
  Conteudo: string;
begin
  Result := XML;
  // A chave, código, dígito e instante variam entre duas simulações.
  // Qualquer outra alteração exige a nova prévia.
  Conteudo := TRegEx.Replace(XML, 'Id="NFe[0-9]{44}"', '');
  Conteudo := TRegEx.Replace(Conteudo, '<(cNF|cDV|dhEmi)>[^<]+</\1>', '');
  if ParaPDF and (Pedido = UltimoPedidoDemo) and (Emitente = UltimoEmitenteDemo)
    and (UltimoXMLDemo <> '') and (Conteudo = UltimoConteudoDemo) then
    Exit(UltimoXMLDemo);
  UltimoPedidoDemo := Pedido;
  UltimoEmitenteDemo := Emitente;
  UltimoConteudoDemo := Conteudo;
  UltimoXMLDemo := XML;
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
  Q := EmitentesAtivos(DataModule2.FDConnection1);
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
  ListarNotas(Lista);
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
  Acoes: TAcoesNFe;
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
    Q := PedidoFiscal(DataModule2.FDConnection1, FPedido);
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
        HistoricoNota(Q, FPedido);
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
  Acoes := AcoesNFe(FEstado, Pode, FXML <> '');
  Previa.Enabled := Acoes.Previa;
  Gerar.Enabled := Acoes.Gerar;
  Enviar.Enabled := Acoes.Enviar;
  Consultar.Enabled := Acoes.Consultar;
  Exportar.Enabled := Acoes.Exportar;
  Danfe.Enabled := Acoes.Danfe;
  Cancelar.Enabled := Acoes.Cancelar;
  Conferir;
  if ModoDemo then
  begin
    Gerar.Enabled := False;
    Enviar.Enabled := False;
    Cancelar.Enabled := False;
    Consultar.Enabled := False;
    Status.Enabled := False;
    Danfe.Enabled := False;
    Exportar.Enabled := False;
    Cert.Caption := 'DEMO • Somente prévia e testes locais';
  end;
end;

procedure TfrmFiscal.Navegar(DataSet: TDataSet);
begin
  if Lista.Active and not (csLoading in ComponentState) then Exibir(Self);
end;

procedure TfrmFiscal.Conferir;
var
  FiscalConfig: TConfigFiscal;
  Q: TFDQuery;
  N: TACBrNFe;
  Serial, UFConfig, Caminho: string;
  Pronto: Boolean;
begin
  FiscalConfig := LerFiscal;
  Serial := FiscalConfig.NumeroSerie;
  UFConfig := FiscalConfig.UF;
  Caminho := FiscalConfig.Schemas;
  if FEstado='' then FSerie := FiscalConfig.Serie;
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
    Q := DocumentosNota(DataModule2.FDConnection1, FCliente, FEmitente);
    try
      FUF := Q.Fields[0].AsString;
      FDemo := FDemo or (Q.Fields[1].AsString='11222333000181') or (Q.Fields[2].AsString='52998224725');
    finally
      Q.Free;
    end;
    if Length(FUF)<>2 then raise Exception.Create('Confira o endereço principal do emitente e sua UF.');
    if not uNotaFiscal.TNotaFiscal.SerieValida(FSerie) then raise Exception.Create('Confira a série em [Fiscal].');
    N := TACBrNFe.Create(nil);
    try
      N.Configuracoes.WebServices.Ambiente := taHomologacao;
      MontarNota(N,FEmitente,FCliente,FPedido,FSerie,1,FUF,FTotal);
    finally
      N.Free;
    end;
    Gerar.Enabled := PodeAssinarNFe(Pronto, FDemo, UFConfig, FUF);
    Enviar.Enabled := Enviar.Enabled and Gerar.Enabled;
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
      Enviar.Enabled := False;
    end;
  end;
end;

procedure TfrmFiscal.Registrar(const Estado: string; Codigo: Integer; const Motivo,
  Resposta, XML, Chave, Protocolo: string);
var
  Nota: uNotaFiscal.TNotaFiscal;
begin
  Nota.Pedido := FPedido;
  Nota.Emitente := FEmitente;
  Nota.Serie := FSerie;
  Nota.Numero := FNumero;
  Nota.Estado := FEstado;
  Nota.Chave := FChave;
  Servico.RegistrarNota(Nota, Estado, Codigo, Motivo, Resposta, XML, Chave, Protocolo);
  FEstado := Estado;
end;

procedure TfrmFiscal.Operar(Sender: TObject);
var
  N: TACBrNFe;
  PDF: TACBrNFeDANFeFPDF;
  FiscalConfig: TConfigFiscal;
  Pasta, UF, Serial, Schemas, Justificativa, Texto, Retorno, Novo, Prot, XML, XMLProcessado: string;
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
      if ModoDemo then
        XML := XMLDaSessao(XML, FPedido, FEmitente, FPDFDemo);
      Screen.Cursor := crDefault;
      FiscalConfig := LerFiscal;
      Schemas := FiscalConfig.Schemas;
      if FPDFDemo then
      begin
        Pasta := CriarDANFEDemo(XML,FPedido);
        RegistrarTeste(FPedido,FEmitente,'PDF_DEMO',ExtractFileName(Pasta));
        AbrirPDF(Pasta);
      end
      else AbrirPreviaXML(XML,Schemas,FPedido,FEmitente);
    finally
      N.Free;
    end;
    Exit;
  end;
  if ModoDemo then
    raise Exception.Create('DEMO permite somente a prévia e o histórico local.');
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
  FiscalConfig := LerFiscal;
  UF := FiscalConfig.UF;
  Serial := FiscalConfig.NumeroSerie;
  Schemas := FiscalConfig.Schemas;
  Inicio := FiscalConfig.NumeroInicial;
  if FEstado='' then FSerie := FiscalConfig.Serie;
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
      if not uNotaFiscal.TNotaFiscal.SerieValida(FSerie) or (Inicio<1) then raise Exception.Create('Confira série e numeração inicial.');
      if FEstado='' then
        FNumero := NumeroDisponivel(DataModule2.FDConnection1, FEmitente, FSerie, Inicio);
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
      if not JustificativaValida(Justificativa) then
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
      Novo := EstadoCancelamento(Codigo);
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
      XMLProcessado := '';
      if (Codigo = 100) or (Codigo = 150) then
        XMLProcessado := N.NotasFiscais.Items[0].XMLOriginal;
      Novo := EstadoRetorno(FEstado, Codigo, Texto, Prot, XMLProcessado, Sender = Enviar);
      if RetornoAutorizado(Codigo, Prot, XMLProcessado) then XML := XMLProcessado;
    end;
    if Codigo=0 then raise Exception.Create('Sem retorno individual da SEFAZ.');
    Registrar(Novo,Codigo,Texto,Retorno,XML,FChave,Prot);
    ShowMessage(Format('%s • %d - %s',[Novo,Codigo,Texto]));
  finally
    N.Free;
  end;
end;

procedure TfrmFiscal.ExecutarCentral(IDPedido, IDEmpresa: Integer;
  const Chave, Estado: string; Acao: TAcaoCentral);
var
  Botao: TButton;
begin
  FPedido := IDPedido;
  Recarregar(Self);
  Empresa.ItemIndex := Empresa.Items.IndexOfObject(TObject(NativeInt(IDEmpresa)));
  Exibir(Self);
  if (FPedido <> IDPedido) or (FEmitente <> IDEmpresa) or (FEmitente = 0) then
    raise Exception.Create('Confira o pedido e o emitente ativo em Gerenciar NF-e.');
  if Acao = acGerenciar then
  begin
    ShowModal;
    Exit;
  end;
  if Estado = 'DEMO' then
  begin
    if not FDemo or (FEstado <> '') or not (Acao in [acPrevia, acPDFDemo]) then
      raise Exception.Create('Demonstração indisponível. Atualize a lista.');
  end
  else if FDemo or (FEstado <> Estado) or (FChave <> Chave) or (Chave = '') then
    raise Exception.Create('Nota alterada. Atualize a lista.');
  FPDFDemo := Acao = acPDFDemo;
  case Acao of
    acConsultar: Botao := Consultar;
    acCancelar: Botao := Cancelar;
    acDanfe: Botao := Danfe;
    acPrevia, acPDFDemo: Botao := Previa;
  else
    Exit;
  end;
  if not Botao.Enabled then
    raise Exception.Create('Operação indisponível. Confira os pré-requisitos em Gerenciar NF-e (F8).');
  Executar(Botao);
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
