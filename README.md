# ERP Gestão Empresarial em Delphi

Aplicação desktop em Delphi 13 com VCL, FireDAC, Firebird e ACBr. O módulo financeiro permite consultar e baixar títulos. O menu de cadastros reúne empresas, clientes, fornecedores, produtos, unidades, grupos e regras tributárias. O módulo Comercial permite registrar pedidos de venda. A emissão de NF-e está em planejamento.

## Menu principal

![Menu principal com os atalhos financeiros e a indicação de conexão ao Firebird](docs/imagens/menu-principal.png)

A captura mostra a versão de desenvolvimento. Na v1.3.0, abra **Produtos** ou **Tributação** no painel central. Para unidades e grupos, use o menu **Cadastros**.

Use os botões ou o menu **Financeiro** para abrir a gestão de títulos. Cada atalho define os filtros iniciais. Para retornar ao menu, clique em **Fechar** ou pressione **Esc**.

| Atalho | Ação | Títulos exibidos |
|---|---|---|
| F2 | Gestão de títulos | Todos |
| F3 | Contas a pagar | Pagamentos |
| F4 | Contas a receber | Recebimentos |
| F5 | Baixa de títulos | Pagamentos e recebimentos em aberto |
| F6 | Preparar boleto | Recebimentos em aberto |

F5 e F6 apenas selecionam os títulos disponíveis. Escolha o documento e use o botão correspondente na janela de gestão para executar a operação.

## Cadastros básicos

Abra **Empresas**, **Clientes** ou **Fornecedores** pelo painel central ou pelo menu **Cadastros**. A janela mostra somente os registros da categoria escolhida.

![Cadastro de cliente com dois endereços e indicação do principal](docs/imagens/cadastro-enderecos.png)

- **Novo** abre uma ficha em branco. Informe nome ou razão social e documento. Empresas exigem CNPJ. Clientes e fornecedores aceitam CPF ou CNPJ.
- **Buscar** consulta nome, nome fantasia ou documento. Use o filtro de situação para incluir apenas ativos ou inativos.
- **Editar** ou um duplo clique permite alterar a ficha. Use **Salvar** para gravar ou **Cancelar** para voltar à consulta.
- **Inativar** preserva o cadastro e os vínculos financeiros. Selecione **Inativos** e clique em **Reativar** para voltar a usá-lo.

O mesmo documento pode ser cliente e fornecedor. O banco impede duplicidade na mesma categoria, inclusive entre inativos. O sistema verifica os dígitos de CPF e CNPJ localmente, incluindo o [CNPJ alfanumérico](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/perguntas-e-respostas/cnpj/cnpj-alfanumerico.pdf). A inscrição estadual é informativa. O cadastro de empresas ainda não separa os lançamentos financeiros por empresa.

Ao salvar, o sistema destaca o campo incorreto e mantém os dados e endereços em edição. A validação local dos dígitos não confirma a situação cadastral na Receita Federal.

Para bases antigas com dados de demonstração, execute [04_DOCUMENTOS_DEMO.sql](Data/04_DOCUMENTOS_DEMO.sql) após o script 02. A correção é opcional para novas instalações e preserva documentos já corrigidos.

### Endereços e consulta de CEP

1. Em **Novo** ou **Editar**, clique em **Adicionar**. Escolha Geral, Fiscal, Cobrança ou Entrega. É possível cadastrar várias entregas.
2. Ao completar oito dígitos, a tela consulta o ViaCEP em segundo plano usando ACBrCEP. A consulta envia apenas o CEP. Confira logradouro, bairro, município, UF e código IBGE. Informe número e complemento. Se o serviço falhar, preencha manualmente ou clique em **Consultar CEP**.
3. Clique em **Aplicar** para voltar à ficha. O primeiro endereço é o principal. Use **Tornar principal** para trocar a referência da grade. Ao remover o principal, o primeiro restante assume essa função.
4. **Salvar** grava a pessoa e os endereços em uma transação. **Cancelar** descarta as alterações pendentes. A remoção de um endereço é definitiva após salvar.

