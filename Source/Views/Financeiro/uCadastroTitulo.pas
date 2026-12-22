unit uCadastroTitulo;

interface

uses System.Classes, uLancamentoFinanceiro, uLancamentoFinanceiroService;

function CadastrarTitulo(Dono: TComponent; Servico: TServicoManual;
  const Inicial: TLancamentoManual): Integer;

implementation

uses Winapi.Windows, System.SysUtils, System.UITypes, Vcl.Forms, Vcl.Controls,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Graphics, Vcl.Dialogs,
  uParcela, uBaixaFinanceiraService, uJanelasFinanceiras;

type
  TEditorManual = class(TForm)
  private
    Dados: TLancamentoManual;
    Servico: TServicoManual;
    Op, Pessoa: TComboBox;
    Pessoas: TPessoasManuais;
    Doc, Descr, Valor, Qtd, Dias: TEdit;
    Obs: TMemo;
    Emissao, Venc: TDateTimePicker;
    NomePessoa, Contador: TLabel;
    Salvo: Integer;
    BR: TFormatSettings;
    procedure Contar(Sender: TObject);
    procedure FormatarValor(Sender: TObject);
    procedure ValidarCampos;
    function Colocar(C: TControl; X,Y,W,H: Integer): TControl;
    function Rotulo(X,Y,W: Integer; const S: string): TLabel;
    function Campo(X,Y,W,L: Integer; const S: string): TEdit;
    procedure Operacao(Sender: TObject);
    procedure Parcelas(Sender: TObject);
    procedure Revisar(Sender: TObject);
    procedure Montar;
  end;

function TEditorManual.Colocar(C: TControl; X,Y,W,H: Integer): TControl;
begin
  C.Parent := Self;
  C.SetBounds(MulDiv(X,CurrentPPI,96),MulDiv(Y,CurrentPPI,96),
    MulDiv(W,CurrentPPI,96),MulDiv(H,CurrentPPI,96));
  Result := C;
end;

function TEditorManual.Rotulo(X,Y,W: Integer; const S: string): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.AutoSize := False;
  Colocar(Result,X,Y,W,22);
  Result.Caption := S;
end;

function TEditorManual.Campo(X,Y,W,L: Integer; const S: string): TEdit;
begin
  Result := TEdit.Create(Self);
  Colocar(Result,X,Y,W,26);
  Result.MaxLength := L;
  Result.Text := S;
end;

procedure TEditorManual.Operacao(Sender: TObject);
var
  I: Integer;
begin
  Dados.Pessoa := 0;
  Pessoa.Items.Clear;
  if Op.ItemIndex=0 then
  begin
    Dados.Operacao := 'P';
    NomePessoa.Caption := 'Fornecedor ativo *';
  end
  else
  begin
    Dados.Operacao := 'R';
    NomePessoa.Caption := 'Cliente ativo *';
  end;
  Pessoas := Servico.Pessoas(Dados.Operacao);
  for I := 0 to High(Pessoas) do Pessoa.Items.Add(Pessoas[I].Nome);
  Pessoa.ItemIndex := -1;
end;

procedure TEditorManual.Parcelas(Sender: TObject);
begin
  Dias.Enabled := StrToIntDef(Qtd.Text,0)>1;
end;

procedure TEditorManual.Contar(Sender: TObject);
begin
  Contador.Caption := Format('%d / 250',[Length(Obs.Text)]);
end;

procedure TEditorManual.FormatarValor(Sender: TObject);
var
  V: Currency;
begin
  if LerPagamento(Valor.Text,V) then Valor.Text := FormatCurr('0.00',V,BR);
end;

procedure TEditorManual.ValidarCampos;
var
  Primeiro: TWinControl;
  V: Currency;
  N, Intervalo: Integer;
  procedure Marcar(C: TWinControl; Invalido: Boolean);
  var
    Cor: TColor;
  begin
    if Invalido then
    begin
      Cor := $00E6E6FF;
      if Primeiro=nil then Primeiro := C;
    end
    else Cor := clWindow;
    if C is TEdit then TEdit(C).Color := Cor else TComboBox(C).Color := Cor;
  end;
