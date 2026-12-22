unit TestLancamentoManual;

interface

uses System.SysUtils, DUnitX.TestFramework, uParcela, uLancamentoFinanceiro,
  uContratosFinanceiros, uLancamentoFinanceiroService;

type
  TMockManual = class(TInterfacedObject, IRepositorioManual)
    Acao, Motivo, Tipo: string;
    Chamadas: Integer;
    function Pessoas(const Operacao: string): TPessoasManuais;
    function Persistir(const Dados: TLancamentoManual; const Acao, Motivo: string): Integer;
  end;

  [TestFixture]
  TTestLancamentoManual = class
  private
    D: TLancamentoManual;
    S: TServicoManual;
    M: TMockManual;
    Motivo: string;
    procedure Recusar;
    procedure RecusarCancelamento;
  public
    [Setup] procedure Preparar;
    [TearDown] procedure Finalizar;
    [Test] procedure FiltroOcultar;
    [Test] procedure FiltroTodas;
    [Test] procedure FiltroExplicito;
    [Test] procedure MascaraCPF;
    [Test] procedure MascaraCNPJ;
    [Test] procedure TotalCancelado;
    [Test] procedure TotalPagar;
    [Test] procedure TotalParcial;
    [Test] procedure TotalJuros;
    [Test] procedure TotalCentavos;
    [Test] procedure OperacaoInvalida;
    [Test] procedure SemPessoa;
    [Test] procedure PessoaNegativa;
    [Test] procedure DocumentoVazio;
    [Test] procedure DocumentoLongo;
    [Test] procedure SemDescricao;
    [Test] procedure DescricaoLonga;
    [Test] procedure ObservacaoLonga;
    [Test] procedure OrigemVenda;
    [Test] procedure Bloqueio;
    [Test] procedure IdInvalido;
    [Test] procedure RevisaoNegativa;
    [Test] procedure ValorZero;
    [Test] procedure ValorNegativo;
    [Test] procedure ValorExcessivo;
    [Test] procedure FracaoCentavo;
    [Test] procedure ParcelaZero;
    [Test] procedure SemParcelas;
    [Test] procedure ParcelasExcessivas;
    [Test] procedure SemIntervalo;
    [Test] procedure IntervaloLongo;
    [Test] procedure SemEmissao;
    [Test] procedure VencimentoAnterior;
    [Test] procedure Calendario;
    [Test] procedure AvulsoLongo;
    [Test] procedure Avulso;
    [Test] procedure Sufixo;
    [Test] procedure UltimoNumero;
    [Test] procedure Restante;
    [Test] procedure Primeira;
    [Test] procedure Prazo;
    [Test] procedure Limite;
    [Test] procedure PreviaSemGravar;
    [Test] procedure Novo;
    [Test] procedure Editar;
    [Test] procedure Pagar;
    [Test] procedure Clientes;
    [Test] procedure Fornecedores;
    [Test] procedure Cancelar;
    [Test] procedure CancelarSemTitulo;
    [Test] procedure CancelarComPedido;
    [Test] procedure CancelarComBaixa;
    [Test] procedure CancelarSemMotivo;
    [Test] procedure CancelarMotivoLongo;
  end;

implementation

function TMockManual.Pessoas(const Operacao: string): TPessoasManuais;
begin
  Tipo := Operacao;
  Result := nil;
end;

function TMockManual.Persistir(const Dados: TLancamentoManual; const Acao, Motivo: string): Integer;
begin
  Inc(Chamadas);
  Self.Acao := Acao;
  Self.Motivo := Motivo;
  Result := 42;
end;

procedure TTestLancamentoManual.Preparar;
begin
  M := TMockManual.Create;
  S := TServicoManual.Create(M);
  Motivo := 'Correção';
  D := Default(TLancamentoManual);
  D.Pessoa := 1;
  D.Operacao := 'R';
  D.Documento := 'XYZ';
  D.Descricao := 'Venda';
  D.Plano.Quantidade := 3;
  D.Plano.Intervalo := 30;
  D.Plano.Total := 100;
  D.Plano.Emissao := Date;
  D.Plano.Primeiro := Date;
end;

procedure TTestLancamentoManual.Finalizar;
begin
  S.Free;
end;

procedure TTestLancamentoManual.Recusar;
begin
  try
    S.Salvar(D);
    Assert.Fail('Gravação indevida');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestLancamentoManual.RecusarCancelamento;
begin
  try
    S.Cancelar(D,Motivo);
    Assert.Fail('Cancelamento indevido');
  except
    on E: EArgumentException do Assert.AreEqual(0,M.Chamadas);
  end;
end;

procedure TTestLancamentoManual.OperacaoInvalida;
begin
  D.Operacao := 'X';
  Recusar;
