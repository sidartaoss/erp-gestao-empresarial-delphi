unit uLancamentoFinanceiroService;

interface

uses uContratosFinanceiros, uLancamentoFinanceiro, uParcela;

type
  TServicoManual = class
  private
    FRepo: IRepositorioManual;
  public
    constructor Create(const Repo: IRepositorioManual);
    function Pessoas(const Operacao: string): TPessoasManuais;
    function Revisar(const Dados: TLancamentoManual): TParcelas;
    function Salvar(const Dados: TLancamentoManual): Integer;
    procedure Cancelar(const Dados: TLancamentoManual; const Motivo: string);
  end;

implementation

uses System.SysUtils, uParcelamentoService;

constructor TServicoManual.Create(const Repo: IRepositorioManual);
begin
  inherited Create;
  if Repo=nil then raise EArgumentNilException.Create('Repositorio');
  FRepo := Repo;
end;

function TServicoManual.Pessoas(const Operacao: string): TPessoasManuais;
begin
  if (Operacao<>'P') and (Operacao<>'R') then
    raise EArgumentException.Create('Selecione a operação.');
  Result := FRepo.Pessoas(Operacao);
end;

procedure ValidarOrigem(const D: TLancamentoManual);
begin
  if D.Bloqueado or (D.Plano.Pedido<>0) or (D.ID<0) or (D.Revisao<0) then
    raise EArgumentException.Create('Selecione um grupo manual em aberto sem baixas ativas.');
end;

function TServicoManual.Revisar(const Dados: TLancamentoManual): TParcelas;
begin
  ValidarOrigem(Dados);
  with Dados do
  begin
    if (Operacao<>'P') and (Operacao<>'R') then raise EArgumentException.Create('Operação inválida.');
    if Pessoa<=0 then raise EArgumentException.Create('Selecione uma pessoa ativa.');
    if (Trim(Documento)='') or (Length(Numero(1))>20) then
      raise EArgumentException.Create('Documento obrigatório com até 20 caracteres ou 16 se parcelado.');
    if (Trim(Descricao)='') or (Length(Trim(Descricao))>120) then
      raise EArgumentException.Create('Informe a descrição com até 120 caracteres.');
    if Length(Observacao)>250 then raise EArgumentException.Create('Use até 250 caracteres nas observações.');
    Result := CalcularParcelas(Plano);
  end;
end;

function TServicoManual.Salvar(const Dados: TLancamentoManual): Integer;
begin
  Revisar(Dados);
  if Dados.ID=0 then Result := FRepo.Persistir(Dados,'N','')
  else Result := FRepo.Persistir(Dados,'E','');
end;

procedure TServicoManual.Cancelar(const Dados: TLancamentoManual; const Motivo: string);
begin
  ValidarOrigem(Dados);
  if Dados.ID=0 then raise EArgumentException.Create('Selecione o título.');
  if (Trim(Motivo)='') or (Length(Trim(Motivo))>250) then
    raise EArgumentException.Create('Justifique o cancelamento em até 250 caracteres.');
  FRepo.Persistir(Dados,'C',Trim(Motivo));
end;

end.
