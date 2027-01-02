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
let held=false;
const pauseL=()=>{held=!!(IL?.a&&!IL.paused);if(held){pauseTurn(IL);render()}},goOn=()=>{if(held&&IL?.a&&IL.paused){IL.paused=false;IL.resume();render()}held=false};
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
/* RX: the recitation, open over the lesson. It shows the whole surah and begins from its first ayah, wherever it was opened from.
   k 'mic' the phone listens: st ready|on|wait|done|none|denied|net|no|cant; k 'self' the check with buttons.
   i the ayah we are at, hide the words are covered, res[i] 'y'|'n' how an ayah went, W[i] its words one by one,
   see/open the help on this ayah in the self check, again how many were repeated */
let RX=null;
const range=()=>{const s=sObj(V.id),n=s.v.length,p=S.surahs[V.id]||{};if(IL)return ['listen','final','done'].includes(IL.phase)?[0,n-1]:IL.phase==='link'?[0,IL.ay]:[IL.ay,IL.ay];if(p.stage==='rep')return p.link?[0,p.ay]:[p.ay,p.ay];return[0,n-1]};
const fresh=k=>({k,n:sObj(V.id).v.length,i:0,res:{},W:{},ok:[],see:0,open:false,again:0,over:false,right:false,hide:k==='self',st:'ready'});
function open(k){pauseL();stopAu();shh();RX=Object.assign({id:V.id,was:held},fresh(k));held=false;render();top()}
function shut(){micOff();const w=RX&&RX.was;RX=null;if(w)held=true;render();goOn();top()}
const startRec=()=>open('mic'),startSelf=()=>open('self');
/* every ayah said right, from the first to the last */
const whole=x=>Array.from({length:x.n},(_,i)=>x.res[i]==='y').every(Boolean);
function finish(x){x.over=true;S.rv=S.rv||{};if((S.surahs[x.id]||{}).stage==='done'&&whole(x)){S.rv[x.id]=day();const o=(S.sst=S.sst||{})[x.id]||(S.sst[x.id]={});if(x.again<=2)o.r=1}save();try{window.DWK&&DWK.keepStars(x.id)}catch(e){}render();praise(true)}
let M=null;
function micOff(){const m=M;M=null;if(m){clearTimeout(m.t);clearTimeout(m.w);try{m.r&&m.r.abort()}catch(e){}}}
/* only what the child reached is judged: the ayahs up to the one where most of the words were still heard */
function judge(x){const s=sObj(x.id),L=[];let k=0,sc=0,best=-1e9,J=0;for(let i=x.a;i<x.n;i++){const n=wds(s.v[i]).length,o=x.ok.slice(k,k+n),y=o.filter(Boolean).length;k+=n;L.push(o);sc+=y*2-n;if(sc>=best){best=sc;J=L.length-1}}
  let bad=-1;for(let j=0;j<=J;j++){const i=x.a+j,y=L[j].every(Boolean);x.W[i]=L[j];x.res[i]=y?'y':'n';if(!y&&bad<0)bad=i}
  x.right=bad<0;x.i=bad>=0?bad:Math.min(x.n-1,x.a+J+1)}
