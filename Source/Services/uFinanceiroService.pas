unit uFinanceiroService;

interface

uses uContratosGravacao, System.SysUtils, uTitulo;

type
  TResumoTitulo = record
    Juros, Total, Saldo, ValorBaixa: Currency;
    Versao: Integer;
    PodeBaixar, PodePrepararBoleto: Boolean;
  end;

function SituacaoTitulo(const Estado: string; Vencimento, Hoje: TDateTime): string;
function ResumirTitulo(const Estado, Operacao: string; Original, JurosPagos, Pago: Currency; Vencimento, Hoje: TDateTime; Pendentes: Currency = 0; Versao: Integer = 0): TResumoTitulo;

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

uses uBaixaFinanceiraService;

function SituacaoTitulo(const Estado: string; Vencimento, Hoje: TDateTime): string;
begin
  Result := Trim(Estado);
  if Result='BAIXADO' then Exit('Baixado');
  if Result='CANCELADO' then Exit('Cancelado');
  if Result='PARCIAL' then
  begin
    if Trunc(Vencimento)<Trunc(Hoje) then Exit('Parcial vencido');
    Exit('Parcial');
  end;
  if Result<>'ABERTO' then Exit;
  if Trunc(Vencimento)<Trunc(Hoje) then Exit('Vencido');
  if Trunc(Vencimento)=Trunc(Hoje) then Exit('Vence hoje');
  Result := 'A vencer';
end;

function ResumirTitulo(const Estado, Operacao: string; Original, JurosPagos, Pago: Currency; Vencimento, Hoje: TDateTime; Pendentes: Currency; Versao: Integer): TResumoTitulo;
begin
  Result := Default(TResumoTitulo);
  Result.Versao := Versao;
  Result.PodeBaixar := (Trim(Estado) = 'ABERTO') or (Trim(Estado) = 'PARCIAL');
  Result.PodePrepararBoleto := (Trim(Estado)='ABERTO') and (Operacao = 'R');
  if Trim(Estado) = 'BAIXADO' then
  begin
    Result.Juros := JurosPagos;
    Result.Total := Pago;
  end
  else if Result.PodeBaixar then
  begin
    Result.Juros := Pendentes + TTitulo.Juros(Original, Vencimento, Hoje);
    Result.Saldo := Original;
    Result.Total := Original + Result.Juros;
    Result.ValorBaixa := Result.Total;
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
  SimularBaixa(Resumo.Saldo,Resumo.Juros,Resumo.ValorBaixa);
  FRepositorio.BaixarTitulo(ID,Resumo.Juros,Resumo.ValorBaixa,Resumo.Versao);
end;

end.
