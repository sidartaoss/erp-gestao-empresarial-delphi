unit TestModels;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestModels = class
  public
    [Test] procedure ClienteComCPF;
    [Test] procedure EmpresaSemCNPJ;
    [Test] procedure FornecedorComCNPJ;
    [Test] procedure GTINOpcional;
    [Test] procedure GTINComLetra;
    [Test] procedure RegraSemTermino;
    [Test] procedure RegraComFimAnterior;
    [Test] procedure PedidoVazio;
    [Test] procedure PedidoArredondaCadaLinha;
    [Test] procedure PedidoSemDataFinal;
    [Test] procedure PedidoPeriodoInvertido;
    [Test] procedure PedidoMesmoDia;
    [Test] procedure JurosAntesDoVencimento;
    [Test] procedure JurosNoVencimento;
    [Test] procedure JurosDeTresDias;
    [Test] procedure SerieNosLimites;
    [Test] procedure SerieForaDosLimites;
    [Test] procedure NumeroRespeitaInicio;
    [Test] procedure NumeroPreservaSequencia;
    [Test] procedure EnvioExigePedidoConfirmado;
    [Test] procedure ConsultaNaoExigeNovoBloqueio;
    [Test] procedure PrincipalPreservaOutro;
    [Test] procedure ReiniciarLimpaExclusoes;
    [Test] procedure RemocaoNovaNaoExcluiNoBanco;
    [Test] procedure ExclusaoMantemID;
  end;

implementation

uses uPessoa, uEnderecos, uProduto, uItemVenda, uPedido, uTitulo, uNotaFiscal;

procedure TTestModels.ClienteComCPF;
var
  P: TPessoa;
begin
  P.Tipo := tcCliente;
  P.Documento := '52998224725';
  Assert.IsTrue(P.AceitaDocumento);
end;

procedure TTestModels.EmpresaSemCNPJ;
var
  P: TPessoa;
begin
  P.Tipo := tcEmpresa;
  P.Documento := '52998224725';
  Assert.IsTrue(not P.AceitaDocumento);
end;

procedure TTestModels.FornecedorComCNPJ;
var
  P: TPessoa;
begin
  P.Tipo := tcFornecedor;
  P.Documento := '11222333000181';
  Assert.IsTrue(P.AceitaDocumento);
end;

procedure TTestModels.GTINOpcional;
var
  P: TProduto;
begin
  P.GTIN := '';
  Assert.IsTrue(P.GTINPermitido);
end;

procedure TTestModels.GTINComLetra;
var
  P: TProduto;
begin
  P.GTIN := '1234X678';
  Assert.IsTrue(not P.GTINPermitido);
end;

procedure TTestModels.RegraSemTermino;
var
  R: TRegraTributaria;
begin
  R.Inicio := 10;
  R.Fim := 0;
  R.TemFim := False;
  Assert.IsTrue(R.PeriodoValido);
end;

procedure TTestModels.RegraComFimAnterior;
var
  R: TRegraTributaria;
begin
  R.Inicio := 10;
  R.Fim := 9;
  R.TemFim := True;
  Assert.IsTrue(not R.PeriodoValido);
end;

procedure TTestModels.PedidoVazio;
begin
  Assert.IsTrue(TPedido.Total(nil) = 0);
end;

procedure TTestModels.PedidoArredondaCadaLinha;
var
  Itens: TArray<TItemVenda>;
begin
  SetLength(Itens, 2);
  Itens[0].Quantidade := 0.5;
  Itens[0].Unitario := 0.01;
  Itens[1] := Itens[0];
  Assert.IsTrue(TPedido.Total(Itens) = Currency(0.02));
  Assert.IsTrue(TPedido.Total(Itens, 0) = Currency(0.01));
end;

procedure TTestModels.PedidoSemDataFinal;
begin
  Assert.IsTrue(TPedido.PeriodoValido(True, False, 10, 9));
end;

