# Publicação do portal

Abra [a página local](../portal/index.html) no navegador. Os caminhos das imagens, do CSS e do JavaScript são relativos ao diretório do portal.

1. No repositório do ERP, abra **Settings → Pages → Build and deployment** e selecione **GitHub Actions** em **Source**.
2. Integre a branch `feature/portal-demonstracao` à `main`. O fluxo [Portal no GitHub Pages](../.github/workflows/pages.yml) envia somente a pasta `portal/`.
3. Acompanhe o deploy em **Actions**. Se necessário, execute **Run workflow** na `main`.
4. Abra https://sidartaoss.github.io/erp-gestao-empresarial-delphi/ e confira as cinco abas, a ampliação das imagens, os links do assistente e as evidências de testes.

As imagens do ERP foram copiadas de `docs/imagens`. A imagem do assistente veio de [historico.png na PoC 1](https://github.com/sidartaoss/assistente-ia-suporte-erp/blob/v1.1.1/docs/imagens/cloud/historico.png). Ao trocar capturas, confira se contêm apenas dados de demonstração e preserve os nomes em `portal/assets`. Atualize os números com a versão e o contexto de cada execução.

[Referência do GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
