unit TestDocumentos;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestDocumentos = class
  public
    [Test] procedure NormalizaMascara;
    [Test] procedure CPFValido;
    [Test] procedure CPFInvalido;
    [Test] procedure EmpresaRecusaCPF;
    [Test] procedure CNPJValido;
    [Test] procedure CNPJAlfanumerico;
    [Test] procedure CNPJInvalido;
    [Test] procedure Repetido;
    [Test] procedure Vazio;

  end;

implementation

uses uDocumentos;

procedure TTestDocumentos.NormalizaMascara;
begin
  Assert.IsTrue(NormalizarDocumento(' 12.abc.345/01de-35 ') = '12ABC34501DE35');
end;

procedure TTestDocumentos.CPFValido;
begin
  Assert.IsTrue(DocumentoValido('529.982.247-25', False));
end;

procedure TTestDocumentos.CPFInvalido;
begin
  Assert.IsTrue(not DocumentoValido('529.982.247-26', False));
end;

procedure TTestDocumentos.EmpresaRecusaCPF;
begin
  Assert.IsTrue(not DocumentoValido('52998224725', True));
end;

procedure TTestDocumentos.CNPJValido;
begin
  Assert.IsTrue(DocumentoValido('11.222.333/0001-81', True));
end;

procedure TTestDocumentos.CNPJAlfanumerico;
begin
  Assert.IsTrue(DocumentoValido('12.ABC.345/01DE-35', True));
end;

procedure TTestDocumentos.CNPJInvalido;
begin
  Assert.IsTrue(not DocumentoValido('11.222.333/0001-82', True));
end;

procedure TTestDocumentos.Repetido;
begin
  Assert.IsTrue(not DocumentoValido('00000000000', False));
end;

procedure TTestDocumentos.Vazio;
begin
  Assert.IsTrue(not DocumentoValido('', False));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestDocumentos);

end.
