/* Rabee, the memorizing part: one lesson page with everything on it, the child's recitation heard by the phone,
   a self check with buttons, going on from the last ayah, the surah's facts, and the day's portion.
   Saved: S.last={id,ay,d} (the place of the last lesson). Facts and sources: docs/sources.md. */
(function(){
'use strict';
const {act}=window.RB,K=window.DWK,{sObj,wds}=K,A=()=>$('app'),R='img/r/',top=()=>scrollTo(0,0);
const pic=(n,c)=>'<img class="'+(c||'')+'" src="'+R+n+'.webp" alt="" draggable="false">',girl=()=>avOf(S).g==='girl',g=(b,f)=>girl()?f:b;

/* ================= facts: where it was revealed, and why when a sound report says so ================= */
const MAD=[98,99,110];
const NZ={80:['جاء الصحابي الأعمى عبد الله بن أم مكتوم رضي الله عنه يسأل النبي صلى الله عليه وسلم وهو مشغول بدعوة كبار قريش، فنزلت السورة تعلمنا أن نهتم بكل من يريد أن يتعلم.','The blind companion Ibn Umm Maktum came to learn while the Prophet was busy with the chiefs of Quraysh. The surah teaches us to care for everyone who wants to learn.','الترمذي، وأسباب النزول للواحدي','At-Tirmidhi; al-Wahidi'],
93:['تأخر الوحي أياما، فقال المشركون إن الله ترك محمدا، فنزلت السورة تطمئن النبي صلى الله عليه وسلم أن ربه لم يتركه.','The revelation paused for some days and the idolaters said his Lord had left him. The surah came to comfort the Prophet.','البخاري ومسلم','Al-Bukhari and Muslim'],
96:['أول ما نزل من القرآن هو أول هذه السورة، في غار حراء. ونزل آخرها في أبي جهل حين نهى النبي صلى الله عليه وسلم عن الصلاة.','Its first ayahs were the first of the Quran to be revealed, in the cave of Hira. Its end is about Abu Jahl, who tried to stop the Prophet from praying.','البخاري ومسلم','Al-Bukhari and Muslim'],
108:['قال بعض المشركين إن النبي صلى الله عليه وسلم لا ولد له يحمل ذكره، فبشره الله بالكوثر، وهو نهر في الجنة.','Some idolaters said the Prophet had no son to carry his name, so Allah gave him the good news of al-Kawthar, a river in Paradise.','أسباب النزول للواحدي، ووصف الكوثر في صحيح مسلم','Al-Wahidi; the river is described in Muslim'],
111:['صعد النبي صلى الله عليه وسلم جبل الصفا ودعا قومه إلى الله، فرد عليه أبو لهب بكلام سيئ، فنزلت السورة.','The Prophet called his people to Allah from Mount Safa, and Abu Lahab answered with bad words. Then the surah was revealed.','البخاري ومسلم','Al-Bukhari and Muslim'],
112:['سأل المشركون النبي صلى الله عليه وسلم أن يصف لهم ربه، فنزلت السورة.','The idolaters asked the Prophet to describe his Lord, and the surah was revealed.','الترمذي، وأسباب النزول للواحدي','At-Tirmidhi; al-Wahidi']};
const ayN=n=>S.lang==='ar'?(n<=10?num(n)+' آيات':num(n)+' آية'):n+' ayahs',mk=id=>MAD.includes(id)?t('مدنية','Madani'):t('مكية','Makki');
const about=id=>'سورة '+sObj(id).ar+'. '+window.TAFSIR[id][0];
/* read aloud only when the teacher's recording of it exists */
const hasAbout=id=>S.lang==='ar'&&!!(window.saraHas&&saraHas(about(id)));
function info(id){const s=sObj(id),z=NZ[id],f=window.TAFSIR[id];
  modal('<div class="qi"><h2>'+esc(sName(s))+'</h2><div class="qi-f"><span><b>'+mk(id)+'</b><small>'+t('مكان النزول','Revealed')+'</small></span><span><b>'+num(s.v.length)+'</b><small>'+t('عدد الآيات','Ayahs')+'</small></span><span><b>'+num(id)+'</b><small>'+t('رقمها في المصحف','Number in the mushaf')+'</small></span></div>'+
  (f?'<h3>'+t('عن ماذا تتحدث؟','What is it about?')+'</h3><p>'+t(f[0],f[1])+'</p>'+(hasAbout(id)?'<button class="btn ghost sm" data-a="qAbout" data-v="'+id+'">🔊 '+t('استمع','Listen')+'</button>':''):'')+
  (z?'<h3>'+t('لماذا نزلت؟','Why was it revealed?')+'</h3><p>'+t(z[0],z[1])+'<small class="src">'+t('المصدر: ','Source: ')+t(z[2],z[3])+'</small></p>':'')+
  '<div class="row"><button class="btn" data-a="qInfoX">'+t('فهمت','OK')+'</button><button class="btn ghost" data-a="qWords" data-v="'+id+'">'+t('معاني الكلمات','Word meanings')+'</button></div></div>')}
let held=false;const pauseL=()=>{held=!!(IL&&!IL.paused);if(held){IL.paused=true;if(IL.a)try{IL.a.pause()}catch(e){}render()}},goOn=()=>{if(held&&IL&&IL.paused){IL.paused=false;if(IL.a&&!IL.a.ended){const q=IL.a.play();q&&q.catch(()=>{})}render()}held=false};
act('qInfo',v=>{pauseL();info(+v)});
act('qInfoX',()=>{shh();closeModal();goOn()});
act('qAbout',v=>{shh();sayL(about(+v),'ar',()=>{},true)});
act('qWords',v=>{shh();closeModal();held=false;const f=ACTT('tfO');f&&f(v)});
const ACTT=n=>v=>{const b=document.createElement('button');b.dataset.a=n;b.dataset.v=v;b.hidden=true;document.body.appendChild(b);b.click();b.remove()};

/* ================= the place of the last lesson ================= */
const mark=()=>{const id=V.id,p=S.surahs[id];if(!id||!p)return;const ay=IL&&IL.phase!=='listen'?IL.ay:p.ay||0,l=S.last;if(l&&l.id===id&&l.ay===ay&&l.d===day())return;S.last={id,ay,d:day()};save()};
const place=()=>{const q=saved4(),p=S.surahs[q.id];return {id:q.id,ay:Math.max(0,Math.min(Number(p?.ay)||0,q.v.length-1))}};
const lastDone=()=>{const d=Q.filter(s=>S.surahs[s.id]&&S.surahs[s.id].stage==='done');if(!d.length)return null;return d.sort((a,b)=>String(S.surahs[b.id].done).localeCompare(String(S.surahs[a.id].done)))[0].id};
/* opening a memorized surah shows its page; going over it again keeps it memorized */
const _sl=startLesson;startLesson=function(id){const p=S.surahs[id],s=sObj(id);if(!s)return;
  if(p&&p.stage!=='done'){
    if(!['read','rep','final'].includes(p.stage))p.stage='read';
    p.ay=Math.max(0,Math.min(Number.isInteger(p.ay)?p.ay:0,s.v.length-1));
    if(!Number.isFinite(p.rep))p.rep=0;
    if(!Number.isFinite(p.ms))p.ms=0
  }
  RX=null;if(p&&p.stage==='done'){ilStop();go('lesson',{id});return}_sl(id)};
const _la=lessonAct;lessonAct=function(a){if(a==='mic'){startRec();return}if(a==='restart'&&S.surahs[V.id].stage==='done'){if(auOk){ilStart(V.id,'listen');return}startSelf();return}_la(a)};

/* ================= hearing the recitation ================= */
const plain=x=>norm(x).replace(/ء/g,''),OPN=new Set('الم المص الر المر كهيعص طه طسم طس يس ص حم عسق ق ن'.split(' '));
/* the best way to put the heard words beside the ayah's words, in order; two joined words count too */
function match(verses,said){const W=[];verses.forEach((v,i)=>wds(v).forEach(w=>{const n=plain(w).replace(/ /g,'');W.push({n,ok:!n||(i<2&&OPN.has(n))})}));const free=W.map(w=>w.ok),h=plain(said).split(' ').filter(Boolean),n=W.length,m=h.length;if(!m||n*m>4e5)return free;
  const near=(a,b)=>lev(a,b)<=Math.max(1,Math.floor(a.length/3))&&(a.length>2||a===b||b.length<=a.length+1),c=[...Array(n+1)].map((_,i)=>{const r=new Int32Array(m+1);r[0]=i;return r}),H=[...Array(n)].map(()=>new Uint8Array(m));for(let j=0;j<=m;j++)c[0][j]=j;
  for(let i=1;i<=n;i++)for(let j=1;j<=m;j++){const e=H[i-1][j-1]=!free[i-1]&&(near(W[i-1].n,h[j-1])||(j<m&&near(W[i-1].n,h[j-1]+h[j])))?1:0;c[i][j]=Math.min(c[i-1][j-1]+(e?0:1),c[i-1][j]+1,c[i][j-1]+1)}
  const ok=free.slice();for(let i=n,j=m;i>0&&j>0;){if(c[i][j]===c[i-1][j]+1)i--;else if(H[i-1][j-1]&&c[i][j]===c[i-1][j-1]){ok[--i]=true;j--}else if(c[i][j]===c[i-1][j-1]+1){i--;j--}else j--}
  for(let i=0;i+1<n;i++)if((!ok[i]||!ok[i+1])&&!free[i]&&h.some(x=>x.length>3&&near(W[i].n+W[i+1].n,x)))ok[i]=ok[i+1]=true;
  return ok}
const Rec=()=>window.SpeechRecognition||window.webkitSpeechRecognition;
/* RX: what is open over the lesson. k 'mic': st ready|on|wait|done|none|denied|net|no|cant; k 'self': the check with buttons */
let RX=null;
const range=()=>{const s=sObj(V.id),n=s.v.length,p=S.surahs[V.id]||{};if(IL)return IL.phase==='listen'?[0,n-1]:IL.phase==='link'?[0,IL.ay]:[IL.ay,IL.ay];if(p.stage==='rep')return p.link?[0,p.ay]:[p.ay,p.ay];return[0,n-1]};
function open(o){pauseL();stopAu();shh();const [a,b]=range();RX=Object.assign({id:V.id,a,b,was:held},o);held=false;render();top()}
function shut(){micOff();const w=RX&&RX.was;RX=null;if(w)held=true;render();goOn();top()}
const startRec=()=>open({k:'mic',st:'ready',ok:[],hide:false});
let M=null;
function micOff(){const m=M;M=null;if(m){clearTimeout(m.t);clearTimeout(m.w);try{m.r&&m.r.abort()}catch(e){}}}
function micOn(){const C=Rec(),x=RX;if(!x||x.k!=='mic')return;if(!C||inClaude){x.st='cant';render();return}micOff();
  const m=M={kept:'',now:'',quiet:0,bad:0,lang:'ar-SA',t0:0};x.st='on';x.ok=[];x.end=false;const vs=sObj(x.id).v.slice(x.a,x.b+1),live=()=>M===m&&RX===x,all=()=>m.kept+' '+m.now;
  const done=()=>{if(!live())return;const had=all().trim();micOff();x.st=had?'done':'none';if(had){x.ok=match(vs,had);x.right=x.ok.every(Boolean)}render();if(x.st==='done'){if(x.right)praise(true);else{sfx('ok');say(t('حاول مرة أخرى'+nm()+'، أنت تستطيع','Try again'+nm()))}}};
  m.done=done;const stop=st=>{if(!live())return;if(all().trim())return done();micOff();x.st=st;render()};
  const go1=()=>{if(!live())return;const r=m.r=new C();m.t0=Date.now();let err='',some=false;r.lang=m.lang;r.interimResults=true;r.maxAlternatives=1;
    /* Chrome on Android repeats its words when it listens on, so there it listens sentence by sentence */
    r.continuous=!/Android/i.test(navigator.userAgent);
    r.onresult=e=>{if(!live())return;let s='';for(let i=0;i<e.results.length;i++)s+=' '+e.results[i][0].transcript;
      /* some phones begin their text again after a breath: what was there before is kept */
      if(m.now&&s.trim().length<m.now.trim().length*.5&&!plain(m.now).startsWith(plain(s)))m.kept=all();
      m.now=s;some=some||!!s.trim();m.quiet=0;x.ok=match(vs,all());paint();if(x.ok.every(Boolean)&&all().trim())setTimeout(done,350)};
    r.onerror=e=>{err=e.error||'x'};
    r.onend=()=>{if(!live()||m.r!==r)return;m.kept=all();m.now='';if(x.end)return done();
      if(err==='not-allowed')return stop('denied');if(err==='audio-capture')return stop('no');if(err==='network')return stop('net');
      if(err==='language-not-supported'&&m.lang!=='ar'){m.lang='ar';return void(m.w=setTimeout(go1,200))}
      if(err==='service-not-allowed'||err==='language-not-supported')return stop('cant');
      if(some){m.quiet=0;m.bad=0}else if(Date.now()-m.t0<1500){if(++m.bad>3)return stop('cant')}else if(++m.quiet>3)return done();
      m.w=setTimeout(go1,some?120:300)};
    try{r.start()}catch(e){stop('cant')}};
  render();go1()}
function micEnd(){const x=RX,m=M;if(!x||!m)return;x.end=true;x.st='wait';render();try{m.r.stop()}catch(e){}m.t=setTimeout(()=>m.done(),2200)}
function paint(){const x=RX;if(!x)return;let last=null;document.querySelectorAll('#rxT .rw').forEach((w,i)=>{const on=!!x.ok[i];w.classList.toggle('y',on);if(on)last=w});const b=$('rxT');if(b&&last&&b.scrollHeight>b.clientHeight)b.scrollTop=last.offsetTop-b.clientHeight/2;const h=$('rxH');if(h&&x.st==='on')h.textContent=t('أسمعك، '+g('أكمل','أكملي'),'I hear you, go on')}
const ayT=x=>{const s=sObj(x.id);let k=0,h='';for(let i=x.a;i<=x.b;i++){h+=wds(s.v[i]).map(w=>{const o=x.ok[k++],c=x.st==='done'?(o?'y':'n'):o?'y':'';return '<span class="rw '+c+'"'+(x.st==='done'&&!o?' data-a="rxHear" data-v="'+i+'" role="button"':'')+'>'+w+'</span>'}).join(' ')+' <span class="n">﴿'+anum(i+1)+'﴾</span> '}return h};
function micHtml(){const x=RX,s=sObj(x.id),st=x.st,say2={ready:t(g('اضغط الميكروفون واقرأ','اضغطي الميكروفون واقرئي'),'Press the microphone and recite'),on:t('أستمع الآن','I am listening'),wait:t('لحظة واحدة','One moment'),
   done:x.right?t('تلاوة صحيحة، أحسنت'+nm(),'All correct, well done'+nm()):t(g('الكلمات الحمراء تحتاج إعادة. المسها لتسمع آيتها','الكلمات الحمراء تحتاج إعادة. المسيها لتسمعي آيتها'),'Repeat the red words. Touch one to hear its ayah'),
   none:t(g('لم أسمع صوتك. قرب الهاتف واقرأ بصوت واضح','لم أسمع صوتك. قربي الهاتف واقرئي بصوت واضح'),'I did not hear you. Hold the phone closer and recite clearly'),
   denied:t('الميكروفون مغلق. يسمح به أحد الوالدين من إعدادات المتصفح ثم نعيد','The microphone is off. A parent can allow it in the browser settings'),no:t('لم أجد ميكروفونا في هذا الجهاز','No microphone was found'),net:t('نحتاج إلى الإنترنت لسماع التلاوة','Hearing a recitation needs the internet'),
   cant:t('هذا المتصفح لا يسمع التلاوة. افتحوا ربيع في كروم أو سفاري، أو سمع لنفسك بالأزرار','This browser cannot hear a recitation. Open Rabee in Chrome or Safari, or check yourself with buttons')}[st];
  const bad=['denied','no','net','cant'].includes(st),on=st==='on';
  return bar(s)+rng(x)+'<div class="card rx"><div class="rx-s"><img src="'+R+'tch-'+(on||st==='wait'?'listen':st==='done'&&x.right?'cheer':'point')+'.webp" alt="" onerror="this.src=\''+R+'tch-wave.webp\'"><p id="rxH" aria-live="polite">'+say2+'</p></div>'+
   '<div class="page small rx-t'+(x.hide&&st!=='done'?' hid':'')+'" id="rxT" lang="ar">'+ayT(x)+'</div>'+
   (bad?'<div class="rx-b"><button class="btn" data-a="rxSelf">'+t('أسمع لنفسي بالأزرار','Check myself with buttons')+'</button>'+(st==='cant'?'':'<button class="btn ghost" data-a="rxMic">'+t('أعد المحاولة','Try again')+'</button>')+'</div>':
   '<div class="rx-m"><button class="l3b" data-a="rxHide">'+pic(x.hide?'ui-scroll':'ui-hide')+'<b>'+(x.hide?t('أظهر الآية','Show'):t('أخف الآية','Hide'))+'</b></button><button class="rx-mic '+(on?'on':'')+'" data-a="'+(on?'rxEnd':'rxMic')+'" '+(st==='wait'?'disabled':'')+'>'+pic('ui-mic')+'<b>'+(on?t('انتهيت','I finished'):st==='wait'?t('لحظة','Wait'):st==='ready'?t('اسمع تلاوتي','Listen to me'):t(g('أعد','أعيدي'),'Again'))+'</b></button><button class="l3b" data-a="rxSelf">'+pic('ui-hand')+'<b>'+t('بالأزرار','Buttons')+'</b></button></div>')+'</div>'}
const bar=s=>'<div class="row l3h"><button class="soft4" data-a="rxX">'+t('الدرس','Lesson')+'</button><b style="flex:1">'+esc(sName(s))+'</b><button class="soft4" data-a="safeHome">'+t('الرئيسية','Home')+'</button></div>';
/* which part: this ayah, from the first ayah to here, or all of the surah */
const rng=x=>{const n=sObj(x.id).v.length,p=S.surahs[x.id]||{},ay=p.stage==='done'?n-1:Math.min(IL&&IL.phase!=='listen'?IL.ay:p.ay||0,n-1),o=[[ay,ay,t('آية '+num(ay+1),'Ayah '+num(ay+1))]];if(ay>0&&ay<n-1)o.push([0,ay,t('من 1 إلى '+num(ay+1),'1 to '+num(ay+1))]);if(n>1)o.push([0,n-1,t('السورة كاملة','Whole surah')]);return '<div class="chips rx-r">'+o.map(z=>'<button class="chip '+(z[0]===x.a&&z[1]===x.b?'on':'')+'" data-a="rxR" data-v="'+z[0]+'|'+z[1]+'">'+z[2]+'</button>').join('')+'</div>'};
act('rxR',v=>{if(!RX)return;const [a,b]=v.split('|').map(Number);micOff();stopAu();Object.assign(RX,{a,b,st:'ready',ok:[],right:false},RX.k==='self'?selfNew(a,b):{});render()});
act('rxX',shut);act('rxMic',()=>{stopAu();if(RX.k!=='mic')Object.assign(RX,{k:'mic',st:'ready',ok:[]});micOn()});act('rxEnd',micEnd);
act('rxHide',()=>{RX.hide=!RX.hide;const on=RX.st==='on';render();if(on)paint()});act('rxHear',v=>{if(auOk)playAy([[RX.id,+v]])});act('rxGo',()=>startRec());

/* ================= the self check: say it, look, and judge it yourself ================= */
const selfNew=(a,b)=>({q:Array.from({length:b-a+1},(_,i)=>a+i),i:0,see:0,open:false,good:0,again:0,over:false,n:b-a+1});
function startSelf(){const [a,b]=range();open(Object.assign({k:'self'},selfNew(a,b)))}
act('rxSelf',()=>{micOff();if(!RX){startSelf();return}Object.assign(RX,{k:'self'},selfNew(RX.a,RX.b));render()});
act('slfW',()=>{const x=RX,n=wds(sObj(x.id).v[x.q[x.i]]).length;x.see=Math.min(n,x.see+1);if(x.see>=n)x.open=true;sfx('tap');render()});
act('slfO',()=>{RX.open=true;sfx('ok');render();if(auOk)playAy([[RX.id,RX.q[RX.i]]])});
act('slfY',()=>nextQ(true));act('slfN',()=>nextQ(false));
act('slfA',()=>{Object.assign(RX,selfNew(RX.a,RX.b));render()});
function nextQ(ok){const x=RX;stopAu();if(ok)x.good++;else{x.again++;x.q.push(x.q[x.i])}x.i++;x.see=0;x.open=false;if(x.i>=x.q.length){x.over=true;S.rv=S.rv||{};if((S.surahs[x.id]||{}).stage==='done'&&x.n===sObj(x.id).v.length){S.rv[x.id]=day();const o=(S.sst=S.sst||{})[x.id]||(S.sst[x.id]={});if(x.again<=2)o.r=1}save();try{window.DWK&&DWK.keepStars(x.id)}catch(e){}render();praise(true)}else{sfx(ok?'ok':'tap');render()}}
function selfHtml(){const x=RX,s=sObj(x.id);if(x.over)return bar(s)+rng(x)+'<div class="card rx result4"><div class="rx-s"><img src="'+R+'tch-cheer.webp" alt="" onerror="this.src=\''+R+'tch-wave.webp\'"><p>'+t('أحسنت'+nm()+'، سمعت '+(x.n===1?'الآية':x.n===2?'آيتين':ayN(x.n)),'Well done'+nm()+', you recited '+ayN(x.n))+(x.again?t('، وأعدت ما نسيته.',' and repeated what you forgot.'):t(' من حفظك من أول مرة.',' the first time.'))+'</p></div><div class="bigst">'+K.starRow(x.again===0?3:x.again<=x.n/2?2:1)+'</div><div class="rx-b"><button class="btn" data-a="slfA">'+t(g('أعد التسميع','أعيدي التسميع'),'Again')+'</button><button class="btn ghost" data-a="rxX">'+t('إلى الدرس','To the lesson')+'</button></div></div>';
  const i=x.q[x.i],ws=wds(s.v[i]);
  return bar(s)+rng(x)+'<div class="card rx"><div class="rx-s"><img src="'+R+'tch-listen.webp" alt=""><p>'+(x.open?t(g('هل قلتها مثلها؟','هل قلتها مثلها؟'),'Did you say it like this?'):t(g('قل الآية ','قولي الآية ')+num(i+1)+' من حفظك','Say ayah '+num(i+1)+' from memory'))+'</p></div><div class="bar"><i style="width:'+Math.round(x.i/x.q.length*100)+'%"></i></div>'+
   '<div class="page small rx-t slf" id="rxT" lang="ar">'+ws.map((w,k)=>'<span class="rw '+(x.open||k<x.see?'':'q')+'">'+w+'</span>').join(' ')+' <span class="n">﴿'+anum(i+1)+'﴾</span></div>'+
   (x.open?'<div class="rx-2"><button class="slf-y" data-a="slfY">'+pic('ui-check')+'<b>'+t('قلتها صحيحة','I was right')+'</b></button><button class="slf-n" data-a="slfN">'+pic('ui-repeat')+'<b>'+t('أعيدها','Once more')+'</b></button></div>':
    '<div class="rx-2"><button class="slf-y" data-a="slfO">'+pic('ui-check')+'<b>'+t('قلتها، أرني الآية','I said it, show me')+'</b></button><button class="slf-n" data-a="slfW">'+pic('ui-bulb')+'<b>'+t('ساعدني بكلمة','Give me a word')+'</b></button></div>')+'</div>'}

/* ================= the lesson page ================= */
const btn=(a,p,x,v,c)=>'<button class="l3b '+(c||'')+'" data-a="'+a+'"'+(v!=null?' data-v="'+v+'"':'')+'>'+pic(p)+'<b>'+x+'</b></button>';
const wardBtn=()=>'<button class="btn l3w'+((S.ay[day()]||0)>=S.goal?' rdy':'')+'" data-a="wardOk">'+t('أنجزت حفظ ورد اليوم','I finished today\'s portion')+'<small>'+num(Math.min(S.ay[day()]||0,S.goal))+'/'+num(S.goal)+' '+t('آيات، ثم الحديث','ayahs, then the hadith')+'</small></button>';
const head=(s,id)=>'<div class="row l3h"><button class="soft4" data-a="leave">'+t('الخريطة','Map')+'</button><button class="l3t" data-a="qInfo" data-v="'+id+'"><b>'+esc(sName(s))+'</b><small>'+mk(id)+' · '+ayN(s.v.length)+' · '+t('معلومات','Info')+'</small></button><button class="soft4" data-a="safeHome">'+t('الرئيسية','Home')+'</button></div>';
const _ih=ilHtml;ilHtml=function(){const h=_ih(),L=IL;if(!L)return h;const s=sObj(L.sid),n=s.v.length,me=L.turn==='c',hid=L.txt==='hide';
  const a=h.indexOf('<div class="aych">'),b=h.indexOf('<div class="row" style="justify-content:center">',a);if(a<0||b<0)return h;
  let mid=h.slice(h.indexOf('</div>',a)+6,b);if(hid&&!me)mid=mid.replace(/class="ayc (f|sm f|sm)"/g,'class="ayc $1 hid"');
  const at=L.phase==='listen'?L.cur:L.ay,p=S.surahs[s.id]||{},far=p.stage==='done'?n:L.phase==='listen'?p.ay||0:Math.max(L.ay,p.ay||0);
  let ch='<div class="aych l3c">';for(let i=0;i<n;i++)ch+='<button class="'+(L.phase!=='listen'&&i<at?'d':'')+(i===at?' c':'')+'" data-a="ilAt" data-v="'+i+'" aria-label="'+t('الآية ','Ayah ')+num(i+1)+'">'+num(i+1)+'</button>';ch+='</div>';
  const st=L.paused?t('توقفنا قليلا','A little break'):me?t('دورك الآن'+nm()+'، '+g('كرر','كرري'),'Your turn'+nm()+', repeat'):L.phase==='listen'?t('نستمع للسورة كاملة أولا','First we listen to the whole surah'):L.phase==='link'?t('نربط الآيات من البداية','We link from the start'):t(g('استمع للآية جيدا','استمعي للآية جيدا'),'Listen carefully');
  let d='';if(L.phase==='rep')for(let i=0;i<5;i++)d+='<i class="'+(i<L.rep?'f':'')+'"></i>';
  return head(s,L.sid)+'<div class="card l3"><div class="l3s"><img src="'+(me&&!L.paused?chHead():R+'tch-'+(L.paused?'wave':'point')+'.webp')+'" alt=""><p>'+st+'</p>'+(d?'<span class="dots">'+d+'</span>':'')+'</div>'+(me&&!L.paused?'<div class="bar ilbar"><i style="animation-duration:'+Math.round(L.wait*ILK)+'ms"></i></div>':'')+ch+'<div class="l3a">'+mid+'</div>'+
   '<div class="l3g">'+btn('ilPrev','ui-back',t('السابقة','Previous'),null,'l3fl'+(at>0?'':' off'))+btn('ilPause',L.paused?'ui-play':'ui-pause',L.paused?t('نكمل','Go on'):t('توقف','Pause'),null,'pri')+btn('ilNext','ui-back',t('الآية التالية','Next ayah'),null,at<n-1?'':'off')+btn('ilRestart','ui-repeat',t('من الأول','Start over'))+
   btn('dwHide',hid?'ui-scroll':'ui-hide',hid?t('أظهر الآية','Show ayah'):t('أخف الآية','Hide ayah'))+btn('dwAll','ui-scroll',t('السورة كاملة','Whole surah'))+btn('recOpen','ui-headphones',t('القارئ','Reciter'))+btn('tfO','ui-question',t('المعاني','Meanings'),L.sid)+'</div>'+
   '<div class="l3v">'+btn('l3Mic','ui-mic',t('اسمع تلاوتي','Listen to me'),null,'mic')+btn('ilManual','ui-hand',t('أسمع لنفسي بالأزرار','Check myself'),null,'slf')+'</div></div>'+wardBtn()};
act('l3Mic',startRec);
act('ilNext',()=>{if(IL)ilStart(IL.sid,null,Math.min(sObj(IL.sid).v.length-1,(IL.phase==='listen'?IL.cur:IL.ay)+1))});
act('ilAt',v=>{if(IL)ilStart(IL.sid,null,+v)});
/* the whole surah is only looked at, so the lesson waits for it */
document.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const a=b.dataset.a;
  if(a==='ilManual'){e.stopImmediatePropagation();e.preventDefault();sfx('tick');startSelf()}
  else if(a==='dwAll'&&IL){e.stopImmediatePropagation();pauseL();const s=sObj(IL.sid);modal('<h2>'+esc(sName(s))+'</h2><div class="page small" style="max-height:62vh;overflow:auto">'+s.v.map((x,i)=>'<span class="'+(i===IL.ay&&IL.phase!=='listen'?'l3n':'')+'">'+x+'</span> <span class="n">﴿'+anum(i+1)+'﴾</span>').join(' ')+'</div><button class="btn" data-a="qInfoX">'+t('إلى الدرس','To the lesson')+'</button>')}
  else if(a==='ilPrev'&&IL&&IL.phase==='listen'){e.stopImmediatePropagation();ilStart(IL.sid,null,Math.max(0,IL.cur-1))}
  else if(a==='recOpen'&&IL){held=!IL.paused}
  else if(a==='recEnd'){setTimeout(()=>{if(held){held=true;goOn()}},0)}},true);

