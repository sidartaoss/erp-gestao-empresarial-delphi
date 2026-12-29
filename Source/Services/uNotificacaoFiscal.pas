unit uNotificacaoFiscal;

interface

uses System.Classes, FireDAC.Comp.Client;

function IniciarNotificacoes(C: TFDConnection): TThread;

implementation

uses System.SysUtils, System.Net.HttpClient, System.Net.URLClient, System.JSON,
  Data.DB, System.Variants, uConfiguracao;

procedure Entregar(C: TFDConnection; HTTP: THTTPClient; const Chave: string);
var
  Q: TFDQuery;
  Id, Corpo, Erro: string;
  Stream: TStringStream;
  R: IHTTPResponse;
  J: TJSONValue;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := C;
    Q.Open('select first 1 evento_id,payload_json from integracao_eventos '+
      'where status=''PENDENTE'' and proxima_tentativa<=current_timestamp order by id');
    if Q.IsEmpty then Exit;
    Id := Q.Fields[0].AsString;
    Corpo := Q.Fields[1].AsString;
  finally
    Q.Free;
  end;
  // Sem cursor ou transacao aberta durante o POST.
  Erro := 'Resposta invalida';
  Stream := TStringStream.Create(Corpo,TEncoding.UTF8);
  try
    try
      R := HTTP.Post('http://127.0.0.1:5678/webhook/poc2-fiscal',Stream,nil,
        [TNameValuePair.Create('Content-Type','application/json'),
         TNameValuePair.Create('X-PoC2-Key',Chave)]);
      if R.StatusCode=200 then
      begin
        J := TJSONObject.ParseJSONValue(R.ContentAsString(TEncoding.UTF8));
        try
          if (J is TJSONObject) and (J.GetValue<string>('eventoId','')=Id) then Erro := '';
        finally
          J.Free;
        end;
      end
      else Erro := 'HTTP '+IntToStr(R.StatusCode);
    except
      on E: Exception do Erro := Copy(E.ClassName,1,100);
    end;
  finally
    Stream.Free;
  end;
  C.ExecSQL('execute procedure POC2_RESULTADO(?,?)',[Id,Erro]);
end;

function IniciarNotificacoes(C: TFDConnection): TThread;
var
  Params: string;
  Chave: string;
begin
  Result := nil;
  if not ModoDemo then Exit;
  Chave := GetEnvironmentVariable('ERP_POC2_KEY');
  if Length(Chave)<>64 then Exit;
  if VarToStr(C.ExecSQLScalar('select count(*) from rdb$relations where rdb$relation_name=''INTEGRACAO_EVENTOS'''))<>'1' then Exit;
  Params := C.Params.Text;
  Result := TThread.CreateAnonymousThread(
    procedure
    var
      Banco: TFDConnection;
      Cliente: THTTPClient;
      I: Integer;
    begin
      Banco := TFDConnection.Create(nil);
      try
        Banco.LoginPrompt := False;
        Banco.Params.Text := Params;
        Cliente := THTTPClient.Create;
        try
          Cliente.HandleRedirects := False;
          Cliente.ConnectionTimeout := 2000;
          Cliente.ResponseTimeout := 4000;
          while not TThread.CheckTerminated do
          begin
            try
              Banco.Open;
              Entregar(Banco,Cliente,Chave);
            except
              on E: Exception do Banco.Close;
            end;
            for I := 1 to 20 do
            begin
              if TThread.CheckTerminated then Exit;
              TThread.Sleep(100);
            end;
          end;
        finally
          Cliente.Free;
        end;
      finally
        Banco.Free;
      end;
    end);
  Result.FreeOnTerminate := False;
  Result.Start;
end;

end.