end;

procedure TTestLancamentoManual.SemPessoa;
begin
  D.Pessoa := 0;
  Recusar;
end;

procedure TTestLancamentoManual.PessoaNegativa;
begin
  D.Pessoa := -1;
  Recusar;
end;

procedure TTestLancamentoManual.DocumentoVazio;
begin
  D.Documento := '  ';
  Recusar;
end;

procedure TTestLancamentoManual.DocumentoLongo;
begin
  D.Documento := StringOfChar('a',17);
  Recusar;
end;

procedure TTestLancamentoManual.SemDescricao;
begin
  D.Descricao := ' ';
  Recusar;
end;

procedure TTestLancamentoManual.DescricaoLonga;
begin
  D.Descricao := StringOfChar('x',121);
  Recusar;
end;

procedure TTestLancamentoManual.ObservacaoLonga;
begin
  D.Observacao := StringOfChar('x',251);
  Recusar;
end;

procedure TTestLancamentoManual.OrigemVenda;
begin
  D.Plano.Pedido := 1;
  Recusar;
end;

procedure TTestLancamentoManual.Bloqueio;
begin
  D.Bloqueado := True;
  Recusar;
end;

procedure TTestLancamentoManual.IdInvalido;
begin
  D.ID := -1;
  Recusar;
end;

procedure TTestLancamentoManual.RevisaoNegativa;
begin
  D.Revisao := -1;
  Recusar;
end;

procedure TTestLancamentoManual.ValorZero;
begin
  D.Plano.Total := 0;
  Recusar;
end;

procedure TTestLancamentoManual.ValorNegativo;
begin
  D.Plano.Total := -1;
  Recusar;
end;

procedure TTestLancamentoManual.ValorExcessivo;
begin
  D.Plano.Total := 10000000000000;
  Recusar;
end;

procedure TTestLancamentoManual.FracaoCentavo;
begin
  D.Plano.Total := 1.001;
  Recusar;
end;

procedure TTestLancamentoManual.ParcelaZero;
begin
  D.Plano.Total := 0.02;
  Recusar;
end;

procedure TTestLancamentoManual.SemParcelas;
begin
  D.Plano.Quantidade := 0;
  Recusar;
end;

procedure TTestLancamentoManual.ParcelasExcessivas;
begin
  D.Plano.Quantidade := 121;
  Recusar;
end;

procedure TTestLancamentoManual.SemIntervalo;
begin
  D.Plano.Intervalo := 0;
  Recusar;
end;

procedure TTestLancamentoManual.IntervaloLongo;
begin
  D.Plano.Intervalo := 366;
  Recusar;
end;

procedure TTestLancamentoManual.SemEmissao;
begin
  D.Plano.Emissao := 0;
  Recusar;
end;

procedure TTestLancamentoManual.VencimentoAnterior;
begin
  D.Plano.Primeiro := Date-1;
  Recusar;
end;

procedure TTestLancamentoManual.Calendario;
begin
  D.Plano.Primeiro := EncodeDate(9999,12,31);
  Recusar;
end;

procedure TTestLancamentoManual.AvulsoLongo;
begin
  D.Plano.Quantidade := 1;
  D.Documento := StringOfChar('a',21);
  Recusar;
end;

procedure TTestLancamentoManual.Avulso;
begin
  D.Plano.Quantidade := 1;
  D.Documento := '  ABC ';
  Assert.AreEqual('ABC',D.Numero(1));
end;

procedure TTestLancamentoManual.Sufixo;
begin
  Assert.AreEqual('XYZ-002',D.Numero(2));
end;

procedure TTestLancamentoManual.UltimoNumero;
begin
  D.Plano.Quantidade := 120;
  Assert.AreEqual('XYZ-120',D.Numero(120));
end;

procedure TTestLancamentoManual.Restante;
var P: TParcelas;
begin
  P := S.Revisar(D);
  Assert.AreEqual<Currency>(33.34,P[2].Valor);
end;

procedure TTestLancamentoManual.Primeira;
var P: TParcelas;
begin
  P := S.Revisar(D);
  Assert.AreEqual<Currency>(33.33,P[0].Valor);
end;

procedure TTestLancamentoManual.Prazo;
var P: TParcelas;
begin
  P := S.Revisar(D);
  Assert.IsTrue(P[2].Vencimento=Date+60);
end;

procedure TTestLancamentoManual.Limite;
var P: TParcelas;
begin
  D.Plano.Quantidade := 120;
  D.Plano.Total := 1.20;
  P := S.Revisar(D);
  Assert.AreEqual<Currency>(0.01,P[119].Valor);
end;

