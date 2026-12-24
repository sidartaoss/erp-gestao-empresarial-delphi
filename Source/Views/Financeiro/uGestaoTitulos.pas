unit uGestaoTitulos;

interface

uses
  uLancamentoFinanceiroService, uLancamentoFinanceiro, uEstornoFinanceiroService, uFinanceiroService, Winapi.Windows, Winapi.Messages, System.SysUtils, System.UITypes, System.Math, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.StdCtrls, Vcl.Grids,
  Vcl.DBGrids, Vcl.ComCtrls, ACBrBoleto, ACBrBase, ACBrValidador;

type
  TfrmGestaoTitulos = class(TForm)
    edPessoa: TEdit;
    chkOcultar: TCheckBox;
    btnLimpar: TButton;
    lblBloqueio, lblReceber, lblPagar: TLabel;
    lblDocumento: TLabel;
    edDocumento: TEdit;
    lblManual: TLabel;
    btnNovoManual: TButton;
    btnEditarManual: TButton;
    btnCancelarManual: TButton;
    qryLancamentos: TFDQuery;
    dsLancamentos: TDataSource;
    lblOrigem: TLabel;
    lblPedido: TLabel;
    cbOrigem: TComboBox;
    edPedido: TEdit;
    lblOperacao: TLabel;
    cbOperacao: TComboBox;
    lblSituacao: TLabel;
    cbSituacao: TComboBox;
    lblInicio: TLabel;
    dtInicio: TDateTimePicker;
    lblFim: TLabel;
    dtFim: TDateTimePicker;
    btnBuscar: TButton;
    gridTitulos: TDBGrid;
    lblPago: TLabel;
    valorPago: TLabel;
    lblSaldo: TLabel;
    valorSaldo: TLabel;
    lblProgresso: TLabel;
    barraPrincipal: TProgressBar;
    lblOriginal: TLabel;
    valorOriginal: TLabel;
    lblJuros: TLabel;
    valorJuros: TLabel;
    lblTotal: TLabel;
    valorTotal: TLabel;
    btnBaixar: TButton;
    btnValidarBoleto: TButton;
    btnEstorno: TButton;
    btnHistorico: TButton;
    btnFechar: TButton;
    ACBrValidador1: TACBrValidador;
    ACBrBoleto1: TACBrBoleto;
    procedure LimparClick(Sender: TObject);
    procedure GradeMouseMove(Sender: TObject; Shift: TShiftState; X,Y: Integer);
    procedure ManualClick(Sender: TObject);
    procedure EstornoClick(Sender: TObject);
    procedure HistoricoClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure dsLancamentosDataChange(Sender: TObject; Field: TField);
    procedure gridTitulosDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure btnBaixarClick(Sender: TObject);
    procedure btnValidarBoletoClick(Sender: TObject);
  public
    Manuais: TServicoManual;
    SomenteHistorico: Boolean;
    Movimentos: IEstornoFinanceiroService;
    Servico: IFinanceiroService;
  private
    FFormato: TFormatSettings;
    procedure AjustarGrade(Sender: TObject);
    procedure MostrarTotais;
    procedure FiltroSituacao(Sender: TObject);
    procedure AtualizarMovimento(ID: Integer; const Mensagem: string);
    procedure ExibirCampo(Sender: TField; var Text: string; DisplayText: Boolean);
    function ReferenciaTitulo: string;
    function ResumoAtual: TResumoTitulo;
    function Moeda(Valor: Currency): string;
  public
    { Public declarations }
  end;

var
  frmGestaoTitulos: TfrmGestaoTitulos;

implementation

{$R *.dfm}

uses uConfiguracao, uCadastroTitulo, uBaixaFinanceira, uJanelasFinanceiras, uFinanceiroRepository, uDMConexao, uDocumentos;

type
  TGradeConsulta = class(TDBGrid);

