program ERPFinanceiro;

uses
  System.SysUtils,
  System.IniFiles,
  Vcl.Forms,
  uDocumentos in 'uDocumentos.pas',
  uEnderecos in 'uEnderecos.pas',
  uEndereco in 'uEndereco.pas' {frmEndereco},
  uConfirmacao in 'uConfirmacao.pas',
  uFiscal in 'uFiscal.pas' {frmFiscal},
  uTesteFiscal in 'uTesteFiscal.pas',
  uPreviaXML in 'uPreviaXML.pas',
  uGerarNFe in 'uGerarNFe.pas',
  uPedidos in 'uPedidos.pas' {frmPedidos},
  uCatalogo in 'uCatalogo.pas' {frmCatalogo},
  uCadastro in 'uCadastro.pas' {frmCadastro},
  uMenuPrincipal in 'uMenuPrincipal.pas' {frmMenuPrincipal},
  uFrmPrincipal in 'uFrmPrincipal.pas' {frmGestaoTitulos},
  uDMConexao in 'uDMConexao.pas' {DataModule2: TDataModule};

{$R *.res}

procedure ConectarFirebird;
var
  Config: TMemIniFile;
  Raiz: string;
begin
  Raiz := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\..\..\');
  Config := TMemIniFile.Create(Raiz + 'config.ini', TEncoding.UTF8);
  try
    with DataModule2.FDConnection1 do
    begin
      LoginPrompt := False;
      Params.Database := GetEnvironmentVariable('ERP_FB_DATABASE');
      if Params.Database = '' then
        Params.Database := Config.ReadString('Firebird', 'Database',
          Raiz + 'Data\ERP_FINANCEIRO.FDB');
      Params.UserName := Config.ReadString('Firebird', 'User_Name',
        GetEnvironmentVariable('ERP_FB_USER'));
      Params.Password := Config.ReadString('Firebird', 'Password',
        GetEnvironmentVariable('ERP_FB_PASSWORD'));
      if (Params.UserName = '') or (Params.Password = '') then
        raise Exception.Create('Confira User_Name e Password em ' + Raiz + 'config.ini');
      Open;
    end;
  finally
    Config.Free;
  end;
end;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDataModule2, DataModule2);
  ConectarFirebird;
  Application.Title := 'ERP Empresarial';
  Application.CreateForm(TfrmMenuPrincipal, frmMenuPrincipal);
  Application.Run;
end.
