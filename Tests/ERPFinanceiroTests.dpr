program ERPFinanceiroTests;

{$APPTYPE CONSOLE}
{$R *.res}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  uDocumentos in '..\Source\Utils\uDocumentos.pas',
  uEnderecos in '..\Source\Models\uEnderecos.pas',
  uItemVenda in '..\Source\Models\uItemVenda.pas',
  uRegrasComerciais in '..\Source\Models\uRegrasComerciais.pas',
  uPessoa in '..\Source\Models\uPessoa.pas',
  uProduto in '..\Source\Models\uProduto.pas',
  uTitulo in '..\Source\Models\uTitulo.pas',
  uPedido in '..\Source\Models\uPedido.pas',
  uPagamentoParcial in '..\Source\Models\uPagamentoParcial.pas',
  uMovimentoFinanceiro in '..\Source\Models\uMovimentoFinanceiro.pas',
  uParcela in '..\Source\Models\uParcela.pas',
  uLancamentoFinanceiro in '..\Source\Models\uLancamentoFinanceiro.pas',
  uBaixaFinanceiraService in '..\Source\Services\uBaixaFinanceiraService.pas',
  uLancamentoFinanceiroService in '..\Source\Services\uLancamentoFinanceiroService.pas',
  uEstornoFinanceiroService in '..\Source\Services\uEstornoFinanceiroService.pas',
  uParcelamentoService in '..\Source\Services\uParcelamentoService.pas',
  uNotaFiscal in '..\Source\Models\uNotaFiscal.pas',
  uEnderecoRepository in '..\Source\Repositories\uEnderecoRepository.pas',
  uMovimentoFinanceiroRepository in '..\Source\Repositories\uMovimentoFinanceiroRepository.pas',
  uFinanceiroRepository in '..\Source\Repositories\uFinanceiroRepository.pas',
  uLancamentoFinanceiroRepository in '..\Source\Repositories\uLancamentoFinanceiroRepository.pas',
  uFiscalRepository in '..\Source\Repositories\uFiscalRepository.pas',
  uPedidoRepository in '..\Source\Repositories\uPedidoRepository.pas',
  uPessoaRepository in '..\Source\Repositories\uPessoaRepository.pas',
  uProdutoRepository in '..\Source\Repositories\uProdutoRepository.pas',
  uContratosGravacao in '..\Source\Contracts\uContratosGravacao.pas',
  uContratosFinanceiros in '..\Source\Contracts\uContratosFinanceiros.pas',
  uCadastroService in '..\Source\Services\uCadastroService.pas',
  uFinanceiroService in '..\Source\Services\uFinanceiroService.pas',
  uNFeService in '..\Source\Services\uNFeService.pas',
  uPedidoService in '..\Source\Services\uPedidoService.pas',
  uTributacaoService in '..\Source\Services\uTributacaoService.pas',
  TestInjecao in 'TestInjecao.pas',
  TestServices in 'TestServices.pas',
  TestBaixaFinanceira in 'TestBaixaFinanceira.pas',
  TestLancamentoManual in 'TestLancamentoManual.pas',
  TestEstornoFinanceiro in 'TestEstornoFinanceiro.pas',
  TestParcelamento in 'TestParcelamento.pas',
  TestModels in 'TestModels.pas',
  TestRepositories in 'TestRepositories.pas',
  TestDocumentos in 'TestDocumentos.pas',
  TestEnderecos in 'TestEnderecos.pas',
  TestProdutos in 'TestProdutos.pas',
  TestTributacao in 'TestTributacao.pas',
  TestPedidos in 'TestPedidos.pas',
  TestFiscal in 'TestFiscal.pas';

procedure Executar;
var
  Runner: ITestRunner;
  Logger: ITestLogger;
  Results: IRunResults;
begin
  Runner := TDUnitX.CreateRunner;
  Runner.UseRTTI := True;
  Logger := TDUnitXConsoleLogger.Create(True);
  Runner.AddLogger(Logger);
  Results := Runner.Execute;
  if not Results.AllPassed or (Results.PassCount <> 284) then
    ExitCode := 1;
end;

begin
  try
    Executar;
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      ExitCode := 2;
    end;
  end;
  if not FindCmdLineSwitch('nopause', True) then
  begin
    Writeln('Pressione ENTER para fechar.');
    Readln;
  end;
end.
