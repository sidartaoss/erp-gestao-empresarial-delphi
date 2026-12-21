unit uPedidoService;

interface

uses System.SysUtils, uPedido, uItemVenda;

function PodeAlterarPedido(const Atual, Destino: string; ID, Itens: Integer): Boolean;
function ErroRascunho(TemCliente, EdicaoPendente: Boolean; Itens: Integer): string;
function TotalComItem(const Itens: TArray<TItemVenda>; const Linha: TItemVenda; Alterando: Integer): Currency;

implementation

function PodeAlterarPedido(const Atual, Destino: string; ID, Itens: Integer): Boolean;
begin
  if Destino = 'RASCUNHO' then
    Exit(((ID = 0) and (Atual = '')) or ((ID > 0) and (Atual = 'RASCUNHO')));
  if ID <= 0 then Exit(False);
  if Destino = 'CONFIRMADO' then Exit((Atual = 'RASCUNHO') and (Itens > 0));
  Result := (Destino = 'CANCELADO') and ((Atual = 'RASCUNHO') or (Atual = 'CONFIRMADO'));
end;

function ErroRascunho(TemCliente, EdicaoPendente: Boolean; Itens: Integer): string;
begin
  if not TemCliente then Exit('Selecione um cliente ativo.');
  if EdicaoPendente then Exit('Aplique a alteração ou adicione o produto à lista antes de salvar.');
  if Itens <= 0 then Exit('Inclua pelo menos um item.');
  Result := '';
end;

function TotalComItem(const Itens: TArray<TItemVenda>; const Linha: TItemVenda; Alterando: Integer): Currency;
begin
  if (Alterando < -1) or (Alterando >= Length(Itens)) then
    raise EArgumentException.Create('Selecione um item existente.');
  if Linha.Quantidade <= 0 then raise EArgumentException.Create('Quantidade deve ser maior que zero.');
  if Linha.Unitario < 0 then raise EArgumentException.Create('Preço não pode ser negativo.');
  Result := Linha.Subtotal + TPedido.Total(Itens, Alterando);
  if Result > 9999999999999.99 then raise ERangeError.Create('Total acima do limite.');
end;

end.
