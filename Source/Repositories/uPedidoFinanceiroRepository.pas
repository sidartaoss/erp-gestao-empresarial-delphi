unit uPedidoFinanceiroRepository;

interface

uses FireDAC.Comp.Client, uParcela;

type
  TPedidoFinanceiroRepository = class(TInterfacedObject, IPedidoFinanceiroRepository)
  private
    C: TFDConnection;
  public
    constructor Create(Conexao: TFDConnection);
    procedure Persistir(const Plano: TPlanoVenda; const Previa: TParcelas);
    function Resumo(Pedido: Integer): TResumoRecebiveis;
  end;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

constructor TPedidoFinanceiroRepository.Create(Conexao: TFDConnection);
begin
  inherited Create;
  C := Conexao;
end;

function TPedidoFinanceiroRepository.Resumo(Pedido: Integer): TResumoRecebiveis;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := C;
    Q.Open('select count(*),count(case when status=''BAIXADO'' then 1 end),'+
      'count(case when status=''CANCELADO'' then 1 end),'+
      'coalesce(sum(valor_amortizado),0),'+
      'coalesce(sum(saldo_principal),0),count(case when status=''PARCIAL'' then 1 end) '+
      'from lancamentos_financeiros where pedido_id=:p',[Pedido]);
    Result.Quantidade := Q.Fields[0].AsInteger;
    Result.Baixados := Q.Fields[1].AsInteger;
    Result.Cancelados := Q.Fields[2].AsInteger;
    Result.Recebido := Q.Fields[3].AsCurrency;
    Result.Saldo := Q.Fields[4].AsCurrency;
    Result.Parciais := Q.Fields[5].AsInteger;
  finally
    Q.Free;
  end;
end;

procedure TPedidoFinanceiroRepository.Persistir(const Plano: TPlanoVenda; const Previa: TParcelas);
var
  Q: TFDQuery;
  I: Integer;
begin
  if C.InTransaction then raise Exception.Create('Finalize a transação atual antes de gerar.');
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := C;
    C.StartTransaction;
    try
      Q.SQL.Text := 'execute procedure gerar_recebiveis(:p,:total,:q,:v,:dias)';
      Q.ParamByName('p').AsInteger := Plano.Pedido;
      Q.ParamByName('total').AsCurrency := Plano.Total;
      Q.ParamByName('q').AsInteger := Plano.Quantidade;
      Q.ParamByName('v').AsDate := Trunc(Plano.Primeiro);
      Q.ParamByName('dias').AsInteger := Plano.Intervalo;
      Q.ExecSQL;
      Q.Open('select valor_original,data_vencimento,data_emissao from lancamentos_financeiros '+
        'where pedido_id=:id order by parcela',[Plano.Pedido]);
      for I := 0 to High(Previa) do
      begin
        if Q.Eof or (Q.Fields[0].AsCurrency <> Previa[I].Valor) or
           (Q.Fields[1].AsDateTime <> Previa[I].Vencimento) or
           (Q.Fields[2].AsDateTime <> Trunc(Plano.Emissao)) then
          raise Exception.Create('Parcelas divergentes. Atualize o pedido.');
        Q.Next;
      end;
      if not Q.Eof then raise Exception.Create('Quantidade divergente. Atualize o pedido.');
      Q.Close;
      C.Commit;
    except
      if C.InTransaction then C.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
end;

end.
