# ERP Delphi 2.10.1 • Demo Win32

Pacote interno de homologação. Não redistribua. Use apenas dados fictícios.

Extraia o ZIP inteiro em uma pasta local gravável, por exemplo Documentos\ERP Demo. Abra ERPFinanceiro.exe sem privilégios administrativos. Confira DEMONSTRAÇÃO e Firebird Embedded. Feche se esses sinais estiverem ausentes. Não configure servidor, certificado ou senha. Para recomeçar, feche o ERP e extraia o ZIP em outra pasta vazia.

## Roteiro de cinco minutos

1. Em Cadastros → Produtos, pesquise PROD002. Confira o preço de R$ 250,00. A base traz dez produtos, cinco clientes e três fornecedores.
2. Em Comercial → Pedidos de venda, crie um pedido para DEMO Loja Aurora. Adicione 2 unidades de PROD001 e 3 de PROD002. Confira R$ 1.050,00. Salve, confirme e gere três parcelas iguais de R$ 350,00.
3. Em Financeiro → Gestão de títulos, procure DEMO-REC. Veja a baixa de R$ 100,00 e saldo de R$ 250,00. No histórico de DEMO-PAG, confira o estorno de R$ 150,00 e o saldo de R$ 650,00. Os vencimentos são relativos à criação da base.
4. Pressione F8, selecione o pedido 2 e abra Prévia XML. Valide a estrutura XSD e clique em DANFE demo (PDF) **na mesma janela** para comparar a chave. Simule a rejeição 204 e abra o histórico local. A simulação não tem valor fiscal. A consulta automática de CEP, os boletos e o acesso à SEFAZ ficam bloqueados.
5. Com internet, use Ajuda → Assistente de suporte com IA (online). Pergunte “Como consultar o histórico financeiro?”. O menu abre https://assistente-ia-suporte-erp.streamlit.app/ no navegador. A versão publicada pode descrever o ERP convencional. Com IA ligada, a pergunta e trechos do manual podem ser enviados à Groq. Não inclua dados pessoais ou empresariais.

Alterações persistem em Data\ERP_DEMO.FDB e relatórios em Data\PDF. O banco local pode ser alterado por quem acessa a pasta. Não use essa base em produção. Consulte AVISOS-TERCEIROS.md.
