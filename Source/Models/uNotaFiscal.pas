unit uNotaFiscal;

interface

type
  TNotaFiscal = record
    Pedido, Emitente, Serie, Numero: Integer;
    Estado, Chave: string;
    function ExigePedidoConfirmado(const NovoEstado: string): Boolean;
    class function SerieValida(Valor: Integer): Boolean; static;
    class function ProximoNumero(Sugerido, Inicial: Integer): Integer; static;
  end;

implementation

function TNotaFiscal.ExigePedidoConfirmado(const NovoEstado: string): Boolean;
begin
  Result := (NovoEstado = 'VALIDADA') or
    ((NovoEstado = 'PENDENTE') and (Estado = 'VALIDADA'));
end;

class function TNotaFiscal.SerieValida(Valor: Integer): Boolean;
begin
  Result := (Valor >= 1) and (Valor <= 889);
end;

class function TNotaFiscal.ProximoNumero(Sugerido, Inicial: Integer): Integer;
begin
  Result := Sugerido;
  if Result < Inicial then Result := Inicial;
end;

end.
