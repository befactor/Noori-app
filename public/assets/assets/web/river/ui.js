import {LEVELS} from './levels.js';import {sfx,mute,audioOn} from './audio.js';
const Q=new URLSearchParams(location.search),AR=Q.get('l')!=='en',$=i=>document.getElementById(i),PROF=(Q.get('p')||'me').slice(0,40),SK='river-save:'+PROF;
const X=AR?{title:'نهر فنك',go:'هيا بنا',next:'المرحلة التالية',again:'مرة أخرى',map:'الخريطة',pause:'استراحة',cont:'متابعة',hint:'اسحب إصبعك يمينا ويسارا',lvl:'المرحلة',done:['أحسنت!','رائع جدا!','ممتاز! كل النجوم!'],apples:'تفاحة',ring:'يا سلام!',load:'نجهز النهر...',lock:'أكمل المرحلة السابقة أولا',snd:'الصوت'}:{title:"Funk's River",go:"Let's go",next:'Next level',again:'Again',map:'Map',pause:'Paused',cont:'Continue',hint:'Slide your finger left and right',lvl:'Level',done:['Well done!','Wonderful!','Amazing! All stars!'],apples:'apples',ring:'Wow!',load:'Getting the river ready...',lock:'Finish the level before this one',snd:'Sound'};
const num=n=>AR?Number(n).toLocaleString('ar-EG'):String(n);
export let SV;try{SV=JSON.parse(localStorage.getItem(SK))}catch(e){}if(!SV||!SV.lv)SV={lv:{}};
const got=i=>SV.lv[LEVELS[i].id],openN=()=>{let i=0;while(i<LEVELS.length-1&&got(i))i++;return i};
const star=on=>`<svg viewBox="0 0 24 24" class="st ${on?'on':''}"><path d="M12 1.8l3 6.6 7.1.8-5.3 4.8 1.5 7L12 17.4 5.7 21l1.5-7L1.900 9.200 9 8.400z"/></svg>`;
let api=null;export const setApi=a=>api=a;
export const UI={X,
  loading(v){$('ld').style.display=v?'flex':'none'},
  hud(S,L){$('hp').innerHTML=[0,1,2].map(i=>`<i class="${i<S.hp?'':'off'}"></i>`).join('');L.apTotal=L.apTotal||L.ap.length;$('ap').textContent=num(S.n)},
  prog(k){$('pf').style.width=(k*100).toFixed(1)+'%'},
  hint(v){$('hint').style.opacity=v?1:0},
  toast(k){const t=$('toast');t.textContent=X[k]||k;t.classList.remove('go');void t.offsetWidth;t.classList.add('go')},
  flash(){const f=$('fl');f.classList.remove('go');void f.offsetWidth;f.classList.add('go')},
  save(n,st,ap,tot){const k=LEVELS[n].id,o=SV.lv[k]||{};SV.lv[k]={s:Math.max(st,o.s||0),a:Math.max(ap,o.a||0),t:tot};try{localStorage.setItem(SK,JSON.stringify(SV))}catch(e){}},
  play(n){$('map').style.display='none';$('ov').style.display='none';$('hud').style.display='block';api.S.shown=0;api.load(n).then(()=>{const d=LEVELS[n],i=$('intro');i.innerHTML=`<b>${X.lvl} ${num(n+1)}</b><span>${AR?d.ar:d.en}</span>`;i.classList.remove('go');void i.offsetWidth;i.classList.add('go');api.S.shown=0;api.play();if(n<2)UI.hint(true)})},
  panel(h,b,ks){$('ov').style.display='flex';$('ov').innerHTML=`<div class="pn"><h2>${h}</h2>${b}<div class="bs">${ks.map(k=>`<button data-k="${k[0]}" class="${k[2]||''}">${k[1]}</button>`).join('')}</div></div>`},
  pause(){if(!api.S.run)return;api.S.run=false;UI.panel(X.pause,'',[['cont',X.cont,'big'],['again',X.again],['map',X.map]])},
  result(S,L){api.S.run=false;const st=S.stars,last=S.lv>=LEVELS.length-1;UI.panel(X.done[st-1],`<div class="sts">${[0,1,2].map(i=>`<span style="animation-delay:${.25+i*.35}s" class="${i<st?'pop':''}">${star(i<st)}</span>`).join('')}</div><p class="apc"><i class="apl"></i>${num(S.n)} / ${num(L.apTotal)}</p>`,last?[['map',X.map,'big'],['again',X.again]]:[['next',X.next,'big'],['again',X.again],['map',X.map]]);for(let i=0;i<st;i++)setTimeout(()=>sfx.star(i),300+i*350)},
  map(){api.S.run=false;$('hud').style.display='none';$('ov').style.display='none';$('map').style.display='block';const m=$('nodes'),U=openN();m.innerHTML=LEVELS.map((d,i)=>{const o=got(i),lk=i>U&&!o&&!Q.get('all');return`<button class="nd ${lk?'lk':''} ${i===U?'cur':''}" data-n="${i}" style="--i:${i}"><span class="im" style="background-image:url(tex/lv-${d.id}.webp?v=2)"></span><span class="no">${num(i+1)}</span><b>${AR?d.ar:d.en}</b><span class="ss">${[0,1,2].map(k=>star(o&&k<o.s)).join('')}</span></button>`}).join('');const c=m.querySelector('.cur');if(c)c.scrollIntoView({block:'center'})},
  init(a){api=a;document.documentElement.lang=AR?'ar':'en';document.body.dir=AR?'rtl':'ltr';$('ttl').textContent=X.title;$('hint').lastElementChild.textContent=X.hint;$('ldt').textContent=X.load;$('ps').onclick=()=>UI.pause();
    let mu=false;$('sn').onclick=()=>{mu=!mu;mute(mu);$('sn').classList.toggle('off',mu)};
    $('nodes').onclick=e=>{const b=e.target.closest('.nd');if(!b)return;audioOn();if(b.classList.contains('lk')){UI.toast('lock');return}sfx.tap();UI.play(+b.dataset.n)};
    $('ov').onclick=e=>{const k=e.target.dataset&&e.target.dataset.k;if(!k)return;audioOn();sfx.tap();const S=api.S;if(k==='cont'){$('ov').style.display='none';api.play()}if(k==='again')UI.play(S.lv);if(k==='next')UI.play(S.lv+1);if(k==='map')UI.map()}}
};
