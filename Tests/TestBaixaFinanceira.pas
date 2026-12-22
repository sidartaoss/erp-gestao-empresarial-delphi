unit TestBaixaFinanceira;

interface

uses DUnitX.TestFramework, System.SysUtils, uTitulo, uFinanceiroService,
  uPagamentoParcial, uBaixaFinanceiraService, uParcela;

type
  [TestFixture]
  TTestBaixaFinanceira = class
  public
    [Test] procedure ReabertoFuturo;
    [Test] procedure ReabertoHoje;
    [Test] procedure ReabertoVencido;
    [Test] procedure ParcialVencido;
    [Test] procedure ParcialHoje;
    [Test] procedure ReabertoPermiteBaixar;
    [Test] procedure ReabertoPermiteBoleto;
    [Test] procedure JurosReaberto;
    [Test] procedure Amortiza;
    [Test] procedure SaldoParcial;
    [Test] procedure Quita;
    [Test] procedure PriorizaJuros;
    [Test] procedure SoJuros;
    [Test] procedure JurosIncompletos;
    [Test] procedure TotalPendente;
    [Test] procedure Centavo;
    [Test] procedure JurosLimitados;
    [Test] procedure SemSaldo;
    [Test] procedure JurosNegativos;
    [Test] procedure Zero;
    [Test] procedure Negativo;
    [Test] procedure Excedente;
    [Test] procedure FracaoCentavo;
    [Test] procedure Vazio;
    [Test] procedure Moeda;
    [Test] procedure Milhar;
    [Test] procedure TresCasas;
    [Test] procedure DuasVirgulas;
    [Test] procedure SemInteiro;
    [Test] procedure SemDecimal;
    [Test] procedure Sinal;
    [Test] procedure TextoZero;
    [Test] procedure LeCentavos;
    [Test] procedure LeInteiro;
    [Test] procedure ArredondaMeio;
    [Test] procedure BloqueiaCancelamento;
    [Test] procedure PermiteComplemento;
    [Test] procedure BloqueiaBoleto;
    [Test] procedure PreservaVersao;
    [Test] procedure SomaPendentes;
  end;

implementation

procedure TTestBaixaFinanceira.Amortiza;
begin
  Assert.AreEqual<Currency>(40,SimularBaixa(100,0,40).Amortizado);
end;

procedure TTestBaixaFinanceira.SaldoParcial;
begin
  Assert.AreEqual<Currency>(60,SimularBaixa(100,0,40).Saldo);
end;

procedure TTestBaixaFinanceira.Quita;
begin
  Assert.AreEqual<Currency>(0,SimularBaixa(100,2,102).Restante);
end;

procedure TTestBaixaFinanceira.PriorizaJuros;
begin
  Assert.AreEqual<Currency>(1,SimularBaixa(100,5,6).Amortizado);
end;

procedure TTestBaixaFinanceira.SoJuros;
begin
  Assert.AreEqual<Currency>(100,SimularBaixa(100,5,5).Saldo);
end;

procedure TTestBaixaFinanceira.JurosIncompletos;
begin
  Assert.AreEqual<Currency>(3,SimularBaixa(100,5,2).JurosPendentes);
end;

procedure TTestBaixaFinanceira.TotalPendente;
begin
  Assert.AreEqual<Currency>(103,SimularBaixa(100,5,2).Restante);
end;

procedure TTestBaixaFinanceira.Centavo;
begin
  Assert.AreEqual<Currency>(0.99,SimularBaixa(1,0,0.01).Saldo);
end;

procedure TTestBaixaFinanceira.JurosLimitados;
begin
  Assert.AreEqual<Currency>(2,SimularBaixa(10,3,2).JurosPagos);
end;

procedure TTestBaixaFinanceira.SemSaldo;
begin
  try
    SimularBaixa(0,0,1);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.JurosNegativos;
begin
  try
    SimularBaixa(10,-1,5);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.Zero;
begin
  try
    SimularBaixa(10,0,0);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.Negativo;
begin
  try
    SimularBaixa(10,0,-1);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.Excedente;
begin
  try
    SimularBaixa(10,1,11.01);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.FracaoCentavo;
