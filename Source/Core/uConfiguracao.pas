unit uConfiguracao;

interface

const
  ModoDemo = {$IFDEF ERP_DEMO}True{$ELSE}False{$ENDIF};
  URLAssistente = 'https://assistente-ia-suporte-erp.streamlit.app/';
  VersaoERP = '2.10.1';
{$IF Defined(ERP_DEMO) and not Defined(CPUX86)}
  {$MESSAGE FATAL 'Demo requer Windows 32 bits'}
{$IFEND}

type
  TConfigFirebird = record
    Database, Usuario, Senha: string;
  end;

  TConfigFiscal = record
    UF, NumeroSerie, Schemas: string;
    Serie, NumeroInicial: Integer;
  end;

function LerFirebird: TConfigFirebird;
function LerFiscal: TConfigFiscal;

implementation

uses System.SysUtils, System.IniFiles;

function RaizProjeto: string;
begin
  Result := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\..\..\');
end;

function AbrirConfig: TMemIniFile;
begin
  Result := TMemIniFile.Create(RaizProjeto + 'config.ini', TEncoding.UTF8);
end;

function LerFirebird: TConfigFirebird;
var
  Ini: TMemIniFile;
begin
  if ModoDemo then
  begin
    Result.Database := ExtractFilePath(ParamStr(0)) + 'Data\ERP_DEMO.FDB';
    Result.Usuario := 'SYSDBA';
    Result.Senha := '';
    if not FileExists(Result.Database) then
      raise Exception.Create('Base DEMO ausente. Execute PrepararDemo.ps1.');
    Exit;
  end;
  if FileExists(ExtractFilePath(ParamStr(0)) + 'Data\ERP_DEMO.FDB') then
    raise Exception.Create('Use a compilacao Demo nesta pasta.');
  Ini := AbrirConfig;
  try
    Result.Database := GetEnvironmentVariable('ERP_FB_DATABASE');
    if Result.Database = '' then
      Result.Database := Ini.ReadString('Firebird', 'Database',
        RaizProjeto + 'Data\ERP_FINANCEIRO.FDB');
    Result.Usuario := Ini.ReadString('Firebird', 'User_Name',
      GetEnvironmentVariable('ERP_FB_USER'));
    Result.Senha := Ini.ReadString('Firebird', 'Password',
      GetEnvironmentVariable('ERP_FB_PASSWORD'));
    if (Result.Usuario = '') or (Result.Senha = '') then
      raise Exception.Create('Confira User_Name e Password em ' + RaizProjeto + 'config.ini');
  finally
    Ini.Free;
  end;
end;

function LerFiscal: TConfigFiscal;
var
  Ini: TMemIniFile;
begin
  if ModoDemo then
  begin
    Result := Default(TConfigFiscal);
    Result.Schemas := ExtractFilePath(ParamStr(0)) + 'Schemas';
    Result.Serie := 1;
    Result.NumeroInicial := 1;
    Exit;
  end;
  Ini := AbrirConfig;
  try
    Result.UF := UpperCase(Trim(Ini.ReadString('Fiscal', 'UF', '')));
    Result.NumeroSerie := Trim(Ini.ReadString('Fiscal', 'NumeroSerie', ''));
    Result.Schemas := Ini.ReadString('Fiscal', 'Schemas', 'C:\ACBr\Exemplos\ACBrDFe\Schemas\NFe');
    Result.Serie := Ini.ReadInteger('Fiscal', 'Serie', 1);
    Result.NumeroInicial := Ini.ReadInteger('Fiscal', 'NumeroInicial', 1);
  finally
    Ini.Free;
  end;
end;

end.
