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
  if not Results.AllPassed then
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
