unit uDMConexao;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.FB,
  FireDAC.Phys.FBDef, FireDAC.VCLUI.Wait, FireDAC.Comp.UI, FireDAC.Phys.IBBase,
  Data.DB, FireDAC.Comp.Client, FireDAC.Comp.ScriptCommands, FireDAC.Stan.Util,
  FireDAC.Comp.Script;

type
  TDataModule2 = class(TDataModule)
    FDConnection1: TFDConnection;
    FDPhysFBDriverLink1: TFDPhysFBDriverLink;
    FDGUIxWaitCursor1: TFDGUIxWaitCursor;
    FDScript1: TFDScript;
  private
    { Private declarations }
  public
    procedure ConectarFirebird;
  end;

var
  DataModule2: TDataModule2;

implementation

uses Winapi.Windows, System.Variants, uConfiguracao;

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TDataModule2.ConectarFirebird;
var
  Banco: TConfigFirebird;
  Motor: string;
begin
  Banco := LerFirebird;
  if ModoDemo then
  begin
    Motor := ExtractFilePath(ParamStr(0)) + 'Firebird';
    if (GetDriveType(PChar(ExtractFileDrive(Banco.Database) + '\')) <> DRIVE_FIXED) or
       ((GetFileAttributes(PChar(Banco.Database)) and FILE_ATTRIBUTE_REPARSE_POINT) <> 0) or
       ((GetFileAttributes(PChar(ExtractFileDir(Banco.Database))) and FILE_ATTRIBUTE_REPARSE_POINT) <> 0) then
      raise Exception.Create('Use a base DEMO em disco local, sem atalhos ou links.');
    if not FileExists(Motor + '\fbclient.dll') or
       not FileExists(Motor + '\plugins\engine12.dll') or
       not FileExists(Motor + '\firebird.conf') then
      raise Exception.Create('Firebird Embedded DEMO incompleto.');
    Win32Check(Winapi.Windows.SetEnvironmentVariable('FIREBIRD', PChar(Motor)));
    Win32Check(Winapi.Windows.SetEnvironmentVariable('FIREBIRD_LOCK', PChar(Motor)));
    Win32Check(Winapi.Windows.SetEnvironmentVariable('PATH', PChar(Motor + ';' +
      System.SysUtils.GetEnvironmentVariable('PATH'))));
    FDPhysFBDriverLink1.Embedded := True;
    FDPhysFBDriverLink1.VendorLib := Motor + '\fbclient.dll';
    FDConnection1.Params.Clear;
    FDConnection1.Params.Values['DriverID'] := 'FB';
    FDConnection1.Params.Values['CharacterSet'] := 'UTF8';
  end;
  FDConnection1.LoginPrompt := False;
  FDConnection1.Params.Database := Banco.Database;
  FDConnection1.Params.UserName := Banco.Usuario;
  FDConnection1.Params.Password := Banco.Senha;
  FDConnection1.Open;
  if ModoDemo then
    try
      if VarToStr(FDConnection1.ExecSQLScalar(
        'SELECT MARCA FROM ERP_AMBIENTE_DEMO WHERE ' +
        'RDB$GET_CONTEXT(''SYSTEM'', ''NETWORK_PROTOCOL'') IS NULL')) <> 'ERP-DEMO-2.10.1' then
        raise Exception.Create('Base ou protocolo DEMO invalido.');
    except
      FDConnection1.Close;
      raise;
    end;
end;

end.