procedure TfrmGestaoTitulos.GradeMouseMove(Sender: TObject; Shift: TShiftState; X,Y: Integer);
var
  Celula: TGridCoord;
  Linha, Anterior: Integer;
  S: string;
begin
  S := '';
  with TGradeConsulta(gridTitulos) do
  begin
    Celula := MouseCoord(X,Y);
    Linha := Celula.Y-1;
    if qryLancamentos.Active and (Linha>=0) and (Linha<DataLink.RecordCount) and
      (Celula.X>=0) and (Celula.X<Columns.Count) then
    begin
      Anterior := DataLink.ActiveRecord;
      try
        DataLink.ActiveRecord := Linha;
        if Assigned(Columns[Celula.X].Field) then S := Columns[Celula.X].Field.DisplayText;
      finally
        DataLink.ActiveRecord := Anterior;
      end;
    end;
    if Hint<>S then
    begin
      Application.CancelHint;
      Hint := S;
    end;
  end;
end;

procedure TfrmGestaoTitulos.AjustarGrade(Sender: TObject);
var
  I,W: Integer;
begin
  if (csDestroying in ComponentState) or (gridTitulos.Columns.Count<>11) then Exit;
  W := gridTitulos.ClientWidth-16;
  for I := 0 to gridTitulos.Columns.Count-1 do
    if I<>5 then Dec(W,gridTitulos.Columns[I].Width);
  gridTitulos.Columns[5].Width := Max(MulDiv(166,CurrentPPI,96),W);
end;

procedure TfrmGestaoTitulos.MostrarTotais;
var
  T: TTotaisConsulta;
  procedure Linha(L: TLabel; const Nome,Acao: string; const V: TTotalOperacao);
  begin
    L.Caption := Format('%s  •  %d título(s) sem cancelados     |     Lançado %s     |     %s %s     |     Saldo principal %s',
      [Nome,V.Parcelas,Moeda(V.Original),Acao,Moeda(V.Pago),Moeda(V.Saldo)]);
    L.Hint := L.Caption;
  end;
begin
  T := ConsolidarTitulos(qryLancamentos);
  Linha(lblReceber,'A receber','Recebido',T.Receber);
  Linha(lblPagar,'A pagar','Pago',T.Pagar);
end;

procedure TfrmGestaoTitulos.FiltroSituacao(Sender: TObject);
begin
  chkOcultar.Enabled := cbSituacao.ItemIndex<>6;
  if not chkOcultar.Enabled then chkOcultar.Checked := False;
end;

procedure TfrmGestaoTitulos.LimparClick(Sender: TObject);
begin
  cbOrigem.ItemIndex := 0;
  cbOperacao.ItemIndex := 0;
  cbSituacao.ItemIndex := 0;
  edPedido.Clear;
  edDocumento.Clear;
  edPessoa.Clear;
  chkOcultar.Checked := False;
  dtInicio.Checked := False;
  dtFim.Checked := False;
  btnBuscarClick(nil);
end;

procedure TfrmGestaoTitulos.ManualClick(Sender: TObject);
var
  D: TLancamentoManual;
  ID: Integer;
  Motivo, Ref, Pessoa, Total: string;