![Endereço de entrega preenchido pelo ACBrCEP](docs/imagens/consulta-cep.png)

A tabela `ENDERECOS` referencia `PESSOAS` e `MUNICIPIOS`. Cada município referencia uma UF em `ESTADOS`. As 27 UFs são carregadas na migração. Municípios são cadastrados conforme o uso. O código IBGE é opcional no preenchimento manual. A aplicação verifica o formato e a consistência com os registros locais.

### Atualização do Firebird

Com o ERP fechado e sem outras sessões usando as tabelas, faça um backup. Execute somente os passos pendentes, na ordem abaixo.

- Banco da v1.1.0 — aplique [02_CADASTROS.sql](Data/02_CADASTROS.sql) e depois [03_ENDERECOS.sql](Data/03_ENDERECOS.sql).
- Banco com a tabela `PESSOAS` já ampliada pelo script 02 — aplique o script 03.
- Após a migração 03 (inclusive em bases v1.2.0), execute uma única vez [05_PRODUTOS_TRIBUTACAO.sql](Data/05_PRODUTOS_TRIBUTACAO.sql). O script 04 é opcional e corrige apenas documentos de demonstração.

- Para pedidos de venda, aplique [07_PEDIDOS_VENDA.sql](Data/07_PEDIDOS_VENDA.sql) e depois [08_SITUACAO_PEDIDOS.sql](Data/08_SITUACAO_PEDIDOS.sql) uma única vez. Se o script 07 já foi aplicado, execute somente o 08. Os pedidos existentes começam como rascunhos.

Use o isql do Firebird com `-ch UTF8 -b -n`. O script 03 cria as tabelas, confirma o esquema e depois transfere os endereços preenchidos como principais antes de remover as colunas antigas. Se ocorrer erro, interrompa a atualização e restaure o backup antes de repetir a migração. O executável anterior exige o esquema antigo.

### Dependências da consulta de CEP

Inclua ACBrCEP e suas dependências no caminho de bibliotecas do Delphi. Para Win32, execute [PrepararOpenSSL.ps1](Source/PrepararOpenSSL.ps1) no PowerShell a partir da raiz do projeto. O script copia as bibliotecas de 32 bits fornecidas pelo ACBr para a pasta do executável. Ajuste `-Origem` para o caminho local e use `-Configuracao Release` para a versão de distribuição.

```powershell
.\Source\PrepararOpenSSL.ps1 -Origem 'C:\ACBr\DLLs\OpenSSL\3.1.3\x86'
```


## Produtos e tributação (v1.3.0)

O menu **Cadastros** abre quatro opções na mesma janela modal. Use o seletor **Cadastro** para alternar entre elas. Finalize ou cancele a edição antes de trocar de cadastro.

1. **Unidades de medida** — confira as siglas UN, KG e CX incluídas pelo script 05. Para incluir outra, use de um a seis caracteres alfanuméricos.
2. **Grupos tributários** — crie um grupo para os produtos que compartilham as mesmas regras.
3. **Produtos** — informe código, descrição, unidade, preço, origem, NCM e grupo. CEST e GTIN são opcionais. O sistema verifica o dígito do GTIN e impede duplicidade de código ou GTIN. Para retirar um item da consulta tributária, edite a situação para **Inativo**.
4. **Tributação** — selecione o grupo, o regime, a operação e as UFs de origem e destino. Informe CFOP, alíquota de ICMS e o campo habilitado pelo regime (CST ou CSOSN). A data final é inclusiva. Deixe-a vazia para vigência aberta. Encerre a regra anterior antes de criar outra com a mesma combinação.

Use **Buscar** ou Enter para filtrar, **Novo** para incluir e **Editar** ou duplo clique para alterar. Após salvar, a grade seleciona o registro gravado.

### Consulta de produtos

Ao selecionar um produto, confira a unidade, o preço de venda, a situação e o grupo tributário na ficha.

