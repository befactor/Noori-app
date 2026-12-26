/* Rabee: the teacher's voice (Sara), one small recording per line: sara/<number>.mp3, in the order below.
   READY is switched on when the recordings are in the folder; until then lines without a recording stay as text. */
(function(){
'use strict';
const READY=true,
/* story pages 10-19 read by Sara: {story:{b:[[from,to],...],g:[...],gi:[0,1,2,3]}}, files st/<story>_b.mp3 and _g.mp3 */
STP={"10":{"b":[[0,14.04],[14.61,28.81],[29.38,38.41],[38.87,56.83]],"g":[[0.02,14.6],[15.15,29.51],[30.05,39.39],[39.85,58.33]],"gi":[0,1,2,3]},"11":{"b":[[0,9.72],[10.09,20.31],[20.62,31.24],[31.63,47.23]],"g":[[0.02,9.69],[10.05,20.41],[20.73,31.44],[31.81,47.84]],"gi":[0,1,2,3]},"12":{"b":[[0,10.17],[10.65,21.26],[21.56,35.48],[35.72,48.65]],"g":[[0.02,10.28],[10.73,21.68],[21.96,36.06],[36.31,49.49]],"gi":[0,1,2,3]},"13":{"b":[[0,8.94],[9.22,19.33],[19.63,26.17],[26.47,41.58]],"g":[[0.02,9.12],[9.36,19.68],[19.95,26.57],[26.89,42.64]],"gi":[0,1,2,3]},"14":{"b":[[0,11.31],[11.6,19.13],[19.49,28.37],[28.62,47.69]],"g":[[0.02,11.18],[11.44,19.51],[19.83,28.91],[29.16,48.49]],"gi":[0,1,2,3]},"15":{"b":[[0,9.19],[9.55,18.06],[18.59,30.59],[30.95,49.45]],"g":[[0.02,9.37],[9.76,18.52],[19.04,31.21],[31.57,50.59]],"gi":[0,1,2,3]},"16":{"b":[[0,10.68],[10.94,21.23],[21.46,30.11],[30.38,49.55]],"g":[[0.02,10.65],[10.93,21.19],[21.42,30.18],[30.46,49.81]],"gi":[0,1,2,3]},"17":{"b":[[0,9.94],[10.2,32.01],[32.3,39.06],[39.23,59.05]],"g":[[0.02,10.05],[10.29,32.03],[32.34,39.23],[39.39,59.68]],"gi":[0,1,2,3]},"18":{"b":[[0,10.63],[10.96,19.7],[20.1,37.16],[37.54,57.36]],"g":[[0.02,10.83],[11.16,19.8],[20.18,37.54],[37.92,58.42]],"gi":[0,1,2,3]},"19":{"b":[[0,7.65],[8.19,17.35],[17.91,28.05],[28.59,44.1]],"g":[[0.02,8.07],[8.58,18.32],[18.84,29.05],[29.74,45.35]],"gi":[0,1,2,3]}};
const num20='صفر واحد اثنان ثلاثة أربعة خمسة ستة سبعة ثمانية تسعة عشرة'.split(' ').concat(['أحد عشر','اثنا عشر','ثلاثة عشر','أربعة عشر','خمسة عشر','ستة عشر','سبعة عشر','ثمانية عشر','تسعة عشر','عشرون']);
const LINES=[].concat(
 ['أغسل كفي','أتمضمض بالماء','أستنشق الماء وأستنثر','أغسل وجهي','أغسل يدي إلى المرفقين اليمنى ثم اليسرى','أمسح رأسي','أمسح أذني','أغسل قدمي إلى الكعبين اليمنى ثم اليسرى','أين حرف باء','أين الرقم أربعة','أين اللون الأخضر','أين شكل المثلث'],
 LN.filter(x=>x!=='باء').map(x=>'أين حرف '+x),LN,num20,
 num20.slice(0,10).filter(x=>x!=='أربعة').map(x=>'أين الرقم '+x),['الأحمر','الأصفر','الأزرق','البنفسجي','البرتقالي'].map(x=>'أين اللون '+x),['الدائرة','المربع','النجمة','القلب','الهلال'].map(x=>'أين شكل '+x),
 EN.map(x=>'أين الحرف الإنجليزي '+x),
 ['أكمل خطوات اليوم أولا ثم نلعب','ارسم ولون ما تحب','اختر لونا ولون الصورة كما تحب','ماذا تحب أن تتعلم باللعب اليوم','حضر طلب القطة','عد واخلط وقدم','رتب خطوات الوضوء','اكتب بإصبعك أولا','جرب من جديد','كم شكلا في السلة','انتهى وقت الشاشة اليوم'],
 ['أحسنت','ممتاز','رائع','ما شاء الله','بارك الله فيك','أنت بطل','حاول مرة أخرى أنت تستطيع','دورك الآن كرر','أنت بطلة','حاولي مرة أخرى أنت تستطيعين','دورك الآن كرري']);
const norm=x=>String(x).replace(/[\u064B-\u0652\u0670\u0640]/g,'').replace(/[أإآ]/g,'ا').replace(/[^\u0621-\u064Aa-zA-Z0-9]+/g,' ').trim();
const KEY=new Map();LINES.forEach((l,i)=>KEY.set(norm(l),i));
const P0=LINES.indexOf('أحسنت');KEY.set(norm('حاول مرة أخرى'),P0+6);KEY.set(norm('دورك الآن'),P0+7);KEY.set(norm('رائع جدا'),P0+2);
if(typeof TK!=='undefined')TK.forEach(k=>{const n=norm(k[0]);if(!KEY.has(n)&&!n.startsWith('يا '))KEY.set(n,k)});
const FEM={[P0+5]:P0+8,[P0+6]:P0+9,[P0+7]:P0+10};
/* the whole text as recorded pieces, or null when a part of it has no recording. The child's name is skipped. */
function parse(txt){const n=norm(S.child.name||''),w=norm(' '+txt).replace(n?new RegExp('(^| )يا '+n+'(?= |$)','g'):/$^/,' ').split(' ').filter(Boolean),out=[],girl=S.child.gender==='girl';
  for(let i=0;i<w.length;){let j=Math.min(w.length,i+18),f=null;for(;j>i;j--){const k=w.slice(i,j).join(' ');if(KEY.has(k)){f=KEY.get(k);break}}if(f==null)return null;out.push(girl&&FEM[f]!=null?FEM[f]:f);i=j}
  return out.length?out:null}
const BUF={};let tok=0,on=[];
const load=i=>BUF[i]||(BUF[i]=fetch('sara/'+i+'.mp3').then(r=>{if(!r.ok)throw 0;return r.arrayBuffer()}).then(b=>new Promise((y,n)=>{const p=VC.decodeAudioData(b,y,n);p&&p.catch&&p.catch(n)})).catch(e=>{delete BUF[i];throw e}));
function stop(){tok++;on.forEach(n=>{try{n.onended=null;n.stop()}catch(e){}});on=[]}
if(READY){const _k=kidStop;kidStop=function(){stop();_k()};
  const _s=sayL;sayL=function(txt,lang,done,force){const p=lang==='ar'&&!(S.mute&&!force)&&!auOn&&VC&&VC.state==='running'?parse(txt):null;
    if(!p||(p.some(x=>typeof x!=='number')&&!VB.t))return _s(txt,lang,done,force);
    kidStop();const my=tok;Promise.all(p.map(x=>typeof x==='number'?load(x).then(b=>[b,0,b.duration]):[VB.t,x[1],x[2]-x[1]])).then(a=>{if(my!==tok)return;let t=VC.currentTime+.04,last;
      a.forEach(([b,o,d])=>{const n=VC.createBufferSource();n.buffer=b;n.connect(VC.destination);n.start(t,o,d);t+=d+.1;on.push(n);last=n});last.onended=()=>{if(my===tok){on=[];done&&done()}}}).catch(()=>{if(my===tok)_s(txt,lang,done,force)})};
  if(window.NAR)Object.keys(STP).forEach(i=>{NAR[i]=STP[i]})}
window.saraHas=x=>READY&&!!parse(x);
window.SARA={LINES,parse,READY};
})();
