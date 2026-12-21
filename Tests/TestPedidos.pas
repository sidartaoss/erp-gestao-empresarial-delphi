unit TestPedidos;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestPedidos = class
  public
    [Test] procedure PedidoDemo;
    [Test] procedure MeioCentavo;
    [Test] procedure AbaixoDeMeioCentavo;
    [Test] procedure QuantidadeFracionada;
    [Test] procedure PrecoZero;
    [Test] procedure LimiteExcedido;

  end;

implementation

uses uItemVenda, System.SysUtils;

procedure TTestPedidos.PedidoDemo;
var
  Item: TItemVenda;
begin
  Item.Quantidade := 2;
  Item.Unitario := 150;
  Assert.IsTrue(Item.Subtotal = 300, 'Subtotal esperado: 300');
end;

procedure TTestPedidos.MeioCentavo;
var
  Item: TItemVenda;
begin
  Item.Quantidade := 0.5;
  Item.Unitario := 0.01;
  Assert.IsTrue(Item.Subtotal = Currency(0.01), 'Subtotal esperado: 0.01');
end;

procedure TTestPedidos.AbaixoDeMeioCentavo;
var
  Item: TItemVenda;
begin
  Item.Quantidade := 0.499;
  Item.Unitario := 0.01;
  Assert.IsTrue(Item.Subtotal = 0, 'Subtotal esperado: 0');
end;

procedure TTestPedidos.QuantidadeFracionada;
var
  Item: TItemVenda;
begin
  Item.Quantidade := 1.25;
  Item.Unitario := 12;
  Assert.IsTrue(Item.Subtotal = 15, 'Subtotal esperado: 15');
end;

procedure TTestPedidos.PrecoZero;
var
  Item: TItemVenda;
begin
  Item.Quantidade := 2;
  Item.Unitario := 0;
  Assert.IsTrue(Item.Subtotal = 0, 'Subtotal esperado: 0');
end;

procedure TTestPedidos.LimiteExcedido;
var
  Item: TItemVenda;
  Valor: Currency;
begin
  Item.Quantidade := 10000000;
  Item.Unitario := 10000000;
  try
    Valor := Item.Subtotal;
    Assert.Fail('Subtotal fora do limite aceito: ' + CurrToStr(Valor));
  except
    on E: ERangeError do Exit;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestPedidos);

end.
