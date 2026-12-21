unit uConfiguracao;

interface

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
