unit uCadastro;

interface

uses
  System.SysUtils, System.Classes, Vcl.Forms, Vcl.Controls, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids, Data.DB,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, uEnderecos, uPessoa;

type

  TfrmCadastro = class(TForm)
    pnlLista: TPanel;
    lblBusca: TLabel;
    edBusca: TEdit;
    lblSituacao: TLabel;
    cbSituacao: TComboBox;
    btnBuscar: TButton;
    btnNovo: TButton;
    grid: TDBGrid;
    pnlDetalhes: TPanel;
    lblDados: TLabel;
    lblNome: TLabel;
    edNome: TEdit;
    lblFantasia: TLabel;
    edFantasia: TEdit;
    lblDoc: TLabel;
    edDoc: TEdit;
    lblIE: TLabel;
    edIE: TEdit;
    lblTelefone: TLabel;
    edTelefone: TEdit;
    lblEmail: TLabel;
    edEmail: TEdit;
    lblEnderecos: TLabel;
    lstEnderecos: TListBox;
    btnAdicionar: TButton;
    btnAlterar: TButton;
    btnPrincipal: TButton;
    btnRemover: TButton;
    btnEditar: TButton;
    btnAtivo: TButton;
    btnSalvar: TButton;
    btnCancelar: TButton;
    btnFechar: TButton;
    qry: TFDQuery;
    dsPessoas: TDataSource;
    procedure SelecionarEndereco(Sender: TObject);
    procedure AdicionarEndereco(Sender: TObject);
    procedure AlterarEndereco(Sender: TObject);
    procedure PrincipalEndereco(Sender: TObject);
    procedure RemoverEndereco(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BuscarClick(Sender: TObject);
    procedure BuscaKeyPress(Sender: TObject; var Key: Char);
    procedure NovoClick(Sender: TObject);
    procedure EditarClick(Sender: TObject);
    procedure AtivoClick(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure CancelarClick(Sender: TObject);
    procedure FecharClick(Sender: TObject);
    procedure MudouRegistro(Sender: TObject; Field: TField);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    FEnderecos: TEnderecos;
    FTipo: TTipoCadastro;
    FEdicao, FNovo: Boolean;
    FControles: array[0..5] of TEdit;
    function EditarEndereco(E: TEndereco): Boolean;
    procedure Listar(Indice: Integer);
    procedure ModoEdicao(Editar: Boolean);
    procedure Validar;
    procedure Atualizar(ID: Integer);
    procedure Gravar(AlterarSituacao: Boolean);
  public
    procedure Preparar(Tipo: TTipoCadastro);
  end;

implementation

uses uPessoaRepository, uEnderecoRepository, uConfirmacao, uEndereco, uDMConexao, uDocumentos, System.UITypes;

{$R *.dfm}

const
  Nomes: array[TTipoCadastro] of string = ('Empresas', 'Clientes', 'Fornecedores');

procedure TfrmCadastro.Preparar(Tipo: TTipoCadastro);
begin
  FTipo := Tipo;
  Caption := 'Cadastro de ' + Nomes[Tipo];
  if Tipo = tcEmpresa then
  begin
    lblDoc.Caption := 'CNPJ *';
    lblNome.Caption := 'Razão social *';
  end;
  FControles[0] := edNome;
  FControles[1] := edFantasia;
  FControles[2] := edDoc;
  FControles[3] := edIE;
  FControles[4] := edTelefone;
  FControles[5] := edEmail;
  FEnderecos := TEnderecos.Create(True);
  qry.Connection := DataModule2.FDConnection1;
  cbSituacao.ItemIndex := 0;
  Atualizar(0);
  ModoEdicao(False);
end;

procedure TfrmCadastro.ModoEdicao(Editar: Boolean);
var
  Controle: TEdit;
begin
  FEdicao := Editar;
  SelecionarEndereco(nil);
  pnlLista.Enabled := not Editar;
  for Controle in FControles do
  begin
    Controle.ReadOnly := not Editar;
    Controle.TabStop := Editar;
  end;
  btnEditar.Enabled := not Editar and not qry.IsEmpty;
  btnAtivo.Enabled := btnEditar.Enabled;
  btnSalvar.Enabled := Editar;
  btnCancelar.Enabled := Editar;
  btnCancelar.Cancel := Editar;
  btnFechar.Cancel := not Editar;
  if Editar then
  begin
    if FNovo then lblDados.Caption := 'Novo cadastro'
    else lblDados.Caption := 'Editar cadastro';
    edNome.SetFocus;
  end
  else
    lblDados.Caption := 'Dados cadastrais';
end;

procedure TfrmCadastro.Atualizar(ID: Integer);
begin
  ConsultarPessoas(qry, FTipo, cbSituacao.ItemIndex, edBusca.Text);
  if ID > 0 then qry.Locate('ID', ID, []);
  MudouRegistro(nil, nil);
end;

procedure TfrmCadastro.MudouRegistro(Sender: TObject; Field: TField);
var
  I: Integer;
begin
  if FEdicao or not Assigned(FEnderecos) then Exit;
  btnEditar.Enabled := qry.Active and not qry.IsEmpty;
  btnAtivo.Enabled := btnEditar.Enabled;
  btnAtivo.Caption := '&Inativar';
  if btnEditar.Enabled and (qry.FieldByName('ATIVO').AsString = 'N') then
    btnAtivo.Caption := '&Reativar';
  for I := Low(CamposPessoa) to High(CamposPessoa) do
    if btnEditar.Enabled then
      FControles[I].Text := qry.FieldByName(CamposPessoa[I]).AsString
    else
      FControles[I].Clear;
  if btnEditar.Enabled then
    CarregarEnderecos(DataModule2.FDConnection1, qry.FieldByName('ID').AsInteger, FEnderecos)
  else
    FEnderecos.Reiniciar;
  Listar(0);
end;

procedure TfrmCadastro.BuscarClick(Sender: TObject);
begin
  Atualizar(0);
end;

procedure TfrmCadastro.BuscaKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    BuscarClick(nil);
  end;
end;

procedure TfrmCadastro.NovoClick(Sender: TObject);
var
  Controle: TEdit;
begin
  FNovo := True;
  FEnderecos.Reiniciar;
  Listar(0);
  for Controle in FControles do Controle.Clear;
  ModoEdicao(True);
end;

procedure TfrmCadastro.EditarClick(Sender: TObject);
begin
  if qry.IsEmpty then Exit;
  FNovo := False;
  ModoEdicao(True);
end;

procedure TfrmCadastro.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FEnderecos);
end;

procedure TfrmCadastro.SelecionarEndereco(Sender: TObject);
begin
  btnAdicionar.Enabled := FEdicao;
  btnAlterar.Enabled := FEdicao and (lstEnderecos.ItemIndex >= 0);
  btnPrincipal.Enabled := FEdicao and (lstEnderecos.ItemIndex > 0);
  btnRemover.Enabled := btnAlterar.Enabled;
end;

procedure TfrmCadastro.Listar(Indice: Integer);
var
  I: Integer;
  Texto: string;
begin
  lstEnderecos.ScrollWidth := 0;
  lstEnderecos.Items.BeginUpdate;
  try
    lstEnderecos.Clear;
    for I := 0 to FEnderecos.Count - 1 do
    begin
      Texto := FEnderecos[I].Descricao;
      if I = 0 then Texto := 'Principal   |   ' + Texto;
      lstEnderecos.Items.Add(Texto);
      if lstEnderecos.Canvas.TextWidth(Texto) + 12 > lstEnderecos.ScrollWidth then
        lstEnderecos.ScrollWidth := lstEnderecos.Canvas.TextWidth(Texto) + 12;
    end;
    if FEnderecos.Count > 0 then lstEnderecos.ItemIndex := Indice;
    SelecionarEndereco(nil);
  finally
    lstEnderecos.Items.EndUpdate;
  end;
end;

function TfrmCadastro.EditarEndereco(E: TEndereco): Boolean;
var
  Tela: TfrmEndereco;
begin
  Tela := TfrmEndereco.Create(Self);
  try
    Tela.Preparar(E);
    Result := Tela.ShowModal = mrOk;
  finally
    Tela.Free;
  end;
end;

procedure TfrmCadastro.AdicionarEndereco(Sender: TObject);
var
  E: TEndereco;
begin
  E := TEndereco.Create;
  try
    E.Finalidade := 'G';
    if EditarEndereco(E) then
    begin
      FEnderecos.Add(E);
      E := nil;
      Listar(FEnderecos.Count - 1);
    end;
  finally
    E.Free;
  end;
end;

procedure TfrmCadastro.AlterarEndereco(Sender: TObject);
var
  I: Integer;
begin
  I := lstEnderecos.ItemIndex;
  if (I < 0) or not FEdicao then Exit;
  if EditarEndereco(FEnderecos[I]) then Listar(I);
end;

procedure TfrmCadastro.PrincipalEndereco(Sender: TObject);
begin
  FEnderecos.TornarPrincipal(lstEnderecos.ItemIndex);
  Listar(0);
end;

procedure TfrmCadastro.RemoverEndereco(Sender: TObject);
begin
  if not ConfirmarAcao('Remover endereço', 'Remover este endereço ao salvar o cadastro?') then Exit;
  FEnderecos.Remover(lstEnderecos.ItemIndex);
  Listar(0);
end;

procedure TfrmCadastro.Validar;
var
  Pessoa: TPessoa;
  procedure Falha(Campo: TEdit; const Mensagem: string);
  begin
    Campo.SetFocus;
    raise EArgumentException.Create(Mensagem);
  end;

begin
  if Trim(edNome.Text) = '' then Falha(edNome, 'Informe o nome ou a razão social.');
  Pessoa.Tipo := FTipo;
  Pessoa.Documento := edDoc.Text;
  if not Pessoa.AceitaDocumento then
    Falha(edDoc, 'Confira o documento. Empresas exigem CNPJ. Clientes e fornecedores aceitam CPF ou CNPJ.');
  edDoc.Text := NormalizarDocumento(edDoc.Text);
end;

procedure TfrmCadastro.Gravar(AlterarSituacao: Boolean);
var
  Pessoa: TPessoa;
  ID: Integer;
begin
  Pessoa := Default(TPessoa);
  Pessoa.Tipo := FTipo;
  if not FNovo or AlterarSituacao then
  begin
    Pessoa.ID := qry.FieldByName('ID').AsInteger;
    Pessoa.Versao := qry.FieldByName('VERSAO').AsInteger;
  end;
  Pessoa.Nome := edNome.Text;
  Pessoa.Fantasia := edFantasia.Text;
  Pessoa.Documento := edDoc.Text;
  Pessoa.IE := edIE.Text;
  Pessoa.Telefone := edTelefone.Text;
  Pessoa.Email := edEmail.Text;
  ID := GravarPessoa(DataModule2.FDConnection1, Pessoa, FEnderecos, AlterarSituacao);
  FNovo := False;
  ModoEdicao(False);
  if not AlterarSituacao then
  begin
    edBusca.Clear;
    cbSituacao.ItemIndex := 0;
  end;
  Atualizar(ID);
  if grid.CanFocus then grid.SetFocus;
end;

procedure TfrmCadastro.SalvarClick(Sender: TObject);
begin
  Validar;
  Gravar(False);
end;

procedure TfrmCadastro.AtivoClick(Sender: TObject);
begin
  if qry.IsEmpty then Exit;
  if ConfirmarAcao('Alterar situação do cadastro', StringReplace(btnAtivo.Caption, '&', '', []) + ' o cadastro de ' +
    qry.FieldByName('NOME_RAZAO').AsString + '?') then
    Gravar(True);
end;

procedure TfrmCadastro.CancelarClick(Sender: TObject);
begin
  FNovo := False;
  ModoEdicao(False);
  MudouRegistro(nil, nil);
end;

procedure TfrmCadastro.FecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmCadastro.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not FEdicao or (ConfirmarAcao('Descartar cadastro', 'Descartar o cadastro em edição?'));
end;

end.
