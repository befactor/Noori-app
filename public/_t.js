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
async function frame(spec,g,seed){const[m,lang,,g0]=spec.split('.');g=g0||g;const[w,h]=m.split('x').map(Number);const L={p:[1,0,0,0,0],c:{},fast:0,adh:{},hd:1,open:1,g:{w:1,h:1,a:1}};
 const S=Object.assign({lang:lang||'ar',child:{name:g==='girl'?(lang==='en'?'Layla':'ليلى'):(lang==='en'?'Omar':'عمر'),age:7,gender:g,traits:''},pin:'1234',goal:5,surahs:{},log:{[dayK()]:L},av:{g,ch:1},theme:q.get('th')||'flowers'},seed||{});
 localStorage.clear();localStorage.setItem('noori.v1',JSON.stringify(S));sessionStorage.setItem('noori.dua','1');
 const i=document.createElement('iframe');i.width=w;i.height=h;i.style.width=w+'px';i.style.height=h+'px';i.setAttribute('aria-hidden','true');i.src='index.html?t='+Date.now();W.appendChild(i);await new Promise(r=>i.onload=r);await zz(250);const f=new F(i,i.contentWindow,m+'.'+(lang||'ar')+'.'+g);
 {const m=Object.fromEntries(Object.entries(localStorage));Object.defineProperty(i.contentWindow,'localStorage',{configurable:true,value:{getItem:k=>k in m?m[k]:null,setItem:(k,v)=>{m[k]=String(v)},removeItem:k=>{delete m[k]},clear(){for(const k in m)delete m[k]}}})}
 i.contentWindow.addEventListener('error',e=>{bad++;log(f.n,'ERROR',e.message,(e.filename||'').split('/').pop(),e.lineno)},true);
 f.ev("(()=>{try{$('splash').hidden=true}catch(e){}S.pinSkip=1})()");return f}
const SC={};window.SC=SC;
SC.repro=async f=>{ /* the child taps cooking and swimming straight from Play, in pyjamas and in a dress */
 for(const on of [{},{d:'2',s:'2'}])for(const v of ['cook','swim','plant','sew','read']){f.ev('S.room={on:'+JSON.stringify(on)+',stars:{},garden:[]};1');await f.tap('.gr-tile')||0;await f.tap('[data-a=dyGo][data-v=acts]');const n=f.qa('[data-a=dyHob]').length;await f.tap('[data-a=dyHob][data-v='+v+']');log(f.n,JSON.stringify(on),v,'-> opened:',!!f.ev('ROOM.m'),'| bubble:',(f.q('.gr-say')||{}).textContent||'','| hobbies',n);f.ev("ROOM.close();V={v:'games'};render();1");await zz(60)}};
SC.cookold=async f=>{f.ev("S.room={on:{d:'2',a:'1'},stars:{},garden:[]};V={v:'games'};render();1");await f.tap('.gr-tile');f.ev("ROOM.goHob('cook')");await zz(200);log(f.n,'rec',f.ev('JSON.stringify(ROOM.m.rec)'));};

