unit uFinanceiroRepository;

interface

uses FireDAC.Comp.Client;

function ReposicionarTitulo(Q: TFDQuery; ID: Integer): Boolean;
procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem: Integer = 0; Pedido: Integer = 0);
procedure BaixarTitulo(Conexao: TFDConnection; ID: Integer; ValorJuros, ValorTotal: Currency; Versao: Integer);

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

function ReposicionarTitulo(Q: TFDQuery; ID: Integer): Boolean;
begin
  Result := Q.Active and not Q.IsEmpty and Q.Locate('ID',ID,[]);
end;

procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem, Pedido: Integer);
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
    'L.VERSAO,L.SALDO_PRINCIPAL,L.JUROS_PENDENTES,coalesce(L.DATA_REFERENCIA_JUROS,L.DATA_VENCIMENTO) REFERENCIA,L.VALOR_AMORTIZADO, ' +
    'L.BAIXA_ATIVA BAIXA_ID,coalesce(M.SALDO_ANTERIOR,L.VALOR_ORIGINAL) SALDO_RESTAURADO,M.BAIXA_ANTERIOR,M.VALOR_MOVIMENTO ULTIMO_VALOR,M.VALOR_JUROS ULTIMO_JUROS, ' +
    'P.CPF_CNPJ, L.DATA_EMISSAO, L.DATA_VENCIMENTO, L.DATA_PAGAMENTO, ' +
    'L.VALOR_ORIGINAL, L.VALOR_JUROS, L.VALOR_PAGO, TRIM(L.STATUS) AS STATUS, L.PEDIDO_ID, ' +
    'case when L.PEDIDO_ID is null then ''Manual'' else ''Pedido'' end ORIGEM, ' +
    'cast(L.PARCELA as varchar(3))||''/''||cast(L.PARCELAS as varchar(3)) PARCELAMENTO ' +
    'FROM LANCAMENTOS_FINANCEIROS L INNER JOIN PESSOAS P ON P.ID = L.ID_PESSOA LEFT JOIN MOVIMENTOS_FINANCEIROS M ON M.ID=L.BAIXA_ATIVA WHERE 1=1';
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
