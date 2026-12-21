unit uTitulo;

interface

type
  TTitulo = record
    class function Juros(Valor: Currency; Vencimento, Hoje: TDateTime): Currency; static;
  end;

implementation

class function TTitulo.Juros(Valor: Currency; Vencimento, Hoje: TDateTime): Currency;
var
  Dias: Integer;
begin
  Dias := Trunc(Hoje - Vencimento);
  Result := 0;
  if Dias > 0 then
    Result := Round(Valor * 0.33 * Dias) / 100;
end;

end.
