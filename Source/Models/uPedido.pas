unit uPedido;

interface

uses uItemVenda;

type
  TPedido = record
    ID, Versao, ClienteID: Integer;
    Emissao: TDateTime;
    Observacao: string;
    Itens: TArray<TItemVenda>;
    class function Total(const Linhas: TArray<TItemVenda>; Ignorar: Integer = -1): Currency; static;
    class function PeriodoValido(TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime): Boolean; static;
  end;

implementation

class function TPedido.Total(const Linhas: TArray<TItemVenda>; Ignorar: Integer): Currency;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(Linhas) do
    if I <> Ignorar then
      Result := Result + Linhas[I].Subtotal;
end;

class function TPedido.PeriodoValido(TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime): Boolean;
begin
  Result := not (TemInicio and TemFim) or (Trunc(Inicio) <= Trunc(Fim));
end;

end.
