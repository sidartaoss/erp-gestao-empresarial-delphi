unit PedidoService;
interface
function ValidarConsulta(const Id, Remetente: string; out Pedido: Integer; out Usuario: Int64): Boolean;
implementation
uses System.SysUtils;
function ValidarConsulta(const Id, Remetente: string; out Pedido: Integer; out Usuario: Int64): Boolean;
begin
  Result := TryStrToInt(Id, Pedido) and (Pedido > 0) and (IntToStr(Pedido) = Id)
    and TryStrToInt64(Remetente, Usuario) and (Usuario > 0)
    and (IntToStr(Usuario) = Remetente);
end;
end.
