unit uEndereco;

interface

uses System.SysUtils, System.Classes, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Dialogs, uEnderecos;

type
  TConsultaCEP = class(TThread)
  protected
    procedure Execute; override;
  public
    CEP, Rua, Bairro, Municipio, UF, IBGE, Aviso: string;
  end;

  TfrmEndereco = class(TForm)
    lblTipo: TLabel;
    lblCEP: TLabel;
    lblRua: TLabel;
    lblNumero: TLabel;
    lblComplemento: TLabel;
    lblBairro: TLabel;
    lblMunicipio: TLabel;
    lblUF: TLabel;
    lblIBGE: TLabel;
    lblAviso: TLabel;
    cbTipo: TComboBox;
    edCEP: TEdit;
    edRua: TEdit;
    edNumero: TEdit;
    edComplemento: TEdit;
    edBairro: TEdit;
    edMunicipio: TEdit;
    edUF: TEdit;
    edIBGE: TEdit;
    btnConsultar: TButton;
    btnAplicar: TButton;
    btnCancelar: TButton;
    espera: TTimer;
    procedure Consultar(Sender: TObject);
    procedure CEPMudou(Sender: TObject);
    procedure Aplicar(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FConsulta: TConsultaCEP;
    FDestino: TEndereco;
    function Codigo: string;
    procedure Concluiu(Sender: TObject);
    procedure Desligar;
  public
    procedure Preparar(E: TEndereco);
  end;

implementation

uses ACBrCEP, uDocumentos, System.UITypes;

{$R *.dfm}

procedure TConsultaCEP.Execute;
var
  Servico: TACBrCEP;
  Dados: TACBrCEPEndereco;
begin
  try
    Servico := TACBrCEP.Create(nil);
    try
      Servico.WebService := wsViaCep;
      Servico.TimeOut := 5000;
      Aviso := 'CEP não encontrado. Preencha os campos manualmente.';
      if Servico.BuscarPorCEP(CEP) < 1 then Exit;
      Dados := Servico.Enderecos[0];
      if (Dados.Municipio = '') or (Dados.UF = '') or
        (StringReplace(Dados.CEP, '-', '', [rfReplaceAll]) <> CEP) then Exit;
      Rua := Trim(Dados.Tipo_Logradouro + ' ' + Dados.Logradouro);
      Bairro := Dados.Bairro;
      Municipio := Dados.Municipio;
      UF := Dados.UF;
      IBGE := Dados.IBGE_Municipio;
      Aviso := '';
    finally
      Servico.Free;
    end;
  except
    on E: Exception do
      Aviso := 'Consulta indisponível. Preencha manualmente ou tente novamente.';
  end;
end;

procedure TfrmEndereco.Preparar(E: TEndereco);
var
  Nome: string;
begin
  FDestino := E;
  for Nome in Rotulos do cbTipo.Items.Add(Nome);
  cbTipo.ItemIndex := Pos(E.Finalidade, Finalidades) - 1;
  edCEP.Text := E.CEP;
  edRua.Text := E.Rua;
  edNumero.Text := E.Numero;
  edComplemento.Text := E.Complemento;
  edBairro.Text := E.Bairro;
  edMunicipio.Text := E.Municipio;
  edUF.Text := E.UF;
  edIBGE.Text := E.IBGE;
  edCEP.OnChange := CEPMudou;
end;

function TfrmEndereco.Codigo: string;
begin
  Result := StringReplace(Trim(edCEP.Text), '-', '', [rfReplaceAll]);
end;

procedure TfrmEndereco.Desligar;
begin
  if Assigned(FConsulta) then
  begin
    FConsulta.OnTerminate := nil;
    FConsulta.Terminate;
    FConsulta := nil;
  end;
end;

procedure TfrmEndereco.FormDestroy(Sender: TObject);
begin
  Desligar;
end;

procedure TfrmEndereco.CEPMudou(Sender: TObject);
begin
  Desligar;
  espera.Enabled := False;
  btnConsultar.Enabled := True;
  lblAviso.Caption := 'Confira os dados ao alterar o CEP.';
  edRua.Modified := False;
  edBairro.Modified := False;
  edMunicipio.Modified := False;
  edUF.Modified := False;
  edIBGE.Modified := False;
  espera.Enabled := (Length(Codigo) = 8) and SoDigitos(Codigo);
end;

procedure TfrmEndereco.Consultar(Sender: TObject);
begin
  espera.Enabled := False;
  if (Length(Codigo) <> 8) or not SoDigitos(Codigo) then
  begin
    lblAviso.Caption := 'Informe um CEP com oito dígitos.';
    Exit;
  end;
  if Assigned(FConsulta) then Exit;
  btnConsultar.Enabled := False;
  lblAviso.Caption := 'Consultando CEP no ViaCEP...';
  FConsulta := TConsultaCEP.Create(True);
  FConsulta.CEP := Codigo;
  FConsulta.FreeOnTerminate := True;
  FConsulta.OnTerminate := Concluiu;
  FConsulta.Start;
end;

procedure TfrmEndereco.Concluiu(Sender: TObject);
var
  C: TConsultaCEP;
begin
  C := TConsultaCEP(Sender);
  if C <> FConsulta then Exit;
  FConsulta := nil;
  btnConsultar.Enabled := True;
  if C.CEP <> Codigo then Exit;
  lblAviso.Caption := C.Aviso;
  if C.Aviso <> '' then Exit;
  if (C.Rua <> '') and not edRua.Modified then edRua.Text := C.Rua;
  if (C.Bairro <> '') and not edBairro.Modified then edBairro.Text := C.Bairro;
  if not (edMunicipio.Modified or edUF.Modified or edIBGE.Modified) then
  begin
    edMunicipio.Text := C.Municipio;
    edUF.Text := C.UF;
    edIBGE.Text := C.IBGE;
  end;
  lblAviso.Caption := 'Confira o endereço e informe o número e o complemento, se houver.';
end;

procedure TfrmEndereco.Aplicar(Sender: TObject);
const
  UFs = '|AC|AL|AP|AM|BA|CE|DF|ES|GO|MA|MT|MS|MG|PA|PB|PR|PE|PI|RJ|RN|RS|RO|RR|SC|SP|SE|TO|';
begin
  if (Trim(edCEP.Text) <> '') and ((Length(Codigo) <> 8) or not SoDigitos(Codigo)) then
    raise EArgumentException.Create('Confira o CEP.');
  if (Trim(edMunicipio.Text) = '') or (Pos('|' + edUF.Text + '|', UFs) = 0) then
    raise EArgumentException.Create('Informe o município e uma UF válida.');
  if (edIBGE.Text <> '') and ((Length(edIBGE.Text) <> 7) or not SoDigitos(edIBGE.Text)) then
    raise EArgumentException.Create('O código IBGE deve ter sete dígitos.');
  if Assigned(FConsulta) or espera.Enabled then
  begin
    lblAviso.Caption := 'Aguarde a consulta antes de aplicar o endereço.';
    Exit;
  end;
  FDestino.Finalidade := Finalidades[cbTipo.ItemIndex + 1];
  FDestino.CEP := Codigo;
  FDestino.Rua := Trim(edRua.Text);
  FDestino.Numero := Trim(edNumero.Text);
  FDestino.Complemento := Trim(edComplemento.Text);
  FDestino.Bairro := Trim(edBairro.Text);
  FDestino.Municipio := Trim(edMunicipio.Text);
  FDestino.UF := edUF.Text;
  FDestino.IBGE := edIBGE.Text;
  ModalResult := mrOk;
end;

end.
