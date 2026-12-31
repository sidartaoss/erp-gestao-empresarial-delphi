program Pedidos;
{$APPTYPE CONSOLE}
uses System.SysUtils, System.JSON, Horse, FireDAC.Comp.Client,
  FireDAC.Phys.FB, PedidoService, PedidoRepository;

var
  Driver: TFDPhysFBDriverLink;
  Token, Database: string;

function Required(const Name: string): string;
begin
  Result := GetEnvironmentVariable(Name);
  if Result.Trim = '' then raise Exception.Create('Configurar ' + Name);
end;

procedure Status(Req: THorseRequest; Res: THorseResponse);
var
  Item: TJSONObject;
  Pedido: Integer;
  Usuario: Int64;
begin
  Res.ContentType('application/json');
  if Req.Headers['Authorization'] <> 'Bearer ' + Token then
  begin
    Res.Status(401).Send('{"erro":"nao_autorizado"}');
    Exit;
  end;
  if not ValidarConsulta(Req.Params['id'], Req.Headers['X-Telegram-User-Id'], Pedido, Usuario) then
  begin
    Res.Status(400).Send('{"erro":"consulta_invalida"}');
    Exit;
  end;
  try
    Item := ConsultarPedido(Database, Pedido, Usuario);
    try
      if Item = nil then
        Res.Status(404).Send('{"erro":"indisponivel"}')
      else
        Res.Send(Item.ToJSON);
    finally
      Item.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, E.ClassName);
      Res.Status(503).Send('{"erro":"servico_indisponivel"}');
    end;
  end;
end;

begin
  Token := Required('POC3_TOKEN');
  if Length(Token) < 32 then raise Exception.Create('Token curto');
  Database := Required('POC3_DB');
  Driver := TFDPhysFBDriverLink.Create(nil);
  try
    Driver.VendorLib := Required('POC3_FBCLIENT');
    FDManager.Active := True;
    THorse.Get('/api/v1/pedidos/:id/status', Status);
    THorse.Listen(18303, '127.0.0.1');
    while THorse.IsRunning do Sleep(500);
  finally
    Driver.Free;
  end;
end.