/* Confirm every departure, including a completed portion. */
act('wardOk',()=>{const n=S.ay[day()]||0,ok=n>=S.goal;pauseL();const h0=held;held=false;RX&&(RX=null);
  if(ok||jState().w){wardEnd();return}held=h0;
  modal('<div class="qi"><h2>'+t('هل حفظت ورد اليوم؟','Did you memorize today\'s portion?')+'</h2><p>'+t('سمعت في الدرس '+num(n)+' من '+num(S.goal)+'.','In the lesson: '+num(n)+' of '+num(S.goal)+'.')+'</p><button class="btn" data-a="wardY">'+t('نعم، أنجزته','Yes, I did')+'</button><button class="btn ghost" data-a="qInfoX">'+t('أكمل الحفظ','Keep memorizing')+'</button></div>')});
act('wardY',()=>{held=false;closeModal();wardEnd()});
function wardEnd(){mark();lessonExit4(completeWard,t('حديث اليوم','Today’s hadith'))}
function completeWard(){const j=jState();j.w=1;const first=S.goalDay!==day();if(first)S.goalDay=day();save();const i=Math.max(0,HN.findIndex((_,j)=>!S.naw?.[j]));
  V={v:'home',sub:'nawH',h:i};top();nwRead(i);
  if(first)setTimeout(()=>{if(V.sub==='nawH'&&!$('modal').firstChild)reward(t('أتممت هدف اليوم','You reached today’s goal'))},1500)}

