unit uContratosGravacao;

interface

uses uPessoa, uEnderecos, uProduto, uPedido, uNotaFiscal;

type
  IPessoaRepository = interface
    function GravarPessoa(const Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
  end;

  IProdutoRepository = interface
    function GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
  end;

  IPedidoRepository = interface
    function GravarPedido(const Pedido: TPedido; const Estado: string): Integer;
  end;

  IFinanceiroRepository = interface
    procedure BaixarTitulo(ID: Integer; Juros, Total: Currency; Versao: Integer);
  end;

  IFiscalRepository = interface
    procedure RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
  end;

implementation

end.
