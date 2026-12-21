unit uCatalogo;

interface

uses
  uProduto, System.Classes, System.SysUtils, Data.DB, FireDAC.Comp.Client,
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids;

type
  TfrmCatalogo = class(TForm)
    lbl1: TLabel;
    Modo: TComboBox;
    lbl2: TLabel;
    Busca: TEdit;
    Buscar: TButton;
    Novo: TButton;
    Grade: TDBGrid;
    lbl3: TLabel;
    Codigo: TEdit;
    lbl4: TLabel;
    Descricao: TEdit;
    lbl5: TLabel;
    GTIN: TEdit;
    lbl6: TLabel;
    Unidade: TComboBox;
    lbl7: TLabel;
    Grupo: TComboBox;
    lbl8: TLabel;
    Preco: TEdit;
    lbl9: TLabel;
    Situacao: TComboBox;
    lbl10: TLabel;
    NCM: TEdit;
    lbl11: TLabel;
    CEST: TEdit;
    lbl12: TLabel;
    Origem: TComboBox;
    Produto: TPanel;
    lbl13: TLabel;
    Nome: TEdit;
    lbl14: TLabel;
    Sigla: TEdit;
    Auxiliar: TPanel;
    lbl15: TLabel;
    GrupoRegra: TComboBox;
    lbl16: TLabel;
    Regime: TComboBox;
    lbl17: TLabel;
    Operacao: TComboBox;
    lbl18: TLabel;
    UFOrigem: TComboBox;
    lbl19: TLabel;
    UFDestino: TComboBox;
    lbl20: TLabel;
    Inicio: TEdit;
    lbl21: TLabel;
    Fim: TEdit;
    lbl22: TLabel;
    CFOP: TEdit;
    lbl23: TLabel;
    CST: TEdit;
    lbl24: TLabel;
    CSOSN: TEdit;
    lbl25: TLabel;
    Aliquota: TEdit;
    Regra: TPanel;
    Editar: TButton;
    Salvar: TButton;
    Cancelar: TButton;
    Fechar: TButton;
    procedure Iniciar(Sender: TObject);
    procedure ConfirmarSaida(Sender: TObject; var CanClose: Boolean);
    procedure Trocar(Sender: TObject);
    procedure Consultar(Sender: TObject);
    procedure TeclaBusca(Sender: TObject; var Key: Char);
    procedure Incluir(Sender: TObject);
    procedure Alterar(Sender: TObject);
    procedure Gravar(Sender: TObject);
    procedure Desfazer(Sender: TObject);
    procedure Encerrar(Sender: TObject);
    procedure MudarRegime(Sender: TObject);
  private
    FLista: TFDQuery;
    FTipo: TTipoCatalogo;
    FID, FVersao: Integer;
    procedure Editando(Ativo: Boolean);
    procedure Carregar(Sender: TObject; Field: TField);
    procedure AbrirEdicao(NovoRegistro: Boolean);
    procedure Persistir;
  public
    procedure Preparar(Tipo: TTipoCatalogo);
  end;

implementation

uses uProdutoRepository, uDocumentos, uConfirmacao, Winapi.Windows, Vcl.Dialogs, System.UITypes, FireDAC.Stan.Param, uDMConexao;

{$R *.dfm}

procedure TfrmCatalogo.Iniciar(Sender: TObject);
var
  DS: TDataSource;
