unit uFiscalRepository;

interface

uses FireDAC.Comp.Client, uNotaFiscal;

procedure RegistrarNota(C: TFDConnection; const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
function EmitentesAtivos(Conexao: TFDConnection): TFDQuery;
procedure ListarNotas(Lista: TFDQuery);
function PedidoFiscal(Conexao: TFDConnection; Pedido: Integer): TFDQuery;
procedure HistoricoNota(Q: TFDQuery; Pedido: Integer);
function DocumentosNota(Conexao: TFDConnection; Cliente, Emitente: Integer): TFDQuery;
function NumeroDisponivel(Conexao: TFDConnection; Emitente, Serie, Inicio: Integer): Integer;
procedure InserirTeste(Conexao: TFDConnection; Pedido, Emitente: Integer; const Tipo, Detalhe: string; Codigo: Integer);
procedure ConsultarTestes(Consulta: TFDQuery; Pedido: Integer);
procedure AbrirPessoaFiscal(Q: TFDQuery; ID: Integer; const Tipo: string);
procedure AbrirItensFiscais(Q: TFDQuery; Pedido: Integer; const UF: string);

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

function Consultar(Conexao: TFDConnection; const SQL: string; const Valores: array of Integer): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := Conexao;
    Result.SQL.Text := SQL;
    for var I := 0 to High(Valores) do
      Result.Params[I].AsInteger := Valores[I];
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

procedure RegistrarNota(C: TFDConnection; const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
var
  Q: TFDQuery;
begin
  if C.InTransaction then raise Exception.Create('Finalize a operação em andamento.');
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := C;
    C.StartTransaction;
    try
      if Nota.ExigePedidoConfirmado(Estado) then
      begin
        Q.SQL.Text := 'select ID from PEDIDOS_VENDA where SITUACAO=''CONFIRMADO'' and ID=:pedido with lock';
        Q.ParamByName('pedido').AsInteger := Nota.Pedido;
        Q.Open;
        if Q.IsEmpty then raise Exception.Create('Pedido não confirmado.');
        Q.Close;
      end;
      if Nota.Estado='' then
        Q.SQL.Text := 'insert into NFE_HOMOLOGACAO (PEDIDO_ID,EMITENTE_ID,SERIE,NUMERO,CHAVE,SITUACAO,XML_NFE,CSTAT,MOTIVO,PROTOCOLO) '+
          'values (:p,:e,:s,:n,:ch,:st,:xml,:cod,:msg,:prot)'
      else
      begin
        Q.SQL.Text := 'update NFE_HOMOLOGACAO set CHAVE=:ch,SITUACAO=:st,XML_NFE=:xml,CSTAT=:cod,MOTIVO=:msg,PROTOCOLO=:prot '+
          'where PEDIDO_ID=:p and EMITENTE_ID=:e and SERIE=:s and NUMERO=:n and SITUACAO=:anterior and CHAVE=:antch';
        Q.ParamByName('anterior').AsString := Nota.Estado;
        Q.ParamByName('antch').AsString := Nota.Chave;
      end;
      Q.ParamByName('p').AsInteger := Nota.Pedido;
      Q.ParamByName('e').AsInteger := Nota.Emitente;
      Q.ParamByName('s').AsInteger := Nota.Serie;
      Q.ParamByName('n').AsInteger := Nota.Numero;
      Q.ParamByName('ch').AsString := Chave;
      Q.ParamByName('st').AsString := Estado;
      Q.ParamByName('xml').DataType := ftWideMemo;
      Q.ParamByName('xml').Value := XML;
      Q.ParamByName('cod').AsInteger := Codigo;
      Q.ParamByName('msg').AsString := Copy(Motivo,1,500);
      Q.ParamByName('prot').AsString := Protocolo;
      Q.ExecSQL;
      if Q.RowsAffected<>1 then raise Exception.Create('A nota mudou. Atualize a consulta.');
      Q.SQL.Text := 'insert into NFE_HISTORICO (PEDIDO_ID,CHAVE,SITUACAO,CSTAT,MOTIVO,PROTOCOLO,RESPOSTA) '+
        'select PEDIDO_ID,CHAVE,SITUACAO,CSTAT,MOTIVO,PROTOCOLO,:resp from NFE_HOMOLOGACAO where PEDIDO_ID=:pedido';
      Q.ParamByName('resp').DataType := ftWideMemo;
      Q.ParamByName('resp').Value := Resposta;
      Q.ParamByName('pedido').AsInteger := Nota.Pedido;
      Q.ExecSQL;
      C.Commit;
    except
      C.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
end;

function EmitentesAtivos(Conexao: TFDConnection): TFDQuery;
begin
  Result := Consultar(Conexao, 'select ID,NOME_RAZAO,CPF_CNPJ from PESSOAS where TIPO=''E'' and ATIVO=''S'' order by 2', []);
end;

procedure ListarNotas(Lista: TFDQuery);
begin
  Lista.Open('select v.ID,v.EMISSAO,v.CLIENTE,v.TOTAL,n.NUMERO,coalesce(n.SITUACAO,''SEM NOTA'') ESTADO '+
    'from VW_PEDIDOS_VENDA v join PEDIDOS_VENDA p on p.ID=v.ID '+
    'left join NFE_HOMOLOGACAO n on n.PEDIDO_ID=v.ID '+
    'where p.SITUACAO=''CONFIRMADO'' or n.PEDIDO_ID is not null order by v.ID desc');
end;

function PedidoFiscal(Conexao: TFDConnection; Pedido: Integer): TFDQuery;
begin
  Result := Consultar(Conexao, 'select v.CLIENTE_ID,v.TOTAL,p.SITUACAO COMERCIAL,p.OBSERVACAO,n.* from VW_PEDIDOS_VENDA v '+
    'join PEDIDOS_VENDA p on p.ID=v.ID left join NFE_HOMOLOGACAO n on n.PEDIDO_ID=v.ID where v.ID=:pedido', [Pedido]);
end;

procedure HistoricoNota(Q: TFDQuery; Pedido: Integer);
begin
  Q.SQL.Text := 'select first 10 MOMENTO,SITUACAO,CSTAT,MOTIVO from NFE_HISTORICO where PEDIDO_ID=:pedido order by ID desc';
  Q.ParamByName('pedido').AsInteger := Pedido;
  Q.Open;
end;

function DocumentosNota(Conexao: TFDConnection; Cliente, Emitente: Integer): TFDQuery;
begin
  Result := Consultar(Conexao, 'select m.UF,p.CPF_CNPJ,c.CPF_CNPJ DOC_CLIENTE from PESSOAS p '+
    'join PESSOAS c on c.ID=:cliente join ENDERECOS e on e.ID_PESSOA=p.ID and e.PRINCIPAL=1 '+
    'join MUNICIPIOS m on m.ID=e.ID_MUNICIPIO where p.ID=:emitente', [Cliente, Emitente]);
end;

function NumeroDisponivel(Conexao: TFDConnection; Emitente, Serie, Inicio: Integer): Integer;
var
  Q: TFDQuery;
begin
  Q := Consultar(Conexao, 'select coalesce(max(NUMERO),0)+1 from NFE_HOMOLOGACAO where EMITENTE_ID=:emitente and SERIE=:serie', [Emitente, Serie]);
  try
    Result := TNotaFiscal.ProximoNumero(Q.Fields[0].AsInteger, Inicio);
  finally
    Q.Free;
  end;
end;

procedure InserirTeste(Conexao: TFDConnection; Pedido, Emitente: Integer; const Tipo, Detalhe: string; Codigo: Integer);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Conexao;
    Q.SQL.Text := 'insert into FISCAL_TESTES (PEDIDO_ID,EMITENTE_ID,TIPO,CODIGO,DETALHE) '+
      'values (:pedido,:empresa,:tipo,:codigo,:detalhe)';
    Q.ParamByName('pedido').AsInteger := Pedido;
    Q.ParamByName('empresa').AsInteger := Emitente;
    Q.ParamByName('tipo').AsString := Tipo;
    Q.ParamByName('codigo').DataType := ftInteger;
    if Codigo=0 then Q.ParamByName('codigo').Clear
    else Q.ParamByName('codigo').AsInteger := Codigo;
    Q.ParamByName('detalhe').AsString := Copy(Detalhe,1,1500);
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure ConsultarTestes(Consulta: TFDQuery; Pedido: Integer);
begin
  Consulta.SQL.Text :=
    'select t.id,t.momento,t.tipo,t.codigo,t.detalhe,p.nome_razao, '+
    'case t.tipo when ''SIMULACAO'' then ''Simulação de rejeição'' when ''PDF_DEMO'' then ''DANFE de demonstração'' else ''Validação XSD'' end operacao, '+
    'case t.tipo when ''SIMULACAO'' then ''Rejeição simulada'' when ''PDF_DEMO'' then ''PDF gerado'' when ''XSD_OK'' then ''Compatível'' when ''XSD_INVALIDO'' then ''Inválida'' else ''Não concluída'' end resultado '+
    'from fiscal_testes t join pessoas p on p.id=t.emitente_id '+
    'where t.pedido_id=:pedido order by t.momento desc,t.id desc ';
  Consulta.ParamByName('pedido').AsInteger := Pedido;
  Consulta.Open;
end;

procedure AbrirPessoaFiscal(Q: TFDQuery; ID: Integer; const Tipo: string);
begin
    Q.Close;
    Q.SQL.Text := 'select p.NOME_RAZAO,p.CPF_CNPJ,p.IE,e.CEP,e.LOGRADOURO,'+
      'e.NUMERO,e.COMPLEMENTO,e.BAIRRO,m.UF,m.NOME,m.COD_IBGE from PESSOAS p '+
      'join ENDERECOS e on e.ID_PESSOA=p.ID and e.PRINCIPAL=1 '+
      'join MUNICIPIOS m on m.ID=e.ID_MUNICIPIO where p.ID=:id and p.TIPO=:tipo and p.ATIVO=''S''';
    Q.ParamByName('id').AsInteger := ID;
    Q.ParamByName('tipo').AsString := Tipo;
    Q.Open;
end;

procedure AbrirItensFiscais(Q: TFDQuery; Pedido: Integer; const UF: string);
begin
    Q.SQL.Text := 'select i.*,a.CODIGO,a.DESCRICAO,a.GTIN,a.NCM,a.CEST,a.ORIGEM,a.ATIVO,'+
      'u.SIGLA,r.CFOP,r.CST,r.ALIQUOTA from PEDIDOS_VENDA_ITENS i '+
      'join PRODUTOS a on a.ID=i.PRODUTO_ID join UNIDADES u on u.ID=a.UNIDADE_ID '+
      'left join VW_PRODUTO_TRIBUTACAO r on r.PRODUTO_ID=a.ID and r.REGIME=''NORMAL'' '+
      'and r.OPERACAO=''VENDA'' and r.UF_ORIGEM=:uf and r.UF_DESTINO=r.UF_ORIGEM '+
      'and r.INICIO<=current_date and (r.FIM is null or r.FIM>=current_date) '+
      'where i.PEDIDO_ID=:id order by i.SEQUENCIA';
    Q.ParamByName('uf').AsString := UF;
    Q.ParamByName('id').AsInteger := Pedido;
    Q.Open;
end;

end.
