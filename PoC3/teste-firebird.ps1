param([Parameter(Mandatory)][string]$Isql)
$ErrorActionPreference='Stop'
$dir=Join-Path $PSScriptRoot '..\.lab'
New-Item -ItemType Directory -Force $dir | Out-Null
$db=Join-Path (Resolve-Path $dir) ("teste-"+[guid]::NewGuid()+".fdb")
$sql=@"
CREATE DATABASE '$db' USER 'SYSDBA' PASSWORD 'masterkey';
CREATE TABLE PESSOAS(ID INTEGER PRIMARY KEY, TIPO CHAR(1), ATIVO CHAR(1), NOME_RAZAO VARCHAR(60));
CREATE TABLE PRODUTOS(ID INTEGER PRIMARY KEY, ATIVO SMALLINT);
COMMIT;
INPUT '$PSScriptRoot\..\Data\Migrations\07_PEDIDOS_VENDA.sql';
INPUT '$PSScriptRoot\..\Data\Migrations\08_SITUACAO_PEDIDOS.sql';
INPUT '$PSScriptRoot\vinculos.sql';
INSERT INTO PESSOAS VALUES (1,'C','S','Demo A');
INSERT INTO PESSOAS VALUES (2,'C','S','Demo B');
INSERT INTO PRODUTOS VALUES(1,1);
INSERT INTO PEDIDOS_VENDA(ID,CLIENTE_ID,EMISSAO) VALUES(125,1,DATE '2026-12-21');
INSERT INTO PEDIDOS_VENDA_ITENS(PEDIDO_ID,SEQUENCIA,PRODUTO_ID,QUANTIDADE,PRECO_UNITARIO) VALUES(125,1,1,2,750);
UPDATE PEDIDOS_VENDA SET SITUACAO='CONFIRMADO' WHERE ID=125;
COMMIT;
INPUT '$PSScriptRoot\cenarios.sql';
INSERT INTO POC3_TELEGRAM VALUES(7000000001,1,1);
INSERT INTO POC3_TELEGRAM VALUES(7000000002,2,1);
INSERT INTO POC3_TELEGRAM VALUES(7000000003,1,0);
COMMIT;
SET LIST ON;
SET TRANSACTION READ ONLY;
"@
$source=Get-Content "$PSScriptRoot\PedidoRepository.pas" -Raw
$query=([regex]::Matches(($source.Split('Q.SQL.Text :=')[1].Split(';')[0]),"'([^']+)'") | ForEach-Object {$_.Groups[1].Value}) -join ''
foreach($id in 1,2,3,4,5){
 $num=if($id -eq 5){126}else{125}
 $user=if($id -eq 5){7000000001}else{7000000000L+$id}
 $sql+=[Environment]::NewLine+"SELECT $id AS CASO, COUNT(*) AS QTD, MAX(TOTAL) AS VALOR, MAX(SITUACAO) AS ESTADO FROM ("+$query.Replace(':pedido',"$num").Replace(':usuario',"$user")+ ") D;"
}
$sql | & $Isql -b -q | Tee-Object -Variable result | Out-Host
if($LASTEXITCODE){throw 'isql'}
$out=$result -join ' '
if($out -notmatch 'CASO\s+1\s+QTD\s+1\s+VALOR\s+1500.00\s+ESTADO\s+CONFIRMADO' -or [regex]::Matches($out,'QTD\s+0').Count -ne 4){throw 'Falha de isolamento'}
Write-Output $db