/* ================= the map: at the top the place to go on from, then the surahs ================= */
const goCard=()=>{
  const p=place(),s=sObj(p.id),d=lastDone(),done=S.surahs[p.id]?.stage==='done';
  return '<div class="book4"><button class="sunBtn" data-a="lesson" data-v="'+p.id+'">'+art4('rt-mem')+'<span>'+(done?t('مراجعة','Review'):S.surahs[p.id]?t('أكمل','Continue'):t('ابدأ','Start'))+' · '+esc(sName(s))+'<small>'+t('الآية ','Ayah ')+num(p.ay+1)+' / '+num(s.v.length)+'</small></span></button>'+
  (d&&d!==p.id?'<button class="soft4" data-a="lesson" data-v="'+d+'">'+art4(S.rv?.[d]===day()?'ui-check':'ui-repeat','mini4')+t('مراجعة ','Review ')+esc(sName(sObj(d)))+'</button>':'')+'</div>'
};
const _r=render;render=function(){
  if(V.v!=='lesson'&&RX){micOff();RX=null}
  _r();const a=A();if(!a)return;
  if(V.v==='lesson'){document.body.classList.add('l3on');if(RX){a.innerHTML=RX.k==='mic'?micHtml():selfHtml();return}mark();
    if(IL){a.querySelectorAll('.rb-rec,.tf-b').forEach(e=>e.remove());const c=a.querySelector('.aych .c');if(c){const w=c.parentNode;w.scrollLeft=c.offsetLeft-w.clientWidth/2+20}}
    else{const s=sObj(V.id),p=S.surahs[V.id];if(!p)return;const r=[...a.children].find(x=>x.classList.contains('row'));if(r)r.outerHTML=head(s,V.id);
      const m=a.querySelector('[data-a="mic"]'),acts=a.querySelector('.card .row[style*="justify-content"]');if(acts&&!m)acts.insertAdjacentHTML('beforeend','<button class="btn ghost" data-a="l3Mic">'+t('اسمع تلاوتي','Listen to me')+'</button>');if(acts)acts.insertAdjacentHTML('beforeend','<button class="btn ghost" data-a="rxSelf">'+t('أسمع لنفسي بالأزرار','Check myself with buttons')+'</button>'+(p.stage==='rep'&&p.ay<s.v.length-1?'<button class="btn ghost" data-a="mNext">'+t('الآية التالية','Next ayah')+'</button>':''));
      const tf=a.querySelector('.tf-b');if(tf)tf.remove();if(!a.querySelector('.l3w'))a.insertAdjacentHTML('beforeend',wardBtn())}}
  else document.body.classList.remove('l3on');
  if(V.v==='surahs'&&!V.race&&!V.cert&&!V.lr){const m=a.querySelector('.map,.list');if(!m)return;a.querySelectorAll('.teach').forEach(e=>e.remove());[...a.children].forEach(e=>{if(e.matches('p.mute')||(!S.listView&&e.matches('.bnr')))e.remove()});
    const tg=a.querySelector('[data-a="mapT"]'),stars=[...a.querySelectorAll('.pill')].find(x=>x.textContent.includes('★')),rc=a.querySelector('.rb-rec'),w=document.createElement('div');w.className='q-tl';
    [rc,tg].forEach(e=>{if(!e)return;const p=e.parentNode;w.appendChild(e);if(p!==a&&!p.children.length)p.remove()});if(stars){const p=stars.parentNode;stars.textContent='★ '+num(K.allStars())+'/'+num(Q.length*3);w.appendChild(stars);if(p!==a&&!p.children.length&&!p.textContent.trim())p.remove()}
    a.insertAdjacentHTML('afterbegin',goCard());const card=a.querySelector('.book4'),bar=a.querySelector('[data-a="leave"]')?.closest('.row');if(bar)card.before(bar);
    card.after(w);const viewport=document.createElement('div');viewport.className='path4';m.before(viewport);viewport.appendChild(m);
    requestAnimationFrame(()=>{const cur=m.querySelector('[data-a="lesson"][data-v="'+place().id+'"]');if(cur)viewport.scrollTop+=cur.getBoundingClientRect().top-viewport.getBoundingClientRect().top-36});
    a.querySelectorAll('.map .nd').forEach((b,i)=>{const l=b.querySelector('b');if(Q[i]&&l&&!l.querySelector('small'))l.insertAdjacentHTML('beforeend','<small>'+ayN(Q[i].v.length)+' · '+mk(Q[i].id)+'</small>')})}
  if(V.v==='home'&&V.sub==='tafsir'){const c=a.querySelector('.tf-c'),b=a.querySelector('[data-a="lesson"]');if(c&&b){const id=+b.dataset.v,s=sObj(id);if(!c.querySelector('.qi-l'))c.insertAdjacentHTML('beforeend','<p class="qi-l"><b>'+mk(id)+'</b> · '+ayN(s.v.length)+' · '+t('رقمها في المصحف ','Number ')+num(id)+'</p>'+(NZ[id]?'<h3>'+t('لماذا نزلت؟','Why was it revealed?')+'</h3><p>'+t(NZ[id][0],NZ[id][1])+'<small class="src">'+t('المصدر: ','Source: ')+t(NZ[id][2],NZ[id][3])+'</small></p>':'')+(hasAbout(id)?'<button class="btn ghost sm" data-a="qAbout" data-v="'+id+'">🔊 '+t('استمع','Listen')+'</button>':''))}}
  if(V.v==='home'&&V.sub==='nawH'&&FH[V.h]){const c=a.querySelector('.card'),q=c&&(c.querySelector('.page.hd')||c.querySelector('h2'));if(c&&!c.querySelector('[data-a="h14"]'))q.insertAdjacentHTML('afterend','<button class="btn ghost sm" data-a="h14" data-v="'+V.h+'">'+t('للوالدين: نص الحديث كاملا','Parents: the full hadith')+'</button>')}
  /* the step "memorize" always opens the map, where the child picks */
  if(V.v==='home'&&!V.sub)a.querySelectorAll('#jcard2 [data-a="lesson"]').forEach(b=>{b.dataset.a='go';b.dataset.v='surahs'})};