begin
  Primeiro := nil;
  N := StrToIntDef(Qtd.Text,0);
  Intervalo := StrToIntDef(Dias.Text,0);
  Marcar(Pessoa,Pessoa.ItemIndex<0);
  Marcar(Doc,(Trim(Doc.Text)='') or ((N>1) and (Length(Trim(Doc.Text))>16)));
  Marcar(Descr,Trim(Descr.Text)='');
  Marcar(Valor,not LerPagamento(Valor.Text,V));
  Marcar(Qtd,(N<1) or (N>120));
  Marcar(Dias,(N>1) and ((Intervalo<1) or (Intervalo>365)));
  if Primeiro<>nil then
  begin
    Primeiro.SetFocus;
    raise EArgumentException.Create('Confira os campos destacados. Use até 16 caracteres no documento parcelado.');
  end;
  if Trunc(Venc.Date)<Trunc(Emissao.Date) then
  begin
    Venc.SetFocus;
    raise EArgumentException.Create('O vencimento deve ser igual ou posterior à emissão.');
  end;
end;

procedure TEditorManual.Revisar(Sender: TObject);
var
  Plano: TParcelas;
begin
  try
    ValidarCampos;
    if Pessoa.ItemIndex<0 then raise EArgumentException.Create('Selecione uma pessoa ativa.');
    Dados.Pessoa := Pessoas[Pessoa.ItemIndex].ID;
    Dados.Documento := Trim(Doc.Text);
    Dados.Descricao := Trim(Descr.Text);
    Dados.Observacao := Trim(Obs.Text);
    Dados.Plano.Emissao := Trunc(Emissao.Date);
    Dados.Plano.Primeiro := Trunc(Venc.Date);
    Dados.Plano.Quantidade := StrToIntDef(Qtd.Text,0);
    Dados.Plano.Intervalo := StrToIntDef(Dias.Text,0);
    if Dados.Plano.Quantidade=1 then Dados.Plano.Intervalo := 0;
    if not LerPagamento(Valor.Text,Dados.Plano.Total) then
      raise EArgumentException.Create('Informe um valor positivo, por exemplo 1500,00.');
    Plano := Servico.Revisar(Dados);
    if not RevisarParcelas(Self,Dados,Plano,Pessoa.Text,Op.Text) then Exit;
    Salvo := Servico.Salvar(Dados);
    ModalResult := mrOk;
  except
    on E: Exception do
      if Pos('UX_MAN_',UpperCase(E.Message))>0 then
        ShowMessage('Documento ou parcela já existente para esta pessoa e operação.')
      else ShowMessage(E.Message);
  end;
end;

procedure TEditorManual.Montar;
var
  Cab: TPanel;
  Btn: TButton;
  I, Anterior: Integer;
