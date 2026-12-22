unit uFinanceiroRepository;

interface

uses FireDAC.Comp.Client;

procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem: Integer = 0; Pedido: Integer = 0);
procedure BaixarTitulo(Conexao: TFDConnection; ID: Integer; ValorJuros, ValorTotal: Currency);

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

procedure ConsultarTitulos(qryLancamentos: TFDQuery; Operacao, Situacao: Integer; TemInicio, TemFim: Boolean; Inicio, Fim: TDateTime; Origem, Pedido: Integer);
const
  Situacoes: array[0..6] of string = (
    '', 'L.STATUS = ''ABERTO''',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO < :HOJE',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO = :HOJE',
    'L.STATUS = ''ABERTO'' AND L.DATA_VENCIMENTO > :HOJE',
    'L.STATUS = ''BAIXADO''', 'L.STATUS = ''CANCELADO''');
var
  Consulta: string;
begin
  Consulta := 'SELECT L.ID, L.TIPO, L.NUMERO_DOCUMENTO, P.NOME_RAZAO AS PESSOA, ' +
    'case when L.STATUS=''BAIXADO'' then (select max(M.ID) from MOVIMENTOS_FINANCEIROS M ' +
    'where M.LANCAMENTO_ID=L.ID) end BAIXA_ID, ' +
    'P.CPF_CNPJ, L.DATA_EMISSAO, L.DATA_VENCIMENTO, L.DATA_PAGAMENTO, ' +
    'L.VALOR_ORIGINAL, L.VALOR_JUROS, L.VALOR_PAGO, L.STATUS, L.PEDIDO_ID, ' +
    'case when L.PEDIDO_ID is null then ''Manual'' else ''Pedido'' end ORIGEM, ' +
    'cast(L.PARCELA as varchar(3))||''/''||cast(L.PARCELAS as varchar(3)) PARCELAMENTO ' +
    'FROM LANCAMENTOS_FINANCEIROS L INNER JOIN PESSOAS P ON P.ID = L.ID_PESSOA WHERE 1=1';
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

procedure BaixarTitulo(Conexao: TFDConnection; ID: Integer; ValorJuros, ValorTotal: Currency);
var
  qryExec: TFDQuery;
begin
  qryExec := TFDQuery.Create(nil);
  try
    qryExec.Connection := Conexao;
    Conexao.StartTransaction;
    try
      qryExec.SQL.Text :=
        'UPDATE LANCAMENTOS_FINANCEIROS ' +
        'SET DATA_PAGAMENTO = :DATA_PGTO, ' +
        '    VALOR_JUROS = :JUROS, ' +
        '    VALOR_PAGO = :PAGO, ' +
        '    STATUS = ''BAIXADO'' ' +
        'WHERE ID = :ID AND STATUS = ''ABERTO''';

      qryExec.ParamByName('DATA_PGTO').AsDate := Date;
      qryExec.ParamByName('JUROS').AsCurrency := ValorJuros;
      qryExec.ParamByName('PAGO').AsCurrency := ValorTotal;
      qryExec.ParamByName('ID').AsInteger := ID;
      qryExec.ExecSQL;
      if qryExec.RowsAffected <> 1 then
        raise Exception.Create('Título indisponível. Atualize a consulta.');

      Conexao.Commit;
    except
      if Conexao.InTransaction then Conexao.Rollback;
      raise;
    end;
  finally
    qryExec.Free;
  end;
end;

end.
