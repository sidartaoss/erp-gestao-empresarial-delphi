unit uPedidoRepository;

interface

uses FireDAC.Comp.Client, uPedido;

function SQLPedidos(ComBusca, FiltrarEstado, TemInicio, TemFim: Boolean): string;
procedure ListarPedidos(Q: TFDQuery; const Busca, Estado: string; FiltrarEstado, TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime);
procedure AbrirPedido(Q: TFDQuery; ID: Integer);
procedure AbrirClientes(Q: TFDQuery);
procedure AbrirProdutos(Q: TFDQuery);
function GravarPedido(Conexao: TFDConnection; const Pedido: TPedido; const Estado: string): Integer;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

function SQLPedidos(ComBusca, FiltrarEstado, TemInicio, TemFim: Boolean): string;
begin
  Result := 'select V.*, P.SITUACAO, coalesce(F.QTD,0) FIN_QTD, ' +
    'coalesce(F.BAIXAS,0) FIN_BAIXAS, coalesce(F.PARCIAIS,0) FIN_PARCIAIS, coalesce(F.CANCELADOS,0) FIN_CANCELADOS ' +
    'from VW_PEDIDOS_VENDA V join PEDIDOS_VENDA P on P.ID=V.ID ' +
    'left join (select PEDIDO_ID, count(*) QTD, ' +
    'count(case when STATUS=''BAIXADO'' then 1 end) BAIXAS, ' +
    'count(case when STATUS=''PARCIAL'' then 1 end) PARCIAIS, ' +
    'count(case when STATUS=''CANCELADO'' then 1 end) CANCELADOS ' +
    'from LANCAMENTOS_FINANCEIROS where PEDIDO_ID is not null group by PEDIDO_ID) F ' +
    'on F.PEDIDO_ID=V.ID where 1=1';
  if ComBusca then Result := Result + ' and (V.ID=:NUM or V.CLIENTE containing :NOME)';
  if FiltrarEstado then Result := Result + ' and P.SITUACAO=:ST';
  if TemInicio then Result := Result + ' and V.EMISSAO>=:INICIO';
  if TemFim then Result := Result + ' and V.EMISSAO<=:FIM';
  Result := Result + ' order by V.ID desc';
end;

procedure ListarPedidos(Q: TFDQuery; const Busca, Estado: string; FiltrarEstado, TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime);
begin
    Q.SQL.Text := SQLPedidos(Trim(Busca)<>'', FiltrarEstado, TemInicio, TemFim);
    if TemInicio then Q.ParamByName('INICIO').AsDate := Trunc(Inicio);
    if TemFim then Q.ParamByName('FIM').AsDate := Trunc(Fim);
    if Trim(Busca)<>'' then
    begin
      Q.ParamByName('NUM').AsInteger := StrToIntDef(Trim(Busca),-1);
      Q.ParamByName('NOME').AsString := Trim(Busca);
    end;
    if FiltrarEstado then Q.ParamByName('ST').AsString := UpperCase(Estado);
    Q.Open;
end;

procedure AbrirPedido(Q: TFDQuery; ID: Integer);
begin
      Q.SQL.Text := 'select P.*, C.NOME_RAZAO, I.PRODUTO_ID, I.QUANTIDADE, I.PRECO_UNITARIO, '+
        'A.CODIGO, A.DESCRICAO, U.SIGLA from PEDIDOS_VENDA P join PESSOAS C on C.ID=P.CLIENTE_ID '+
        'left join PEDIDOS_VENDA_ITENS I on I.PEDIDO_ID=P.ID '+
        'left join PRODUTOS A on A.ID=I.PRODUTO_ID '+
        'left join UNIDADES U on U.ID=A.UNIDADE_ID where P.ID=:ID order by I.SEQUENCIA';
      Q.ParamByName('ID').AsInteger := ID;
      Q.Open;
end;

procedure AbrirClientes(Q: TFDQuery);
begin
    Q.Open('select ID,NOME_RAZAO,CPF_CNPJ from PESSOAS where TIPO=''C'' and ATIVO=''S'' order by NOME_RAZAO');
end;

procedure AbrirProdutos(Q: TFDQuery);
begin
    Q.Open('select P.ID,P.CODIGO,P.DESCRICAO,P.PRECO,U.SIGLA from PRODUTOS P '+
      'join UNIDADES U on U.ID=P.UNIDADE_ID where P.ATIVO=1 order by P.DESCRICAO');
end;

function GravarPedido(Conexao: TFDConnection; const Pedido: TPedido; const Estado: string): Integer;
var
  Q: TFDQuery;
  ID, I: Integer;
  Gravando: Boolean;
begin
  ID := Pedido.ID;
  Gravando := Estado='RASCUNHO';
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Conexao;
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
        Q.ParamByName('V').AsInteger := Pedido.Versao;
      end;
      if Gravando then
      begin
        Q.ParamByName('C').AsInteger := Pedido.ClienteID;
        Q.ParamByName('D').AsDate := Trunc(Pedido.Emissao);
        Q.ParamByName('O').AsString := Trim(Pedido.Observacao);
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
        if Pedido.ID<>0 then
        begin
          Q.SQL.Text := 'delete from PEDIDOS_VENDA_ITENS where PEDIDO_ID=:PED';
          Q.ParamByName('PED').AsInteger := ID;
          Q.ExecSQL;
        end;
        Q.SQL.Text := 'insert into PEDIDOS_VENDA_ITENS '+
          '(PEDIDO_ID, SEQUENCIA, PRODUTO_ID, QUANTIDADE, PRECO_UNITARIO) '+
          'values (:PED,:SEQ,:PROD,:QTD,:VALOR)';
        for I := 0 to High(Pedido.Itens) do
        begin
          Q.ParamByName('PED').AsInteger := ID;
          Q.ParamByName('SEQ').AsInteger := I+1;
          Q.ParamByName('PROD').AsInteger := Pedido.Itens[I].ProdutoID;
          Q.ParamByName('QTD').AsCurrency := Pedido.Itens[I].Quantidade;
          Q.ParamByName('VALOR').AsCurrency := Pedido.Itens[I].Unitario;
          Q.ExecSQL;
        end;
      end;
      Q.Connection.Commit;
    except
      if Q.Connection.InTransaction then Q.Connection.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
  Result := ID;
end;

end.