/* open a thing in the room: go:cook, go:meal:0, tm:2 */
SC.tm=async(f,n)=>{f.ev('(()=>{ROOM.st().on=ROOM.st().on||{};V={v:"games",sub:"room"};render()})()');await f.tap('[data-a=grT]',+(n||0));await zz(150);f.ov()};
SC.done=async(f,...k)=>{f.ev('(()=>{const s=ROOM.st(),d=new Date();s.did={d:ROOM.day(),l:{}};'+JSON.stringify(k)+'.forEach(x=>s.did.l[x]=1);save();render()})()');await zz(100)};
SC.go=async(f,k,v)=>{f.ev('(()=>{V={v:"games",sub:"room"};render()})()');const hb=['cook','plant','swim','closet','sew','read'].includes(k);const b=f.d.createElement('button');b.dataset.a=hb?'dyHob':'dyGo';b.dataset.v=k+(v?':'+v:'');f.q('#app').appendChild(b);b.click();await zz(400);f.ov();if(!f.ev('ROOM.m')){bad++;log(f.n,'not opened',k)}};
SC.set=async(f,n)=>{f.ev('V={v:"games",sub:"room"};render();1');await f.tap('[data-a=grQ][data-v="'+n+'"]');await zz(500)};
SC.on=async(f,j)=>{f.ev('Object.assign(ROOM.st().on,'+(j||'{}')+');render()')};
SC.wait=async(f,ms)=>{await zz(+ms)};
SC.tap=async(f,s,i)=>{await f.tap(s,+(i||0));await zz(200)};
const M=f=>f.ev('ROOM.m'),dr=async(f,i,to)=>{await f.drag('.dy-i[data-i="'+i+'"]',to);await zz(250)};
const fin=(f,k)=>{const m=M(f);if(!m||!m.end){bad++;log(f.n,'NOT FINISHED',k,m&&m.s)}else log(f.n,'finished',k);f.ov()};
/* plays each game with real pointer moves; stage n stops there */
SC.pl=async(f,k,stop)=>{await SC.go(f,...k.split('/'));const [n]=k.split('/'),st=stop==null?99:+stop;const at=()=>st<=((M(f)||{}).s||0);
 if(n==='cook'){for(const i of[0,0,1,2,3]){if(st===0&&i===2)return;await dr(f,i,'#pkB')}await zz(600);if(at())return;await f.rub('#pkB',50,40);await zz(500);if(at())return;await dr(f,'p','#pkO');if(at())return;await zz(3700);for(const[i,x,y]of[[0,-40,-25],[1,20,-30],[4,45,-10],[5,0,-35]]){const c=f.c('#pkC');await dr(f,i,[c[0]+x,c[1]+y])}if(at())return;await f.tap('[data-a=pkE]')}
 if(n==='plant'){const T=[0,1,0,2,3];for(let s=0;s<5;s++){if(at())return;const e=f.q('.dy-i[data-i="'+T[s]+'"]'),c=f.c('#pnS'),a=f.c(e);const P=(t,x,y)=>e.dispatchEvent(new f.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:x,clientY:y,pointerId:1}));P('pointerdown',...a);if(s===4){const r=f.q('#grS').getBoundingClientRect();P('pointermove',r.right-60,r.top+90);await zz(60);P('pointerup',r.right-60,r.top+90);await zz(2600);break}
    for(let i=0;i<60;i++){P('pointermove',c[0]+(i%2?28:-28),c[1]+(i%3)*6);await zz(20);if(stop==='h'+s&&(M(f)||{}).p>.45)return;if((M(f)||{}).go)break}P('pointerup',...c);await zz(900)}}
 if(n==='swim'){if(st<99){await zz(st);return}for(let i=0;i<140&&!M(f).end;i++){const r=f.q('#grS').getBoundingClientRect();const o=f.qa('.sw-o:not(.bad):not(.got)').filter(e=>e._y>30&&e._y<88&&!e._h).sort((a,b)=>b._y-a._y)[0];if(o)f.q('#grS').dispatchEvent(new f.w.PointerEvent('pointerdown',{bubbles:true,clientX:r.left+r.width*o._x/100,clientY:r.top+300,pointerId:1}));await zz(150)}}
 if(n==='closet'){for(let i=0;i<14&&!M(f).end;i++){if(i>=st)return;const e=f.q('.dy-i[data-i]');if(!e)break;await f.tap(e);await zz(550)}await zz(800)}
 if(n==='meal'){await dr(f,'soap',f.c('#grS'));await zz(600);await dr(f,'towel',f.c('#grS'));if(st===0)return;await f.tap('[data-a=dyBis]');for(let i=0;i<9&&!f.q('[data-a=dyHam]');i++){await f.tap(f.qa('.dy-i:not(.gone)')[0]);await zz(1500)}if(st===1)return;await f.tap('[data-a=dyHam]')}
 if(n==='teeth'){await f.rub('#grS',60,80);await zz(700);if(at())return;await f.tap('.dy-i[data-i=w]');await zz(1500)}
 if(n==='sleep'){await f.tap('[data-a=dySl]');if(at())return;await f.tap('[data-a=dySl]');log(f.n,'sleep',M(f).s);return}
 if(n==='bwake'){await dr(f,'s','#boW');if(at())return;await f.tap('[data-a=boUp]')}
 if(n==='bwash'){for(let s=0;s<5;s++){if(at())return;if(s===0||s===2){await f.tap('.dy-i[data-i=w]');await zz(1400)}else{const p=f.ev('DAY.K.mouth()');const e=f.q('#grS');const P=(t,x,y)=>e.dispatchEvent(new f.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:x,clientY:y,pointerId:1}));const y0=p.y-(s===4?p.r*2:p.r*.6);P('pointerdown',p.x,y0);for(let i=0;i<60&&M(f).s===s;i++){P('pointermove',p.x+(i%2?28:-28),y0+i%7);await zz(12);if(stop==='h'+s&&i===16)return}P('pointerup',p.x,y0);await zz(600)}}}
 if(n==='bdress'){for(let s=0;s<3;s++){if(at())return;const m=M(f),c=m.c[s];const ok={0:'3',1:'5',2:'4',4:'1'}[m.v];await dr(f,'tbs'[s]+ok,'#grG')}}
 if(n==='bbag'){for(const i of[1,0,2,3,5,7]){if(M(f).in.length>=st)return;await f.tap('.dy-i[data-i="'+i+'"]');await zz(500)}}
 if(n==='bschool'){if(st===0)return;await f.tap('[data-a=boDu]');const r=f.q('#boI').getBoundingClientRect(),e=f.q('#grS');const P=(t,x,y)=>e.dispatchEvent(new f.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:x,clientY:y,pointerId:1}));P('pointerdown',r.left+r.width/2,r.top+r.height*.9);for(let i=0;i<70;i++){P('pointermove',r.left+r.width/2,r.top+r.height*(.9-.5*i/50));await zz(20);if(stop==='h'&&i===28)return}P('pointerup',0,0);await zz(900)}
 if(n==='bball'){for(let i=0;i<7&&!M(f).end;i++){if(i>=st)return;const c=f.c('#boK'),e=f.q('#grS');const P=(t,x,y)=>e.dispatchEvent(new f.w.PointerEvent(t,{bubbles:true,cancelable:true,clientX:x,clientY:y,pointerId:1}));P('pointerdown',...c);P('pointerup',c[0]+(i===2?90:6),c[1]-60);await zz(1700)}}
 if(n==='rab'){for(let i=0;i<5;i++){await f.tap('.dy-i[data-i="'+i+'"]');await zz(500)}await zz(1700)}
 if(n==='tea'){for(const i of['p','p','u','n','c']){await f.tap('.dy-i[data-i="'+i+'"]');await zz(500)}await f.tap('[data-a=dyTe]')}
 if(n==='gift'){for(let i=0;i<4;i++){await f.tap('.dy-i[data-i]');await zz(500)}await f.tap('[data-a=dyGv]')}
 if(n==='box'){await f.tap('[data-a=dyOp]',1);log(f.n,'gift',f.ev('JSON.stringify([ROOM.st().gx,ROOM.st().gd,DAY.K.giftDue()])'));return}
 if(stop==null){await zz(300);fin(f,n)}};
