/* Rabee: the teacher's voice (Sara), one small recording per line: sara/<number>.mp3, in the order below.
   READY is switched on when the recordings are in the folder; until then lines without a recording stay as text. */
(function(){
'use strict';
const READY=false,
/* story pages 10-19 read by Sara: {story:{b:[[from,to],...],g:[...],gi:[0,1,2,3]}}, files st/<story>_b.mp3 and _g.mp3 */
STP={};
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
