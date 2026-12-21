unit uFinanceiroService;

interface

uses uTitulo;

type
  TResumoTitulo = record
    Juros, Total: Currency;
    PodeBaixar, PodePrepararBoleto: Boolean;
  end;

function ResumirTitulo(const Estado, Operacao: string; Original, JurosPagos, Pago: Currency; Vencimento, Hoje: TDateTime): TResumoTitulo;

implementation

function ResumirTitulo(const Estado, Operacao: string; Original, JurosPagos, Pago: Currency; Vencimento, Hoje: TDateTime): TResumoTitulo;
begin
  Result := Default(TResumoTitulo);
  Result.PodeBaixar := Estado = 'ABERTO';
  Result.PodePrepararBoleto := Result.PodeBaixar and (Operacao = 'R');
  if Estado = 'BAIXADO' then
  begin
    Result.Juros := JurosPagos;
    Result.Total := Pago;
  end
  else if Result.PodeBaixar then
  begin
    Result.Juros := TTitulo.Juros(Original, Vencimento, Hoje);
    Result.Total := Original + Result.Juros;
  end;
end;

end.
