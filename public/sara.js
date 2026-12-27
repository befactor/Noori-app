/* Rabee: the teacher's voice (Sara), one small recording per line: sara/<number>.mp3, in the order below.
   READY is switched on when the recordings are in the folder; until then lines without a recording stay as text. */
(function(){
'use strict';
const READY=true,
/* story pages 10-19 read by Sara: {story:{b:[[from,to],...],g:[...],gi:[0,1,2,3]}}, files st/<story>_b.mp3 and _g.mp3 */
STP={"10":{"b":[[0,14.28],[14.85,29.05],[29.62,38.76],[39.22,57.51]],"g":[[0.02,14.08],[14.63,28.99],[29.53,38.56],[39.02,57.35]],"gi":[0,1,2,3]},"11":{"b":[[0,9.69],[10.06,20.15],[20.46,31.69],[32.08,47.91]],"g":[[0.02,9.6],[9.96,20.27],[20.59,31.28],[31.65,47.49]],"gi":[0,1,2,3]},"12":{"b":[[0,9.92],[10.4,21.05],[21.35,35.75],[35.99,48.9]],"g":[[0.02,9.71],[10.16,20.66],[20.94,35.29],[35.54,48.63]],"gi":[0,1,2,3]},"13":{"b":[[0,8.92],[9.2,19.31],[19.61,26.26],[26.56,41.85]],"g":[[0.02,8.81],[9.05,19.37],[19.64,26.1],[26.42,42.24]],"gi":[0,1,2,3]},"14":{"b":[[0,11.31],[11.6,20.9],[21.26,30.49],[30.74,50.1]],"g":[[0.02,11.19],[11.45,20.62],[20.94,29.73],[29.98,49.03]],"gi":[0,1,2,3]},"15":{"b":[[0,9.2],[9.56,17.92],[18.45,30.46],[30.82,49.42]],"g":[[0.02,8.96],[9.35,17.75],[18.27,30.24],[30.6,49.45]],"gi":[0,1,2,3]},"16":{"b":[[0,10.32],[10.58,20.8],[21.03,29.51],[29.78,48.99]],"g":[[0.02,10.22],[10.5,20.64],[20.87,29.57],[29.85,49.22]],"gi":[0,1,2,3]},"17":{"b":[[0,9.75],[10.01,31.81],[32.1,38.45],[38.62,58.37]],"g":[[0.02,9.87],[10.11,31.81],[32.12,38.69],[38.85,58.94]],"gi":[0,1,2,3]},"18":{"b":[[0,10.93],[11.26,20.0],[20.4,37.61],[37.99,58.24]],"g":[[0.02,10.49],[10.82,19.46],[19.84,37.05],[37.43,57.95]],"gi":[0,1,2,3]},"19":{"b":[[0,7.65],[8.24,17.37],[17.93,28.2],[28.74,44.19]],"g":[[0.02,8.07],[8.48,17.81],[18.33,28.46],[29.15,44.59]],"gi":[0,1,2,3]}};
const num20='صفر واحد اثنان ثلاثة أربعة خمسة ستة سبعة ثمانية تسعة عشرة'.split(' ').concat(['أحد عشر','اثنا عشر','ثلاثة عشر','أربعة عشر','خمسة عشر','ستة عشر','سبعة عشر','ثمانية عشر','تسعة عشر','عشرون']);
const LINES=[].concat(
 ['أغسل كفي','أتمضمض بالماء','أستنشق الماء وأستنثر','أغسل وجهي','أغسل يدي إلى المرفقين اليمنى ثم اليسرى','أمسح رأسي','أمسح أذني','أغسل قدمي إلى الكعبين اليمنى ثم اليسرى','أين حرف باء','أين الرقم أربعة','أين اللون الأخضر','أين شكل المثلث'],
 LN.filter(x=>x!=='باء').map(x=>'أين حرف '+x),LN,num20,
 num20.slice(0,10).filter(x=>x!=='أربعة').map(x=>'أين الرقم '+x),['الأحمر','الأصفر','الأزرق','البنفسجي','البرتقالي'].map(x=>'أين اللون '+x),['الدائرة','المربع','النجمة','القلب','الهلال'].map(x=>'أين شكل '+x),
 EN.map(x=>'أين الحرف الإنجليزي '+x),
 ['أكمل خطوات اليوم أولا ثم نلعب','ارسم ولون ما تحب','اختر لونا ولون الصورة كما تحب','ماذا تحب أن تتعلم باللعب اليوم','حضر طلب القطة','عد واخلط وقدم','رتب خطوات الوضوء','اكتب بإصبعك أولا','جرب من جديد','كم شكلا في السلة','انتهى وقت الشاشة اليوم'],
 ['أحسنت','ممتاز','رائع','ما شاء الله','بارك الله فيك','أنت بطل','حاول مرة أخرى أنت تستطيع','دورك الآن كرر','أنت بطلة','حاولي مرة أخرى أنت تستطيعين','دورك الآن كرري'],
 /* 155-201: the takbir and the guidance of the room and the boys' day, the same order as RV in voice.js */
 ['الله أكبر','سمع الله لمن حمده','حان وقت الصلاة، هيا نتوضأ','نلبس ثوب الصلاة','هيا نصلي','نغسل اليدين بالصابون','نجفف اليدين بالمنشفة','نقول بسم الله','نأكل لقمة لقمة','الحمد لله','ننظف الأسنان بالفرشاة','نتمضمض بالماء','نقول دعاء النوم','نطفئ المصباح','تصبحون على خير','نضع المقادير في الوعاء','نخلط العجين','ندخل العجين إلى الفرن','نزين الكعكة','نحفر حفرة بالمجرفة','نضع البذور في الحفرة','نغطي البذور بالتراب','نسقي البذور بالماء','نضع الشمس في السماء','نسبح إلى نجوم البحر','نعيد كل شيء إلى مكانه','هيا نلبس ملابسنا','نمشط الشعر','نضع الملابس في الغسالة','نضيف الصابون','ننشر الملابس لتجف','نكوي الفستان','ماذا نلبس لهذا الجو','نختار هدية لجدتي','نضع الهدية في العلبة','نختار ورق التغليف','نصب الشاي لجدتي','نطعم الأرنب ونسقيه','نزين الغرفة','نختار هدية هذا الأسبوع','طلع الصباح، هيا نستيقظ','نضع الصابون على الوجه','نجفف الوجه بالمنشفة','نجهز حقيبة المدرسة','نقول بسم الله توكلت على الله','نمشي إلى المدرسة','ندفع الكرة إلى المرمى']);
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
/* fetched ahead, so the voice starts together with its step */
const pre=x=>{if(!READY||S.mute||!VC)return;(parse(x)||[]).forEach(i=>{if(typeof i==='number')load(i).catch(()=>{})})};
window.SARA={LINES,parse,READY,pre};
})();
