# Arquitetura do ERP · v2.10.0-dev

Abra [ERPFinanceiro.dproj](../Source/ERPFinanceiro.dproj) no Delphi 13. O projeto mantém os caminhos das unidades no DPR e no DPROJ. Cada formulário visual permanece com o PAS e o DFM na mesma pasta.

## Inicialização

O programa cria o DataModule, abre o Firebird e só então cria o menu. A unidade Core/uConfiguracao lê o [arquivo local](../config.ini.example) em UTF-8, três níveis acima do executável em Source/Win32/Debug ou Release. A conexão e as operações fiscais consultam seções independentes.

ERP_FB_DATABASE tem prioridade sobre Database. Sem ambos, o ERP usa Data/ERP_FINANCEIRO.FDB. User_Name e Password têm prioridade sobre ERP_FB_USER e ERP_FB_PASSWORD. Para usar essas variáveis, deixe as chaves comentadas. O certificado é dispensável na prévia local. As operações externas continuam em homologação.

## Onde alterar

| Diretório em Source | Responsabilidade atual |
| --- | --- |
| Core | Configuração e conexão FireDAC |
| Contracts | Interfaces de gravação por domínio |
| Models | Pessoas, endereços, produtos, tributação, títulos, pedidos, itens e notas fiscais |
| Services | Validações, cálculos e mudanças de situação |
| Repositories | Consultas parametrizadas, gravações e transações FireDAC |
| Utils | Validação de documentos |
| Infrastructure/ACBr | Montagem da NF-e |
| Views/Principal e Views/Shared | Menu e confirmações |
| Views/Cadastros | Pessoas, endereços, produtos e tributação |
| Views/Financeiro | Gestão de títulos em uGestaoTitulos, antes uFrmPrincipal |
| Views/Comercial | Pedidos de venda |
| Views/Fiscal | Emissão, prévia XML e histórico de testes locais |

## Injeção de dependências

O [menu](../Source/Views/Principal/uMenuPrincipal.pas) cria cada serviço antes de abrir a tela modal. O serviço recebe pelo construtor uma das cinco [interfaces de gravação](../Source/Contracts/uContratosGravacao.pas). A tela guarda uma interface de serviço. O Delphi libera os objetos por contagem de referências e o DataModule mantém a propriedade da conexão.

### Exemplo de pedido

~~~pascal
// Composição no menu
Tela.Servico := TPedidoService.Create(TGravacaoFireDAC.Create(DataModule2.FDConnection1));

// A tela envia os dados ao serviço
ID := Servico.GravarPedido(Pedido, FSituacao, Estado);
~~~

O [serviço de pedidos](../Source/Services/uPedidoService.pas) verifica a transição de situação. Para um rascunho, confere cliente, itens, quantidades, preços e limite do total. Só então chama IPedidoRepository.GravarPedido. O [adaptador FireDAC](../Source/Repositories/uGravacaoFireDAC.pas) delega ao repositório que já controla SQL, versão e transação.

Nos [testes](../Tests/TestInjecao.pas), Vendas recebe TPedidoService.Create(Mock). Cada teste começa com um novo mock. Um pedido válido deve gerar uma chamada e devolver o ID simulado 42. Um pedido sem cliente deve gerar uma exceção antes da primeira chamada. Se o mock falhar, o serviço deve propagar a falha sem repetir a gravação.

### Como aplicar SOLID ao alterar o código

- **Responsabilidade única (S)** — deixe a interação na tela, a decisão no serviço e a transação no repositório.
- **Aberto/fechado (O)** — para usar outro mecanismo de gravação, implemente o contrato e altere a composição no menu.
- **Substituição (L)** — preserve os argumentos, resultados e a propagação de falhas ao trocar uma implementação. O mock cobre o contrato exercitado pelos testes. Concorrência e rollback precisam de testes no banco.
- **Segregação de interfaces (I)** — o serviço de pedidos recebe somente IPedidoRepository, mesmo quando o adaptador implementa os cinco contratos.
- **Inversão de dependência (D)** — mantenha FireDAC e as unidades concretas de persistência fora dos serviços.

