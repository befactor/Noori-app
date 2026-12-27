// The parents' choice of sound: ?snd=water (default) or ?snd=surah&rb=https://everyayah.com/data/<reciter>/&su=<surah>&n=<ayahs>.
// One surah, ayah after ayah, in a loop. The child can pause it or start it again, not switch it off. Silent when offline.
const Q=new URLSearchParams(location.search),AR=Q.get('l')!=='en',su=+Q.get('su'),n=+Q.get('n'),rb=Q.get('rb')||'',okb=/^https:\/\/everyayah\.com\/data\/[\w.-]+\/$/.test(rb);
export const SURAH=Q.get('snd')==='surah'&&okb&&su>0&&su<115&&n>0&&n<287;
const p3=x=>String(x).padStart(3,'0'),bas=su!==1&&su!==9;let i=0,on=false,want=true,bad=false,a=null,nx=null,box=null;
const url=k=>rb+(k===0?'001001':p3(su)+p3(k))+'.mp3',first=()=>bas?0:1,after=k=>k>=n?first():k+1;
const make=k=>{const x=new Audio();x.preload='auto';x.src=url(k);x.k=k;return x};
function step(k){if(a){a.onended=a.onerror=null;a.pause()}a=nx&&nx.k===k?nx:make(k);nx=null;i=k;a.volume=1;a.onended=()=>step(after(i));a.onerror=()=>{bad=true;paint()};const p=a.play();p&&p.then(()=>{bad=false;paint();if(a.k===i)nx=make(after(i))}).catch(e=>{if(e.name==='NotAllowedError'){on=false}else if(e.name!=='AbortError'){bad=true}paint()})}
const go=()=>{if(!on){on=true;step(first())}};
function paint(){if(!box)return;box.style.opacity=bad?.45:1;const b=box.firstChild;b.innerHTML=want?'<svg viewBox="0 0 24 24"><path d="M6 5h4v14H6zM14 5h4v14h-4z"/></svg>':'<svg viewBox="0 0 24 24"><path d="M7 4.500v15l12-7.500z"/></svg>';b.setAttribute('aria-label',want?(AR?'أوقف التلاوة قليلا':'Pause the recitation'):(AR?'أكمل التلاوة':'Go on with the recitation'))}
if(SURAH){box=document.createElement('div');box.style.cssText='position:fixed;z-index:6;left:max(12px,env(safe-area-inset-left));bottom:calc(max(12px,env(safe-area-inset-bottom)));display:flex;gap:8px;direction:ltr';
  box.innerHTML='<button class="ib" id="suP" style="width:48px;height:48px;border-radius:24px"></button><button class="ib" id="suR" style="width:48px;height:48px;border-radius:24px" aria-label="'+(AR?'السورة من البداية':'The surah from the start')+'"><svg viewBox="0 0 24 24"><path d="M12 5V1L6 6l6 5V7a5 5 0 1 1-5 5H5a7 7 0 1 0 7-7z"/></svg></button>';document.body.appendChild(box);paint();
  document.getElementById('suP').onclick=()=>{want=!want;if(want){if(on&&a&&!bad){a.play().catch(()=>{})}else{on=false;go()}}else if(a)a.pause();paint()};
  document.getElementById('suR').onclick=()=>{want=true;on=true;bad=false;step(first());paint()};
  const first1=()=>{if(want&&!on)go()};addEventListener('pointerdown',first1,true);addEventListener('keydown',first1,true);
  document.addEventListener('visibilitychange',()=>{if(!a||!on)return;if(document.hidden)a.pause();else if(want)a.play().catch(()=>{})});
  addEventListener('online',()=>{if(want&&on&&bad)step(i)});addEventListener('pagehide',()=>{want=false;if(a){a.onended=null;a.pause()}})}
window.SURAH={get s(){return{on,want,bad,i,src:a&&a.src,t:a&&a.currentTime}}};
