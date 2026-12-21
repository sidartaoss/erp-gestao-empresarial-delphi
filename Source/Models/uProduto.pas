unit uProduto;

interface

type
  TTipoCatalogo = (tcProduto, tcUnidade, tcGrupo, tcRegra);
  TProduto = record
    Codigo, Descricao, GTIN, NCM, CEST: string;
    Origem, UnidadeID, GrupoID, Ativo: Integer;
    Preco: Currency;
    function GTINPermitido: Boolean;
  end;

  TRegraTributaria = record
    GrupoID: Integer;
    Regime, Operacao, UFOrigem, UFDestino, CFOP, CST, CSOSN: string;
    Inicio, Fim: TDateTime;
    TemFim: Boolean;
    Aliquota: Currency;
    function PeriodoValido: Boolean;
  end;

  TRegistroCatalogo = record
    Tipo: TTipoCatalogo;
    ID, Versao: Integer;
    Produto: TProduto;
    Regra: TRegraTributaria;
    Sigla, Descricao: string;
  end;

implementation

uses uRegrasComerciais, uDocumentos;

function TProduto.GTINPermitido: Boolean;
begin
  Result := (GTIN = '') or (TamanhoGTINValido(GTIN) and SoDigitos(GTIN));
end;

function TRegraTributaria.PeriodoValido: Boolean;
begin
  Result := not TemFim or VigenciaValida(Inicio, Fim);
end;

end.
