# PoC 3 — Consulta de pedidos pelo Telegram

O comando `/pedido 125` em conversa privada consulta `GET /api/v1/pedidos/125/status`. O bot usa o remetente da atualização autenticada pelo webhook. A API aceita somente o n8n autenticado e restringe a consulta pelo vínculo ativo entre usuário e cliente. O texto digitado não define o cliente.

## Laboratório

Use PowerShell 7, Delphi 13 Win32, Firebird 3 Embedded de 32 bits e Node.js 24. Execute na raiz do worktree. Os arquivos temporários ficam em .lab. Os scripts de teste criam bancos descartáveis com as migrações 07 e 08 do ERP e cadastros mínimos fictícios. Nunca forneça o banco operacional.

```powershell
$fb = 'C:\Projetos\ERP_Financeiro\Bin\Auditoria\FB'
./PoC3/teste-firebird.ps1 "$fb\isql.exe"
node --test PoC3/workflow.test.cjs
$n = "$env:LOCALAPPDATA\PoC2-n8n"
$env:Path = "$n\runtime\node_modules\node\bin;$env:Path"
node PoC3/teste-n8n.cjs "$n\node_modules\n8n\bin\n8n"
./PoC3/build.ps1 -SomenteDependencias
```

O teste n8n usa os binários instalados, diretório e banco próprios, entrada manual, servidor HTTP simulado na porta 18304 e saída sem envio. Para regenerar pedidos.json execute `node PoC3/workflow.cjs`.

No Delphi Community Edition abra PoC3/Pedidos.dproj e compile em Win32 com Ctrl+F9. A saída prevista é .lab/Pedidos.exe. O script build.ps1 sem parâmetros é para edições que permitem usar dcc32. Com o executável disponível, execute `./PoC3/teste-api.ps1 $fb`. O teste inicia o serviço local com uma chave temporária e encerra apenas o processo que criou.

## Configuração para homologação futura

1. Prepare uma cópia isolada do banco, aplique vinculos.sql uma única vez e cadastre o identificador numérico do Telegram somente após verificar a identidade por um canal independente. Para revogar, altere ATIVO para 0. Não há cadastro pelo chat.
2. Configure POC3_DB, POC3_FBCLIENT, POC3_USER, POC3_PASSWORD e POC3_TOKEN no ambiente do processo. Use uma conta de leitura, permissões de arquivo restritas e token aleatório exclusivo de pelo menos 32 caracteres. O teste usa SYSDBA apenas no banco descartável. A API escuta em 127.0.0.1 na porta 18303. Use n8n na mesma máquina.
3. Importe pedidos.json inativo em instância isolada. No webhook configure Header Auth com X-Telegram-Bot-Api-Secret-Token. Em Consultar configure outra Header Auth com Authorization e valor Bearer seguido de espaço e POC3_TOKEN. Em Responder selecione uma credencial exclusiva de outro bot. Nunca reutilize o webhook ou as credenciais da PoC 2.
4. Antes de ativar, valide os testes HTTP. Exponha somente o webhook por HTTPS. Configure setWebhook no bot dedicado com a URL do webhook e secret_token igual ao segredo de entrada. Valide a rejeição de requisições sem segredo antes de usar dados de clientes. Não publique a API ou o editor n8n.

## Contrato

Resposta 200 para o cenário fictício

```json
{"pedido":125,"situacao":"CONFIRMADO","emissao":"2026-12-21","total":1500.00}
```

400 para parâmetros inválidos, 401 para token ausente ou incorreto, 404 tanto para pedido inexistente quanto para acesso negado, 503 para falha de consulta. A aplicação não mostra detalhes internos ao usuário. A confirmação do fluxo completo exige uma compilação Delphi e uma conversa de homologação com o bot dedicado.

## Homologação local com Telegram

Consulte [cenários e evidências](HOMOLOGACAO.md). O modo local usa getUpdates. A configuração HTTPS acima é uma alternativa futura e não deve ser ativada simultaneamente.
