# Notificações fiscais locais • PoC 2

A migração 18 é exclusiva da demonstração optativa. O gatilho AFTER INSERT grava um evento junto com FISCAL_TESTES na mesma transação. O worker usa sua própria conexão FireDAC e envia cada evento ao [workflow local](https://github.com/sidartaoss/automacao-rejeicoes-fiscais-n8n). ENVIADO significa que o webhook confirmou o eventoId. Não significa entrega pelo WhatsApp.

## Preparação

1. Siga o [guia de Gmail e Telegram](https://github.com/sidartaoss/automacao-rejeicoes-fiscais-n8n/blob/v1.1.0/TELEGRAM.md). Configure um destinatário de teste e publique apenas um workflow na rota. Guarde a mesma chave de 64 caracteres hexadecimais em %LOCALAPPDATA%\PoC2-n8n\chave-local.txt, fora do Git, com acesso privado ao usuário. Se existir uma chave no cache virtualizado do Codex, o iniciador prioriza essa cópia. Use `./Scripts/IniciarPoC2.ps1 -Validar` para conferir a origem sem imprimir o segredo.
2. Na raiz do ERP em PowerShell 7, execute uma única vez `./Scripts/PrepararDemo.ps1 -PoC2 -ArquivoFirebird ./Bin/Auditoria/Firebird.zip`. Use o pacote Win32 original esperado pelo script e o ACBr disponível localmente. O destino Bin/PoC2 é independente da base anterior.
3. Faça Build do projeto Source/ERPFinanceiro.dproj em Demo Win32 na IDE. Feche qualquer execução anterior da PoC e execute `./Scripts/IniciarPoC2.ps1`. O script copia o binário compilado e fornece a chave apenas ao processo iniciado. O pacote público não ativa o worker.
4. Na prévia XML do pedido 2 simule 539. Consulte a fila na base Bin/PoC2/Data/ERP_DEMO.FDB após fechar o aplicativo.

```sql
select evento_id, status, tentativas, data_envio, proxima_tentativa, ultimo_erro
from integracao_eventos order by id desc;
```

Execute uma instância por vez. Com o n8n desligado, a fila aguarda 30 segundos entre falhas e encerra em ERRO após cinco tentativas. A entrega é pelo menos uma vez, limitada às tentativas configuradas. O fluxo duplo envia mensagens reais com dados simulados. Compare o evento nos dois canais. A confirmação do Gmail permite retomar pelo Telegram enquanto o ID estiver no cache. A marca ERP-DEMO-2.10.1 identifica a base compatível e foi preservada na v2.11.0.

## Teste independente

Com o ambiente de Tests/PrepararIntegracao.ps1 pronto e somente o webhook original sem Gmail ativo, rode `./Tests/TestarOutbox.ps1` no PowerShell 7. O script usa uma cópia descartável do modelo Win64. Exercita o gatilho, rollback, filtro PDF, autenticação, códigos aceitos, recusa de código inválido, duplicidade sequencial e limite de falhas simulado. O cliente HTTP do teste é PowerShell. O roteiro acima verifica o worker Delphi separadamente.
