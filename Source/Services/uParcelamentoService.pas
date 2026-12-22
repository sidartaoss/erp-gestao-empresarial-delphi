unit uParcelamentoService;

interface

uses uParcela;

const
  DescricaoFinanceira: array[TEstadoRecebiveis] of string =
    ('Não gerado','Em aberto','Parcialmente recebido','Recebido','Cancelado');

function CalcularParcelas(const Plano: TPlanoVenda): TParcelas;
function Parcelar(const Plano: TPlanoVenda): TParcelas;
function EstadoFinanceiro(Quantidade, Baixados, Cancelados: Integer; Parciais: Integer = 0): TEstadoRecebiveis;
function PodeGerarFinanceiro(const Comercial: string; Financeiro: TEstadoRecebiveis): Boolean;

type
  IPedidoFinanceiroService = interface
    procedure Gerar(const Plano: TPlanoVenda);
    function Situacao(Pedido: Integer): TEstadoRecebiveis;
    function Resumo(Pedido: Integer): TResumoRecebiveis;
  end;

  TPedidoFinanceiroService = class(TInterfacedObject, IPedidoFinanceiroService)
  private
    FRepo: IPedidoFinanceiroRepository;
  public
    constructor Create(const Repo: IPedidoFinanceiroRepository);
    procedure Gerar(const Plano: TPlanoVenda);
    function Situacao(Pedido: Integer): TEstadoRecebiveis;
    function Resumo(Pedido: Integer): TResumoRecebiveis;
  end;

implementation

uses System.SysUtils;

function Parcelar(const Plano: TPlanoVenda): TParcelas;
begin
  if Plano.Pedido<=0 then raise EArgumentException.Create('Confira o pedido.');
  Result := CalcularParcelas(Plano);
end;

function CalcularParcelas(const Plano: TPlanoVenda): TParcelas;
var
  I: Integer;
  Centavos, Base: Int64;
  ValorBase: Currency;
begin
  with Plano do
  begin
    if (Total <= 0) or (Total >= 10000000000000) then
      raise EArgumentException.Create('Confira o valor total.');
    if (Quantidade < 1) or (Quantidade > 120) then
      raise EArgumentException.Create('Informe de 1 a 120 parcelas.');
    if (Emissao <= 0) or (Trunc(Primeiro) < Trunc(Emissao)) then
      raise EArgumentException.Create('O vencimento deve ser igual ou posterior à emissão.');
    if (Quantidade > 1) and ((Intervalo < 1) or (Intervalo > 365)) then
      raise EArgumentException.Create('Informe um intervalo de 1 a 365 dias.');
    if Trunc(Primeiro) + Int64(Quantidade-1)*Intervalo > Trunc(EncodeDate(9999,12,31)) then
      raise EArgumentException.Create('Último vencimento fora do calendário.');
    // Currency guarda quatro casas. Trabalhe em centavos sem conversão para ponto flutuante.
    Move(Total, Centavos, SizeOf(Centavos));
    if Centavos mod 100 <> 0 then
      raise EArgumentException.Create('O total deve ter no máximo duas casas decimais.');
    Centavos := Centavos div 100;
    Base := Centavos div Quantidade;
    if Base = 0 then raise EArgumentException.Create('Cada parcela deve ter pelo menos um centavo.');
    Base := Base * 100;
    Move(Base, ValorBase, SizeOf(Base));
    SetLength(Result, Quantidade);
    for I := 0 to Quantidade-1 do
    begin
      Result[I].Vencimento := Trunc(Primeiro) + I*Intervalo;
      Result[I].Valor := ValorBase;
    end;
    Result[High(Result)].Valor := Total - Result[0].Valor*(Quantidade-1);
  end;
end;

function EstadoFinanceiro(Quantidade, Baixados, Cancelados: Integer; Parciais: Integer): TEstadoRecebiveis;
begin
  if Quantidade = 0 then Result := erNaoGerado
  else if Cancelados = Quantidade then Result := erCancelado
  else if Baixados = Quantidade then Result := erRecebido
  else if (Baixados > 0) or (Parciais > 0) then Result := erParcial
  else Result := erAberto;
end;

function PodeGerarFinanceiro(const Comercial: string; Financeiro: TEstadoRecebiveis): Boolean;
begin
  Result := (Comercial = 'CONFIRMADO') and (Financeiro = erNaoGerado);
end;

constructor TPedidoFinanceiroService.Create(const Repo: IPedidoFinanceiroRepository);
begin
  inherited Create;
  if Repo = nil then raise EArgumentNilException.Create('Repositório financeiro obrigatório.');
  FRepo := Repo;
end;

procedure TPedidoFinanceiroService.Gerar(const Plano: TPlanoVenda);
var
  Previa: TParcelas;
begin
  Previa := Parcelar(Plano);
  FRepo.Persistir(Plano,Previa);
end;

function TPedidoFinanceiroService.Resumo(Pedido: Integer): TResumoRecebiveis;
begin
  Result := FRepo.Resumo(Pedido);
end;

function TPedidoFinanceiroService.Situacao(Pedido: Integer): TEstadoRecebiveis;
begin
  with FRepo.Resumo(Pedido) do
    Result := EstadoFinanceiro(Quantidade,Baixados,Cancelados,Parciais);
end;

end.