begin
  try
    SimularBaixa(10,0,1.001);
    Assert.Fail('Pagamento inválido aceito');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestBaixaFinanceira.Vazio;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('',Valor));
end;

procedure TTestBaixaFinanceira.Moeda;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('R$ 1',Valor));
end;

procedure TTestBaixaFinanceira.Milhar;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('1.000',Valor));
end;

procedure TTestBaixaFinanceira.TresCasas;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('0,001',Valor));
end;

procedure TTestBaixaFinanceira.DuasVirgulas;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('1,,2',Valor));
end;

procedure TTestBaixaFinanceira.SemInteiro;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento(',5',Valor));
end;

procedure TTestBaixaFinanceira.SemDecimal;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('1,',Valor));
end;

procedure TTestBaixaFinanceira.Sinal;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('-1',Valor));
end;

procedure TTestBaixaFinanceira.TextoZero;
var
  Valor: Currency;
begin
  Assert.IsFalse(LerPagamento('0,00',Valor));
end;

procedure TTestBaixaFinanceira.LeCentavos;
var
  Valor: Currency;
begin
  Assert.IsTrue(LerPagamento(' 12,34 ',Valor));
  Assert.AreEqual<Currency>(12.34,Valor);
end;

procedure TTestBaixaFinanceira.LeInteiro;
var
  Valor: Currency;
begin
  Assert.IsTrue(LerPagamento('50',Valor));
end;

procedure TTestBaixaFinanceira.ArredondaMeio;
begin
  Assert.AreEqual<Currency>(0.17,TTitulo.Juros(50,1,2));
end;

procedure TTestBaixaFinanceira.BloqueiaCancelamento;
var
  Dados: TResumoRecebiveis;
begin
  Dados := Default(TResumoRecebiveis);
  Dados.Parciais := 1;
  Assert.IsTrue(Dados.TemBaixa);
end;

procedure TTestBaixaFinanceira.PermiteComplemento;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('PARCIAL','R',100,0,20,1,2,2,4);
  Assert.IsTrue(R.PodeBaixar);
end;

procedure TTestBaixaFinanceira.BloqueiaBoleto;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('PARCIAL','R',100,0,20,1,2,2,4);
  Assert.IsFalse(R.PodePrepararBoleto);
end;

procedure TTestBaixaFinanceira.PreservaVersao;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('PARCIAL','R',100,0,20,1,2,2,4);
  Assert.AreEqual(4,R.Versao);
end;

procedure TTestBaixaFinanceira.SomaPendentes;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('PARCIAL','R',100,0,20,1,2,2,4);
  Assert.AreEqual<Currency>(102.33,R.Total);
end;

procedure TTestBaixaFinanceira.ReabertoFuturo;
begin
  Assert.AreEqual('A vencer',SituacaoTitulo('ABERTO ',11,10));
end;

procedure TTestBaixaFinanceira.ReabertoHoje;
begin
  Assert.AreEqual('Vence hoje',SituacaoTitulo(' ABERTO ',10,10.5));
end;

procedure TTestBaixaFinanceira.ReabertoVencido;
begin
  Assert.AreEqual('Vencido',SituacaoTitulo('ABERTO ',9,10));
end;

procedure TTestBaixaFinanceira.ParcialVencido;
begin
  Assert.AreEqual('Parcial vencido',SituacaoTitulo('PARCIAL ',9,10));
end;

procedure TTestBaixaFinanceira.ParcialHoje;
begin
  Assert.AreEqual('Parcial',SituacaoTitulo('PARCIAL',10,10));
end;

procedure TTestBaixaFinanceira.ReabertoPermiteBaixar;
begin
  Assert.IsTrue(ResumirTitulo('ABERTO ','P',100,0,0,11,10).PodeBaixar);
end;

procedure TTestBaixaFinanceira.ReabertoPermiteBoleto;
begin
  Assert.IsTrue(ResumirTitulo('ABERTO ','R',100,0,0,11,10).PodePrepararBoleto);
end;

procedure TTestBaixaFinanceira.JurosReaberto;
begin
  Assert.AreEqual<Currency>(100.33,ResumirTitulo('ABERTO ','R',100,0,0,9,10).Total);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestBaixaFinanceira);

end.
