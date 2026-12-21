# Arquitetura do ERP · v2.1.0-dev

Abra [ERPFinanceiro.dproj](../Source/ERPFinanceiro.dproj) no Delphi 13. O projeto mantém os caminhos das unidades no DPR e no DPROJ. Cada formulário visual permanece com o PAS e o DFM na mesma pasta.

## Inicialização

O programa cria o DataModule, abre o Firebird e só então cria o menu. A unidade Core/uConfiguracao lê o [arquivo local](../config.ini.example) em UTF-8, três níveis acima do executável em Source/Win32/Debug ou Release. A conexão e as operações fiscais consultam seções independentes.

ERP_FB_DATABASE tem prioridade sobre Database. Sem ambos, o ERP usa Data/ERP_FINANCEIRO.FDB. User_Name e Password têm prioridade sobre ERP_FB_USER e ERP_FB_PASSWORD. Para usar essas variáveis, deixe as chaves comentadas. O certificado é dispensável na prévia local. As operações externas continuam em homologação.

## Onde alterar

| Diretório em Source | Responsabilidade atual |
| --- | --- |
| Core | Configuração e conexão FireDAC |
| Models | Endereços e coleção de endereços |
| Utils | Validação de documentos |
| Infrastructure/ACBr | Montagem da NF-e |
| Views/Principal e Views/Shared | Menu e confirmações |
| Views/Cadastros | Pessoas, endereços, produtos e tributação |
| Views/Financeiro | Gestão de títulos em uGestaoTitulos, antes uFrmPrincipal |
| Views/Comercial | Pedidos de venda |
| Views/Fiscal | Emissão, prévia XML e histórico de testes locais |

A separação é incremental. Ainda há SQL nas telas, em uEnderecos e na montagem da NF-e. A próxima etapa é extrair a persistência para repositórios e as regras para serviços, por módulo, com testes de regressão.

## Banco e bibliotecas

A mudança de pastas não exige executar SQL em bases atualizadas. Para uma instalação nova, siga o [README](../README.md). Data/Migrations contém os scripts estruturais em ordem numérica. Data/Seeds contém os exemplos opcionais e a correção de documentos de demonstração. Use Data/Tests somente em cópias de teste. Scripts contém os preparadores de DLLs Win32.

## Verificação manual

1. Compile em Win32 e confira a conexão e a versão no menu.
2. Abra F2 a F6 e confira os filtros financeiros. Abra os cadastros e consulte um endereço.
3. Use F7 para consultar um pedido e F8 para abrir o módulo fiscal.
4. Com dados de demonstração, valide a prévia XML, gere o DANFE de teste e confira o histórico local sem transmitir à SEFAZ.
