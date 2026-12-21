unit TestRepositories;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestRepositories = class
  public
    [Test] procedure CatalogoSemFiltro;
    [Test] procedure CatalogoComFiltro;
    [Test] procedure PedidosSemFiltros;
    [Test] procedure PedidosComCliente;
    [Test] procedure PedidosComSituacao;
    [Test] procedure PedidosInicioInclusivo;
    [Test] procedure PedidosFimInclusivo;
  end;

implementation

uses uProduto, uProdutoRepository, uPedidoRepository;

procedure TTestRepositories.CatalogoSemFiltro;
var
  Tipo: TTipoCatalogo;
begin
  for Tipo := Low(TTipoCatalogo) to High(TTipoCatalogo) do
  begin
    Assert.IsTrue(Pos(':B', SQLCatalogo(Tipo, False)) = 0);
    Assert.IsTrue(Pos(' order by ', SQLCatalogo(Tipo, False)) > 0);
  end;
end;

procedure TTestRepositories.CatalogoComFiltro;
var
  Tipo: TTipoCatalogo;
begin
  for Tipo := Low(TTipoCatalogo) to High(TTipoCatalogo) do
    Assert.IsTrue(Pos('containing :B', SQLCatalogo(Tipo, True)) > 0);
end;

procedure TTestRepositories.PedidosSemFiltros;
begin
  Assert.IsTrue(Pos(':', SQLPedidos(False, False, False, False)) = 0);
end;

procedure TTestRepositories.PedidosComCliente;
var
  S: string;
begin
  S := SQLPedidos(True, False, False, False);
  Assert.IsTrue((Pos(':NUM', S) > 0) and (Pos(':NOME', S) > 0) and (Pos(':ST', S) = 0));
end;

procedure TTestRepositories.PedidosComSituacao;
begin
  Assert.IsTrue(Pos('P.SITUACAO=:ST', SQLPedidos(False, True, False, False)) > 0);
end;

procedure TTestRepositories.PedidosInicioInclusivo;
begin
  Assert.IsTrue(Pos('V.EMISSAO>=:INICIO', SQLPedidos(False, False, True, False)) > 0);
end;

procedure TTestRepositories.PedidosFimInclusivo;
begin
  Assert.IsTrue(Pos('V.EMISSAO<=:FIM', SQLPedidos(False, False, False, True)) > 0);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRepositories);

end.