![Produto de Demonstração ativo com preço de R$ 150,00](docs/imagens/produtos.png)

### Consulta de regras tributárias

![Cadastro de regras tributárias com venda de SP para SP](docs/imagens/regras-tributarias.png)

Busque o CFOP **5102** para conferir a venda de SP para SP. A grade exibe a alíquota de ICMS como **18,00%** e a ficha mostra **18,00** no campo de edição.

A configuração cobre compras, vendas e respectivas devoluções nacionais. O cadastro verifica formatos e consistência interna. A conferência dos códigos com tabelas fiscais oficiais, o cálculo de impostos e a emissão de NF-e ficam fora desta versão.

A view `VW_PRODUTO_TRIBUTACAO` relaciona produtos ativos às regras de seu grupo. Para consultar a vigência de uma operação, use parâmetros com o tipo correspondente a cada coluna.

```sql
SELECT CFOP, CST, CSOSN, ALIQUOTA
FROM VW_PRODUTO_TRIBUTACAO
WHERE PRODUTO_ID = :PRODUTO AND REGIME = :REGIME AND OPERACAO = :OPERACAO
  AND UF_ORIGEM = :ORIGEM AND UF_DESTINO = :DESTINO
  AND INICIO <= :DATA_OPERACAO AND (FIM IS NULL OR FIM >= :DATA_OPERACAO)
```

### Dados de demonstração de produtos e tributação

Após o script 05, execute [06_PRODUTOS_TRIBUTACAO_DEMO.sql](Data/06_PRODUTOS_TRIBUTACAO_DEMO.sql) com `isql -ch UTF8 -b` apenas em bases de demonstração. Em **Cadastros → Produtos**, busque **PROD001** (Produto de Demonstração, UN, R$ 150,00). Em **Cadastros → Tributação**, busque **Mercadorias para Revenda** para conferir a venda SP → SP no regime normal, com início em 01/01/2026, CFOP 5102, CST 00 e ICMS de 18,00%. Os valores são ilustrativos.

O script reutiliza a unidade e o grupo. Se já houver produto com o mesmo código ou GTIN, preserva o cadastro existente. Se houver regra para a mesma combinação com vigência sobreposta, mantém a regra existente.

Em uma cópia de teste recém-migrada, execute [Teste_Produtos_Tributacao.sql](Data/Teste_Produtos_Tributacao.sql) pelo isql. Confira as nove mensagens de verificação. O script executa rollback dos dados de teste, mas os contadores de identidade podem avançar.

## Pedidos de venda (v1.4.0 em desenvolvimento)

Abra **Comercial → Pedidos de venda**, clique no botão do topo ou pressione **F7**. A janela é modal. Combine número ou nome do cliente, situação e período de emissão. Marque **Emissão de** para definir o início e **Emissão até** para definir o fim. Os limites são opcionais e inclusivos. Para pesquisar um dia, marque a mesma data nos dois campos. Clique em **Buscar** para aplicar ou em **Limpar** para voltar à lista completa.

Na consulta, a ficha mostra os dados em modo de leitura. O resumo conta produtos distintos e soma quantidades por unidade de medida. Duas linhas do mesmo produto com 2 UN e 3 UN representam um produto e 5 UN. A situação aparece por escrito e em cores, com orientação sobre as ações disponíveis.

1. Clique em **Novo pedido**, escolha um cliente ativo e confira a data de emissão.
2. Selecione um produto ativo. A tela sugere o preço atual do catálogo. Informe a quantidade (até três casas decimais) e o preço unitário (até duas) sem separador de milhar. Clique em **Adicionar** para incluir a linha.
3. Para ajustar uma linha, use duplo clique e depois **Aplicar**. **Remover** retira a linha da edição. **Descartar edição** abandona as mudanças do pedido.
4. Clique em **Salvar rascunho**. O pedido recebe um número e os preços ficam registrados nos itens. O total soma os subtotais arredondados individualmente para centavos.
5. **Confirmar pedido** bloqueia a edição. **Cancelar pedido** encerra um rascunho ou pedido confirmado e mantém o histórico. O cancelamento é definitivo.

