unit uFinanceiroRepository;

interface

uses FireDAC.Comp.Client, uLancamentoFinanceiro;

function ConsolidarTitulos(Q: TFDQuery): TTotaisConsulta;

function ReposicionarTitulo(Q: TFDQuery; ID: Integer): Boolean;
procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem: Integer = 0; Pedido: Integer = 0; const Documento: string = ''; const Pessoa: string = ''; Ocultar: Boolean = False);
procedure BaixarTitulo(Conexao: TFDConnection; ID: Integer; ValorJuros, ValorTotal: Currency; Versao: Integer);

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

function ConsolidarTitulos(Q: TFDQuery): TTotaisConsulta;
var
  Marca: TBookmark;
begin
  Result := Default(TTotaisConsulta);
  if not Q.Active or Q.IsEmpty then Exit;
  Q.DisableControls;
  try
    Marca := Q.GetBookmark;
    try
      Q.First;
      while not Q.Eof do
      begin
        Result.Incluir(Q.FieldByName('TIPO').AsString,Q.FieldByName('STATUS').AsString,
          Q.FieldByName('VALOR_ORIGINAL').AsCurrency,Q.FieldByName('VALOR_PAGO').AsCurrency,
          Q.FieldByName('SALDO_PRINCIPAL').AsCurrency);
        Q.Next;
      end;
    finally
      if Q.BookmarkValid(Marca) then Q.GotoBookmark(Marca);
      Q.FreeBookmark(Marca);
    end;
  finally
    Q.EnableControls;
  end;
end;

function ReposicionarTitulo(Q: TFDQuery; ID: Integer): Boolean;
begin
  Result := Q.Active and not Q.IsEmpty and Q.Locate('ID',ID,[]);
end;

procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem, Pedido: Integer; const Documento, Pessoa: string; Ocultar: Boolean);
const
  Situacoes: array[0..8] of string = (
    '', 'L.STATUS in (''ABERTO'',''PARCIAL'')',
    'L.STATUS in (''ABERTO'',''PARCIAL'') AND L.DATA_VENCIMENTO < :HOJE',
    'L.STATUS in (''ABERTO'',''PARCIAL'') AND L.DATA_VENCIMENTO = :HOJE',
    'L.STATUS in (''ABERTO'',''PARCIAL'') AND L.DATA_VENCIMENTO > :HOJE',
    'L.STATUS = ''BAIXADO''', 'L.STATUS = ''CANCELADO''',
    'L.STATUS = ''PARCIAL''','L.STATUS in (''PARCIAL'',''BAIXADO'')');
var
  Consulta: string;
begin
  Consulta := 'SELECT L.ID, L.TIPO, L.NUMERO_DOCUMENTO, P.NOME_RAZAO AS PESSOA, ' +
    'L.ID_PESSOA,L.GRUPO_MANUAL,L.DOCUMENTO_BASE,L.DESCRICAO,L.OBSERVACAO,L.QTD_MANUAL,L.INTERVALO_MANUAL, '+
    'G.REVISAO,G.TOTAL_GRUPO,G.PRIMEIRO,G.BLOQUEIOS, '+
    'L.VERSAO,L.SALDO_PRINCIPAL,L.JUROS_PENDENTES,coalesce(L.DATA_REFERENCIA_JUROS,L.DATA_VENCIMENTO) REFERENCIA,L.VALOR_AMORTIZADO, ' +
    'L.BAIXA_ATIVA BAIXA_ID,coalesce(M.SALDO_ANTERIOR,L.VALOR_ORIGINAL) SALDO_RESTAURADO,M.BAIXA_ANTERIOR,M.VALOR_MOVIMENTO ULTIMO_VALOR,M.VALOR_JUROS ULTIMO_JUROS, ' +
    'P.CPF_CNPJ, L.DATA_EMISSAO, L.DATA_VENCIMENTO, L.DATA_PAGAMENTO, ' +
    'L.VALOR_ORIGINAL, L.VALOR_JUROS, L.VALOR_PAGO, TRIM(L.STATUS) AS STATUS, L.PEDIDO_ID, ' +
    'case when L.PEDIDO_ID is null then ''Manual'' else ''Pedido'' end ORIGEM, ' +
    'cast(coalesce(L.PARCELA,L.NUM_MANUAL) as varchar(3))||''/''||cast(coalesce(L.PARCELAS,L.QTD_MANUAL) as varchar(3)) PARCELAMENTO ' +
    'FROM LANCAMENTOS_FINANCEIROS L INNER JOIN PESSOAS P ON P.ID = L.ID_PESSOA LEFT JOIN MOVIMENTOS_FINANCEIROS M ON M.ID=L.BAIXA_ATIVA '+
    'left join (select grupo_manual,sum(versao) revisao,sum(valor_original) total_grupo,min(data_vencimento) primeiro, '+
    'count(case when status<>''ABERTO'' or baixa_ativa is not null then 1 end) bloqueios '+
    'from lancamentos_financeiros where grupo_manual is not null group by grupo_manual) G on G.grupo_manual=L.grupo_manual WHERE 1=1';
  if Trim(Documento)<>'' then Consulta := Consulta+' AND L.NUMERO_DOCUMENTO containing :doc';
  if Trim(Pessoa)<>'' then Consulta := Consulta+' AND P.NOME_RAZAO containing :nome';
  if ExcluirCancelados(Situacao,Ocultar) then Consulta := Consulta+' AND L.STATUS<>''CANCELADO''';
  if Origem = 1 then Consulta := Consulta + ' AND L.PEDIDO_ID IS NULL';
  if Origem = 2 then Consulta := Consulta + ' AND L.PEDIDO_ID IS NOT NULL';
  if Pedido > 0 then Consulta := Consulta + ' AND L.PEDIDO_ID = :PEDIDO';
  if Operacao = 1 then Consulta := Consulta + ' AND L.TIPO = ''P''';
  if Operacao = 2 then Consulta := Consulta + ' AND L.TIPO = ''R''';
  if Situacao > 0 then
    Consulta := Consulta + ' AND ' + Situacoes[Situacao];
  if TemInicio then Consulta := Consulta + ' AND L.DATA_VENCIMENTO >= :INICIO';
  if TemFim then Consulta := Consulta + ' AND L.DATA_VENCIMENTO <= :FIM';
  with qryLancamentos do
  begin
    Close;
    SQL.Text := Consulta + ' ORDER BY L.DATA_VENCIMENTO, L.ID';
    if Trim(Documento)<>'' then ParamByName('doc').AsString := Trim(Documento);
    if Trim(Pessoa)<>'' then ParamByName('nome').AsString := Trim(Pessoa);
    if Pedido > 0 then ParamByName('PEDIDO').AsInteger := Pedido;
    if Situacao in [2..4] then ParamByName('HOJE').AsDate := Date;
    if TemInicio then ParamByName('INICIO').AsDate := Trunc(Inicio);
    if TemFim then ParamByName('FIM').AsDate := Trunc(Fim);
    Open;
  end;
end;

procedure BaixarTitulo(Conexao: TFDConnection; ID: Integer; ValorJuros, ValorTotal: Currency; Versao: Integer);
begin
  Conexao.StartTransaction;
  try
    Conexao.ExecSQL('execute procedure BAIXAR_TITULO(:id,:versao,:valor,:juros)',
      [ID,Versao,ValorTotal,ValorJuros]);
    Conexao.Commit;
  except
    if Conexao.InTransaction then Conexao.Rollback;
    raise;
  end;
end;

end.