procedure TTestModels.PedidoPeriodoInvertido;
begin
  Assert.IsTrue(not TPedido.PeriodoValido(True, True, 10, 9));
end;

procedure TTestModels.PedidoMesmoDia;
begin
  Assert.IsTrue(TPedido.PeriodoValido(True, True, 10.75, 10.25));
end;

procedure TTestModels.JurosAntesDoVencimento;
begin
  Assert.IsTrue(TTitulo.Juros(100, 20, 15) = 0);
end;

procedure TTestModels.JurosNoVencimento;
begin
  Assert.IsTrue(TTitulo.Juros(100, 20, 20) = 0);
end;

procedure TTestModels.JurosDeTresDias;
begin
  Assert.IsTrue(TTitulo.Juros(100, 20, 23) = Currency(0.99));
end;

procedure TTestModels.SerieNosLimites;
begin
  Assert.IsTrue(TNotaFiscal.SerieValida(1) and TNotaFiscal.SerieValida(889));
end;

procedure TTestModels.SerieForaDosLimites;
begin
  Assert.IsTrue(not TNotaFiscal.SerieValida(0) and not TNotaFiscal.SerieValida(890));
end;

procedure TTestModels.NumeroRespeitaInicio;
begin
  Assert.IsTrue(TNotaFiscal.ProximoNumero(3, 100) = 100);
end;

procedure TTestModels.NumeroPreservaSequencia;
begin
  Assert.IsTrue(TNotaFiscal.ProximoNumero(101, 100) = 101);
end;

procedure TTestModels.EnvioExigePedidoConfirmado;
var
  N: TNotaFiscal;
begin
  N.Estado := 'VALIDADA';
  Assert.IsTrue(N.ExigePedidoConfirmado('PENDENTE'));
end;

procedure TTestModels.ConsultaNaoExigeNovoBloqueio;
var
  N: TNotaFiscal;
begin
  N.Estado := 'PENDENTE';
  Assert.IsTrue(not N.ExigePedidoConfirmado('AUTORIZADA'));
end;

procedure TTestModels.PrincipalPreservaOutro;
var
  L: TEnderecos;
begin
  L := TEnderecos.Create(True);
  try
    L.Add(TEndereco.Create);
    L.Add(TEndereco.Create);
    L[0].ID := 1;
    L[1].ID := 2;
    L.TornarPrincipal(1);
    Assert.IsTrue((L[0].ID = 2) and (L[1].ID = 1));
  finally
    L.Free;
  end;
end;

procedure TTestModels.ReiniciarLimpaExclusoes;
var
  L: TEnderecos;
begin
  L := TEnderecos.Create(True);
  try
    L.Add(TEndereco.Create);
    L.Add(TEndereco.Create);
    L[0].ID := 1;
    L[1].ID := 2;
    L.Remover(0);
    L.Reiniciar;
    Assert.IsTrue((L.Count = 0) and (Length(L.Removidos) = 0));
  finally
    L.Free;
  end;
end;

procedure TTestModels.RemocaoNovaNaoExcluiNoBanco;
var
  L: TEnderecos;
begin
  L := TEnderecos.Create(True);
  try
    L.Add(TEndereco.Create);
    L.Add(TEndereco.Create);
    L[0].ID := 1;
    L[1].ID := 2;
    L[1].ID := 0;
    L.Remover(1);
    Assert.IsTrue(Length(L.Removidos) = 0);
  finally
    L.Free;
  end;
end;

procedure TTestModels.ExclusaoMantemID;
var
  L: TEnderecos;
begin
  L := TEnderecos.Create(True);
  try
    L.Add(TEndereco.Create);
    L.Add(TEndereco.Create);
    L[0].ID := 1;
    L[1].ID := 2;
    L.Remover(1);
    Assert.IsTrue((Length(L.Removidos) = 1) and (L.Removidos[0] = 2));
  finally
    L.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestModels);

end.
