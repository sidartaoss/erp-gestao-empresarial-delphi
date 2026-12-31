// Uso exclusivo em laboratorio. Nao usa credenciais da instancia normal.
const fs=require('node:fs'), path=require('node:path'), http=require('node:http');
const {spawn}=require('node:child_process');
const assert=require('node:assert/strict');
const {workflow:w}=require('./workflow.cjs');
const cli=path.resolve(process.argv[2]);
const dir=path.resolve(__dirname,'../.lab');
const inherited=Object.fromEntries(Object.entries(process.env).filter(([key])=>
 !/^(N8N_|DB_|WEBHOOK_URL|EXECUTIONS_|QUEUE_|POC3_)/i.test(key)));
const env={...inherited,N8N_USER_FOLDER:path.join(dir,'n8n'),N8N_DIAGNOSTICS_ENABLED:'false',
 N8N_VERSION_NOTIFICATIONS_ENABLED:'false',N8N_TEMPLATES_ENABLED:'false',
 N8N_RUNNERS_BROKER_PORT:'18319',N8N_PORT:'18318',N8N_LISTEN_ADDRESS:'127.0.0.1'};
fs.mkdirSync(env.N8N_USER_FOLDER,{recursive:true});
const id='poc3lab123456789';
function run(...args){
 return new Promise((resolve,reject)=>{
  const child=spawn(process.execPath,[cli,...args],{cwd:dir,env,stdio:['ignore','pipe','pipe']});
  let out='';
  for(const stream of [child.stdout,child.stderr])stream.on('data',b=>out+=b);
  child.on('error',reject);
  child.on('exit',code=>code===0?resolve(out):reject(Error(out.slice(-1500))));
 });
}
async function main(){
 w.id=id;
 const msg={body:{message:{chat:{type:'private',id:7000000001},from:{id:7000000001,is_bot:false},text:'/pedido 125'}}};
 w.nodes[0]={...w.nodes[0],type:'n8n-nodes-base.manualTrigger',typeVersion:1,parameters:{}};
 w.nodes[1].parameters.jsCode='const msg='+JSON.stringify(msg)+';'+w.nodes[1].parameters.jsCode.replace('$json','msg');
 w.nodes[3].parameters.authentication='none';
 w.nodes[3].parameters.url=w.nodes[3].parameters.url.replace('18303','18304');
 w.nodes[5]={...w.nodes[5],type:'n8n-nodes-base.noOp',typeVersion:1,parameters:{}};
 fs.writeFileSync(path.join(dir,'flow.json'),JSON.stringify(w));
 if(!process.argv.includes('--importado'))await run('import:workflow','--input=flow.json');
 if(process.argv.includes('--falha')){
  const result=await run('execute','--id='+id,'--rawOutput');
  const parsed=JSON.parse(result.slice(result.indexOf('{\n'),result.lastIndexOf('}')+1));
  const steps=parsed.data.resultData.runData;
  assert.equal(parsed.status,'success');
  assert(steps.Consultar[0].data.main[0][0].json.error);
  assert.equal(steps.Responder[0].data.main[0][0].json.texto,'Serviço indisponível. Tente novamente mais tarde.');
  console.log('n8n OK: API sem listener, resposta de contingencia');
 }
 let ok=false;
 const server=http.createServer((req,res)=>{
  ok=req.url==='/api/v1/pedidos/125/status' && req.headers['x-telegram-user-id']==='7000000001';
  res.writeHead(ok?200:400,{'Content-Type':'application/json'});
  res.end(JSON.stringify({pedido:125,situacao:'CONFIRMADO',emissao:'2026-12-21',total:1500}));
 });
 await new Promise((resolve,reject)=>server.on('error',reject).listen(18304,'127.0.0.1',resolve));
 try{
  const result=await run('execute','--id='+id,'--rawOutput');
  fs.writeFileSync(path.join(dir,'exec.log'),result);
  assert(ok && result.includes('1.500,00') && result.includes('21/12/2026'),'Verificar .lab/exec.log');
  console.log('n8n OK: usuario, URL, data e total');
 }finally{server.close();}
}
main().catch(e=>{console.error(e.message);process.exitCode=1});