begin
  FLista := TFDQuery.Create(Self);
  FLista.Connection := DataModule2.FDConnection1;
  DS := TDataSource.Create(Self);
  DS.DataSet := FLista;
  Grade.DataSource := DS;
  Modo.Items.AddStrings(['Produtos','Unidades de medida','Grupos tributários','Regras tributárias']);
  Situacao.Items.AddStrings(['Ativo','Inativo']);
  Origem.Items.AddStrings(['0 - Nacional','1 - Estrangeira, importação direta',
    '2 - Estrangeira, adquirida no mercado interno','3 - Nacional, conteúdo importado acima de 40% até 70%',
    '4 - Nacional, processo produtivo básico','5 - Nacional, conteúdo importado até 40%',
    '6 - Importação direta, sem similar nacional','7 - Mercado interno, sem similar nacional',
    '8 - Nacional, conteúdo importado acima de 70%']);
  Regime.Items.AddStrings(['NORMAL','SIMPLES']);
  Operacao.Items.AddStrings(['VENDA','COMPRA','DEVOLUCAO VENDA','DEVOLUCAO COMPRA']);
end;

procedure TfrmCatalogo.Preparar(Tipo: TTipoCatalogo);
  procedure Opcoes(C: TComboBox; Fonte: TOpcoesCatalogo);
  var
    Q: TFDQuery;
  begin
    C.Clear;
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := FLista.Connection;
      AbrirOpcoes(Q, Fonte);
      while not Q.Eof do
      begin
        C.Items.AddObject(Q.Fields[1].AsString, TObject(NativeInt(Q.Fields[0].AsInteger)));
        Q.Next;
      end;
    finally
      Q.Free;
    end;
  end;
begin
  FTipo := Tipo;
  Modo.ItemIndex := Ord(Tipo);
  Caption := 'Cadastro de ' + Modo.Text;
  Busca.Clear;
  case Tipo of
    tcProduto: lbl2.Caption := 'Código, descrição, GTIN ou NCM';
    tcGrupo: lbl2.Caption := 'Descrição do grupo';
    tcUnidade: lbl2.Caption := 'Sigla ou descrição';
    tcRegra: lbl2.Caption := 'Grupo, CFOP ou operação';
  end;
  Produto.Visible := Tipo = tcProduto;
  Auxiliar.Visible := Tipo in [tcGrupo,tcUnidade];
  Regra.Visible := Tipo = tcRegra;
  Sigla.Visible := Tipo = tcUnidade;
  lbl14.Visible := Sigla.Visible;
  if Tipo = tcUnidade then Nome.MaxLength := 50 else Nome.MaxLength := 60;
  if Tipo = tcProduto then
    Opcoes(Unidade,ocUnidades);
  if Tipo in [tcProduto,tcRegra] then
  begin
    Opcoes(Grupo,ocGrupos);
    GrupoRegra.Items.Assign(Grupo.Items);
  end;
  if Tipo = tcRegra then
  begin
    Opcoes(UFOrigem,ocEstados);
    UFDestino.Items.Assign(UFOrigem.Items);
  end;
  Consultar(nil);
end;

procedure TfrmCatalogo.Trocar(Sender: TObject);
begin
  Preparar(TTipoCatalogo(Modo.ItemIndex));
end;

