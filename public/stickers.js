/* Rabee: "My stickers". An album of many pages where each sticker carries the name of what the child achieved, and scenes
   (a street, a farm, the sea...) on which matching stickers are stuck, moved, turned and made bigger.
   Saved: S.stk = the album's stickers in order: {i picture, n name, d day, in 1 stuck, f 1 added by the child}; older ones have t and c only.
   S.bkc = the paper of each page. S.scn = {scene: [[picture, x, y, size, turned]]}, x and y in parts of a hundred of the scene. */
(function(){
'use strict';
const {act}=window.RB,R='img/r/',HAVE=new Set((window.RB_HAVE||'').split(' '));
const src=k=>k.startsWith('g/')||k.startsWith('n/')?'img/'+k+'.webp':R+k+'.webp',pic=(k,c)=>'<img src="'+src(k)+'" alt="" draggable="false"'+(c?' class="'+c+'"':'')+'>';
/* the stickers, by family */
const FAM=[
['sk-star','نجوم','Stars',['sk-star','sk-heart','sk-moon','sk-sun','sk-flower','sk-butterfly','st-trophy','ui-medal','n/badge-star','n/badge-crescent','n/badge-trophy','ui-gift']],
['st-bus','الشارع','Street',['ty-car','st-bus','st-taxi','st-truck','st-ambulance','st-bike','st-light','st-building','st-shop','st-tree','dy-house','ty-train']],
['st-cow','المزرعة','Farm',['st-cow','st-sheep','st-hen','st-horse','st-duck','st-bee','st-tractor','st-barn','st-corn','dy-rab','gd-sun','st-tree']],
['st-whale','البحر','Sea',['st-whale','st-fish','st-turtle','st-octopus','st-crab','st-dolphin','st-shell','st-boat','st-sub','ho-ring','ty-ball','st-palm']],
['st-plane','السماء','Sky',['st-plane','st-heli','st-airball','st-bird','ty-rocket','st-planet','st-earth','st-astro','gd-cloud','sk-moon','dy-stars','sk-star']],
['st-lion','الغابة','Jungle',['st-lion','st-elephant','st-giraffe','st-camel','st-fox','st-frog','st-bear','ty-dino','st-palm','sk-butterfly','g/panda','g/cat']],
['g/strawberry','طعامي','Food',['g/apple','g/banana','g/strawberry','g/grapes','g/orange','g/kiwi','st-pomegranate','st-lemon','ho-cake','g/cone','dy-dates','dy-juice']],
['ty-blocks','ألعابي','Toys',['ty-ball','hb-ball','ty-blocks','ty-puzzle','ty-train','ty-rocket','ty-dino','ty-bunny','dy-teddy','ty-car','g/balloon','hb-toys']],
['st-mosque','مسجدي','Mosque',['st-mosque','hb-quran','rt-pray','dy-lantern','dy-crescent','st-palm','rt-adhkar','dy-dates','sk-moon','st-key','st-envelope','rt-kind']]].map(f=>[f[0],f[1],f[2],f[3].filter(k=>k.includes('/')||/^(hb|sk)-/.test(k)||HAVE.has(k))]);
/* what can be achieved: picture, "I" sentence, English, does it take a length of time */
const ACH=[['hb-quran','حفظت سورة','I memorized a surah','q'],['ui-scroll','حفظت حديثا','I learned a hadith',''],['rt-pray','صليت صلواتي','I prayed my prayers','t'],['rt-room','رتبت غرفتي وحدي','I tidied my room by myself','t'],['hb-bath','ذهبت إلى الحمام بنفسي','I went to the bathroom by myself','t'],['hb-teeth','نظفت أسناني','I brushed my teeth','t'],['hb-sleep','نمت في موعدي','I went to bed on time','t'],['hb-clothes','لبست ملابسي وحدي','I got dressed by myself','t'],['hb-help','ساعدت أهلي','I helped my family','t'],['rt-lunch','أكلت طعامي كله','I finished my food','t'],['hb-story','قرأت قصة','I read a story','t'],['rt-kind','كنت لطيفا مع غيري','I was kind to others','t'],['hb-plant','سقيت الزرع','I watered the plants','t'],['rt-gym','لعبت الرياضة','I did sport','t'],['ui-spark','إنجاز آخر','Something else','w']];
const DUR=[['','اليوم','Today'],['لمدة 3 أيام','3 أيام','3 days','for 3 days'],['لمدة أسبوع','أسبوع','A week','for a week'],['لمدة أسبوعين','أسبوعان','Two weeks','for two weeks'],['لمدة شهر','شهر','A month','for a month']];
const girl=()=>avOf(S).g==='girl',aName=a=>t(girl()?a[1].replace('لطيفا','لطيفة'):a[1],a[2]);
const OLD={football:'hb-ball',moon:'sk-moon',heart:'sk-heart',star:'sk-star',garden:'sk-flower',space:'ty-rocket',beads:'ui-medal'},pOf=e=>e.i||OLD[e.t]||'sk-star',nOf=e=>e.n||t('أتممت ورد يومي','I finished my portion');
const PER=4,PAPER=[['#FFF3D6','#F2D79A'],['#E3F4FF','#A9D3EE'],['#FFE6EF','#F3B6CC'],['#E4F7E6','#A9DDB1'],['#EFE8FF','#C9B8F2'],['#FFE9DC','#F4BFA0']];
let D=null,PG=0,NEW=-1; /* D: the sticker being made {s:'a' what, 'q' which surah, 't' how long, 'w' words, 'p' picture; n name; f family} */
const inb=()=>S.stk.filter(e=>e.in),pend=()=>S.stk.filter(e=>!e.in).length,pages=()=>Math.max(1,Math.ceil(inb().length/PER));
const top=()=>scrollTo(0,0),show=()=>{render();top()};
const hd=(ti,a,x)=>'<div class="sk-hd readTop4"><button data-a="'+a+'" aria-label="'+t('رجوع','Back')+'">'+art4('ui-back')+'</button><b>'+ti+'</b>'+(x||'<i></i>')+'</div>';
/* ================= the album ================= */
const tabs=on=>'<nav class="picks4 two sk4">'+[['b','st-trophy','إنجازاتي','My achievements'],['s','st-bus','مشاهد','Sticker scenes']].map(x=>'<button data-a="skTab" data-v="'+x[0]+'"'+(on===x[0]?' aria-current="true"':'')+'>'+pic(x[1])+t(x[2],x[3])+'</button>').join('')+'</nav>';
function album(){stkSync();const l=inb(),n=pages();PG=Math.max(0,Math.min(PG,n-1));const pp=PAPER[((S.bkc||[])[PG]!=null?S.bkc[PG]:PG)%PAPER.length],w=pend(),it=l.slice(PG*PER,PG*PER+PER);
  return hd(t('ملصقاتي','My stickers'),'skOut','<span class="sk-ct">'+pic('sk-star')+num(l.length)+'</span>')+tabs('b')+
  '<div class="sk-pg" style="--p:'+pp[0]+';--q:'+pp[1]+'">'+[0,1,2,3].map(i=>{const e=it[i];return e?'<button class="sk-c'+(NEW===PG*PER+i?' nw':'')+'" data-a="skOne" data-v="'+(PG*PER+i)+'"><span>'+pic(pOf(e),'cut')+'</span><b>'+esc(nOf(e))+'</b></button>':'<button class="sk-c em" data-a="skAdd" aria-label="'+t('ألصق إنجازا','Add an achievement')+'"><span>+</span></button>'}).join('')+'</div>'+
  '<div class="sk-nv"><button data-a="skPg" data-v="-1" '+(PG?'':'disabled')+' aria-label="'+t('الصفحة السابقة','Previous page')+'"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button><button class="sk-cl" data-a="skCol" aria-label="'+t('لون الصفحة','Page colour')+'"><i style="background:'+pp[1]+'"></i>'+t('الصفحة ','Page ')+num(PG+1)+'/'+num(n)+'</button><button data-a="skPg" data-v="1" '+(PG<n-1?'':'disabled')+' aria-label="'+t('الصفحة التالية','Next page')+'"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg></button></div>'+
  '<button class="sunBtn sk-add" data-a="skAdd">'+(w?pic(pOf(S.stk.find(e=>!e.in)),'cut waiting4'):pic('ui-plus'))+'<span>'+(w?t('لديك ملصق جديد','You have a new sticker')+'<small>'+t('ماذا أنجزت؟','What did you achieve?')+'</small>':t('ألصق إنجازا جديدا','Add a new achievement'))+'</span></button>'}
/* ================= making a sticker: what, how long, which picture ================= */
function make(){const L=t('ماذا أنجزت؟','What did you achieve?');
  if(D.s==='a')return hd(L,'skX')+'<div class="sk-a">'+ACH.filter(a=>a[3]!=='q'||sur().length).map(a=>'<button data-a="skA" data-v="'+ACH.indexOf(a)+'">'+pic(a[0])+'<b>'+aName(a)+'</b></button>').join('')+'</div>';
  if(D.s==='q')return hd(t('أي سورة حفظت؟','Which surah?'),'skB')+'<div class="sk-q">'+sur().map(q=>'<button data-a="skQ" data-v="'+q.id+'">'+esc(sName(q))+'</button>').join('')+'</div>';
  if(D.s==='w')return hd(L,'skB')+'<div class="card sk-w"><label class="field">'+t('اكتب إنجازك','Write what you achieved')+'<input id="skW" maxlength="40" value="'+esc(D.n||'')+'"></label><button class="btn" data-a="skW">'+t('التالي','Next')+'</button></div>';
  if(D.s==='t')return hd(aName(D.a),'skB')+'<div class="sk-big">'+pic(D.a[0])+'</div><h2 class="sk-h">'+t('كم مدة؟','For how long?')+'</h2><div class="sk-t">'+DUR.map((d,i)=>'<button data-a="skT" data-v="'+i+'">'+t(d[1],d[2])+'</button>').join('')+'</div>';
  const f=FAM[D.f||0];return hd(t('اختر الملصق','Choose the sticker'),'skB')+'<p class="sk-nm">'+esc(D.n)+'</p><div class="sk-f">'+FAM.map((x,i)=>'<button class="'+(i===(D.f||0)?'on':'')+'" data-a="skF" data-v="'+i+'">'+pic(x[0])+'<b>'+t(x[1],x[2])+'</b></button>').join('')+'</div><div class="sk-g">'+f[3].map(k=>'<button data-a="skP" data-v="'+k+'">'+pic(k,'cut')+'</button>').join('')+'</div>'}
const sur=()=>Q.filter(q=>S.surahs[q.id]&&S.surahs[q.id].stage==='done');
/* ================= scenes ================= */
const ST='st-tree',SCN=[
['city','sc-city','br-street','المدينة','The city',['ty-car','st-light','st-bus','st-taxi','st-truck','st-ambulance','st-bike','st-building','st-shop','dy-house',ST,'st-mosque','st-bird','gd-cloud','gd-sun','ch-b1','ch-g1']],
['farm','sc-farm','hb-garden-bg','المزرعة','The farm',['st-cow','st-sheep','st-hen','st-duck','st-horse','st-tractor','st-barn','st-bee','st-corn','dy-rab',ST,'sk-flower','sk-butterfly','gd-sun','gd-cloud','ch-g3']],
['sea','sc-sea','hb-pool-bg','تحت البحر','Under the sea',['st-whale','st-fish','st-turtle','st-octopus','st-dolphin','st-crab','st-shell','st-sub','st-boat','ho-star']],
['space','sc-space','bg-space','الفضاء','Space',['ty-rocket','st-astro','st-planet','st-earth','sk-moon','sk-star','gd-sun','dy-stars']],
['sky','sc-sky','bg-noor','السماء والمطار','Sky and airport',['st-plane','st-heli','st-airball','st-bird','gd-cloud','gd-sun','g/balloon','sk-butterfly','ty-rocket']],
['jungle','sc-jungle','bg-garden','الغابة','The jungle',['st-lion','st-elephant','st-giraffe','st-frog','st-fox','st-bear','g/panda','st-bird','sk-butterfly','st-palm',ST,'sk-flower','ty-dino']],
['mosque','sc-mosque','br-street','المسجد','The mosque',['st-mosque','dy-lantern','sk-moon','sk-star','st-palm','hb-quran','rt-pray','dy-dates','st-bird','ch-b1','ch-g1','ch-b2','ch-g2']],
['beach','sc-beach','hb-pool-bg','الشاطئ','The beach',['ty-ball','ho-ring','st-boat','st-crab','st-shell','st-palm','st-bird','st-dolphin','st-turtle','gd-sun','gd-cloud','g/cone','rt-play']],
['pitch','br-pitch','br-pitch','الملعب','The pitch',['hb-ball','ty-ball','st-trophy','ui-flag','rt-gym','ch-b1','ch-b3','ch-b4','ch-g3','ch-g4',ST,'gd-sun','gd-cloud','st-bird']],
['room','gr-room-pm','gr-room-pm','غرفتي','My room',['ty-ball','ty-blocks','ty-train','ty-dino','ty-bunny','dy-teddy','hb-toys','dy-lantern','dy-plant','dy-crescent','dy-rab','g/cat','dy-house','ty-rocket']],
/* January 2027: opened one after another by memorizing */
['school','sc-school','br-street','المدرسة','The school',['st-bus','hb-bag','hb-ball','ty-ball',ST,'st-bench','st-kite','st-trophy','ch-b1','ch-g1','ch-b3','ch-g3','gd-sun','gd-cloud','st-bird']],
['garden','sc-garden','hb-garden-bg','الحديقة','The garden',['st-fountain','sk-flower','sk-butterfly','st-bee','st-bench','st-bird','dy-rab','st-kite','st-basket',ST,'ch-g2','gd-sun','gd-cloud']],
['desert','sc-desert','bg-noor','الصحراء','The desert',['st-camel','st-tent','st-campfire','st-palm','dy-dates','st-teapot','dy-lantern','st-horse','gd-sun','sk-moon','sk-star','ch-b2']],
['market','sc-market','br-street','السوق','The market',['st-fruitcart','st-basket','g/apple','g/orange','g/grapes','st-pomegranate','st-teapot','dy-lantern','st-shop','g/cat','st-bike','ch-b4','ch-g4']],
['harbor','sc-harbor','hb-pool-bg','الميناء','The harbour',['st-ship','st-boat','st-anchor','st-lighthouse','st-bird','st-fish','st-dolphin','st-truck','st-crab','gd-sun','gd-cloud']],
['zoo','sc-zoo','bg-garden','حديقة الحيوان','The animal park',['st-lion','st-elephant','st-giraffe','st-zebra','st-monkey','st-parrot','st-penguin','st-bear','g/panda',ST,'g/balloon','ch-b1','ch-g2']],
['station','sc-station','br-street','محطة القطار','The station',['ty-train','st-signal','st-bench','hb-bag','st-taxi','st-light','st-bird','gd-cloud','ch-b3','ch-g1','g/balloon']],
['snow','sc-snow','sc-sky','الثلج','The snow',['st-sled','st-snowtree','st-penguin','st-bear','st-fox','dy-house','gd-cloud','sk-star','st-bird','ch-b2','ch-g4']],
['kitchen','sc-kitchen','br-kitchen','المطبخ','The kitchen',['ho-cake','g/apple','g/banana','g/strawberry','dy-juice','dy-dates','st-teapot','st-basket','g/cone','st-lemon','ch-g3','ch-b4']],
['night','sc-night','rm-night','ليلة النجوم','A starry night',['sk-moon','sk-star','dy-stars','st-tent','st-campfire','dy-lantern','st-camel','st-palm','st-planet','ty-rocket']],
['ramadan','sc-ramadan','rm-night','ليلة رمضان','A Ramadan night',['dy-lantern','st-lanterns','dy-crescent','st-mosque','dy-dates','sk-star','sk-moon','st-palm','g/cat','ch-b1','ch-g1']],
['island','sc-island','hb-pool-bg','جزيرة الكنز','Treasure island',['st-chest','st-palm','st-ship','st-parrot','st-monkey','st-turtle','st-crab','st-shell','ty-ball','gd-sun','st-dolphin']]];
/* the order in which they open: the first is open from the start, each memorized surah opens the next one */
const ORD='city garden farm night sea desert space school mosque harbor jungle zoo sky snow beach market pitch station room kitchen ramadan island'.split(' ');
/* things as they are beside each other: how wide each is, in parts of a hundred of the scene */
const BIG={'st-building':34,'st-shop':32,'dy-house':32,'st-mosque':42,'st-barn':36,'st-tree':28,'st-palm':30,'st-whale':34,'st-bus':28,'st-truck':28,'st-ambulance':25,'st-elephant':28,'st-giraffe':28,'st-airball':24,'st-plane':28,'st-planet':26,'st-earth':26,'ch-b1':24,'ch-b2':24,'ch-b3':24,'ch-b4':24,'ch-g1':24,'ch-g2':24,'ch-g3':24,'ch-g4':24,'st-bee':12,'sk-butterfly':12,'sk-flower':13,'st-bird':14,'st-shell':12,'st-crab':16,'st-corn':13,'st-frog':15,'sk-star':12,'hb-ball':12,'ty-ball':14,'dy-dates':14,'st-light':15,'dy-stars':34,'st-tent':32,'st-campfire':16,'st-sled':22,'st-ship':38,'st-anchor':14,'st-lighthouse':28,'st-fountain':30,'st-bench':22,'st-kite':20,'st-fruitcart':30,'st-teapot':13,'st-basket':15,'st-zebra':26,'st-monkey':18,'st-parrot':13,'st-penguin':15,'st-chest':20,'st-signal':15,'st-snowtree':28,'st-lanterns':34};
const bg=s=>src(s[0]==='room'&&!girl()?'br-room-pm':HAVE.has(s[1])||/^(gr|br)-/.test(s[1])?s[1]:s[2]),sOf=id=>SCN.find(s=>s[0]===id),have=k=>k.includes('/')||/^(hb|sk|ch)-/.test(k)||HAVE.has(k),lay=id=>(S.scn=S.scn||{})[id]||(S.scn[id]=[]);
let SC=null,SEL=-1,SP=0;
/* ================= what memorizing gives =================
   S.sco = the scenes that are open, S.stb = stickers waiting to be stuck in a scene, S.scl = the last scene used.
   One ayah gives one sticker; a whole surah opens the next scene and gives five. Scenes a child had already used stay open. */
const scn7=()=>{if(S.sco)return;const o={city:1},n=Q.filter(q=>S.surahs[q.id]&&S.surahs[q.id].stage==='done').length;ORD.slice(0,n+1).forEach(k=>o[k]=1);Object.keys(S.scn||{}).forEach(k=>{if((S.scn[k]||[]).length)o[k]=1});S.sco=o;S.stb=Number.isFinite(S.stb)?S.stb:n?5:1;save()};
const isO=id=>{scn7();return !!S.sco[id]},bal=()=>{scn7();return S.stb|0},nextL=()=>ORD.find(k=>!isO(k)),last7=()=>{const k=S.scl;return k&&isO(k)?k:ORD.filter(isO).pop()};
const more7=()=>{sfx('no');modal('<section class="prompt4"><img src="'+R+'rt-mem.webp" alt=""><h2>'+t('نحتاج إلى ملصق جديد','We need a new sticker')+'</h2><p style="color:inherit">'+t('كل آية نحفظها تعطينا ملصقا، والسورة كاملة تعطينا خمسة ومشهدا جديدا.','Every ayah gives one sticker. A whole surah gives five and a new scene.')+'</p><button class="sunBtn" data-a="go" data-v="surahs">'+pic('rt-mem')+'<span>'+t('أحفظ آية','Memorize an ayah')+'</span></button><button class="soft4" data-a="close">'+t('رجوع','Back')+'</button></section>')};
/* the reward itself: the scene opens over the lesson, the child sticks the sticker, and the lesson goes on */
let RW=null;
function earn7(k,then){scn7();let id=last7(),op='';if(k==='s'){op=nextL()||'';if(op){S.sco[op]=1;id=op}S.stb+=5}else S.stb+=1;save();RW={k,id,op,then};open7()}
function open7(){if(!RW)return;if($('modal').firstChild||document.hidden){setTimeout(open7,350);return}
  const r=RW,s=sOf(r.id);SC=r.id;SEL=-1;S.scl=r.id;save();sfx('win');
  modal('<section class="rw7"><header><b>'+(r.op?t('فتحت مشهدا جديدا: ','A new scene: ')+t(s[3],s[4]):r.k==='s'?t('ربحت خمسة ملصقات!','Five stickers!'):t('ربحت ملصقا!','You earned a sticker!'))+'</b>'+cnt7()+'</header><div class="sc-w"><div class="sc-b'+(r.op?' new7':'')+'" id="scB" style="background-image:url('+bg(s)+')">'+lay(SC).map(stk).join('')+'</div></div>'+tray7(s)+'<button class="sunBtn" data-a="rwGo">'+pic('ui-check')+'<span>'+(r.k==='s'?t('تم','Done'):t('أكمل الحفظ','Keep memorizing'))+'</span></button></section>');
  const c=document.querySelector('#modal .card');if(c)c.classList.add('full7');if(r.op&&!matchMedia('(prefers-reduced-motion:reduce)').matches){const l=document.createElement('img');l.src=R+'ui-unlock.webp';l.className='lk7';$('scB').append(l);setTimeout(()=>l.remove(),1500)}}
const cnt7=()=>'<span class="cnt7'+(bal()?'':' z')+'" id="cnt7">'+pic('sk-star')+num(bal())+'</span>';
const tray7=s=>'<div class="sc-y" id="scY">'+s[5].filter(have).map(k=>'<button data-k="'+k+'">'+pic(k)+'</button>').join('')+'</div>';
const tell7=()=>{const c=$('cnt7');if(c)c.outerHTML=cnt7();const y=$('scY');if(y)y.classList.toggle('off7',!bal());const g=document.querySelector('.rw7 .sunBtn');if(g)g.classList.toggle('hi7',!bal())};
act('rwGo',()=>{const r=RW;RW=null;SC=null;SEL=-1;closeModal();if(r&&r.then)r.then()});
window.EARN7=earn7;
const SPG=10,scenes=()=>{scn7();const l=ORD.map(sOf).filter(Boolean),n=Math.ceil(l.length/SPG);SP=Math.max(0,Math.min(SP,n-1));return hd(t('ملصقاتي','My stickers'),'skOut',cnt7())+tabs('s')+'<div class="sk-s">'+l.slice(SP*SPG,SP*SPG+SPG).map(s=>'<button data-a="scGo" data-v="'+s[0]+'" class="'+(isO(s[0])?'':'shut7')+'"><span style="background-image:url('+bg(s)+')">'+((S.scn||{})[s[0]]||[]).slice(0,14).map(stk).join('')+'</span>'+(isO(s[0])?'':pic('ui-lock','lk8'))+'<b>'+t(s[3],s[4])+'</b></button>').join('')+'</div><div class="sk-nv"><button data-a="scPg" data-v="-1" '+(SP?'':'disabled')+' aria-label="'+t('الصفحة السابقة','Previous page')+'"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button><span class="sk-cl">'+num(ORD.filter(isO).length)+' / '+num(l.length)+'</span><button data-a="scPg" data-v="1" '+(SP<n-1?'':'disabled')+' aria-label="'+t('الصفحة التالية','Next page')+'"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg></button></div>'};
const stk=(e,i)=>'<i class="sc-i'+(i===SEL&&SC?' on':'')+'" data-i="'+i+'" style="left:'+e[1]+'%;top:'+e[2]+'%;width:'+e[3]+'%"><img src="'+src(e[0])+'" alt="" draggable="false"'+(e[4]?' style="transform:scaleX(-1)"':'')+'></i>';
const BT={big:'<path d="M12 5v14M5 12h14"/>',sml:'<path d="M5 12h14"/>',flip:'<path d="M12 4v16M8 7l-5 5 5 5M16 7l5 5-5 5"/>',del:'<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>'};
const tools=()=>'<div class="sc-t'+(SEL<0?' off':'')+'">'+[['big','أكبر','Bigger'],['sml','أصغر','Smaller'],['flip','أدره','Turn'],['del','أزله','Remove']].map(b=>'<button data-a="scT" data-v="'+b[0]+'" '+(SEL<0?'disabled':'')+'><svg viewBox="0 0 24 24">'+BT[b[0]]+'</svg>'+t(b[1],b[2])+'</button>').join('')+'<button class="sv" data-a="scSave"><svg viewBox="0 0 24 24"><path d="M12 4v11M7 11l5 5 5-5M5 20h14"/></svg>'+t('احفظ الصورة','Save picture')+'</button></div>';
const scene=()=>{const s=sOf(SC);return hd(t(s[3],s[4]),'scX','<button class="sk-un" data-a="scUn" '+(lay(SC).length?'':'disabled')+'>'+t('تراجع','Undo')+'</button>'+cnt7())+'<div class="sc-w"><div class="sc-b" id="scB" style="background-image:url('+bg(s)+')">'+lay(SC).map(stk).join('')+(lay(SC).length?'':'<p>'+t('اسحب ملصقا وضعه في المشهد','Drag a sticker into the scene')+'</p>')+'</div></div>'+tools()+'<div class="sc-y" id="scY">'+s[5].filter(have).map(k=>'<button data-k="'+k+'">'+pic(k)+'</button>').join('')+'</div>'};
const paint=()=>{const b=$('scB');if(!b)return;b.innerHTML=lay(SC).map(stk).join('');const w=document.querySelector('.sc-t');if(w)w.outerHTML=tools();const u=document.querySelector('.sk-un');if(u)u.disabled=!lay(SC).length};
/* dragging: from the tray into the scene, or a sticker already there */
document.addEventListener('pointerdown',e=>{if(!SC||!$('scB')||!e.target.closest)return;const tr=e.target.closest('#scY button'),it=e.target.closest('.sc-i'),B=$('scB'),L=lay(SC);
  if(it&&B.contains(it)){e.preventDefault();const i=+it.dataset.i,x=L[i],r=B.getBoundingClientRect(),dx=e.clientX-r.left-x[1]/100*r.width,dy=e.clientY-r.top-x[2]/100*r.height;if(SEL!==i){SEL=i;sfx('tap');paint()}const n=()=>B.querySelector('.sc-i[data-i="'+i+'"]');
    const mv=q=>{x[1]=+Math.max(2,Math.min(98,(q.clientX-r.left-dx)/r.width*100)).toFixed(1);x[2]=+Math.max(2,Math.min(98,(q.clientY-r.top-dy)/r.height*100)).toFixed(1);const m=n();if(m){m.style.left=x[1]+'%';m.style.top=x[2]+'%'}},up=()=>{removeEventListener('pointermove',mv);removeEventListener('pointerup',up);removeEventListener('pointercancel',up);save()};
    addEventListener('pointermove',mv);addEventListener('pointerup',up);addEventListener('pointercancel',up);return}
  if(tr){const k=tr.dataset.k,x0=e.clientX,y0=e.clientY,r=B.getBoundingClientRect(),w=(BIG[k]||20)/100*r.width;let g=null,dead=0;
    const mv=q=>{if(dead)return;if(!g){const ax=Math.abs(q.clientX-x0),ay=y0-q.clientY;if(ay<10)return ax>12&&(dead=1);g=document.createElement('img');g.src=src(k);g.className='sc-gh';g.style.width=w+'px';document.body.appendChild(g);tr.classList.add('up')}q.preventDefault();g.style.left=q.clientX+'px';g.style.top=(q.clientY-24)+'px'};
    const up=q=>{removeEventListener('pointermove',mv);removeEventListener('pointerup',up);removeEventListener('pointercancel',up);tr.classList.remove('up');const moved=!!g;if(g)g.remove();if(dead||q.type==='pointercancel')return;
      let x=(q.clientX-r.left)/r.width*100,y=(q.clientY-24-r.top)/r.height*100;if(!moved){x=30+Math.random()*40;y=45+Math.random()*30}else if(x<0||x>100||y<0||y>100)return;put(k,x,y)};
    addEventListener('pointermove',mv,{passive:false});addEventListener('pointerup',up);addEventListener('pointercancel',up);return}
  if(B.contains(e.target)&&SEL>=0){SEL=-1;paint()}});
function put(k,x,y){const L=lay(SC);if(!bal()){if(RW){tell7();sfx('no')}else more7();return}if(L.length>=40){modal('<h2>'+t('امتلأ المشهد','The scene is full')+'</h2><p>'+t('أزل ملصقا لتضع غيره.','Remove a sticker to add another.')+'</p><button class="btn" data-a="close">'+t('حسنا','OK')+'</button>');return}L.push([k,+x.toFixed(1),+y.toFixed(1),BIG[k]||20,0]);SEL=L.length-1;S.stb=bal()-1;save();sfx('ok');paint();tell7()}
act('scPg',v=>{SP+=+v;sfx('flip');render()});
act('scGo',v=>{if(!isO(v)){more7();return}S.scl=v;SC=v;SEL=-1;sfx('tap');show()});act('scX',()=>{SC=null;SEL=-1;show()});act('scUn',()=>{if(lay(SC).pop())S.stb=bal()+1;SEL=-1;save();sfx('flip');paint();tell7()});
act('scT',v=>{const L=lay(SC),x=L[SEL];if(!x)return;if(v==='big')x[3]=Math.min(70,Math.round(x[3]*1.2));if(v==='sml')x[3]=Math.max(6,Math.round(x[3]/1.2));if(v==='flip')x[4]=x[4]?0:1;if(v==='del'){L.splice(SEL,1);SEL=-1;S.stb=bal()+1}save();sfx(v==='del'?'flip':'tap');paint();tell7()});
/* the finished picture as a file */
act('scSave',async()=>{const s=sOf(SC),c=document.createElement('canvas');c.width=1080;c.height=1350;const x=c.getContext('2d'),im=u=>new Promise((y,n)=>{const i=new Image();i.onload=()=>y(i);i.onerror=n;i.src=u});
  try{const b=await im(bg(s)),k=Math.max(1080/b.width,1350/b.height);x.drawImage(b,(1080-b.width*k)/2,(1350-b.height*k)/2,b.width*k,b.height*k);
    for(const e of lay(SC)){const i=await im(src(e[0])),w=e[3]/100*1080,h=w*i.height/i.width;x.save();x.translate(e[1]/100*1080,e[2]/100*1350);if(e[4])x.scale(-1,1);x.drawImage(i,-w/2,-h/2,w,h);x.restore()}
    const a=document.createElement('a');a.download='rabee-'+SC+'.png';a.href=c.toDataURL('image/png');document.body.appendChild(a);a.click();a.remove();sfx('ok');cheer(t('حفظت الصورة','Picture saved'),true)}catch(e){cheer(t('لم تحفظ الصورة، حاول مرة أخرى','The picture was not saved, try again'))}});
/* ================= actions ================= */
act('skTab',v=>{D=null;SC=null;V={v:'home',sub:'book',tb:v};sfx('tap');show()});act('skOut',()=>{D=null;SC=null;NEW=-1;go('home')});
act('skPg',v=>{PG+=+v;NEW=-1;sfx('flip');render()});act('skCol',()=>{S.bkc=S.bkc||[];const c=S.bkc[PG]!=null?S.bkc[PG]:PG;for(let i=0;i<PG;i++)if(S.bkc[i]==null)S.bkc[i]=i;S.bkc[PG]=(c+1)%PAPER.length;save();sfx('tap');render()});
act('skAdd',()=>{D={s:'a'};V={v:'home',sub:'book',tb:'b'};sfx('tap');show()});act('skNew',()=>{D={s:'a'};V={v:'home',sub:'book',tb:'b'};sfx('tap');show()});
act('skX',()=>{D=null;show()});act('skB',()=>{D.s=D.s==='p'&&D.ed==null?(D.a[3]||'a'):'a';if(D.s==='a'&&D.ed!=null)D=null;show()});
act('skA',v=>{D.a=ACH[+v];D.n=aName(D.a);D.s=D.a[3]||'p';if(D.s==='w')D.n='';sfx('tap');show();const i=$('skW');if(i)i.focus()});
act('skQ',v=>{D.n=t('حفظت ','I memorized ')+sName(Q.find(q=>q.id===+v));D.s='p';sfx('tap');show()});act('skW',()=>{const v=$('skW').value.trim();if(!v){$('skW').focus();return}D.n=v;D.s='p';show()});
act('skT',v=>{const d=DUR[+v];D.n=aName(D.a)+(d[0]?' '+t(d[0],d[3]):'');D.s='p';sfx('tap');show()});act('skF',v=>{D.f=+v;sfx('tap');render()});
act('skP',v=>{if(D.ed!=null){inb()[D.ed].i=v;NEW=D.ed;D=null;save();sfx('ok');show();return}
  let e=S.stk.find(x=>!x.in);const l=S.stk;if(e)l.splice(l.indexOf(e),1);else e={f:1};e.in=1;e.i=v;e.n=D.n;e.d=day();l.push(e);D=null;save();NEW=inb().length-1;PG=Math.floor(NEW/PER);sfx('win');show();cheer(t('أحسنت'+nm(),'Well done'+nm()),true)});
act('skOne',v=>{const e=inb()[+v];if(!e)return;sfx('tap');modal('<div class="sk-one">'+pic(pOf(e),'cut')+'<h2>'+esc(nOf(e))+'</h2>'+(e.d?'<p class="mute">'+new Date(e.d+'T12:00:00').toLocaleDateString(S.lang==='ar'?'ar-EG-u-nu-latn':'en-GB',{day:'numeric',month:'long'})+'</p>':'')+'</div><button class="btn" data-a="close">'+t('ما أجمله!','Lovely!')+'</button><div class="row" style="justify-content:center"><button class="btn ghost sm" data-a="skEd" data-v="'+v+'">'+t('غير الملصق','Change the picture')+'</button>'+(e.f?'<button class="btn ghost sm" data-a="skDel" data-v="'+v+'">'+t('أزله','Remove')+'</button>':'')+'</div>')});
act('skEd',v=>{closeModal();D={s:'p',ed:+v,n:nOf(inb()[+v])};show()});act('skDel',v=>{const e=inb()[+v];closeModal();if(e)S.stk.splice(S.stk.indexOf(e),1);NEW=-1;save();render()});
const _g=go;go=function(v,o){D=null;SC=null;SEL=-1;RW=null;_g(v,o)};
bookHtml=function(){stkSync();return SC&&!RW?scene():D?make():V.tb==='s'?scenes():album()};
const _r=render;render=function(){_r();const a=$('app');if(!a)return;const on=V.v==='home'&&V.sub==='book';a.classList.toggle('sk',on);document.body.classList.toggle('sk-on',on)};
window.STK={ORD,isO,bal,FAM,ACH,DUR,SCN,BIG,PAPER};
if($('splash').hidden)render();
})();
