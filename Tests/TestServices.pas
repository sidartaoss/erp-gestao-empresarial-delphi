unit TestServices;

interface

uses DUnitX.TestFramework;

type
  [TestFixture]
  TTestServices = class
  public
    [Test] procedure NormalizaCPF;
    [Test] procedure EmpresaRecusaCPF;
    [Test] procedure NomeObrigatorio;
    [Test] procedure EnderecoMinimo;
    [Test] procedure CEPInvalido;
    [Test] procedure UFInvalida;
    [Test] procedure IBGEInvalido;
    [Test] procedure ProdutoValido;
    [Test] procedure NCMInvalido;
    [Test] procedure CESTInvalido;
    [Test] procedure RegraNormal;
    [Test] procedure RegraSimples;
    [Test] procedure RegraCodigosMisturados;
    [Test] procedure RegraSemCSOSN;
    [Test] procedure RegraAcimaDeCem;
    [Test] procedure NovoRascunho;
    [Test] procedure ConfirmaComItens;
    [Test] procedure RecusaConfirmacaoVazia;
    [Test] procedure ConfirmadoNaoEditavel;
    [Test] procedure CancelaConfirmado;
    [Test] procedure CanceladoDefinitivo;
    [Test] procedure ClienteObrigatorio;
    [Test] procedure EdicaoPendente;
    [Test] procedure RascunhoValido;
    [Test] procedure SubstituiSemSomarDuasVezes;
    [Test] procedure TituloReceber;
    [Test] procedure TituloPagar;
    [Test] procedure TituloPago;
    [Test] procedure TituloCancelado;
    [Test] procedure TituloAtualizado;
    [Test] procedure BloqueiaDemo;
    [Test] procedure BloqueiaUFDivergente;
    [Test] procedure JustificativaCurta;
    [Test] procedure JustificativaLimites;
    [Test] procedure CancelamentoAceito;
    [Test] procedure AutorizadaComProtocolo;
    [Test] procedure FaltaProtocolo;
    [Test] procedure Duplicidade;
    [Test] procedure RejeicaoEnvio;
    [Test] procedure NotaPendente;
    [Test] procedure DemoAceitaMinimo;
    [Test] procedure DemoRecusaCurta;
    [Test] procedure DemoRecusaLonga;
    [Test] procedure DemoRecusaAutorizada;
    [Test] procedure DemoRecusaRemota;
    [Test] procedure OrientaHabilitacao;
    [Test] procedure OrientaDuplicidade;
    [Test] procedure OrientaChaveDivergente;
  end;

implementation

uses System.SysUtils, uPessoa, uProduto, uItemVenda,
  uCadastroService, uFinanceiroService, uNFeService, uPedidoService, uTributacaoService;

procedure TTestServices.NormalizaCPF;
var
  P: TPessoa;
  Erro: string;
begin
  P.Tipo := tcCliente;
  P.Nome := ' Ana ';
  P.Documento := '529.982.247-25';
  Erro := PrepararPessoa(P);
  Assert.IsTrue((Erro = '') and (P.Nome = 'Ana') and (P.Documento = '52998224725'));
end;

procedure TTestServices.EmpresaRecusaCPF;
var
  P: TPessoa;
  Erro: string;
begin
  P.Tipo := tcEmpresa;
  P.Nome := ' Ana ';
  P.Documento := '52998224725';
  Erro := PrepararPessoa(P);
  Assert.IsTrue(Erro <> '');
end;

procedure TTestServices.NomeObrigatorio;
var
  P: TPessoa;
  Erro: string;
begin
  P.Tipo := tcCliente;
  P.Nome := ' ';
  P.Documento := '52998224725';
  Erro := PrepararPessoa(P);
  Assert.IsTrue(Erro <> '');
end;

procedure TTestServices.EnderecoMinimo;
begin
  Assert.IsTrue(ErroEndereco('', 'Itu', 'SP', '') = '');
end;

procedure TTestServices.CEPInvalido;
begin
  Assert.IsTrue(ErroEndereco('12345', 'Itu', 'SP', '') <> '');
end;

procedure TTestServices.UFInvalida;
begin
  Assert.IsTrue(ErroEndereco('', 'Itu', 'XX', '') <> '');
end;

procedure TTestServices.IBGEInvalido;
begin
  Assert.IsTrue(ErroEndereco('', 'Itu', 'SP', '12X4567') <> '');
end;

procedure TTestServices.ProdutoValido;
var
  P: TProduto;
