unit uPessoaRepository;

interface

uses FireDAC.Comp.Client, uPessoa, uEnderecos, uEnderecoRepository, uDocumentos;

const
  Tipos: array[TTipoCadastro] of string = ('E', 'C', 'F');
  CamposPessoa: array[0..5] of string = (
    'NOME_RAZAO', 'FANTASIA', 'CPF_CNPJ', 'IE', 'TELEFONE', 'EMAIL');

procedure ConsultarPessoas(qry: TFDQuery; FTipo: TTipoCadastro; Situacao: Integer; const Busca: string);
function GravarPessoa(Conexao: TFDConnection; const Pessoa: TPessoa; FEnderecos: TEnderecos; AlterarSituacao: Boolean): Integer;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param, FireDAC.Stan.Error;

procedure ConsultarPessoas(qry: TFDQuery; FTipo: TTipoCadastro; Situacao: Integer; const Busca: string);
var
  SQL: string;
begin
  qry.Close;
  SQL := 'SELECT P.*, M.NOME AS MUNICIPIO, M.UF, CASE WHEN ATIVO = ''N'' THEN ''Inativo'' ELSE ''Ativo'' END AS SITUACAO ' +
    'FROM PESSOAS P LEFT JOIN ENDERECOS E ON E.ID_PESSOA=P.ID AND E.PRINCIPAL=1 ' +
    'LEFT JOIN MUNICIPIOS M ON M.ID=E.ID_MUNICIPIO WHERE P.TIPO = :TIPO';
  case Situacao of
    1: SQL := SQL + ' AND COALESCE(ATIVO, ''S'') = ''S''';
    2: SQL := SQL + ' AND ATIVO = ''N''';
  end;
  if Trim(Busca) <> '' then
    SQL := SQL + ' AND (NOME_RAZAO CONTAINING :NOME OR FANTASIA CONTAINING :NOME OR ' +
      'REPLACE(REPLACE(REPLACE(CPF_CNPJ, ''.'', ''''), ''-'', ''''), ''/'', '''') CONTAINING :DOC)';
  qry.SQL.Text := SQL + ' ORDER BY NOME_RAZAO, P.ID';
  qry.ParamByName('TIPO').AsString := Tipos[FTipo];
  if Trim(Busca) <> '' then
  begin
    qry.ParamByName('NOME').AsString := Trim(Busca);
    if NormalizarDocumento(Busca) = '' then
      qry.ParamByName('DOC').AsString := Trim(Busca)
    else
      qry.ParamByName('DOC').AsString := NormalizarDocumento(Busca);
  end;
  qry.Open;
end;

function GravarPessoa(Conexao: TFDConnection; const Pessoa: TPessoa; FEnderecos: TEnderecos; AlterarSituacao: Boolean): Integer;
var
  Comando: TFDQuery;
  ID, I: Integer;
  Valores, Lista: string;
  Dados: array[0..5] of string;
  FNovo: Boolean;
begin
  FNovo := Pessoa.ID = 0;
  Dados[0] := Pessoa.Nome;
  Dados[1] := Pessoa.Fantasia;
  Dados[2] := Pessoa.Documento;
  Dados[3] := Pessoa.IE;
  Dados[4] := Pessoa.Telefone;
  Dados[5] := Pessoa.Email;
  ID := 0;
  Comando := TFDQuery.Create(nil);
  try
    Comando.Connection := Conexao;
    if AlterarSituacao then
      Lista := 'ATIVO = CASE WHEN ATIVO = ''N'' THEN ''S'' ELSE ''N'' END'
    else
      for I := Low(CamposPessoa) to High(CamposPessoa) do
      begin
        if I > 0 then Lista := Lista + ', ';
        Lista := Lista + CamposPessoa[I];
        if FNovo then Valores := Valores + ', :' + CamposPessoa[I]
        else Lista := Lista + ' = :' + CamposPessoa[I];
      end;

    if FNovo and not AlterarSituacao then
      Comando.SQL.Text := 'INSERT INTO PESSOAS (TIPO, ' + Lista +
        ') VALUES (:TIPO' + Valores + ') RETURNING ID'
    else
    begin
      ID := Pessoa.ID;
      Comando.SQL.Text := 'UPDATE PESSOAS SET ' + Lista +
        ', VERSAO = VERSAO + 1 WHERE ID = :ID AND TIPO = :TIPO AND VERSAO = :VERSAO';
      Comando.ParamByName('ID').AsInteger := ID;
      Comando.ParamByName('VERSAO').AsInteger := Pessoa.Versao;
    end;
    Comando.ParamByName('TIPO').AsString := Tipos[Pessoa.Tipo];
    if not AlterarSituacao then
      for I := Low(CamposPessoa) to High(CamposPessoa) do
        Comando.ParamByName(CamposPessoa[I]).AsString := Trim(Dados[I]);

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
      if not AlterarSituacao then GravarEnderecos(Conexao, ID, FEnderecos);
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
  Result := ID;
end;

end.
