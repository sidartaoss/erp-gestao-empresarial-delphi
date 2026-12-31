# PoC 3 v1.0.0 — Consulta de pedidos pelo Telegram

Candidata à publicação • Homologação local em 31/12/2026

Em uma conversa privada, o usuário envia `/pedido 125` e recebe a data de emissão, a situação e o total. O n8n encaminha a consulta à API Delphi Horse. A consulta parametrizada no Firebird verifica se o pedido pertence ao cliente vinculado ao remetente.

## Escopo

- Um endpoint de leitura, `GET /api/v1/pedidos/{id}/status`.
- Pedidos confirmados, cancelados ou em rascunho. Valores em reais e datas no formato brasileiro.
- Resposta idêntica para pedido inexistente e pedido de outro cliente. Falhas temporárias geram uma orientação para tentar novamente.
- Fluxo n8n exportado inativo, sem credenciais. O laboratório usa getUpdates e serviços locais.

## Como avaliar

Extraia o ZIP e abra [PoC3/README.md](PoC3/README.md). Execute os comandos na pasta que contém PoC3 e Data. O pacote traz fontes e duas migrações do ERP. Delphi 13 Win32, Horse na revisão indicada em build.ps1, Firebird Embedded 3 Win32, PowerShell 7.2+, Node 24 e n8n 2.50.21 são dependências externas. Para outro computador, ajuste os caminhos locais de Firebird e n8n e o usuário do bot de laboratório em telegram-local.ps1. Não reutilize credenciais de outro projeto.

Consulte [a homologação](PoC3/HOMOLOGACAO.md) para os resultados. Foram exercitados cinco casos SQL, doze HTTP, seis JavaScript e dois cenários simulados no n8n. No Telegram real, o pedido 125 retornou CONFIRMADO e a consulta ao 127 não revelou dados.

## Limites

Laboratório com dados fictícios e um usuário vinculado por sessão. O teste de falha bloqueia temporariamente apenas o banco descartável. A vinculação é demonstrativa. Antes de usar dados reais, implemente verificação independente da identidade e substitua a configuração administrativa de teste. Não exponha o editor ou a API à internet.
