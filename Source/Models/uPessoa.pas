unit uPessoa;

interface

type
  TTipoCadastro = (tcEmpresa, tcCliente, tcFornecedor);
  TPessoa = record
    ID, Versao: Integer;
    Tipo: TTipoCadastro;
    Nome, Fantasia, Documento, IE, Telefone, Email: string;
    function AceitaDocumento: Boolean;
  end;

implementation

uses uDocumentos;

function TPessoa.AceitaDocumento: Boolean;
begin
  Result := DocumentoValido(Documento, Tipo = tcEmpresa);
end;

end.