begin
  P := Default(TProduto);
  P.NCM := '84713012';
  P.CEST := '';
  Assert.IsTrue(ErroProduto(P) = '');
end;

procedure TTestServices.NCMInvalido;
var
  P: TProduto;
begin
  P := Default(TProduto);
  P.NCM := '8471301A';
  P.CEST := '';
  Assert.IsTrue(ErroProduto(P) <> '');
end;

procedure TTestServices.CESTInvalido;
var
  P: TProduto;
begin
  P := Default(TProduto);
  P.NCM := '84713012';
  P.CEST := '123';
  Assert.IsTrue(ErroProduto(P) <> '');
end;

procedure TTestServices.RegraNormal;
var
  R: TRegraTributaria;
begin
  R := Default(TRegraTributaria);
  R.Regime := 'NORMAL';
  R.CFOP := '5102';
  R.CST := '00';
  R.CSOSN := '';
  R.Aliquota := 18;
  Assert.IsTrue(ErroRegra(R) = '');
end;

procedure TTestServices.RegraSimples;
var
  R: TRegraTributaria;
begin
  R := Default(TRegraTributaria);
  R.Regime := 'SIMPLES';
  R.CFOP := '5102';
  R.CST := '';
  R.CSOSN := '102';
  R.Aliquota := 0;
  Assert.IsTrue(ErroRegra(R) = '');
end;

procedure TTestServices.RegraCodigosMisturados;
var
  R: TRegraTributaria;
begin
  R := Default(TRegraTributaria);
  R.Regime := 'NORMAL';
  R.CFOP := '5102';
  R.CST := '00';
  R.CSOSN := '102';
  R.Aliquota := 18;
  Assert.IsTrue(ErroRegra(R) <> '');
end;

procedure TTestServices.RegraSemCSOSN;
var
  R: TRegraTributaria;
begin
  R := Default(TRegraTributaria);
  R.Regime := 'SIMPLES';
  R.CFOP := '5102';
  R.CST := '';
  R.CSOSN := '';
  R.Aliquota := 0;
  Assert.IsTrue(ErroRegra(R) <> '');
end;

procedure TTestServices.RegraAcimaDeCem;
var
  R: TRegraTributaria;
begin
  R := Default(TRegraTributaria);
  R.Regime := 'NORMAL';
  R.CFOP := '5102';
  R.CST := '00';
  R.CSOSN := '';
  R.Aliquota := 101;
  Assert.IsTrue(ErroRegra(R) <> '');
end;

procedure TTestServices.NovoRascunho;
begin
  Assert.IsTrue(PodeAlterarPedido('', 'RASCUNHO', 0, 0));
end;

procedure TTestServices.ConfirmaComItens;
begin
  Assert.IsTrue(PodeAlterarPedido('RASCUNHO', 'CONFIRMADO', 1, 2));
end;

procedure TTestServices.RecusaConfirmacaoVazia;
begin
  Assert.IsTrue(not PodeAlterarPedido('RASCUNHO', 'CONFIRMADO', 1, 0));
end;

procedure TTestServices.ConfirmadoNaoEditavel;
begin
  Assert.IsTrue(not PodeAlterarPedido('CONFIRMADO', 'RASCUNHO', 1, 1));
end;

procedure TTestServices.CancelaConfirmado;
begin
  Assert.IsTrue(PodeAlterarPedido('CONFIRMADO', 'CANCELADO', 1, 1));
end;

procedure TTestServices.CanceladoDefinitivo;
begin
  Assert.IsTrue(not PodeAlterarPedido('CANCELADO', 'CONFIRMADO', 1, 1));
end;

procedure TTestServices.ClienteObrigatorio;
begin
  Assert.IsTrue(ErroRascunho(False, False, 1) <> '');
end;

procedure TTestServices.EdicaoPendente;
begin
  Assert.IsTrue(ErroRascunho(True, True, 1) <> '');
end;

procedure TTestServices.RascunhoValido;
begin
  Assert.IsTrue(ErroRascunho(True, False, 1) = '');
end;

procedure TTestServices.SubstituiSemSomarDuasVezes;
var
  Itens: TArray<TItemVenda>;
  Linha: TItemVenda;
begin
  SetLength(Itens, 1);
  Itens[0].Quantidade := 1;
  Itens[0].Unitario := 10;
  Linha := Itens[0];
  Linha.Quantidade := 3;
  Assert.IsTrue(TotalComItem(Itens, Linha, 0) = 30);
end;

