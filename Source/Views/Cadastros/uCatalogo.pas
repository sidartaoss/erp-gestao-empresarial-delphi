unit uCatalogo;

interface

uses
  System.Classes, System.SysUtils, Data.DB, FireDAC.Comp.Client,
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids;

type
  TTipoCatalogo = (tcProduto, tcUnidade, tcGrupo, tcRegra);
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

uses uRegrasComerciais, uDocumentos, uConfirmacao, Winapi.Windows, Vcl.Dialogs, System.UITypes, FireDAC.Stan.Param, uDMConexao;

{$R *.dfm}

const
  Tabelas: array[TTipoCatalogo] of string =
    ('PRODUTOS','UNIDADES','GRUPOS_TRIBUTARIOS','REGRAS_TRIBUTARIAS');
  Consultas: array[TTipoCatalogo] of string = (
    'select P.*, U.SIGLA, G.DESCRICAO GRUPO, case P.ATIVO when 1 then ''Ativo'' else ''Inativo'' end SITUACAO ' +
    'from PRODUTOS P join UNIDADES U on U.ID=P.UNIDADE_ID join GRUPOS_TRIBUTARIOS G on G.ID=P.GRUPO_ID ' +
    'where P.CODIGO containing :B or P.DESCRICAO containing :B or P.GTIN containing :B or P.NCM containing :B order by P.DESCRICAO',
    'select * from UNIDADES where SIGLA containing :B or DESCRICAO containing :B order by SIGLA',
    'select * from GRUPOS_TRIBUTARIOS where DESCRICAO containing :B order by DESCRICAO',
    'select R.*, G.DESCRICAO GRUPO from REGRAS_TRIBUTARIAS R join GRUPOS_TRIBUTARIOS G on G.ID=R.GRUPO_ID ' +
    'where G.DESCRICAO containing :B or R.CFOP containing :B or R.OPERACAO containing :B order by G.DESCRICAO,R.INICIO desc');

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
  procedure Opcoes(C: TComboBox; const SQL: string);
  var
    Q: TFDQuery;
  begin
    C.Clear;
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := FLista.Connection;
      Q.Open(SQL);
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
    Opcoes(Unidade,'select ID,SIGLA from UNIDADES order by SIGLA');
  if Tipo in [tcProduto,tcRegra] then
  begin
    Opcoes(Grupo,'select ID,DESCRICAO from GRUPOS_TRIBUTARIOS order by DESCRICAO');
    GrupoRegra.Items.Assign(Grupo.Items);
  end;
  if Tipo = tcRegra then
  begin
    Opcoes(UFOrigem,'select 0,UF from ESTADOS order by UF');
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
  FLista.SQL.Text := Consultas[FTipo];
  if Trim(Busca.Text) = '' then
    FLista.SQL.Text := Copy(Consultas[FTipo],1,Pos('where ',Consultas[FTipo])-1) +
      Copy(Consultas[FTipo],Pos('order by ',Consultas[FTipo]))
  else
    FLista.ParamByName('B').AsString := Trim(Busca.Text);
  FLista.Open;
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
  Q: TFDQuery;
  Campos, Valores, Atribuicoes, Campo: string;
  BR: TFormatSettings;
  DataInicial, DataFinal: TDateTime;
  Gravado: Integer;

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

  procedure Opcional(const Parametro: string; E: TEdit);
  begin
    Q.ParamByName(Parametro).DataType := ftString;
    if Trim(E.Text) = '' then Q.ParamByName(Parametro).Clear
    else Q.ParamByName(Parametro).AsString := Trim(E.Text);
  end;

