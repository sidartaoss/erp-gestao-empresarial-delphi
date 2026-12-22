# Integração com Firebird 3 · v2.10.0-dev

## Preparar o ambiente

Use Windows de 64 bits, Delphi 13 com a plataforma Windows 64-bit, DUnitX, FireDAC e a instalação completa do Firebird 3 x64. O ERP e seus testes unitários continuam em Win32.

Na raiz do projeto, execute no PowerShell:

~~~powershell
.\Tests\PrepararIntegracao.ps1
~~~

Se o Firebird estiver em outro diretório, informe o caminho da instalação com o parâmetro `-Firebird`. Não forneça um arquivo FDB. Aguarde a mensagem de criação do modelo. Repita a preparação quando mudar as migrações ou os dados de exemplo. Em caso de falha, corrija a causa antes de executar os testes.

O [preparador](PrepararIntegracao.ps1) usa o isql do Firebird 3, 13 migrações até a 17 e os scripts de demonstração 04 e 06. Cria um emitente fictício e uma tabela de identificação. A pasta local `Tests\Win64\Firebird` contém o modelo, o identificador em ambiente.txt e uma cópia privada do motor com apenas o provedor Engine12. O processo usa seu próprio diretório de bloqueio. A suíte dispensa senha de servidor, config.ini, certificado e acesso à SEFAZ.

## Compilar e executar

1. Abra [ERPIntegracaoFirebird.dproj](ERPIntegracaoFirebird.dproj) no Delphi. Selecione **Base / Windows 64-bit**.
2. Use **Project → Build ERPIntegracaoFirebird** e **Run → Run Without Debugging** (Ctrl+Shift+F9). Alguns testes provocam exceções deliberadas de chave estrangeira ou de versão.
3. Antes da suíte, confira a mensagem **Base de teste verificada com duas conexoes.** Se a abertura falhar, o executor mostra o caminho e a causa uma única vez e encerra com código 2. Confira 90 casos encontrados e 90 aprovados, sem falhas ou erros. Pressione Enter para fechar. A contagem é o critério esperado, sujeito à execução.
4. Consulte `Tests\Win64\Base\Integracao-*.xml` no formato NUnit. Em Debug, substitua Base por Debug. Se a inicialização falhar antes de iniciar o DUnitX, consulte o console.

Para repetir a execução depois do Build, na raiz do projeto:

~~~powershell
.\Tests\Win64\Base\ERPIntegracaoFirebird.exe -nopause
$LASTEXITCODE
~~~

O código 0 exige os 90 casos aprovados. O código 1 indica falha da suíte ou contagem divergente e 2 indica erro no executor. Ao adicionar testes, atualize a contagem esperada no DPR.

## Cobertura

| Casos | Verificação |
| ---: | --- |
| 3 | Commit observado por outra conexão, rollback explícito e chave estrangeira |
| 5 | Pessoa com endereço, rollback do cadastro, duplicidade, conflito de versão e inativação |
| 2 | Inclusão e alteração de unidade e consulta do produto |
| 5 | Total, período, rollback do segundo item, bloqueio após confirmação e preservação após cancelamento |
| 2 | Baixa e tentativa de segunda baixa |
| 1 | Registro e leitura de simulação fiscal local |
| 4 | Central fiscal, filtros de código e origem, datas inclusivas e invertidas, duplicidade com situação pendente |
| 10 | Geração à vista e a prazo, arredondamento, estados do pedido, duplicidade, divergência, rollback, cancelamento, baixa e filtros |
| 12 | Saldo migrado, estorno a pagar e a receber, juros, justificativa, duplicidade, baixa obsoleta, rollback, proteção do histórico e atualização do pedido |
| 16 | Baixas parciais, centavos, juros, quitação, versão obsoleta, rollback, estorno em sequência, filtros e pedido |
| 6 | Estado exato após estorno, nova baixa, seleção por ID, saída dos filtros e prévia do saldo restaurado |
| 16 | Lançamentos manuais, migração de avulsos, perfis, documentos, filtro, parcelas, rollback, concorrência, histórico e bloqueios |
| 8 | Busca por nome e documento, cancelados, preservação da seleção e totais por operação após baixa parcial |

A [fixture](TestFirebird.pas) copia o modelo fechado para um novo arquivo com GUID antes de cada caso. Verifica o caminho da conexão e o identificador do banco antes de gravar. Libera as duas conexões e remove a cópia ao final. A concorrência é otimista, com edições sequenciais de duas sessões sobre a mesma versão. Não há teste de carga simultânea.

Mantenha a pasta Win64 fora do Git e do SVN. Para limpar modelos antigos ou cópias deixadas por interrupção, feche os testes, remova somente a pasta gerada `Tests\Win64\Firebird` e repita a preparação. Não use esse diretório para guardar outras bases.