procedure TfrmCatalogo.TeclaBusca(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    Consultar(nil);
  end;
end;

procedure TfrmCatalogo.Consultar(Sender: TObject);
  procedure Col(const Campo, Titulo: string; Largura: Integer);
  var
    C: TColumn;
  begin
    C := Grade.Columns.Add;
    C.FieldName := Campo;
    C.Title.Caption := Titulo;
    C.Width := MulDiv(Largura, CurrentPPI, 96);
  end;
begin
  Grade.DataSource.OnDataChange := nil;
  FLista.Close;
  Grade.Columns.Clear;
  ConsultarCatalogo(FLista, FTipo, Busca.Text);
  Grade.Columns.Clear;
  case FTipo of
    tcProduto:
      begin
        Col('CODIGO','Código',110);
        Col('DESCRICAO','Produto',265);
        Col('SIGLA','Un.',50);
        Col('NCM','NCM',90);
        Col('GRUPO','Grupo',155);
        Col('PRECO','Preço (R$)',110);
        TNumericField(FLista.FieldByName('PRECO')).DisplayFormat := '#,##0.00';
        Col('SITUACAO','Situação',85);
      end;
    tcUnidade, tcGrupo:
      begin
        if FTipo = tcUnidade then Col('SIGLA','Sigla',124);
        Col('DESCRICAO','Descrição',700);
      end;
    tcRegra:
      begin
        Col('GRUPO','Grupo tributário',180);
        Col('REGIME','Regime',90);
        Col('OPERACAO','Operação',160);
        Col('UF_ORIGEM','De',44);
        Col('UF_DESTINO','Para',46);
        Col('INICIO','Início',102);
        Col('FIM','Fim',102);
        Col('CFOP','CFOP',60);
        Col('ALIQUOTA','ICMS',76);
        TNumericField(FLista.FieldByName('ALIQUOTA')).DisplayFormat := '0.00"%"';
      end;
  end;
  Editando(False);
  Grade.DataSource.OnDataChange := Carregar;
  Carregar(nil,nil);
end;

procedure TfrmCatalogo.Editando(Ativo: Boolean);
begin
  Grade.Enabled := not Ativo;
  Modo.Enabled := not Ativo;
  Busca.Enabled := not Ativo;
  Buscar.Enabled := not Ativo;
  Novo.Enabled := not Ativo;
  Editar.Enabled := not Ativo and not FLista.IsEmpty;
  Salvar.Enabled := Ativo;
  Cancelar.Enabled := Ativo;
  Produto.Enabled := Ativo;
  Auxiliar.Enabled := Ativo;
  Regra.Enabled := Ativo;
end;

procedure TfrmCatalogo.Carregar(Sender: TObject; Field: TField);
begin
  if not Salvar.Enabled and FLista.Active then AbrirEdicao(FLista.IsEmpty);
end;

procedure TfrmCatalogo.AbrirEdicao(NovoRegistro: Boolean);
  function Valor(const Campo: string): string;
  begin
    if NovoRegistro then Exit('');
    Result := FLista.FieldByName(Campo).AsString;
  end;
  procedure Selecionar(C: TComboBox; const Campo: string);
  begin
    C.ItemIndex := C.Items.IndexOfObject(TObject(NativeInt(StrToIntDef(Valor(Campo),-1))));
  end;
  function DataTexto(const Campo: string): string;
  begin
    Result := '';
    if not NovoRegistro and not FLista.FieldByName(Campo).IsNull then
      Result := FormatDateTime('dd"/"mm"/"yyyy',FLista.FieldByName(Campo).AsDateTime);
  end;
begin
  FID := StrToIntDef(Valor('ID'),0);
  FVersao := StrToIntDef(Valor('VERSAO'),0);
  case FTipo of
    tcProduto:
      begin
        Codigo.Text := Valor('CODIGO');
        Descricao.Text := Valor('DESCRICAO');
        GTIN.Text := Valor('GTIN');
        NCM.Text := Valor('NCM');
        CEST.Text := Valor('CEST');
        Preco.Text := StringReplace(Valor('PRECO'),'.',',',[]);
        Origem.ItemIndex := StrToIntDef(Valor('ORIGEM'),-1);
        Situacao.ItemIndex := 1-StrToIntDef(Valor('ATIVO'),1);
        Selecionar(Unidade,'UNIDADE_ID');
        Selecionar(Grupo,'GRUPO_ID');
      end;
    tcUnidade,tcGrupo:
      begin
        Nome.Text := Valor('DESCRICAO');
        if FTipo = tcUnidade then Sigla.Text := Valor('SIGLA');
      end;
    tcRegra:
      begin
        Selecionar(GrupoRegra,'GRUPO_ID');
        Regime.ItemIndex := Regime.Items.IndexOf(Valor('REGIME'));
        Operacao.ItemIndex := Operacao.Items.IndexOf(Valor('OPERACAO'));
        UFOrigem.ItemIndex := UFOrigem.Items.IndexOf(Valor('UF_ORIGEM'));
        UFDestino.ItemIndex := UFDestino.Items.IndexOf(Valor('UF_DESTINO'));
        Inicio.Text := DataTexto('INICIO');
        Fim.Text := DataTexto('FIM');
        CFOP.Text := Valor('CFOP');
        CST.Text := Valor('CST');
        CSOSN.Text := Valor('CSOSN');
        if NovoRegistro then Aliquota.Clear
        else Aliquota.Text := FormatFloat('0.00', FLista.FieldByName('ALIQUOTA').AsCurrency,
          TFormatSettings.Create('pt-BR'));
        MudarRegime(nil);
      end;
  end;
end;

procedure TfrmCatalogo.MudarRegime(Sender: TObject);
begin
  CST.Enabled := Regime.ItemIndex = 0;
  CSOSN.Enabled := Regime.ItemIndex = 1;
  if not CST.Enabled then CST.Clear;
  if not CSOSN.Enabled then CSOSN.Clear;
end;

procedure TfrmCatalogo.Incluir(Sender: TObject);
begin
  if (FTipo in [tcProduto,tcRegra]) and (Grupo.Items.Count = 0) then
  begin
    ShowMessage('Cadastre primeiro um grupo tributário.');
    Preparar(tcGrupo);
    Exit;
  end;
  AbrirEdicao(True);
  Editando(True);
  case FTipo of
    tcProduto: Codigo.SetFocus;
    tcRegra: GrupoRegra.SetFocus;
    else Nome.SetFocus;
  end;
end;

procedure TfrmCatalogo.Alterar(Sender: TObject);
begin
  if not FLista.IsEmpty then Editando(True);
end;

procedure TfrmCatalogo.Desfazer(Sender: TObject);
begin
  Editando(False);
  Carregar(nil,nil);
end;

procedure TfrmCatalogo.Encerrar(Sender: TObject);
begin
  Close;
end;

procedure TfrmCatalogo.ConfirmarSaida(Sender: TObject; var CanClose: Boolean);
begin
  if Salvar.Enabled then
    CanClose := ConfirmarAcao('Descartar alterações', 'Descartar a edição em andamento?');
end;

procedure TfrmCatalogo.Persistir;
var
  Dados: TRegistroCatalogo;
  BR: TFormatSettings;
  DataInicial, DataFinal: TDateTime;

  procedure Exigir(Ok: Boolean; C: TWinControl; const Msg: string);
  begin
    if Ok then Exit;
    if C.CanFocus then C.SetFocus;
    raise EArgumentException.Create(Msg);
  end;

  function Escolha(C: TComboBox): string;
  begin
    Exigir(C.ItemIndex >= 0,C,'Selecione uma opção no campo indicado.');
    Result := C.Text;
  end;

  function Chave(C: TComboBox): Integer;
  begin
    Escolha(C);
    Result := Integer(NativeInt(C.Items.Objects[C.ItemIndex]));
  end;

  function Obrigatorio(E: TEdit): string;
  begin
    Result := Trim(E.Text);
    Exigir(Result <> '',E,'Preencha o campo obrigatório.');
  end;

  procedure Digitos(E: TEdit; Quantidade: Integer);
  var
    S: string;
  begin
    S := Obrigatorio(E);
    Exigir(Length(S) = Quantidade,E,Format('Informe %d dígitos.',[Quantidade]));
    Exigir(SoDigitos(S),E,'Informe apenas dígitos.');
  end;

  function DecimalBR(E: TEdit; Limite: Currency): Currency;
  var
    S: string;
    D: Char;
    P: Integer;
  begin
    S := StringReplace(Obrigatorio(E),'.',',',[]);
    for D in S do Exigir(CharInSet(D,['0'..'9',',']),E,'Use números sem separador de milhar.');
    P := Pos(',',S);
    Exigir((P=0) or ((P>1) and (P<Length(S)) and (Length(S)-P<=2)),E,'Use até duas casas decimais.');
    Exigir(TryStrToCurr(S,Result,BR),E,'Valor decimal inválido.');
    Exigir(Result<=Limite,E,'Valor acima do limite permitido.');
  end;

  function LerData(E: TEdit): TDateTime;
  var
    S: string;
  begin
    S := Obrigatorio(E);
    Exigir((Length(S)=10) and TryStrToDate(S,Result,BR),E,'Informe uma data válida em dd/mm/aaaa.');
  end;

begin
  BR := TFormatSettings.Create('pt-BR');
  BR.ShortDateFormat := 'dd/mm/yyyy';
  BR.DateSeparator := '/';
  BR.DecimalSeparator := ',';
  Dados := Default(TRegistroCatalogo);
  Dados.ID := FID;
  Dados.Versao := FVersao;
  Dados.Tipo := FTipo;
  case FTipo of
    tcProduto:
      begin
        Dados.Produto.Codigo := UpperCase(Obrigatorio(Codigo));
        Dados.Produto.Descricao := Obrigatorio(Descricao);
        Dados.Produto.GTIN := Trim(GTIN.Text);
        if Dados.Produto.GTIN<>'' then
        begin
          Exigir(Dados.Produto.GTINPermitido,GTIN,'GTIN deve ter 8, 12, 13 ou 14 dígitos.');
        end;
        Digitos(NCM,8);
        if Trim(CEST.Text)<>'' then Digitos(CEST,7);
        Dados.Produto.CEST := Trim(CEST.Text);
        Dados.Produto.NCM := Trim(NCM.Text);
        Escolha(Origem);
        Dados.Produto.Origem := Origem.ItemIndex;
        Dados.Produto.UnidadeID := Chave(Unidade);
        Dados.Produto.GrupoID := Chave(Grupo);
        Dados.Produto.Preco := DecimalBR(Preco,9999999999999.99);
        Dados.Produto.Ativo := 1-Situacao.ItemIndex;
      end;
    tcUnidade,tcGrupo:
      begin
        Dados.Descricao := Obrigatorio(Nome);
        if FTipo=tcUnidade then Dados.Sigla := UpperCase(Obrigatorio(Sigla));
      end;
    tcRegra:
      begin
        Dados.Regra.GrupoID := Chave(GrupoRegra);
        Dados.Regra.Regime := Escolha(Regime);
        Dados.Regra.Operacao := Escolha(Operacao);
        Dados.Regra.UFOrigem := Escolha(UFOrigem);
        Dados.Regra.UFDestino := Escolha(UFDestino);
        DataInicial := LerData(Inicio);
        Dados.Regra.Inicio := DataInicial;
        Dados.Regra.TemFim := Trim(Fim.Text)<>'';
        if Dados.Regra.TemFim then
        begin
          DataFinal := LerData(Fim);
          Dados.Regra.Fim := DataFinal;
          Exigir(Dados.Regra.PeriodoValido,Fim,'O fim deve ser igual ou posterior ao início.');
        end;
        Digitos(CFOP,4);
        Dados.Regra.CFOP := Trim(CFOP.Text);
        if CST.Enabled then Digitos(CST,2) else Digitos(CSOSN,3);
        Dados.Regra.CST := Trim(CST.Text);
        Dados.Regra.CSOSN := Trim(CSOSN.Text);
        Dados.Regra.Aliquota := DecimalBR(Aliquota,100);
      end;
  end;
  FID := GravarCatalogo(DataModule2.FDConnection1, Dados);
end;

procedure TfrmCatalogo.Gravar(Sender: TObject);
var
  Salvo: Integer;
begin
  try
    Persistir;
  except
    on E: Exception do
    begin
      ShowMessage('Não foi possível salvar. ' + E.Message);
      Exit;
    end;
  end;
  Salvo := FID;
  Editando(False);
  Busca.Clear;
  Consultar(nil);
  if Salvo<>0 then FLista.Locate('ID',Salvo,[]);
end;

end.