A mudança cobre gravação de pessoas com endereços, catálogo, pedidos, baixa de títulos e registro de notas. As consultas das grades, o histórico de simulações e as chamadas do ACBr seguem no fluxo existente.

## Fluxo de dados

As telas coletam e exibem os dados. Os modelos não dependem de FireDAC, VCL ou ACBr. Nas consultas, as telas ainda usam datasets FireDAC para mostrar resultados e navegar pelas grades. Os repositórios recebem a conexão ou a consulta do chamador. Quem recebe uma nova consulta fiscal é responsável por liberá-la.

| Repositório | Operações |
| --- | --- |
| [Pessoas](../Source/Repositories/uPessoaRepository.pas) | Busca, inclusão, alteração e ativação com controle de versão |
| [Endereços](../Source/Repositories/uEnderecoRepository.pas) | Municípios, endereço principal e exclusões na transação da pessoa |
| [Produtos](../Source/Repositories/uProdutoRepository.pas) | Produtos, unidades, grupos e regras de tributação |
| [Pedidos](../Source/Repositories/uPedidoRepository.pas) | Consulta por período, gravação de cabeçalho e itens, mudanças de situação |
| [Financeiro](../Source/Repositories/uFinanceiroRepository.pas) | Consulta por vencimento e baixa de títulos em aberto |
| [Fiscal](../Source/Repositories/uFiscalRepository.pas) | Dados para ACBr, numeração, registro de NF-e e histórico de testes locais |

A gravação de pessoa e endereços usa uma única transação. Ao confirmar ou cancelar um pedido, o repositório altera a situação sem substituir os itens. O registro da nota e o histórico fiscal também são gravados juntos. O ACBr continua responsável pela montagem do XML.

## Regras de negócio

As telas coletam os dados e consultam os serviços antes de solicitar a gravação aos repositórios. Os serviços validam em memória e delegam a gravação ao contrato recebido. Não abrem conexões, manipulam controles VCL ou transmitem documentos.

| Serviço | Decisões |
| --- | --- |
| [Cadastro](../Source/Services/uCadastroService.pas) | Normalização de nome e documento, validação de CEP, município, UF e código IBGE |
| [Tributação](../Source/Services/uTributacaoService.pas) | Identificação de produtos, vigência, códigos tributários e alíquota |
| [Pedidos](../Source/Services/uPedidoService.pas) | Validação de itens e rascunhos, limites de valor, confirmação e cancelamento |
| [Financeiro](../Source/Services/uFinanceiroService.pas) | Juros, valor atualizado e disponibilidade de baixa e boleto |
| [NF-e](../Source/Services/uNFeService.pas) | Ações disponíveis, pré-requisitos, cancelamento e interpretação dos retornos |

Ao mudar uma regra, inclua os casos de sucesso e de recusa em [TestServices.pas](../Tests/TestServices.pas). Para conferir a integração, execute também o roteiro manual abaixo.

## Verificação dos repositórios

A [suíte de integração Win64](../Tests/Integracao.md) liga os seis repositórios reais ao Firebird embarcado, sem carregar o DataModule da aplicação. Cada teste opera em uma cópia independente do modelo fechado. A conexão A normalmente grava e B observa o resultado. O caso de concorrência reproduz duas edições com a mesma versão inicial e rejeita a segunda gravação após o primeiro commit.

Os testes DUnitX de consultas verificam as cláusulas e parâmetros gerados em memória. Para testar gravações, use uma cópia descartável da base. Edite dois endereços, troque o principal e confira o resultado após reabrir o cadastro. Salve um produto com GTIN vazio e uma regra sem término. Altere um rascunho, confirme e confira se os itens foram preservados. Faça uma baixa e verifique se o título sai do filtro de abertos. Na prévia fiscal de demonstração, valide a estrutura e reabra o histórico local sem transmitir a nota.

