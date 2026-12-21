unit uEnderecos;

interface

uses System.SysUtils, System.Generics.Collections;

type
  TEndereco = class
    ID: Integer;
    Finalidade, CEP, Rua, Numero, Complemento, Bairro, Municipio, UF, IBGE: string;
    function Descricao: string;
  end;

  TEnderecos = class(TObjectList<TEndereco>)
  private
    FRemovidos: TArray<Integer>;
  public
    procedure Remover(Indice: Integer);
    procedure Reiniciar;
    procedure TornarPrincipal(Indice: Integer);
    property Removidos: TArray<Integer> read FRemovidos;
  end;

const
  Finalidades = 'GFCE';
  Rotulos: array[0..3] of string = ('Geral', 'Fiscal', 'Cobrança', 'Entrega');

implementation

function TEndereco.Descricao: string;
begin
  Result := Rotulos[Pos(Finalidade, Finalidades) - 1] + '   |   ' + Rua;
  if Numero <> '' then Result := Result + ', ' + Numero;
  if Complemento <> '' then Result := Result + ' - ' + Complemento;
  if Bairro <> '' then Result := Result + ' - ' + Bairro;
  if Municipio <> '' then Result := Result + '   |   ' + Municipio;
  if UF <> '' then Result := Result + '/' + UF;
  if CEP <> '' then Result := Result + '   |   ' + CEP;
end;

procedure TEnderecos.Remover(Indice: Integer);
begin
  if Items[Indice].ID <> 0 then
    FRemovidos := FRemovidos + [Items[Indice].ID];
  Delete(Indice);
end;

procedure TEnderecos.Reiniciar;
begin
  Clear;
  FRemovidos := nil;
end;

procedure TEnderecos.TornarPrincipal(Indice: Integer);
begin
  Move(Indice, 0);
end;

end.
