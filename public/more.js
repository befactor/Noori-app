/* Rabee: adhkar after the prayer, Friday sunnahs, the names of Allah. Texts in additions.js, sources in docs/sources.md.
   Saved: S.log[day].ap={d:rounds finished,n:{id:count}}, S.log[day].fr={id:1}, S.nms={index:1} (names opened). */
(function(){
'use strict';
const {act,lg,D1,UT,dfmt,dy}=window.RB,{pic}=window.RB2,{names:NM,after:AP,friday:FR}=window.RADD,A=()=>$('app'),girl=()=>avOf(S).g==='girl';
const src=x=>'<small class="src">'+t('المصدر: ','Source: ')+t(x.src,x.srcEn)+'</small>';
const at=s=>V.v==='home'&&V.sub===s,top=()=>scrollTo(0,0),keep=()=>{const y=scrollY;render();scrollTo(0,y)};
/* recorded lines only: the first of the texts that Sara has recorded */
let SPK=0;const sara=l=>l.find(x=>x&&window.saraHas&&saraHas(x));
const hear=l=>{const x=sara([].concat(l));return x?'<button class="btn ghost sm mo-h" data-a="moSay" data-v="'+esc(x)+'">'+pic('ui-ear','🔊','mn')+' '+t('استمع','Listen')+'</button>':''};
const hush=()=>{SPK++;try{kidStop()}catch(e){}try{dhStop()}catch(e){}try{stopAu()}catch(e){}};
act('moSay',v=>{hush();sayL(v,'ar',()=>{},true)});
let BK=null;const open=(s,x)=>{hush();BK=V.v==='home'&&['aft','fri','names'].includes(V.sub)?BK:Object.assign({},V);V=Object.assign({v:'home',sub:s},x);render();top()};
act('moBack',()=>{hush();V=BK||{v:'home'};BK=null;if(V.sub==='salah')V={v:'games'};render();top()});
const bar=(a,e,x)=>'<div class="row"><button class="btn ghost sm" data-a="moBack">'+t('رجوع','Back')+'</button><b style="flex:1">'+t(a,e)+'</b>'+(x||'')+'</div>';

/* ================= after the prayer ================= */
const ap=mk=>{const l=mk?lg(day()):S.log[day()]||{};if(mk&&!l.ap)l.ap={d:0,n:{}};return l.ap||{d:0,n:{}}};
const got=x=>Math.min(x.n,ap().n[x.k]||0),qr=x=>/^(kursi|q11)/.test(x.k);
const apText=x=>x.k==='kursi'?KUR.replace(/^.*?<br>/,''):qr(x)?(q=>q?q.v.map((v,i)=>v+' <span class="mo-ay">﴿'+(i+1).toLocaleString('ar-EG')+'﴾</span>').join(' '):'')(Q.find(s=>s.id===+x.k.slice(1))):x.ar;
let AI=null,ATM=0,APL=null;
const apStop=()=>{if(APL){APL.pause();APL=null}};
const cur=()=>{if(AI!=null)return AI;const i=AP.findIndex(x=>got(x)<x.n);return i<0?0:i};
const beads=(n,k)=>{const r=n>9?88:84,b=n>9?7.4:13;return '<svg viewBox="0 0 200 200" aria-hidden="true">'+(n>1?'<circle cx="100" cy="100" r="'+r+'" class="mo-st"/>':'')+[...Array(n)].map((_,i)=>{const a=-Math.PI/2+i*2*Math.PI/n;return '<circle cx="'+(100+r*Math.cos(a)).toFixed(1)+'" cy="'+(100+r*Math.sin(a)).toFixed(1)+'" r="'+b+'" class="mo-b'+(i<k?' on':'')+'"/>'}).join('')+'</svg>'};
const apDone=()=>ap().d;
function aftPage(){const d=apDone();
  if(AI===-1)return bar('أذكار بعد الصلاة','Adhkar after the prayer')+'<div class="card mo-end"><div class="rb-big">'+pic('rt-adhkar','📿')+'</div><h2>'+t('تقبل الله منك'+nm(),'May Allah accept from you'+nm())+'</h2><p>'+t('أكملت أذكار الصلاة.','You finished the adhkar of the prayer.')+'</p>'+fives(d)+'<button class="btn" data-a="moBack">'+t('تم','Done')+'</button><button class="btn ghost" data-a="apAg">'+t('أقولها من جديد','Say them again')+'</button></div>';
  const i=cur(),x=AP[i],k=got(x),rec=qr(x);
  return bar('أذكار بعد الصلاة','Adhkar after the prayer','<span class="pill go">'+num(i+1)+'/'+num(AP.length)+'</span>')+
  '<div class="mo-steps">'+AP.map((y,j)=>'<button class="'+(got(y)>=y.n?'on':'')+(j===i?' cur':'')+'" data-a="apI" data-v="'+j+'" aria-label="'+num(j+1)+'"></button>').join('')+'</div>'+
  '<div class="card mo-ap"><div class="mo-tx '+(rec?'q':x.ar.length>60?'lg':'')+(x.k==='kursi'?' k':'')+'" lang="ar" dir="rtl">'+(rec?'<small>'+t({kursi:'آية الكرسي',q112:'سورة الإخلاص',q113:'سورة الفلق',q114:'سورة الناس'}[x.k],x.en)+'</small>':'')+apText(x)+'</div>'+
  (S.lang==='ar'||rec?'':'<p class="mute mo-en">'+x.en+'</p>')+(x.why?'<p class="mo-why">'+t(x.why,x.whyEn)+'</p>':'')+
  (x.n>1?'<button class="mo-ring" data-a="apTap" aria-label="'+t('اضغط مع كل مرة','Tap each time')+'">'+beads(x.n,k)+'<span><b>'+num(k)+'</b><small>'+t('من ','of ')+num(x.n)+'</small></span></button>':'')+
  '<div class="row mo-r">'+(rec?'<button class="btn ghost" data-a="apAu">'+(APL?t('أوقف','Stop'):t('استمع','Listen'))+'</button>':hear(x.ar))+(x.n>1?'':'<button class="btn" data-a="apTap">'+(k?'✓ ':'')+(rec?t('قرأتها','I read it'):t('قلتها','I said it'))+'</button>')+'</div>'+src(x)+'</div>'+
  '<div class="row mo-nv"><button class="btn ghost sm" data-a="apI" data-v="'+(i-1)+'" '+(i?'':'disabled')+'>'+t('السابق','Previous')+'</button><button class="btn ghost sm" data-a="apI" data-v="'+(i+1)+'" '+(i<AP.length-1?'':'disabled')+'>'+t('التالي','Next')+'</button></div>'}
const fives=d=>'<div class="rb-five">'+[0,1,2,3,4].map(k=>'<i class="'+(k<d?'on':'')+'">'+(k<d?rIcon(thKey(),k):num(k+1))+'</i>').join('')+'</div>';
act('apGo',()=>{if($('modal').innerHTML)closeModal();AI=null;open('aft')});
act('apI',v=>{const n=+v;if(n<0||n>=AP.length)return;clearTimeout(ATM);apStop();hush();AI=n;render()});
act('apAg',()=>{ap(true).n={};save();AI=0;render();top()});
act('apTap',()=>{const i=cur(),x=AP[i],l=ap(true);if(ATM&&got(x)>=x.n)return;l.n[x.k]=Math.min(x.n,(l.n[x.k]||0)+1);save();const end=got(x)>=x.n;sfx(end?'ok':'tap');AI=i;if(!end){render();return}
  render();ATM=setTimeout(()=>{ATM=0;if(!at('aft'))return;apStop();const j=AP.findIndex(y=>got(y)<y.n);if(j<0){l.d=Math.min(5,(l.d||0)+1);l.n={};save();AI=-1;sfx('win');try{boom()}catch(e){}}else AI=j;render();top()},650)});
act('apAu',()=>{if(APL){apStop();render();return}hush();const x=AP[cur()],a=APL=new Audio('af_'+x.k+'.mp3');a.onended=a.onerror=()=>{if(APL===a){APL=null;if(at('aft'))keep()}};const p=a.play();p&&p.catch(()=>{});keep()});
const apCard=()=>'<button class="card rm-g" id="apCard" data-a="apGo">'+pic('rt-pray','🕌','rm-i')+'<span><b>'+t('أذكار بعد الصلاة','Adhkar after the prayer')+'</b><small>'+t('قلتها اليوم بعد ','Said today after ')+num(apDone())+t(' من 5 صلوات',' of 5 prayers')+'</small></span></button>';
/* offered when a prayer of today is ticked; when several are ticked one after the other, once */
const sumP=()=>{const l=S.log[day()];return l&&l.p?l.p.filter(Boolean).length:0};let PS=null,PT=0;
const offer=()=>{if(Date.now()-PT<12e5||$('modal').innerHTML||!$('splash').hidden||!(V.v==='habits'||V.v==='home'&&!V.sub))return;PT=Date.now();modal('<div class="mo-day mo-of"><div class="rb-big">'+pic('rt-adhkar','📿')+'</div><h2>'+t('تقبل الله صلاتك'+nm(),'May Allah accept your prayer'+nm())+'</h2><p>'+t('هيا نقول أذكار بعد الصلاة.','Let us say the adhkar after the prayer.')+'</p><button class="btn" data-a="apGo">'+t('هيا','Let us go')+'</button><button class="btn ghost" data-a="close">'+t('لاحقا','Later')+'</button></div>')};

/* ================= Friday ================= */
const wd=()=>new Date(UT(day())).getUTCDay(),isFri=()=>wd()===5,left=()=>(5-wd()+7)%7,frL=()=>(S.log[day()]||{}).fr||{},frN=()=>FR.filter(x=>frL()[x.k]).length;
const inFri=()=>isFri()?t('سنن الجمعة: ','Friday sunnahs: ')+num(frN())+'/'+num(FR.length):left()===1?t('الجمعة غدا إن شاء الله','Friday is tomorrow, insha Allah'):t('بقي على الجمعة ','Friday is in ')+dy(left());
const frTx=x=>girl()&&x.txtG?t(x.txtG,x.txtGEn):t(x.txt,x.txtEn);
function friPage(){const on=isFri(),q=frL(),n=frN();return bar('يوم الجمعة','Friday',on?'<span class="pill '+(n===FR.length?'ok':'go')+'">'+num(n)+'/'+num(FR.length)+'</span>':'')+
  '<div class="card rm-c mo-fr">'+(on?'<div class="rm-n eid"><small>'+t('خير يوم طلعت عليه الشمس','The best day the sun has risen on')+'</small><b>'+t('جمعة مباركة','A blessed Friday')+'</b><small class="mo-s">'+t('مسلم 854','Muslim 854')+'</small></div>':'<div class="rm-n"><small>'+t('بقي على الجمعة','Until Friday')+'</small><b>'+num(left())+'</b><small>'+(S.lang==='ar'?(left()===1?'يوم واحد':left()===2?'يومان':'أيام'):left()===1?'day':'days')+'</small></div>')+'</div>'+
  '<div class="card"><h2>'+t('سنن الجمعة','Friday sunnahs')+'</h2>'+(on?'':'<p class="mute rt-m">'+t('نتعلمها الآن، ونضع العلامات يوم الجمعة.','We learn them now and tick them on Friday.')+'</p>')+'<div class="ed-l">'+FR.map(x=>{const h=sara([frTx(x)]);return '<div class="mo-f"><button class="ed-r '+(q[x.k]?'on':'')+'" '+(on?'data-a="frT" data-v="'+x.k+'" aria-pressed="'+!!q[x.k]+'"':'disabled')+'>'+pic(x.p,'🕌')+'<span><b>'+t(x.ar,x.en)+'</b><em>'+frTx(x)+'</em>'+src(x)+'</span>'+(on?'<i class="ed-c">'+(q[x.k]?'✓':'')+'</i>':'')+'</button>'+(h?hear(h):'')+'</div>'}).join('')+'</div></div>'+
  (on&&n===FR.length?'<p class="rb-win">'+t('أتممت سنن الجمعة. بارك الله فيك.','You did all the Friday sunnahs. May Allah bless you.')+'</p>':'')}
act('frGo',()=>open('fri'));
act('frT',v=>{const l=lg(day());l.fr=l.fr||{};if(l.fr[v])delete l.fr[v];else l.fr[v]=1;save();sfx(l.fr[v]?'ok':'tap');if(frN()===FR.length&&l.fr[v]){sfx('win');try{boom()}catch(e){}}keep()});
const frCard=()=>'<button class="card rm-g" id="frCard" data-a="frGo">'+pic('pr-1','🕌','rm-i')+'<span><b>'+(isFri()?t('اليوم الجمعة','Today is Friday'):t('سنن الجمعة','Friday sunnahs'))+'</b><small>'+inFri()+'</small></span></button>';

/* ================= names of Allah ================= */
const PG=12,nmDay=()=>Math.floor(UT(day())/D1)%NM.length,seen=i=>!!(S.nms&&S.nms[i]),nmN=()=>Object.keys(S.nms||{}).length;let NP=0,NI=null;
const nmBody=(i,big)=>{const x=NM[i];return '<div class="mo-sky'+(big?' big':'')+'">'+(big?'<small>'+t('اسم اليوم','Name of the day')+'</small>':'')+'<b lang="ar" dir="rtl">'+x.ar+'</b>'+(S.lang==='ar'?'':'<em>'+x.en+'</em>')+'</div><p class="mo-m">'+t(x.mean,x.meanEn)+'</p><p class="mo-do">'+pic('ui-hand','','mn')+'<span>'+t(x.act,x.actEn)+'</span></p>'+src(x)+hear([x.ar+' '+x.mean,x.ar])};
const see=i=>{if(seen(i))return;S.nms=Object.assign({},S.nms);S.nms[i]=1;save()};
function nmPage(){const d=nmDay();see(d);const pages=Math.ceil(NM.length/PG);return bar('أسماء الله الحسنى','The beautiful names of Allah','<span class="pill go">'+pic('ui-star','⭐','mn')+' '+num(nmN())+'/'+num(NM.length)+'</span>')+
  '<div class="card mo-day">'+nmBody(d,true)+'</div><div class="card"><div class="mo-g">'+NM.slice(NP*PG,NP*PG+PG).map((x,j)=>{const i=NP*PG+j;return '<button class="mo-n'+(seen(i)?' on':'')+'" data-a="nmO" data-v="'+i+'">'+(seen(i)?pic('ui-star','⭐','mo-sr'):'')+'<b lang="ar">'+x.ar+'</b>'+(S.lang==='ar'?'':'<small>'+x.en+'</small>')+'</button>'}).join('')+'</div>'+
  '<div class="row mo-nv"><button class="btn ghost sm" data-a="nmP" data-v="-1" '+(NP?'':'disabled')+'>'+t('السابق','Previous')+'</button><span class="mute">'+num(NP+1)+t(' من ',' of ')+num(pages)+'</span><button class="btn ghost sm" data-a="nmP" data-v="1" '+(NP<pages-1?'':'disabled')+'>'+t('التالي','Next')+'</button></div></div>'+
  '<p class="mute rm-m">'+t('أسماء الله لا يحصيها عدد. وهذه 99 اسما جمعها الشيخ ابن عثيمين من القرآن والسنة.','The names of Allah have no limit. These 99 were gathered by Sheikh Ibn Uthaymeen from the Quran and the Sunnah.')+'</p>'}
act('nmGo',()=>{NP=0;open('names')});act('nmP',v=>{NP=Math.max(0,Math.min(Math.ceil(NM.length/PG)-1,NP+ +v));sfx('tap');keep()});
const nmShow=i=>{NI=i;see(i);modal('<div class="mo-day">'+nmBody(i)+'</div><div class="row mo-nv"><button class="btn ghost sm" data-a="nmS" data-v="-1" '+(i?'':'disabled')+'>'+t('السابق','Previous')+'</button><button class="btn sm" data-a="nmX">'+t('تم','Done')+'</button><button class="btn ghost sm" data-a="nmS" data-v="1" '+(i<NM.length-1?'':'disabled')+'>'+t('التالي','Next')+'</button></div>')};
act('nmO',v=>{sfx('ok');nmShow(+v)});act('nmS',v=>{hush();const i=NI+ +v;if(NM[i]){sfx('tap');NP=Math.floor(i/PG);nmShow(i)}});act('nmX',()=>{hush();closeModal();keep()});

/* ================= parents: the sound of the river game ================= */
const RV=()=>Object.assign({m:'water',su:112,r:recNow()[0]},S.rv);
const rvCard=()=>{const x=RV(),su=x.m==='surah';return '<div class="card" id="rvCard"><h2>'+t('صوت لعبة نهر فنك','The sound of Funk\'s River')+'</h2><p class="mute">'+t('تختارونه أنتم، ولا يغيره الطفل من اللعبة.','You choose it; the child cannot change it in the game.')+'</p><div class="chips">'+[['water','صوت الماء','Water'],['surah','تلاوة سورة','A surah']].map(y=>'<button class="chip '+(x.m===y[0]?'on':'')+'" data-a="rvM" data-v="'+y[0]+'" aria-pressed="'+(x.m===y[0])+'">'+t(y[1],y[2])+'</button>').join('')+'</div>'+(su?'<label class="field">'+t('السورة','Surah')+'<select id="rvS">'+Q.slice().sort((a,b)=>a.id-b.id).map(q=>'<option value="'+q.id+'"'+(q.id===+x.su?' selected':'')+'>'+t(q.ar,q.en)+'</option>').join('')+'</select></label><label class="field">'+t('القارئ','Reciter')+'<select id="rvR">'+RECS.map(r=>'<option value="'+r[0]+'"'+(r[0]===x.r?' selected':'')+'>'+t(r[2],r[3])+'</option>').join('')+'</select></label><p class="mute">'+t('تتكرر السورة أثناء اللعب، وتحتاج إلى اتصال بالإنترنت.','The surah repeats during the game and needs the internet.')+'</p>':'')+'</div>'};
const rvSet=o=>{S.rv=Object.assign(RV(),o);save();sfx('ok');const c=$('rvCard');if(c)c.outerHTML=rvCard()};
act('rvM',v=>rvSet({m:v}));document.addEventListener('change',e=>{if(e.target.id==='rvS')rvSet({su:+e.target.value});if(e.target.id==='rvR')rvSet({r:e.target.value})});

/* ================= the parents' own profile =================
   Kept beside the list of children (localStorage noori.pm), so all the children share it: PM.par={r:'mother|father|guardian',n:name,p:picture} */
const RO=[['mother','الأم','Mother'],['father','الأب','Father'],['guardian','ولي الأمر','Guardian']],PP=['tch-wave','rt-family','hb-quran','rt-adhkar','ho-flower','dy-plant','dy-lantern','tm-am'];let PE=false;
const par=()=>Object.assign({r:'',n:'',p:'rt-family'},PM.par),pPic=p=>'<img src="img/r/'+(PP.includes(p)?p:PP[1])+'.webp" alt="" draggable="false">';
const kid=i=>{const s=i===PM.cur?S:lsGet(PSK(i))||{},w=new Date();w.setHours(12,0,0,0);w.setDate(w.getDate()-w.getDay());const ds=[...Array(7)].map((_,k)=>{const d=new Date(w);d.setDate(d.getDate()+k);return day(d)}).filter(d=>d<=day()),L=ds.map(d=>(s.log||{})[d]||{});
  const ay=ds.reduce((n,d)=>n+((s.ay||{})[d]||0),0),pr=L.reduce((n,l)=>n+(l.p||[]).filter(Boolean).length,0),ad=L.reduce((n,l)=>n+Object.values(l.adh||{}).filter(v=>v>0).length+(l.ap&&l.ap.d||0)*AP.length,0),g=(s.fg||[]).filter(x=>!x.x).pop();let pic='';try{pic='img/r/'+window.RB.chOf(avOf(s))+'.webp'}catch(e){}
  return '<div class="mo-kid"><span class="mo-kp">'+(pic&&s.child?'<img src="'+pic+'" alt="">':'')+'</span><div><b>'+esc(pfName(i))+'</b><p><span>'+t('الآيات ','Ayahs ')+num(ay)+'</span><span>'+t('الصلوات ','Prayers ')+num(pr)+t(' من ',' of ')+num(ds.length*5)+'</span><span>'+t('الأذكار ','Adhkar ')+num(ad)+'</span></p><small>'+(g?t('الهدف: ','Goal: ')+'<bdi>'+esc(g.n)+'</bdi> '+num(Object.keys(g.k||{}).length)+'/'+num(g.d)+(g.pr?t('، والجائزة: ',', prize: ')+'<bdi>'+esc(g.pr)+'</bdi>':t('، بلا جائزة',', no prize')):t('لا هدف الآن','No goal now'))+'</small></div></div>'};
const parCard=()=>{const p=par(),ed=PE||!p.r;return '<div class="card" id="parCard"><h2>'+t('ملف الوالدين','Parents\' profile')+'</h2>'+(ed?'<div class="chips">'+RO.map(x=>'<button class="chip '+(p.r===x[0]?'on':'')+'" data-a="paR" data-v="'+x[0]+'" aria-pressed="'+(p.r===x[0])+'">'+t(x[1],x[2])+'</button>').join('')+'</div><label class="field">'+t('الاسم','Name')+'<input id="paN" maxlength="24" value="'+esc(p.n)+'"></label><div class="mo-pp">'+PP.map((k,i)=>'<button class="'+(p.p===k?'on':'')+'" data-a="paP" data-v="'+k+'" aria-pressed="'+(p.p===k)+'" aria-label="'+t('صورة ','Picture ')+num(i+1)+'">'+pPic(k)+'</button>').join('')+'</div><button class="btn" data-a="paS">'+t('احفظ','Save')+'</button>':
  '<div class="mo-par">'+pPic(p.p)+'<div><b>'+esc(p.n||t(...RO.find(x=>x[0]===p.r).slice(1)))+'</b><small>'+(p.n?t(...RO.find(x=>x[0]===p.r).slice(1)):'')+'</small></div><button class="btn ghost sm" data-a="paE">'+t('تعديل','Edit')+'</button></div>')+
  '<h3>'+t('أطفالي هذا الأسبوع','My children this week')+'</h3><div class="mo-kids">'+PM.ids.map(kid).join('')+'</div></div>'};
const paPut=o=>{const i=$('paN');PM.par=Object.assign(par(),i?{n:i.value.trim()}:{},o);lsSet(PMK,PM);const c=$('parCard');if(c)c.outerHTML=parCard()};
act('paR',v=>{PE=true;sfx('tap');paPut({r:v})});act('paP',v=>{PE=true;sfx('tap');paPut({p:v})});act('paE',()=>{PE=true;paPut({})});act('paS',()=>{PE=false;sfx('ok');paPut(par().r?{}:{r:'guardian'})});

/* ================= places in the app ================= */
const MY=['aft','fri','names'];
const _tip=tip;tip=function(){return V.v==='home'&&MY.includes(V.sub)?null:_tip()};
const _r=render;render=function(){if(!at('aft')){apStop();clearTimeout(ATM);ATM=0;AI=null}_r();const a=A();if(!a||!$('splash').hidden)return;
  const s=sumP();if(PS&&PS[0]===day()&&PS[2]===PM.cur&&s>PS[1])setTimeout(offer,500);PS=[day(),s,PM.cur];
  if(V.v==='home'&&MY.includes(V.sub)){$('nav').hidden=true;a.innerHTML=V.sub==='aft'?aftPage():V.sub==='fri'?friPage():nmPage();return}
  if(V.v==='home'&&!V.sub){const tl=a.querySelector('.tiles.tl2');if(tl&&!tl.querySelector('[data-a="nmGo"]')){const g=tl.querySelector('[data-v="tafsir"]')||tl.lastElementChild,h='<button class="tile kid" style="--c:#6FB7EE" data-a="nmGo"><span class="tk"><span class="mo-tk" lang="ar">الله</span></span><b>'+t('أسماء الله','Names of Allah')+'</b><span class="mute">'+t('اسم اليوم: ','Today: ')+t(NM[nmDay()].ar,NM[nmDay()].en)+'</span></button>';if(g)g.insertAdjacentHTML('afterend',h)}
    if(isFri()&&!a.querySelector('#frCard')){const j=$('jcard2')||a.querySelector('.card');if(j)j.insertAdjacentHTML('beforebegin',frCard())}}
  if(V.v==='habits'){const c=$('rbAdh');if(c&&!$('apCard'))c.insertAdjacentHTML('afterend',apCard()+frCard())}
  if(V.v!=='parent')PE=false;else if(ptab==='set'&&!$('parCard')){const c=$('rbLock')||a.querySelector('.card');if(c)c.insertAdjacentHTML('beforebegin',parCard())}
  if(V.v==='parent'&&ptab==='set'&&!$('rvCard')){const c=$('rbSc')||a.querySelector('.card');if(c)c.insertAdjacentHTML('afterend',rvCard())}
  if(V.v==='games'&&V.sub==='salah'){const b=[...a.children].find(x=>x.dataset.a==='slGo');if(b&&!a.querySelector('[data-a=apGo]')&&a.querySelector('.sl-c.sh'))b.insertAdjacentHTML('beforebegin','<button class="btn" data-a="apGo">'+t('أذكار بعد الصلاة','Adhkar after the prayer')+'</button>')}};
if($('splash').hidden)render();
})();
