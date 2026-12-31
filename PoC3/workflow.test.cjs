const test=require('node:test'), assert=require('node:assert/strict');
const w=require('./pedidos.json');
const input=new Function('$json',w.nodes[1].parameters.jsCode);
const output=new Function('$json','$',w.nodes[4].parameters.jsCode);
const msg={chat:{id:7000000001,type:'private'},from:{id:7000000001,is_bot:false},text:'/pedido 125'};
const parse=message=>input({body:{message}});
const reply=(statusCode,body)=>output({statusCode,body},()=>({first:()=>parse(msg)[0]}))[0].json;
test('exportacao reproduzivel',()=>assert.deepEqual(w,require('./workflow.cjs').workflow));
test('identidade pelo remetente privado',()=>assert.equal(parse(msg)[0].json.usuario,7000000001));
test('grupo, bot ou chat divergente',()=>{
 for(const change of [{chat:{...msg.chat,type:'group'}},{from:{...msg.from,is_bot:true}},{chat:{...msg.chat,id:9}}])
  assert.deepEqual(parse({...msg,...change}),[]);
});
test('entrada fora do contrato nao chama API',()=>{
 for(const text of ['/pedido 0','/pedido -1','/pedido 2147483648','/pedido 125 2','/pedido 1 OR 1=1','/start'])
  assert.equal(parse({...msg,text})[0].json.pedido,0);
});
test('valor e data brasileiros',()=>{
 const r=reply(200,{pedido:125,emissao:'2026-12-21',situacao:'CONFIRMADO',total:1500});
 assert.equal(r.usuario,msg.from.id);
 assert.match(r.texto,/21\/12\/2026.*CONFIRMADO.*1\.500,00/s);
});
test('falhas ou pedido divergente nao revelam dados',()=>{
 for(const status of [200,401,404,503,undefined])
  assert.doesNotMatch(reply(status,{pedido:999,erro:'SEGREDO',total:1500,situacao:'CONFIRMADO',emissao:'2026-12-21'}).texto,/999|SEGREDO|CONFIRMADO/);
});
