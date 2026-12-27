/* Rabee, second set of notes: build your day, focus goals, Ramadan and Eid pages, own pictures for own items.
   Everything is kept in the same saved profile (S). Nothing here deletes a child's record. */
(function(){
'use strict';
const {im,ico,lib,keyOf,NEWID,HB,weekCard,adhCard,RT,UT,D1,dfmt,dy,lg,act}=window.RB,A=()=>$('app');
const R='img/r/';
/* pictures of the evening pack that are already in img/r; the others show their emoji */
const HAVE=new Set((window.RB_HAVE||'').split(' ').filter(Boolean));
const pic=(k,e,c)=>k&&(HAVE.has(k)||/^(hb|pr|tm)-/.test(k))?'<img class="'+(c||'pc-i')+'" src="'+R+k+'.webp" alt="" draggable="false" onerror="this.outerHTML=\'<span class=&quot;pc-e&quot;>'+e+'</span>\'">':'<span class="pc-e">'+e+'</span>';

/* ================= own picture for an own item ================= */
const EMO='📖 🕌 🤲 📿 🌙 ⭐ 🌅 💧 🧼 🪥 🛏️ 🧹 🧺 👕 🧦 👟 🎒 📚 ✏️ 📝 🎨 🧩 ⚽ 🏀 🚲 🏊 🤸 🏃 🥋 🧘 🥣 🍎 🥕 🥛 🍞 🍲 🍪 👩‍🍳 🌱 🌻 🐱 🐟 🐦 🐰 ❤️ 😊 🤝 🎁 👨‍👩‍👧 👵 👴 👶 ☎️ 🚗 🏡 🧵 🪴 🔬 💻 🧮 🌍 🏆 💪 🛁 😴 🪙 📅 🧸'.split(' ');
const SK=['star','moon','heart','flower','sun','butterfly'];
window.emo=e=>/^p:/.test(e)?'<img class="pc-i" src="'+R+e.slice(2).replace(/[^a-z0-9-]/g,'')+'.webp" alt="">':/^sk:/.test(e)?'<img class="pc-i" src="'+R+'sk-'+e.slice(3).replace(/[^a-z]/g,'')+'.webp" alt="">':'<span class="pc-e">'+esc(e)+'</span>';
const PC='rt-pray rt-wudu hb-quran rt-adhkar rt-charity rt-wake hb-bed hb-teeth hb-bath hb-clothes hb-breakfast rt-lunch rt-snack rt-dinner hb-water hb-toys rt-room rt-nap hb-sleep hb-bag rt-school hb-homework hb-story rt-draw hb-help rt-kind rt-family rt-play hb-ball rt-walk rt-gym rt-swim hb-plant rt-garden rt-cook rt-sew rt-screen ed-gift ed-visit'.split(' ');
let EP=null;
window.emoPick=(ok,no)=>{EP={ok,no};modal('<h2>'+t('اختر صورة','Choose a picture')+'</h2><h3>'+t('صور وملصقات','Pictures and stickers')+'</h3><div class="ep-g">'+SK.map(k=>'sk:'+k).concat(PC.map(k=>'p:'+k)).map(k=>'<button data-a="epS" data-v="'+k+'">'+emo(k)+'</button>').join('')+'</div><h3>'+t('رموز','Emoji')+'</h3><div class="ep-g">'+EMO.map(e=>'<button data-a="epS" data-v="'+e+'">'+emo(e)+'</button>').join('')+'</div><label class="field">'+t('أو اكتب أي رمز من لوحة المفاتيح','Or type any emoji from the keyboard')+'<input id="epI" maxlength="8"></label><div class="row"><button class="btn" data-a="epI">'+t('تم','Done')+'</button><button class="btn ghost" data-a="epX">'+t('رجوع','Back')+'</button></div>')};
act('epS',v=>{const p=EP;EP=null;if(p)p.ok(v)});
act('epI',()=>{const v=$('epI').value.trim();if(!v){$('epI').focus();return}const p=EP;EP=null;if(p)p.ok(v)});
act('epX',()=>{const p=EP;EP=null;if(p&&p.no)p.no();else closeModal()});

/* ================= build your day ================= */
/* slots follow the prayers, not the clock */
const SL=[['عندما أستيقظ','When I wake up','tm-am','🌤️'],['الفجر','Fajr','pr-0','🌅'],['الظهر','Dhuhr','pr-1','☀️'],['العصر','Asr','pr-2','🌤️'],['المغرب','Maghrib','pr-3','🌇'],['العشاء','Isha','pr-4','🌃']];
/* key, Arabic, English, emoji, picture, group; h = the habit of the weekly chart that it also ticks */
const IT=[['wake','أصحو وأقول دعاء الاستيقاظ','Wake up and say the dua','⏰','rt-wake','w'],['wudu','أتوضأ','Make wudu','💧','rt-wudu','w'],['pray','أصلي','Pray','🕌','rt-pray','w'],['adh','أقول الأذكار','Say my adhkar','📿','rt-adhkar','w'],['quran','أقرأ القرآن','Read Quran','📖','hb-quran','w'],['mem','أحفظ آيات جديدة','Memorize new ayahs','🧠','rt-mem','w'],['sdua','أقول دعاء النوم','Say the sleep dua','🤲','hb-dua','w'],['charity','أتصدق','Give charity','🪙','rt-charity','w'],
['bed','أرتب سريري','Make my bed','🛏️','hb-bed','h'],['teeth','أنظف أسناني','Brush my teeth','🪥','hb-teeth','h'],['bath','أستحم','Take a bath','🛁','hb-bath','h'],['clothes','ألبس وأرتب ملابسي','Dress and fold clothes','👕','hb-clothes','h'],['breakfast','أتناول فطوري','Eat breakfast','🥣','hb-breakfast','h'],['lunch','أتناول الغداء','Eat lunch','🍲','rt-lunch','h'],['snack','آكل فاكهة','Eat fruit','🍎','rt-snack','h'],['dinner','أتناول العشاء','Eat dinner','🥪','rt-dinner','h'],['water','أشرب الماء','Drink water','🥛','hb-water','h'],['toys','أرتب ألعابي','Tidy my toys','🧸','hb-toys','h'],['room','أنظف غرفتي','Clean my room','🧹','rt-room','h'],['nap','أرتاح قليلا','Rest a little','🛋️','rt-nap','h'],['sleep','أنام مبكرا','Sleep early','🌙','hb-sleep','h'],
['bag','أجهز حقيبتي','Pack my bag','🎒','hb-bag','s'],['school','أذهب إلى المدرسة','Go to school','🏫','rt-school','s'],['homework','أحل واجباتي','Do my homework','📝','hb-homework','s'],['story','أقرأ قصة','Read a story','📚','hb-story','s'],['draw','أرسم وألون','Draw and colour','🎨','rt-draw','s'],
['help','أساعد والدي','Help my parents','🍽️','hb-help','f'],['kind','أقول كلمة طيبة','Say a kind word','💬','rt-kind','f'],['family','أجلس مع عائلتي','Sit with my family','👨‍👩‍👧','rt-family','f'],['play','ألعب','Play','🪁','rt-play','f'],['ball','ألعب رياضة','Play sport','⚽','hb-ball','f'],['walk','أمشي في الهواء','Go for a walk','👟','rt-walk','f'],['swim','أسبح','Swim','🏊','rt-swim','f'],['plant','أسقي النبات','Water the plant','🌱','hb-plant','f'],['cook','أساعد في الطبخ','Help with cooking','👩‍🍳','rt-cook','f'],['sew','أعمل بيدي','Make a craft','🧵','rt-sew','f'],['screen','وقت الشاشة','Screen time','📱','rt-screen','f']];
const GRP=[['w','العبادة','Worship'],['h','البيت والعناية','Home and care'],['s','المدرسة والتعلم','School and learning'],['f','العائلة واللعب','Family and play']];
const READY=[['wake','wudu','bed','teeth'],['pray','adh','quran','breakfast'],['pray','lunch','homework'],['pray','play','help'],['pray','mem','dinner','family'],['pray','teeth','story','sdua','sleep']];
const own=()=>S.custom.filter(h=>!keyOf(h));
const item=k=>{if(k[0]==='@'){const h=S.custom.find(x=>x.id===k.slice(1));return h?{n:h.name,html:hIcon(h),own:h}:null}const x=IT.find(y=>y[0]===k);return x?{n:t(x[1],x[2]),html:pic(x[4],x[3])}:null};
const nmS=(k,i)=>k==='pray'&&i>0?t('أصلي ','Pray ')+t(SL[i][0],SL[i][1]):item(k).n;
let DY=0,ED=false,MV=null;
const date=o=>{const d=new Date();d.setHours(12,0,0,0);d.setDate(d.getDate()+o);return day(d)};
const cur=()=>date(DY);
const plan=d=>{const p=(S.rt||{})[d];return p?p.map(s=>s.filter(k=>item(k))):null};
const has=p=>p&&p.some(s=>s.length);
const put=(d,p)=>{S.rt=S.rt||{};S.rt[d]=p;const ks=Object.keys(S.rt).sort();while(ks.length>62)delete S.rt[ks.shift()];save()};
const last=()=>Object.keys(S.rt||{}).filter(d=>d<cur()&&has(plan(d))).sort().pop();
/* a tick is written where the app always kept it: prayers, habits, or the day's own list */
const HK=k=>{const x=lib(k==='sdua'?'dua':k);return x?NEWID(x[0]):null};
function isOn(d,i,k){const l=S.log[d];if(!l)return false;if(k==='pray'&&i>0)return !!(l.p&&l.p[i-1]);if(k==='adh'&&d===day()&&adhCount()>=ADN)return true;if(k[0]==='@')return !!(l.c&&l.c[k.slice(1)]);const h=HK(k);if(h&&!twice(d,k))return !!(l.c&&l.c[h]);return !!(l.rt&&l.rt[i+k])}
const twice=(d,k)=>(plan(d)||[]).filter(s=>s.includes(k)).length>1;
function tick(d,i,k){const l=lg(d);let on;if(k==='pray'&&i>0){l.p=l.p||[0,0,0,0,0];on=l.p[i-1]=l.p[i-1]?0:1}else if(k[0]==='@'){l.c=l.c||{};const c=k.slice(1);on=l.c[c]=!l.c[c]}else{const h=HK(k);if(h&&!twice(d,k)){l.c=l.c||{};on=l.c[h]=!l.c[h]}else{l.rt=l.rt||{};on=l.rt[i+k]=l.rt[i+k]?0:1;if(h){l.c=l.c||{};l.c[h]=(plan(d)||[]).some((s,j)=>s.includes(k)&&l.rt[j+k])}}}save();return on}
const cnt=d=>{const p=plan(d)||[];let a=0,b=0;p.forEach((s,i)=>s.forEach(k=>{a++;if(isOn(d,i,k))b++}));return[b,a]};
window.dayTile=()=>{const c=cnt(day());return c[1]?num(c[0])+'/'+num(c[1])+' '+t('اليوم','today'):t('ابن يومك بالصور','Build your day')};
function dayCard(){const d=cur(),p=plan(d),c=cnt(d),tab=(o,x)=>'<button class="chip '+(DY===o?'on':'')+'" data-a="rtD" data-v="'+o+'">'+x+'</button>';
  let b='';
  if(!has(p)&&!ED){const l=last();b='<div class="rt-new">'+(HAVE.has('tf-day')?'<img class="cd-im" src="'+R+'tf-day.webp" alt="">':'')+'<p>'+t(DY?'ماذا ستفعل غدا؟ اختر الصور وضعها في مكانها.':'كيف تحب أن يكون يومك؟ اختر الصور وضعها في مكانها.',DY?'What will you do tomorrow? Pick pictures and put them in place.':'How do you want your day to be? Pick pictures and put them in place.')+'</p><button class="btn" data-a="rtNew">'+t('أبني يومي بنفسي','Build it myself')+'</button>'+(l?'<button class="btn ghost" data-a="rtLast">'+t('مثل آخر يوم بنيته','Like the last day I built')+'</button>':'')+'<button class="btn ghost" data-a="rtReady">'+t('يوم جاهز أغير فيه','A ready day I can change')+'</button></div>'}
  else b='<div class="rt-l">'+SL.map((s,i)=>{const xs=(p||[])[i]||[];if(!ED&&!xs.length)return '';
     return '<section class="rt-s s'+i+(MV?' mv':'')+'"><h3>'+pic(s[2],s[3],'rt-h')+(i?t('وقت ','')+t(s[0],s[1]):t(s[0],s[1]))+'</h3><div class="rt-g">'+xs.map((k,j)=>{const o=item(k),on=!ED&&isOn(d,i,k),sel=MV&&MV[0]===i&&MV[1]===j;
       return '<div class="rt-c'+(on?' on':'')+(sel?' sel':'')+'"><button class="rt-b" data-a="'+(ED?'rtSel':'rtT')+'" data-v="'+i+'|'+j+'" aria-pressed="'+on+'">'+o.html+'<b>'+esc(nmS(k,i))+'</b>'+(on?'<i class="rt-k">✓</i>':'')+'</button>'+(ED?'<button class="rt-x" data-a="rtX" data-v="'+i+'|'+j+'" aria-label="'+t('أزل ','Remove ')+esc(o.n)+'">×</button>':'')+'</div>'}).join('')+
       (ED?(MV?'<button class="rt-add here" data-a="rtHere" data-v="'+i+'"><span>⬇</span><b>'+t('ضعها هنا','Put it here')+'</b></button>':'<button class="rt-add" data-a="rtAdd" data-v="'+i+'"><span>+</span><b>'+t('أضف','Add')+'</b></button>'):'')+'</div></section>'}).join('')+'</div>';
  return '<div class="card" id="rtCard"><div class="row"><h2 style="flex:1">'+t('أبني يومي','My day')+'</h2>'+(c[1]&&!ED?'<span class="pill '+(c[0]===c[1]?'ok':'go')+'">'+num(c[0])+'/'+num(c[1])+'</span>':'')+'</div><div class="chips rt-d">'+tab(0,t('اليوم','Today'))+tab(1,t('غدا','Tomorrow'))+'</div>'+
   (c[1]&&!ED&&!DY?'<div class="bar"><i style="width:'+Math.round(c[0]/c[1]*100)+'%"></i></div>':'')+(ED?'<p class="mute rt-m">'+t('اضغط + لتضيف صورة. اضغط على صورة لتنقلها إلى وقت آخر.','Press + to add a picture. Press a picture to move it.')+'</p>':'')+b+
   (ED?'<button class="btn" data-a="rtEnd">'+t('يومي جاهز','My day is ready')+'</button>':has(p)?'<button class="btn ghost sm" data-a="rtNew">'+t('غير يومي','Change my day')+'</button>':'')+'</div>'}
let PS=0;
function palette(){const p=plan(cur())||[[],[],[],[],[],[]],inS=p[PS]||[],y=(document.querySelector('#modal .card')||{}).scrollTop||0,cell=(k)=>{const o=item(k);return '<button class="rt-p '+(inS.includes(k)?'on':'')+'" data-a="rtP" data-v="'+esc(k)+'" aria-pressed="'+inS.includes(k)+'">'+o.html+'<b>'+esc(nmS(k,PS))+'</b></button>'};
  modal('<h2>'+(PS?t('وقت ',''):'')+t(SL[PS][0],SL[PS][1])+'</h2><p class="mute">'+t('اضغط على ما ستفعله في هذا الوقت.','Tap what you will do at this time.')+'</p>'+GRP.map(g=>'<h3>'+t(g[1],g[2])+'</h3><div class="rt-pg">'+IT.filter(x=>x[5]===g[0]).filter(x=>!(PS===0&&x[0]==='pray')).map(x=>cell(x[0])).join('')+'</div>').join('')+
   '<h3>'+t('أشياء أضفتها أنا','Things I added')+'</h3><div class="rt-pg">'+own().map(h=>cell('@'+h.id)).join('')+'<button class="rt-p new" data-a="rtOwn"><span class="pc-e">➕</span><b>'+t('شيء جديد','Something new')+'</b></button></div><button class="btn rt-ok" data-a="rtPd">'+t('تم','Done')+'</button>');
  const c=document.querySelector('#modal .card');if(c)c.scrollTop=y}
const edit=f=>{const p=plan(cur())||[[],[],[],[],[],[]];f(p);put(cur(),p)};
act('rtD',v=>{DY=+v;ED=false;MV=null;render()});
act('rtNew',()=>{ED=true;MV=null;render();const c=$('rtCard');if(c)c.scrollIntoView({block:'start'})});
act('rtLast',()=>{put(cur(),plan(last()).map(s=>s.slice()));ED=true;render()});
act('rtReady',()=>{put(cur(),READY.map(s=>s.slice()));ED=true;render()});
act('rtEnd',()=>{ED=false;MV=null;sfx('ok');render()});
act('rtAdd',v=>{PS=+v;palette()});
act('rtP',v=>{edit(p=>{const i=p[PS].indexOf(v);if(i<0)p[PS].push(v);else p[PS].splice(i,1)});sfx('tap');palette()});
act('rtPd',()=>{closeModal();render()});
act('rtX',v=>{const [i,j]=v.split('|').map(Number);edit(p=>p[i].splice(j,1));MV=null;render()});
act('rtSel',v=>{const [i,j]=v.split('|').map(Number);MV=MV&&MV[0]===i&&MV[1]===j?null:[i,j];sfx('tap');render()});
act('rtHere',v=>{if(!MV)return;const to=+v,[i,j]=MV;edit(p=>{const k=p[i].splice(j,1)[0];if(k&&!(to===0&&k==='pray')&&!p[to].includes(k))p[to].push(k);else if(k)p[i].splice(j,0,k)});MV=null;sfx('ok');render()});
act('rtT',(v,b)=>{const [i,j]=v.split('|').map(Number),d=cur();if(DY){ED=true;render();return}const k=plan(d)[i][j];
  if(k==='adh'&&!(todayLog().rt&&todayLog().rt[i+k])&&adhCount()<ADN){const c=$('rbAdh');if(c){c.scrollIntoView({behavior:'smooth',block:'start'});c.classList.add('glow');setTimeout(()=>c.classList.remove('glow'),1600)}return}
  if(k==='adh'&&adhCount()>=ADN)return;const on=tick(d,i,k);render();if(!on){sfx('tap');return}sfx('ok');
  const c=cnt(d),L=todayLog();if(c[0]===c[1]&&!L.rtw){L.rtw=1;save();try{boom()}catch(e){}sfx('win');modal('<h2>'+t('أكملت يومك','You finished your day')+esc(nm())+'!</h2><div class="rb-big">'+rIcon(thKey(),0)+'</div><p>'+t('ما شاء الله، أنجزت كل ما خططت له.','Masha Allah, you did everything you planned.')+'</p><button class="btn" data-a="close">'+t('الحمد لله','Alhamdulillah')+'</button>');return}
  if(k==='pray')say(t('تقبل الله صلاتك'+nm(),'May Allah accept your prayer'+nm()));else say(t('بارك الله فيك'+nm(),'Well done'+nm()))});
/* own thing: a name and a picture that the child chooses */
let ON={n:'',e:'',go:null};
function ownForm(title,go){ON.go=go;modal('<h2>'+title+'</h2><button class="own-p" data-a="ownE">'+(ON.e?emo(ON.e):'<span class="pc-e q">؟</span>')+'<b>'+(ON.e?t('غير الصورة','Change picture'):t('اختر الصورة','Choose a picture'))+'</b></button><label class="field">'+t('الاسم','Name')+'<input id="ownN" maxlength="30" value="'+esc(ON.n)+'"></label><p class="mute own-w" id="ownW"></p><div class="row"><button class="btn" data-a="ownOk">'+t('أضف','Add')+'</button><button class="btn ghost" data-a="ownX">'+t('رجوع','Back')+'</button></div>');ON.title=title}
act('ownE',()=>{ON.n=$('ownN').value;const g=ON.go,ti=ON.title;emoPick(e=>{ON.e=e;ownForm(ti,g)},()=>ownForm(ti,g))});
act('ownOk',()=>{ON.n=$('ownN').value.trim();if(!ON.n||!ON.e){$('ownW').textContent=!ON.e?t('اختر صورة أولا.','Choose a picture first.'):t('اكتب الاسم.','Write the name.');return}const x=ON;ON={n:'',e:'',go:null};x.go(x.n,x.e)});
act('ownX',()=>{const g=ON.go;ON={n:'',e:'',go:null};g&&g(null)});
act('rtOwn',()=>ownForm(t('شيء جديد في يومي','Something new in my day'),(n,e)=>{if(n){const id='h'+Date.now();S.custom.push({id,name:n,e,t:['am','am','pm','pm','nt','nt'][PS]});edit(p=>p[PS].push('@'+id));sfx('ok')}palette()}));

/* ================= focus goals: the same thing every day for a chosen number of days ================= */
const FS=[['p:hb-quran','أقرأ سورة البقرة كاملة','Read all of Surat al-Baqarah'],['p:pr-0','أصلي الفجر في وقته','Pray Fajr on time'],['p:rt-adhkar','أقول أذكار الصباح والمساء','Say morning and evening adhkar'],['p:rt-pray','أحفظ سورة جديدة','Memorize a new surah'],['p:rt-kind','أتكلم بلطف ولا أصرخ','Speak gently'],['p:hb-story','أقرأ كل يوم قصة','Read a story every day'],['p:rt-room','أرتب غرفتي كل يوم','Tidy my room every day'],['p:hb-water','أشرب الماء بدل العصير','Drink water']];
let FN={n:'',e:'',d:14};
const fgs=()=>S.fg||(S.fg=[]),live=g=>!g.x;
/* the path counts the days that were done: a missed day leaves no mark. g.pr: the prize the parents wrote (wrapped until the end), g.po: the day it was opened */
const giftImg=()=>'<img src="'+R+'ui-gift.webp" alt="" draggable="false">';
function fgCard(){const xs=fgs().filter(live);
  return '<div class="card" id="fgCard"><div class="row">'+(HAVE.has('tf-goal')?'<img class="cd-sq" src="'+R+'tf-goal.webp" alt="">':'')+'<h2 style="flex:1">'+t('أركز على','I focus on')+'</h2></div>'+(xs.length?xs.map(g=>{const td=day(),ks=Object.keys(g.k).sort(),n=ks.length,done=!!g.k[td],end=n>=g.d,left=g.d-n;
    return '<div class="fg"><div class="fg-h">'+emo(g.e)+'<span class="g"><b>'+esc(g.n)+'</b><small>'+(end?t('اكتملت المدة: ','Completed: ')+dy(g.d):t('أنجزت ','Done: ')+num(n)+t(' من ',' of ')+num(g.d))+'</small></span><button class="rt-x" data-a="fgX" data-v="'+g.id+'" aria-label="'+t('أنه الهدف','End the goal')+'">×</button></div><div class="fg-d">'+[...Array(g.d)].map((_,i)=>'<i class="'+(i<n?'on'+(ks[i]===td?' now':''):i===n&&!done?'td':'')+'">'+(i<n?rIcon(thKey(),i%4):num(i+1))+'</i>').join('')+
     (g.pr?end?'<button class="fg-g '+(g.po?'op':'rdy')+'" data-a="fgO" data-v="'+g.id+'">'+giftImg()+'<b>'+(g.po?t('جائزتي: ','My prize: ')+esc(g.pr):t('افتح هديتك!','Open your gift!'))+'</b></button>':'<button class="fg-g" data-a="fgW" data-v="'+g.id+'">'+giftImg()+'<b>'+t('هدية في آخر الطريق','A gift at the end of the path')+'<small>'+t('بقي على فتحها: ','It opens after ')+dy(left)+'</small></b></button>':'')+'</div>'+
     (end?'<button class="btn '+(g.pr&&!g.po?'ghost':'')+'" data-a="fgR" data-v="'+g.id+'">'+t('أعيد المدة من جديد','Start again')+'</button>':'<button class="btn '+(done?'ghost':'')+'" data-a="fgT" data-v="'+g.id+'">'+(done?'✓ '+t('أنجزته اليوم','Done today'):t('أنجزته اليوم','I did it today'))+'</button><button class="fg-pz" data-a="fgP" data-v="'+g.id+'">'+(g.pr?t('للوالدين: تغيير الجائزة','Parents: change the prize'):t('للوالدين: أضف جائزة','Parents: add a prize'))+'</button>')+'</div>'}).join(''):'<p class="mute rt-m">'+t('اختر شيئا واحدا تثبت عليه أسبوعا أو أسبوعين أو أكثر.','Choose one thing to keep doing for a week, two weeks or more.')+'</p>')+(xs.length<3?'<button class="btn '+(xs.length?'ghost sm':'')+'" data-a="fgN">'+t('هدف جديد','New goal')+'</button>':'')+'</div>'}
/* parents (PIN): choose or write the prize, for a new goal (id empty) or one that runs */
let PZ='';
function pzForm(id){PZ=id;const g=fgs().find(x=>x.id===id),v=(g?g.pr:FN.p)||'';modal('<div class="rb-big fg-big">'+giftImg()+'</div><h2>'+t('جائزة الهدف','The prize of the goal')+'</h2><p class="mute">'+t('تبقى مغلفة حتى يكمل طفلك أيامه، ثم تفتح باحتفال.','It stays wrapped until your child completes the days, then opens with a celebration.')+'</p><div class="chips">'+[...new Set(S.rewards||[])].map(r=>'<button class="chip '+(r===v?'on':'')+'" data-a="fgPc">'+esc(r)+'</button>').join('')+'</div><label class="field">'+t('أو اكتبوا الجائزة','Or write the prize')+'<input id="pzI" maxlength="60" value="'+esc(v)+'"></label><div class="row"><button class="btn" data-a="fgPs">'+t('احفظ','Save')+'</button>'+(v?'<button class="btn ghost" data-a="fgPn">'+t('دون جائزة','No prize')+'</button>':'<button class="btn ghost" data-a="fgPb">'+t('رجوع','Back')+'</button>')+'</div>')}
const pzEnd=v=>{const g=fgs().find(x=>x.id===PZ);if(v!=null){if(g){if(v)g.pr=v;else delete g.pr;save()}else FN.p=v}if(g){closeModal();render()}else fgForm()};
act('fgP',v=>{if(!v)fgKeep();askPin(()=>{closeModal();pzForm(v)})});act('fgPc',(v,b)=>{$('pzI').value=b.textContent;document.querySelectorAll('[data-a=fgPc]').forEach(x=>x.classList.toggle('on',x===b))});
act('fgPs',()=>{const v=$('pzI').value.trim();if(!v){$('pzI').focus();return}sfx('ok');pzEnd(v)});act('fgPn',()=>pzEnd(''));act('fgPb',()=>pzEnd());
act('fgW',(v,b)=>{sfx('tap');b.classList.remove('wig');void b.offsetWidth;b.classList.add('wig')});
const kept=g=>'<h2>'+t('ثبت على هدفك','You kept your goal')+esc(nm())+'!</h2>';
act('fgO',v=>{const g=fgs().find(x=>x.id===v);if(!g||!g.pr)return;const nw=!g.po;if(nw){g.po=day();save();try{boom()}catch(e){}sfx('win')}modal(kept(g)+'<div class="fg-opn"><span class="fg-ray"></span>'+giftImg()+'</div><p class="fg-prz"><small>'+t('جائزتك من والديك','Your prize from your parents')+'</small><b>'+esc(g.pr)+'</b></p><button class="btn" data-a="close">'+t('الحمد لله','Alhamdulillah')+'</button>');if(nw){const y=scrollY;render();scrollTo(0,y)}});
function fgForm(){modal('<h2>'+t('على ماذا أركز؟','What do I focus on?')+'</h2><div class="rt-pg">'+FS.map((x,i)=>'<button class="rt-p '+(FN.n===t(x[1],x[2])?'on':'')+'" data-a="fgS" data-v="'+i+'">'+emo(x[0])+'<b>'+t(x[1],x[2])+'</b></button>').join('')+'</div><h3>'+t('أو أكتب هدفي','Or write my goal')+'</h3><div class="fg-w"><button class="own-p sm" data-a="fgE">'+(FN.e?emo(FN.e):'<span class="pc-e q">؟</span>')+'<b>'+t('الصورة','Picture')+'</b></button><label class="field">'+t('الهدف','Goal')+'<input id="fgI" maxlength="40" value="'+esc(FN.n)+'"></label></div><h3>'+t('كم يوما؟','How many days?')+'</h3><div class="chips rm-ch">'+[7,14,21,30].map(d=>'<button class="chip '+(FN.d===d?'on':'')+'" data-a="fgD" data-v="'+d+'">'+num(d)+'</button>').join('')+'</div><div class="row wk-goal"><button class="btn ghost sm" data-a="fgD" data-v="'+Math.max(2,FN.d-1)+'">−</button><b>'+dy(FN.d)+'</b><button class="btn ghost sm" data-a="fgD" data-v="'+Math.min(60,FN.d+1)+'">+</button></div><button class="fg-g" data-a="fgP" data-v="">'+giftImg()+'<b>'+(FN.p?t('الجائزة جاهزة ومغلفة','The prize is ready and wrapped'):t('للوالدين: اختاروا الجائزة','Parents: choose the prize'))+'<small>'+(FN.p?t('اضغط لتغييرها','Tap to change it'):t('تفتح عند إكمال الأيام','It opens when the days are complete'))+'</small></b></button><p class="mute own-w" id="ownW"></p><div class="row"><button class="btn" data-a="fgOk">'+t('ابدأ اليوم','Start today')+'</button><button class="btn ghost" data-a="close">'+t('إلغاء','Cancel')+'</button></div>')}
const fgKeep=()=>{const i=$('fgI');if(i)FN.n=i.value},fgIn=()=>{const c=document.querySelector('#modal .card'),y=c?c.scrollTop:0;fgForm();const d=document.querySelector('#modal .card');if(d)d.scrollTop=y};
act('fgN',()=>{FN={n:'',e:'',d:14};fgForm()});
act('fgS',v=>{const x=FS[+v];FN.n=t(x[1],x[2]);FN.e=x[0];fgIn()});
act('fgE',()=>{fgKeep();emoPick(e=>{FN.e=e;fgForm()},fgForm)});
act('fgD',v=>{fgKeep();FN.d=+v;fgIn()});
act('fgOk',()=>{fgKeep();const n=FN.n.trim();if(!n||!FN.e){$('ownW').textContent=!n?t('اختر هدفا أو اكتبه.','Choose a goal or write it.'):t('اختر صورة لهدفك.','Choose a picture for your goal.');return}fgs().push(Object.assign({id:'g'+Date.now(),n,e:FN.e,d:FN.d,s:day(),k:{}},FN.p?{pr:FN.p}:{}));save();closeModal();sfx('ok');render()});
act('fgT',v=>{const g=fgs().find(x=>x.id===v),d=day();if(!g)return;if(g.k[d]){delete g.k[d];save();render();sfx('tap');return}g.k[d]=1;save();render();sfx('ok');if(Object.keys(g.k).length>=g.d){if(g.pr){sfx('win');modal(kept(g)+'<button class="fg-gb" data-a="fgO" data-v="'+g.id+'" aria-label="'+t('افتح هديتك!','Open your gift!')+'">'+giftImg()+'</button><p>'+esc(g.n)+'<br>'+dy(g.d)+'</p><button class="btn" data-a="fgO" data-v="'+g.id+'">'+t('افتح هديتك!','Open your gift!')+'</button>');return}try{boom()}catch(e){}sfx('win');modal('<h2>'+t('ثبت على هدفك','You kept your goal')+esc(nm())+'!</h2><div class="rb-big">'+emo(g.e)+'</div><p>'+esc(g.n)+'<br>'+dy(g.d)+'</p><p>'+t('أحب الأعمال إلى الله أدومها وإن قل.','The deeds Allah loves most are the lasting ones, even if small.')+'<small class="src">'+t('متفق عليه','Agreed upon')+'</small></p><button class="btn" data-a="close">'+t('الحمد لله','Alhamdulillah')+'</button>')}else say(t('بارك الله فيك'+nm(),'Well done'+nm()))});
act('fgR',v=>{const g=fgs().find(x=>x.id===v);if(g){g.x=1;fgs().push({id:'g'+Date.now(),n:g.n,e:g.e,d:g.d,s:day(),k:{}});save();render()}});
act('fgX',(v,b)=>{if(!b.dataset.sure){b.dataset.sure=1;b.classList.add('ask');b.textContent=t('إنهاء؟','End?');return}const g=fgs().find(x=>x.id===v);if(g)g.x=1;save();render()});

let WKO=false;
vHabits=function(){adhSync();return back(t('يومي وأذكاري','My day and adhkar'))+dayCard()+fgCard()+adhCard()+(WKO?weekCard()+'<button class="btn ghost sm" data-a="wkO">'+t('أخف جدول الأسبوع','Hide the weekly chart')+'</button>':'<button class="card rm-g" data-a="wkO">'+pic('tm-am','📅','rm-i')+'<span><b>'+t('جدول الأسبوع والمكافأة','Weekly chart and reward')+'</b><small>'+t('كل ما أنجزته من قبل محفوظ هنا','Everything you did before is saved here')+'</small></span></button>')};
act('wkO',()=>{WKO=!WKO;render();if(WKO){const c=$('rbWeek');if(c)c.scrollIntoView({block:'start'})}});
const _go=go;go=function(v,o){DY=0;ED=false;MV=null;if(v!=='habits')WKO=false;_go(v,o)};
/* the step "adhkar" on the home page opens the adhkar, not the top of the page */
document.addEventListener('click',e=>{const b=e.target.closest('#jcard2 [data-v="habits"]');if(b)setTimeout(()=>{const c=$('rbAdh');if(c)c.scrollIntoView({block:'start'})},60)});

window.RB2={pic,emo,HAVE,item,SL,READY,nmS};
if($('splash').hidden)render();
})();
