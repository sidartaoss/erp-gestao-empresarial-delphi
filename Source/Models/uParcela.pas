unit uParcela;

interface

type
  TEstadoRecebiveis = (erNaoGerado, erAberto, erParcial, erRecebido, erCancelado);
  TResumoRecebiveis = record
    Quantidade, Baixados, Cancelados, Parciais: Integer;
    Recebido, Saldo: Currency;
    function Percentual: Double;
    function TemBaixa: Boolean;
  end;

  TParcela = record
    Vencimento: TDateTime;
    Valor: Currency;
  end;
  TParcelas = TArray<TParcela>;

  TPlanoVenda = record
    Pedido, Quantidade, Intervalo: Integer;
    Emissao, Primeiro: TDateTime;
    Total: Currency;
  end;

  IPedidoFinanceiroRepository = interface
    procedure Persistir(const Plano: TPlanoVenda; const Previa: TParcelas);
    function Resumo(Pedido: Integer): TResumoRecebiveis;
  end;

implementation

function TResumoRecebiveis.Percentual: Double;
begin
  if Recebido + Saldo > 0 then Result := 100.0 * (Recebido / (Recebido + Saldo))
  else Result := 0;
end;

function TResumoRecebiveis.TemBaixa: Boolean;
begin
  Result := (Baixados > 0) or (Parciais > 0);
end;

end.
