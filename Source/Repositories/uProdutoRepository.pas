unit uProdutoRepository;

interface

uses FireDAC.Comp.Client, uProduto;

type
  TOpcoesCatalogo = (ocUnidades, ocGrupos, ocEstados);

procedure AbrirOpcoes(Q: TFDQuery; Opcoes: TOpcoesCatalogo);
function SQLCatalogo(Tipo: TTipoCatalogo; ComBusca: Boolean): string;
procedure ConsultarCatalogo(FLista: TFDQuery; FTipo: TTipoCatalogo; const Busca: string);
function GravarCatalogo(Conexao: TFDConnection; const Dados: TRegistroCatalogo): Integer;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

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

procedure AbrirOpcoes(Q: TFDQuery; Opcoes: TOpcoesCatalogo);
const
  sqlUnidades = 'select ID,SIGLA from UNIDADES order by SIGLA';
  sqlGrupos = 'select ID,DESCRICAO from GRUPOS_TRIBUTARIOS order by DESCRICAO';
  sqlEstados = 'select 0,UF from ESTADOS order by UF';

begin
  case Opcoes of
    ocUnidades: Q.Open(sqlUnidades);
    ocGrupos: Q.Open(sqlGrupos);
    ocEstados: Q.Open(sqlEstados);
  end;
end;

function SQLCatalogo(Tipo: TTipoCatalogo; ComBusca: Boolean): string;
begin
  Result := Consultas[Tipo];
  if not ComBusca then
    Result := Copy(Result, 1, Pos('where ', Result)-1) + Copy(Result, Pos('order by ', Result));
end;

procedure ConsultarCatalogo(FLista: TFDQuery; FTipo: TTipoCatalogo; const Busca: string);
begin
  FLista.SQL.Text := SQLCatalogo(FTipo, Trim(Busca) <> '');
  if Trim(Busca) <> '' then
    FLista.ParamByName('B').AsString := Trim(Busca);
  FLista.Open;
end;

function GravarCatalogo(Conexao: TFDConnection; const Dados: TRegistroCatalogo): Integer;
var
  Q: TFDQuery;
  Campos, Valores, Atribuicoes, Campo: string;
  FTipo: TTipoCatalogo;
  FID, FVersao, Gravado: Integer;

  procedure Opcional(const Parametro, Valor: string);
  begin
    Q.ParamByName(Parametro).DataType := ftString;
    if Valor = '' then Q.ParamByName(Parametro).Clear
    else Q.ParamByName(Parametro).AsString := Valor;
  end;
begin
  FTipo := Dados.Tipo;
  FID := Dados.ID;
  FVersao := Dados.Versao;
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
    Q.Connection := Conexao;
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
          Q.ParamByName('CODIGO').AsString := Dados.Produto.Codigo;
          Q.ParamByName('DESCRICAO').AsString := Dados.Produto.Descricao;
          Q.ParamByName('NCM').AsString := Dados.Produto.NCM;
          Q.ParamByName('ORIGEM').AsInteger := Dados.Produto.Origem;
          Q.ParamByName('UNIDADE_ID').AsInteger := Dados.Produto.UnidadeID;
          Q.ParamByName('GRUPO_ID').AsInteger := Dados.Produto.GrupoID;
          Q.ParamByName('PRECO').AsCurrency := Dados.Produto.Preco;
          Q.ParamByName('ATIVO').AsInteger := Dados.Produto.Ativo;
          Opcional('GTIN',Dados.Produto.GTIN);
          Opcional('CEST',Dados.Produto.CEST);
        end;
      tcUnidade,tcGrupo:
        begin
          Q.ParamByName('DESCRICAO').AsString := Dados.Descricao;
          if FTipo=tcUnidade then Q.ParamByName('SIGLA').AsString := Dados.Sigla;
        end;
      tcRegra:
        begin
          Q.ParamByName('GRUPO_ID').AsInteger := Dados.Regra.GrupoID;
          Q.ParamByName('REGIME').AsString := Dados.Regra.Regime;
          Q.ParamByName('OPERACAO').AsString := Dados.Regra.Operacao;
          Q.ParamByName('UF_ORIGEM').AsString := Dados.Regra.UFOrigem;
          Q.ParamByName('UF_DESTINO').AsString := Dados.Regra.UFDestino;
          Q.ParamByName('INICIO').AsDate := Dados.Regra.Inicio;
          Q.ParamByName('CFOP').AsString := Dados.Regra.CFOP;
          Q.ParamByName('ALIQUOTA').AsCurrency := Dados.Regra.Aliquota;
          Q.ParamByName('FIM').DataType := ftDate;
          if Dados.Regra.TemFim then Q.ParamByName('FIM').AsDate := Dados.Regra.Fim
          else Q.ParamByName('FIM').Clear;
          Opcional('CST',Dados.Regra.CST);
          Opcional('CSOSN',Dados.Regra.CSOSN);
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
      Result := Gravado;
    except
      if Q.Connection.InTransaction then Q.Connection.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
end;

end.
