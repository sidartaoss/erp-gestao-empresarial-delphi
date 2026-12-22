unit TestInjecao;

interface

uses System.SysUtils, DUnitX.TestFramework, uContratosGravacao,
  uPessoa, uEnderecos, uProduto, uPedido, uNotaFiscal,
  uCadastroService, uTributacaoService, uPedidoService, uFinanceiroService, uNFeService;

type
  EFalhaSimulada = class(Exception);

  TMockGravacao = class(TInterfacedObject, IPessoaRepository, IProdutoRepository,
    IPedidoRepository, IFinanceiroRepository, IFiscalRepository)
  private
    procedure Registrar(const Operacao: string);
  public
    Chamadas: Integer;
    Documento, EstadoRecebido: string;
    Tipo: TTipoCatalogo;
    Valor: Currency;
    Falhar: Boolean;
    function GravarPessoa(const Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
    function GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
    function GravarPedido(const Pedido: TPedido; const Estado: string): Integer;
    procedure BaixarTitulo(ID: Integer; Juros, Total: Currency; Versao: Integer);
    procedure RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
  end;

  [TestFixture]
  TTestInjecao = class
  private
    Mock: TMockGravacao;
    Cadastro: ICadastroService;
    Catalogo: ITributacaoService;
    Vendas: IPedidoService;
    Financeiro: IFinanceiroService;
    Fiscal: INFeService;
    Pedido: TPedido;
    Dados: TRegistroCatalogo;
    Pessoa: TPessoa;
    Nota: TNotaFiscal;
    Resumo: TResumoTitulo;
  public
    [Setup] procedure Preparar;
    [TearDown] procedure Liberar;
    [Test] procedure ClienteNormalizado;
    [Test] procedure EmpresaSemCNPJ;
    [Test] procedure PessoaSemNome;
    [Test] procedure SituacaoSemID;
    [Test] procedure ProdutoValido;
    [Test] procedure NCMIncompleto;
    [Test] procedure RegraSemCFOP;
    [Test] procedure GrupoSemNCM;
    [Test] procedure NovoPedido;
    [Test] procedure PedidoSemCliente;
    [Test] procedure QuantidadeInvalida;
    [Test] procedure PedidoSemItens;
    [Test] procedure ConfirmarPedido;
    [Test] procedure CanceladoNaoConfirma;
    [Test] procedure FalhaSemRepetir;
    [Test] procedure BaixaComTotal;
    [Test] procedure BloquearBaixa;
    [Test] procedure BaixaSemID;
    [Test] procedure RegistroFiscal;
    [Test] procedure NotaSemEmitente;
    [Test] procedure NotaSemPedido;
    [Test] procedure NotaSemProtocolo;
    [Test] procedure NotaSemXML;
    [Test] procedure SemRepositorio;
  end;

implementation

procedure TMockGravacao.Registrar(const Operacao: string);
begin
  Inc(Chamadas);
  if Falhar then raise EFalhaSimulada.Create(Operacao);
end;

function TMockGravacao.GravarPessoa(const Pessoa: TPessoa; Enderecos: TEnderecos; Alterar: Boolean): Integer;
begin
  Documento := Pessoa.Documento;
  Registrar('GravarPessoa');
  Result := 42;
end;

function TMockGravacao.GravarCatalogo(const Dados: TRegistroCatalogo): Integer;
begin
  Tipo := Dados.Tipo;
  Registrar('GravarCatalogo');
  Result := 42;
end;

function TMockGravacao.GravarPedido(const Pedido: TPedido; const Estado: string): Integer;
begin
  EstadoRecebido := Estado;
  Registrar('GravarPedido');
  Result := 42;
end;

procedure TMockGravacao.BaixarTitulo(ID: Integer; Juros, Total: Currency; Versao: Integer);
begin
  Valor := Total;
  Registrar('BaixarTitulo');
end;

procedure TMockGravacao.RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
begin
  EstadoRecebido := Estado;
  Registrar('RegistrarNota');
end;

procedure TTestInjecao.Preparar;
begin
  Mock := TMockGravacao.Create;
  Cadastro := TCadastroService.Create(Mock);
  Catalogo := TTributacaoService.Create(Mock);
  Vendas := TPedidoService.Create(Mock);
  Financeiro := TFinanceiroService.Create(Mock);
  Fiscal := TNFeService.Create(Mock);
  Pessoa := Default(TPessoa);
  Pessoa.Tipo := tcCliente;
  Pessoa.Nome := 'Cliente';
  Pessoa.Documento := '529.982.247-25';
  Dados := Default(TRegistroCatalogo);
  Dados.Tipo := tcProduto;
  Dados.Produto.NCM := '84713012';
  Pedido := Default(TPedido);
  Pedido.ClienteID := 1;
  SetLength(Pedido.Itens, 1);
  Pedido.Itens[0].ProdutoID := 2;
  Pedido.Itens[0].Quantidade := 1;
  Pedido.Itens[0].Unitario := 150;
  Resumo := ResumirTitulo('ABERTO', 'R', 150, 0, 0, 10, 10);
  Nota := Default(TNotaFiscal);
  Nota.Pedido := 8;
  Nota.Emitente := 1;
end;

procedure TTestInjecao.Liberar;
begin
  Mock := nil;
  Cadastro := nil;
  Catalogo := nil;
  Vendas := nil;
  Financeiro := nil;
  Fiscal := nil;
end;

procedure TTestInjecao.ClienteNormalizado;
begin
  Assert.AreEqual(42, Cadastro.GravarPessoa(Pessoa, nil, False));
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.AreEqual('52998224725', Mock.Documento);
end;

procedure TTestInjecao.EmpresaSemCNPJ;
begin
  Pessoa.Tipo := tcEmpresa;
  try
    Cadastro.GravarPessoa(Pessoa, nil, False);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.PessoaSemNome;
begin
  Pessoa.Nome := ' ';
  try
    Cadastro.GravarPessoa(Pessoa, nil, False);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.SituacaoSemID;
begin
  try
    Cadastro.GravarPessoa(Pessoa, nil, True);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.ProdutoValido;
begin
  Assert.AreEqual(42, Catalogo.GravarCatalogo(Dados));
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.IsTrue(Mock.Tipo = tcProduto);
end;

procedure TTestInjecao.NCMIncompleto;
begin
  Dados.Produto.NCM := '123';
  try
    Catalogo.GravarCatalogo(Dados);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.RegraSemCFOP;
begin
  Dados.Tipo := tcRegra;
  try
    Catalogo.GravarCatalogo(Dados);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.GrupoSemNCM;
begin
  Dados.Tipo := tcGrupo; Dados.Descricao := 'Grupo';
  Catalogo.GravarCatalogo(Dados);
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.IsTrue(Mock.Tipo = tcGrupo);
end;

procedure TTestInjecao.NovoPedido;
begin
  Assert.AreEqual(42, Vendas.GravarPedido(Pedido, '', 'RASCUNHO'));
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.AreEqual('RASCUNHO', Mock.EstadoRecebido);
end;

procedure TTestInjecao.PedidoSemCliente;
begin
  Pedido.ClienteID := 0;
  try
    Vendas.GravarPedido(Pedido, '', 'RASCUNHO');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.QuantidadeInvalida;
begin
  Pedido.Itens[0].Quantidade := 0;
  try
    Vendas.GravarPedido(Pedido, '', 'RASCUNHO');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.PedidoSemItens;
begin
  Pedido.Itens := nil;
  try
    Vendas.GravarPedido(Pedido, '', 'RASCUNHO');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.ConfirmarPedido;
begin
  Pedido.ID := 8;
  Vendas.GravarPedido(Pedido, 'RASCUNHO', 'CONFIRMADO');
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.AreEqual('CONFIRMADO', Mock.EstadoRecebido);
end;

procedure TTestInjecao.CanceladoNaoConfirma;
begin
  Pedido.ID := 8;
  try
    Vendas.GravarPedido(Pedido, 'CANCELADO', 'CONFIRMADO');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.FalhaSemRepetir;
begin
  Mock.Falhar := True;
  try
    Vendas.GravarPedido(Pedido, '', 'RASCUNHO');
    Assert.Fail('Exceção esperada');
  except
    on E: EFalhaSimulada do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(1, Mock.Chamadas);
end;

procedure TTestInjecao.BaixaComTotal;
begin
  Financeiro.BaixarTitulo(9, Resumo);
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.IsTrue(Mock.Valor = 150);
end;

procedure TTestInjecao.BloquearBaixa;
begin
  Resumo.PodeBaixar := False;
  try
    Financeiro.BaixarTitulo(9, Resumo);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.BaixaSemID;
begin
  try
    Financeiro.BaixarTitulo(0, Resumo);
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.RegistroFiscal;
begin
  Fiscal.RegistrarNota(Nota, 'AUTORIZADA', 100, '', '', '<teste/>', 'chave', '123');
  Assert.AreEqual(1, Mock.Chamadas);
  Assert.AreEqual('AUTORIZADA', Mock.EstadoRecebido);
end;

procedure TTestInjecao.NotaSemEmitente;
begin
  Nota.Emitente := 0;
  try
    Fiscal.RegistrarNota(Nota, 'AUTORIZADA', 100, '', '', '<teste/>', 'chave', '123');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.NotaSemPedido;
begin
  Nota.Pedido := 0;
  try
    Fiscal.RegistrarNota(Nota, 'AUTORIZADA', 100, '', '', '<teste/>', 'chave', '123');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.NotaSemProtocolo;
begin
  try
    Fiscal.RegistrarNota(Nota, 'AUTORIZADA', 100, '', '', '<teste/>', 'chave', '');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.NotaSemXML;
begin
  try
    Fiscal.RegistrarNota(Nota, 'AUTORIZADA', 100, '', '', '', 'chave', '123');
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

procedure TTestInjecao.SemRepositorio;
begin
  try
    TPedidoService.Create(nil).Free;
    Assert.Fail('Exceção esperada');
  except
    on E: EArgumentNilException do Assert.IsTrue(E.Message <> '');
  end;
  Assert.AreEqual(0, Mock.Chamadas);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestInjecao);

end.
