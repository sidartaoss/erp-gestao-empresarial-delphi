unit uBaixaFinanceira;

interface

uses System.Classes, uFinanceiroService;

function RevisarBaixa(Dono: TComponent; const Referencia,Pessoa: string;
  Original,Pago: Currency; var Resumo: TResumoTitulo): Boolean;

implementation

uses Winapi.Windows, System.SysUtils, System.UITypes, Vcl.Controls, Vcl.Forms,
  Vcl.Graphics, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, uPagamentoParcial,
  uBaixaFinanceiraService, uJanelasFinanceiras;

type
  TJanelaBaixa = class(TForm)
  private
    BR: TFormatSettings;
    Dados: TResumoTitulo;
    OriginalTitulo, Valor: Currency;
    Parcial: TCheckBox;
    Entrada: TEdit;
    Previa, SaldoFinal, Percentual, Operacao: TLabel;
    Progresso: TProgressBar;
    Revisar: TButton;
    function Px(N: Integer): Integer;
    function Moeda(V: Currency): string;
    function Linha(Y: Integer; const S: string): TLabel;
    procedure Alternar(Sender: TObject);
    procedure Atualizar(Sender: TObject);
    procedure Montar(const Referencia,Pessoa: string; Original,Pago: Currency; const R: TResumoTitulo);
  end;

function TJanelaBaixa.Px(N: Integer): Integer;
begin
  Result := MulDiv(N,CurrentPPI,96);
end;

function TJanelaBaixa.Moeda(V: Currency): string;
begin
  Result := 'R$ '+FormatCurr('#,##0.00',V,BR);
end;

function TJanelaBaixa.Linha(Y: Integer; const S: string): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := Self;
  Result.AutoSize := False;
  Result.ShowAccelChar := False;
  Result.SetBounds(Px(18),Px(Y),ClientWidth-Px(36),Px(24));
  Result.EllipsisPosition := epEndEllipsis;
  Result.Caption := S;
  Result.Hint := S;
  Result.ShowHint := True;
end;

procedure TJanelaBaixa.Alternar(Sender: TObject);
begin
  Entrada.ReadOnly := not Parcial.Checked;
  if Parcial.Checked then Entrada.Clear
  else Entrada.Text := FormatCurr('0.00',Dados.Total,BR);
  Atualizar(nil);
  if Visible then Entrada.SetFocus;
end;

procedure TJanelaBaixa.Atualizar(Sender: TObject);
var
  P: TPagamentoParcial;
begin
  Revisar.Enabled := False;
  SaldoFinal.Caption := '';
  Progresso.Position := 0;
  Percentual.Caption := 'Prévia da quitação do principal';
  if Parcial.Checked then Operacao.Caption := 'Baixa parcial' else Operacao.Caption := 'Quitação integral';
  Operacao.Font.Color := $00005A8C;
  Previa.Font.Color := $002F249B;
  Previa.Caption := 'Informe um valor positivo com até duas casas decimais. Exemplo: 40,00';
  if not LerPagamento(Entrada.Text,Valor) then Exit;
  if Valor>Dados.Total then
  begin
    Previa.Caption := 'O valor ultrapassa o saldo atualizado.';
    Exit;
  end;
  if Parcial.Checked and (Valor=Dados.Total) then
  begin
    Previa.Caption := 'Desmarque a baixa parcial para quitar o saldo integral.';
    Exit;
  end;
  P := SimularBaixa(Dados.Saldo,Dados.Juros,Valor);
  Previa.Font.Color := $00503118;
  Previa.Caption := 'Nesta baixa    •    Principal '+Moeda(P.Amortizado)+'    |    Juros '+Moeda(P.JurosPagos);
  SaldoFinal.Caption := 'Saldo após a baixa   '+Moeda(P.Restante)+'    |    Juros pendentes   '+Moeda(P.JurosPendentes);
  Progresso.Position := Round(10000*(1-P.Saldo/OriginalTitulo));
  if P.Restante>0 then SaldoFinal.Font.Color := $00AA5500
  else
  begin
    SaldoFinal.Font.Color := $004F6700;
    Operacao.Font.Color := $004F6700;
  end;
  Operacao.Caption := Operacao.Caption+'   •   '+Moeda(Valor);
  Percentual.Caption := 'Principal quitado após a baixa   '+FormatFloat('0.00',Progresso.Position/100,BR)+'%';
  Revisar.Enabled := True;
