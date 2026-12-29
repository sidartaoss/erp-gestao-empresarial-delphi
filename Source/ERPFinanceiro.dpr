program ERPFinanceiro;

uses
  System.Classes,
  uNotificacaoFiscal in 'Services\uNotificacaoFiscal.pas',
  uConfiguracao in 'Core\uConfiguracao.pas',
  Vcl.Forms,
  uRegrasComerciais in 'Models\uRegrasComerciais.pas',
  uItemVenda in 'Models\uItemVenda.pas',
  uDocumentos in 'Utils\uDocumentos.pas',
  uEnderecos in 'Models\uEnderecos.pas',
  uPessoa in 'Models\uPessoa.pas',
  uProduto in 'Models\uProduto.pas',
  uTitulo in 'Models\uTitulo.pas',
  uPedido in 'Models\uPedido.pas',
  uPagamentoParcial in 'Models\uPagamentoParcial.pas',
  uMovimentoFinanceiro in 'Models\uMovimentoFinanceiro.pas',
  uParcela in 'Models\uParcela.pas',
  uLancamentoFinanceiro in 'Models\uLancamentoFinanceiro.pas',
  uBaixaFinanceiraService in 'Services\uBaixaFinanceiraService.pas',
  uLancamentoFinanceiroService in 'Services\uLancamentoFinanceiroService.pas',
  uEstornoFinanceiroService in 'Services\uEstornoFinanceiroService.pas',
  uParcelamentoService in 'Services\uParcelamentoService.pas',
  uPedidoFinanceiroRepository in 'Repositories\uPedidoFinanceiroRepository.pas',
  uGerarFinanceiro in 'Views\Comercial\uGerarFinanceiro.pas',
  uNotaFiscal in 'Models\uNotaFiscal.pas',
  uEnderecoRepository in 'Repositories\uEnderecoRepository.pas',
  uMovimentoFinanceiroRepository in 'Repositories\uMovimentoFinanceiroRepository.pas',
  uFinanceiroRepository in 'Repositories\uFinanceiroRepository.pas',
  uLancamentoFinanceiroRepository in 'Repositories\uLancamentoFinanceiroRepository.pas',
  uFiscalRepository in 'Repositories\uFiscalRepository.pas',
  uPedidoRepository in 'Repositories\uPedidoRepository.pas',
  uPessoaRepository in 'Repositories\uPessoaRepository.pas',
  uProdutoRepository in 'Repositories\uProdutoRepository.pas',
  uContratosGravacao in 'Contracts\uContratosGravacao.pas',
  uContratosFinanceiros in 'Contracts\uContratosFinanceiros.pas',
  uGravacaoFireDAC in 'Repositories\uGravacaoFireDAC.pas',
  uCadastroService in 'Services\uCadastroService.pas',
  uFinanceiroService in 'Services\uFinanceiroService.pas',
  uNFeService in 'Services\uNFeService.pas',
  uPedidoService in 'Services\uPedidoService.pas',
  uTributacaoService in 'Services\uTributacaoService.pas',
  uEndereco in 'Views\Cadastros\uEndereco.pas' {frmEndereco},
  uConfirmacao in 'Views\Shared\uConfirmacao.pas',
  uCentralFiscal in 'Views\Fiscal\uCentralFiscal.pas',
  uFiscal in 'Views\Fiscal\uFiscal.pas' {frmFiscal},
  uTesteFiscal in 'Views\Fiscal\uTesteFiscal.pas',
  uPreviaXML in 'Views\Fiscal\uPreviaXML.pas',
  uGerarNFe in 'Infrastructure\ACBr\uGerarNFe.pas',
  uPedidos in 'Views\Comercial\uPedidos.pas' {frmPedidos},
  uCatalogo in 'Views\Cadastros\uCatalogo.pas' {frmCatalogo},
  uCadastro in 'Views\Cadastros\uCadastro.pas' {frmCadastro},
  uMenuPrincipal in 'Views\Principal\uMenuPrincipal.pas' {frmMenuPrincipal},
  uBaixaFinanceira in 'Views\Financeiro\uBaixaFinanceira.pas',
  uCadastroTitulo in 'Views\Financeiro\uCadastroTitulo.pas',
  uJanelasFinanceiras in 'Views\Financeiro\uJanelasFinanceiras.pas',
  uGestaoTitulos in 'Views\Financeiro\uGestaoTitulos.pas' {frmGestaoTitulos},
  uDMConexao in 'Core\uDMConexao.pas' {DataModule2: TDataModule};

{$R *.res}
var
  Worker: TThread;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDataModule2, DataModule2);
  DataModule2.ConectarFirebird;
  Application.Title := 'ERP Empresarial';
  Application.CreateForm(TfrmMenuPrincipal, frmMenuPrincipal);
  Worker := IniciarNotificacoes(DataModule2.FDConnection1);
  try
    Application.Run;
  finally
    Worker.Free;
  end;
end.