## Banco e bibliotecas

A mudança de pastas não exige executar SQL em bases atualizadas. Para uma instalação nova, siga o [README](../README.md). Data/Migrations contém os scripts estruturais em ordem numérica. Data/Seeds contém os exemplos opcionais e a correção de documentos de demonstração. Use Data/Tests somente em cópias de teste. Scripts contém os preparadores de DLLs Win32.

## Verificação manual

1. Compile em Win32 e confira a conexão e a versão no menu.
2. Abra F2 a F6 e confira os filtros financeiros. Abra os cadastros e consulte um endereço.
3. Use F7 para consultar um pedido e F8 para abrir o módulo fiscal. Ctrl+1 a Ctrl+4 abrem uCentralFiscal, que consulta o histórico via uFiscalRepository e delega as operações da nota a uFiscal.
4. Com dados de demonstração, valide a prévia XML, gere o DANFE de teste e confira o histórico local sem transmitir à SEFAZ.

## Pedido e recebíveis

O menu injeta o serviço de geração e o serviço de baixa em F7. O formulário de prévia usa o mesmo cálculo em centavos de `uParcelamentoService`. O repositório FireDAC chama `GERAR_RECEBIVEIS`, compara as datas e os valores gravados com a prévia e só então confirma a transação.

A procedure bloqueia o pedido confirmado e confere o total da venda. A chave única protege o par pedido e parcela. A trigger `PED_CANCELA_RECEBIVEIS` integra o cancelamento à transação do pedido e impede que uma baixa seja perdida. A origem manual mantém as três novas colunas nulas. A gravação da NF-e confere o pagamento a prazo novamente sob bloqueio do pedido.

## Estorno e histórico financeiro

O menu injeta o serviço de estorno na gestão de títulos e em pedidos. O serviço valida o estado e a justificativa antes de chamar o repositório. A consulta carrega o identificador da última baixa ativa junto com o título. A procedure ESTORNAR_BAIXA bloqueia o título e compara esse identificador antes de reabri-lo. Uma nova baixa invalida a seleção antiga.

A migração 14 registra o saldo inicial dos títulos existentes. Desde a migração 15, LANC_HISTORICO registra geração e cancelamento. BAIXAR_TITULO bloqueia a linha, confere versão, saldo e juros, grava o movimento e atualiza o acumulado na mesma transação. ESTORNAR_BAIXA restaura a referência de juros, o estado anterior e o vínculo com a baixa anterior. Ambas incrementam a versão. O saldo principal é calculado pelo Firebird. O estorno conserva principal, juros, valor pago e data de pagamento na mesma transação da reabertura. O vínculo único com a origem impede repetição. O histórico bloqueia UPDATE e DELETE. Não há identificação individual do operador nesta versão.

A migração 16 remove o espaço final que o Firebird podia acrescentar ao retornar ABERTO no estorno. A consulta e os serviços também normalizam a situação. A tela reposiciona a seleção pelo ID após cada operação e indica quando o filtro exclui o título.

## Lançamentos manuais

A gestão de títulos recebe TServicoManual do menu. O editor consulta pessoas e calcula a prévia com CalcularParcelas, também usada pelo parcelamento comercial. IRepositorioManual separa o serviço do FireDAC e permite simular gravações nos testes.

SALVAR_MANUAL mantém uma transação por grupo. Na edição e no cancelamento, bloqueia as parcelas em ordem de ID e compara a soma das versões com a revisão consultada. Uma baixa ativa, um título cancelado ou uma revisão divergente impede a operação. Os índices únicos separam documentos por pessoa e operação e liberam o número após o cancelamento. LANC_HISTORICO registra a alteração com os dados anteriores e novos por título.
