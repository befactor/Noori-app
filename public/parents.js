/* Rabee: the parents' page. The same cards and the same saved settings as before, set out in four boxes:
   today (what a parent opens the page for), this week, rewards, and the family. */
(function(){
'use strict';
const {act}=window.RB,A=()=>$('app');let PT='day';
const TB=[['day','ui-unlock','اليوم','Today'],['week','ui-medal','الأسبوع','Week'],['rew','ui-gift','المكافآت','Rewards'],['fam','rt-family','العائلة','Family'],['story','n/ic-stories','قصة','Story']];
const LM=[0,10,15,20,30,45,60];
/* today at a glance: open or locked, the time, the portion. A tap is saved at once */
const quick=()=>{const u=Math.floor((S.cu[day()]||0)/60),n=Math.min(S.ay[day()]||0,S.goal);
  return '<div class="card q5"><h2>'+t('وقت التطبيق كل يوم','App time each day')+'</h2><div class="lm5">'+LM.map(x=>'<button data-a="limQ" data-v="'+x+'"'+(x===S.limit?' class="on"':'')+'>'+(x?num(x)+'<small>'+t('دقيقة','min')+'</small>':'<b>'+t('بلا حد','No limit')+'</b>')+'</button>').join('')+'</div><p class="mute">'+t('حسب اليوم: ','Counted today: ')+num(u)+t(' دقيقة',' min')+'</p></div>'+
   '<div class="card q5"><h2>'+t('الورد اليومي','Daily portion')+'</h2><div class="st6"><button data-a="cntQ" data-v="-1" aria-label="'+t('أقل','Less')+'">−</button><b>'+num(S.plan.n)+'</b><button data-a="cntQ" data-v="1" aria-label="'+t('أكثر','More')+'">+</button></div><div class="lm5 u5">'+[['ayah','آية','Ayahs'],['hizb','حزب','Hizb'],['juz','جزء','Juz']].map(x=>'<button data-a="unitQ" data-v="'+x[0]+'"'+(S.plan.unit===x[0]?' class="on"':'')+'>'+t(x[1],x[2])+'</button>').join('')+'</div><p class="mute">'+t('أنجز اليوم ','Done today ')+num(n)+' / '+num(S.goal)+t(' آيات',' ayahs')+'</p></div>'};
const save5=(id,v)=>{const e=$(id);if(!e)return;e.value=v;const b=document.querySelector('#app [data-a=setSave]');if(b)b.click();sfx('tap');render()};
act('limQ',v=>save5('cLim',v));act('unitQ',v=>save5('cUnit',v));act('cntQ',v=>save5('cCnt',Math.max(1,Math.min(60,S.plan.n+ +v))));
act('pt5',v=>{PT=v;ptab={week:'trend',rew:'rew',story:'story'}[v]||'set';sfx('tap');render();const c=document.querySelector('.par5');if(c)c.scrollTop=0});
/* the cards arrive from their own files; here they are only put into the open box */
const grp=c=>c.id==='rbLock'?'day':c.id==='rbSc'?'day':c.id==='parCard'||c.querySelector('#cName,#cPin,[data-a=recOpen],.thb,#aPhoto')?'fam':PT;
const ord=c=>c.id==='rbLock'?0:c.classList.contains('q5')?1:c.id==='rbSc'?2:c.querySelector('#cName')?3:c.querySelector('[data-a=recOpen]')?4:c.querySelector('#cPin')?5:c.id==='parCard'?6:7;
function lay5(){const a=A();if(!a||V.v!=='parent'||a.querySelector('.par5'))return;if(ptab==='plan')ptab='set';
  const story=!!caps.sample,cards=[...a.children].filter(c=>c.classList.contains('card'));
  a.innerHTML=scene4('scene4 parent4','sc-mosque',t('للوالدين','For parents'),'data-a="go" data-v="home"','','<nav class="picks4">'+TB.filter(x=>x[0]!=='story'||story).map(x=>'<button data-a="pt5" data-v="'+x[0]+'"'+(x[0]===PT?' aria-current="true"':'')+'>'+art4(x[1])+t(x[2],x[3])+'</button>').join('')+'</nav><div class="par5"></div>');
  const h=a.querySelector('.readTop4'),l=h.lastElementChild;l.outerHTML='<button class="lg6" id="lang5">'+t('English','العربية')+'</button>';$('lang5').onclick=()=>$('langBtn').click();
  const box=a.querySelector('.par5');cards.forEach(c=>box.append(c));
  if(PT==='day')box.insertAdjacentHTML('beforeend',quick());
  if(PT==='week'&&window.kidsWeek)box.insertAdjacentHTML('afterbegin','<div class="card"><h2>'+t('أطفالي هذا الأسبوع','My children this week')+'</h2>'+kidsWeek()+'</div>');
  [...box.children].sort((x,y)=>ord(x)-ord(y)).forEach(c=>{box.append(c);c.hidden=grp(c)!==PT});
  if(PT==='fam'){const f=document.createElement('div');f.className='sv5';const b=box.querySelector('[data-a=setSave]'),m=box.querySelector('#setMsg');if(b){b.className='sunBtn';b.innerHTML=art4('ui-check')+'<span>'+t('احفظ','Save')+'</span>';f.append(m,b);box.after(f)}}}
/* the code was typed at the door of this page, so nothing inside asks for it again */
const _ap=askPin;askPin=function(cb,why){return V.v==='parent'?cb():_ap(cb,why)};
let Y=0,P0='';
const _r=render;render=function(){const o=document.querySelector('.par5');if(o){Y=o.scrollTop;P0=PT}_r.apply(this,arguments);if(V.v==='parent'){lay5();const n=document.querySelector('.par5');if(n&&P0===PT)n.scrollTop=Y}else if(PT!=='day'){PT='day';ptab='set'}};
})();
