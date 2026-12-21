unit TestProdutos;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestProdutos = class
  public
    [Test] procedure TamanhosGTIN;
    [Test] procedure GTINCurto;
    [Test] procedure GTINLongo;
    [Test] procedure CodigoComLetras;
    [Test] procedure CodigoComZeroInicial;

  end;

implementation

uses uRegrasComerciais, uDocumentos;

procedure TTestProdutos.TamanhosGTIN;
begin
  Assert.IsTrue(TamanhoGTINValido('12345678') and TamanhoGTINValido('123456789012')
    and TamanhoGTINValido('7894900011517') and TamanhoGTINValido('12345678901234'));
end;

procedure TTestProdutos.GTINCurto;
begin
  Assert.IsTrue(not TamanhoGTINValido('1234567'));
end;

procedure TTestProdutos.GTINLongo;
begin
  Assert.IsTrue(not TamanhoGTINValido('123456789012345'));
end;

procedure TTestProdutos.CodigoComLetras;
begin
  Assert.IsTrue(not SoDigitos('84713A12'));
end;

procedure TTestProdutos.CodigoComZeroInicial;
begin
  Assert.IsTrue(SoDigitos('01234567'));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestProdutos);

end.
