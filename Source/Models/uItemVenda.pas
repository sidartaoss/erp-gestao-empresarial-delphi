unit uItemVenda;

interface

type
  TItemVenda = record
    ProdutoID: Integer;
    Descricao, Sigla: string;
    Quantidade, Unitario: Currency;
    function Subtotal: Currency;
  end;

implementation

uses System.SysUtils;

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

end.
