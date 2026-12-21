unit uCadastroService;

interface

uses System.SysUtils, uPessoa, uDocumentos;

function PrepararPessoa(var Pessoa: TPessoa): string;
function ErroEndereco(const CEP, Municipio, UF, IBGE: string): string;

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

end.
