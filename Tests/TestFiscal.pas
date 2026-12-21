unit TestFiscal;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestFiscal = class
  public
    [Test] procedure LocalidadeCompativel;
    [Test] procedure CodigoDeOutraUF;
    [Test] procedure CEPIncompleto;
    [Test] procedure IBGEComLetra;
    [Test] procedure ProdutoInativo;
    [Test] procedure TotalPositivo;
    [Test] procedure DiferencaDeCentavo;
    [Test] procedure TotalZerado;

  end;

implementation

uses uRegrasComerciais;

procedure TTestFiscal.LocalidadeCompativel;
begin
  Assert.IsTrue(LocalidadeValida('01310100', '3550308', '35'));
end;

procedure TTestFiscal.CodigoDeOutraUF;
begin
  Assert.IsTrue(not LocalidadeValida('01310100', '3550308', '33'));
end;

procedure TTestFiscal.CEPIncompleto;
begin
  Assert.IsTrue(not LocalidadeValida('0131010', '3550308', '35'));
end;

procedure TTestFiscal.IBGEComLetra;
begin
  Assert.IsTrue(not LocalidadeValida('01310100', '355030A', '35'));
end;

procedure TTestFiscal.ProdutoInativo;
begin
  Assert.IsTrue(not ItemCompativelNFe('0', '00', '5102', '0'));
end;

procedure TTestFiscal.TotalPositivo;
begin
  Assert.IsTrue(TotalPedidoConfere(300, 300));
end;

procedure TTestFiscal.DiferencaDeCentavo;
begin
  Assert.IsTrue(not TotalPedidoConfere(300, 299.99));
end;

procedure TTestFiscal.TotalZerado;
begin
  Assert.IsTrue(not TotalPedidoConfere(0, 0));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestFiscal);

end.
