/* test harness (branch alaa3 only, never on main): frames of the app at phone sizes, driven by same-origin scripts.
   ?s=scenario&f=390x664.ar,320x480.en&g=girl */
const q=new URLSearchParams(location.search),O=document.getElementById('o'),W=document.getElementById('w');let bad=0;
const log=(...a)=>{O.textContent+=a.join(' ')+'\n'};const zz=ms=>new Promise(r=>setTimeout(r,ms));
const dayK=()=>{const d=new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0')};
class F{constructor(i,w,n){this.i=i;this.w=w;this.n=n}
 get d(){return this.i.contentDocument}ev(c){return this.w.eval(c)}
 q(s){return this.d.querySelector(s)}qa(s){return[...this.d.querySelectorAll(s)]}
 async tap(s,ix=0){const e=typeof s==='string'?this.qa(s)[ix]:s;if(!e){bad++;log(this.n,'MISSING',s,ix);return}const r=e.getBoundingClientRect(),x=r.left+r.width/2,y=r.top+r.height/2,o={bubbles:true,cancelable:true,clientX:x,clientY:y,pointerId:1,isPrimary:true};const h=this.d.elementFromPoint(x,y);if(h&&!e.contains(h)&&!h.contains(e))log(this.n,'covered',typeof s==='string'?s:'el','by',h.className||h.tagName);
  const g=h&&e.contains(h)?h:e;g.dispatchEvent(new this.w.PointerEvent('pointerdown',o));g.dispatchEvent(new this.w.PointerEvent('pointerup',o));g.dispatchEvent(new this.w.MouseEvent('click',o));await zz(+(q.get('z')||120))}
 c(s){const e=typeof s==='string'?this.q(s):s;const r=e.getBoundingClientRect();return[r.left+r.width/2,r.top+r.height/2]}
 async drag(a,b,hold){const e=typeof a==='string'?this.q(a):a;if(!e){bad++;log(this.n,'NO DRAG SRC',a);return}const[x,y]=this.c(e),[u,v]=Array.isArray(b)?b:this.c(b);const P=(t,X,Y,T)=>(T||e).dispatchEvent(new this.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:X,clientY:Y,pointerId:1,isPrimary:true}));
  const src=this.d.elementFromPoint(x,y)||e;const T=e.contains(src)?src:e;P('pointerdown',x,y,T);for(let i=1;i<=8;i++){P('pointermove',x+(u-x)*i/8,y+(v-y)*i/8,T);await zz(16)}if(hold)return;P('pointerup',u,v,T);await zz(+(q.get('z')||120)+400)}
 async rub(s,r,n){const e=typeof s==='string'?this.q(s):s,[x,y]=this.c(e);const P=(t,X,Y)=>e.dispatchEvent(new this.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:X,clientY:Y,pointerId:1}));P('pointerdown',x,y);for(let i=0;i<n;i++){P('pointermove',x+(i%2?r:-r),y+Math.sin(i)*r/3);if(i%6===0)await zz(16)}P('pointerup',x,y);await zz(500)}
 ov(){const b=[];const vw=this.w.innerWidth,vh=this.w.innerHeight;if(this.d.documentElement.scrollWidth>vw+1)b.push('HSCROLL '+this.d.documentElement.scrollWidth);this.qa('#app button').forEach(e=>{const r=e.getBoundingClientRect();if(!r.width)return;if(r.left<-2||r.right>vw+2||(this.d.body.classList.contains('gr-one')&&(r.bottom>vh+2||r.top<-2)))b.push('OUT '+(e.dataset.a||'')+':'+(e.dataset.v||'')+' '+[r.left,r.top,r.right,r.bottom].map(Math.round));if(e.scrollWidth>e.clientWidth+3&&getComputedStyle(e).overflow==='visible')b.push('WIDE '+(e.dataset.a||'')+':'+(e.dataset.v||''))});if(b.length){bad+=b.length;log(this.n,b.join(' | '))}return b.length}}
async function frame(spec,g,seed){const[m,lang]=spec.split('.'),[w,h]=m.split('x').map(Number);const L={p:[1,0,0,0,0],c:{},fast:0,adh:{},hd:1,open:1,g:{w:1,h:1,a:1}};
 const S=Object.assign({lang:lang||'ar',child:{name:g==='girl'?(lang==='en'?'Layla':'ليلى'):(lang==='en'?'Omar':'عمر'),age:7,gender:g,traits:''},pin:'1234',goal:5,surahs:{},log:{[dayK()]:L},av:{g,ch:1},theme:q.get('th')||'flowers'},seed||{});
 localStorage.clear();localStorage.setItem('noori.v1',JSON.stringify(S));sessionStorage.setItem('noori.dua','1');
 const i=document.createElement('iframe');i.width=w;i.height=h;i.style.width=w+'px';i.style.height=h+'px';i.src='index.html?t='+Date.now();W.appendChild(i);await new Promise(r=>i.onload=r);await zz(500);const f=new F(i,i.contentWindow,m+'.'+(lang||'ar')+'.'+g);
 i.contentWindow.addEventListener('error',e=>{bad++;log(f.n,'ERROR',e.message,(e.filename||'').split('/').pop(),e.lineno)},true);
 f.ev("(()=>{try{$('splash').hidden=true}catch(e){}S.pinSkip=1})()");return f}
const SC={};window.SC=SC;
SC.repro=async f=>{ /* the child taps cooking and swimming straight from Play, in pyjamas and in a dress */
 for(const on of [{},{d:'2',s:'2'}])for(const v of ['cook','swim','plant','sew','read']){f.ev('S.room={on:'+JSON.stringify(on)+',stars:{},garden:[]};1');await f.tap('.gr-tile')||0;await f.tap('[data-a=dyGo][data-v=acts]');const n=f.qa('[data-a=dyHob]').length;await f.tap('[data-a=dyHob][data-v='+v+']');log(f.n,JSON.stringify(on),v,'-> opened:',!!f.ev('ROOM.m'),'| bubble:',(f.q('.gr-say')||{}).textContent||'','| hobbies',n);f.ev("ROOM.close();V={v:'games'};render();1");await zz(60)}};
SC.cookold=async f=>{f.ev("S.room={on:{d:'2',a:'1'},stars:{},garden:[]};V={v:'games'};render();1");await f.tap('.gr-tile');f.ev("ROOM.goHob('cook')");await zz(200);log(f.n,'rec',f.ev('JSON.stringify(ROOM.m.rec)'));};
(async()=>{const s=q.get('s')||'repro',g=q.get('g')||'girl';for(const p of(q.get('f')||'390x664.ar').split(',')){const f=await frame(p,g,q.get('seed')?JSON.parse(q.get('seed')):null);f.ev("V={v:'games'};render();1");await zz(200);try{for(const x of s.split('+')){const[n,...a]=x.split(':');await SC[n](f,...a)}}catch(e){bad++;log(f.n,'THROW',e.stack)}}
log('DONE bad='+bad)})();
