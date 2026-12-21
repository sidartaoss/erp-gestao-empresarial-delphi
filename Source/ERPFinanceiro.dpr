program ERPFinanceiro;

uses
  uConfiguracao in 'Core\uConfiguracao.pas',
  Vcl.Forms,
  uRegrasComerciais in 'Models\uRegrasComerciais.pas',
  uItemVenda in 'Models\uItemVenda.pas',
  uDocumentos in 'Utils\uDocumentos.pas',
  uEnderecos in 'Models\uEnderecos.pas',
  uEndereco in 'Views\Cadastros\uEndereco.pas' {frmEndereco},
  uConfirmacao in 'Views\Shared\uConfirmacao.pas',
  uFiscal in 'Views\Fiscal\uFiscal.pas' {frmFiscal},
  uTesteFiscal in 'Views\Fiscal\uTesteFiscal.pas',
  uPreviaXML in 'Views\Fiscal\uPreviaXML.pas',
  uGerarNFe in 'Infrastructure\ACBr\uGerarNFe.pas',
  uPedidos in 'Views\Comercial\uPedidos.pas' {frmPedidos},
  uCatalogo in 'Views\Cadastros\uCatalogo.pas' {frmCatalogo},
  uCadastro in 'Views\Cadastros\uCadastro.pas' {frmCadastro},
  uMenuPrincipal in 'Views\Principal\uMenuPrincipal.pas' {frmMenuPrincipal},
  uGestaoTitulos in 'Views\Financeiro\uGestaoTitulos.pas' {frmGestaoTitulos},
  uDMConexao in 'Core\uDMConexao.pas' {DataModule2: TDataModule};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDataModule2, DataModule2);
  DataModule2.ConectarFirebird;
  Application.Title := 'ERP Empresarial';
  Application.CreateForm(TfrmMenuPrincipal, frmMenuPrincipal);
  Application.Run;
end.
