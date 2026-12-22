unit uGestaoTitulos;

interface

uses
  uEstornoFinanceiroService, uFinanceiroService, Winapi.Windows, Winapi.Messages, System.SysUtils, System.UITypes, System.Math, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.StdCtrls, Vcl.Grids,
  Vcl.DBGrids, Vcl.ComCtrls, ACBrBoleto, ACBrBase, ACBrValidador;

type
  TfrmGestaoTitulos = class(TForm)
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
    SomenteHistorico: Boolean;
    Movimentos: IEstornoFinanceiroService;
    Servico: IFinanceiroService;
  private
    FFormato: TFormatSettings;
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

uses uJanelasFinanceiras, uFinanceiroRepository, uConfirmacao, uDMConexao, uDocumentos;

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
    Status := FieldByName('STATUS').AsString;
    Referencia := ReferenciaTitulo;
    Pessoa := FieldByName('PESSOA').AsString;
    Valores := 'Principal ' + Moeda(FieldByName('VALOR_ORIGINAL').AsCurrency) +
      '    |    Juros ' + Moeda(FieldByName('VALOR_JUROS').AsCurrency) +
      '    |    Baixa ' + Moeda(FieldByName('VALOR_PAGO').AsCurrency);
  end;
  if not SolicitarMotivo(Self,Referencia,Pessoa,Valores,Motivo) then Exit;
  Detalhe := Referencia + sLineBreak + Pessoa + sLineBreak + Valores;
  if (Trim(Motivo)='') or (Length(Trim(Motivo))>250) then
  begin
    ShowMessage('Informe a justificativa com até 250 caracteres.');
    Exit;
  end;
  if not ConfirmarAcao('Estornar baixa',Detalhe + sLineBreak + Trim(Motivo) +
    sLineBreak + 'Reabrir este título? O estorno não movimenta o banco.') then Exit;
  try
    Movimentos.Estornar(ID,Baixa,Status,Motivo);
  except
    on E: Exception do
    begin
      ShowMessage('Estorno não confirmado. Atualize a consulta. ' + E.Message);
      btnBuscarClick(nil);
      Exit;
    end;
  end;
  btnBuscarClick(nil);
  qryLancamentos.Locate('ID',ID,[]);
  ShowMessage('Baixa estornada. O título voltou a ficar em aberto.');
end;

procedure TfrmGestaoTitulos.FormCreate(Sender: TObject);
begin
  FFormato := TFormatSettings.Create('pt-BR');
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
  if Movimentos=nil then raise Exception.Create('Serviço de movimentações ausente.');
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
  ConsultarTitulos(qryLancamentos, cbOperacao.ItemIndex, cbSituacao.ItemIndex,
    dtInicio.Checked, dtFim.Checked, dtInicio.Date, dtFim.Date, cbOrigem.ItemIndex, StrToIntDef(edPedido.Text,0));
  with qryLancamentos do
  begin
    FieldByName('TIPO').OnGetText := ExibirCampo;
    FieldByName('STATUS').OnGetText := ExibirCampo;
    FieldByName('DATA_VENCIMENTO').OnGetText := ExibirCampo;
    FieldByName('VALOR_ORIGINAL').OnGetText := ExibirCampo;
  end;
  dsLancamentosDataChange(nil, nil);
end;