end;

procedure TJanelaBaixa.Montar(const Referencia,Pessoa: string; Original,Pago: Currency; const R: TResumoTitulo);
var
  Cab: TPanel;
  Voltar: TButton;
begin
  BR := TFormatSettings.Create('pt-BR');
  OriginalTitulo := Original;
  Dados := R;
  Caption := 'Baixa financeira';
  Position := poOwnerFormCenter;
  BorderStyle := bsDialog;
  Color := $00F8F5F2;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  Font.Color := $00503118;
  HandleNeeded;
  ClientHeight := Px(356);
  ClientWidth := Px(640);
  Cab := TPanel.Create(Self);
  Cab.Parent := Self;
  Cab.Align := alTop;
  Cab.Height := Px(44);
  Cab.ParentBackground := False;
  Cab.Color := $00503118;
  Cab.BevelOuter := bvNone;
  Cab.Font.Color := clWhite;
  Cab.Font.Style := [fsBold];
  Cab.Caption := Referencia;
  Linha(54,Pessoa).Font.Style := [fsBold];
  Linha(82,'Original   '+Moeda(Original)+'    |    Pago com juros   '+Moeda(Pago)+'    |    Principal em aberto   '+Moeda(R.Saldo));
  Linha(109,'Juros pendentes   '+Moeda(R.Juros)+'    |    Total atualizado   '+Moeda(R.Total)).Font.Style := [fsBold];
  Linha(153,'Valor da baixa (R$)');
  Entrada := TEdit.Create(Self);
  Entrada.Parent := Self;
  Entrada.SetBounds(Px(166),Px(148),Px(164),Px(28));
  Entrada.MaxLength := 18;
  Parcial := TCheckBox.Create(Self);
  Parcial.Parent := Self;
  Parcial.SetBounds(Px(352),Px(148),Px(250),Px(26));
  Parcial.Caption := 'Informar baixa parcial';
  Previa := Linha(194,'');
  SaldoFinal := Linha(224,'');
  SaldoFinal.Font.Style := [fsBold];
  SaldoFinal.Font.Color := $004F6700;
  Progresso := TProgressBar.Create(Self);
  Progresso.Parent := Self;
  Progresso.SetBounds(Px(18),Px(258),ClientWidth-Px(36),Px(14));
  Progresso.Max := 10000;
  Percentual := Linha(279,'');
  Percentual.Width := Px(345);
  Operacao := Linha(279,'');
  Operacao.Left := Px(365);
  Operacao.Width := Px(257);
  Operacao.Alignment := taRightJustify;
  Operacao.Font.Style := [fsBold];
  Revisar := TButton.Create(Self);
  Revisar.Parent := Self;
  Revisar.SetBounds(ClientWidth-Px(288),Px(311),Px(150),Px(31));
  Revisar.Caption := 'Revisar baixa';
  Revisar.ModalResult := mrOk;
  Voltar := TButton.Create(Self);
  Voltar.Parent := Self;
  Voltar.SetBounds(ClientWidth-Px(126),Px(311),Px(108),Px(31));
  Voltar.Caption := 'Voltar';
  Voltar.ModalResult := mrCancel;
  Voltar.Cancel := True;
  Entrada.OnChange := Atualizar;
  Parcial.OnClick := Alternar;
  Alternar(nil);
end;

function RevisarBaixa(Dono: TComponent; const Referencia,Pessoa: string;
  Original,Pago: Currency; var Resumo: TResumoTitulo): Boolean;
var
  Tela: TJanelaBaixa;
begin
  Result := False;
  Tela := TJanelaBaixa.CreateNew(Dono);
  try
    Tela.Montar(Referencia,Pessoa,Original,Pago,Resumo);
    if Tela.ShowModal<>mrOk then Exit;
    if not Tela.Revisar.Enabled then Exit;
    Result := ConfirmarMovimento(Dono,Referencia,Pessoa,'Confirmar baixa',
      Tela.Operacao.Caption+'   |   Original '+Tela.Moeda(Original),
      Tela.SaldoFinal.Caption,Tela.Previa.Caption+sLineBreak+Tela.Percentual.Caption+
      sLineBreak+'Confirmar o lançamento de '+Tela.Moeda(Tela.Valor)+'?',False);
    if Result then Resumo.ValorBaixa := Tela.Valor;
  finally
    Tela.Free;
  end;
end;

end.
