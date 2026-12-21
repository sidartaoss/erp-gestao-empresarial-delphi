unit uTributacaoService;

interface

uses uContratosGravacao, System.SysUtils, uProduto, uDocumentos;

function ErroProduto(const Produto: TProduto): string;
function ErroRegra(const Regra: TRegraTributaria): string;

type
  ITributacaoService = interface
    function GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
  end;

  TTributacaoService = class(TInterfacedObject, ITributacaoService)
  private
    FRepositorio: IProdutoRepository;
  public
    constructor Create(const Repositorio: IProdutoRepository);
    function GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
  end;

implementation

function ErroProduto(const Produto: TProduto): string;
begin
  if not Produto.GTINPermitido then Exit('GTIN deve ter 8, 12, 13 ou 14 dígitos.');
  if (Length(Produto.NCM) <> 8) or not SoDigitos(Produto.NCM) then Exit('Informe oito dígitos no NCM.');
  if (Produto.CEST <> '') and ((Length(Produto.CEST) <> 7) or not SoDigitos(Produto.CEST)) then
    Exit('Informe sete dígitos no CEST.');
  if Produto.Preco < 0 then Exit('Preço não pode ser negativo.');
  Result := '';
end;

function ErroRegra(const Regra: TRegraTributaria): string;
begin
  if not Regra.PeriodoValido then Exit('O fim deve ser igual ou posterior ao início.');
  if (Length(Regra.CFOP) <> 4) or not SoDigitos(Regra.CFOP) then Exit('Informe quatro dígitos no CFOP.');
  if Regra.Regime = 'NORMAL' then
  begin
    if (Length(Regra.CST) <> 2) or not SoDigitos(Regra.CST) or (Regra.CSOSN <> '') then
      Exit('Regime normal exige CST com dois dígitos e CSOSN vazio.');
  end
  else if Regra.Regime = 'SIMPLES' then
  begin
    if (Length(Regra.CSOSN) <> 3) or not SoDigitos(Regra.CSOSN) or (Regra.CST <> '') then
      Exit('Simples exige CSOSN com três dígitos e CST vazio.');
  end
  else Exit('Selecione o regime tributário.');
  if (Regra.Aliquota < 0) or (Regra.Aliquota > 100) then Exit('Informe uma alíquota entre 0 e 100.');
  Result := '';
end;

constructor TTributacaoService.Create(const Repositorio: IProdutoRepository);
begin
  inherited Create;
  if Repositorio = nil then raise EArgumentNilException.Create('Repositorio');
  FRepositorio := Repositorio;
end;

function TTributacaoService.GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
var
  Erro: string;
begin
  case Dados.Tipo of
    tcProduto: Erro := ErroProduto(Dados.Produto);
    tcRegra: Erro := ErroRegra(Dados.Regra);
    tcUnidade, tcGrupo: Erro := '';
  else
    raise EArgumentException.Create('Tipo de cadastro inválido.');
  end;
  if Erro <> '' then raise EArgumentException.Create(Erro);
  Result := FRepositorio.GravarCatalogo(Dados);
end;

end.
