unit uMovimentoFinanceiro;

interface

type
  TMovimentoFinanceiro = record
    ID, Origem: Integer;
    DataHora, Pagamento: TDateTime;
    Tipo, Motivo, Detalhes: string;
    Principal, Juros, Valor, Amortizado, Antes, Depois, Pendente: Currency;
    TemSaldo: Boolean;
  end;
  TMovimentos = TArray<TMovimentoFinanceiro>;

  IMovimentoFinanceiroRepository = interface
    ['{C93BE4B4-0341-46BB-B682-9E456F337CEC}']
    procedure Estornar(Titulo, Baixa: Integer; const Motivo: string);
    function Historico(Titulo: Integer): TMovimentos;
  end;

implementation

end.