begin
  if (Manuais=nil) or SomenteHistorico then Exit;
  D := Default(TLancamentoManual);
  if Sender=btnNovoManual then
  begin
    if cbOperacao.ItemIndex=2 then D.Operacao := 'R' else D.Operacao := 'P';
    D.Plano.Emissao := Date;
    D.Plano.Primeiro := Date;
    D.Plano.Quantidade := 1;
    D.Plano.Intervalo := 30;
  end
  else
  begin
    if not btnEditarManual.Enabled then Exit;
    with qryLancamentos do
    begin
      D.ID := FieldByName('ID').AsInteger;
      D.Pessoa := FieldByName('ID_PESSOA').AsInteger;
      D.Revisao := FieldByName('REVISAO').AsLargeInt;
      D.Operacao := FieldByName('TIPO').AsString;
      D.Documento := FieldByName('DOCUMENTO_BASE').AsString;
      D.Descricao := FieldByName('DESCRICAO').AsString;
      D.Observacao := FieldByName('OBSERVACAO').AsString;
      D.Plano.Emissao := FieldByName('DATA_EMISSAO').AsDateTime;
      D.Plano.Primeiro := FieldByName('PRIMEIRO').AsDateTime;
      D.Plano.Quantidade := FieldByName('QTD_MANUAL').AsInteger;
      D.Plano.Intervalo := FieldByName('INTERVALO_MANUAL').AsInteger;
      D.Plano.Total := FieldByName('TOTAL_GRUPO').AsCurrency;
      Pessoa := FieldByName('PESSOA').AsString;
    end;
  end;
  try
    if Sender=btnCancelarManual then
    begin
      Ref := 'Cancelar lançamento manual   |   '+D.Documento;
      Total := Format('Todas as parcelas (%d)   •   %s',[D.Plano.Quantidade,Moeda(D.Plano.Total)]);
      if not JustificarCancelamento(Self,Ref,Pessoa,Total,Motivo) then Exit;
      if not ConfirmarMovimento(Self,Ref,Pessoa,'Cancelar lançamento',Total,
        'Cancelamento definitivo de todo o grupo',Motivo,True) then Exit;
      Manuais.Cancelar(D,Motivo);
      AtualizarMovimento(D.ID,'Lançamento cancelado. '+D.Documento);
      Exit;
    end;
    ID := CadastrarTitulo(Self,Manuais,D);
    if ID=0 then Exit;
    if D.ID=0 then
    begin
      cbOperacao.ItemIndex := 0;
      cbSituacao.ItemIndex := 0;
      cbOrigem.ItemIndex := 1;
      edDocumento.Clear;
      edPessoa.Clear;
      edPedido.Clear;
      dtInicio.Checked := False;
      dtFim.Checked := False;
    end;
    AtualizarMovimento(ID,'Lançamento manual salvo. Título #'+IntToStr(ID));
  except
    on E: Exception do ShowMessage(E.Message);
  end;
end;

function TfrmGestaoTitulos.ReferenciaTitulo: string;
begin
  with qryLancamentos do
  begin
    Result := FieldByName('NUMERO_DOCUMENTO').AsString;
    if Result='' then Result := 'Título #' + FieldByName('ID').AsString;
    if FieldByName('PEDIDO_ID').IsNull then Result := Result + '    |    Manual'
    else Result := Result + '    |    Pedido ' + FieldByName('PEDIDO_ID').AsString +
      '    •    Parcela ' + FieldByName('PARCELAMENTO').AsString;
  end;
end;

procedure TfrmGestaoTitulos.HistoricoClick(Sender: TObject);
begin
  if not btnHistorico.Enabled then Exit;
  MostrarHistorico(Self,ReferenciaTitulo,qryLancamentos.FieldByName('PESSOA').AsString,
    Movimentos.Historico(qryLancamentos.FieldByName('ID').AsInteger));
end;

procedure TfrmGestaoTitulos.EstornoClick(Sender: TObject);
var
  ID, Baixa: Integer;
  Motivo, Detalhe, Status, Referencia, Pessoa, Valores: string;
