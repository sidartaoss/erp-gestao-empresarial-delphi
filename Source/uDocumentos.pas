unit uDocumentos;

interface

function NormalizarDocumento(const Valor: string): string;
function DocumentoValido(const Valor: string; SomenteCNPJ: Boolean): Boolean;
function SoDigitos(const Valor: string): Boolean;

implementation

uses System.SysUtils;

function NormalizarDocumento(const Valor: string): string;
var
  C: Char;
begin
  Result := '';
  for C in UpperCase(Trim(Valor)) do
    if not CharInSet(C, ['.', '/', '-', ' ']) then
      Result := Result + C;
end;

function SoDigitos(const Valor: string): Boolean;
var
  C: Char;
begin
  Result := False;
  for C in Valor do
    if not CharInSet(C, ['0'..'9']) then Exit;
  Result := Valor <> '';
end;

function DocumentoValido(const Valor: string; SomenteCNPJ: Boolean): Boolean;
var
  Doc: string;
  I, N, Posicao, Peso, Soma, Digito: Integer;
begin
  Result := False;
  Doc := NormalizarDocumento(Valor);
  N := Length(Doc);
  if not (N in [11, 14]) then Exit;
  if SomenteCNPJ and (N <> 14) then Exit;
  if Doc = StringOfChar(Doc[1], N) then Exit;
  if (N = 11) and not SoDigitos(Doc) then Exit;
  for I := 1 to N - 2 do
    if not CharInSet(Doc[I], ['0'..'9','A'..'Z']) then Exit;

  // No CNPJ alfanumérico o valor de cada caractere é seu código ASCII menos 48.
  for Posicao := N - 1 to N do
  begin
    Soma := 0;
    for I := 1 to Posicao - 1 do
    begin
      Peso := Posicao - I + 1;
      if N = 14 then Peso := 2 + (Peso - 2) mod 8;
      Inc(Soma, (Ord(Doc[I]) - Ord('0')) * Peso);
    end;
    Digito := 11 - Soma mod 11;
    if Digito >= 10 then Digito := 0;
    if Ord(Doc[Posicao]) - Ord('0') <> Digito then Exit;
  end;
  Result := True;
end;

end.
