unit uPedidos;

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls,
  Vcl.ComCtrls, Vcl.Graphics, FireDAC.Comp.Client;

type
  TItemVenda = record
    ProdutoID: Integer;
    Descricao, Sigla: string;
    Quantidade, Unitario: Currency;
    function Subtotal: Currency;
  end;

  TfrmPedidos = class(TForm)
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
    procedure Iniciar(Sender: TObject);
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
    procedure ModoEdicao(Ativo: Boolean);
    procedure CarregarOpcoes;
    procedure LimparItem;
    procedure MostrarItens;
    procedure Atualizar(const Estado: string);
    procedure Recarregar(ID: Integer);
  end;

implementation

uses
  uConfirmacao, Winapi.Windows, Winapi.CommCtrl, System.UITypes, Vcl.Dialogs, Data.DB, FireDAC.Stan.Param, uDMConexao;

{$R *.dfm}

function TItemVenda.Subtotal: Currency;
var
  Milesimos, Centavos: Int64;
begin
  // Arredonda cada linha positiva como ROUND(...,2) do Firebird.
  Milesimos := Round(Extended(Quantidade) * 1000);
  Centavos := Round(Extended(Unitario) * 100);
  if Centavos=0 then Exit(0);
  if Milesimos > 999999999999999499 div Centavos then
    raise ERangeError.Create('O subtotal ultrapassa o limite do pedido.');
  Result := ((Milesimos * Centavos + 500) div 1000) / 100;
end;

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

