program ERPIntegracaoFirebird;

{$APPTYPE CONSOLE}
{$R *.res}
{$IFNDEF WIN64}
  {$MESSAGE FATAL 'Use Windows 64-bit para o Firebird embarcado.'}
{$ENDIF}

uses
  System.SysUtils,
  DUnitX.TestFramework,
  DUnitX.Loggers.Console,
  DUnitX.Loggers.XML.NUnit,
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
  uContratosFinanceiros in '..\Source\Contracts\uContratosFinanceiros.pas',
  uBaixaFinanceiraService in '..\Source\Services\uBaixaFinanceiraService.pas',
  uLancamentoFinanceiroService in '..\Source\Services\uLancamentoFinanceiroService.pas',
  uEstornoFinanceiroService in '..\Source\Services\uEstornoFinanceiroService.pas',
  uParcelamentoService in '..\Source\Services\uParcelamentoService.pas',
  uPedidoFinanceiroRepository in '..\Source\Repositories\uPedidoFinanceiroRepository.pas',
  uNotaFiscal in '..\Source\Models\uNotaFiscal.pas',
  uEnderecoRepository in '..\Source\Repositories\uEnderecoRepository.pas',
  uMovimentoFinanceiroRepository in '..\Source\Repositories\uMovimentoFinanceiroRepository.pas',
  uFinanceiroRepository in '..\Source\Repositories\uFinanceiroRepository.pas',
  uLancamentoFinanceiroRepository in '..\Source\Repositories\uLancamentoFinanceiroRepository.pas',
  uFiscalRepository in '..\Source\Repositories\uFiscalRepository.pas',
  uPedidoRepository in '..\Source\Repositories\uPedidoRepository.pas',
  uPessoaRepository in '..\Source\Repositories\uPessoaRepository.pas',
  uProdutoRepository in '..\Source\Repositories\uProdutoRepository.pas',
  TestFirebird in 'TestFirebird.pas';

procedure Executar;
var
  Runner: ITestRunner;
  Logger: ITestLogger;
  Results: IRunResults;
begin
  ConfigurarFirebird;
  Runner := TDUnitX.CreateRunner;
  Runner.UseRTTI := True;
  Logger := TDUnitXConsoleLogger.Create(True);
  Runner.AddLogger(Logger);
  Runner.AddLogger(TDUnitXXMLNUnitFileLogger.Create(
    ExtractFilePath(ParamStr(0)) + 'Integracao-' + FormatDateTime('yyyymmdd-hhnnss-zzz', Now) + '.xml'));
  Results := Runner.Execute;
  if not Results.AllPassed or (Results.PassCount <> 90) then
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
