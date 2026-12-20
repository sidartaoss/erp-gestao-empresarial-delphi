unit uEnderecos;

interface

uses System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client;

type
  TEndereco = class
    ID: Integer;
    Finalidade, CEP, Rua, Numero, Complemento, Bairro, Municipio, UF, IBGE: string;
    function Descricao: string;
  end;

  TEnderecos = class(TObjectList<TEndereco>)
  private
    FRemovidos: TArray<Integer>;
    function ResolverMunicipio(Q: TFDQuery; E: TEndereco): Integer;
  public
    procedure Remover(Indice: Integer);
    procedure Carregar(Conexao: TFDConnection; Pessoa: Integer);
    procedure Gravar(Conexao: TFDConnection; Pessoa: Integer);
  end;

const
  Finalidades = 'GFCE';
  Rotulos: array[0..3] of string = ('Geral', 'Fiscal', 'Cobrança', 'Entrega');

implementation

uses FireDAC.Stan.Param, Data.DB;

function TEndereco.Descricao: string;
begin
  Result := Rotulos[Pos(Finalidade, Finalidades) - 1] + '   |   ' + Rua;
  if Numero <> '' then Result := Result + ', ' + Numero;
  if Complemento <> '' then Result := Result + ' - ' + Complemento;
  if Bairro <> '' then Result := Result + ' - ' + Bairro;
  if Municipio <> '' then Result := Result + '   |   ' + Municipio;
  if UF <> '' then Result := Result + '/' + UF;
  if CEP <> '' then Result := Result + '   |   ' + CEP;
end;

procedure TEnderecos.Remover(Indice: Integer);
begin
  if Items[Indice].ID <> 0 then
    FRemovidos := FRemovidos + [Items[Indice].ID];
  Delete(Indice);
end;

procedure TEnderecos.Carregar(Conexao: TFDConnection; Pessoa: Integer);
var
  Q: TFDQuery;
  E: TEndereco;
begin
  FRemovidos := nil;
  Clear;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Conexao;
    Q.SQL.Text := 'SELECT E.*, M.NOME, M.UF, M.COD_IBGE FROM ENDERECOS E ' +
      'LEFT JOIN MUNICIPIOS M ON M.ID=E.ID_MUNICIPIO WHERE E.ID_PESSOA=:P ' +
      'ORDER BY E.PRINCIPAL DESC, E.ID';
    Q.ParamByName('P').AsInteger := Pessoa;
    Q.Open;
    while not Q.Eof do
    begin
      E := TEndereco.Create;
      Add(E);
      E.ID := Q.FieldByName('ID').AsInteger;
      E.Finalidade := Q.FieldByName('FINALIDADE').AsString;
      E.CEP := Q.FieldByName('CEP').AsString;
      E.Rua := Q.FieldByName('LOGRADOURO').AsString;
      E.Numero := Q.FieldByName('NUMERO').AsString;
      E.Complemento := Q.FieldByName('COMPLEMENTO').AsString;
      E.Bairro := Q.FieldByName('BAIRRO').AsString;
      E.Municipio := Q.FieldByName('NOME').AsString;
      E.UF := Q.FieldByName('UF').AsString;
      E.IBGE := Q.FieldByName('COD_IBGE').AsString;
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

function TEnderecos.ResolverMunicipio(Q: TFDQuery; E: TEndereco): Integer;
var
  Codigo: string;
