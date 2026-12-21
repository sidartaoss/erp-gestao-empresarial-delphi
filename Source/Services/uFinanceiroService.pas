unit uFinanceiroService;

interface

uses uContratosGravacao, System.SysUtils, uTitulo;

type
  TResumoTitulo = record
    Juros, Total: Currency;
    PodeBaixar, PodePrepararBoleto: Boolean;
  end;

function ResumirTitulo(const Estado, Operacao: string; Original, JurosPagos, Pago: Currency; Vencimento, Hoje: TDateTime): TResumoTitulo;

type
  IFinanceiroService = interface
    procedure BaixarTitulo(ID: Integer; const Resumo: TResumoTitulo);
  end;

  TFinanceiroService = class(TInterfacedObject, IFinanceiroService)
  private
    FRepositorio: IFinanceiroRepository;
  public
    constructor Create(const Repositorio: IFinanceiroRepository);
    procedure BaixarTitulo(ID: Integer; const Resumo: TResumoTitulo);
  end;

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

constructor TFinanceiroService.Create(const Repositorio: IFinanceiroRepository);
begin
  inherited Create;
  if Repositorio = nil then raise EArgumentNilException.Create('Repositorio');
  FRepositorio := Repositorio;
end;

procedure TFinanceiroService.BaixarTitulo(ID: Integer; const Resumo: TResumoTitulo);
begin
  if (ID <= 0) or not Resumo.PodeBaixar then
    raise EArgumentException.Create('Selecione um título em aberto.');
  FRepositorio.BaixarTitulo(ID, Resumo.Juros, Resumo.Total);
end;

end.