procedure TTestLancamentoManual.PreviaSemGravar;
begin
  S.Revisar(D);
  Assert.AreEqual(0,M.Chamadas);
end;

procedure TTestLancamentoManual.Novo;
begin
  Assert.AreEqual(42,S.Salvar(D));
  Assert.AreEqual('N',M.Acao);
end;

procedure TTestLancamentoManual.Editar;
begin
  D.ID := 4;
  S.Salvar(D);
  Assert.AreEqual('E',M.Acao);
end;

procedure TTestLancamentoManual.Pagar;
begin
  D.Operacao := 'P';
  S.Salvar(D);
  Assert.AreEqual(1,M.Chamadas);
end;

procedure TTestLancamentoManual.Clientes;
begin
  S.Pessoas('R');
  Assert.AreEqual('R',M.Tipo);
end;

procedure TTestLancamentoManual.Fornecedores;
begin
  S.Pessoas('P');
  Assert.AreEqual('P',M.Tipo);
end;

procedure TTestLancamentoManual.Cancelar;
begin
  D.ID := 3;
  S.Cancelar(D,' erro ');
  Assert.AreEqual('C',M.Acao);
  Assert.AreEqual('erro',M.Motivo);
end;

procedure TTestLancamentoManual.CancelarSemTitulo;
begin
  D.ID := 3;
  D.ID := 0;
  RecusarCancelamento;
end;

procedure TTestLancamentoManual.CancelarComPedido;
begin
  D.ID := 3;
  D.Plano.Pedido := 3;
  RecusarCancelamento;
end;

procedure TTestLancamentoManual.CancelarComBaixa;
begin
  D.ID := 3;
  D.Bloqueado := True;
  RecusarCancelamento;
end;

procedure TTestLancamentoManual.CancelarSemMotivo;
begin
  D.ID := 3;
  Motivo := ' ';
  RecusarCancelamento;
end;

procedure TTestLancamentoManual.CancelarMotivoLongo;
begin
  D.ID := 3;
  Motivo := StringOfChar('a',251);
  RecusarCancelamento;
end;

procedure TTestLancamentoManual.FiltroOcultar;
begin
  Assert.IsTrue(ExcluirCancelados(0,True));
end;

procedure TTestLancamentoManual.FiltroTodas;
begin
  Assert.IsFalse(ExcluirCancelados(0,False));
end;

procedure TTestLancamentoManual.FiltroExplicito;
begin
  Assert.IsFalse(ExcluirCancelados(6,True));
end;

procedure TTestLancamentoManual.MascaraCPF;
begin
  Assert.AreEqual('123.456.789-01',DocumentoVisual('12345678901'));
end;

procedure TTestLancamentoManual.MascaraCNPJ;
begin
  Assert.AreEqual('12.345.678/0001-90',DocumentoVisual('12345678000190'));
end;

procedure TTestLancamentoManual.TotalCancelado;
var
  T: TTotaisConsulta;
begin
  T := Default(TTotaisConsulta);
  T.Incluir('R','CANCELADO',400,0,0);
  Assert.AreEqual(0,T.Receber.Parcelas);
  Assert.AreEqual<Currency>(0,T.Receber.Original);
end;

procedure TTestLancamentoManual.TotalPagar;
var
  T: TTotaisConsulta;
begin
  T := Default(TTotaisConsulta);
  T.Incluir('P','ABERTO',850,0,850);
  Assert.AreEqual<Currency>(850,T.Pagar.Saldo);
  Assert.AreEqual(0,T.Receber.Parcelas);
end;

procedure TTestLancamentoManual.TotalParcial;
var
  T: TTotaisConsulta;
begin
  T := Default(TTotaisConsulta);
  T.Incluir('R','PARCIAL',400,150,250);
  Assert.AreEqual<Currency>(250,T.Receber.Saldo);
  Assert.AreEqual<Currency>(150,T.Receber.Pago);
end;

procedure TTestLancamentoManual.TotalJuros;
var
  T: TTotaisConsulta;
begin
  T := Default(TTotaisConsulta);
  T.Incluir('R','BAIXADO',100,110,0);
  Assert.AreEqual<Currency>(110,T.Receber.Pago);
  Assert.AreEqual<Currency>(0,T.Receber.Saldo);
end;

procedure TTestLancamentoManual.TotalCentavos;
var
  T: TTotaisConsulta;
begin
  T := Default(TTotaisConsulta);
  T.Incluir('P','ABERTO',33.33,0,33.33);
  T.Incluir('P','ABERTO',33.33,0,33.33);
  T.Incluir('P','ABERTO',33.34,0,33.34);
  Assert.AreEqual<Currency>(100,T.Pagar.Original);
  Assert.AreEqual(3,T.Pagar.Parcelas);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestLancamentoManual);
end.
