unit uGerarFinanceiro;

interface

uses System.Classes, uParcela, uParcelamentoService;

function GerarFinanceiro(Dono: TComponent; const Dados: TPlanoVenda;
  const Cliente: string; const Servico: IPedidoFinanceiroService): Boolean;

implementation

uses System.SysUtils, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.Graphics, Vcl.Dialogs, uConfirmacao;

type
  TPlanoForm = class(TForm)
  private
    Plano: TPlanoVenda;
    Servico: IPedidoFinanceiroService;
    Condicao: TComboBox;
    Qtd, Dias: TEdit;
    Vencimento: TDateTimePicker;
    Grade: TListView;
    Rodape: TLabel;
    Gerar: TButton;
    procedure Montar(const Cliente: string);
    procedure Calcular(Sender: TObject);
    procedure Gravar(Sender: TObject);
  end;

procedure TPlanoForm.Montar(const Cliente: string);
var
  Fechar: TButton;

  procedure Pos(C: TControl; X,Y,W,H: Integer);
  begin
    C.Parent := Self;
    C.SetBounds(X,Y,W,H);
  end;

  function Texto(const S: string; X,Y,W: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.AutoSize := False;
    Pos(Result,X,Y,W,23);
    Result.Caption := S;
    Result.ShowAccelChar := False;
  end;

  function Numero(X: Integer; const S: string): TEdit;
  begin
    Result := TEdit.Create(Self);
    Pos(Result,X,86,85,28);
    Result.NumbersOnly := True;
    Result.MaxLength := 3;
    Result.Text := S;
    Result.OnChange := Calcular;
  end;

begin
  Caption := 'Gerar contas a receber';
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  ClientWidth := 610;
  ClientHeight := 452;
  Font.Name := 'Segoe UI';
  Font.Height := -14;
  Color := $00F8F6F3;
  Texto(Format('Pedido %d   |   %s',[Plano.Pedido,Cliente]),18,12,574).Font.Style := [fsBold];
  Texto('Emissão  '+FormatDateTime('dd/mm/yyyy',Plano.Emissao)+'     •     Total  R$ '+
    FormatFloat('#,##0.00',Plano.Total,TFormatSettings.Create('pt-BR')),18,35,574);
  Texto('Condição',18,64,194);
  Texto('Parcelas',224,64,85);
  Texto('1º vencimento',320,64,150);
  Texto('Intervalo (dias)',482,64,115);
  Condicao := TComboBox.Create(Self);
  Pos(Condicao,18,86,194,28);
  Condicao.Style := csDropDownList;
  Condicao.Items.Add('À vista • dinheiro');
  Condicao.Items.Add('A prazo • crédito da loja');
  Condicao.ItemIndex := 0;
  Qtd := Numero(224,'3');
  Dias := Numero(482,'30');
  Vencimento := TDateTimePicker.Create(Self);
  Pos(Vencimento,320,86,150,28);
  Vencimento.Date := Trunc(Plano.Emissao)+30;
  Grade := TListView.Create(Self);
  Pos(Grade,18,132,574,217);
  Grade.ViewStyle := vsReport;
  Grade.ReadOnly := True;
  Grade.RowSelect := True;
  with Grade.Columns.Add do begin Caption := 'Parcela'; Width := 110; end;
  with Grade.Columns.Add do begin Caption := 'Vencimento'; Width := 210; end;
  with Grade.Columns.Add do begin Caption := 'Valor (R$)'; Width := 220; Alignment := taRightJustify; end;
  Rodape := Texto('',18,361,574);
  Gerar := TButton.Create(Self);
  Pos(Gerar,290,398,176,36);
  Gerar.Caption := 'Gerar financeiro';
  Gerar.OnClick := Gravar;
  Fechar := TButton.Create(Self);
  Pos(Fechar,478,398,114,36);
  Fechar.Caption := 'Voltar';
  Fechar.Cancel := True;
  Fechar.ModalResult := mrCancel;
  Condicao.OnChange := Calcular;
  Vencimento.OnChange := Calcular;
  Calcular(Condicao);
end;

procedure TPlanoForm.Calcular(Sender: TObject);
var
  Linhas: TParcelas;
  I: Integer;
  Soma: Currency;
  BR: TFormatSettings;
begin
  if not Assigned(Gerar) then Exit;
  Qtd.Enabled := Condicao.ItemIndex=1;
  Vencimento.Enabled := Qtd.Enabled;
  if Sender=Condicao then
  begin
    if Qtd.Enabled then
    begin
      Qtd.Text := '3';
      Vencimento.Date := Trunc(Plano.Emissao)+30;
    end
    else
    begin
      Qtd.Text := '1';
      Vencimento.Date := Trunc(Plano.Emissao);
    end;
  end;
  Plano.Quantidade := StrToIntDef(Qtd.Text,0);
  Plano.Primeiro := Trunc(Vencimento.Date);
  Dias.Enabled := Plano.Quantidade>1;
  Plano.Intervalo := 0;
  if Dias.Enabled then Plano.Intervalo := StrToIntDef(Dias.Text,0);
  Gerar.Enabled := False;
  Grade.Items.Clear;
  try
    if Qtd.Enabled and (Plano.Quantidade=1) and (Plano.Primeiro=Trunc(Plano.Emissao)) then
      raise EArgumentException.Create('Para parcela única no dia da emissão, escolha à vista.');
    Linhas := Parcelar(Plano);
  except
    on E: EArgumentException do
    begin
      Rodape.Font.Color := clMaroon;
      Rodape.Caption := E.Message;
      Exit;
    end;
  end;
  Soma := 0;
  BR := TFormatSettings.Create('pt-BR');
  for I := 0 to High(Linhas) do
    with Grade.Items.Add do
    begin
      Caption := Format('%.3d / %.3d',[I+1,Length(Linhas)]);
      SubItems.Add(FormatDateTime('dd/mm/yyyy',Linhas[I].Vencimento,BR));
      SubItems.Add(FormatFloat('#,##0.00',Linhas[I].Valor,BR));
      Soma := Soma + Linhas[I].Valor;
    end;
  Rodape.Font.Color := clTeal;
  Rodape.Caption := 'Total das parcelas   R$ '+FormatFloat('#,##0.00',Soma,BR)+'   •   Os títulos serão gerados em aberto.';
  Gerar.Enabled := Soma = Plano.Total;
end;

procedure TPlanoForm.Gravar(Sender: TObject);
begin
  Calcular(nil);
  if not Gerar.Enabled then Exit;
  if not ConfirmarAcao('Gerar financeiro',Format('Gerar %d título(s) a receber para o pedido %d?',
    [Plano.Quantidade,Plano.Pedido])) then Exit;
  Servico.Gerar(Plano);
  ModalResult := mrOk;
end;

function GerarFinanceiro(Dono: TComponent; const Dados: TPlanoVenda;
  const Cliente: string; const Servico: IPedidoFinanceiroService): Boolean;
var
  Tela: TPlanoForm;
begin
  Tela := TPlanoForm.CreateNew(Dono);
  try
    Tela.Plano := Dados;
    Tela.Servico := Servico;
    Tela.Montar(Cliente);
    Result := Tela.ShowModal=mrOk;
  finally
    Tela.Free;
  end;
end;

end.
