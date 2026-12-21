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

uses uConfiguracao;

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TDataModule2.ConectarFirebird;
var
  Banco: TConfigFirebird;
begin
  Banco := LerFirebird;
  FDConnection1.LoginPrompt := False;
  FDConnection1.Params.Database := Banco.Database;
  FDConnection1.Params.UserName := Banco.Usuario;
  FDConnection1.Params.Password := Banco.Senha;
  FDConnection1.Open;
end;

end.
