unit uLancamentoFinanceiroRepository;

interface

uses FireDAC.Comp.Client, uContratosFinanceiros, uLancamentoFinanceiro;

type
  TRepositorioManual = class(TInterfacedObject, IRepositorioManual)
  private
    FDB: TFDConnection;
  public
    constructor Create(DB: TFDConnection);
    function Pessoas(const Operacao: string): TPessoasManuais;
    function Persistir(const Dados: TLancamentoManual; const Acao, Motivo: string): Integer;
  end;

implementation

uses System.SysUtils, Data.DB, FireDAC.Stan.Param;

constructor TRepositorioManual.Create(DB: TFDConnection);
begin
  inherited Create;
  FDB := DB;
end;

function TRepositorioManual.Pessoas(const Operacao: string): TPessoasManuais;
var
  Q: TFDQuery;
  N: Integer;
  Tipo: string;
begin
  Result := nil;
  if Operacao='P' then Tipo := 'F' else Tipo := 'C';
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FDB;
    Q.Open('select id,nome_razao,cpf_cnpj from pessoas where ativo=''S'' and tipo=:t order by nome_razao,id',[Tipo]);
    while not Q.Eof do
    begin
      N := Length(Result);
      SetLength(Result,N+1);
      Result[N].ID := Q.Fields[0].AsInteger;
      Result[N].Nome := Q.Fields[1].AsString+'  •  '+DocumentoVisual(Trim(Q.Fields[2].AsString));
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

function TRepositorioManual.Persistir(const Dados: TLancamentoManual; const Acao, Motivo: string): Integer;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FDB;
    Q.SQL.Text := 'select resultado from SALVAR_MANUAL(:a,:id,:rev,:p,:op,:doc,:ds,:obs,:em,:vc,:vl,:qt,:di,:mt)';
    with Dados do
    begin
      Q.Params[0].AsString := Acao;
      Q.Params[1].AsInteger := ID;
      Q.Params[2].AsLargeInt := Revisao;
      Q.Params[3].AsInteger := Pessoa;
      Q.Params[4].AsString := Operacao;
      Q.Params[5].AsString := Trim(Documento);
      Q.Params[6].AsString := Trim(Descricao);
      Q.Params[7].AsString := Observacao;
      Q.Params[8].AsDate := Trunc(Plano.Emissao);
      Q.Params[9].AsDate := Trunc(Plano.Primeiro);
      Q.Params[10].AsCurrency := Plano.Total;
      Q.Params[11].AsInteger := Plano.Quantidade;
      Q.Params[12].AsInteger := Plano.Intervalo;
      Q.Params[13].AsString := Motivo;
    end;
    FDB.StartTransaction;
    try
      Q.Open;
      Result := Q.Fields[0].AsInteger;
      Q.Close;
      FDB.Commit;
    except
      if FDB.InTransaction then FDB.Rollback;
      raise;
    end;
  finally
    Q.Free;
  end;
end;

end.