begin
  if not btnEstorno.Enabled then Exit;
  with qryLancamentos do
  begin
    ID := FieldByName('ID').AsInteger;
    Baixa := FieldByName('BAIXA_ID').AsInteger;
    Status := Trim(FieldByName('STATUS').AsString);
    Detalhe := 'Saldo principal após estorno '+Moeda(FieldByName('SALDO_RESTAURADO').AsCurrency);
    if FieldByName('BAIXA_ANTERIOR').IsNull then Detalhe := Detalhe+'   •   Em aberto'
    else Detalhe := Detalhe+'   •   Parcial';
    Referencia := ReferenciaTitulo;
    Pessoa := FieldByName('PESSOA').AsString;
    Valores := 'Última baixa #' + IntToStr(Baixa) + '   |   Valor ' + Moeda(FieldByName('ULTIMO_VALOR').AsCurrency) +
      '   |   Juros ' + Moeda(FieldByName('ULTIMO_JUROS').AsCurrency);
  end;
  if not SolicitarMotivo(Self,Referencia,Pessoa,Valores,Motivo) then Exit;

  if (Trim(Motivo)='') or (Length(Trim(Motivo))>250) then
  begin
    ShowMessage('Informe a justificativa com até 250 caracteres.');
    Exit;
  end;
  if not ConfirmarMovimento(Self,Referencia,Pessoa,'Confirmar estorno',Valores,Detalhe,
    'Original '+Moeda(qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency)+
    '   |   Saldo atual '+Moeda(qryLancamentos.FieldByName('SALDO_PRINCIPAL').AsCurrency)+
    sLineBreak+'O estorno desfaz a última baixa e não movimenta o banco.'+
    sLineBreak+'Justificativa: '+Trim(Motivo),True) then Exit;
  try
    Movimentos.Estornar(ID,Baixa,Status,Motivo);
  except
    on E: Exception do
    begin
      AtualizarMovimento(ID,'Estorno não confirmado. '+E.Message);
      Exit;
    end;
  end;
  AtualizarMovimento(ID,Referencia+sLineBreak+'Última baixa estornada. '+Detalhe);
end;

procedure TfrmGestaoTitulos.AtualizarMovimento(ID: Integer; const Mensagem: string);
var
  Aviso: string;
begin
  Aviso := Mensagem;
  try
    qryLancamentos.DisableControls;
    try
      btnBuscarClick(nil);
      if not ReposicionarTitulo(qryLancamentos,ID) then
        Aviso := Aviso+sLineBreak+'O título saiu dos filtros atuais. Consulte a situação Todas para localizá-lo.';
    finally
      qryLancamentos.EnableControls;
    end;
    dsLancamentosDataChange(nil,nil);
  except
    on E: Exception do
    begin
      qryLancamentos.Close;
      Aviso := Aviso+sLineBreak+'Falha ao atualizar a lista. Clique em Buscar. '+E.Message;
    end;
  end;
  ShowMessage(Aviso);
end;

procedure TfrmGestaoTitulos.FormCreate(Sender: TObject);
begin
  FFormato := TFormatSettings.Create('pt-BR');
  TGradeConsulta(gridTitulos).OnMouseMove := GradeMouseMove;
  lblReceber.Font.Style := [fsBold];
  lblReceber.Font.Color := $004F6700;
  lblPagar.Font.Style := [fsBold];
  lblPagar.Font.Color := $00005A8C;
  cbOrigem.ItemIndex := 0;
  cbOperacao.ItemIndex := 0;
  cbSituacao.ItemIndex := 0;
  dtInicio.Date := Date;
  dtFim.Date := Date;
  dtInicio.Checked := False;
  dtFim.Checked := False;
end;

procedure TfrmGestaoTitulos.FormShow(Sender: TObject);
begin
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
  OnResize := AjustarGrade;
  cbSituacao.OnChange := FiltroSituacao;
  AjustarGrade(nil);
  if Movimentos=nil then raise Exception.Create('Serviço de movimentações ausente.');
  btnNovoManual.Visible := Assigned(Manuais);
  btnEditarManual.Visible := Assigned(Manuais);
  btnCancelarManual.Visible := Assigned(Manuais);
  btnBaixar.Visible := not SomenteHistorico;
  btnEstorno.Visible := not SomenteHistorico;
  btnValidarBoleto.Visible := not SomenteHistorico;
  if not qryLancamentos.Active then
    btnBuscarClick(nil);
end;

