unit uMovimentoFinanceiroRepository;

interface

uses FireDAC.Comp.Client, uMovimentoFinanceiro;

type
  TMovimentoFinanceiroRepository = class(TInterfacedObject, IMovimentoFinanceiroRepository)
  private
    FDB: TFDConnection;
  public
    constructor Create(DB: TFDConnection);
    procedure Estornar(Titulo, Baixa: Integer; const Motivo: string);
    function Historico(Titulo: Integer): TMovimentos;
  end;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

constructor TMovimentoFinanceiroRepository.Create(DB: TFDConnection);
begin
  inherited Create;
  if DB=nil then raise EArgumentException.Create('Conexão ausente.');
  FDB := DB;
end;

procedure TMovimentoFinanceiroRepository.Estornar(Titulo, Baixa: Integer; const Motivo: string);
begin
  FDB.StartTransaction;
  try
    FDB.ExecSQL('execute procedure ESTORNAR_BAIXA(:titulo,:baixa,:motivo)',[Titulo,Baixa,Motivo]);
    FDB.Commit;
  except
    if FDB.InTransaction then FDB.Rollback;
    raise;
  end;
end;

function TMovimentoFinanceiroRepository.Historico(Titulo: Integer): TMovimentos;
var
  Q: TFDQuery;
  M: TMovimentoFinanceiro;
  N: Integer;
begin
  Result := nil;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FDB;
    Q.Open('select * from MOVIMENTOS_FINANCEIROS where LANCAMENTO_ID=:id order by ID desc',[Titulo]);
    while not Q.Eof do
    begin
      M.ID := Q.FieldByName('ID').AsInteger;
      M.Origem := Q.FieldByName('MOVIMENTO_ORIGEM_ID').AsInteger;
      M.DataHora := Q.FieldByName('DATA_HORA').AsDateTime;
      M.Pagamento := Q.FieldByName('DATA_PAGAMENTO').AsDateTime;
      M.Tipo := Q.FieldByName('TIPO_MOVIMENTO').AsString;
      M.Detalhes := Q.FieldByName('DETALHES_MANUAIS').AsString;
      M.Motivo := Q.FieldByName('JUSTIFICATIVA').AsString;
      M.Principal := Q.FieldByName('VALOR_ORIGINAL').AsCurrency;
      M.Juros := Q.FieldByName('VALOR_JUROS').AsCurrency;
      M.Valor := Q.FieldByName('VALOR_MOVIMENTO').AsCurrency;
      M.TemSaldo := not Q.FieldByName('SALDO_POSTERIOR').IsNull;
      M.Antes := Q.FieldByName('SALDO_ANTERIOR').AsCurrency;
      M.Depois := Q.FieldByName('SALDO_POSTERIOR').AsCurrency;
      M.Amortizado := Q.FieldByName('VALOR_AMORTIZADO').AsCurrency;
      M.Pendente := Q.FieldByName('JUROS_POSTERIORES').AsCurrency;
      N := Length(Result);
      SetLength(Result,N+1);
      Result[N] := M;
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

end.
