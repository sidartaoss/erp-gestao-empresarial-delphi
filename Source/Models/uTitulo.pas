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
  Centavos: Int64;
begin
  Dias := Trunc(Hoje - Vencimento);
  Result := 0;
  if Dias > 0 then
  begin
    // Mesma regra do ROUND positivo do Firebird, sem ponto flutuante.
    Centavos := PInt64(@Valor)^ div 100;
    Result := ((Centavos * 33 * Dias + 5000) div 10000) / 100;
  end;
end;

end.