/* hadiths 8 and 14: the child sees a part of the words and what they teach; the whole text opens with the parents' code */
const FH={7:['الحديث الثامن كاملا','Hadith 8 in full','عن عبد الله بن عمر رضي الله عنهما، أن رسول الله صلى الله عليه وسلم قال:','Abdullah ibn Umar reported that the Prophet said:','أمرت أن أقاتل الناس حتى يشهدوا أن لا إله إلا الله وأن محمدا رسول الله، ويقيموا الصلاة، ويؤتوا الزكاة، فإذا فعلوا ذلك عصموا مني دماءهم وأموالهم إلا بحق الإسلام، وحسابهم على الله','البخاري 25، ومسلم 22','Al-Bukhari 25, Muslim 22'],
 13:['الحديث الرابع عشر كاملا','Hadith 14 in full','عن عبد الله بن مسعود رضي الله عنه، قال رسول الله صلى الله عليه وسلم:','Abdullah ibn Masud reported that the Prophet said:','لا يحل دم امرئ مسلم إلا بإحدى ثلاث: الثيب الزاني، والنفس بالنفس، والتارك لدينه المفارق للجماعة','البخاري 6878، ومسلم 1676','Al-Bukhari 6878, Muslim 1676']};
window.FULLH=FH;
act('h14',v=>{const f=FH[+v]||FH[13];nwStop();askPin(()=>modal('<div class="qi"><h2>'+t(f[0],f[1])+'</h2><p>'+t(f[2],f[3])+'</p><div class="page small" lang="ar" dir="rtl">'+f[4]+'</div><small class="src">'+t(f[5],f[6])+'</small><p>'+t('اشرحوه لطفلكم بما يناسب عمره.','Explain it in words that suit your child\'s age.')+'</p><button class="btn" data-a="close">'+t('إغلاق','Close')+'</button></div>'))});
act('mNext',()=>{const p=S.surahs[V.id];if(p.ay<sObj(V.id).v.length-1){p.ay++;p.rep=0;p.link=false;save();check=null;render();if(auOk)playAy([[V.id,p.ay]])}});
const _go=go;go=function(v,o){micOff();RX=null;held=false;_go(v,o)};
window.QRN={test(id){closeModal();V={v:'lesson',id:+id};held=false;ilStop();render();top();const n=sObj(id).v.length;open(Object.assign({k:'self'},selfNew(0,n-1)))},match,about,NZ,MAD,rx:()=>RX,has:hasAbout};
if($('splash').hidden)render();
})();
