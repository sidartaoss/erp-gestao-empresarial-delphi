# ERP Delphi v2.10.1 • Demonstração Win32

## Pacote interno

Use [parecer atualizado](AVISOS-TERCEIROS.md), [guia rápido](LEIA-ME-DEMO.md) e [roteiro de aceitação](maquina-limpa.md). Após recompilar Demo Win32 na IDE, execute em PowerShell 7 na raiz:

    ./Scripts/EmpacotarDemo.ps1 -ArquivoFirebird ./Bin/Auditoria/Firebird.zip

Sem o parâmetro, o script baixa o Firebird da versão fixada. A montagem cria outra base em Bin, inclui o catálogo adicional de Data/Seeds/CatalogoDemo.sql, verifica a arquitetura e o marcador do EXE, escreve o manifesto e compara o conteúdo extraído. O resultado fica em Bin/Pacotes, fora do Git. O banco do desenvolvedor permanece intacto.

O pacote interno foi recriado após a recompilação e os arquivos extraídos passaram na verificação de integridade e no teste SQL. Para validar a recompilação, abra a prévia do pedido 2, gere o DANFE, feche e abra o DANFE pela Central. As chaves devem coincidir na mesma sessão enquanto o pedido, o emitente e os dados fiscais forem os mesmos. Gere nova prévia e confirme que a Central acompanha a última. Repita as suítes DUnitX antes de substituir o candidato.

## Preparação local

