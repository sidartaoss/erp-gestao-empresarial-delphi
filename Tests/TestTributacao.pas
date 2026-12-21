unit TestTributacao;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestTributacao = class
  public
    [Test] procedure VigenciaMesmoDia;
    [Test] procedure VigenciaPosterior;
    [Test] procedure PeriodoInvertido;
    [Test] procedure PerfilInterno;
    [Test] procedure CFOPDivergente;
    [Test] procedure CSTDivergente;
    [Test] procedure OrigemDivergente;

  end;

implementation

uses uRegrasComerciais;

procedure TTestTributacao.VigenciaMesmoDia;
begin
  Assert.IsTrue(VigenciaValida(45000, 45000));
end;

procedure TTestTributacao.VigenciaPosterior;
begin
  Assert.IsTrue(VigenciaValida(45000, 45001));
end;

procedure TTestTributacao.PeriodoInvertido;
begin
  Assert.IsTrue(not VigenciaValida(45001, 45000));
end;

procedure TTestTributacao.PerfilInterno;
begin
  Assert.IsTrue(ItemCompativelNFe('1', '00', '5102', '0'));
end;

procedure TTestTributacao.CFOPDivergente;
begin
  Assert.IsTrue(not ItemCompativelNFe('1', '00', '6102', '0'));
end;

procedure TTestTributacao.CSTDivergente;
begin
  Assert.IsTrue(not ItemCompativelNFe('1', '40', '5102', '0'));
end;

procedure TTestTributacao.OrigemDivergente;
begin
  Assert.IsTrue(not ItemCompativelNFe('1', '00', '5102', '1'));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestTributacao);

end.
