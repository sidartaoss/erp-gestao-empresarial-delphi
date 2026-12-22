unit uJanelasFinanceiras;

interface

uses System.Classes, uMovimentoFinanceiro, uLancamentoFinanceiro, uParcela;

function RevisarParcelas(Dono: TComponent; const D: TLancamentoManual;
  const Plano: TParcelas; const Pessoa, Operacao: string): Boolean;

function ConfirmarMovimento(Dono: TComponent; const Referencia,Pessoa,Acao,Resumo,
  Resultado,Observacao: string; Estorno: Boolean): Boolean;
procedure MostrarHistorico(Dono: TComponent; const Referencia, Pessoa: string;
  const Lista: TMovimentos);
function JustificarCancelamento(Dono: TComponent; const Referencia,Pessoa,Valores: string;
  out Motivo: string): Boolean;
function SolicitarMotivo(Dono: TComponent; const Referencia, Pessoa, Valores: string;
  out Motivo: string): Boolean;

implementation

uses System.RegularExpressions, Winapi.Windows, System.SysUtils, System.Types, System.UITypes,
  Vcl.Forms, Vcl.Controls, Vcl.Graphics, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.ComCtrls;

const
  Azul = $00503118;
  Fundo = $00F8F5F2;
  Vermelho = $002F249B;
  Tipos: array[0..8] of string = ('','GERACAO','BAIXA','ESTORNO','CANCELAMENTO','MIGRACAO','PARCIAL','ALTERACAO','MANUAL');
  Nomes: array[0..8] of string = ('Todas as movimentações','Geração','Quitação','Estorno','Cancelamento','Migração','Baixa parcial','Alteração','Cadastro manual');
  Cores: array[0..8] of TColor = (Azul,$00934D13,$004F6700,Vermelho,$00005A8C,$00645A50,$00005A8C,$00993377,$00934D13);

