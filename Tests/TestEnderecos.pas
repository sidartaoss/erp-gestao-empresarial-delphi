unit TestEnderecos;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestEnderecos = class
  public
    [Test] procedure DescricaoMinima;
    [Test] procedure DescricaoCompleta;
    [Test] procedure RemoveSomenteSelecionado;

  end;

implementation

uses uEnderecos;

procedure TTestEnderecos.DescricaoMinima;
var
  E: TEndereco;
begin
  E := TEndereco.Create;
  try
    E.Finalidade := 'F';
    E.Rua := 'Rua A';
    Assert.AreEqual('Fiscal   |   Rua A', E.Descricao);
  finally
    E.Free;
  end;
end;

procedure TTestEnderecos.DescricaoCompleta;
var
  E: TEndereco;
begin
  E := TEndereco.Create;
  try
    E.Finalidade := 'E';
    E.Rua := 'Rua B';
    E.Numero := '42';
    E.Complemento := 'Sala 2';
    E.Bairro := 'Centro';
    E.Municipio := 'Itu';
    E.UF := 'SP';
    E.CEP := '13300000';
    Assert.AreEqual('Entrega   |   Rua B, 42 - Sala 2 - Centro   |   Itu/SP   |   13300000', E.Descricao);
  finally
    E.Free;
  end;
end;

procedure TTestEnderecos.RemoveSomenteSelecionado;
var
  Lista: TEnderecos;
begin
  Lista := TEnderecos.Create(True);
  try
    Lista.Add(TEndereco.Create);
    Lista.Add(TEndereco.Create);
    Lista[0].ID := 10;
    Lista[1].ID := 20;
    Lista.Remover(0);
    Assert.AreEqual(1, Lista.Count);
    Assert.AreEqual(20, Lista[0].ID);
  finally
    Lista.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestEnderecos);

end.
