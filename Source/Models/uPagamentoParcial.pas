unit uPagamentoParcial;

interface

type
  TPagamentoParcial = record
    Amortizado, JurosPagos, Saldo, JurosPendentes: Currency;
    function Restante: Currency;
  end;

implementation

function TPagamentoParcial.Restante: Currency;
begin
  Result := Saldo + JurosPendentes;
end;

end.