SC.pr=async(f,ty,i)=>{f.ev("V={v:'print'};P.sh=1;P.type='"+ty+"';P.i="+(i||0)+";render();1");await zz(900);const e=f.q('#sheet');if(!e||!e.src){bad++;log(f.n,'no sheet',ty)}if(q.get('big')){f.q('#sheet').scrollIntoView()}};
SC.gal=async(f,ty,a,b)=>{W.style.display='none';const G=document.createElement('div');G.style.cssText='display:flex;flex-wrap:wrap;gap:6px';document.body.appendChild(G);for(let k=+a;k<=+b;k++){f.ev("V={v:'print'};P.sh=1;P.type='"+ty+"';P.i="+k+";render();1");for(let j=0;j<30&&!(f.q('#sheet')||{}).src;j++)await zz(100);const e=document.createElement('img');e.src=f.q('#sheet').src;e.style.height='430px';G.appendChild(e)}};
SC.st=async(f,sub,si,pg)=>{f.ev("V={v:'home',sub:'"+sub+"',si:"+(si||0)+",h:"+(si||0)+",pg:"+(pg||0)+"};render();1");await zz(700)};
SC.sal=async(f,p,n)=>{f.ev("SALAH.start('pr',"+p+");1");await zz(200);for(let k=0;k<+n;k++){await f.tap('[data-a=shS]',1);await zz(150)}f.ov()};
SC.rew=async(f,mode)=>{const go=async x=>{f.ev("closeModal();reward('"+x+"');1");await zz(200);await f.tap('[data-a=mgPick]');await zz(2300)};f.ev("V={v:'home'};render();1");
 if(mode==='old')f.ev("S.pending=S.rewards[0];delete S.rewW;1");
 await go('أتممت هدف اليوم');const n1=f.qa('[data-a=pick]').length;if(n1){if(mode==='first')return;await f.tap('[data-a=pick]',1)}await zz(200);log(f.n,'rew',mode,'choices',n1,'pending',f.ev('S.pending'),'W',f.ev('S.rewW'));await go('أتممت حفظ الناس');log(f.n,'second choices',f.qa('[data-a=pick]').length);
 if(mode==='next'){f.ev("S.rewW='2026-1';S.pending=null;1");await go('T3');log(f.n,'next week choices',f.qa('[data-a=pick]').length)}};