begin
  Result := 0;
  if (E.Municipio = '') and (E.UF = '') and (E.IBGE = '') then Exit;
  Q.Close;
  Q.SQL.Text := 'SELECT ID, NOME, UF, COD_IBGE FROM MUNICIPIOS WHERE ' +
    '(COALESCE(UF, '''')=:UF AND UPPER(COALESCE(NOME, ''''))=UPPER(:NOME)) ' +
    'OR COD_IBGE=:COD';
  Q.ParamByName('UF').AsString := E.UF;
  Q.ParamByName('NOME').AsString := E.Municipio;
  Q.ParamByName('COD').AsString := E.IBGE;
  Q.Open;
  if not Q.IsEmpty then
  begin
    Result := Q.FieldByName('ID').AsInteger;
    Codigo := Q.FieldByName('COD_IBGE').AsString;
    if (Q.FieldByName('UF').AsString <> E.UF) or
      not SameText(Q.FieldByName('NOME').AsString, E.Municipio) or
      ((E.IBGE <> '') and (Codigo <> '') and (E.IBGE <> Codigo)) then
      raise EArgumentException.Create('O código IBGE diverge do município ou da UF já cadastrados.');
    Q.Close;
    if (Codigo = '') and (E.IBGE <> '') then
    begin
      Q.SQL.Text := 'UPDATE MUNICIPIOS SET COD_IBGE=:COD WHERE ID=:ID AND COD_IBGE IS NULL';
      Q.ParamByName('COD').AsString := E.IBGE;
      Q.ParamByName('ID').AsInteger := Result;
      Q.ExecSQL;
    end;
    Exit;
  end;
  Q.Close;
  Q.SQL.Text := 'INSERT INTO MUNICIPIOS(UF,NOME,COD_IBGE) VALUES ' +
    '(:UF,:NOME,NULLIF(:COD,'''')) RETURNING ID';
  Q.ParamByName('UF').AsString := E.UF;
  Q.ParamByName('NOME').AsString := E.Municipio;
  Q.ParamByName('COD').AsString := E.IBGE;
  Q.Open;
  Result := Q.FieldByName('ID').AsInteger;
  Q.Close;
end;

procedure TEnderecos.Gravar(Conexao: TFDConnection; Pessoa: Integer);
var
  Q: TFDQuery;
  E: TEndereco;
  I, Cidade: Integer;
begin
  // A versão da pessoa já foi conferida na mesma transação.
  if not Conexao.InTransaction then raise Exception.Create('Transação de cadastro ausente.');
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Conexao;
    for I in FRemovidos do
    begin
      Q.SQL.Text := 'DELETE FROM ENDERECOS WHERE ID_PESSOA=:P AND ID=:ID';
      Q.ParamByName('P').AsInteger := Pessoa;
      Q.ParamByName('ID').AsInteger := I;
      Q.ExecSQL;
    end;
    Q.SQL.Text := 'UPDATE ENDERECOS SET PRINCIPAL=0 WHERE ID_PESSOA=:P AND PRINCIPAL=1';
    Q.ParamByName('P').AsInteger := Pessoa;
    Q.ExecSQL;
    for I := 0 to Count - 1 do
    begin
      E := Items[I];
      Cidade := ResolverMunicipio(Q, E);
      if E.ID = 0 then
        Q.SQL.Text := 'INSERT INTO ENDERECOS (ID_PESSOA,ID_MUNICIPIO,FINALIDADE,PRINCIPAL,' +
          'CEP,LOGRADOURO,NUMERO,COMPLEMENTO,BAIRRO) VALUES ' +
          '(:P,NULLIF(:M,0),:F,:PR,:CEP,:R,:N,:C,:B)'
      else
      begin
        Q.SQL.Text := 'UPDATE ENDERECOS SET ID_MUNICIPIO=NULLIF(:M,0), FINALIDADE=:F, ' +
          'PRINCIPAL=:PR, CEP=:CEP, LOGRADOURO=:R, NUMERO=:N, COMPLEMENTO=:C, BAIRRO=:B ' +
          'WHERE ID_PESSOA=:P AND ID=:ID';
        Q.ParamByName('ID').AsInteger := E.ID;
      end;
      Q.ParamByName('P').AsInteger := Pessoa;
      Q.ParamByName('M').AsInteger := Cidade;
      Q.ParamByName('F').AsString := E.Finalidade;
      Q.ParamByName('PR').AsInteger := Ord(I = 0);
      Q.ParamByName('CEP').AsString := E.CEP;
      Q.ParamByName('R').AsString := E.Rua;
      Q.ParamByName('N').AsString := E.Numero;
      Q.ParamByName('C').AsString := E.Complemento;
      Q.ParamByName('B').AsString := E.Bairro;
      Q.ExecSQL;
      if Q.RowsAffected <> 1 then raise Exception.Create('Endereço alterado. Reabra o cadastro.');
    end;
  finally
    Q.Free;
  end;
end;

end.