A confirmação é comercial. Não há geração automática de título financeiro, baixa de estoque ou emissão de NF-e nesta etapa.

### Pedido de demonstração

Em uma base de demonstração, após os scripts 06, 07 e 08, execute [09_PEDIDO_VENDA_DEMO.sql](Data/09_PEDIDO_VENDA_DEMO.sql) com `isql -ch UTF8 -b`. O script cria um rascunho com a data de execução para CLIENTE EXEMPLO LTDA, com duas unidades de PROD001 a R$ 150,00 cada. O Firebird gera o número. Para localizar o pedido, use **Limpar** e filtre por **Rascunho**.

Mantenha o prefixo `[DEMO-PV-001]` na observação. O script usa esse marcador para preservar o pedido em reexecuções, inclusive após confirmação ou cancelamento.

### Rascunho, confirmação e cancelamento

As confirmações usam **Sim** e **Não**, com **Não** selecionado por padrão. Algumas capturas são anteriores à tradução dos botões.

**Rascunho.** O filtro de emissão localiza o pedido nº 1. Confira as duas unidades de PROD001 a R$ 150,00 cada. Use **Editar** para corrigir o pedido antes de confirmar.

![Pedido em rascunho com filtro de emissão e total de R$ 300,00](docs/imagens/pedido-rascunho.png)

**Confirmação.** Clique em **Confirmar pedido**. O aviso informa que os itens ficarão bloqueados. Escolha **Sim** para prosseguir ou **Não** para manter o rascunho.

![Aviso de bloqueio da edição ao confirmar o pedido](docs/imagens/pedido-confirmacao.png)

**Pedido confirmado.** A situação aparece em verde na ficha. Os botões **Editar** e **Confirmar pedido** ficam desabilitados. Os itens e o total de R$ 300,00 permanecem disponíveis para consulta.

![Pedido confirmado com duas unidades e edição bloqueada](docs/imagens/pedido-confirmado.png)

**Cancelar pedido.** Confira o número exibido antes de prosseguir. Escolha **Não** para manter o pedido como está ou **Sim** para cancelá-lo definitivamente.

![Aviso de cancelamento definitivo do pedido nº 1](docs/imagens/pedido-cancelamento.png)

**Pedido cancelado.** A ficha mostra **CANCELADO** em vermelho e fica disponível apenas para consulta. O histórico preserva as duas unidades de PROD001 a R$ 150,00 cada, com total de R$ 300,00.

![Pedido cancelado com os itens preservados e as ações de edição, confirmação e cancelamento desabilitadas](docs/imagens/pedido-cancelado.png)

**Teste manual** — adicione duas unidades de PROD001 a R$ 150,00 e uma segunda linha de 1,5 unidade a R$ 9,99. Confira R$ 314,99, salve e pesquise pelo número. Confirme o pedido, confira o bloqueio de edição e teste o cancelamento apenas em uma base de demonstração.

Para testes de banco, use uma cópia com cliente ativo e PROD001 ativo. Execute [Teste_Pedidos_Venda.sql](Data/Teste_Pedidos_Venda.sql) e [Teste_Situacao_Pedidos.sql](Data/Teste_Situacao_Pedidos.sql). Os resultados esperados são duas linhas de itens somando 314,99 no primeiro teste e nove cenários no segundo. Ambos executam rollback, mas a sequência de IDs pode avançar.

## Gestão de contas a pagar e a receber

### 1. Consultar os títulos

Selecione uma linha para conferir o valor original, os juros e o total atualizado no rodapé. Para limitar a consulta por vencimento, marque a caixa de cada data que deseja usar e clique em **Buscar**.

![Consulta geral com a NF-1001 vencida e a FAT-502 a vencer](docs/imagens/abertos.png)

### 2. Planejar pagamentos

