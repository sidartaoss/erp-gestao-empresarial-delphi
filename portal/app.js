const $ = id => document.getElementById(id);
const slides = [
  ['Comercial','demo-pedido','Pedido de venda','Duas unidades de R$ 150 e três de R$ 250 somam R$ 1.050. O pedido 4 foi confirmado e gerou três parcelas de R$ 350.'],
  ['Financeiro','demo-estorno','Estorno rastreável','A baixa de R$ 100 reduziu a primeira parcela de R$ 350 para R$ 250. O estorno recuperou o saldo inicial e preservou a justificativa e o vínculo com a baixa.'],
  ['Fiscal','demo-xml','Prévia de NF-e','No pedido 2, a prévia permite conferir a estrutura XML e simular rejeições localmente, sem assinatura ou transmissão. O documento não tem valor fiscal.'],
  ['Cadastros','produtos','Cadastro de produtos','O cadastro reúne as informações comerciais e fiscais do produto usadas nos pedidos e na preparação da NF-e.'],
  ['Assistente IA','historico','Suporte com fontes','Uma pergunta sobre o histórico financeiro retorna o caminho no ERP e uma referência ao manual. O usuário pode conferir a fonte na própria conversa.']
];
let current=0;
const buttons=slides.map(([name],i)=>{
  const btn=document.createElement('button');
  btn.textContent=name;
  btn.onclick=()=>show(i);
  $('tabs').append(btn);
  return btn;
});
function show(index){
  current=(index+slides.length)%slides.length;
  const [name,file,title,text]=slides[current];
  buttons.forEach((b,i)=>b.setAttribute('aria-pressed',i===current));
  $('shot').src='assets/'+file+'.png';
  $('shot').alt=name+' — '+title;
  $('title').textContent=title;
  $('caption').textContent=text;
  $('count').textContent='0'+(current+1)+' / 05   ·   '+name.toUpperCase();
  $('more').href=current===4?'#ia':'https://github.com/sidartaoss/erp-gestao-empresarial-delphi#readme';
  $('more').textContent=current===4?'Conhecer o assistente ↓':'Consultar manual ↗';
}
show(0);
$('next').onclick=()=>show(current+1);
$('prev').onclick=()=>show(current-1);
$('tabs').onkeydown=e=>{
  if(['ArrowLeft','ArrowRight'].includes(e.key)){
    show(current+(e.key==='ArrowRight'?1:-1));
    buttons[current].focus();
  }
};
const modal=document.querySelector('dialog');
for(const id of ['zoom','assist']){
  $(id).onclick=()=>{
    const img=$(id).querySelector('img');
    modal.querySelector('img').src=img.src;
    modal.querySelector('img').alt=img.alt;
    modal.setAttribute('aria-label',img.alt);
    modal.showModal();
  };
}
modal.onclick=e=>{if(e.target===modal)modal.close()};
function menu(open){
  $('nav').classList.toggle('open',open);
  $('menu').setAttribute('aria-expanded',open);
}
$('menu').onclick=()=>menu(!$('nav').classList.contains('open'));
$('nav').onclick=()=>menu(false);
document.addEventListener('keydown',e=>{if(e.key==='Escape')menu(false)});
