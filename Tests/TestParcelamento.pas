unit TestParcelamento;

interface

uses DUnitX.TestFramework, uParcela;

type
  [TestFixture]
  TTestParcelamento = class
  private
    P: TPlanoVenda;
    L: TParcelas;
    procedure Recusar;
  public
    [Setup] procedure Preparar;
    [Test] procedure Vista;
    [Test] procedure DivisaoExata;
    [Test] procedure RestoNaUltima;
    [Test] procedure SomaExata;
    [Test] procedure Intervalo;
    [Test] procedure Bissexto;
    [Test] procedure Limite;
    [Test] procedure SemPedido;
    [Test] procedure TotalZero;
    [Test] procedure Negativo;
    [Test] procedure Fracao;
    [Test] procedure PoucosCentavos;
    [Test] procedure QuantidadeZero;
    [Test] procedure MuitasParcelas;
    [Test] procedure DataAnterior;
    [Test] procedure SemIntervalo;
    [Test] procedure AcimaDoAno;
    [Test] procedure Calendario;
    [Test] procedure Confirmado;
    [Test] procedure Rascunho;
    [Test] procedure Cancelado;
    [Test] procedure JaGerado;
    [Test] procedure Parcial;
    [Test] procedure Quitado;
  end;

implementation

uses System.SysUtils, uParcelamentoService;

procedure TTestParcelamento.Preparar;
begin
  P.Pedido := 1;
  P.Total := 100;
  P.Quantidade := 3;
  P.Emissao := EncodeDate(2026,1,1);
  P.Primeiro := P.Emissao+30;
  P.Intervalo := 30;
end;

procedure TTestParcelamento.Recusar;
begin
  try
    L := Parcelar(P);
  except
    on E: EArgumentException do Exit;
  end;
  Assert.Fail('Plano inválido aceito.');
end;

procedure TTestParcelamento.Vista;
begin
  P.Quantidade := 1;
  P.Primeiro := P.Emissao;
  L := Parcelar(P);
  Assert.IsTrue((Length(L)=1) and (L[0].Valor=P.Total) and (L[0].Vencimento=P.Emissao));
end;

procedure TTestParcelamento.DivisaoExata;
begin
  P.Total := 300;
  L := Parcelar(P);
  Assert.IsTrue((L[0].Valor=100) and (L[2].Valor=100));
end;

procedure TTestParcelamento.RestoNaUltima;
begin
  L := Parcelar(P);
  Assert.AreEqual<Currency>(33.33,L[0].Valor);
  Assert.AreEqual<Currency>(33.34,L[2].Valor);
end;

procedure TTestParcelamento.SomaExata;
begin
  P.Quantidade := 7;
  L := Parcelar(P);
  var Soma: Currency := 0;
  for var Item in L do Soma := Soma + Item.Valor;
  Assert.AreEqual<Currency>(P.Total,Soma);
end;

procedure TTestParcelamento.Intervalo;
begin
  L := Parcelar(P);
  Assert.IsTrue(L[2].Vencimento=P.Primeiro+60);
end;

procedure TTestParcelamento.Bissexto;
begin
  P.Primeiro := EncodeDate(2028,2,28);
  P.Intervalo := 1;
  L := Parcelar(P);
  Assert.IsTrue(L[1].Vencimento=EncodeDate(2028,2,29));
end;

procedure TTestParcelamento.Limite;
begin
  P.Quantidade := 120;
  P.Total := 1.20;
  L := Parcelar(P);
  Assert.AreEqual<Currency>(0.01,L[119].Valor);
end;

procedure TTestParcelamento.SemPedido;
begin
  P.Pedido := 0;
  Recusar;
end;

procedure TTestParcelamento.TotalZero;
begin
  P.Total := 0;
  Recusar;
end;

procedure TTestParcelamento.Negativo;
begin
  P.Total := -1;
  Recusar;
end;

procedure TTestParcelamento.Fracao;
begin
  P.Total := 1.001;
  Recusar;
end;

procedure TTestParcelamento.PoucosCentavos;
begin
  P.Total := 0.02;
  Recusar;
end;

procedure TTestParcelamento.QuantidadeZero;
begin
  P.Quantidade := 0;
  Recusar;
end;

procedure TTestParcelamento.MuitasParcelas;
begin
  P.Quantidade := 121;
  Recusar;
end;

procedure TTestParcelamento.DataAnterior;
begin
  P.Primeiro := P.Emissao-1;
  Recusar;
end;

procedure TTestParcelamento.SemIntervalo;
begin
  P.Intervalo := 0;
  Recusar;
end;

procedure TTestParcelamento.AcimaDoAno;
begin
  P.Intervalo := 366;
  Recusar;
end;

procedure TTestParcelamento.Calendario;
begin
  P.Primeiro := EncodeDate(9999,12,31);
  Recusar;
end;

procedure TTestParcelamento.Confirmado;
begin
  Assert.IsTrue(PodeGerarFinanceiro('CONFIRMADO',EstadoFinanceiro(0,0,0)));
end;

procedure TTestParcelamento.Rascunho;
begin
  Assert.IsTrue(not PodeGerarFinanceiro('RASCUNHO',EstadoFinanceiro(0,0,0)));
end;

procedure TTestParcelamento.Cancelado;
begin
  Assert.IsTrue(not PodeGerarFinanceiro('CANCELADO',EstadoFinanceiro(0,0,0)));
end;

procedure TTestParcelamento.JaGerado;
begin
  Assert.IsTrue(not PodeGerarFinanceiro('CONFIRMADO',EstadoFinanceiro(2,0,0)));
end;

procedure TTestParcelamento.Parcial;
begin
  Assert.IsTrue(EstadoFinanceiro(3,1,0)=erParcial);
end;

procedure TTestParcelamento.Quitado;
var
  Dados: TResumoRecebiveis;
begin
  Dados := Default(TResumoRecebiveis);
  Assert.IsTrue(Dados.Percentual=0);
  Assert.IsFalse(Dados.TemBaixa);
  Dados.Quantidade := 3;
  Dados.Baixados := 3;
  Dados.Recebido := 300;
  Assert.IsTrue(Dados.Percentual=100);
  Assert.IsTrue(Dados.TemBaixa);
  Assert.IsTrue(EstadoFinanceiro(3,3,0)=erRecebido);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestParcelamento);
end.
