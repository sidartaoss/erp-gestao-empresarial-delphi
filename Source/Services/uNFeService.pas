unit uNFeService;

interface

uses uContratosGravacao, uNotaFiscal, System.SysUtils;

type
  TAcoesNFe = record
    Previa, Gerar, Enviar, Consultar, Exportar, Danfe, Cancelar: Boolean;
  end;

function AcoesNFe(const Estado: string; Pode, TemXML: Boolean): TAcoesNFe;
function PodeAssinarNFe(Pronto, Demo: Boolean; const UFConfig, UFEmitente: string): Boolean;
function JustificativaValida(const Texto: string): Boolean;
function EstadoCancelamento(Codigo: Integer): string;
function RetornoAutorizado(Codigo: Integer; const Protocolo, XML: string): Boolean;
function EstadoRetorno(const Atual: string; Codigo: Integer; const Texto, Protocolo, XML: string; Envio: Boolean): string;

type
  INFeService = interface
    procedure RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
  end;

  TNFeService = class(TInterfacedObject, INFeService)
  private
    FRepositorio: IFiscalRepository;
  public
    constructor Create(const Repositorio: IFiscalRepository);
    procedure RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
  end;

function OrientacaoCentral(Codigo: Integer): string;
function PodeSimularCancelamento(const Estado, Origem, Texto: string): Boolean;

implementation

function AcoesNFe(const Estado: string; Pode, TemXML: Boolean): TAcoesNFe;
begin
  Result.Previa := Pode and ((Estado = '') or (Estado = 'REJEITADA'));
  Result.Gerar := Result.Previa or (Pode and (Estado = 'VALIDADA'));
  Result.Enviar := Pode and (Estado = 'VALIDADA');
  Result.Consultar := Pode and ((Estado = 'PENDENTE') or (Estado = 'AUTORIZADA') or (Estado = 'CANCELANDO'));
  Result.Exportar := TemXML;
  Result.Danfe := Estado = 'AUTORIZADA';
  Result.Cancelar := Pode and Result.Danfe;
end;

function PodeAssinarNFe(Pronto, Demo: Boolean; const UFConfig, UFEmitente: string): Boolean;
begin
  Result := Pronto and not Demo and (Length(UFEmitente) = 2) and (UFConfig = UFEmitente);
end;

function JustificativaValida(const Texto: string): Boolean;
var
  N: Integer;
begin
  N := Length(Trim(Texto));
  Result := (N >= 15) and (N <= 255);
end;

function EstadoCancelamento(Codigo: Integer): string;
begin
  if (Codigo = 135) or (Codigo = 155) then Result := 'CANCELADA'
  else Result := 'CANCELANDO';
end;

function RetornoAutorizado(Codigo: Integer; const Protocolo, XML: string): Boolean;
begin
  Result := ((Codigo = 100) or (Codigo = 150)) and (Trim(Protocolo) <> '') and
    (Pos('nfeProc', XML) > 0);
end;

function EstadoRetorno(const Atual: string; Codigo: Integer; const Texto, Protocolo, XML: string; Envio: Boolean): string;
begin
  Result := Atual;
  case Codigo of
    100, 150:
      if RetornoAutorizado(Codigo, Protocolo, XML) then
        Result := 'AUTORIZADA';
    101, 151: Result := 'CANCELADA';
    // Retornos que precisam de conciliação preservam o estado anterior.
    204, 539, 205, 206, 217, 218, 301, 302, 303: Exit;
  else
    if Envio and (Codigo >= 200) and (Codigo < 1000) and
      (Pos('REJEI', UpperCase(Texto)) > 0) then Result := 'REJEITADA';
  end;
end;

constructor TNFeService.Create(const Repositorio: IFiscalRepository);
begin
  inherited Create;
  if Repositorio = nil then raise EArgumentNilException.Create('Repositorio');
  FRepositorio := Repositorio;
end;

procedure TNFeService.RegistrarNota(const Nota: TNotaFiscal; const Estado: string; Codigo: Integer; const Motivo, Resposta, XML, Chave, Protocolo: string);
begin
  if (Nota.Pedido <= 0) or (Nota.Emitente <= 0) or (Trim(Estado) = '') then
    raise EArgumentException.Create('Confira pedido, emitente e situação da nota.');
  if (Estado = 'AUTORIZADA') and ((Trim(Protocolo) = '') or (Trim(XML) = '')) then
    raise EArgumentException.Create('Autorização exige protocolo e XML.');
  FRepositorio.RegistrarNota(Nota, Estado, Codigo, Motivo, Resposta, XML, Chave, Protocolo);
end;

function OrientacaoCentral(Codigo: Integer): string;
begin
  case Codigo of
    203: Result := 'Confira a habilitação do emitente na UF e no ambiente selecionados.';
    204: Result := 'Consulte a chave e o protocolo antes de reenviar.';
    539: Result := 'Compare CNPJ, série, número e chave com a nota já registrada.';
    217: Result := 'Confira a chave e o ambiente da consulta.';
    218: Result := 'Confira o protocolo de cancelamento antes de prosseguir.';
  else
    Result := 'Revise o motivo e o histórico da nota antes de uma nova operação.';
  end;
end;

function PodeSimularCancelamento(const Estado, Origem, Texto: string): Boolean;
begin
  Result := (Estado = 'DEMO') and (Origem = 'LOCAL') and JustificativaValida(Texto);
end;

end.
