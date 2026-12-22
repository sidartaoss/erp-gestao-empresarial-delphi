unit uContratosFinanceiros;

interface

uses uLancamentoFinanceiro;

type
  IRepositorioManual = interface
    function Pessoas(const Operacao: string): TPessoasManuais;
    function Persistir(const Dados: TLancamentoManual; const Acao, Motivo: string): Integer;
  end;

implementation

end.
