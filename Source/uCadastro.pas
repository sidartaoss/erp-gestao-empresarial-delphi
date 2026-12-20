unit uCadastro;

interface

uses
  System.SysUtils, System.Classes, Vcl.Forms, Vcl.Controls, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids, Data.DB,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, uEnderecos;

type
  TTipoCadastro = (tcEmpresa, tcCliente, tcFornecedor);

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

uses uEndereco, uDMConexao, uDocumentos, System.UITypes;

{$R *.dfm}

const
  Tipos: array[TTipoCadastro] of string = ('E', 'C', 'F');
  Nomes: array[TTipoCadastro] of string = ('Empresas', 'Clientes', 'Fornecedores');
  Campos: array[0..5] of string = (
    'NOME_RAZAO', 'FANTASIA', 'CPF_CNPJ', 'IE', 'TELEFONE', 'EMAIL');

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
var
  SQL: string;
begin
  qry.Close;
  SQL := 'SELECT P.*, M.NOME AS MUNICIPIO, M.UF, CASE WHEN ATIVO = ''N'' THEN ''Inativo'' ELSE ''Ativo'' END AS SITUACAO ' +
    'FROM PESSOAS P LEFT JOIN ENDERECOS E ON E.ID_PESSOA=P.ID AND E.PRINCIPAL=1 ' +
    'LEFT JOIN MUNICIPIOS M ON M.ID=E.ID_MUNICIPIO WHERE P.TIPO = :TIPO';
  case cbSituacao.ItemIndex of
    1: SQL := SQL + ' AND COALESCE(ATIVO, ''S'') = ''S''';
    2: SQL := SQL + ' AND ATIVO = ''N''';
  end;
  if Trim(edBusca.Text) <> '' then
    SQL := SQL + ' AND (NOME_RAZAO CONTAINING :NOME OR FANTASIA CONTAINING :NOME OR ' +
      'REPLACE(REPLACE(REPLACE(CPF_CNPJ, ''.'', ''''), ''-'', ''''), ''/'', '''') CONTAINING :DOC)';
  qry.SQL.Text := SQL + ' ORDER BY NOME_RAZAO, P.ID';
  qry.ParamByName('TIPO').AsString := Tipos[FTipo];
  if Trim(edBusca.Text) <> '' then
  begin
    qry.ParamByName('NOME').AsString := Trim(edBusca.Text);
    if NormalizarDocumento(edBusca.Text) = '' then
      qry.ParamByName('DOC').AsString := Trim(edBusca.Text)
    else
      qry.ParamByName('DOC').AsString := NormalizarDocumento(edBusca.Text);
  end;
  qry.Open;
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
  for I := Low(Campos) to High(Campos) do
    if btnEditar.Enabled then
      FControles[I].Text := qry.FieldByName(Campos[I]).AsString
    else
      FControles[I].Clear;
  if btnEditar.Enabled then
    FEnderecos.Carregar(DataModule2.FDConnection1, qry.FieldByName('ID').AsInteger)
  else
    FEnderecos.Clear;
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
  FEnderecos.Clear;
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
  FEnderecos.Move(lstEnderecos.ItemIndex, 0);
  Listar(0);
end;

procedure TfrmCadastro.RemoverEndereco(Sender: TObject);
begin
  if MessageDlg('Remover este endereço ao salvar o cadastro?', mtConfirmation,
    [mbYes, mbNo], 0, mbNo) <> mrYes then Exit;
  FEnderecos.Remover(lstEnderecos.ItemIndex);
  Listar(0);
end;

procedure TfrmCadastro.Validar;
  procedure Falha(Campo: TEdit; const Mensagem: string);
  begin
    Campo.SetFocus;
    raise EArgumentException.Create(Mensagem);
  end;

begin
  if Trim(edNome.Text) = '' then Falha(edNome, 'Informe o nome ou a razão social.');
  if not DocumentoValido(edDoc.Text, FTipo = tcEmpresa) then
    Falha(edDoc, 'Confira o documento. Empresas exigem CNPJ. Clientes e fornecedores aceitam CPF ou CNPJ.');
  edDoc.Text := NormalizarDocumento(edDoc.Text);
end;

procedure TfrmCadastro.Gravar(AlterarSituacao: Boolean);
var
  Comando: TFDQuery;
  ID, I: Integer;
  Valores, Lista: string;
begin
  ID := 0;
  Comando := TFDQuery.Create(nil);
  try
    Comando.Connection := qry.Connection;
    if AlterarSituacao then
      Lista := 'ATIVO = CASE WHEN ATIVO = ''N'' THEN ''S'' ELSE ''N'' END'
    else
      for I := Low(Campos) to High(Campos) do
      begin
        if I > 0 then Lista := Lista + ', ';
        Lista := Lista + Campos[I];
        if FNovo then Valores := Valores + ', :' + Campos[I]
        else Lista := Lista + ' = :' + Campos[I];
      end;

    if FNovo and not AlterarSituacao then
      Comando.SQL.Text := 'INSERT INTO PESSOAS (TIPO, ' + Lista +
        ') VALUES (:TIPO' + Valores + ') RETURNING ID'
    else
    begin
      ID := qry.FieldByName('ID').AsInteger;
      Comando.SQL.Text := 'UPDATE PESSOAS SET ' + Lista +
        ', VERSAO = VERSAO + 1 WHERE ID = :ID AND TIPO = :TIPO AND VERSAO = :VERSAO';
      Comando.ParamByName('ID').AsInteger := ID;
      Comando.ParamByName('VERSAO').AsInteger := qry.FieldByName('VERSAO').AsInteger;
    end;
    Comando.ParamByName('TIPO').AsString := Tipos[FTipo];
    if not AlterarSituacao then
      for I := Low(Campos) to High(Campos) do
        Comando.ParamByName(Campos[I]).AsString := Trim(FControles[I].Text);

    Comando.Connection.StartTransaction;
    try
      if FNovo and not AlterarSituacao then
      begin
        Comando.Open;
        ID := Comando.FieldByName('ID').AsInteger;
        Comando.Close;
      end
      else
      begin
        Comando.ExecSQL;
        if Comando.RowsAffected <> 1 then
          raise Exception.Create('Cadastro alterado por outra sessão. Atualize a consulta.');
      end;
      if not AlterarSituacao then FEnderecos.Gravar(DataModule2.FDConnection1, ID);
      Comando.Connection.Commit;
    except
      on E: Exception do
      begin
        if Comando.Connection.InTransaction then Comando.Connection.Rollback;
        if E is EFDDBEngineException then
          if (Pos('UX_PESSOA_TIPO_DOC', UpperCase(E.Message)) > 0) then
            raise EArgumentException.Create('Documento já cadastrado nesta categoria. Consulte também os inativos.');
        raise;
      end;
    end;
  finally
    Comando.Free;
  end;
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
  if MessageDlg(StringReplace(btnAtivo.Caption, '&', '', []) + ' o cadastro de ' +
    qry.FieldByName('NOME_RAZAO').AsString + '?', mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrYes then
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
  CanClose := not FEdicao or (MessageDlg('Descartar o cadastro em edição?',
    mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrYes);
end;

end.