begin
  BR := TFormatSettings.Create('pt-BR');
  BR.ShortDateFormat := 'dd/mm/yyyy';
  BR.DateSeparator := '/';
  BR.DecimalSeparator := ',';
  case FTipo of
    tcProduto: Campos := 'CODIGO,DESCRICAO,GTIN,NCM,CEST,ORIGEM,UNIDADE_ID,GRUPO_ID,PRECO,ATIVO';
    tcUnidade: Campos := 'SIGLA,DESCRICAO';
    tcGrupo: Campos := 'DESCRICAO';
    tcRegra: Campos := 'GRUPO_ID,REGIME,OPERACAO,UF_ORIGEM,UF_DESTINO,INICIO,FIM,CFOP,CST,CSOSN,ALIQUOTA';
  end;
  Valores := '';
  Atribuicoes := '';
  for Campo in Campos.Split([',']) do
  begin
    Valores := Valores + ',:' + Campo;
    Atribuicoes := Atribuicoes + ',' + Campo + '=:' + Campo;
  end;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FLista.Connection;
    if FID=0 then
      Q.SQL.Text := 'insert into '+Tabelas[FTipo]+' ('+Campos+') values ('+Copy(Valores,2)+') returning ID'
    else
    begin
      Q.SQL.Text := 'update '+Tabelas[FTipo]+' set VERSAO=VERSAO+1'+Atribuicoes+
        ' where ID=:ID and VERSAO=:VERSAO';
      Q.ParamByName('ID').AsInteger := FID;
      Q.ParamByName('VERSAO').AsInteger := FVersao;
    end;
    case FTipo of
      tcProduto:
        begin
          Q.ParamByName('CODIGO').AsString := UpperCase(Obrigatorio(Codigo));
          Q.ParamByName('DESCRICAO').AsString := Obrigatorio(Descricao);
          if Trim(GTIN.Text)<>'' then
          begin
            Exigir(TamanhoGTINValido(Trim(GTIN.Text)),GTIN,'GTIN deve ter 8, 12, 13 ou 14 dígitos.');
            Digitos(GTIN,Length(Trim(GTIN.Text)));
          end;
          Digitos(NCM,8);
          if Trim(CEST.Text)<>'' then Digitos(CEST,7);
          Opcional('GTIN',GTIN);
          Opcional('CEST',CEST);
          Q.ParamByName('NCM').AsString := Trim(NCM.Text);
          Escolha(Origem);
          Q.ParamByName('ORIGEM').AsInteger := Origem.ItemIndex;
          Q.ParamByName('UNIDADE_ID').AsInteger := Chave(Unidade);
          Q.ParamByName('GRUPO_ID').AsInteger := Chave(Grupo);
          Q.ParamByName('PRECO').AsCurrency := DecimalBR(Preco,9999999999999.99);
          Q.ParamByName('ATIVO').AsInteger := 1-Situacao.ItemIndex;
        end;
      tcUnidade,tcGrupo:
        begin
          Q.ParamByName('DESCRICAO').AsString := Obrigatorio(Nome);
          if FTipo=tcUnidade then Q.ParamByName('SIGLA').AsString := UpperCase(Obrigatorio(Sigla));
        end;
      tcRegra:
        begin
          Q.ParamByName('GRUPO_ID').AsInteger := Chave(GrupoRegra);
          Q.ParamByName('REGIME').AsString := Escolha(Regime);
          Q.ParamByName('OPERACAO').AsString := Escolha(Operacao);
          Q.ParamByName('UF_ORIGEM').AsString := Escolha(UFOrigem);
          Q.ParamByName('UF_DESTINO').AsString := Escolha(UFDestino);
          DataInicial := LerData(Inicio);
          Q.ParamByName('INICIO').AsDate := DataInicial;
          Q.ParamByName('FIM').DataType := ftDate;
          if Trim(Fim.Text)='' then Q.ParamByName('FIM').Clear
          else
          begin
            DataFinal := LerData(Fim);
            Exigir(VigenciaValida(DataInicial, DataFinal),Fim,'O fim deve ser igual ou posterior ao início.');
            Q.ParamByName('FIM').AsDate := DataFinal;
          end;
          Digitos(CFOP,4);
          Q.ParamByName('CFOP').AsString := Trim(CFOP.Text);
          if CST.Enabled then Digitos(CST,2) else Digitos(CSOSN,3);
          Opcional('CST',CST);
          Opcional('CSOSN',CSOSN);
          Q.ParamByName('ALIQUOTA').AsCurrency := DecimalBR(Aliquota,100);
        end;
    end;
    Q.Connection.StartTransaction;
    try
      Gravado := FID;
      if FID=0 then
      begin
        Q.Open;
        Gravado := Q.FieldByName('ID').AsInteger;
        Q.Close;
      end
      else
      begin
        Q.ExecSQL;
        if Q.RowsAffected <> 1 then
          raise EDatabaseError.Create('Registro alterado por outro usuário. Cancele e pesquise novamente.');
      end;
      Q.Connection.Commit;
      FID := Gravado;
    except
      if Q.Connection.InTransaction then Q.Connection.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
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
