unit uRegrasComerciais;

interface

function TamanhoGTINValido(const Codigo: string): Boolean;
function VigenciaValida(Inicio, Fim: TDateTime): Boolean;
function LocalidadeValida(const CEP, IBGE, CodigoUF: string): Boolean;
function ItemCompativelNFe(const Ativo, CST, CFOP, Origem: string): Boolean;
function TotalPedidoConfere(Soma, Total: Currency): Boolean;

implementation

uses uDocumentos;

function TamanhoGTINValido(const Codigo: string): Boolean;
begin
  Result := Length(Codigo) in [8, 12, 13, 14];
end;

function VigenciaValida(Inicio, Fim: TDateTime): Boolean;
begin
  Result := Fim >= Inicio;
end;

function LocalidadeValida(const CEP, IBGE, CodigoUF: string): Boolean;
begin
  Result := (Length(CEP) = 8) and SoDigitos(CEP) and
    (Length(IBGE) = 7) and SoDigitos(IBGE) and (Copy(IBGE, 1, 2) = CodigoUF);
end;

function ItemCompativelNFe(const Ativo, CST, CFOP, Origem: string): Boolean;
begin
  Result := (Ativo = '1') and (CST = '00') and (CFOP = '5102') and (Origem = '0');
end;

function TotalPedidoConfere(Soma, Total: Currency): Boolean;
begin
  Result := (Soma > 0) and (Soma = Total);
end;

end.
