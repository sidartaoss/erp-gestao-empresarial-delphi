# Aceitação em Windows limpo

Use VM Windows 10/11 x64 sem Delphi, ACBr, Firebird ou variáveis ERP_FB_*. Registre a versão do Windows. Faça um snapshot. Use uma conta comum. Transfira só o ZIP e o hash. Mantenha as proteções do Windows ativas. Registre qualquer aviso de editor desconhecido. Não libere uma versão que exija desativar proteções.

1. Compare Get-FileHash do ZIP com o SHA-256 fornecido separadamente. Desconecte a rede e extraia tudo em uma pasta local vazia com espaços. Não execute dentro do ZIP.
2. Abra ERPFinanceiro.exe e confira a versão 2.10.1, DEMONSTRAÇÃO e Firebird Embedded. Não deve pedir instalação, senha ou elevação. Siga os passos 1 a 4 do LEIA-ME. Confira as três parcelas e o saldo do pedido após baixar R$ 100,00 na primeira (R$ 950,00) e após estornar (R$ 1.050,00). Feche e reabra para verificar persistência e histórico.
3. Confira CEP manual, boleto bloqueado e botões de transmissão, consulta, status e cancelamento fiscal inativos. Compare os 44 dígitos da chave entre XML e PDF. Se não houver leitor associado, confira Data/PDF e abra o PDF no Edge. Verifique também o DANFE pela Central Fiscal. Registre diferenças de chave entre prévias independentes.
4. Com o ERP fechado, extraia duas cópias novas. Na primeira renomeie Data/ERP_DEMO.FDB para ERP_DEMO.FDB.bak. Na segunda renomeie Firebird/plugins/engine12.dll para engine12.dll.bak. Ambas devem recusar a abertura. Nunca substitua a base por dados reais.
5. Reconecte a rede e use o passo 5 do guia na cópia original. Confirme a URL sem parâmetros e uma resposta com fonte. Teste também sem IA.
6. Registre hash, data, Windows, resultado por etapa, caminhos das DLLs e capturas sem dados pessoais. Se faltar uma DLL, anote o nome exato e corrija o pacote na origem. Não copie bibliotecas avulsas da internet. Repita em snapshot limpo após qualquer alteração do ZIP.
