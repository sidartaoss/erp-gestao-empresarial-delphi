const fs=require('node:fs');
const path=require('node:path');
function validar(){
 const m=$json.body?.message;
 if(!m || m.chat?.type!=='private' || m.from?.is_bot!==false ||
   !Number.isSafeInteger(m.from.id) || m.from.id<=0 || m.chat.id!==m.from.id)return [];
 const match=/^\/pedido +([1-9]\d{0,9})$/.exec(String(m.text||'').trim());
 const pedido=match && Number(match[1])<=2147483647 ? Number(match[1]):0;
 return [{json:{usuario:m.from.id,pedido,texto:'Use /pedido 125 para consultar seu pedido.'}}];
}
function formatar(){
 const {usuario,pedido}=$('Validar').first().json;
 const {statusCode,body:p}=$json;
 let texto='Serviço indisponível. Tente novamente mais tarde.';
 if(statusCode===404) texto='Pedido indisponível para consulta.';
 if(statusCode===200 && p?.pedido===pedido &&
   ['CONFIRMADO','CANCELADO','RASCUNHO'].includes(p.situacao) &&
   /^\d{4}-\d\d-\d\d$/.test(p.emissao) && Number.isFinite(p.total)){
   const valor=p.total.toLocaleString('pt-BR',{style:'currency',currency:'BRL'});
   texto=['Pedido '+pedido,'Emissão: '+p.emissao.split('-').reverse().join('/'),
     'Situação: '+p.situacao,'Total: '+valor].join('\n');
 }
 return [{json:{usuario,texto}}];
}
const code=fn=>({jsCode:fn.toString().slice(fn.toString().indexOf('{')+1,-1).replace(/\r\n?/g,'\n')});
const nodes=[];
function add(name,type,typeVersion,position,parameters,extra={}){
 nodes.push({name,id:'p3-'+nodes.length,type:'n8n-nodes-base.'+type,typeVersion,position,parameters,...extra});
}
add('Telegram privado','webhook',2,[0,0],{httpMethod:'POST',path:'poc3-pedidos',authentication:'headerAuth',responseMode:'onReceived',options:{}},{webhookId:'poc3-pedidos'});
add('Validar','code',2,[220,0],code(validar));
add('Comando','if',2.2,[440,0],{conditions:{options:{version:2,typeValidation:'strict',caseSensitive:true},conditions:[{id:'valido',leftValue:'={{ $json.pedido }}',rightValue:0,operator:{type:'number',operation:'gt'}}],combinator:'and'},options:{}});
add('Consultar','httpRequest',4.2,[660,-80],{
 url:'=http://127.0.0.1:18303/api/v1/pedidos/{{$json.pedido}}/status',
 authentication:'genericCredentialType',genericAuthType:'httpHeaderAuth',
 sendHeaders:true,headerParameters:{parameters:[{name:'X-Telegram-User-Id',value:'={{ String($json.usuario) }}'}]},
 options:{timeout:5000,redirect:{redirect:{followRedirects:false}},response:{response:{fullResponse:true,neverError:true,responseFormat:'json'}}}
},{onError:'continueRegularOutput'});
add('Formatar','code',2,[880,-80],code(formatar));
add('Responder','telegram',1.2,[1100,0],{resource:'message',operation:'sendMessage',chatId:'={{ $json.usuario }}',text:'={{ $json.texto }}',additionalFields:{appendAttribution:false}});
const connections={};
for(const [from,...outs] of [['Telegram privado','Validar'],['Validar','Comando'],['Comando','Consultar','Responder'],['Consultar','Formatar'],['Formatar','Responder']]){
 connections[from]={main:outs.map(node=>[{node,type:'main',index:0}])};
}
const workflow={name:'PoC 3 | Consulta privada de pedidos',active:false,nodes,connections,settings:{executionOrder:'v1',saveDataSuccessExecution:'none',saveDataErrorExecution:'none',saveManualExecutions:false}};
module.exports={validar,formatar,workflow};
if(require.main===module)fs.writeFileSync(path.join(__dirname,'pedidos.json'),JSON.stringify(workflow,null,2)+'\n');