procedure TfrmGestaoTitulos.ExibirCampo(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := Sender.AsString;
  if Sender.FieldName = 'TIPO' then
  begin
    if Text = 'R' then Text := 'A receber'
    else if Text = 'P' then Text := 'A pagar';
  end
  else if Sender.FieldName = 'STATUS' then
  begin
    if Text = 'BAIXADO' then Text := 'Baixado'
    else if Text = 'CANCELADO' then Text := 'Cancelado'
    else if Text = 'ABERTO' then
      case Sign(qryLancamentos.FieldByName('DATA_VENCIMENTO').AsDateTime - Date) of
        -1: Text := 'Vencido';
        0: Text := 'Vence hoje';
      else
        Text := 'A vencer';
      end;
  end
  else if Sender.FieldName = 'DATA_VENCIMENTO' then
    Text := FormatDateTime('dd/mm/yyyy', Sender.AsDateTime, FFormato)
  else if Sender.FieldName = 'VALOR_ORIGINAL' then
    Text := FormatCurr('#,##0.00', Sender.AsCurrency, FFormato);
end;

procedure TfrmGestaoTitulos.gridTitulosDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
var
  Texto: string;
begin
  if (Column.FieldName <> 'STATUS') or (gdSelected in State) or
    not qryLancamentos.Active or qryLancamentos.IsEmpty then Exit;
  Texto := Column.Field.DisplayText;
  if Texto = 'Vencido' then gridTitulos.Canvas.Font.Color := clMaroon
  else if Texto = 'Baixado' then gridTitulos.Canvas.Font.Color := clGreen
  else if Texto = 'A vencer' then gridTitulos.Canvas.Font.Color := clNavy;
  gridTitulos.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

function TfrmGestaoTitulos.Moeda(Valor: Currency): string;
begin
  Result := 'R$ ' + FormatCurr('#,##0.00', Valor, FFormato);
end;

function TfrmGestaoTitulos.ResumoAtual: TResumoTitulo;
begin
  with qryLancamentos do
    Result := ResumirTitulo(FieldByName('STATUS').AsString, FieldByName('TIPO').AsString,
      FieldByName('VALOR_ORIGINAL').AsCurrency, FieldByName('VALOR_JUROS').AsCurrency,
      FieldByName('VALOR_PAGO').AsCurrency, FieldByName('DATA_VENCIMENTO').AsDateTime, Date);
end;

procedure TfrmGestaoTitulos.dsLancamentosDataChange(Sender: TObject; Field: TField);
var
  Resumo: TResumoTitulo;
begin
  btnEstorno.Enabled := False;
  btnHistorico.Enabled := False;
  btnBaixar.Enabled := False;
  btnValidarBoleto.Enabled := False;
  valorOriginal.Caption := '-';
  valorJuros.Caption := '-';
  valorTotal.Caption := '-';
  lblTotal.Caption := 'Total atualizado';
  if not qryLancamentos.Active or qryLancamentos.IsEmpty then Exit;
  btnHistorico.Enabled := True;
  btnEstorno.Enabled := not SomenteHistorico and PodeEstornar(
    qryLancamentos.FieldByName('STATUS').AsString,
    qryLancamentos.FieldByName('BAIXA_ID').AsInteger);
  Resumo := ResumoAtual;
  valorOriginal.Caption := Moeda(qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency);
  if qryLancamentos.FieldByName('STATUS').AsString = 'BAIXADO' then
    lblTotal.Caption := 'Valor pago'
  else if not Resumo.PodeBaixar then Exit;
  valorJuros.Caption := Moeda(Resumo.Juros);
  valorTotal.Caption := Moeda(Resumo.Total);
  btnBaixar.Enabled := Resumo.PodeBaixar;
  btnValidarBoleto.Enabled := Resumo.PodePrepararBoleto;
end;

procedure TfrmGestaoTitulos.btnBaixarClick(Sender: TObject);
var
  Resumo: TResumoTitulo;
begin
  if not btnBaixar.Enabled then Exit;
  Resumo := ResumoAtual;
  if not Resumo.PodeBaixar then Exit;
  if not ConfirmarAcao('Confirmar baixa', Format('Confirmar a baixa de %s (%s) por %s?',
    [qryLancamentos.FieldByName('NUMERO_DOCUMENTO').AsString,
     qryLancamentos.FieldByName('PESSOA').AsString, Moeda(Resumo.Total)])) then Exit;

  try
    Servico.BaixarTitulo(qryLancamentos.FieldByName('ID').AsInteger,
      Resumo);
  except
    on E: Exception do
    begin
        ShowMessage('Erro na transação: ' + E.Message);
        Exit;
    end;
  end;
  btnBuscarClick(nil);
  ShowMessage('Título baixado com sucesso.');
end;

procedure TfrmGestaoTitulos.btnValidarBoletoClick(Sender: TObject);
var
  Titulo: TACBrTitulo;
begin
  if not btnValidarBoleto.Enabled then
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
