unit uLancamentoFinanceiro;

interface

uses uParcela;

type
  TLancamentoManual = record
    ID, Pessoa: Integer;
    Revisao: Int64;
    Operacao, Documento, Descricao, Observacao: string;
    Plano: TPlanoVenda;
    Bloqueado: Boolean;
    function Numero(Indice: Integer): string;
  end;

  TTotalOperacao = record
    Parcelas: Integer;
    Original, Pago, Saldo: Currency;
  end;

  TTotaisConsulta = record
    Receber, Pagar: TTotalOperacao;
    procedure Incluir(const Tipo, Status: string; Original, Pago, Saldo: Currency);
  end;

  TPessoaManual = record
    ID: Integer;
    Nome: string;
  end;
  TPessoasManuais = TArray<TPessoaManual>;

function ExcluirCancelados(Situacao: Integer; Ocultar: Boolean): Boolean;
function DocumentoVisual(const Numero: string): string;

implementation

uses System.SysUtils;

function DocumentoVisual(const Numero: string): string;
begin
  case Length(Numero) of
    11: Result := Copy(Numero,1,3)+'.'+Copy(Numero,4,3)+'.'+Copy(Numero,7,3)+'-'+Copy(Numero,10,2);
    14: Result := Copy(Numero,1,2)+'.'+Copy(Numero,3,3)+'.'+Copy(Numero,6,3)+'/'+Copy(Numero,9,4)+'-'+Copy(Numero,13,2);
    else Result := Numero;
  end;
end;

function ExcluirCancelados(Situacao: Integer; Ocultar: Boolean): Boolean;
begin
  Result := Ocultar and (Situacao<>6);
end;

procedure TTotaisConsulta.Incluir(const Tipo, Status: string; Original, Pago, Saldo: Currency);
  procedure Somar(var T: TTotalOperacao);
  begin
    Inc(T.Parcelas);
    T.Original := T.Original+Original;
    T.Pago := T.Pago+Pago;
    T.Saldo := T.Saldo+Saldo;
  end;
begin
  if Trim(Status)='CANCELADO' then Exit;
  if Trim(Tipo)='R' then Somar(Receber)
  else if Trim(Tipo)='P' then Somar(Pagar);
end;

function TLancamentoManual.Numero(Indice: Integer): string;
begin
  Result := Trim(Documento);
  if Plano.Quantidade>1 then Result := Result+Format('-%.3d',[Indice]);
end;

end.