1. Use Windows, Delphi 13 com ACBr configurado e uma pasta local gravável. Feche o ERP. Na raiz, execute em PowerShell 7 `./Scripts/PrepararDemo.ps1`. Para outra instalação, passe `-ACBr D:\ACBr`. Para uso offline, passe `-ArquivoFirebird caminho\Firebird.zip` com o ZIP oficial Win32 abaixo.
2. Abra ou recarregue `Source/ERPFinanceiro.dproj` no Delphi. Selecione **Demo / Win32** e **Project → Build ERPFinanceiro**. Debug e Release continuam destinados ao ambiente convencional.
3. Execute `Source\Win32\Demo\ERPFinanceiro.exe`. Confira o título DEMONSTRAÇÃO e o rodapé Firebird Embedded. Use apenas dados fictícios. Não copie config.ini, certificados, bancos externos, arquivos de clientes ou ferramentas administrativas.
4. Teste cadastro, pedido, baixa parcial e estorno. Confira que a consulta de CEP exige preenchimento manual, que boleto está bloqueado e que apenas simulações fiscais locais estão disponíveis. Valide a prévia XML, XSD e o PDF em Data\PDF em Windows sem Firebird instalado.
5. Em Ajuda, abra o [assistente de IA](https://assistente-ia-suporte-erp.streamlit.app/). O ERP abre uma URL fixa no navegador, sem anexar registros ou credenciais. O assistente requer internet e usa o manual v2.10.0, que descreve também operações indisponíveis na Demo. Com IA ativada, perguntas e trechos do manual podem ser enviados à Groq. Não insira informações pessoais.

## Isolamento e recuperação

O símbolo ERP_DEMO seleciona o modo na compilação. A conexão ignora config.ini e ERP_FB_*, exige o cliente local, o plugin Engine12, uma base em Data\ERP_DEMO.FDB e a marca ERP-DEMO-2.10.1 com protocolo de rede nulo. O preparo cria uma base nova pelos scripts 01 a 17. Não exige serviço Firebird ou senha externa. A conta interna SYSDBA tem acesso amplo. A marca previne enganos, não autentica arquivos. Quem controla a pasta pode modificar a base ou substituir DLLs. Use diretório privado e componentes confiáveis.

As edições persistem. Para recomeçar, feche a aplicação, preserve a pasta Demo inteira em outro local e repita a preparação e compilação. A preparação recusa sobrescrever Data. Bin\Preparacao-* contém cópias temporárias de trabalho, inclusive ferramentas do ZIP original. Exclua essas pastas da distribuição. Também exclua DCUs e símbolos de depuração.

## Auditoria de dependências e licenças

Inventário da preparação local. A distribuição pública de binários permanece pendente.

| Componente | Evidência e providência antes de distribuir |
| --- | --- |
| Delphi 13 Community Edition, RTL, VCL e FireDAC | Conferir [elegibilidade CE](https://www.embarcadero.com/products/delphi/starter/faq), inclusive o limite de receita de US$ 5.000 e as condições da organização. Revisar radstudio_license_pt.rtf e radstudio_deploy_en.htm da instalação. Usar banco local. Não incluir IDE ou compilador. |
| [Firebird 3.0.14.33856 Win32](https://github.com/FirebirdSQL/firebird/releases/tag/v3.0.14) | fbclient, engine12, fbintl e ib_util do ZIP original. O preparo copia IPLicense.txt e IDPLicense.txt. Conservar avisos e referência ao código-fonte correspondente conforme [licenças Firebird](https://firebirdsql.org/manual/qsg2-firebird-licenses.html). firebird.conf restringe provedores a Engine12. |
| Bibliotecas do ZIP Firebird | ICU 52.1, zlib 1.3.2, msvcp100 e msvcr100 10.0.40219.325. Conferir avisos ICU e zlib e direitos de redistribuição do runtime Microsoft Visual C++ 2010. As licenças do motor não cobrem automaticamente esses arquivos. |
| [ACBr](https://projetoacbr.com.br/) | CEP, Boleto, Validador, NF-e e impressão. Cabeçalho ACBrNFe.pas indica LGPL 2.1 ou posterior. Verificar Doctos/LICENSE.TXT, fixar revisão e conferir exceções, fontes, possibilidade de religação e avisos aplicáveis a cada unidade, inclusive FPDF. Recursos desativados podem continuar vinculados ao EXE. |
| XML x86 de ACBr/DLLs/LibXml2 | libxml2 2.9.10, libiconv 1.14, libxslt e libexslt sem versão no recurso Windows. Verificar licenças MIT e LGPL conforme a origem de cada compilação, avisos, compatibilidade e atualizações antes de publicar. |
| Schemas NF-e 4.00 e MSXML | XSD da árvore ACBr/Exemplos/ACBrDFe/Schemas/NFe. Confirmar origem, revisão e permissão de redistribuição. MSXML é componente do Windows. |
| OpenSSL | O preparo não copia as DLLs da configuração de desenvolvimento. Verificar carregamento indireto do ACBr em máquina limpa antes de decidir se são necessárias. |
| Código do ERP | Confirmar titularidade e termos de distribuição do projeto e revisar dados de exemplo. Nenhuma licença nova é concedida por este inventário. |

### SHA-256 dos arquivos inspecionados

O script confere o ZIP antes de extrair. Os hashes XML identificam a cópia local auditada e devem ser comparados novamente antes de distribuir.

```text
ce79bdfe00c582590c22d82b6a8261f308e2890de0f53e435d5a6b1588679282  Firebird-3.0.14.33856-0-Win32.zip
282A135B3E6A9AF8475EBF55C2734C8F89219279AA251FD6882AE11666F1CCF7  libexslt.dll
F5AC23A5BDE011C2EF803D40712726BCD4AC4748A9243904C1792FCB6FC76E3E  libiconv.dll
B7E9E155320393311F6E7BB95B5C501E2967E6615F4647241FF378B75F8A9470  libxml2.dll
F49A0661B1EC26A028A1CC8E0F472A3620F07AFBFF0B45DCEA60406518ED6125  libxslt.dll
```

## Verificação

Execute `./Tests/TestarDemo.ps1` com os mesmos parâmetros opcionais de preparação. O teste verifica o XML do projeto, rejeição de hash incorreto, preservação de base existente quando presente e criação isolada com isql Win32. VerificarDemo.sql exige protocolo local, dados em quatro tabelas, escrita e rollback. Para testar o bloqueio de base incorreta, use uma cópia descartável sem o arquivo FDB e confirme a interrupção na abertura. Nunca utilize uma base real nesse teste.

A validação por isql não exercita a conexão FireDAC, os formulários VCL ou a abertura do navegador. Execute também a suíte DUnitX recompilada e o roteiro acima antes da entrega.