begin
  Caption := 'Lançamento financeiro manual';
  Position := poOwnerFormCenter;
  BorderStyle := bsDialog;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  Font.Color := $00503118;
  Color := $00F8F5F2;
  BR := TFormatSettings.Create('pt-BR');
  HandleNeeded;
  ClientWidth := MulDiv(644,CurrentPPI,96);
  ClientHeight := MulDiv(444,CurrentPPI,96);
  Cab := TPanel.Create(Self);
  Colocar(Cab,0,0,644,44);
  Cab.ParentBackground := False;
  Cab.Color := $00503118;
  Cab.Font.Color := clWhite;
  Cab.Font.Style := [fsBold];
  Cab.BevelOuter := bvNone;
  if Dados.ID=0 then Cab.Caption := 'Novo título   •   Lançamento manual'
  else Cab.Caption := 'Editar '+Dados.Documento+'   •   Alteração de todas as parcelas';
  Rotulo(18,56,140,'Operação *');
  NomePessoa := Rotulo(180,56,445,'Pessoa *');
  Op := TComboBox.Create(Self);
  Colocar(Op,18,78,148,26);
  Op.Style := csDropDownList;
  Op.Items.Add('A pagar');
  Op.Items.Add('A receber');
  Op.ItemIndex := Ord(Dados.Operacao='R');
  Pessoa := TComboBox.Create(Self);
  Colocar(Pessoa,180,78,446,26);
  Pessoa.Style := csDropDownList;
  Anterior := Dados.Pessoa;
  Operacao(nil);
  for I := 0 to High(Pessoas) do
    if Pessoas[I].ID=Anterior then Pessoa.ItemIndex := I;
  Op.OnChange := Operacao;
  Rotulo(18,115,174,'Documento *');
  Doc := Campo(18,137,180,20,Dados.Documento);
  Rotulo(212,115,400,'Descrição *');
  Descr := Campo(212,137,414,120,Dados.Descricao);
  Rotulo(18,174,130,'Emissão *');
  Emissao := TDateTimePicker.Create(Self);
  Colocar(Emissao,18,196,130,26);
  Emissao.Date := Dados.Plano.Emissao;
  Rotulo(160,174,145,'1º vencimento *');
  Venc := TDateTimePicker.Create(Self);
  Colocar(Venc,160,196,140,26);
  Venc.Date := Dados.Plano.Primeiro;
  Rotulo(312,174,130,'Valor total (R$) *');
  Valor := Campo(312,196,132,18,'');
  if Dados.ID>0 then Valor.Text := FormatCurr('0.00',Dados.Plano.Total,BR);
  Valor.OnExit := FormatarValor;
  Rotulo(456,174,73,'Parcelas');
  Qtd := Campo(456,196,70,3,IntToStr(Dados.Plano.Quantidade));
  Qtd.NumbersOnly := True;
  Qtd.ReadOnly := Dados.ID>0;
  if Qtd.ReadOnly then
  begin
    Qtd.Enabled := False;
    Qtd.TabStop := False;
    Qtd.Hint := 'Quantidade fixa durante a edição do grupo';
    Qtd.ShowHint := True;
  end;
  Rotulo(532,174,104,'Intervalo (dias)');
  Dias := Campo(538,196,88,3,IntToStr(Dados.Plano.Intervalo));
  Dias.NumbersOnly := True;
  Qtd.OnChange := Parcelas;
  Parcelas(nil);
  Rotulo(18,236,550,'Observações (até 250 caracteres)');
  Contador := Rotulo(522,236,104,'');
  Contador.Alignment := taRightJustify;
  Obs := TMemo.Create(Self);
  Colocar(Obs,18,258,608,78);
  Obs.ScrollBars := ssVertical;
  Obs.MaxLength := 250;
  Obs.Text := Dados.Observacao;
  Obs.OnChange := Contar;
  Contar(nil);
  if Qtd.ReadOnly then Rotulo(18,348,608,'* Obrigatório. A quantidade de parcelas é fixa durante a edição.')
  else Rotulo(18,348,608,'* Obrigatório. Use vírgula para centavos. Confira as parcelas antes de salvar.');
  Btn := TButton.Create(Self);
  Colocar(Btn,316,390,178,34);
  Btn.Caption := 'Revisar parcelas';
  Btn.OnClick := Revisar;
  Btn := TButton.Create(Self);
  Colocar(Btn,506,390,120,34);
  Btn.Caption := 'Voltar';
  Btn.ModalResult := mrCancel;
  Btn.Cancel := True;
end;

function CadastrarTitulo(Dono: TComponent; Servico: TServicoManual;
  const Inicial: TLancamentoManual): Integer;
var
  F: TEditorManual;
begin
  Result := 0;
  F := TEditorManual.CreateNew(Dono);
  try
    F.Servico := Servico;
    F.Dados := Inicial;
    F.Montar;
    if F.ShowModal=mrOk then Result := F.Salvo;
  finally
    F.Free;
  end;
end;

end.
