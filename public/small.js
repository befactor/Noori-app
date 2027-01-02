/* The small screens (adhkar after the prayer, Friday, the names of Allah, meanings,
   Ramadan and Eid, reciting and its races) keep their own words and rules in their own files.
   Here each one only gets the painted scene, the round back button and one gold action at the bottom. */
(function(){
'use strict';
const {act}=window.RB,A=()=>$('app'),BG={aft:'sc-mosque',fri:'sc-mosque',names:'sc-sky',tafsir:'sc-farm',ramadan:'sc-mosque'};let Y=0,K0='';
const kind=()=>V.v==='home'&&BG[V.sub]?V.sub:V.v==='surahs'&&(V.lr||V.race||V.cert)?'race':V.v==='lesson'&&document.querySelector('#app .card.rx')?'rx':'';
const key=()=>kind()+(document.querySelector('#app [data-a=tfB]')?1:0);
function gold(b,ic){b.className='sunBtn';if(ic&&!b.querySelector('img'))b.innerHTML=art4(ic)+'<span>'+b.innerHTML.replace(/^\s*✓\s*/,'')+'</span>';return b}
function dress(){const a=A(),k=kind();if(!a||!k||!$('splash').hidden||a.querySelector('.old4'))return;
  const row=a.querySelector(':scope>.row');if(!row)return;const bk=row.querySelector('button'),ti=row.querySelector('b'),pill=row.querySelector('.pill');if(!bk||!ti)return;
  const hm=k==='rx'&&row.querySelector('[data-a=safeHome]');
  const rest=[...a.children].filter(x=>x!==row),at=[...bk.attributes].filter(x=>x.name.startsWith('data-')).map(x=>x.name+'="'+x.value+'"').join(' ');
  const box=document.createElement('div');box.innerHTML=scene4('scene4 old4 o-'+k,BG[k]||(k==='rx'?'sc-mosque':'sc-city'),ti.innerHTML,at,'','<div class="par5"></div>');
  const sec=box.firstChild,h=sec.querySelector('.readTop4').lastElementChild;
  if(hm){h.dataset.a='safeHome';h.setAttribute('aria-label',t('الرئيسية','Home'));h.innerHTML=art4('n/ic-home')}else if(pill){h.replaceWith(pill);pill.classList.add('pl6')}else{const s=document.createElement('i');s.className='gap6';h.replaceWith(s)}
  const p=sec.querySelector('.par5');p.append(...rest);a.replaceChildren(sec);
  const foot=(...x)=>{const f=document.createElement('div');f.className='foot6';f.append(...x.filter(Boolean));sec.append(f)};
  if(k==='aft'){const nv=p.querySelector(':scope>.mo-nv'),st=p.querySelector('.mo-steps');if(st)p.before(st);
    if(nv){const [x,y]=nv.querySelectorAll('button'),m=p.querySelector('.mo-r .btn[data-a=apTap]')||p.querySelector('.mo-r button');x.className=y.className='ar6';
      x.setAttribute('aria-label',x.textContent);y.setAttribute('aria-label',y.textContent);x.innerHTML=y.innerHTML=art4('ui-back');y.classList.add('nx6');if(m)gold(m,m.dataset.a==='apTap'?'ui-check':'ui-ear');foot(x,m,y);nv.remove()}
    else{const m=p.querySelector('.btn:not(.ghost)');if(m)foot(gold(m))}}
  if(k==='rx'){const c=p.querySelector('.rx-2,.rx-b,.rx-m');if(c){[c.querySelector('.slf-y,.btn:not(.ghost)')].forEach(b=>{if(b){b.classList.remove('btn');b.classList.add('sunBtn')}});c.classList.add('ft6');sec.append(c)}}
  if(k==='rx'){
    const e=p.querySelector('.rx-t');
    if(e){
      const fit=()=>{
        if(!e.isConnected)return;
        e.style.removeProperty('font-size');
        e.classList.remove('sc6');
        sec.classList.remove('fullPassage');
        if(e.scrollHeight<=e.clientHeight)return;
        sec.classList.add('fullPassage');
        let f=Math.ceil(parseFloat(getComputedStyle(e).fontSize));
        while(f>26&&e.scrollHeight>e.clientHeight)e.style.setProperty('font-size',--f+'px','important');
        if(e.scrollHeight>e.clientHeight)e.classList.add('sc6');
        const c=e.querySelector('.ay7.cur');if(c)e.scrollTop=c.offsetTop-Math.max(0,(e.clientHeight-c.offsetHeight)/2)
      };
      fit();
      // The Quran typeface and the microphone image can settle after first layout.
      Promise.all([document.fonts.ready,...[...sec.querySelectorAll('img')].map(i=>i.decode().catch(()=>{}))]).then(fit)
    }
  }
  if(k==='race'){p.querySelectorAll('.teach').forEach(e=>e.remove());const m=p.querySelector('.card .btn:not(.ghost):not(.sm),:scope>.row .btn:not(.ghost)');if(m)foot(gold(m))}
  if(k==='tafsir'){const m=p.querySelector(':scope>[data-a=lesson]');if(m)foot(gold(m,'rt-mem'))}
  const y=key();p.scrollTop=y===K0?Y:0;K0=y}
/* leaving the games or the stories asks for the parents' code, by the back button and by the bar below alike */
let PASS=0;document.addEventListener('click',e=>{const b=e.target.closest('.dock4:not(.days4) [data-a]');if(!b||PASS)return;const st=V.v==='home'&&(V.sub==='stories'||V.sub==='sahaba');if(!(V.v==='games'||st)||b.getAttribute('aria-current'))return;
  e.stopImmediatePropagation();e.preventDefault();const q='.dock4 [data-a="'+b.dataset.a+'"][data-v="'+b.dataset.v+'"]';askPin(()=>{closeModal();const x=document.querySelector(q);PASS=1;try{x&&x.click()}finally{PASS=0}},b.textContent.trim())},true);
/* Give the words more space when the translation or meaning runs long. */
function had6(){const c=document.querySelector('#app .hadith4 article');if(!c)return;
  const d=c.querySelector('.page.hd'),over=()=>c.scrollHeight>c.clientHeight+1;
  const sc=c.closest('.hadith4');sc.classList.add('roomy6');if(!over())return;sc.classList.remove('roomy6');
  if(over())sc.classList.add('tight6');
  for(let k=1;k<=6&&over();k++){if(d)d.style.setProperty('font-size',(26-k)+'px','important');c.style.setProperty('font-size',Math.max(16,20-k*.6)+'px','important')}
  if(over()&&d)d.style.setProperty('line-height','1.8','important')}
if(document.fonts&&document.fonts.ready)document.fonts.ready.then(had6);
/* the two maps: one gold button and a tall path; the lesser choices wait behind the light bulb */
let MP=[];
document.addEventListener('click',e=>{if(e.target.closest('#modal .kit4 :is([data-a=lesson],[data-a=mapT],[data-a=dwRace])'))setTimeout(()=>{if(document.querySelector('#modal .kit4'))closeModal()},0)},true);act('mpMore',()=>sheet4(MP));
function maps(){const a=A();if(!a||!$('splash').hidden||a.querySelector('.map6'))return;const ham=V.v==='home'&&V.sub==='naw',pt=a.querySelector(ham?'#lampPath':'.path4');if(!pt||!(ham||V.v==='surahs'))return;
  const row=a.querySelector('.row [data-a=leave]')?.closest('.row'),au=a.querySelector('.sunBtn');if(!row||!au)return;const stars=[...a.querySelectorAll('.q-tl .pill')][0],q=x=>a.querySelector(x);
  if(!ham){const rv=q('.book4 .soft4'),ts=q('.dwrv .btn');MP=[rv&&['lesson',rv.dataset.v,'ui-repeat',rv.textContent.trim()],ts&&[ts.dataset.a,ts.dataset.v||'','ui-flag',q('.dwrv b').textContent.trim()+' · '+q('.dwrv .mute').textContent.trim()],['recOpen','','ui-headphones',t('القارئ','Reciter')],['mapT','','ui-scroll',S.listView?t('عرض الخريطة','Show the map'):t('عرض كقائمة','Show as a list')]].filter(Boolean)}
  const d=document.createElement('div');d.innerHTML=scene4('scene4 old4 map6'+(ham?' ham6':''),ham?'sc-space':'sc-farm',row.querySelector('b').innerHTML,'data-a="leave"','mpMore','');const sec=d.firstChild,h=sec.querySelector('.readTop4').lastElementChild;
  if(ham){const g=document.createElement('i');g.className='gap6';h.replaceWith(g)}else if(stars){stars.className='st7';sec.querySelector('.readTop4 b').append(stars)}
  sec.append(au,pt);a.replaceChildren(sec)}
const _r=render;render=function(){const o=document.querySelector('.old4 .par5');if(o){Y=o.scrollTop;K0=key()}_r.apply(this,arguments);dress();maps();had6()};
if($('splash').hidden)render();
})();
