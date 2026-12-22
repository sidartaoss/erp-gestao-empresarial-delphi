unit uBaixaFinanceiraService;

interface

uses uPagamentoParcial;

function SimularBaixa(Saldo, Juros, Valor: Currency): TPagamentoParcial;
function LerPagamento(const Texto: string; out Valor: Currency): Boolean;

implementation

uses System.SysUtils;

function LerPagamento(const Texto: string; out Valor: Currency): Boolean;
var
  S: string;
  I, Sep: Integer;
begin
  Result := False;
  Valor := 0;
  S := Trim(Texto);
  Sep := Pos(',',S);
  if (Sep=1) or ((Sep>0) and ((Sep=Length(S)) or (Length(S)-Sep>2))) then Exit;
  for I := 1 to Length(S) do
    if (I<>Sep) and not CharInSet(S[I],['0'..'9']) then Exit;
  Result := TryStrToCurr(S,Valor,TFormatSettings.Create('pt-BR')) and (Valor>0);
end;

function SimularBaixa(Saldo, Juros, Valor: Currency): TPagamentoParcial;
begin
  if (Saldo<=0) or (Juros<0) or (Valor<=0) or (Valor>Saldo+Juros) or
    // Currency armazena quatro casas decimais em um inteiro de 64 bits.
    (PInt64(@Valor)^ mod 100 <> 0) then
    raise EArgumentException.Create('Informe um valor positivo em centavos até o total atualizado.');
  Result.JurosPagos := Juros;
  if Valor<Juros then Result.JurosPagos := Valor;
  Result.Amortizado := Valor - Result.JurosPagos;
  Result.Saldo := Saldo - Result.Amortizado;
  Result.JurosPendentes := Juros - Result.JurosPagos;
end;

end.
