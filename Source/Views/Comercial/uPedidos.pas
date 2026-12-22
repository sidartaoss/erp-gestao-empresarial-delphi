unit uPedidos;

interface

uses
  uEstornoFinanceiroService, uParcela, uParcelamentoService, uFinanceiroService, uPedidoService, uItemVenda, System.Classes, System.SysUtils, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Graphics, FireDAC.Comp.Client;

type
  TfrmPedidos = class(TForm)
    PainelFinanceiro: TPanel;
    lblVenda: TLabel;
    lblRecebido: TLabel;
    lblSaldo: TLabel;
    ValorVenda: TLabel;
    ValorRecebido: TLabel;
    ValorSaldo: TLabel;
    ParcelasPagas: TLabel;
    PercentualPago: TLabel;
    Progresso: TProgressBar;
    btnGerar: TButton;
    btnTitulos: TButton;
    lblBusca: TLabel;
    Busca: TEdit;
    lblFiltro: TLabel;
    Filtro: TComboBox;
    De: TDateTimePicker;
    Ate: TDateTimePicker;
    lblDe: TLabel;
    lblAte: TLabel;
    Resumo: TLabel;
    NomeCliente: TEdit;
    DataPedido: TEdit;
    Limpar: TButton;
    Buscar: TButton;
    Novo: TButton;
    Pedidos: TListView;
    Titulo: TLabel;
    lblCliente: TLabel;
    Cliente: TComboBox;
    lblEmissao: TLabel;
    Emissao: TDateTimePicker;
    lblObs: TLabel;
    Obs: TEdit;
    lblProduto: TLabel;
    Produto: TComboBox;
    lblQtd: TLabel;
    Qtd: TEdit;
    lblPreco: TLabel;
    Preco: TEdit;
    Adicionar: TButton;
    Ajustar: TButton;
    Remover: TButton;
    Itens: TListView;
    Ajuda: TLabel;
    Total: TLabel;
    Editar: TButton;
    Confirmar: TButton;
    CancelarPedido: TButton;
    Salvar: TButton;
    Desfazer: TButton;
    Fechar: TButton;
    procedure FinanceiroClick(Sender: TObject);
    procedure Iniciar(Sender: TObject);
    procedure AoExibir(Sender: TObject);
    procedure BuscaKeyPress(Sender: TObject; var Key: Char);
    procedure BuscarClick(Sender: TObject);
    procedure SelecionarPedido(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure NovoClick(Sender: TObject);
    procedure EditarClick(Sender: TObject);
    procedure EscolherProduto(Sender: TObject);
    procedure AdicionarClick(Sender: TObject);
    procedure AjustarClick(Sender: TObject);
    procedure RemoverClick(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure DesfazerClick(Sender: TObject);
    procedure SituacaoClick(Sender: TObject);
    procedure FecharClick(Sender: TObject);
    procedure ConfirmarSaida(Sender: TObject; var CanClose: Boolean);
    procedure LimparClick(Sender: TObject);
    procedure PintarSituacao(Sender: TCustomListView; Item: TListItem;
      SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
  public
    Servico: IPedidoService;
    Financeiro: IPedidoFinanceiroService;
    Titulos: IFinanceiroService;
    Movimentos: IEstornoFinanceiroService;
  private
    FID, FVersao, FAlterando: Integer;
    FSituacao: string;
    FCarregando, FEditando: Boolean;
    FBR: TFormatSettings;
    FLinhas: TArray<TItemVenda>;
    FSiglas: TArray<string>;
    FPrecos: TArray<Currency>;
    function Consulta: TFDQuery;
    function Numero(E: TEdit; Casas: Integer; Maximo: Currency): Currency;
    procedure Listar(Selecionar: Integer);
    procedure Exibir(ID: Integer);
    procedure MostrarFinanceiro(const Dados: TResumoRecebiveis; Estado: TEstadoRecebiveis);
    procedure ModoEdicao(Ativo: Boolean);
    procedure CarregarOpcoes;
    procedure LimparItem;
    procedure MostrarItens;
    procedure Atualizar(const Estado: string);
    procedure Recarregar(ID: Integer);
  end;

implementation

uses
  uGerarFinanceiro, uGestaoTitulos, uPedido, uPedidoRepository, uConfirmacao, Winapi.Windows, Winapi.CommCtrl, System.Types, System.UITypes, Vcl.Dialogs, Data.DB, FireDAC.Stan.Param, uDMConexao;

{$R *.dfm}

function TfrmPedidos.Consulta: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := DataModule2.FDConnection1;
end;

function CorEstado(const Estado: string): TColor;
begin
  if Estado='CANCELADO' then Result := $002323AD
  else if Estado='CONFIRMADO' then Result := $00436906
  else if Estado='RASCUNHO' then Result := $00005686
  else Result := $0048311A;
end;

const
  CorFinanceiro: array[TEstadoRecebiveis] of TColor =
    ($00685E55, $00A3580B, $000060AC, $00436906, $002323AD);

function Indicador(Estado: TEstadoRecebiveis): string;
begin
  Result := '● ' + DescricaoFinanceira[Estado];
end;

procedure TfrmPedidos.PintarSituacao(Sender: TCustomListView; Item: TListItem;
  SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
const
  ColFinanceiro = 4;
var
  Celula: TRect;
  DC: HDC;
  Salvo: Integer;
  Texto: string;
  Fonte: TFont;
begin
  DefaultDraw := True;
  if (SubItem <> ColFinanceiro) or (Item.SubItems.Count < ColFinanceiro) then Exit;
  Celula := Default(TRect);
  Celula.Left := LVIR_BOUNDS;
  Celula.Top := ColFinanceiro;
  if SendMessage(Pedidos.Handle, LVM_GETSUBITEMRECT, Item.Index, LPARAM(@Celula)) = 0 then Exit;
  Texto := Item.SubItems[ColFinanceiro-1];
  DC := Pedidos.Canvas.Handle;
  Salvo := SaveDC(DC);
  if Salvo = 0 then Exit;
  Fonte := TFont.Create;
  try
    // A fonte temporária e a região de desenho ficam restritas a esta célula.
    IntersectClipRect(DC, Celula.Left, Celula.Top, Celula.Right, Celula.Bottom);
    Fonte.Assign(Pedidos.Font);
    Fonte.Style := [fsBold];
    for var E := Low(TEstadoRecebiveis) to High(TEstadoRecebiveis) do
      if Texto = Indicador(E) then
      begin
        Fonte.Color := CorFinanceiro[E];
        Break;
      end;
    SelectObject(DC, Fonte.Handle);
    SetTextColor(DC, ColorToRGB(Fonte.Color));
    SetBkMode(DC, TRANSPARENT);
    Inc(Celula.Left, MulDiv(5, CurrentPPI, 96));
    Winapi.Windows.DrawText(DC, PChar(Texto), Length(Texto), Celula,
      DT_LEFT or DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX or DT_END_ELLIPSIS);
    DefaultDraw := False;
  finally
    RestoreDC(DC, Salvo);
    Fonte.Free;
  end;
end;

procedure TfrmPedidos.LimparClick(Sender: TObject);
begin
  Recarregar(FID);
end;

procedure TfrmPedidos.Iniciar(Sender: TObject);
  procedure AlinharUltima(Lista: TListView);
  var
    Formato: TLVColumn;
  begin
    // Aplica o formato nativo depois de inserir a ultima coluna no Windows.
    Formato := Default(TLVColumn);
    Formato.mask := LVCF_FMT;
    Formato.fmt := LVCFMT_RIGHT;
    SendMessage(Lista.Handle,LVM_SETCOLUMN,Lista.Columns.Count-1,LPARAM(@Formato));
  end;
  procedure Coluna(Lista: TListView; const Texto: string; Pixels: Integer;
    Alinhamento: TAlignment = taLeftJustify);
  var
    C: TListColumn;
  begin
    C := Lista.Columns.Add;
    C.Caption := Texto;
    C.Width := MulDiv(Pixels,CurrentPPI,96);
    C.Alignment := Alinhamento;
  end;
begin
  FBR := TFormatSettings.Create('pt-BR');
  FBR.DecimalSeparator := ',';
  FBR.ThousandSeparator := '.';
  FBR.DateSeparator := '/';
  De.Date := Date;
  Ate.Date := Date;
  De.Checked := False;
  Ate.Checked := False;
  Filtro.Items.AddStrings(['Todas','Rascunho','Confirmado','Cancelado']);
  Filtro.ItemIndex := 0;
  Coluna(Pedidos,'Pedido',64);
  Coluna(Pedidos,'Emissão',100);
  Coluna(Pedidos,'Cliente',226);
  Coluna(Pedidos,'Situação',137);
  Coluna(Pedidos,'Financeiro',196);
  Coluna(Pedidos,'Itens',51,taRightJustify);
  Coluna(Pedidos,'Total (R$)',119,taRightJustify);
  Coluna(Itens,'Item',56);
  Coluna(Itens,'Código / Produto',404);
  Coluna(Itens,'Quantidade',122,taRightJustify);
  Coluna(Itens,'Unitário (R$)',145,taRightJustify);
  Coluna(Itens,'Subtotal (R$)',160,taRightJustify);
  AlinharUltima(Pedidos);
  AlinharUltima(Itens);
end;

procedure TfrmPedidos.AoExibir(Sender: TObject);
begin
  // O menu injeta os serviços após Create e antes de ShowModal.
  if (Servico = nil) or (Financeiro = nil) or (Titulos = nil) then
    raise Exception.Create('Serviços de pedidos e financeiro não inicializados.');
  Listar(0);
end;

procedure TfrmPedidos.Listar(Selecionar: Integer);
var
  Q: TFDQuery;
  L, Alvo: TListItem;
  ID: Integer;
begin
  if not TPedido.PeriodoValido(De.Checked, Ate.Checked, De.Date, Ate.Date) then
  begin
    ShowMessage('A data inicial de emissão deve ser anterior ou igual à data final.');
    De.SetFocus;
    Exit;
  end;
  Q := Consulta;
  FCarregando := True;
  Pedidos.Items.BeginUpdate;
  try
    Pedidos.Items.Clear;
    Alvo := nil;
    ListarPedidos(Q, Busca.Text, Filtro.Text, Filtro.ItemIndex > 0,
      De.Checked, Ate.Checked, De.Date, Ate.Date);
    while not Q.Eof do
    begin
      L := Pedidos.Items.Add;
      L.Caption := Q.FieldByName('ID').AsString;
      L.SubItems.Add(FormatDateTime('dd/mm/yyyy',Q.FieldByName('EMISSAO').AsDateTime,FBR));
      L.SubItems.Add(Q.FieldByName('CLIENTE').AsString);
      L.SubItems.Add(Q.FieldByName('SITUACAO').AsString);
      L.SubItems.Add(Indicador(EstadoFinanceiro(Q.FieldByName('FIN_QTD').AsInteger,
        Q.FieldByName('FIN_BAIXAS').AsInteger,Q.FieldByName('FIN_CANCELADOS').AsInteger,Q.FieldByName('FIN_PARCIAIS').AsInteger)));
      L.SubItems.Add(Q.FieldByName('ITENS').AsString);
      L.SubItems.Add(FormatFloat('#,##0.00',Q.FieldByName('TOTAL').AsCurrency,FBR));
      if (Alvo=nil) or (Q.FieldByName('ID').AsInteger=Selecionar) then Alvo := L;
      Q.Next;
    end;
    ID := 0;
    if Assigned(Alvo) then
    begin
      Alvo.Selected := True;
      Alvo.Focused := True;
      Alvo.MakeVisible(False);
      ID := StrToInt(Alvo.Caption);
    end;
  finally
    Pedidos.Items.EndUpdate;
    FCarregando := False;
    Q.Free;
  end;
  Exibir(ID);
end;

procedure TfrmPedidos.SelecionarPedido(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  if Selected and not FCarregando and not FEditando and not (csDestroying in ComponentState) then
    Exibir(StrToInt(Item.Caption));
end;

procedure TfrmPedidos.BuscaKeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then
  begin
    Key := #0;
    Listar(0);
  end;
end;

procedure TfrmPedidos.BuscarClick(Sender: TObject);
begin
  Listar(0);
end;

procedure TfrmPedidos.Exibir(ID: Integer);
var
  Q: TFDQuery;
  Linha: TItemVenda;
begin
  FID := 0;
  FVersao := 0;
  FSituacao := '';
  FLinhas := nil;
  Obs.Clear;
  Cliente.Clear;
  Produto.Clear;
  Emissao.Date := Date;
  if ID>0 then
  begin
    Q := Consulta;
    try
      // Uma consulta evita misturar cabecalho e itens de versoes diferentes.
      AbrirPedido(Q, ID);
      if not Q.IsEmpty then
      begin
        FID := ID;
        FVersao := Q.FieldByName('VERSAO').AsInteger;
        FSituacao := Q.FieldByName('SITUACAO').AsString;
        Cliente.Items.AddObject(Q.FieldByName('NOME_RAZAO').AsString,
          TObject(NativeInt(Q.FieldByName('CLIENTE_ID').AsInteger)));
        Cliente.ItemIndex := 0;
        Emissao.Date := Q.FieldByName('EMISSAO').AsDateTime;
        Obs.Text := Q.FieldByName('OBSERVACAO').AsString;
        while not Q.Eof do
        begin
          if not Q.FieldByName('PRODUTO_ID').IsNull then
          begin
            Linha.ProdutoID := Q.FieldByName('PRODUTO_ID').AsInteger;
            Linha.Descricao := Q.FieldByName('CODIGO').AsString+' - '+Q.FieldByName('DESCRICAO').AsString;
            Linha.Sigla := Q.FieldByName('SIGLA').AsString;
            Linha.Quantidade := Q.FieldByName('QUANTIDADE').AsCurrency;
            Linha.Unitario := Q.FieldByName('PRECO_UNITARIO').AsCurrency;
            SetLength(FLinhas,Length(FLinhas)+1);
            FLinhas[High(FLinhas)] := Linha;
          end;
          Q.Next;
        end;
      end;
    finally
      Q.Free;
    end;
  end;
  ModoEdicao(False);
  MostrarItens;
end;

procedure TfrmPedidos.FinanceiroClick(Sender: TObject);
var
  Plano: TPlanoVenda;
  Tela: TfrmGestaoTitulos;
begin
  if FEditando or (FID<=0) then Exit;
  try
    if Sender=btnGerar then
    begin
      Plano := Default(TPlanoVenda);
      Plano.Pedido := FID;
      Plano.Emissao := Trunc(Emissao.Date);
      Plano.Total := TPedido.Total(FLinhas);
      if GerarFinanceiro(Self,Plano,NomeCliente.Text,Financeiro) then
        ShowMessage('Títulos gerados. Use Consultar títulos para conferir as parcelas.');
    end
    else
    begin
      Tela := TfrmGestaoTitulos.Create(Self);
      try
        Tela.Servico := Titulos;
        Tela.Movimentos := Movimentos;
        Tela.cbOperacao.ItemIndex := 2;
        Tela.cbOrigem.ItemIndex := 2;
        Tela.edPedido.Text := IntToStr(FID);
        Tela.ShowModal;
      finally
        Tela.Free;
      end;
    end;
  finally
    Exibir(FID);
  end;
end;

procedure TfrmPedidos.MostrarFinanceiro(const Dados: TResumoRecebiveis; Estado: TEstadoRecebiveis);
begin
  ValorVenda.Caption := 'R$ '+FormatFloat('#,##0.00',TPedido.Total(FLinhas),FBR);
  ValorRecebido.Caption := 'R$ '+FormatFloat('#,##0.00',Dados.Recebido,FBR);
  ValorSaldo.Caption := 'R$ '+FormatFloat('#,##0.00',Dados.Saldo,FBR);
  ParcelasPagas.Font.Color := CorFinanceiro[Estado];
  Progresso.Position := Round(Dados.Percentual*100);
  PercentualPago.Caption := FormatFloat('0.00',Dados.Percentual,FBR)+'%';
  ParcelasPagas.Caption := Format('Quitadas %d/%d  •  Parciais %d',[Dados.Baixados,Dados.Quantidade,Dados.Parciais]);
  if Estado in [erNaoGerado,erCancelado] then
  begin
    ParcelasPagas.Caption := Indicador(Estado);
    PercentualPago.Caption := '';
    if Estado=erNaoGerado then
    begin
      ValorRecebido.Caption := '—';
      ValorSaldo.Caption := '—';
    end;
  end;
  if Assigned(Pedidos.Selected) and (Pedidos.Selected.SubItems.Count>=4) and
     (Pedidos.Selected.Caption=IntToStr(FID)) and (Pedidos.Selected.SubItems[3]<>Indicador(Estado)) then
    Pedidos.Selected.SubItems[3] := Indicador(Estado);
end;

procedure TfrmPedidos.ModoEdicao(Ativo: Boolean);
var
  EstadoFin: TEstadoRecebiveis;
begin
  var Dados := Default(TResumoRecebiveis);
  PainelFinanceiro.Visible := not Ativo and (FID>0);
  Total.Visible := not PainelFinanceiro.Visible;
  if PainelFinanceiro.Visible then Dados := Financeiro.Resumo(FID);
  EstadoFin := EstadoFinanceiro(Dados.Quantidade,Dados.Baixados,Dados.Cancelados,Dados.Parciais);
  if PainelFinanceiro.Visible then MostrarFinanceiro(Dados,EstadoFin);
  Salvar.Visible := Ativo;
  Desfazer.Visible := Ativo;
  btnGerar.Visible := not Ativo;
  btnTitulos.Visible := not Ativo;
  btnGerar.Enabled := PodeGerarFinanceiro(FSituacao,EstadoFin);
  btnTitulos.Enabled := (FID>0) and (EstadoFin<>erNaoGerado);
  FEditando := Ativo;
  Busca.Enabled := not Ativo;
  Filtro.Enabled := not Ativo;
  Buscar.Enabled := not Ativo;
  Pedidos.Enabled := not Ativo;
  Novo.Enabled := not Ativo;
  Editar.Enabled := not Ativo and (FID > 0) and PodeAlterarPedido(FSituacao, 'RASCUNHO', FID, Length(FLinhas));
  Confirmar.Enabled := not Ativo and PodeAlterarPedido(FSituacao, 'CONFIRMADO', FID, Length(FLinhas));
  CancelarPedido.Enabled := not Ativo and not Dados.TemBaixa and PodeAlterarPedido(FSituacao, 'CANCELADO', FID, Length(FLinhas));
  De.Enabled := not Ativo;
  Ate.Enabled := not Ativo;
  Limpar.Enabled := not Ativo;
  Cliente.Visible := Ativo;
  Emissao.Visible := Ativo;
  NomeCliente.Visible := not Ativo;
  DataPedido.Visible := not Ativo;
  NomeCliente.Text := Cliente.Text;
  if FID>0 then DataPedido.Text := FormatDateTime('dd/mm/yyyy',Emissao.Date,FBR)
  else DataPedido.Clear;
  Obs.ReadOnly := not Ativo;
  lblProduto.Visible := Ativo;
  lblQtd.Visible := Ativo;
  lblPreco.Visible := Ativo;
  Produto.Visible := Ativo;
  Qtd.Visible := Ativo;
  Preco.Visible := Ativo;
  Adicionar.Visible := Ativo;
  Ajustar.Visible := Ativo;
  Remover.Visible := Ativo;
  if Ativo then Itens.Top := Adicionar.Top + Adicionar.Height + MulDiv(12,CurrentPPI,96)
  else Itens.Top := Obs.Top + Obs.Height + MulDiv(16,CurrentPPI,96);
  if PainelFinanceiro.Visible then
    Itens.Height := PainelFinanceiro.Top - Itens.Top - MulDiv(10,CurrentPPI,96)
  else Itens.Height := Total.Top - Itens.Top - MulDiv(10,CurrentPPI,96);
  Salvar.Enabled := Ativo;
  Desfazer.Enabled := Ativo;
  LimparItem;
  if FID>0 then Titulo.Caption := Format('Pedido %d  |  %s',[FID,FSituacao])
  else if Ativo then Titulo.Caption := 'Novo pedido'
  else Titulo.Caption := 'Nenhum pedido encontrado';
  Titulo.Font.Color := CorEstado(FSituacao);
  if Ativo then Ajuda.Caption := 'Adicione os itens e salve o rascunho. Para alterar uma linha, use duplo clique.'
  else if FSituacao='RASCUNHO' then Ajuda.Caption := 'Confira os itens. Após confirmar, o pedido ficará bloqueado para edição.'
  else if Dados.TemBaixa then Ajuda.Caption := 'Financeiro: '+DescricaoFinanceira[EstadoFin]+'   |   Cancelamento bloqueado por baixa.'
  else if FSituacao='CONFIRMADO' then Ajuda.Caption := 'Financeiro: '+DescricaoFinanceira[EstadoFin]+'   |   Pedido confirmado e bloqueado para edição.'
  else if FSituacao='CANCELADO' then Ajuda.Caption := 'Financeiro: '+DescricaoFinanceira[EstadoFin]+'   |   Pedido cancelado. Apenas consulta.'
  else Ajuda.Caption := 'Nenhum pedido encontrado. Revise os filtros ou clique em Novo pedido.';
end;

procedure TfrmPedidos.CarregarOpcoes;
var
  Q: TFDQuery;
  Atual: TObject;
begin
  Atual := nil;
  if Cliente.ItemIndex>=0 then Atual := Cliente.Items.Objects[Cliente.ItemIndex];
  Cliente.Clear;
  Produto.Clear;
  FPrecos := nil;
  Q := Consulta;
  try
    AbrirClientes(Q);
    while not Q.Eof do
    begin
      Cliente.Items.AddObject(Q.Fields[1].AsString+' - '+Q.Fields[2].AsString,
        TObject(NativeInt(Q.Fields[0].AsInteger)));
      Q.Next;
    end;
    Cliente.ItemIndex := Cliente.Items.IndexOfObject(Atual);
    Q.Close;
    AbrirProdutos(Q);
    Q.FetchAll;
    SetLength(FSiglas,Q.RecordCount);
    SetLength(FPrecos,Q.RecordCount);
    while not Q.Eof do
    begin
      Produto.Items.AddObject(Q.Fields[1].AsString+' - '+Q.Fields[2].AsString,
        TObject(NativeInt(Q.Fields[0].AsInteger)));
      FSiglas[Produto.Items.Count-1] := Q.Fields[4].AsString;
      FPrecos[Produto.Items.Count-1] := Q.Fields[3].AsCurrency;
      Q.Next;
    end;
  finally
    Q.Free;
  end;
  ModoEdicao(True);
  Cliente.SetFocus;
end;

procedure TfrmPedidos.NovoClick(Sender: TObject);
begin
  Pedidos.ItemIndex := -1;
  Exibir(0);
  CarregarOpcoes;
end;

procedure TfrmPedidos.EditarClick(Sender: TObject);
begin
  if Editar.Enabled then CarregarOpcoes;
end;

procedure TfrmPedidos.LimparItem;
begin
  FAlterando := -1;
  Produto.ItemIndex := -1;
  Qtd.Text := '1';
  Preco.Clear;
  Adicionar.Caption := 'Adicionar';
  Ajustar.Caption := 'Alterar';
  Remover.Enabled := FEditando;
end;

procedure TfrmPedidos.EscolherProduto(Sender: TObject);
begin
  if Produto.ItemIndex>=0 then
    Preco.Text := FormatFloat('0.00',FPrecos[Produto.ItemIndex],FBR);
end;

function TfrmPedidos.Numero(E: TEdit; Casas: Integer; Maximo: Currency): Currency;
var
  S: string;
  C: Char;
  P: Integer;
begin
  S := StringReplace(Trim(E.Text),'.',',',[rfReplaceAll]);
  P := Pos(',',S);
  for C in S do
    if not CharInSet(C,['0'..'9',',']) then
      raise EArgumentException.Create('Informe um número positivo sem separador de milhar.');
  if ((P>0) and ((P=1) or (P=Length(S)) or (Length(S)-P>Casas))) or
     not TryStrToCurr(S,Result,FBR) or (Result>Maximo) then
    raise EArgumentException.Create(Format('Confira o valor. Use até %d casas decimais.',[Casas]));
end;

procedure TfrmPedidos.MostrarItens;
var
  L: TListItem;
  Linha: TItemVenda;
  Soma: Currency;
  Codigos, Unidades: TStringList;
  Quantidades: TArray<Currency>;
  I: Integer;
  Texto: string;
begin
  Soma := TPedido.Total(FLinhas);
  Codigos := TStringList.Create;
  Codigos.Sorted := True;
  Codigos.Duplicates := dupIgnore;
  Unidades := TStringList.Create;
  SetLength(Quantidades,Length(FLinhas));
  Itens.Items.BeginUpdate;
  try
    Itens.Items.Clear;
    for Linha in FLinhas do
    begin
      Codigos.Add(IntToStr(Linha.ProdutoID));
      I := Unidades.IndexOf(Linha.Sigla);
      if I<0 then I := Unidades.Add(Linha.Sigla);
      Quantidades[I] := Quantidades[I] + Linha.Quantidade;
      L := Itens.Items.Add;
      L.Caption := IntToStr(L.Index+1);
      L.SubItems.Add(Linha.Descricao);
      L.SubItems.Add(FormatFloat('0.###',Linha.Quantidade,FBR)+' '+Linha.Sigla);
      L.SubItems.Add(FormatFloat('#,##0.00',Linha.Unitario,FBR));
      L.SubItems.Add(FormatFloat('#,##0.00',Linha.Subtotal,FBR));
    end;
    Texto := Format('Produtos distintos: %d',[Codigos.Count]);
    for I := 0 to Unidades.Count-1 do
      Texto := Texto+'    |    '+FormatFloat('#,##0.###',Quantidades[I],FBR)+' '+Unidades[I];
    Resumo.Caption := Texto;
    Resumo.Hint := Texto;
    Total.Caption := 'Total   R$ '+FormatFloat('#,##0.00',Soma,FBR);
  finally
    Unidades.Free;
    Codigos.Free;
    Itens.Items.EndUpdate;
  end;
end;

procedure TfrmPedidos.AdicionarClick(Sender: TObject);
var
  Linha: TItemVenda;
begin
  if Produto.ItemIndex<0 then
  begin
    ShowMessage('Selecione um produto ativo.');
    Exit;
  end;
  try
    Linha.ProdutoID := Integer(NativeInt(Produto.Items.Objects[Produto.ItemIndex]));
    Linha.Descricao := Produto.Text;
    Linha.Sigla := FSiglas[Produto.ItemIndex];
    Linha.Quantidade := Numero(Qtd,3,999999999.999);
    Linha.Unitario := Numero(Preco,2,9999999999999.99);
    TotalComItem(FLinhas, Linha, FAlterando);
  except
    on E: Exception do
    begin
      ShowMessage(E.Message);
      Exit;
    end;
  end;
  if FAlterando<0 then
  begin
    SetLength(FLinhas,Length(FLinhas)+1);
    FLinhas[High(FLinhas)] := Linha;
  end
  else FLinhas[FAlterando] := Linha;
  LimparItem;
  MostrarItens;
  Produto.SetFocus;
end;

procedure TfrmPedidos.AjustarClick(Sender: TObject);
var
  Linha: TItemVenda;
begin
  if not FEditando then Exit;
  if FAlterando>=0 then
  begin
    LimparItem;
    Exit;
  end;
  if Itens.ItemIndex<0 then
  begin
    ShowMessage('Selecione o item que deseja alterar.');
    Exit;
  end;
  FAlterando := Itens.ItemIndex;
  Linha := FLinhas[FAlterando];
  Produto.ItemIndex := Produto.Items.IndexOfObject(TObject(NativeInt(Linha.ProdutoID)));
  Qtd.Text := FormatFloat('0.###',Linha.Quantidade,FBR);
  Preco.Text := FormatFloat('0.00',Linha.Unitario,FBR);
  Adicionar.Caption := 'Aplicar';
  Ajustar.Caption := 'Desfazer';
  Remover.Enabled := False;
  Qtd.SetFocus;
end;

procedure TfrmPedidos.RemoverClick(Sender: TObject);
begin
  if Itens.ItemIndex<0 then
  begin
    ShowMessage('Selecione um item para remover.');
    Exit;
  end;
  if not ConfirmarAcao('Remover item', 'Remover o item selecionado?') then Exit;
  Delete(FLinhas,Itens.ItemIndex,1);
  MostrarItens;
end;

procedure TfrmPedidos.Atualizar(const Estado: string);
var
  Pedido: TPedido;
  ID: Integer;
begin
  if not PodeAlterarPedido(FSituacao, Estado, FID, Length(FLinhas)) then
  begin
    ShowMessage('A situação atual do pedido não permite esta operação.');
    Exit;
  end;
  Pedido := Default(TPedido);
  Pedido.ID := FID;
  Pedido.Versao := FVersao;
  Pedido.Itens := FLinhas;
  if Estado = 'RASCUNHO' then
  begin
    Pedido.ClienteID := Integer(NativeInt(Cliente.Items.Objects[Cliente.ItemIndex]));
    Pedido.Emissao := Emissao.Date;
    Pedido.Observacao := Obs.Text;
  end;
  try
    ID := Servico.GravarPedido(Pedido, FSituacao, Estado);
  except
    on E: Exception do
    begin
      ShowMessage('Não foi possível gravar o pedido. '+E.Message);
      Exit;
    end;
  end;
  Recarregar(ID);
end;

procedure TfrmPedidos.Recarregar(ID: Integer);
begin
  Busca.Clear;
  De.Checked := False;
  Ate.Checked := False;
  Filtro.ItemIndex := 0;
  ModoEdicao(False);
  Listar(ID);
end;

procedure TfrmPedidos.SalvarClick(Sender: TObject);
var
  Erro: string;
begin
  Erro := ErroRascunho(Cliente.ItemIndex >= 0, (FAlterando >= 0) or (Produto.ItemIndex >= 0), Length(FLinhas));
  if Erro <> '' then ShowMessage(Erro)
  else Atualizar('RASCUNHO');
end;

procedure TfrmPedidos.DesfazerClick(Sender: TObject);
begin
  if ConfirmarAcao('Descartar alterações', 'Descartar as alterações deste pedido?') then
  begin
    if not TPedido.PeriodoValido(De.Checked, Ate.Checked, De.Date, Ate.Date) then Recarregar(FID)
    else Listar(FID);
  end;
end;

procedure TfrmPedidos.SituacaoClick(Sender: TObject);
var
  Pergunta, Estado, TituloAcao: string;
begin
  if FEditando or (FID=0) then Exit;
  if Sender=Confirmar then
  begin
    TituloAcao := 'Confirmar pedido';
    Estado := 'CONFIRMADO';
    Pergunta := 'Confirmar o pedido %d? Os itens ficarão bloqueados para edição.';
  end
  else
  begin
    TituloAcao := 'Cancelar pedido';
    Estado := 'CANCELADO';
    Pergunta := 'Cancelar definitivamente o pedido %d?';
    var EstadoFin := Financeiro.Situacao(FID);
    if EstadoFin=erAberto then
      Pergunta := 'Cancelar definitivamente o pedido %d e os títulos em aberto vinculados?';
    if EstadoFin in [erRecebido,erParcial] then
    begin
      ShowMessage('O pedido possui título baixado. Regularize o financeiro antes de cancelar.');
      Exit;
    end;
  end;
  if ConfirmarAcao(TituloAcao, Format(Pergunta,[FID])) then
    Atualizar(Estado);
end;

procedure TfrmPedidos.FecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmPedidos.ConfirmarSaida(Sender: TObject; var CanClose: Boolean);
begin
  if FEditando then
    CanClose := ConfirmarAcao('Fechar pedido', 'Fechar e descartar as alterações?');
end;

end.
