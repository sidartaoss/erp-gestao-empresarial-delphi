unit uFrmPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.UITypes, System.Math, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.StdCtrls, Vcl.Grids,
  Vcl.DBGrids, Vcl.ComCtrls, ACBrBoleto, ACBrBase, ACBrValidador;

type
  TfrmGestaoTitulos = class(TForm)
    qryLancamentos: TFDQuery;
    dsLancamentos: TDataSource;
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
    btnFechar: TButton;
    ACBrValidador1: TACBrValidador;
    ACBrBoleto1: TACBrBoleto;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure dsLancamentosDataChange(Sender: TObject; Field: TField);
    procedure gridTitulosDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure btnBaixarClick(Sender: TObject);
    procedure btnValidarBoletoClick(Sender: TObject);
  private
    FFormato: TFormatSettings;
    FSqlBase: string;
    procedure ExibirCampo(Sender: TField; var Text: string; DisplayText: Boolean);
    function Juros: Currency;
    function Moeda(Valor: Currency): string;
  public
    { Public declarations }
  end;

var
  frmGestaoTitulos: TfrmGestaoTitulos;

implementation

{$R *.dfm}

uses uDMConexao, uDocumentos;

procedure TfrmGestaoTitulos.FormCreate(Sender: TObject);
begin
  FFormato := TFormatSettings.Create('pt-BR');
  cbOperacao.ItemIndex := 0;
  cbSituacao.ItemIndex := 0;
  dtInicio.Date := Date;
  dtFim.Date := Date;
  dtInicio.Checked := False;
  dtFim.Checked := False;
  FSqlBase := qryLancamentos.SQL.Text;
end;

procedure TfrmGestaoTitulos.FormShow(Sender: TObject);
begin
  if not qryLancamentos.Active then
    btnBuscarClick(nil);
end;

procedure TfrmGestaoTitulos.btnBuscarClick(Sender: TObject);
const
  Situacoes: array[0..6] of string = (
    '', 'L.STATUS = ''ABERTO''',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO < :HOJE',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO = :HOJE',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO > :HOJE',
    'L.STATUS = ''BAIXADO''', 'L.STATUS = ''CANCELADO''');
var
  Consulta: string;
begin
  if dtInicio.Checked and dtFim.Checked and (Trunc(dtInicio.Date) > Trunc(dtFim.Date)) then
  begin
    ShowMessage('O vencimento inicial deve ser anterior ou igual ao final.');
    Exit;
  end;
  Consulta := FSqlBase + ' WHERE 1=1';
  if cbOperacao.ItemIndex = 1 then Consulta := Consulta + ' AND L.TIPO = ''P''';
  if cbOperacao.ItemIndex = 2 then Consulta := Consulta + ' AND L.TIPO = ''R''';
  if cbSituacao.ItemIndex > 0 then
    Consulta := Consulta + ' AND ' + Situacoes[cbSituacao.ItemIndex];
  if dtInicio.Checked then Consulta := Consulta + ' AND L.DATA_VENCIMENTO >= :INICIO';
  if dtFim.Checked then Consulta := Consulta + ' AND L.DATA_VENCIMENTO <= :FIM';
  with qryLancamentos do
  begin
    Close;
    SQL.Text := Consulta + ' ORDER BY L.DATA_VENCIMENTO, L.ID';
    if cbSituacao.ItemIndex in [2..4] then ParamByName('HOJE').AsDate := Date;
    if dtInicio.Checked then ParamByName('INICIO').AsDate := Trunc(dtInicio.Date);
    if dtFim.Checked then ParamByName('FIM').AsDate := Trunc(dtFim.Date);
    Open;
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

function TfrmGestaoTitulos.Juros: Currency;
var
  Dias: Integer;
begin
  Result := 0;
  Dias := Trunc(Date - qryLancamentos.FieldByName('DATA_VENCIMENTO').AsDateTime);
  if Dias > 0 then
    Result := Round(qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency * 0.33 * Dias) / 100;
end;

procedure TfrmGestaoTitulos.dsLancamentosDataChange(Sender: TObject; Field: TField);
var
  Original, Acrescimo: Currency;
begin
  btnBaixar.Enabled := False;
  btnValidarBoleto.Enabled := False;
  valorOriginal.Caption := '-';
  valorJuros.Caption := '-';
  valorTotal.Caption := '-';
  lblTotal.Caption := 'Total atualizado';
  if not qryLancamentos.Active or qryLancamentos.IsEmpty then Exit;
  Original := qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency;
  valorOriginal.Caption := Moeda(Original);
  if qryLancamentos.FieldByName('STATUS').AsString = 'BAIXADO' then
  begin
    lblTotal.Caption := 'Valor pago';
    valorJuros.Caption := Moeda(qryLancamentos.FieldByName('VALOR_JUROS').AsCurrency);
    valorTotal.Caption := Moeda(qryLancamentos.FieldByName('VALOR_PAGO').AsCurrency);
  end
  else if qryLancamentos.FieldByName('STATUS').AsString = 'ABERTO' then
  begin
    Acrescimo := Juros;
    valorJuros.Caption := Moeda(Acrescimo);
    valorTotal.Caption := Moeda(Original + Acrescimo);
    btnBaixar.Enabled := True;
    btnValidarBoleto.Enabled := qryLancamentos.FieldByName('TIPO').AsString = 'R';
  end;
end;

procedure TfrmGestaoTitulos.btnBaixarClick(Sender: TObject);
var
  ValorJuros, ValorTotal: Currency;
  qryExec: TFDQuery;
begin
  if not btnBaixar.Enabled then Exit;
  ValorJuros := Juros;
  ValorTotal := qryLancamentos.FieldByName('VALOR_ORIGINAL').AsCurrency + ValorJuros;
  if MessageDlg(Format('Confirmar a baixa de %s (%s) por %s?',
    [qryLancamentos.FieldByName('NUMERO_DOCUMENTO').AsString,
     qryLancamentos.FieldByName('PESSOA').AsString, Moeda(ValorTotal)]),
    mtConfirmation, [mbYes, mbNo], 0, mbNo) <> mrYes then Exit;

  qryExec := TFDQuery.Create(nil);
  try
    qryExec.Connection := DataModule2.FDConnection1;
    DataModule2.FDConnection1.StartTransaction;
    try
      qryExec.SQL.Text :=
        'UPDATE LANCAMENTOS_FINANCEIROS ' +
        'SET DATA_PAGAMENTO = :DATA_PGTO, ' +
        '    VALOR_JUROS = :JUROS, ' +
        '    VALOR_PAGO = :PAGO, ' +
        '    STATUS = ''BAIXADO'' ' +
        'WHERE ID = :ID AND STATUS = ''ABERTO''';

      qryExec.ParamByName('DATA_PGTO').AsDate := Date;
      qryExec.ParamByName('JUROS').AsCurrency := ValorJuros;
      qryExec.ParamByName('PAGO').AsCurrency := ValorTotal;
      qryExec.ParamByName('ID').AsInteger := qryLancamentos.FieldByName('ID').AsInteger;
      qryExec.ExecSQL;
      if qryExec.RowsAffected <> 1 then
        raise Exception.Create('Título indisponível. Atualize a consulta.');

      DataModule2.FDConnection1.Commit;
    except
      on E: Exception do
      begin
        if DataModule2.FDConnection1.InTransaction then DataModule2.FDConnection1.Rollback;
        ShowMessage('Erro na transação: ' + E.Message);
        Exit;
      end;
    end;
  finally
    qryExec.Free;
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