procedure TTestServices.TituloReceber;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('ABERTO', 'R', 100, 5, 105, 10, 13);
  Assert.IsTrue(R.PodeBaixar and R.PodePrepararBoleto);
end;

procedure TTestServices.TituloPagar;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('ABERTO', 'P', 100, 5, 105, 10, 13);
  Assert.IsTrue(R.PodeBaixar and not R.PodePrepararBoleto);
end;

procedure TTestServices.TituloPago;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('BAIXADO', 'R', 100, 5, 105, 10, 13);
  Assert.IsTrue((R.Total = 105) and (R.Juros = 5) and not R.PodeBaixar);
end;

procedure TTestServices.TituloCancelado;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('CANCELADO', 'R', 100, 5, 105, 10, 13);
  Assert.IsTrue(not R.PodeBaixar and not R.PodePrepararBoleto);
end;

procedure TTestServices.TituloAtualizado;
var
  R: TResumoTitulo;
begin
  R := ResumirTitulo('ABERTO', 'R', 100, 5, 105, 10, 13);
  Assert.IsTrue(R.Total = Currency(100.99));
end;

procedure TTestServices.BloqueiaDemo;
begin
  Assert.IsTrue(not PodeAssinarNFe(True, True, 'SP', 'SP'));
end;

procedure TTestServices.BloqueiaUFDivergente;
begin
  Assert.IsTrue(not PodeAssinarNFe(True, False, 'SP', 'RJ'));
end;

procedure TTestServices.JustificativaCurta;
begin
  Assert.IsTrue(not JustificativaValida(' 12345678901234 '));
end;

procedure TTestServices.JustificativaLimites;
begin
  Assert.IsTrue(JustificativaValida(StringOfChar('a', 15)) and JustificativaValida(StringOfChar('b', 255)));
end;

procedure TTestServices.CancelamentoAceito;
begin
  Assert.IsTrue(EstadoCancelamento(135) = 'CANCELADA');
end;

procedure TTestServices.AutorizadaComProtocolo;
begin
  Assert.IsTrue(EstadoRetorno('PENDENTE', 100, '', '123', '<nfeProc/>', True) = 'AUTORIZADA');
end;

procedure TTestServices.FaltaProtocolo;
begin
  Assert.IsTrue(EstadoRetorno('PENDENTE', 100, '', '', '<nfeProc/>', True) = 'PENDENTE');
end;

procedure TTestServices.Duplicidade;
begin
  Assert.IsTrue(EstadoRetorno('PENDENTE', 204, 'Rejeicao', '', '', True) = 'PENDENTE');
end;

procedure TTestServices.RejeicaoEnvio;
begin
  Assert.IsTrue(EstadoRetorno('PENDENTE', 203, 'Rejeicao', '', '', True) = 'REJEITADA');
end;

procedure TTestServices.NotaPendente;
var
  A: TAcoesNFe;
begin
  A := AcoesNFe('PENDENTE', True, True);
  Assert.IsTrue(A.Consultar and not A.Enviar and not A.Cancelar);
end;

procedure TTestServices.DemoAceitaMinimo;
begin
  Assert.IsTrue(PodeSimularCancelamento('DEMO','LOCAL',StringOfChar('X',15)));
end;

procedure TTestServices.DemoRecusaCurta;
begin
  Assert.IsTrue(not PodeSimularCancelamento('DEMO','LOCAL','   curta   '));
end;

procedure TTestServices.DemoRecusaLonga;
begin
  Assert.IsTrue(not PodeSimularCancelamento('DEMO','LOCAL',StringOfChar('X',256)));
end;

procedure TTestServices.DemoRecusaAutorizada;
begin
  Assert.IsTrue(not PodeSimularCancelamento('AUTORIZADA','LOCAL',StringOfChar('X',25)));
end;

procedure TTestServices.DemoRecusaRemota;
begin
  Assert.IsTrue(not PodeSimularCancelamento('DEMO','HOMOLOGACAO',StringOfChar('X',25)));
end;

procedure TTestServices.OrientaHabilitacao;
begin
  Assert.IsTrue(Pos('habilitação',OrientacaoCentral(203)) > 0);
end;

procedure TTestServices.OrientaDuplicidade;
begin
  Assert.IsTrue(Pos('protocolo',OrientacaoCentral(204)) > 0);
end;

procedure TTestServices.OrientaChaveDivergente;
begin
  Assert.IsTrue(Pos('CNPJ',OrientacaoCentral(539)) > 0);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestServices);

end.
