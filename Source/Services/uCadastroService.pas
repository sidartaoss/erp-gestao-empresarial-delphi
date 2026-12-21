unit uCadastroService;

interface

uses uContratosGravacao, uEnderecos, System.SysUtils, uPessoa, uDocumentos;

function PrepararPessoa(var Pessoa: TPessoa): string;
function ErroEndereco(const CEP, Municipio, UF, IBGE: string): string;

type
  ICadastroService = interface
    function GravarPessoa(var Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
  end;

  TCadastroService = class(TInterfacedObject, ICadastroService)
  private
    FRepositorio: IPessoaRepository;
  public
    constructor Create(const Repositorio: IPessoaRepository);
    function GravarPessoa(var Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
  end;

implementation

function PrepararPessoa(var Pessoa: TPessoa): string;
begin
  Pessoa.Nome := Trim(Pessoa.Nome);
  Pessoa.Documento := NormalizarDocumento(Pessoa.Documento);
  if Pessoa.Nome = '' then Exit('Informe o nome ou a razão social.');
  if not Pessoa.AceitaDocumento then
    Exit('Confira o documento. Empresas exigem CNPJ. Clientes e fornecedores aceitam CPF ou CNPJ.');
  Result := '';
end;

function ErroEndereco(const CEP, Municipio, UF, IBGE: string): string;
const
  UFs = '|AC|AL|AP|AM|BA|CE|DF|ES|GO|MA|MT|MS|MG|PA|PB|PR|PE|PI|RJ|RN|RS|RO|RR|SC|SP|SE|TO|';
begin
  if (CEP <> '') and ((Length(CEP) <> 8) or not SoDigitos(CEP)) then
    Exit('Confira o CEP.');
  if (Trim(Municipio) = '') or (Length(UF) <> 2) or (Pos('|' + UF + '|', UFs) = 0) then
    Exit('Informe o município e uma UF válida.');
  if (IBGE <> '') and ((Length(IBGE) <> 7) or not SoDigitos(IBGE)) then
    Exit('O código IBGE deve ter sete dígitos.');
  Result := '';
end;

constructor TCadastroService.Create(const Repositorio: IPessoaRepository);
begin
  inherited Create;
  if Repositorio = nil then raise EArgumentNilException.Create('Repositorio');
  FRepositorio := Repositorio;
end;

function TCadastroService.GravarPessoa(var Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
var
  Erro: string;
begin
  if Alterar then
  begin
    if Pessoa.ID <= 0 then raise EArgumentException.Create('Selecione uma pessoa.');
  end
  else
  begin
    Erro := PrepararPessoa(Pessoa);
    if Erro <> '' then raise EArgumentException.Create(Erro);
  end;
  Result := FRepositorio.GravarPessoa(Pessoa, Enderecos, Alterar);
end;

end.