procedure TfrmGestaoTitulos.btnBuscarClick(Sender: TObject);
begin
  if dtInicio.Checked and dtFim.Checked and (Trunc(dtInicio.Date) > Trunc(dtFim.Date)) then
  begin
    ShowMessage('O vencimento inicial deve ser anterior ou igual ao final.');
    Exit;
  end;
  if (edPedido.Text <> '') and (StrToIntDef(edPedido.Text,0)<=0) then
  begin
    ShowMessage('Informe um número de pedido válido.');
    Exit;
  end;
  FiltroSituacao(nil);
  lblReceber.Caption := '';
  lblPagar.Caption := '';
  ConsultarTitulos(qryLancamentos, cbOperacao.ItemIndex, cbSituacao.ItemIndex,
    dtInicio.Checked, dtFim.Checked, dtInicio.Date, dtFim.Date, cbOrigem.ItemIndex, StrToIntDef(edPedido.Text,0),Trim(edDocumento.Text),Trim(edPessoa.Text),chkOcultar.Checked);
  with qryLancamentos do
  begin
    MostrarTotais;
    FieldByName('TIPO').OnGetText := ExibirCampo;
    FieldByName('STATUS').OnGetText := ExibirCampo;
    FieldByName('DATA_VENCIMENTO').OnGetText := ExibirCampo;
    FieldByName('VALOR_PAGO').OnGetText := ExibirCampo;
    FieldByName('SALDO_PRINCIPAL').OnGetText := ExibirCampo;
    FieldByName('VALOR_ORIGINAL').OnGetText := ExibirCampo;
  end;
  dsLancamentosDataChange(nil, nil);
end;