function micOn(){const C=Rec(),x=RX;if(!x||x.k!=='mic')return;if(!C||inClaude){x.st='cant';render();return}micOff();
  const m=M={kept:'',now:'',quiet:0,bad:0,lang:'ar-SA',t0:0};if(whole(x)){x.res={};x.W={};x.i=0}x.a=x.i;x.st='on';x.ok=[];x.end=false;for(let i=x.a;i<x.n;i++){delete x.res[i];delete x.W[i]}const vs=sObj(x.id).v.slice(x.a),live=()=>M===m&&RX===x,all=()=>m.kept+' '+m.now;
  const done=()=>{if(!live())return;const had=all().trim();micOff();x.st=had?'done':'none';if(had){x.ok=match(vs,had);judge(x)}if(x.st==='done'&&whole(x)&&IL&&IL.phase==='done'){finish(x);return}render();if(x.st==='done'){if(x.right){praise(true);matched(x)}else{sfx('ok');say(t('حاول مرة أخرى'+nm()+'، أنت تستطيع','Try again'+nm()))}}};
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
function paint(){const x=RX;if(!x)return;const ws=[...document.querySelectorAll('#rxT .rw')],s=sObj(x.id),o=s.v.slice(0,x.a).reduce((n,v)=>n+wds(v).length,0);let last=null;x.ok.forEach((v,k)=>{const w=ws[o+k];if(w){w.classList.toggle('y',!!v);if(v)last=w}});const b=$('rxT');if(b&&last&&b.scrollHeight>b.clientHeight)b.scrollTop=last.offsetTop-b.clientHeight/2;const h=$('rxH');if(h&&x.st==='on')h.textContent=t('أسمعك، '+g('أكمل','أكملي'),'I hear you, go on')}
/* the whole surah; the ayah we are at is lit, and a touch on an ayah goes to it */
const ayT=x=>{const s=sObj(x.id);return s.v.map((v,i)=>{const cur=i===x.i,W=x.W[i],bare=!x.hide||x.k==='self'&&(x.res[i]==='y'||cur&&x.open);return '<span class="ay7'+(cur&&!x.over?' cur':'')+(x.res[i]==='y'?' ok7':'')+'" data-a="rxAt" data-v="'+i+'" role="button">'+wds(v).map((w,k)=>{const r=W?W[k]?'y':'n':'';return '<span class="rw '+(r||(bare||cur&&x.k==='self'&&k<x.see?'':'q'))+'"'+(r==='n'?' data-a="rxHear" data-v="'+i+'" role="button"':'')+'>'+w+'</span>'}).join(' ')+' <span class="n">﴿'+anum(i+1)+'﴾</span></span>'}).join(' ')};
/* previous ayah, which one, next ayah, and the eye that covers or shows the words */
const nav7=x=>'<div class="nv7"><button class="ar7" data-a="rxAt" data-v="'+(x.i-1)+'" '+(x.i?'':'disabled')+' aria-label="'+t('الآية السابقة','Previous ayah')+'">'+pic('ui-back')+'</button><b>'+t('الآية '+num(x.i+1)+' من '+num(x.n),'Ayah '+num(x.i+1)+' of '+num(x.n))+'</b><button class="ar7 nx7" data-a="rxAt" data-v="'+(x.i+1)+'" '+(x.i<x.n-1?'':'disabled')+' aria-label="'+t('الآية التالية','Next ayah')+'">'+pic('ui-back')+'</button><button class="eye7" data-a="rxHide" aria-pressed="'+!x.hide+'">'+pic(x.hide?'ui-scroll':'ui-hide')+'<span>'+(x.hide?t('أظهر الآيات','Show'):t('أخف الآيات','Hide'))+'</span></button></div>';
function micHtml(){const x=RX,s=sObj(x.id),st=x.st,say2={ready:t(g('اضغط الميكروفون واقرأ','اضغطي الميكروفون واقرئي'),'Press the microphone and recite'),on:t('أستمع الآن','I am listening'),wait:t('لحظة واحدة','One moment'),
   done:x.right?t('تلاوة صحيحة، أحسنت'+nm(),'All correct, well done'+nm()):t(g('الكلمات الحمراء تحتاج إعادة. المسها لتسمع آيتها','الكلمات الحمراء تحتاج إعادة. المسيها لتسمعي آيتها'),'Repeat the red words. Touch one to hear its ayah'),
   none:t(g('لم أسمع صوتك. قرب الهاتف واقرأ بصوت واضح','لم أسمع صوتك. قربي الهاتف واقرئي بصوت واضح'),'I did not hear you. Hold the phone closer and recite clearly'),
   denied:t('الميكروفون مغلق. يسمح به أحد الوالدين من إعدادات المتصفح ثم نعيد','The microphone is off. A parent can allow it in the browser settings'),no:t('لم أجد ميكروفونا في هذا الجهاز','No microphone was found'),net:t('نحتاج إلى الإنترنت لسماع التلاوة','Hearing a recitation needs the internet'),
   cant:t('هذا المتصفح لا يسمع التلاوة. افتحوا ربيع في كروم أو سفاري، أو سمع لنفسك بالأزرار','This browser cannot hear a recitation. Open Rabee in Chrome or Safari, or check yourself with buttons')}[st];
  const bad=['denied','no','net','cant'].includes(st),on=st==='on';
  if(x.over)return overHtml(x,s);const red=x.res[x.i]==='n';
  return bar(s)+nav7(x)+'<div class="card rx"><div class="rx-s"><img src="'+R+'tch-'+(on||st==='wait'?'listen':st==='done'&&x.right?'cheer':'point')+'.webp" alt="" onerror="this.src=\''+R+'tch-wave.webp\'"><p id="rxH" aria-live="polite">'+say2+'</p></div>'+
   '<div class="page small rx-t slf" id="rxT" lang="ar">'+ayT(x)+'</div>'+
   (bad?'<div class="rx-b"><button class="btn" data-a="rxSelf">'+t('أسمع لنفسي بالأزرار','Check myself with buttons')+'</button>'+(st==='cant'?'':'<button class="btn ghost" data-a="rxMic">'+t('أعد المحاولة','Try again')+'</button>')+'</div>':
   '<div class="rx-m m7"><button class="rx-mic '+(on?'on':'')+'" data-a="'+(on?'rxEnd':'rxMic')+'" '+(st==='wait'?'disabled':'')+'>'+pic('ui-mic')+'<b>'+(on?t('انتهيت','I finished'):st==='wait'?t('لحظة','Wait'):red?t(g('أعد الآية ','أعيدي الآية ')+num(x.i+1),'Repeat ayah '+num(x.i+1)):x.i&&!whole(x)?t(g('اسمعني من الآية ','اسمعيني من الآية ')+num(x.i+1),'Listen from ayah '+num(x.i+1)):t('استمع تلاوتي','Listen to me'))+'</b></button><button class="l3b" data-a="rxSelf">'+pic('ui-hand')+'<b>'+t('بالأزرار','Buttons')+'</b></button></div>')+'</div>'}
const bar=s=>'<div class="row l3h"><button class="soft4" data-a="rxX">'+t('الدرس','Lesson')+'</button><b style="flex:1">'+esc(sName(s))+'</b><button class="soft4" data-a="safeHome">'+t('الرئيسية','Home')+'</button></div>';
act('rxAt',v=>{const x=RX;if(!x||x.over||+v<0||+v>=x.n)return;micOff();stopAu();Object.assign(x,{i:+v,see:0,open:false});if(x.k==='mic')x.st='ready';sfx('tap');render()});
act('rxX',shut);act('rxMic',()=>{stopAu();if(RX.k!=='mic')Object.assign(RX,fresh('mic'));micOn()});act('rxEnd',micEnd);
act('rxHide',()=>{RX.hide=!RX.hide;const on=RX.st==='on';render();if(on)paint()});act('rxHear',v=>{if(auOk)playAy([[RX.id,+v]])});act('rxGo',()=>startRec());

/* ================= the self check: say it, look, and judge it yourself ================= */
act('rxSelf',()=>{micOff();if(!RX){startSelf();return}Object.assign(RX,fresh('self'));render()});
act('slfW',()=>{const x=RX,n=wds(sObj(x.id).v[x.i]).length;x.see=Math.min(n,x.see+1);if(x.see>=n)x.open=true;sfx('tap');render()});
act('slfO',()=>{RX.open=true;sfx('ok');render();if(auOk)playAy([[RX.id,RX.i]])});
act('slfY',()=>{const x=RX;stopAu();x.res[x.i]='y';x.see=0;x.open=false;if(x.i>=x.n-1){finish(x);return}x.i++;sfx('ok');render()});
/* once more: the same ayah is covered again and said again */
act('slfN',()=>{const x=RX;stopAu();x.again++;x.res[x.i]='n';x.see=0;x.open=false;sfx('tap');render()});
act('slfA',()=>{Object.assign(RX,fresh(RX.k));render()});
function overHtml(x,s){const n=Object.values(x.res).filter(r=>r==='y').length;return bar(s)+'<div class="card rx result4"><div class="rx-s"><img src="'+R+'tch-cheer.webp" alt="" onerror="this.src=\''+R+'tch-wave.webp\'"><p>'+t('أحسنت'+nm()+'، سمعت '+(n===1?'آية':n===2?'آيتين':ayN(n)),'Well done'+nm()+', you recited '+ayN(n))+(x.again?t('، وأعدت ما نسيته.',' and repeated what you forgot.'):t(' من حفظك من أول مرة.',' the first time.'))+'</p></div><div class="bigst">'+K.starRow(x.again===0?3:x.again<=x.n/2?2:1)+'</div><div class="rx-b">'+(x.again?['slfA','rxX']:['rxX','slfA']).map((a,k)=>'<button class="btn'+(k?' ghost':'')+'" data-a="'+a+'">'+(a==='rxX'?t('إلى الدرس','To the lesson'):t(g('أعد التسميع','أعيدي التسميع'),'Again'))+'</button>').join('')+'</div></div>'}
function selfHtml(){const x=RX,s=sObj(x.id),i=x.i;if(x.over)return overHtml(x,s);
  return bar(s)+nav7(x)+'<div class="card rx"><div class="rx-s"><img src="'+R+'tch-listen.webp" alt=""><p>'+(x.open?t('هل قلتها مثلها؟','Did you say it like this?'):t(g('قل الآية ','قولي الآية ')+num(i+1)+' من حفظك','Say ayah '+num(i+1)+' from memory'))+'</p></div>'+
   '<div class="page small rx-t slf" id="rxT" lang="ar">'+ayT(x)+'</div>'+
   (x.open?'<div class="rx-2"><button class="slf-y" data-a="slfY">'+pic('ui-check')+'<b>'+t('قلتها صحيحة','I was right')+'</b></button><button class="slf-n" data-a="slfN">'+pic('ui-repeat')+'<b>'+t('أعيدها','Once more')+'</b></button></div>':
    '<div class="rx-2"><button class="slf-y" data-a="slfO">'+pic('ui-check')+'<b>'+t('قلتها، أرني الآية','I said it, show me')+'</b></button><button class="slf-n" data-a="slfW">'+pic('ui-bulb')+'<b>'+t('ساعدني بكلمة','Give me a word')+'</b></button></div>')+'</div>'}

/* ================= the lesson page ================= */
/* One listening turn, then one confirmed child turn. An interrupted recording
   can never count as a repetition. Only the fifth confirmation calls countAyah. */
const goal=()=>stWird()||!!todayLog().g?.w;
const at=L=>L.phase==='listen'?L.cur:L.ay;
function restore(id,ph,ay){
  const p=S.surahs[id]||{},n=sObj(id).v.length;
  const phase=ay!=null?'rep':ph||(p.stage==='done'?'done':p.stage==='final'?'final':p.stage==='rep'?p.link?'link':'rep':'listen');
  const pos=Math.min(n-1,Math.max(0,ay??(ph?0:p.ay||0)));
  return {sid:id,phase,cur:phase==='listen'?ph?0:Math.min(n-1,p.cur||0):pos,ay:pos,turn:phase==='final'?'c':'ready',
    rep:ay!=null||ph?0:Math.min(4,p.rep||0),txt:'all',paused:false,failed:false}
}
function begin(id,ph,ay){
  ilStop();shh();stopAu();held=false;IL=restore(id,ph,ay);top();render()
}
function remember(L){
  const p=S.surahs[L.sid];if(!p||p.stage==='done')return;
  p.stage=L.phase==='listen'?'read':L.phase==='final'?'final':'rep';
  p.rep=L.rep;p.ay=L.ay;p.link=L.phase==='link';save()
}
function detach(L){
  if(!L)return;clearTimeout(L.timer);
  if(L.a){L.a.onended=L.a.onerror=L.a.ontimeupdate=null;L.a.pause();L.a=null}
}
function hint(L){
  const line=L.phase==='done'||L.finished?'أحسنت':g('دورك الآن كرر','دورك الآن كرري');
  if(!S.mute&&window.saraHas?.(line))sayL(line,'ar',()=>{});
}
function childTurn(L,failed=false){
  detach(L);L.turn='c';L.failed=failed;L.paused=false;render();
  if(!L.rep&&L.phase!=='listen')hint(L)
}
function listen(L,from){
  if(!L||IL!==L||RX)return;
  shh();stopAu();detach(L);L.failed=false;L.paused=false;L.turn='t';
  const n=sObj(L.sid).v.length;
  L.cur=from??(L.phase==='rep'?L.ay:L.phase==='listen'?L.cur:0);
  {const p=S.surahs[L.sid];if(p&&L.phase==='listen'&&p.stage!=='done'&&p.cur!==L.cur){p.cur=L.cur;save()}}
  const end=L.phase==='listen'||L.phase==='final'?n-1:L.ay;
  const a=L.a=new Audio(recUrl(L.sid,L.cur)),live=()=>IL===L&&L.a===a;
  const fail=()=>{if(live())childTurn(L,true)};
  a.onerror=fail;
  a.onended=()=>{
    if(!live())return;
    if(L.cur<end)return listen(L,L.cur+1);
    if(L.phase==='listen'){
      L.phase='rep';L.ay=L.cur=L.rep=0;remember(L);listen(L);return
    }
    childTurn(L)
  };
  L.resume=()=>{
    clearTimeout(L.timer);
    const start=a.currentTime;L.timer=setTimeout(()=>{if(live()&&!L.paused&&a.currentTime===start)fail()},8000);
    try{a.play()?.catch(fail)}catch(e){fail()}
  };
  render();L.resume()
}
function pauseTurn(L){
  if(!L.a)return;
  L.paused=true;clearTimeout(L.timer);L.a.pause()
}
function nextTurn(L){
  if(L!==IL||RX)return;
  shh();detach(L);L.paused=false;
  const s=sObj(L.sid),p=S.surahs[L.sid];
  if(L.phase==='listen'){L.phase='rep';L.ay=L.rep=0}
  else if(L.phase==='rep'){
    if(++L.rep===5){
      L.earned=L.ay;
      if(L.ay>0)L.phase='link';
      else if(s.v.length===1)L.phase='final';
      else L.ay++;
      L.rep=0;remember(L);countAyah();
      if(goal()&&!L.extra){L.finished=true;L.turn='ready';render();EARN7('a');return}
      L.turn='ready';render();EARN7('a',()=>{if(IL!==L||RX)return;if(L.phase==='final'){L.turn='c';render();hint(L)}else listen(L)});return
    }
  }else if(L.phase==='link'){
    if(L.ay===s.v.length-1)L.phase='final';else{L.ay++;L.phase='rep'}
  }else if(L.phase==='final'){
    L.phase='done';L.turn='ready';
    if(p.stage!=='done'){p.stage='done';p.done=day();save();K.keepStars(L.sid);reward(t('أتممت حفظ ','You memorized ')+sName(s));setTimeout(()=>EARN7('s'),300)}
    render();return
  }else return startSelf();
  remember(L);
  if(L.phase==='final'){L.turn='c';render();hint(L)}
  else listen(L)
}
function primary(L){
  if(L.finished)return ['wardOk','ui-check',t('أنجزت · إلى الحديث','Done · Hadith')];
  if(L.phase==='done')return ['ilManual','ui-medal',t('أراجع','Review')];
  if(L.turn==='t')return ['qTurn',L.paused?'ui-play':'ui-pause',L.paused?t('أكمل','Resume'):t('توقف','Pause')];
  if(L.turn==='ready')return ['qTurn','ui-headphones',t('أستمع','Listen')];
  return ['qTurn','ui-check',L.phase==='listen'?t('قرأت السورة','I read it'):L.phase==='final'?t('سمّعت السورة','I recited it'):L.phase==='link'?t('الآية التالية','Next ayah'):t('ردّدت','I repeated it')]
}
function tool(a,p,label,v='',off=false){
  return '<button class="soft4" data-a="'+a+'" data-v="'+v+'" '+(off?'disabled':'')+'>'+pic(p)+'<b>'+label+'</b></button>'
}
function tray(){
  const L=IL,s=sObj(L.sid),i=at(L),k=L.sid,hide=L.txt==='hide';
  pauseTurn(L);shh();render();
  modal('<section class="kit4"><button class="soft4" data-a="qClose">'+t('العودة للدرس','Back to lesson')+'</button><div>'+
    tool('recOpen','ui-headphones',t('القارئ','Reciter'))+tool('dwAll','ui-scroll',t('السورة كاملة','Whole surah'))+
    tool('dwHide',hide?'ui-scroll':'ui-hide',hide?t('أظهر النص','Show text'):t('أخف النص','Hide text'))+
    tool('ilRestart','ui-repeat',t('من الأول','Start over'))+
    tool('ilPrev','ui-back',t('السابقة','Previous'),'',!i)+tool('ilNext','ui-back',t('التالية','Next'),'',i>=s.v.length-1)+
    tool('qJump','ui-flag',t('اختر آية','Jump to ayah'))+tool('qInfo','ui-bulb',t('عن السورة','About'),k)+
    tool('l3Mic','ui-mic',t('سمّع بصوتك','Recite aloud'))+tool('ilManual','ui-hand',t('تسميع بالأزرار','Check myself'))+
    tool('tfO','ui-question',t('المعاني','Meanings'),k)+tool('qAgain','ui-ear',t('أعد الاستماع','Listen again'))+
    tool('qRead','rt-mem',t('أقرأ بنفسي','Read myself'))+tool('leave','ui-back',t('خريطة السور','Surah map'))+
    (L.finished?tool('qMore','ui-plus',t('أحفظ المزيد','Keep going')):tool('wardOk','ui-check',t('أنجزت حفظ ورد اليوم','I finished today\'s portion')))+
    (S.surahs[k].stage==='done'?tool('dwCert','ui-medal',t('شهادتي','Certificate'),k)+tool('dwRace','ui-flag',t('اختبر نفسك','Test yourself'),k):'')+
    '</div></section>')
}
act('qTray',tray);
act('qClose',()=>{closeModal();render()});
act('qJump',()=>modal('<section class="kit4"><button class="soft4" data-a="qTray">'+t('رجوع','Back')+'</button><div class="jump4">'+sObj(V.id).v.map((v,i)=>'<button class="soft4" data-a="ilAt" data-v="'+i+'">'+num(i+1)+'</button>').join('')+'</div></section>'));
act('qHint',()=>{if(!IL)return;if(IL.a&&!IL.paused){pauseTurn(IL);render()}
  if(IL.turn==='c'||IL.finished||IL.phase==='done')hint(IL);
  else if(IL.a){shh();IL.paused=false;IL.resume();render()}else listen(IL)
});
act('qTurn',()=>{
  const L=IL;if(!L)return;
  if(L.turn==='t'){if(L.paused){L.paused=false;L.resume()}else pauseTurn(L);render()}
  else if(L.turn==='c')nextTurn(L);else listen(L)
});
act('qMore',()=>{closeModal();IL.extra=true;IL.finished=false;render()});
act('qRead',()=>{closeModal();if(IL.phase==='done')return startSelf();IL.finished=false;IL.extra=goal();childTurn(IL)});
act('qAgain',()=>{closeModal();if(IL.phase==='done')begin(V.id,'listen');IL.extra=goal();IL.finished=false;listen(IL)});
act('l3Mic',startRec);
function jump(i){closeModal();begin(V.id,null,i);IL.extra=goal();remember(IL);listen(IL)}
act('ilNext',()=>jump(at(IL)+1));act('ilAt',v=>jump(+v));
function verse(s,i){
  return '<div class="ayc" dir="rtl" lang="ar" data-i="'+i+'">'+wds(s.v[i]).map(w=>'<span class="aw" data-w="'+((norm(w).length||0)+1)+'">'+w+'</span>').join(' ')+' <span class="seal4">﴿'+anum(i+1)+'﴾</span></div>'
}
function room(){
  const L=IL,s=sObj(V.id),i=L.finished?L.earned??at(L):at(L),[action,icon,title]=primary(L);
  const full=!L.finished&&(L.phase==='final'||L.phase==='done'||L.turn==='c'&&L.phase==='listen');
  const verses=full?s.v:L.turn==='c'&&L.phase==='link'?s.v.slice(0,L.ay+1):null;
  const text=L.txt==='hide'?pic('ui-hide'):verses?verses.map((_,j)=>verse(s,j)).join(''):verse(s,i);
  const filled=L.finished?5:L.rep,beads=L.phase==='rep'||L.finished?'<span class="beads4" aria-label="'+num(filled)+'/5">'+[0,1,2,3,4].map(k=>'<i class="'+(filled>k?'lit':'')+'"></i>').join('')+'</span>':'';
  return '<section class="lesson4"><header><button data-a="safeHome" aria-label="'+t('الرئيسية','Home')+'">'+pic('ui-back')+'</button><b>'+esc(sName(s))+(full||s.v.length>1&&!L.finished?'':' · '+num(i+1))+'</b><button data-a="qTray" aria-label="'+t('أدوات الدرس','Lesson tools')+'">'+pic('ui-bulb')+'</button></header>'+
    '<div class="verse4"><div class="ink4'+(verses?'':' fit4" data-min="27')+'">'+text+'</div></div>'+
    (full||L.finished||s.v.length<2?'':'<nav class="nv7 ls7"><button class="ar7" data-a="ilPrev" '+(i?'':'disabled')+' aria-label="'+t('الآية السابقة','Previous ayah')+'">'+pic('ui-back')+'</button><b>'+t('الآية '+num(i+1)+' من '+num(s.v.length),'Ayah '+num(i+1)+' of '+num(s.v.length))+'</b><button class="ar7 nx7" data-a="ilNext" '+(i<s.v.length-1?'':'disabled')+' aria-label="'+t('الآية التالية','Next ayah')+'">'+pic('ui-back')+'</button></nav>')+
    '<button class="sara4" data-a="qHint" aria-label="'+t('المعلمة سارة','Teacher Sara')+'">'+pic('tch-'+(L.finished||L.phase==='done'?'cheer':L.turn==='c'?'listen':'point'))+
    '<b>'+(L.finished||L.phase==='done'?t('أحسنت','Well done'):L.failed?t('تعذر الصوت · اقرأ','Audio unavailable · Read'):L.turn==='c'?t('دورك الآن','Your turn'):L.paused?t('متابعة','Resume'):t('استمع','Listen'))+'</b></button>'+
    '<button class="sunBtn" data-a="'+action+'">'+pic(icon)+'<span>'+title+beads+'</span></button></section>'
}
/* the whole surah is only looked at, so the lesson waits for it */
document.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(!b)return;const a=b.dataset.a;
  if(V.v!=='lesson'||!IL)return;
  if(b.closest('.kit4')&&!['qJump','qTray','qClose'].includes(a))closeModal();
  if(['safeHome','leave','wardOk'].includes(a)){pauseTurn(IL);shh();render()}
  if(a==='ilManual'){e.stopImmediatePropagation();e.preventDefault();startSelf()}
  else if(a==='ilPrev'){e.stopImmediatePropagation();jump(at(IL)-1)}
  else if(a==='ilRestart'){e.stopImmediatePropagation();begin(V.id,'listen');IL.extra=goal();remember(IL);listen(IL)}
  else if(a==='dwAll'){e.stopImmediatePropagation();const s=sObj(IL.sid);modal('<section class="kit4"><button class="soft4" data-a="qClose">'+t('الدرس','Lesson')+'</button><article class="ink4">'+s.v.map((_,i)=>verse(s,i)).join('')+'</article></section>')}
},true);