type
  TJanelaFinanceira = class(TForm)
  protected
    function Px(N: Integer): Integer;
    procedure Montar(const Nome, Referencia: string; Largura, Altura: Integer);
    function Rotulo(P: TWinControl; X,Y,W: Integer; const S: string): TLabel;
    function Botao(P: TWinControl; X,Y,W: Integer; const S: string; Codigo: Integer): TButton;
  end;

  THistoricoTitulo = class(TJanelaFinanceira)
  private
    Cliente: TLabel;
    Fechar: TButton;
    BR: TFormatSettings;
    Dados: TMovimentos;
    Visiveis: TArray<Integer>;
    Grade: TDrawGrid;
    Filtro: TComboBox;
    Titulo, Detalhe: TLabel;
    Texto: TMemo;
    procedure Ajustar(Sender: TObject);
    procedure Filtrar(Sender: TObject);
    procedure Selecionar(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure Atualizar(Linha: Integer);
    procedure Desenhar(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
    procedure Abrir(const Referencia, Pessoa: string; const Lista: TMovimentos);
  end;

  TJustificativa = class(TJanelaFinanceira)
  private
    Entrada: TMemo;
    Contador: TLabel;
    Continuar, Voltar: TButton;
    Cliente, ValoresTitulo, Aviso: TLabel;
    procedure Ajustar(Sender: TObject);
    procedure Contar(Sender: TObject);
    procedure Preparar(const Referencia, Pessoa, Valores: string);
  end;

function TJanelaFinanceira.Px(N: Integer): Integer;
begin
  Result := MulDiv(N,CurrentPPI,96);
end;

procedure TJanelaFinanceira.Montar(const Nome, Referencia: string; Largura, Altura: Integer);
var
  Cab: TPanel;
begin
  Caption := Nome;
  Position := poOwnerFormCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  Font.Color := Azul;
  Color := Fundo;
  // Crie a janela antes de consultar o DPI e dimensionar os controles.
  HandleNeeded;
  ClientHeight := Px(Altura);
  ClientWidth := Px(Largura);
  Constraints.MinWidth := Width;
  Constraints.MinHeight := Height;
  Cab := TPanel.Create(Self);
  Cab.Parent := Self;
  Cab.Align := alTop;
  Cab.Height := Px(44);
  Cab.ParentBackground := False;
  Cab.BevelOuter := bvNone;
  Cab.Color := Azul;
  Cab.Font.Color := clWhite;
  Cab.Font.Style := [fsBold];
  Cab.Caption := Referencia;
end;

function TJanelaFinanceira.Rotulo(P: TWinControl; X,Y,W: Integer; const S: string): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := P;
  Result.AutoSize := False;
  Result.ShowAccelChar := False;
  Result.SetBounds(Px(X),Px(Y),Px(W),Px(23));
  Result.EllipsisPosition := epEndEllipsis;
  Result.Caption := S;
  Result.Hint := S;
  Result.ShowHint := True;
end;

function TJanelaFinanceira.Botao(P: TWinControl; X,Y,W: Integer; const S: string; Codigo: Integer): TButton;
begin
  Result := TButton.Create(Self);
  Result.Parent := P;
  Result.SetBounds(Px(X),Px(Y),Px(W),Px(31));
  Result.Caption := S;
  Result.ModalResult := Codigo;
  Result.Cancel := Codigo=mrCancel;
end;

function IndiceTipo(const Tipo: string): Integer;
var
  I: Integer;
begin
  for I := 1 to High(Tipos) do
    if Tipo=Tipos[I] then Exit(I);
  Result := 0;
end;

procedure THistoricoTitulo.Desenhar(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
const
  Cabecalhos: array[0..5] of string = ('Data e hora','Operação','Principal (R$)','Juros (R$)','Valor (R$)','Saldo após (R$)');
var
  C: TCanvas;
  M: TMovimentoFinanceiro;
  S: string;
  I, Meio, Flags: Integer;
  R: TRect;
begin
  C := Grade.Canvas;
  C.Font.Assign(Grade.Font);
  C.Brush.Color := clWhite;
  if gdSelected in State then C.Brush.Color := $00FFEBDD;
  C.FillRect(Rect);
  R := Rect;
  Inc(R.Left,Px(7));
  Dec(R.Right,Px(7));
  Flags := DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX or DT_END_ELLIPSIS;
  if ACol>=2 then Flags := Flags or DT_RIGHT;
  if ARow=0 then
  begin
    S := Cabecalhos[ACol];
    C.Font.Style := [fsBold];
  end
  else
  begin
    if ARow>Length(Visiveis) then Exit;
    M := Dados[Visiveis[ARow-1]];
    case ACol of
      0: S := FormatDateTime('dd/mm/yyyy hh:nn:ss',M.DataHora);
      1: begin
        I := IndiceTipo(M.Tipo);
        S := Nomes[I];
        if I=0 then S := M.Tipo;
        C.Font.Style := [fsBold];
        C.Font.Color := Cores[I];
        C.Brush.Color := Cores[I];
        C.Pen.Color := Cores[I];
        Meio := (Rect.Top+Rect.Bottom) div 2;
        C.Ellipse(R.Left,Meio-Px(4),R.Left+Px(8),Meio+Px(4));
        Inc(R.Left,Px(14));
      end;
      2: if M.TemSaldo and ((M.Tipo='PARCIAL') or (M.Tipo='BAIXA') or (M.Tipo='ESTORNO')) then S := FormatCurr('#,##0.00',M.Amortizado,BR)
         else S := FormatCurr('#,##0.00',M.Principal,BR);
      3: S := FormatCurr('#,##0.00',M.Juros,BR);
      4: S := FormatCurr('#,##0.00',M.Valor,BR);
      5: if M.TemSaldo then S := FormatCurr('#,##0.00',M.Depois,BR) else S := '—';
    end;
  end;
  C.Brush.Style := bsClear;
  DrawText(C.Handle,PChar(S),Length(S),R,Flags);
  C.Brush.Style := bsSolid;
  C.Brush.Color := clWhite;
  C.Font.Assign(Grade.Font);
end;

function DetalhesVisuais(const Dados: string; const BR: TFormatSettings): string;
var
  Separador: Integer;
  function Bloco(const S: string): string;
  var
    M: TMatch;
    Operacao, Complemento: string;
    Valor: Currency;
  begin
    Result := S;
    M := TRegEx.Match(S,'(?s)^(?:Documento )?(.+?) \| ([PR]) \| Pessoa #(\d+) \| Emissao '+
      '(\d{4})-(\d\d)-(\d\d) \| Vencimento (\d{4})-(\d\d)-(\d\d) \| R\$ ([\d.]+) \| (.*)$');
    if not M.Success then Exit;
    if not TryStrToCurr(M.Groups[10].Value,Valor,TFormatSettings.Create('en-US')) then Exit;
    if M.Groups[2].Value='R' then Operacao := 'A receber • Cliente'
    else Operacao := 'A pagar • Fornecedor';
    Complemento := M.Groups[11].Value;
    if Complemento.EndsWith(' | ') then Delete(Complemento,Length(Complemento)-2,3);
    Result := M.Groups[1].Value+'    |    '+Operacao+' #'+M.Groups[3].Value+
      '    |    R$ '+FormatCurr('#,##0.00',Valor,BR)+sLineBreak+
      'Emissão '+M.Groups[6].Value+'/'+M.Groups[5].Value+'/'+M.Groups[4].Value+
      '    |    Vencimento '+M.Groups[9].Value+'/'+M.Groups[8].Value+'/'+M.Groups[7].Value;
    if Complemento<>'' then Result := Result+sLineBreak+Complemento;
  end;
begin
  Separador := Pos(sLineBreak+'Depois: Documento ',Dados);
  if Dados.StartsWith('Antes: ') and (Separador>0) then
    Result := 'ANTES'+sLineBreak+Bloco(Copy(Dados,8,Separador-8))+sLineBreak+sLineBreak+
      'DEPOIS'+sLineBreak+Bloco(Copy(Dados,Separador+Length(sLineBreak+'Depois: '),MaxInt))
  else Result := Bloco(Dados);
end;

procedure THistoricoTitulo.Atualizar(Linha: Integer);
var
  M: TMovimentoFinanceiro;
  I: Integer;
begin
  Titulo.Font.Color := Azul;
  Detalhe.Caption := '';
  Texto.Clear;
  if (Linha<1) or (Linha>Length(Visiveis)) then
  begin
    Titulo.Caption := 'Nenhuma movimentação para este filtro';
    Texto.Text := 'Escolha outra operação ou selecione Todas as movimentações.';
    Exit;
  end;
  M := Dados[Visiveis[Linha-1]];
  I := IndiceTipo(M.Tipo);
  Titulo.Font.Color := Cores[I];
  Titulo.Caption := Format('%s   |   Registro #%d   •   R$ %s',
    [Nomes[I],M.ID,FormatCurr('#,##0.00',M.Valor,BR)]);
  Detalhe.Caption := FormatDateTime('dd/mm/yyyy hh:nn:ss',M.DataHora);
  if M.Pagamento>0 then Detalhe.Caption := Detalhe.Caption +
    '   |   Pagamento em ' + FormatDateTime('dd/mm/yyyy',M.Pagamento);
  if M.Origem>0 then Detalhe.Caption := Detalhe.Caption +
    '   |   Estorno do registro #' + IntToStr(M.Origem);
  Texto.Font.Color := Azul;
  if M.Tipo='ESTORNO' then Texto.Text := 'Estorno da baixa #'+IntToStr(M.Origem)
  else if M.Motivo<>'' then Texto.Text := M.Motivo
  else if M.TemSaldo then Texto.Text := 'Valor do título R$ ' + FormatCurr('#,##0.00',M.Principal,BR)
  else Texto.Text := 'Principal R$ ' + FormatCurr('#,##0.00',M.Principal,BR) +
    '    |    Juros R$ ' + FormatCurr('#,##0.00',M.Juros,BR);
  if M.TemSaldo then
  begin
    Texto.Lines.Add(Format('Saldo principal antes R$ %.2f   |   Depois R$ %.2f',[M.Antes,M.Depois],BR));
    if M.Tipo='ESTORNO' then Texto.Lines.Add('Principal restabelecido R$ '+FormatCurr('#,##0.00',M.Amortizado,BR))
    else if (M.Tipo='BAIXA') or (M.Tipo='PARCIAL') then
      Texto.Lines.Add(Format('Amortização R$ %.2f   |   Juros pendentes R$ %.2f',[M.Amortizado,M.Pendente],BR));
  end;
  if M.Tipo='ESTORNO' then
  begin
    Texto.Lines.Add('');
    Texto.Lines.Add('Justificativa do estorno');
    Texto.Lines.Add(M.Motivo);
  end;
  if M.Detalhes<>'' then Texto.Lines.Add(DetalhesVisuais(M.Detalhes,BR));
  Texto.SelStart := 0;
end;

procedure THistoricoTitulo.Selecionar(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
begin
  Atualizar(ARow);
end;

procedure THistoricoTitulo.Filtrar(Sender: TObject);
var
  I,N: Integer;
begin
  N := 0;
  SetLength(Visiveis,Length(Dados));
  for I := 0 to High(Dados) do
    if (Filtro.ItemIndex=0) or (IndiceTipo(Dados[I].Tipo)=Filtro.ItemIndex) then
    begin
      Visiveis[N] := I;
      Inc(N);
    end;
  SetLength(Visiveis,N);
  if N=0 then Grade.RowCount := 2 else Grade.RowCount := N+1;
  Grade.Row := 1;
  Grade.TopRow := 1;
  Ajustar(nil);
  Grade.Invalidate;
  Atualizar(1);
end;

procedure THistoricoTitulo.Ajustar(Sender: TObject);
const
  Limites: array[0..6] of Integer = (0,20,38,54,67,82,100);
var
  I, W, Margem: Integer;
begin
  if (csDestroying in ComponentState) or (Grade=nil) then Exit;
  Margem := Px(14);
  Filtro.Left := Filtro.Parent.ClientWidth - Margem - Filtro.Width;
  Cliente.Width := Filtro.Left - 2*Margem;
  W := Texto.Parent.ClientWidth - 2*Margem;
  Texto.Width := W;
  Titulo.Width := W;
  Detalhe.Width := W;
  Fechar.Left := W + Margem - Fechar.Width;
  // A largura cliente já desconta a barra vertical quando presente.
  W := Grade.ClientWidth - Grade.ColCount*Grade.GridLineWidth - 2;
  if W<=0 then Exit;
  for I := 0 to Grade.ColCount-1 do
    Grade.ColWidths[I] := W*Limites[I+1] div 100 - W*Limites[I] div 100;
end;

procedure THistoricoTitulo.Abrir(const Referencia, Pessoa: string; const Lista: TMovimentos);
var
  Barra, Rodape: TPanel;
  I: Integer;
begin
  Dados := Copy(Lista,0,Length(Lista));
  for I := 0 to High(Dados) do
    if (Dados[I].Tipo='BAIXA') and Dados[I].TemSaldo and (Dados[I].Depois>0) then
      Dados[I].Tipo := 'PARCIAL'
    else if (Dados[I].Tipo='GERACAO') and (Dados[I].Detalhes<>'') then
      Dados[I].Tipo := 'MANUAL';
  BR := TFormatSettings.Create('pt-BR');
  Montar('Histórico financeiro',Referencia,880,520);
  Barra := TPanel.Create(Self);
  Barra.Parent := Self;
  Barra.Top := Px(46);
  Barra.Align := alTop;
  Barra.Height := Px(44);
  Barra.BevelOuter := bvNone;
  Barra.ShowCaption := False;
  Cliente := Rotulo(Barra,14,12,508,Pessoa);
  Cliente.Font.Style := [fsBold];
  Filtro := TComboBox.Create(Self);
  Filtro.Parent := Barra;
  Filtro.Style := csDropDownList;
  Filtro.SetBounds(Px(526),Px(9),Px(220),Px(26));
  for I := 0 to High(Nomes) do Filtro.Items.Add(Nomes[I]);
  Filtro.ItemIndex := 0;

  Rodape := TPanel.Create(Self);
  Rodape.Parent := Self;
  Rodape.Align := alBottom;
  Rodape.Height := Px(229);
  Rodape.BevelOuter := bvNone;
  Rodape.ShowCaption := False;
  Rodape.ParentBackground := False;
  Rodape.Color := Fundo;
  Titulo := Rotulo(Rodape,14,9,730,'');
  Titulo.Font.Size := 11;
  Titulo.Font.Style := [fsBold];
  Detalhe := Rotulo(Rodape,14,33,730,'');
  Texto := TMemo.Create(Self);
  Texto.Parent := Rodape;
  Texto.SetBounds(Px(14),Px(57),Px(732),Px(121));
  Texto.ReadOnly := True;
  Texto.ScrollBars := ssVertical;
  Rotulo(Rodape,14,192,450,'Movimentações mais recentes primeiro');
  Fechar := Botao(Rodape,642,187,104,'Fechar',mrCancel);

  Grade := TDrawGrid.Create(Self);
  Grade.Parent := Self;
  Grade.Align := alClient;
  Grade.FixedCols := 0;
  Grade.ColCount := 6;
  Grade.FixedRows := 1;
  Grade.Options := [goHorzLine,goRowSelect];
  Grade.DefaultDrawing := False;
  Grade.DefaultRowHeight := Px(27);
  Grade.ScrollBars := ssVertical;
  OnResize := Ajustar;
  OnShow := Ajustar;
  Grade.OnDrawCell := Desenhar;
  Grade.OnSelectCell := Selecionar;
  Filtro.OnChange := Filtrar;
  Filtrar(nil);
  ActiveControl := Grade;
  ShowModal;
end;

procedure TJustificativa.Ajustar(Sender: TObject);
var
  W: Integer;
begin
  if (csDestroying in ComponentState) or (Voltar=nil) then Exit;
  W := ClientWidth - 2*Px(16);
  Cliente.Width := W;
  ValoresTitulo.Width := W;
  Aviso.Width := W;
  Entrada.Width := W;
  Contador.Left := ClientWidth - Px(16) - Contador.Width;
  Voltar.Left := ClientWidth - Px(16) - Voltar.Width;
  Continuar.Left := Voltar.Left - Px(12) - Continuar.Width;
end;

procedure TJustificativa.Contar(Sender: TObject);
begin
  Contador.Caption := Format('%d / 250',[Length(Entrada.Text)]);
  Continuar.Enabled := (Trim(Entrada.Text)<>'') and (Length(Entrada.Text)<=250);
  if Length(Entrada.Text)>=250 then Contador.Font.Color := Vermelho
  else Contador.Font.Color := Azul;
end;

procedure TJustificativa.Preparar(const Referencia, Pessoa, Valores: string);
begin
  BorderStyle := bsDialog;
  Montar('Justificativa do estorno',Referencia,610,320);
  Cliente := Rotulo(Self,16,56,578,Pessoa);
  Cliente.Font.Style := [fsBold];
  ValoresTitulo := Rotulo(Self,16,82,578,Valores);
  Rotulo(Self,16,116,430,'Justificativa obrigatória').Font.Style := [fsBold];
  Contador := Rotulo(Self,474,116,120,'');
  Contador.Alignment := taRightJustify;
  Entrada := TMemo.Create(Self);
  Entrada.Parent := Self;
  Entrada.SetBounds(Px(16),Px(141),Px(578),Px(86));
  Entrada.ScrollBars := ssVertical;
  Entrada.MaxLength := 250;
  Entrada.WantReturns := True;
  Aviso := Rotulo(Self,16,238,578,'O estorno desfaz a última baixa no ERP e não movimenta a conta bancária.');
  Continuar := Botao(Self,324,274,154,'Revisar estorno',mrOk);
  Voltar := Botao(Self,490,274,104,'Voltar',mrCancel);
  OnResize := Ajustar;
  OnShow := Ajustar;
  Ajustar(nil);
  Entrada.OnChange := Contar;
  Contar(nil);
  ActiveControl := Entrada;
end;

function RevisarParcelas(Dono: TComponent; const D: TLancamentoManual;
  const Plano: TParcelas; const Pessoa, Operacao: string): Boolean;
var
  F: TJanelaFinanceira;
  Lista: TListView;
  Item: TListItem;
  Acao: string;
  I: Integer;
  BR: TFormatSettings;
  Voltar: TButton;
  procedure Coluna(const Nome: string; W: Integer; Alinhar: TAlignment);
  begin
    with Lista.Columns.Add do
    begin
      Caption := Nome;
      Width := F.Px(W);
      Alignment := Alinhar;
    end;
  end;
begin
  BR := TFormatSettings.Create('pt-BR');
  if D.ID=0 then Acao := 'Salvar lançamento' else Acao := 'Alterar todo o grupo';
  F := TJanelaFinanceira.CreateNew(Dono);
  try
    F.BorderStyle := bsDialog;
    F.Montar(Acao,Operacao+'    |    '+D.Documento,610,390);
    F.Rotulo(F,16,54,578,Pessoa).Font.Style := [fsBold];
    F.Rotulo(F,16,80,578,D.Descricao);
    Lista := TListView.Create(F);
    Lista.Parent := F;
    Lista.SetBounds(F.Px(16),F.Px(107),F.Px(578),F.Px(180));
    Lista.ViewStyle := vsReport;
    Lista.ReadOnly := True;
    Lista.RowSelect := True;
    Lista.ColumnClick := False;
    Coluna('Parcela',80,taLeftJustify);
    Coluna('Documento',184,taLeftJustify);
    Coluna('Vencimento',112,taLeftJustify);
    Coluna('Valor (R$)',174,taRightJustify);
    for I := 0 to High(Plano) do
    begin
      Item := Lista.Items.Add;
      Item.Caption := Format('%d/%d',[I+1,Length(Plano)]);
      Item.SubItems.Add(D.Numero(I+1));
      Item.SubItems.Add(FormatDateTime('dd/mm/yyyy',Plano[I].Vencimento,BR));
      Item.SubItems.Add(FormatCurr('#,##0.00',Plano[I].Valor,BR));
    end;
    with F.Rotulo(F,16,301,578,'Total   R$ '+FormatCurr('#,##0.00',D.Plano.Total,BR)) do
    begin
      Font.Style := [fsBold];
      Font.Color := $004F6700;
      Alignment := taRightJustify;
    end;
    F.Botao(F,262,342,200,Acao,mrOk);
    Voltar := F.Botao(F,474,342,120,'Voltar',mrCancel);
    Voltar.Cancel := True;
    F.ActiveControl := Voltar;
    Result := F.ShowModal=mrOk;
  finally
    F.Free;
  end;
end;

function ConfirmarMovimento(Dono: TComponent; const Referencia,Pessoa,Acao,Resumo,
  Resultado,Observacao: string; Estorno: Boolean): Boolean;
var
  Tela: TJanelaFinanceira;
  Nota: TMemo;
  Voltar: TButton;
  Destaque: TLabel;
begin
  Tela := TJanelaFinanceira.CreateNew(Dono);
  try
    Tela.BorderStyle := bsDialog;
    Tela.Montar(Acao,Referencia,610,310);
    Tela.Rotulo(Tela,16,56,578,Pessoa).Font.Style := [fsBold];
    Tela.Rotulo(Tela,16,85,578,Resumo);
    Destaque := Tela.Rotulo(Tela,16,113,578,Resultado);
    Destaque.Font.Style := [fsBold];
    if Estorno then Destaque.Font.Color := Vermelho
    else Destaque.Font.Color := $004F6700;
    Nota := TMemo.Create(Tela);
    Nota.Parent := Tela;
    Nota.SetBounds(Tela.Px(16),Tela.Px(146),Tela.Px(578),Tela.Px(102));
    Nota.ReadOnly := True;
    Nota.ScrollBars := ssVertical;
    Nota.Text := Observacao;
    Tela.Botao(Tela,262,262,200,Acao,mrOk).Default := False;
    Voltar := Tela.Botao(Tela,474,262,120,'Voltar',mrCancel);
    Voltar.Cancel := True;
    Tela.ActiveControl := Voltar;
    Result := Tela.ShowModal=mrOk;
  finally
    Tela.Free;
  end;
end;

procedure MostrarHistorico(Dono: TComponent; const Referencia, Pessoa: string;
  const Lista: TMovimentos);
var
  Tela: THistoricoTitulo;
begin
  Tela := THistoricoTitulo.CreateNew(Dono);
  try
    Tela.Abrir(Referencia,Pessoa,Lista);
  finally
    Tela.Free;
  end;
end;

function JustificarCancelamento(Dono: TComponent; const Referencia,Pessoa,Valores: string;
  out Motivo: string): Boolean;
var
  Tela: TJustificativa;
begin
  Tela := TJustificativa.CreateNew(Dono);
  try
    Tela.Preparar(Referencia,Pessoa,Valores);
    Tela.Caption := 'Justificativa do cancelamento';
    Tela.Aviso.Caption := 'O cancelamento mantém o histórico e afeta todas as parcelas deste lançamento.';
    Tela.Continuar.Caption := 'Revisar';
    Result := Tela.ShowModal=mrOk;
    if Result then Motivo := Trim(Tela.Entrada.Text);
  finally
    Tela.Free;
  end;
end;

function SolicitarMotivo(Dono: TComponent; const Referencia, Pessoa, Valores: string;
  out Motivo: string): Boolean;
var
  Tela: TJustificativa;
begin
  Tela := TJustificativa.CreateNew(Dono);
  try
    Tela.Preparar(Referencia,Pessoa,Valores);
    Result := Tela.ShowModal=mrOk;
    if Result then Motivo := Trim(Tela.Entrada.Text);
  finally
    Tela.Free;
  end;
end;

end.
