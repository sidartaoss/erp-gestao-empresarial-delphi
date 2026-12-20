unit uConfirmacao;

interface

function ConfirmarAcao(const Titulo, Pergunta: string): Boolean;

implementation

uses
  System.UITypes, Vcl.Forms, Vcl.Controls, Vcl.Dialogs, Vcl.StdCtrls;

function ConfirmarAcao(const Titulo, Pergunta: string): Boolean;
var
  Janela: TForm;
  Botao: TButton;
  I: Integer;
begin
  Janela := CreateMessageDialog(Pergunta, mtConfirmation, [mbYes, mbNo], mbNo);
  try
    Janela.Caption := Titulo;
    Janela.Position := poMainFormCenter;
    for I := 0 to Janela.ComponentCount - 1 do
      if Janela.Components[I] is TButton then
      begin
        Botao := TButton(Janela.Components[I]);
        case Botao.ModalResult of
          mrYes:
            begin
              Botao.Caption := '&Sim';
              Botao.Default := False;
            end;
          mrNo:
            begin
              Botao.Caption := '&Não';
              Botao.Default := True;
              Botao.Cancel := True;
              Janela.ActiveControl := Botao;
            end;
        end;
      end;
    Result := Janela.ShowModal = mrYes;
  finally
    Janela.Free;
  end;
end;

end.