/* A finished portion leads the child on without the parents' code. A portion learned elsewhere is confirmed first. */
act('wardOk',()=>{const n=S.ay[day()]||0;if(goal()||jState().w){wardEnd();return}
  modal('<div class="qi"><h2>'+t('هل حفظت ورد اليوم؟','Did you memorize today\'s portion?')+'</h2><p>'+t('سمعت في الدرس '+num(n)+' من '+num(S.goal)+'.','In the lesson: '+num(n)+' of '+num(S.goal)+'.')+'</p><button class="btn" data-a="wardY">'+t('نعم، أنجزته','Yes, I did')+'</button><button class="btn ghost" data-a="qInfoX">'+t('أكمل الحفظ','Keep memorizing')+'</button></div>')});
act('wardY',()=>{closeModal();wardEnd()});
function wardEnd(){mark();ilStop();completeWard()}
function completeWard(){const j=jState();j.w=1;const first=S.goalDay!==day();if(first)S.goalDay=day();save();const i=nwDay();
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
  if(V.v==='lesson'){document.body.classList.add('l3on');
    if(RX){a.innerHTML=RX.k==='mic'?micHtml():selfHtml();return}
    mark();K.keepStars(V.id)}
  else document.body.classList.remove('l3on');
  if(V.v==='surahs'&&!V.race&&!V.cert&&!V.lr){const m=a.querySelector('.map,.list');if(!m)return;a.querySelectorAll('.teach').forEach(e=>e.remove());[...a.children].forEach(e=>{if(e.matches('p.mute')||(!S.listView&&e.matches('.bnr')))e.remove()});
    const tg=a.querySelector('[data-a="mapT"]'),stars=[...a.querySelectorAll('.pill')].find(x=>x.textContent.includes('★')),rc=a.querySelector('.rb-rec'),w=document.createElement('div');w.className='q-tl';
    [rc,tg].forEach(e=>{if(!e)return;const p=e.parentNode;w.appendChild(e);if(p!==a&&!p.children.length)p.remove()});if(stars){const p=stars.parentNode;stars.textContent='★ '+num(K.allStars())+'/'+num(Q.length*3);w.appendChild(stars);if(p!==a&&!p.children.length&&!p.textContent.trim())p.remove()}
    a.insertAdjacentHTML('afterbegin',goCard());const card=a.querySelector('.book4'),bar=a.querySelector('[data-a="leave"]')?.closest('.row');if(bar)card.before(bar);
    card.after(w);const viewport=document.createElement('div');viewport.className='path4';m.before(viewport);viewport.appendChild(m);
    requestAnimationFrame(()=>{const cur=m.querySelector('[data-a="lesson"][data-v="'+place().id+'"]');if(cur)viewport.scrollTop+=cur.getBoundingClientRect().top-viewport.getBoundingClientRect().top-(m.classList.contains("map")?18:36)});
    a.querySelectorAll('.map .nd').forEach((b,i)=>{const l=b.querySelector('b');if(Q[i]&&l&&!l.querySelector('small'))l.insertAdjacentHTML('beforeend','<small>'+ayN(Q[i].v.length)+' · '+mk(Q[i].id)+'</small>')})}
  if(V.v==='home'&&V.sub==='tafsir'){const c=a.querySelector('.tf-c'),b=a.querySelector('[data-a="lesson"]');if(c&&b){const id=+b.dataset.v,s=sObj(id);if(!c.querySelector('.qi-l'))c.insertAdjacentHTML('beforeend','<p class="qi-l"><b>'+mk(id)+'</b> · '+ayN(s.v.length)+' · '+t('رقمها في المصحف ','Number ')+num(id)+'</p>'+(NZ[id]?'<h3>'+t('لماذا نزلت؟','Why was it revealed?')+'</h3><p>'+t(NZ[id][0],NZ[id][1])+'<small class="src">'+t('المصدر: ','Source: ')+t(NZ[id][2],NZ[id][3])+'</small></p>':'')+(hasAbout(id)?'<button class="btn ghost sm" data-a="qAbout" data-v="'+id+'">🔊 '+t('استمع','Listen')+'</button>':''))}}

  /* the step "memorize" always opens the map, where the child picks */
  if(V.v==='home'&&!V.sub)a.querySelectorAll('#jcard2 [data-a="lesson"]').forEach(b=>{b.dataset.a='go';b.dataset.v='surahs'})};
