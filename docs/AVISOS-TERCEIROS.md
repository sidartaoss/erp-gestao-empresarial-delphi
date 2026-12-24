# Inventário e parecer de distribuição • 2.10.1 Win32

**Resultado da auditoria documental: uso interno para teste. Distribuição pública pendente.** O inventário registra o ambiente local e os componentes preparados. Não há comprovação de todos os direitos necessários para entregar os binários a terceiros.

| Item | Evidência e decisão |
| --- | --- |
| Delphi 13 CE, RTL, VCL, FireDAC | Verificados radstudio_license_en.rtf e radstudio_deploy_en.htm da instalação Studio 37.0. Confirmar elegibilidade do titular segundo o contrato, incluindo renda aplicável, limite de US$ 5.000 e tamanho da equipe. O cenário é banco local. Nenhum BPL ou compilador incluído. [FAQ CE](https://www.embarcadero.com/products/delphi/starter/faq) |
| Firebird 3.0.14.33856 | Cliente e motor originais do [ZIP Win32](https://github.com/FirebirdSQL/firebird/releases/tag/v3.0.14), com IPL e IDPL em Firebird. Configuração local limitada a Engine12. [Fontes](https://github.com/FirebirdSQL/firebird/tree/v3.0.14). |
| ICU 52.1 e zlib 1.3.2 | Avisos em Licencas/ICU52.txt e zlib.txt, obtidos do [ICU 52.1](https://github.com/unicode-org/icu/blob/release-52-1/icu4c/license.html) e [zlib](https://github.com/madler/zlib/blob/v1.3.2/LICENSE). |
| Microsoft Visual C++ 2010 | msvcp100 e msvcr100 10.0.40219.325 vieram no ZIP oficial Firebird. Falta prova do direito de redistribuir essas cópias. Antes de publicar, comprovar autorização ou retirar ambas e validar um pré-requisito instalado por canal autorizado. |
| ACBr | Checkout SVN local r49858. Cabeçalho ACBrNFe.pas declara LGPL 2.1 ou posterior. [Projeto](https://projetoacbr.com.br/). Texto em Licencas/LGPL-2.1.txt. A revisão local não comprova quais DCUs entraram no executável. Antes de distribuir, documentar a compilação, fontes correspondentes, alterações e forma de religação, ou autorização aplicável, conforme [seção 6](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html#section6). |
| FPDF Pascal | Aviso do cabeçalho ACBr_fpdf.pas reproduzido em Licencas/FPDF-Pascal.txt. [Origem](https://github.com/Projeto-ACBr-Oficial/FPDF-Pascal). |
| XML | [libxml2 2.9.10](https://github.com/GNOME/libxml2/blob/v2.9.10/Copyright) e [avisos libxslt e libexslt](https://github.com/GNOME/libxslt/blob/v1.1.34/Copyright) em Licencas. A referência 1.1.34 é apenas a origem do aviso. Confirmar versões e fontes das duas DLLs XSLT, que não declaram versão. Para [libiconv](https://www.gnu.org/software/libiconv/) 1.14 confirmar origem, avisos e fornecer fontes correspondentes segundo a licença aplicável. Conferir atualizações de segurança antes de liberar. |
| XSD NF-e | 207 schemas locais da pasta de exemplos do ACBr. Confirmar permissão para distribuir o conjunto e suas dependências. MSXML pertence ao Windows. OpenSSL não incluído. |
| ERP e dados | Sem licença geral de redistribuição identificada na raiz. Confirmar titularidade e direitos dos recursos antes de publicar. Base criada do zero com exemplos. PDF, XML de usuários, certificados e banco de homologação não integram o pacote. O serviço web é acessado por link. |

O manifesto SHA256SUMS.txt identifica os arquivos desta montagem. Preserve os avisos. Não use este inventário como concessão de licença.
