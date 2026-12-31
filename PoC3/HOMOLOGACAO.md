# PoC 3 v1.0.0 em homologação local — 31/12/2026

Branch feature/poc3-telegram-pedidos. Laboratório com Firebird Embedded, Delphi Horse Win32 e n8n 2.50.21. Os dados são fictícios. A conta vinculada no teste representa o cliente 1. O serviço associa o remetente ao cliente por POC3_TELEGRAM. O número digitado nunca define o cliente.

## Evidências do Telegram

As capturas e o log do n8n confirmam as execuções 8 a 12. Nas execuções 8 e 12 o bot retornou o pedido 125 confirmado, emissão 21/12/2026 e total R$ 1.500,00. A execução 9 devolveu indisponibilidade para o pedido inexistente 126. As execuções 10 e 11 orientaram o uso para abc e zero sem chamar Consultar. Os registros não incluem tokens, IDs pessoais ou códigos de vinculação.

## Cenários adicionais

| Etapa | Verificação executada | Resultado observado | Confirmação no chat |
|---|---|---|---|
| 1 | 127 existe para o cliente 2 e 126 não existe | HTTP 404 com corpos idênticos para o cliente 1 | Execução 13 às 13h18. Pedido indisponível para consulta, sem detalhes |
| 2 | 128 do cliente 1 | HTTP 200 CANCELADO, R$ 320,00 | Execução 14 às 13h19. CANCELADO em pedido de 23/12/2026, R$ 320,00 |
| 3 | 129 do cliente 1 | HTTP 200 RASCUNHO, R$ 89,70 | Execução 15 às 13h21. RASCUNHO em pedido de 24/12/2026, R$ 89,70 |
| 4 | Bloqueio exclusivo temporário do arquivo de laboratório | Horse respondeu HTTP 503 | Execução 17 às 13h28. Serviço indisponível. Tente novamente mais tarde. |
| 5 | Liberação do arquivo em finally | HTTP 200, pedido 125 idêntico ao anterior | Execução 18 às 13h29. CONFIRMADO, 21/12/2026, R$ 1.500,00, como na execução 16 às 13h26 |
| 6 | Registro deste roteiro e resultados | Documentação local | Capturas conferidas com os horários das execuções 13 a 18 do n8n |

O ensaio adicional com teste-n8n.cjs --falha executou a cópia CLI do fluxo com a porta 18304 sem serviço. O nó Formatar gerou “Serviço indisponível. Tente novamente mais tarde.”. Na execução seguinte, com servidor simulado na mesma porta, o fluxo voltou a apresentar a data e o total. Entrada e saída simuladas nesse ensaio. O Horse da sessão permaneceu ligado. Cinco verificações SQL e seis testes JavaScript passaram.

## Repetição na sessão vinculada

1. Manter os dois terminais abertos. No bot privado enviar /pedido 127, /pedido 128 e /pedido 129, aguardando cada resposta. Esperar “Pedido indisponível para consulta.”, CANCELADO e RASCUNHO respectivamente. O primeiro resultado deve ocultar todos os campos.
2. Abrir Testar-Falha.cmd com o Telegram pronto. Pressionar Enter uma vez. Aguardar a linha “Envie /pedido 125 agora”. Enviar /pedido 125 durante os 60 segundos. Esperar a mensagem de indisponibilidade do serviço.
3. Após “Recuperacao confirmada”, repetir /pedido 125. Esperar CONFIRMADO e R$ 1.500,00. Guardar apenas evidências recortadas sem códigos ou abas pessoais. Se a resposta divergir, interromper a sequência e conferir as execuções.
4. Para repetir diretamente na API, executar ./teste-falha.ps1 -Verificar em PowerShell 7 sem consultas simultâneas. O script confere o executável e a janela de criação do banco, testa o 503 e libera imediatamente o arquivo. Usar somente no laboratório. O arquivo cenarios.sql já é carregado ao criar bases novas.

## Inicialização local

Iniciar-Telegram.cmd usa PowerShell 7 do ambiente local. O script telegram-local.ps1 inicia n8n em 18308 e Horse em 18303 após vinculação. Se o n8n já estiver em execução na sessão de laboratório, usar Iniciar-Telegram.cmd -UsarAtivo apenas se não houver outro consumidor do bot. A rota efetiva está em .lab/telegram-local/webhook-path.txt. A entrada usa getUpdates e encaminha ao webhook local. Não cadastrar setWebhook para esse modo. A base de teste é descartável. Não reutilizar a conta administrativa do laboratório em produção.

## Revisão local da candidata v1.0.0

O executável Win32 existente passou em 12 casos de teste-api.ps1 com Firebird Embedded descartável. Foram conferidos os três estados de pedido, parâmetros inválidos, ausência de token, token incorreto e a mesma resposta 404 para pedido inexistente, outro cliente, vínculo inativo e remetente sem vínculo. As cinco verificações SQL e os seis testes de workflow.test.cjs passaram.

O teste-n8n.cjs com --falha passou com Node 24 e n8n 2.50.21. O teste usou uma cópia do fluxo, sem envio ao Telegram. A instância de homologação tinha três referências distintas de credenciais, duas HTTP e uma Telegram. A revisão conferiu os tipos e as referências, sem exportar segredos.

## Rodada final pelo Telegram em 31/12/2026

Com o iniciador do commit 391d232, a sonda 19 terminou em Validar às 14h33 e o terminal confirmou a nova vinculação às 14h34. As execuções 20 e 21 chegaram a Responder e terminaram com sucesso. A captura do bot de consulta confirma as duas respostas na mesma conversa privada.

| Execução n8n | Comando | Resultado no Telegram |
|---|---|---|
| 20 às 14h35min10s | /pedido 125 | CONFIRMADO, emissão 21/12/2026, total R$ 1.500,00 |
| 21 às 14h35min50s | /pedido 127 | Pedido indisponível para consulta. Nenhum dado do outro cliente foi exibido. |

Homologação local concluída com dados fictícios. O ensaio confirmou o canal de saída sem exportar credenciais.