Selecione **A pagar** e **A vencer** e clique em **Buscar**. A fatura FAT-502 vence em 28/12/2026. Como ainda está no prazo, o total permanece em R$ 850,50.

![Filtro de contas a pagar com a fatura do fornecedor e juros de R$ 0,00](docs/imagens/pagar.png)

### 3. Conferir recebimentos em atraso

Combine **A receber** e **Vencido**. Na NF-1001, cinco dias de atraso a 0,33% de juros simples por dia acrescentam R$ 24,75 aos R$ 1.500,00 originais. O total atualizado é **R$ 1.524,75**.

![Conta a receber vencida com juros e total atualizado no rodapé](docs/imagens/receber.png)

### 4. Preparar um boleto

Com um título a receber em aberto, clique em **Preparar boleto**. O ACBrValidador utiliza o CPF ou CNPJ da pessoa vinculada ao título. A imagem abaixo ilustra um teste com um documento inválido. Os dados iniciais corrigidos têm dígitos verificadores válidos.

![Aviso do ACBrValidador sobre o CNPJ de teste](docs/imagens/boleto.png)

O ACBrBoleto carrega o título em memória pelo **valor original** de R$ 1.500,00. Essa etapa ainda não emite nem registra o boleto no banco.

![Confirmação do carregamento da NF-1001 no ACBrBoleto pelo valor original](docs/imagens/titulo.png)

### 5. Confirmar ou cancelar a baixa

Clique em **Baixar título** e confira o documento, a pessoa e o total. Escolha **Não** para cancelar ou **Sim** para gravar a data atual, os juros, o valor pago e a situação em uma única transação. Se a atualização falhar, a aplicação desfaz a transação.

![Confirmação da baixa da NF-1001 por R$ 1.524,75](docs/imagens/baixa.png)

### 6. Consultar um título baixado

Na linha com situação **Baixado**, o rodapé mostra o **Valor pago** registrado. Os botões de baixa e de preparo de boleto ficam desabilitados. Para localizar apenas títulos liquidados, escolha **Baixado** no filtro de situação e clique em **Buscar**.

![Exemplo de título baixado com o valor pago e as ações desabilitadas](docs/imagens/consulta.png)

## Como executar no Windows

1. Instale o Delphi 13 com FireDAC, o servidor Firebird local e o cliente Firebird compatível com a arquitetura do executável. Disponibilize os componentes ACBrBoleto e ACBrValidador no Delphi.
2. Crie um banco Firebird vazio em `Data/ERP_FINANCEIRO.FDB` com charset UTF8. Execute [01_ESTRUTURA_INICIAL.sql](Data/01_ESTRUTURA_INICIAL.sql) uma única vez, confirme a transação e aplique os scripts 02, 03, 05, 07 e 08 conforme a seção de atualização do Firebird.
3. Crie `config.ini` na raiz do projeto, ao lado do README, em UTF-8. Preencha o modelo abaixo com as credenciais locais. O Git ignora arquivos INI. Mantenha o arquivo privado, pois a senha fica em texto simples. Sem as chaves de login, o programa usa `ERP_FB_USER` e `ERP_FB_PASSWORD`. A variável `ERP_FB_DATABASE` tem prioridade sobre a chave opcional `Database` (caminho absoluto).

   ```ini
   [Firebird]
   User_Name=seu_usuario
   Password=sua_senha
   ```
4. Abra [ERPFinanceiro.dproj](Source/ERPFinanceiro.dproj), selecione Win32 e execute com F9. O caminho padrão pressupõe o executável em `Source/Win32/Debug` ou `Source/Win32/Release`.

## Teste com os dados de exemplo

Se a baixa ocorrer no dia da criação dos dados, confira estes resultados esperados.

| Documento | Operação | Valor original | Juros | Total |
|---|---|---:|---:|---:|
| NF-1001 | Receber, 5 dias de atraso | R$ 1.500,00 | R$ 24,75 | R$ 1.524,75 |
| FAT-502 | Pagar, a vencer | R$ 850,50 | R$ 0,00 | R$ 850,50 |
