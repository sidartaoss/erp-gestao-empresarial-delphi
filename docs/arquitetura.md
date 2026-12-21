# Arquitetura do ERP · v2.3.0-dev

Abra [ERPFinanceiro.dproj](../Source/ERPFinanceiro.dproj) no Delphi 13. O projeto mantém os caminhos das unidades no DPR e no DPROJ. Cada formulário visual permanece com o PAS e o DFM na mesma pasta.

## Inicialização

O programa cria o DataModule, abre o Firebird e só então cria o menu. A unidade Core/uConfiguracao lê o [arquivo local](../config.ini.example) em UTF-8, três níveis acima do executável em Source/Win32/Debug ou Release. A conexão e as operações fiscais consultam seções independentes.

ERP_FB_DATABASE tem prioridade sobre Database. Sem ambos, o ERP usa Data/ERP_FINANCEIRO.FDB. User_Name e Password têm prioridade sobre ERP_FB_USER e ERP_FB_PASSWORD. Para usar essas variáveis, deixe as chaves comentadas. O certificado é dispensável na prévia local. As operações externas continuam em homologação.

## Onde alterar

| Diretório em Source | Responsabilidade atual |
| --- | --- |
| Core | Configuração e conexão FireDAC |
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

As telas coletam os dados e consultam os serviços antes de solicitar a gravação aos repositórios. Os serviços operam em memória, sem abrir conexão, manipular controles VCL ou transmitir documentos.

| Serviço | Decisões |
| --- | --- |
| [Cadastro](../Source/Services/uCadastroService.pas) | Normalização de nome e documento, validação de CEP, município, UF e código IBGE |
| [Tributação](../Source/Services/uTributacaoService.pas) | Identificação de produtos, vigência, códigos tributários e alíquota |
| [Pedidos](../Source/Services/uPedidoService.pas) | Validação de itens e rascunhos, limites de valor, confirmação e cancelamento |
| [Financeiro](../Source/Services/uFinanceiroService.pas) | Juros, valor atualizado e disponibilidade de baixa e boleto |
| [NF-e](../Source/Services/uNFeService.pas) | Ações disponíveis, pré-requisitos, cancelamento e interpretação dos retornos |

Ao mudar uma regra, inclua os casos de sucesso e de recusa em [TestServices.pas](../Tests/TestServices.pas). Para conferir a integração, execute também o roteiro manual abaixo.

## Verificação dos repositórios

Os testes DUnitX de consultas verificam as cláusulas e parâmetros gerados em memória. Para testar gravações, use uma cópia descartável da base. Edite dois endereços, troque o principal e confira o resultado após reabrir o cadastro. Salve um produto com GTIN vazio e uma regra sem término. Altere um rascunho, confirme e confira se os itens foram preservados. Faça uma baixa e verifique se o título sai do filtro de abertos. Na prévia fiscal de demonstração, valide a estrutura e reabra o histórico local sem transmitir a nota.

## Banco e bibliotecas

A mudança de pastas não exige executar SQL em bases atualizadas. Para uma instalação nova, siga o [README](../README.md). Data/Migrations contém os scripts estruturais em ordem numérica. Data/Seeds contém os exemplos opcionais e a correção de documentos de demonstração. Use Data/Tests somente em cópias de teste. Scripts contém os preparadores de DLLs Win32.

## Verificação manual

1. Compile em Win32 e confira a conexão e a versão no menu.
2. Abra F2 a F6 e confira os filtros financeiros. Abra os cadastros e consulte um endereço.
3. Use F7 para consultar um pedido e F8 para abrir o módulo fiscal.
4. Com dados de demonstração, valide a prévia XML, gere o DANFE de teste e confira o histórico local sem transmitir à SEFAZ.
