unit uEstornoFinanceiroService;

interface

uses uMovimentoFinanceiro;

type
  IEstornoFinanceiroService = interface
    ['{78530EF3-2BEC-4231-8CC6-B81CB42C9D72}']
    procedure Estornar(Titulo, Baixa: Integer; const Status, Motivo: string);
    function Historico(Titulo: Integer): TMovimentos;
  end;

  TEstornoFinanceiroService = class(TInterfacedObject, IEstornoFinanceiroService)
  private
    FRepo: IMovimentoFinanceiroRepository;
  public
    constructor Create(const Repo: IMovimentoFinanceiroRepository);
    procedure Estornar(Titulo, Baixa: Integer; const Status, Motivo: string);
    function Historico(Titulo: Integer): TMovimentos;
  end;

function PodeEstornar(const Status: string; Baixa: Integer): Boolean;

implementation

uses System.SysUtils;

function PodeEstornar(const Status: string; Baixa: Integer): Boolean;
begin
  Result := ((Trim(Status)='BAIXADO') or (Trim(Status)='PARCIAL')) and (Baixa>0);
end;

constructor TEstornoFinanceiroService.Create(const Repo: IMovimentoFinanceiroRepository);
begin
  inherited Create;
  if Repo=nil then raise EArgumentException.Create('Informe o repositório financeiro.');
  FRepo := Repo;
end;

procedure TEstornoFinanceiroService.Estornar(Titulo, Baixa: Integer; const Status, Motivo: string);
var
  Texto: string;
begin
  if (Titulo<=0) or not PodeEstornar(Status,Baixa) then
    raise EArgumentException.Create('Selecione um título baixado.');
  Texto := Trim(Motivo);
  if (Texto='') or (Length(Texto)>250) then
    raise EArgumentException.Create('Informe a justificativa com até 250 caracteres.');
  FRepo.Estornar(Titulo,Baixa,Texto);
end;

function TEstornoFinanceiroService.Historico(Titulo: Integer): TMovimentos;
begin
  if Titulo<=0 then raise EArgumentException.Create('Selecione um título.');
  Result := FRepo.Historico(Titulo);
end;

end.