procedure TfrmPedidos.PintarSituacao(Sender: TCustomListView; Item: TListItem;
  SubItem: Integer; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  DefaultDraw := True;
  if cdsSelected in State then Exit;
  Pedidos.Canvas.Font.Assign(Pedidos.Font);
  if (SubItem=3) and (Item.SubItems.Count>=3) then
  begin
    Pedidos.Canvas.Font.Color := CorEstado(Item.SubItems[2]);
    Pedidos.Canvas.Font.Style := [fsBold];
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
  Coluna(Pedidos,'Pedido',86);
  Coluna(Pedidos,'Emissão',112);
  Coluna(Pedidos,'Cliente',350);
  Coluna(Pedidos,'Situação',136);
  Coluna(Pedidos,'Itens',60,taRightJustify);
  Coluna(Pedidos,'Total (R$)',148,taRightJustify);
  Coluna(Itens,'Item',56);
  Coluna(Itens,'Código / Produto',404);
  Coluna(Itens,'Quantidade',122,taRightJustify);
  Coluna(Itens,'Unitário (R$)',145,taRightJustify);
  Coluna(Itens,'Subtotal (R$)',160,taRightJustify);
  AlinharUltima(Pedidos);
  AlinharUltima(Itens);
  Listar(0);
end;

procedure TfrmPedidos.Listar(Selecionar: Integer);
var
  Q: TFDQuery;
  L, Alvo: TListItem;
  ID: Integer;
begin
  if De.Checked and Ate.Checked and (Trunc(De.Date)>Trunc(Ate.Date)) then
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
    Q.SQL.Text := 'select V.*, P.SITUACAO from VW_PEDIDOS_VENDA V '+
      'join PEDIDOS_VENDA P on P.ID=V.ID where 1=1';
    if Trim(Busca.Text)<>'' then
    begin
      Q.SQL.Add('and (V.ID=:NUM or V.CLIENTE containing :NOME)');
    end;
    if Filtro.ItemIndex>0 then Q.SQL.Add('and P.SITUACAO=:ST');
    if De.Checked then Q.SQL.Add('and V.EMISSAO>=:INICIO');
    if Ate.Checked then Q.SQL.Add('and V.EMISSAO<=:FIM');
    Q.SQL.Add('order by V.ID desc');
    if De.Checked then Q.ParamByName('INICIO').AsDate := Trunc(De.Date);
    if Ate.Checked then Q.ParamByName('FIM').AsDate := Trunc(Ate.Date);
    if Trim(Busca.Text)<>'' then
    begin
      Q.ParamByName('NUM').AsInteger := StrToIntDef(Trim(Busca.Text),-1);
      Q.ParamByName('NOME').AsString := Trim(Busca.Text);
    end;
    if Filtro.ItemIndex>0 then Q.ParamByName('ST').AsString := UpperCase(Filtro.Text);
    Q.Open;
    while not Q.Eof do
    begin
      L := Pedidos.Items.Add;
      L.Caption := Q.FieldByName('ID').AsString;
      L.SubItems.Add(FormatDateTime('dd/mm/yyyy',Q.FieldByName('EMISSAO').AsDateTime,FBR));
      L.SubItems.Add(Q.FieldByName('CLIENTE').AsString);
      L.SubItems.Add(Q.FieldByName('SITUACAO').AsString);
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
      Q.SQL.Text := 'select P.*, C.NOME_RAZAO, I.PRODUTO_ID, I.QUANTIDADE, I.PRECO_UNITARIO, '+
        'A.CODIGO, A.DESCRICAO, U.SIGLA from PEDIDOS_VENDA P join PESSOAS C on C.ID=P.CLIENTE_ID '+
        'left join PEDIDOS_VENDA_ITENS I on I.PEDIDO_ID=P.ID '+
        'left join PRODUTOS A on A.ID=I.PRODUTO_ID '+
        'left join UNIDADES U on U.ID=A.UNIDADE_ID where P.ID=:ID order by I.SEQUENCIA';
      Q.ParamByName('ID').AsInteger := ID;
      Q.Open;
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

procedure TfrmPedidos.ModoEdicao(Ativo: Boolean);
begin
  FEditando := Ativo;
  Busca.Enabled := not Ativo;
  Filtro.Enabled := not Ativo;
  Buscar.Enabled := not Ativo;
  Pedidos.Enabled := not Ativo;
  Novo.Enabled := not Ativo;
  Editar.Enabled := not Ativo and (FSituacao='RASCUNHO');
  Confirmar.Enabled := Editar.Enabled and (Length(FLinhas)>0);
  CancelarPedido.Enabled := not Ativo and (FID>0) and (FSituacao<>'CANCELADO');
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
  Itens.Height := Total.Top - Itens.Top - MulDiv(10,CurrentPPI,96);
  Salvar.Enabled := Ativo;
  Desfazer.Enabled := Ativo;
  LimparItem;
  if FID>0 then Titulo.Caption := Format('Pedido %d  |  %s',[FID,FSituacao])
  else if Ativo then Titulo.Caption := 'Novo pedido'
  else Titulo.Caption := 'Nenhum pedido encontrado';
  Titulo.Font.Color := CorEstado(FSituacao);
  if Ativo then Ajuda.Caption := 'Adicione os itens e salve o rascunho. Para alterar uma linha, use duplo clique.'
  else if FSituacao='RASCUNHO' then Ajuda.Caption := 'Confira os itens. Após confirmar, o pedido ficará bloqueado para edição.'
  else if FSituacao='CONFIRMADO' then Ajuda.Caption := 'Pedido confirmado. O cancelamento é definitivo e preserva os itens.'
  else if FSituacao='CANCELADO' then Ajuda.Caption := 'Pedido cancelado. Os dados estão disponíveis apenas para consulta.'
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
    Q.Open('select ID,NOME_RAZAO,CPF_CNPJ from PESSOAS where TIPO=''C'' and ATIVO=''S'' order by NOME_RAZAO');
    while not Q.Eof do
    begin
      Cliente.Items.AddObject(Q.Fields[1].AsString+' - '+Q.Fields[2].AsString,
        TObject(NativeInt(Q.Fields[0].AsInteger)));
      Q.Next;
    end;
    Cliente.ItemIndex := Cliente.Items.IndexOfObject(Atual);
    Q.Close;
    Q.Open('select P.ID,P.CODIGO,P.DESCRICAO,P.PRECO,U.SIGLA from PRODUTOS P '+
      'join UNIDADES U on U.ID=P.UNIDADE_ID where P.ATIVO=1 order by P.DESCRICAO');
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
  Soma := 0;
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
      Soma := Soma + Linha.Subtotal;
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
  Soma: Currency;
  I: Integer;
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
    if Linha.Quantidade<=0 then raise EArgumentException.Create('Quantidade deve ser maior que zero.');
    Linha.Unitario := Numero(Preco,2,9999999999999.99);
    Soma := Linha.Subtotal;
    for I := 0 to High(FLinhas) do
      if I<>FAlterando then
      begin
        Soma := Soma + FLinhas[I].Subtotal;
        if Soma>9999999999999.99 then raise ERangeError.Create('Total acima do limite.');
      end;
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
  Q: TFDQuery;
  ID, I: Integer;
  Gravando: Boolean;
begin
  ID := FID;
  Gravando := Estado='RASCUNHO';
  Q := Consulta;
  try
    Q.Connection.StartTransaction;
    try
      if ID=0 then
        Q.SQL.Text := 'insert into PEDIDOS_VENDA (CLIENTE_ID,EMISSAO,OBSERVACAO) '+
          'values (:C,:D,:O) returning ID'
      else
      begin
        if Gravando then
          Q.SQL.Text := 'update PEDIDOS_VENDA set CLIENTE_ID=:C,EMISSAO=:D,OBSERVACAO=:O '+
            'where ID=:ID and VERSAO=:V and SITUACAO=''RASCUNHO'''
        else
        begin
          Q.SQL.Text := 'update PEDIDOS_VENDA set SITUACAO=:S where ID=:ID and VERSAO=:V';
          Q.ParamByName('S').AsString := Estado;
        end;
        Q.ParamByName('ID').AsInteger := ID;
        Q.ParamByName('V').AsInteger := FVersao;
      end;
      if Gravando then
      begin
        Q.ParamByName('C').AsInteger := Integer(NativeInt(Cliente.Items.Objects[Cliente.ItemIndex]));
        Q.ParamByName('D').AsDate := Trunc(Emissao.Date);
        Q.ParamByName('O').AsString := Trim(Obs.Text);
      end;
      if ID=0 then
      begin
        Q.Open;
        ID := Q.FieldByName('ID').AsInteger;
        Q.Close;
      end
      else
      begin
        Q.ExecSQL;
        if Q.RowsAffected<>1 then
          raise EDatabaseError.Create('Pedido alterado por outro usuário. Recarregue a pesquisa.');
      end;
      if Gravando then
      begin
        if FID<>0 then
        begin
          Q.SQL.Text := 'delete from PEDIDOS_VENDA_ITENS where PEDIDO_ID=:PED';
          Q.ParamByName('PED').AsInteger := ID;
          Q.ExecSQL;
        end;
        Q.SQL.Text := 'insert into PEDIDOS_VENDA_ITENS '+
          '(PEDIDO_ID, SEQUENCIA, PRODUTO_ID, QUANTIDADE, PRECO_UNITARIO) '+
          'values (:PED,:SEQ,:PROD,:QTD,:VALOR)';
        for I := 0 to High(FLinhas) do
        begin
          Q.ParamByName('PED').AsInteger := ID;
          Q.ParamByName('SEQ').AsInteger := I+1;
          Q.ParamByName('PROD').AsInteger := FLinhas[I].ProdutoID;
          Q.ParamByName('QTD').AsCurrency := FLinhas[I].Quantidade;
          Q.ParamByName('VALOR').AsCurrency := FLinhas[I].Unitario;
          Q.ExecSQL;
        end;
      end;
      Q.Connection.Commit;
    except
      on E: Exception do
      begin
        if Q.Connection.InTransaction then Q.Connection.Rollback;
        ShowMessage('Não foi possível gravar o pedido. '+E.Message);
        Exit;
      end;
    end;
  finally
    Q.Free;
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
begin
  if Cliente.ItemIndex<0 then
    ShowMessage('Selecione um cliente ativo.')
  else if (FAlterando>=0) or (Produto.ItemIndex>=0) then
    ShowMessage('Aplique a alteração ou adicione o produto à lista antes de salvar.')
  else if Length(FLinhas)=0 then
    ShowMessage('Inclua pelo menos um item.')
  else
    Atualizar('RASCUNHO');
end;

procedure TfrmPedidos.DesfazerClick(Sender: TObject);
begin
  if ConfirmarAcao('Descartar alterações', 'Descartar as alterações deste pedido?') then
  begin
    if De.Checked and Ate.Checked and (Trunc(De.Date)>Trunc(Ate.Date)) then Recarregar(FID)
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
