unit PedidoRepository;
interface
uses System.JSON;
function ConsultarPedido(const Banco: string; Pedido: Integer; Usuario: Int64): TJSONObject;
implementation
uses System.SysUtils, Data.DB, FireDAC.Comp.Client, FireDAC.Stan.Param,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys.FBDef,
  FireDAC.Stan.Option, FireDAC.DApt, FireDAC.UI.Intf, FireDAC.ConsoleUI.Wait;

function ConsultarPedido(const Banco: string; Pedido: Integer; Usuario: Int64): TJSONObject;
var
  C: TFDConnection;
  Q: TFDQuery;
begin
  Result := nil;
  C := TFDConnection.Create(nil);
  try
    C.LoginPrompt := False;
    C.DriverName := 'FB';
    C.Params.Database := Banco;
    C.Params.UserName := GetEnvironmentVariable('POC3_USER');
    C.Params.Password := GetEnvironmentVariable('POC3_PASSWORD');
    C.TxOptions.ReadOnly := True;
    C.Open;
    Q := TFDQuery.Create(C);
    Q.Connection := C;
    Q.SQL.Text :=
      'select p.ID, p.SITUACAO, p.EMISSAO, v.TOTAL from PEDIDOS_VENDA p ' +
      'join VW_PEDIDOS_VENDA v on v.ID=p.ID ' +
      'join POC3_TELEGRAM t on t.CLIENTE_ID=p.CLIENTE_ID ' +
      'where p.ID=:pedido and t.USUARIO_ID=:usuario and t.ATIVO=1';
    Q.ParamByName('pedido').AsInteger := Pedido;
    Q.ParamByName('usuario').AsLargeInt := Usuario;
    Q.Open;
    if Q.IsEmpty then Exit;
    Result := TJSONObject.Create;
    try
      Result.AddPair('pedido', TJSONNumber.Create(Pedido));
      Result.AddPair('situacao', Q.FieldByName('SITUACAO').AsString.Trim);
      Result.AddPair('emissao', FormatDateTime('yyyy-mm-dd', Q.FieldByName('EMISSAO').AsDateTime));
      Result.AddPair('total', TJSONNumber.Create(CurrToStr(Q.FieldByName('TOTAL').AsCurrency, TFormatSettings.Invariant)));
    except
      Result.Free;
      raise;
    end;
  finally
    C.Free;
  end;
end;
end.
