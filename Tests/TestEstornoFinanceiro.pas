unit TestEstornoFinanceiro;

interface

uses DUnitX.TestFramework, uMovimentoFinanceiro, uEstornoFinanceiroService;

type
  TMockMovimentos = class(TInterfacedObject,IMovimentoFinanceiroRepository)
    ID, Origem, Chamadas: Integer;
    Falhar: Boolean;
    Texto: string;
    Lista: TMovimentos;
    procedure Estornar(Titulo, Baixa: Integer; const Motivo: string);
    function Historico(Titulo: Integer): TMovimentos;
  end;

  [TestFixture]
  TTestEstorno = class
  private
    M: TMockMovimentos;
    S: IEstornoFinanceiroService;
  public
    [Setup] procedure Preparar;
    [Test] procedure Aberto;
    [Test] procedure Cancelado;
    [Test] procedure Desconhecido;
    [Test] procedure SemTitulo;
    [Test] procedure TituloNegativo;
    [Test] procedure SemBaixa;
    [Test] procedure BaixaNegativa;
    [Test] procedure Vazio;
    [Test] procedure Espacos;
    [Test] procedure Controles;
    [Test] procedure Longo;
    [Test] procedure Limite;
    [Test] procedure Normaliza;
    [Test] procedure PreservaEspacos;
    [Test] procedure IdentificaBaixa;
    [Test] procedure Disponivel;
    [Test] procedure HistoricoVazio;
    [Test] procedure HistoricoFiltrado;
    [Test] procedure HistoricoComJuros;
    [Test] procedure Ordem;
    [Test] procedure SemRepositorio;
    [Test] procedure HistoricoInvalido;
    [Test] procedure ErroConsulta;
    [Test] procedure ErroSemRepetir;
  end;

implementation

uses System.SysUtils;

procedure TMockMovimentos.Estornar(Titulo, Baixa: Integer; const Motivo: string);
begin
  Inc(Chamadas);
  if Falhar then Abort;
  ID := Titulo;
  Origem := Baixa;
  Texto := Motivo;
end;

function TMockMovimentos.Historico(Titulo: Integer): TMovimentos;
begin
  if Falhar then Abort;
  ID := Titulo;
  Result := Lista;
end;

procedure TTestEstorno.Preparar;
begin
  M := TMockMovimentos.Create;
  S := TEstornoFinanceiroService.Create(M);
end;

procedure TTestEstorno.Aberto;
begin
  try
    S.Estornar(1,2,'ABERTO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Cancelado;
begin
  try
    S.Estornar(1,2,'CANCELADO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Desconhecido;
begin
  try
    S.Estornar(1,2,'OUTRO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.SemTitulo;
begin
  try
    S.Estornar(0,2,'BAIXADO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.TituloNegativo;
begin
  try
    S.Estornar(-1,2,'BAIXADO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.SemBaixa;
begin
  try
    S.Estornar(1,0,'BAIXADO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.BaixaNegativa;
begin
  try
    S.Estornar(1,-1,'BAIXADO','x');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Vazio;
begin
  try
    S.Estornar(1,2,'BAIXADO','');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Espacos;
begin
  try
    S.Estornar(1,2,'BAIXADO','   ');
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Controles;
begin
  try
    S.Estornar(1,2,'BAIXADO',#9#13#10);
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Longo;
begin
  try
    S.Estornar(1,2,'BAIXADO',StringOfChar('a',251));
    Assert.Fail('Estorno indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestEstorno.Limite;
begin
  S.Estornar(11,32,'BAIXADO',StringOfChar('a',250));
  Assert.IsTrue(Length(M.Texto)=250);
end;

procedure TTestEstorno.Normaliza;
begin
  S.Estornar(11,32,'BAIXADO','  correção  ');
  Assert.IsTrue(M.Texto='correção');
end;

procedure TTestEstorno.PreservaEspacos;
begin
  S.Estornar(11,32,'BAIXADO','A  B');
  Assert.IsTrue(M.Texto='A  B');
end;

procedure TTestEstorno.IdentificaBaixa;
begin
  S.Estornar(11,32,'BAIXADO','erro');
  Assert.IsTrue((M.ID=11) and (M.Origem=32) and (M.Chamadas=1));
end;

procedure TTestEstorno.Disponivel;
begin
  Assert.IsTrue(PodeEstornar('BAIXADO',1));
end;

procedure TTestEstorno.HistoricoVazio;
begin
  Assert.IsTrue(Length(S.Historico(5))=0);
end;

procedure TTestEstorno.HistoricoFiltrado;
begin
  S.Historico(21);
  Assert.IsTrue((M.ID=21) and (M.Chamadas=0));
end;

procedure TTestEstorno.HistoricoComJuros;
begin
  SetLength(M.Lista,1);
  M.Lista[0].Juros := 15;
  Assert.AreEqual<Currency>(15,S.Historico(1)[0].Juros);
end;

procedure TTestEstorno.Ordem;
begin
  SetLength(M.Lista,2);
  M.Lista[0].ID := 42;
  M.Lista[1].ID := 31;
  Assert.AreEqual(42,S.Historico(1)[0].ID);
end;

procedure TTestEstorno.SemRepositorio;
begin
  M.Falhar := True;
  try
    S := TEstornoFinanceiroService.Create(nil);
    Assert.Fail('Erro esperado');
  except
    on E: EArgumentException do Assert.IsTrue(E.Message<>'');
  end;
end;

procedure TTestEstorno.HistoricoInvalido;
begin
  M.Falhar := True;
  try
    S.Historico(0);
    Assert.Fail('Erro esperado');
  except
    on E: EArgumentException do Assert.IsTrue(M.ID=0);
  end;
end;

procedure TTestEstorno.ErroConsulta;
begin
  M.Falhar := True;
  try
    S.Historico(1);
    Assert.Fail('Erro esperado');
  except
    on E: EAbort do Assert.IsTrue(M.Chamadas=0);
  end;
end;

procedure TTestEstorno.ErroSemRepetir;
begin
  M.Falhar := True;
  try
    S.Estornar(1,2,'BAIXADO','erro');
    Assert.Fail('Erro esperado');
  except
    on E: EAbort do Assert.IsTrue(M.Chamadas=1);
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestEstorno);
end.
