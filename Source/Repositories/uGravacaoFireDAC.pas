unit uGravacaoFireDAC;

interface

uses FireDAC.Comp.Client, uContratosGravacao, uPessoa, uEnderecos, uProduto, uPedido, uNotaFiscal;

type
  TGravacaoFireDAC = class(TInterfacedObject, IPessoaRepository, IProdutoRepository, IPedidoRepository, IFinanceiroRepository, IFiscalRepository)
  private
    FConexao: TFDConnection;
  public
    constructor Create(Conexao: TFDConnection);
    function GravarPessoa(const Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
    function GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
    function GravarPedido(const Pedido: TPedido; const Estado: string): Integer;
    procedure BaixarTitulo(ID: Integer; Juros, Total: Currency; Versao: Integer);
    procedure RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
  end;

implementation

uses System.SysUtils, uPessoaRepository, uProdutoRepository, uPedidoRepository,
  uFinanceiroRepository, uFiscalRepository;

constructor TGravacaoFireDAC.Create(Conexao: TFDConnection);
begin
  inherited Create;
  if Conexao = nil then raise EArgumentNilException.Create('Conexao');
  FConexao := Conexao;
end;

function TGravacaoFireDAC.GravarPessoa(const Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
begin
  Result := uPessoaRepository.GravarPessoa(FConexao, Pessoa, Enderecos, Alterar);
end;

function TGravacaoFireDAC.GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
begin
  Result := uProdutoRepository.GravarCatalogo(FConexao, Dados);
end;

function TGravacaoFireDAC.GravarPedido(const Pedido: TPedido; const Estado: string): Integer;
begin
  Result := uPedidoRepository.GravarPedido(FConexao, Pedido, Estado);
end;

procedure TGravacaoFireDAC.BaixarTitulo(ID: Integer; Juros, Total: Currency; Versao: Integer);
begin
  uFinanceiroRepository.BaixarTitulo(FConexao, ID, Juros, Total, Versao);
end;

procedure TGravacaoFireDAC.RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
begin
  uFiscalRepository.RegistrarNota(FConexao, Nota, Estado, Codigo, Motivo, Resposta, XML, Chave, Protocolo);
end;

end.