procedure TfrmGestaoTitulos.ExibirCampo(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
  if not qryLancamentos.Active or qryLancamentos.IsEmpty or Sender.IsNull then Exit;
  Text := Trim(Sender.AsString);
  if Sender.FieldName = 'TIPO' then
  begin
    if Text = 'R' then Text := 'A receber'
    else if Text = 'P' then Text := 'A pagar';
  end
  else if Sender.FieldName = 'STATUS' then
  begin
    Text := SituacaoTitulo(Text,qryLancamentos.FieldByName('DATA_VENCIMENTO').AsDateTime,Date);
  end
  else if Sender.FieldName = 'DATA_VENCIMENTO' then
    Text := FormatDateTime('dd/mm/yyyy', Sender.AsDateTime, FFormato)
  else if (Sender.FieldName='VALOR_ORIGINAL') or (Sender.FieldName='VALOR_PAGO') or
    (Sender.FieldName='SALDO_PRINCIPAL') then
    Text := FormatCurr('#,##0.00', Sender.AsCurrency, FFormato);
end;

procedure TfrmGestaoTitulos.gridTitulosDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
var
  Texto: string;
begin
  if (Column.FieldName <> 'STATUS') or
    not qryLancamentos.Active or qryLancamentos.IsEmpty then Exit;
  Texto := Column.Field.DisplayText;
  if (Texto='Parcial') or (Texto='Vence hoje') then gridTitulos.Canvas.Font.Color := $00005A8C
  else if (Texto='Vencido') or (Texto='Parcial vencido') then gridTitulos.Canvas.Font.Color := clMaroon
  else if Texto = 'Baixado' then gridTitulos.Canvas.Font.Color := clGreen
  else if Texto = 'A vencer' then gridTitulos.Canvas.Font.Color := $00AA5500
  else if Texto='Cancelado' then gridTitulos.Canvas.Font.Color := clGray;
  with gridTitulos.Canvas do
  begin
    if gdSelected in State then Brush.Color := $00FFEBD9;
    FillRect(Rect);
    TextRect(Rect,Rect.Left+2,Rect.Top+1,'● '+Texto);
  end;
  gridTitulos.Canvas.Font.Assign(gridTitulos.Font);
end;

function TfrmGestaoTitulos.Moeda(Valor: Currency): string;
begin
  Result := 'R$ ' + FormatCurr('#,##0.00', Valor, FFormato);
end;

function TfrmGestaoTitulos.ResumoAtual: TResumoTitulo;
begin
  with qryLancamentos do
    Result := ResumirTitulo(FieldByName('STATUS').AsString,FieldByName('TIPO').AsString,
      FieldByName('SALDO_PRINCIPAL').AsCurrency,FieldByName('VALOR_JUROS').AsCurrency,
      FieldByName('VALOR_PAGO').AsCurrency,FieldByName('REFERENCIA').AsDateTime,Date,
      FieldByName('JUROS_PENDENTES').AsCurrency,FieldByName('VERSAO').AsInteger);
end;

procedure TfrmGestaoTitulos.dsLancamentosDataChange(Sender: TObject; Field: TField);
var
  Resumo: TResumoTitulo;
begin
  btnEditarManual.Enabled := False;
  btnCancelarManual.Enabled := False;
  lblManual.Caption := '';
  lblBloqueio.Caption := '';
  lblManual.Hint := '';
  btnEstorno.Enabled := False;
  btnHistorico.Enabled := False;
  btnBaixar.Enabled := False;
  btnValidarBoleto.Enabled := False;
  valorOriginal.Caption := '-';
  valorJuros.Caption := '-';
  valorTotal.Caption := '-';
  valorPago.Caption := '-';
  valorSaldo.Caption := '-';
  barraPrincipal.Position := 0;
  lblProgresso.Caption := 'Principal quitado —';
  if not qryLancamentos.Active then
  begin
    lblReceber.Caption := '';
    lblPagar.Caption := '';
    Exit;
  end;
  if qryLancamentos.IsEmpty then
  begin
    lblManual.Caption := 'Nenhum título encontrado com os filtros selecionados.';
    Exit;
  end;
  with qryLancamentos do
  begin
    btnEditarManual.Enabled := Assigned(Manuais) and not FieldByName('GRUPO_MANUAL').IsNull and
      (FieldByName('BLOQUEIOS').AsInteger=0);
    btnCancelarManual.Enabled := btnEditarManual.Enabled;
    if not FieldByName('PEDIDO_ID').IsNull then lblBloqueio.Caption := 'Origem comercial. Alterações pelo pedido.'
    else
    begin
      lblManual.Caption := FieldByName('DESCRICAO').AsString;
      if Trim(FieldByName('STATUS').AsString)='CANCELADO' then
        lblBloqueio.Caption := 'Lançamento cancelado. Disponível somente para consulta.'
      else if FieldByName('BLOQUEIOS').AsInteger>0 then
        lblBloqueio.Caption := 'Grupo com baixa ativa. Estorne as baixas para editar ou cancelar.';
    end;
    lblManual.Hint := lblManual.Caption+sLineBreak+FieldByName('OBSERVACAO').AsString;
  end;
  btnHistorico.Enabled := True;
  btnEstorno.Enabled := not SomenteHistorico and PodeEstornar(
    qryLancamentos.FieldByName('STATUS').AsString,
    qryLancamentos.FieldByName('BAIXA_ID').AsInteger);
  Resumo := ResumoAtual;
  valorOriginal.Caption := Moeda(qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency);
  with qryLancamentos do
  begin
    valorPago.Caption := Moeda(FieldByName('VALOR_PAGO').AsCurrency);
    valorSaldo.Caption := Moeda(FieldByName('SALDO_PRINCIPAL').AsCurrency);
    if FieldByName('VALOR_ORIGINAL').AsCurrency>0 then
      barraPrincipal.Position := Round(10000*(FieldByName('VALOR_AMORTIZADO').AsCurrency /
        FieldByName('VALOR_ORIGINAL').AsCurrency));
  end;
  lblProgresso.Caption := 'Principal quitado   '+FormatFloat('0.00',barraPrincipal.Position/100,FFormato)+'%';
  if Resumo.PodeBaixar then
  begin
    valorJuros.Caption := Moeda(Resumo.Juros);
    valorTotal.Caption := Moeda(Resumo.Total);
  end
  else
  begin
    valorJuros.Caption := Moeda(0);
    valorTotal.Caption := Moeda(0);
  end;
  valorOriginal.Hint := valorOriginal.Caption;
  valorSaldo.Hint := valorSaldo.Caption;
  valorJuros.Hint := valorJuros.Caption;
  valorTotal.Hint := valorTotal.Caption;
  valorPago.Hint := valorPago.Caption;
  btnBaixar.Enabled := Resumo.PodeBaixar;
  btnValidarBoleto.Enabled := not ModoDemo and Resumo.PodePrepararBoleto;
end;

procedure TfrmGestaoTitulos.btnBaixarClick(Sender: TObject);
var
  Resumo: TResumoTitulo;
  ID: Integer;
  Aviso: string;
begin
  if not btnBaixar.Enabled then Exit;
  ID := qryLancamentos.FieldByName('ID').AsInteger;
  Resumo := ResumoAtual;
  if not Resumo.PodeBaixar then Exit;
  with qryLancamentos do
    if not RevisarBaixa(Self,ReferenciaTitulo,FieldByName('PESSOA').AsString,
      FieldByName('VALOR_ORIGINAL').AsCurrency,FieldByName('VALOR_PAGO').AsCurrency,Resumo) then Exit;
  try
    Servico.BaixarTitulo(ID,Resumo);
  except
    on E: Exception do
    begin
      AtualizarMovimento(ID,'Baixa não confirmada. '+E.Message);
      Exit;
    end;
  end;
  if Resumo.ValorBaixa<Resumo.Total then Aviso := 'Baixa parcial registrada.'
  else Aviso := 'Título quitado.';
  AtualizarMovimento(ID,Aviso+sLineBreak+ReferenciaTitulo+sLineBreak+
    'Valor da baixa '+Moeda(Resumo.ValorBaixa)+'   |   Saldo restante '+Moeda(Resumo.Total-Resumo.ValorBaixa));
end;

procedure TfrmGestaoTitulos.btnValidarBoletoClick(Sender: TObject);
var
  Titulo: TACBrTitulo;
begin
  if ModoDemo or not btnValidarBoleto.Enabled then
    Exit;

  ACBrValidador1.Documento := NormalizarDocumento(qryLancamentos.FieldByName('CPF_CNPJ').AsString);
  if Length(ACBrValidador1.Documento) = 11 then
    ACBrValidador1.TipoDocto := docCPF
  else
    ACBrValidador1.TipoDocto := docCNPJ;
  if not ACBrValidador1.Validar then
    ShowMessage('Aviso ACBrValidador: ' + ACBrValidador1.MsgErro);

  ACBrBoleto1.ListadeBoletos.Clear;
  Titulo := ACBrBoleto1.CriarTituloNaLista;
  Titulo.Vencimento := qryLancamentos.FieldByName('DATA_VENCIMENTO').AsDateTime;
  Titulo.DataDocumento := qryLancamentos.FieldByName('DATA_EMISSAO').AsDateTime;
  Titulo.NumeroDocumento := qryLancamentos.FieldByName('NUMERO_DOCUMENTO').AsString;
  Titulo.ValorDocumento := qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency;
  Titulo.Sacado.CNPJCPF := qryLancamentos.FieldByName('CPF_CNPJ').AsString;
  Titulo.Sacado.NomeSacado := qryLancamentos.FieldByName('PESSOA').AsString;

  ShowMessage(Format('Título %s carregado no ACBrBoleto para %s (Valor: R$ %.2f)',
    [Titulo.NumeroDocumento, Titulo.Sacado.NomeSacado, Titulo.ValorDocumento]));
end;


end.