/* hadiths 8 and 14: the child sees a part of the words and what they teach; the whole text opens with the parents' code */
const FH={7:['الحديث الثامن كاملا','Hadith 8 in full','عن عبد الله بن عمر رضي الله عنهما، أن رسول الله صلى الله عليه وسلم قال:','Abdullah ibn Umar reported that the Prophet said:','أمرت أن أقاتل الناس حتى يشهدوا أن لا إله إلا الله وأن محمدا رسول الله، ويقيموا الصلاة، ويؤتوا الزكاة، فإذا فعلوا ذلك عصموا مني دماءهم وأموالهم إلا بحق الإسلام، وحسابهم على الله','البخاري 25، ومسلم 22','Al-Bukhari 25, Muslim 22'],
 13:['الحديث الرابع عشر كاملا','Hadith 14 in full','عن عبد الله بن مسعود رضي الله عنه، قال رسول الله صلى الله عليه وسلم:','Abdullah ibn Masud reported that the Prophet said:','لا يحل دم امرئ مسلم إلا بإحدى ثلاث: الثيب الزاني، والنفس بالنفس، والتارك لدينه المفارق للجماعة','البخاري 6878، ومسلم 1676','Al-Bukhari 6878, Muslim 1676']};
window.FULLH=FH;
act('h14',v=>{const f=FH[+v]||FH[13];nwStop();render();askPin(()=>modal('<div class="qi"><h2>'+t(f[0],f[1])+'</h2><p>'+t(f[2],f[3])+'</p><div class="page small" lang="ar" dir="rtl">'+f[4]+'</div><small class="src">'+t(f[5],f[6])+'</small><p>'+t('اشرحوه لطفلكم بما يناسب عمره.','Explain it in words that suit your child\'s age.')+'</p><button class="btn" data-a="close">'+t('إغلاق','Close')+'</button></div>'))});
act('mNext',()=>{const p=S.surahs[V.id];if(p.ay<sObj(V.id).v.length-1){p.ay++;p.rep=0;p.link=false;save();check=null;render();if(auOk)playAy([[V.id,p.ay]])}});
const _go=go;go=function(v,o){micOff();RX=null;held=false;_go(v,o)};
function view(){
  if(!IL){IL=restore(V.id);IL.finished=goal()&&IL.phase!=='done'}
  if(!history.state?.lesson4)history.pushState({lesson4:true},'');
  return room()
}
function matched(x){
  if(!IL||RX!==x||x.id!==IL.sid||IL.finished||IL.phase==='done')return;
  /* the lesson goes on by itself when what it was asking for is among the ayahs said right */
  const did=()=>{const [a,b]=range();for(let i=a;i<=b;i++)if(x.res[i]!=='y')return false;return true};if(!did())return;
  setTimeout(()=>{if(IL&&RX===x&&V.v==='lesson'&&!$('modal').firstChild&&x.st==='done'&&x.right&&did()){RX=null;held=false;nextTurn(IL)}},900)
}
addEventListener('popstate',()=>{
  if(V.v!=='lesson')return;
  history.pushState({lesson4:true},'');
  if($('modal').firstChild){
    const back=$('modal').querySelector('[data-a="close"],[data-a="recEnd"],[data-a="qClose"],[data-a="qInfoX"],[data-a="rwGo"]');
    if(back)back.click();
    return
  }
  if(RX)shut();else A().querySelector('[data-a="safeHome"]')?.click()
});
window.QRN={view,begin,listen,detach,test(id){closeModal();V={v:'lesson',id:+id};held=false;ilStop();render();top();open('self')},match,about,NZ,MAD,rx:()=>RX,has:hasAbout};
if($('splash').hidden)render();
})();