/* a child whose data is from before today's change: opened pieces, outfits, flowers, stickers stay */
SC.old=async f=>{f.ev("S.room={on:{t:'3',s:'6',c:'2'},stars:{},garden:[{k:0,d:'2026-12-20'}],gf:4,did:{d:ROOM.day(),l:{}},pic:[]};S.stickers=9;S.pending=S.rewards[1];V={v:'games',sub:'room'};render();1");await zz(400);log(f.n,'old gf',f.ev('ROOM.st().gf'),JSON.stringify(f.ev('ROOM.st().on')),f.ev('ROOM.st().garden.length'));f.ov()};
SC.two=async f=>{f.ev("S.room={on:{t:'3',s:'6'},stars:{},garden:[]};S.broom=undefined;S.av.g='boy';S.child.gender='boy';V={v:'games',sub:'room'};render();ROOM.st().on={t:'5'};S.av.g='girl';S.child.gender='girl';render();1");await zz(300);log(f.n,'girl keeps',JSON.stringify(f.ev('S.room.on')),'boy',JSON.stringify(f.ev('S.broom&&S.broom.on')))};
SC.room=async f=>{f.ev("V={v:'games',sub:'room'};render();1");await zz(500);f.ov()};
SC.pg=async(f,v,sub,x)=>{f.ev("V={v:'"+v+"'"+(sub?",sub:'"+sub+"'":'')+"};"+(x||'')+";render();1");await zz(600);f.ov()};
/* where does the hand point? */
SC.hnd=async f=>{for(let k=0;k<40&&!f.q('.dy-hnd');k++)await zz(100);const h=f.q('.dy-hnd');if(!h){bad++;log(f.n,'NO HAND');return}const x=parseFloat(h.style.left),y=parseFloat(h.style.top),e=f.qa('.dy-i[data-i]').find(b=>{const r=b.getBoundingClientRect();return x>r.left&&x<r.right&&y>r.top&&y<r.bottom});const m=M(f);log(f.n,m&&m.k,'hand on',e&&e.dataset.i,'|',e&&e.textContent,'|',m&&m.v,m&&m.s,m&&m.w,m&&JSON.stringify(m.c||''))};
SC.dump=async f=>{f.ev('save();1');log('DUMP '+f.w.localStorage.getItem('noori.v1'))};
/* data written by the version before: is every value still there after the new version has opened, saved and opened the room, home, rewards? */
SC.kept=async f=>{const a=JSON.parse(q.get('seed'));f.ev("V={v:'home'};render();V={v:'games',sub:'room'};render();V={v:'parents'};1");await zz(300);f.ev("save();1");const b=JSON.parse(f.w.localStorage.getItem('noori.v1')),df=[];const cmp=(x,y,p)=>{if(x&&typeof x==='object'){for(const k in x)cmp(x[k],(y||{})[k],p+'.'+k)}else if(x!==y)df.push(p+': '+x+' -> '+y)};cmp(a,b,'');log(f.n,'kept: '+Object.keys(a).length+' keys, changed: '+(df.join(' | ')||'none'));if(df.length)bad++;f.ev("V={v:'home'};render();1")};
SC.v=async(f,j)=>{f.ev('V='+decodeURIComponent(j)+';render();1');await zz(400);f.ov()};
/* what is said, when, and does it really sound? spy on the voice */
SC.spy=async f=>{f.ev("(()=>{S.mute=false;window.LG=[];const T0=performance.now();const o=sayL;sayL=function(t,l,d,x){LG.push(((performance.now()-T0)/1000).toFixed(1)+' say '+t);return o(t,l,d,x)};const P=AudioBufferSourceNode.prototype,s=P.start;P.start=function(...a){if(this.buffer.duration!==1)LG.push('   sound '+this.buffer.duration.toFixed(2)+'s '+this.context.state);return s.apply(this,a)}})();1");f.d.body.dispatchEvent(new f.w.PointerEvent('pointerdown',{bubbles:true}));for(let k=0;k<40&&!f.ev("!!(VC&&VC.state==='running'&&VB.t)");k++)await zz(100);log(f.n,'audio',f.ev("VC&&VC.state"))};
SC.lg=async f=>{log(f.n,f.w.LG.join('\n  '));f.w.LG.length=0};
SC.rv=async f=>{const r=f.w.RVOICE.RV,L=f.w.SARA.LINES;let n=0;for(const k in r){const p=f.w.SARA.parse(r[k]);if(!p||p.length!==1||L[p[0]]!==r[k]){bad++;log('NO VOICE',k,r[k],p);continue}const b=await(await fetch('sara/'+p[0]+'.mp3')).arrayBuffer();const a=await f.ev('VC').decodeAudioData(b);if(a.duration<1||a.duration>4.3){bad++;log('LEN',k,a.duration)}n++}log(f.n,'recorded lines ok:',n)};
SC.salrun=async(f,p,s)=>{f.ev("SALAH.start('pr',"+p+");1");await zz(+s*1000)};
(async()=>{const s=q.get('s')||'repro',g=q.get('g')||'girl',L=[];for(const p of(q.get('f')||'390x664.ar').split(',')){const f=await frame(p,g,q.get('seed')?JSON.parse(q.get('seed')):null);f.ev("V={v:'games'};render();1");L.push([f,p])}
if(q.get('c')){const b=document.createElement('button');b.textContent='go';W.before(b);await new Promise(r=>b.onclick=r);b.remove()}
await zz(300);await Promise.all(L.map(async([f,p])=>{try{for(const x of (p.split('.')[2]||s).split(/[+ ]/)){const[n,...a]=x.split(':');await SC[n](f,...a)}}catch(e){bad++;log(f.n,'THROW',e.stack)}}));
log('DONE bad='+bad)})();
