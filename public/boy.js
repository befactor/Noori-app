/* Rabee: the boys' day, step by step: he wakes up, prays, washes, brushes his teeth, dresses, eats, packs his bag and walks
   to school; then the afternoon, the evening and the night. The meals, the prayer, the teeth, the bed and the hobbies are the
   ones of day.js and play.js; here are the page, the boy himself, and what only his day has. Pictures: img/r/bo-*, br-*. */
(function(){
'use strict';
const {act}=window.RB,{HAVE}=window.RB2,RM=window.ROOM,{X,st,R,im,ho}=RM,K=window.DAY.K,{dy,head,scene,say,talk,big,mouth,bub,tray,it,bigB,drags,rub,bar,win,did,INIT}=K,GV='.webp?v=2';
const NM={t:{1:['قميص البيجاما','Pyjama top'],2:['الثوب الأبيض','White thobe'],3:['قميص المدرسة','School shirt'],4:['قميص الرياضة','Sports shirt'],5:['كنزة برتقالية','Orange hoodie'],6:['معطف الشتاء','Winter jacket'],7:['قميص السباحة','Swim shirt'],8:['قميص العيد','Eid shirt']},
 b:{1:['بنطال البيجاما','Pyjama trousers'],3:['بنطال المدرسة','School trousers'],4:['بنطال الرياضة','Sports trousers'],5:['بنطال جينز','Jeans'],6:['بنطال دافئ','Warm trousers'],7:['سروال السباحة','Swim shorts'],8:['بنطال العيد','Eid trousers']},
 s:{1:['خف البيت','Slippers'],2:['صندل','Sandals'],3:['حذاء المدرسة','School shoes'],4:['حذاء الملعب','Football shoes'],5:['حذاء رياضي','Trainers'],6:['حذاء الشتاء','Winter boots'],7:['شبشب البحر','Flip-flops'],8:['حذاء بني','Brown shoes']},
 h:{1:['شعري','My hair'],2:['طاقية','Prayer cap'],6:['قبعة الصوف','Woolly hat'],7:['نظارة السباحة','Swim goggles']}};
const nm=(k,n)=>t(NM[k][n][0],NM[k][n][1]),pc=x=>'<img class="gl" src="'+R+'bo-'+x+GV+'" alt="" draggable="false">';
const lays=(o,f)=>{const tp=o.t||'1',b=+tp===2?'':NM.b[o.b]?o.b:NM.b[tp]?tp:'1',h=NM.h[o.h]?o.h:'1';return pc('s'+(o.s||'1'))+(b?pc('b'+b):'')+'<img src="'+R+'bo-h'+h+GV+'" alt="'+t('البطل','The boy')+'" draggable="false">'+pc('t'+tp)+(f?pc('f-'+f).replace('gl"','gl fc"'):'')};
const FC=b=>{const m=/girl-(\w+)/.exec(b||'');return m&&m[1]!=='joy'?m[1]:''};
const fig=(o,f)=>'<span class="gr-g">'+lays(o,f)+'</span>';
const girl=(base,o,c)=>'<div class="gr-g bo'+(c?' '+c:'')+'" id="grG">'+lays(o||st().on,FC(base))+'</div>';
const face=f=>{const g=document.querySelector('#grS .gr-g');if(!g)return;const e=g.querySelector('.fc');if(e)e.remove();if(f&&f!=='joy')g.insertAdjacentHTML('beforeend',pc('f-'+f).replace('gl"','gl fc"'))};
document.addEventListener('click',()=>{if(V.sub==='room'&&avOf(S).g!=='girl'&&!face.d){face.d=1;['open','chew','teeth','sleep'].forEach(q=>{new Image().src=R+'bo-f-'+q+GV})}},{passive:true});
const th=(k,n)=>{const b=(window.ROOM_BB||{})['B'+k+n]||[0,0,100,100],w=b[2],h=b[3]*1.5,s=Math.max(w,h);return '<span class="gr-th"><img src="'+R+'bo-'+k+n+GV+'" alt="" draggable="false" style="aspect-ratio:2/3;width:'+(9200/s)+'%;left:'+(50-(b[0]+w/2)*92/s)+'%;top:'+(50-(b[1]*1.5+h/2)*92/s)+'%"></span>'};
const wear=o=>{Object.assign(st().on,o);save()};
/* the steps of the day: what is marked when it is done, what it opens, picture, name */
const g1='dyGo',h1='dyHob';
const D=[[['bwake',g1,'bwake',im('rt-wake'),'أستيقظ','Wake up'],['pray0',g1,'pray:0',im('rt-pray'),'صلاة الفجر','Fajr'],['bwash',g1,'bwash',HAVE.has('br-tap')?im('br-tap'):dy('soap'),'أغسل وجهي','Wash'],['teeth0',g1,'teeth:0',im('hb-teeth'),'أسناني','Teeth'],['bdress0',g1,'bdress:0',th('t',3),'ألبس','Get dressed'],['meal0',g1,'meal:0',im('hb-breakfast'),'الفطور','Breakfast'],['bbag',g1,'bbag',im('hb-bag'),'حقيبتي','My bag'],['bschool',g1,'bschool',im('rt-school'),'المدرسة','School']],
[['bdress1',g1,'bdress:1',th('t',5),'ملابس البيت','Home clothes'],['pray1',g1,'pray:1',im('rt-pray'),'صلاة الظهر','Dhuhr'],['meal1',g1,'meal:1',im('rt-lunch'),'الغداء','Lunch'],['closet','grC','',im('hb-toys'),'أرتب غرفتي','Tidy up']],
[['pray2',g1,'pray:2',im('rt-pray'),'صلاة العصر','Asr'],['bdress2',g1,'bdress:2',th('t',4),'ملابس الرياضة','Sports clothes'],['bball',g1,'bball',im('hb-ball'),'كرة القدم','Football'],['meal2',g1,'meal:2','<img src="img/g/apple.webp" alt="">','وجبة خفيفة','Snack'],['plant',h1,'plant',im('rt-garden'),'الزراعة','Planting'],['swim',h1,'swim',im('rt-swim'),'السباحة','Swimming'],['cook',h1,'cook',im('rt-cook'),'الطبخ','Cooking'],['rab',g1,'rab',dy('rab'),'أرنبي','My rabbit']],
[['pray3',g1,'pray:3',im('rt-pray'),'صلاة المغرب','Maghrib'],['meal3',g1,'meal:3',im('rt-dinner'),'العشاء','Dinner'],['tea',g1,'tea',dy('pot'),'شاي لجدتي','Tea for grandma'],['gift',g1,'gift',im('ui-gift'),'هدية لجدتي','A gift']],
[['pray4',g1,'pray:4',im('rt-pray'),'صلاة العشاء','Isha'],['bdress4',g1,'bdress:4',th('t',1),'البيجاما','Pyjamas'],['teeth4',g1,'teeth:4',im('hb-teeth'),'أسناني','Teeth'],['sleep',g1,'sleep',im('hb-sleep'),'أنام','Sleep']]];
/* the girl's day goes in the same order: she wakes up, prays, washes, dresses, eats and goes to school. Her clothes are the wardrobe of room.js */
const fm=()=>avOf(S).g==='girl',tg=(m,f,e)=>t(fm()?f:m,e),wr=(tm,p,a,e)=>['gwear'+tm,'grWr','',p,a,e];
const gd=()=>{return[[D[0][0],D[0][1],D[0][2],D[0][3],wr(0,RM.pic('u1'),'ألبس','Get dressed'),D[0][5],D[0][6],D[0][7]],
 [wr(1,RM.pic('b5'),'ملابس البيت','Home clothes'),D[1][1],D[1][2],D[1][3]],
 [D[2][0],D[2][3],D[2][4],D[2][5],D[2][6],['sew',h1,'sew',im('rt-sew'),'الخياطة','Sewing'],['read',h1,'read',im('hb-story'),'القراءة','Reading']],
 [D[3][0],wr(3,RM.pic('d4'),'أجمل ثيابي','My best clothes'),D[3][1],D[3][2],D[3][3]],
 [D[4][0],wr(4,RM.pic('y1'),'البيجاما','Pyjamas'),D[4][2],D[4][3]]]};
const dd=()=>fm()?gd():D;
const nx=tm=>dd()[tm].find(x=>!did(x[0])),full=tm=>!nx(tm);
const btn=(x,c,h)=>'<button class="'+c+'" data-a="'+x[1]+'" data-v="'+x[2]+'">'+h+'</button>';
function page(){const tm=RM.tm,T=RM.TMS,n=nx(tm),bg=['am','pm','pm','pm','nt'][tm],bed=(tm===0&&!did('bwake'))||(tm===4&&did('sleep'));
  const cl=(a,v,i,l,c)=>'<button class="cor5 '+c+'" data-a="'+a+'" data-v="'+v+'">'+im(i)+'<b>'+l+'</b></button>',l=dd()[tm];
  const sc='<div class="gr-s bo-s'+(bed?' bed':'')+'" id="grS" style="background-image:url('+R+(bed?(fm()?'dy-bed':'br-bed'):(fm()?'gr-room-':'br-room-')+bg)+'.webp)">'+(bed?'':(window.DAY?DAY.decor():'')+RM.girl('',null,'tap'))+(n?'<div class="gr-say" id="grY"></div>':say(t('ما شاء الله، أنهيت كل الخطوات!','Masha Allah, every step is done!')))+
    cl(fm()?'grWr':'dyGo',fm()?'':'bdress:9','hb-clothes',t('ملابسي','Clothes'),'l')+(bed?'':cl('dyGo','deco','dy-lantern',t('زينتي','Decorate'),'r'+(!n&&tm<4?' hi':'')))+cl('dyGo','acts',(' '+(window.RB_HAVE||'')+' ').includes(' ic-activity ')?'ic-activity':'rt-play',t('نشاطي','Activities'),'r up7')+'</div>';
  const go=n?'<button class="sunBtn" data-a="'+n[1]+'" data-v="'+n[2]+'"><span class="st5">'+n[3]+'</span><span>'+t(n[4],n[5])+'</span></button>':tm<4?'<button class="sunBtn" data-a="grT" data-v="'+(tm+1)+'">'+im('pr-'+(tm+1))+'<span>'+t(['الظهر','العصر','المغرب','الليل'][tm],['Noon','Afternoon','Evening','Night'][tm])+'</span></button>':'<button class="sunBtn" data-a="grOut">'+art4('ui-check')+'<span>'+t('انتهى اليوم','The day is done')+'</span></button>';
  return scene4('scene4 room5',(fm()?'gr-room-':'br-room-')+bg,t('غرفتي','My room'),'data-a="grOut"','rmMore','<nav class="picks4">'+T.map((x,i)=>'<button data-a="grT" data-v="'+i+'"'+(i===tm?' aria-current="true"':'')+' class="'+(full(i)?'ok':'')+'">'+im('pr-'+i)+t(x[1],x[2])+'</button>').join('')+'</nav>'+sc+
    '<div class="steps5 bo-w n'+l.length+'">'+l.map(x=>'<button class="'+(did(x[0])?'ok':'')+(x===n?' nx':'')+'" data-a="'+x[1]+'" data-v="'+x[2]+'" aria-label="'+t(x[4],x[5])+'">'+x[3]+'</button>').join('')+'</div>'+go)}
/* the light bulb of the room: every step by its name, and the photo for the album */
act('rmMore',()=>{const tm=RM.tm;sheet4([fm()&&['dyCam','','ui-spark','صورة للألبوم','A photo for the album'],[fm()?'grWr':'dyGo',fm()?'':'bdress:9','hb-clothes','ملابسي','Clothes'],['dyGo','deco','dy-lantern','زينتي','Decorate'],['dyGo','acts','ic-activity','نشاطي','Activities']],'<h3>'+t('خطوات الوقت','Steps of this time')+'</h3><div class="rm5">'+dd()[tm].map(x=>'<button class="soft4" data-a="'+x[1]+'" data-v="'+x[2]+'">'+x[3]+'<span>'+t(x[4],x[5])+'</span>'+(did(x[0])?art4('ui-check'):'')+'</button>').join('')+'</div>')});
document.addEventListener('click',e=>{if(e.target.closest('#modal .kit4')&&e.target.closest('[data-a=dyGo],[data-a=dyHob],[data-a=grWr],[data-a=dyCam],[data-a=grC]'))closeModal()},true);
/* a small hand shows the next step to a child who does not read yet */
const _r=render;render=function(){_r();if(V.v==='games'&&V.sub==='room'&&!RM.m)K.hand(()=>document.querySelector('.room5 .sunBtn,.gr-go')||document.querySelector('.gr-hb button:not(.ok)'),null,2600)};
/* after a step: straight on to the next one */
const end=(m,gift)=>{const tm=RM.tm,l=dd()[tm],key=m.k+(['pray','meal','teeth','bdress'].includes(m.k)?m.v:''),i=l.findIndex(x=>x[0]===key),n=l.slice(i+1).find(x=>!did(x[0]))||nx(tm),
  b=n?btn(n,'btn bo-nx',n[3]+'<span>'+t(n[4],n[5])+'</span>'):tm<4?'<button class="btn bo-nx" data-a="grT" data-v="'+(tm+1)+'">'+im('pr-'+(tm+1))+'<span>'+t(RM.TMS[tm+1][1],RM.TMS[tm+1][2])+'</span></button>':'';
  const ic=(a,v,l,p)=>'<button class="btn ghost bo-ic" data-a="'+a+'" data-v="'+v+'" aria-label="'+l+'"><svg viewBox="0 0 24 24">'+p+'</svg></button>';
  return '<div class="dy-end"><h2>'+t('أحسنت'+nm0(),'Well done'+nm0())+'!</h2><p>'+(m.msg||'')+'</p>'+(gift||'')+'<div class="bo-r">'+b+(m.k==='pray'||m.k==='bwake'?'':ic(['cook','plant','swim'].includes(m.k)?'dyHob':m.k==='closet'?'grC':'dyGo',m.k+(m.v==null?'':':'+m.v),t('مرة أخرى','Again'),'<path d="M20 12a8 8 0 1 1-2.6-5.9M20 3v4.500h-4.500"/>'))+ic('dyBack','',t('يومي','My day'),'<path d="M4 11l8-7 8 7M6 10v9h12v-9"/>')+'</div></div>'};
/* nobody goes out in pyjamas */
const out=n=>{const o=st().on;return o.t&&!'17'.includes(o.t)?o:{t:n,b:n,s:n,h:'1'}};
const nm0=()=>window._nm0();
const later=(m,ms,f)=>setTimeout(()=>{if(RM.m===m&&!m.end)f()},ms);
/* a picture of fixed shape that always covers the scene, so things keep their place in it */
const stage=(k,h,x,m)=>'<div class="gr-s dy-s bo-st" id="grS"><div class="bo-in" id="boI" style="background-image:url('+R+k+'.webp)">'+h+'</div>'+x+'</div>';
/* ================= waking up ================= */
X.bwake={view(m){const L=t('أستيقظ','Wake up');if(m.s>1||m.end)return head(L)+(fm()?(h,x)=>'<div class="gr-s dy-s" id="grS" style="background-image:url('+R+'gr-room-am.webp)">'+RM.girl('gr-girl-joy',{},'')+x+'</div>':(h,x)=>stage('br-bed-up',h,x))('',say(t('الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور.','All praise is for Allah who gave us life after sleep.'))+(m.end?end(m):bigB('boUp','',t('الحمد لله','Alhamdulillah'))));
  return head(L)+stage(fm()?'dy-bed':m.s?'br-bed-up':'br-bed','<u class="bo-win'+(fm()?' g':'')+'" id="boW"></u>',say(t('طلع الصبح! نسحب الشمس إلى النافذة.','Morning is here! Drag the sun to the window.')))+tray(it('s','<img src="'+R+(HAVE.has('gd-sun')?'gd-sun':'dy-sun')+'.webp" alt="" draggable="false">',t('الشمس','The sun'),'nx'))},
 mount(m){if(m.end||m.s)return;drags({at:()=>{const r=$('boW').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height/2,r:60}},end:.9,use(){m.s=2;sfx('win');render();RM.spark()}})}};
/* a new day starts in pyjamas */
act('boUp',()=>{const o=st().on;if(fm()){const y=o.y;Object.keys(o).forEach(k=>delete o[k]);if(y)o.y=y;save()}else wear({t:'1',b:'1',s:'1',h:'1'});win('bwake',tg('استيقظ البطل نشيطا وحمد الله.','استيقظت نشيطة وحمدت الله.','He woke up full of energy and thanked Allah.'))});
/* ================= washing ================= */
const WS=[['w','br-tap','الماء','Water',['نفتح الصنبور ونبلل الوجه بالماء.','Open the tap and wet his face.']],['s','dy-soap','الصابون','Soap',['نحرك الصابون على الوجه.','Move the soap over the face.']],['w','br-tap','الماء','Water',['نغسل الصابون بالماء.','Rinse the soap with water.']],['t','dy-towel','المنشفة','Towel',['نجفف الوجه بالمنشفة.','Dry the face with the towel.']],['c','br-comb','المشط','Comb',['نمشط الشعر برفق.','Comb the hair gently.']]];
INIT.bwash=()=>({s:0});
X.bwash={view(m){const L=t('أغسل وجهي','I wash my face');if(m.end)return head(L)+scene(big(null,'joy')+say(t('وجهي نظيف وشعري مرتب!','My face is clean and my hair is tidy!'))+end(m));const w=WS[m.s],rb=m.s===1||m.s>2;
  return head(L)+scene(big(null,'')+say(t(w[4][0],w[4][1]))+(m.s===2?[...Array(12)].map((_,i)=>'<i class="dy-f" style="left:'+(38+(i*7)%25)+'%;top:'+(38+(i*11)%26)+'%"></i>').join(''):'')+(rb?'<span class="dy-tool wh'+(m.s===4?' cb':'')+'" id="dyTool"><img src="'+R+w[1]+'.webp" alt=""></span>':''))+
   (rb?tray(bar):tray([['w','br-tap','الماء','Water'],['s','dy-soap','الصابون','Soap'],['t','dy-towel','المنشفة','Towel'],['c','br-comb','المشط','Comb']].map(x=>it(x[0],'<img src="'+R+x[1]+'.webp" alt="" draggable="false">',t(x[2],x[3]),x[0]===w[0]?'nx':'off')).join('')))},
 mount(m){if(m.end)return;const at=()=>{const p=mouth(),c=m.s===4;return{x:p.x,y:p.y-(c?p.r*2.1:p.r*.6),r:p.r*2}};
  if(m.s===0||m.s===2)return drags({hint:'w',at,end:.9,use(){sfx('water');const p=at();bub(22,p.x,p.y);document.querySelectorAll('.dy-f').forEach(e=>e.remove());later(m,750,()=>{m.s++;sfx('ok');render()})}});
  let n=0;rub({at,need:1300,tick(e){if(++n%12===1)sfx(m.s===1?'soap':m.s===4?'brush':'swish');if(m.s===1&&n%4===0){const s=$('grS').getBoundingClientRect(),q=document.createElement('i');q.className='dy-f';q.style.cssText='left:'+(e.clientX-s.left+(Math.random()-.5)*40)+'px;top:'+(e.clientY-s.top+(Math.random()-.5)*30)+'px';$('grS').appendChild(q)}},done(){sfx('ok');later(m,350,()=>{if(m.s<4){m.s++;render()}else win('bwash',tg('غسل وجهه ومشط شعره. النظافة جميلة.','غسلت وجهها ومشطت شعرها. النظافة جميلة.','A clean face and tidy hair.'))})}})}};
/* ================= getting dressed ================= */
/* for each time: what suits it, what does not, and what to say */
const O={0:[{t:['3','5'],b:['3','5'],s:['3','5']},{t:'1',b:'1',s:'7'},'ملابس المدرسة: اسحب القطعة إلى البطل.','School clothes: drag each piece to him.'],1:[{t:['5','4'],b:['5','4'],s:['1','5']},{t:'6',b:'7',s:'6'},'رجع من المدرسة. ماذا يلبس في البيت؟','Back from school. What does he wear at home?'],2:[{t:['4'],b:['4'],s:['4']},{t:'2',b:'8',s:'2'},'وقت اللعب! ماذا يلبس للملعب؟','Play time! What does he wear to the pitch?'],4:[{t:['1'],b:['1'],s:['1']},{t:'6',b:'3',s:'3'},'اقترب وقت النوم. ماذا يلبس؟','Bedtime is near. What does he wear?']};
const OR=['t','b','s'];
INIT.bdress=v=>v==='9'?{s:0,tb:'t'}:{s:0,c:OR.map(k=>{const x=O[v];return x[0][k].concat(x[1][k],x[0][k].length<2?[k==='t'?'7':k==='b'?'6':'8']:[]).map((n,i)=>[n,(i*7+k.charCodeAt(0)+(new Date()).getDate()*3)%5]).sort((a,b)=>a[1]-b[1]).map(y=>y[0])})};
X.bdress={view(m){const L=t('ملابسي','My clothes'),o=st().on;
  if(m.end)return head(L)+scene(girl('',null,'joy')+say(t('أنا جاهز! شكرا لك.','I am ready, thank you!'))+end(m));
  if(m.v==='9'){const l=Object.keys(NM[m.tb]).filter(n=>!(m.tb==='b'&&o.t==='2'));return head(L)+scene(girl('')+say(t('اختر ما تحب واسحبه إلى البطل.','Pick what you like and drag it to him.')))+'<div class="bo-tb">'+[['t','5','قمصان','Tops'],['b','5','بناطيل','Trousers'],['s','5','أحذية','Shoes'],['h','2','الرأس','Head']].map(x=>'<button class="'+(m.tb===x[0]?'on':'')+'" data-a="boTb" data-v="'+x[0]+'">'+th(x[0],x[1])+'<b>'+t(x[2],x[3])+'</b></button>').join('')+'</div>'+tray(l.map(n=>it(m.tb+n,th(m.tb,n),'',(o[m.tb]||'1')===n?'nx':'')).join('')).replace('dy-t"','dy-t x4"')}
  const k=OR[m.s];return head(L)+scene(girl('')+say(t(O[m.v][2],O[m.v][3])))+tray(m.c[m.s].map(n=>it(k+n,th(k,n),nm(k,n))).join(''))},
 mount(m){if(m.end)return;const at=i=>{const r=document.querySelector('#grS .gr-g').getBoundingClientRect(),k=(i||'t')[0];return{x:r.left+r.width/2,y:r.top+r.height*{t:.46,b:.74,s:.92,h:.2}[k],r:70}};
  const hk=OR[m.s],hn=m.v!=='9'&&m.c[m.s].find(n=>O[m.v][0][hk].includes(n));drags({hint:hn?hk+hn:'',at,end:1.1,use(i,b){const k=i[0],n=i.slice(1);
   if(m.v==='9'){wear({[k]:n});if(k==='t'&&n!=='2'&&!NM.b[st().on.b])wear({b:NM.b[n]?n:'5'});sfx('ok');render();RM.spark();return}
   if(!O[m.v][0][k].includes(n)){sfx('no');b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk');talk(t(nm(k,n)+' لوقت آخر. جرب غيره.','That is for another time. Try another one.'));return}
   wear({[k]:n,h:'1'});m.s++;if(k==='t'&&+m.v!==4&&st().on.b==='1')wear({});sfx('ok');if(m.s>2)win('bdress'+m.v,t('لبس ملابسه وحده وصار جاهزا.','He got dressed all by himself.'));else{render();RM.spark()}}})}};
act('boTb',v=>{RM.m.tb=v;sfx('tap');render()});
/* ================= the school bag ================= */
const BG=[['hb-homework','الدفتر','Notebook',1],['ty-car','السيارة','Toy car',0],['hb-story','الكتاب','Book',1],['dy-sandwich','الشطيرة','Sandwich',1],['hb-ball','الكرة','Ball',0],['dy-water','الماء','Water',1],['ty-dino','الديناصور','Dinosaur',0],['g/apple','التفاحة','Apple',1]].filter(x=>x[0].startsWith('g/')||/^hb/.test(x[0])||HAVE.has(x[0]));
const bi=x=>'<img src="'+(x[0].startsWith('g/')?'img/'+x[0]:R+x[0])+'.webp" alt="" draggable="false">';
INIT.bbag=()=>({in:[]});
X.bbag={view(m){const L=t('أجهز حقيبتي','I pack my bag');if(m.end)return head(L)+scene('<span class="bo-bg dn">'+im('hb-bag')+'</span>'+RM.girl('',null,'joy')+say(t('حقيبتي جاهزة!','My bag is ready!'))+end(m));
  return head(L,'<i class="sw-n">'+num(m.in.length)+'/'+num(5)+'</i>')+scene('<span class="bo-bg" id="boB">'+im('hb-bag')+'</span>'+say(m.tx||t('ماذا نأخذ إلى المدرسة؟ نسحبه إلى الحقيبة.','What do we take to school? Drag it into the bag.')))+tray(BG.map((x,i)=>it(i,bi(x),t(x[1],x[2]),m.in.includes(i)?'gone':'')).join('')).replace('dy-t"','dy-t x4"')},
 mount(m){if(m.end)return;const nh=BG.findIndex((x,i)=>x[3]&&!m.in.includes(i));drags({hint:''+nh,at:()=>{const r=$('boB').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height*.45,r:r.width*.4}},end:.4,use(i,b){const x=BG[+i];if(!x[3]){sfx('no');b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk');talk(t('اللعبة تنتظرك في البيت.','The toy waits for you at home.'));return}
   m.in.push(+i);m.tx=t('أحسنت! ماذا أيضا؟','Well done! What else?');sfx('ok');const e=$('boB');if(e)e.classList.add('pop');if(m.in.length>=5)win('bbag',tg('جهز حقيبته بنفسه ولم ينس شيئا.','جهزت حقيبتها بنفسها ولم تنس شيئا.','The bag is packed and nothing is forgotten.'));else{render();$('boB').classList.add('pop');RM.spark()}}})}};
/* ================= the way to school ================= */
/* she goes to school in what she chose, or in her uniform, with her bag on her back */
const sch=()=>{const o=Object.assign({},st().on);return Object.assign(RM.dressed(o)&&!o.p&&!o.w&&!o.y?o:{u:'1',h:'1',s:'3'},{g:'1'})};
/* where he stands on the path: how far, x, y of his feet, height, all in parts of the picture */
const PH=[[0,52,97,58],[.35,56,80,36],[.65,51,64,21],[.85,42,54,14],[1,32,48,10]],pos=p=>{let i=0;while(i<PH.length-2&&p>PH[i+1][0])i++;const a=PH[i],b=PH[i+1],k=(p-a[0])/(b[0]-a[0]);return[1,2,3].map(j=>a[j]+(b[j]-a[j])*k)};
const SS=[.22,.42,.6,.78];
const put=p=>{const q=pos(p);return 'left:'+q[0]+'%!important;top:'+(q[1]-q[2])+'%;height:'+q[2]+'%!important'};
X.bschool={view(m){const L=t('إلى المدرسة','To school'),f='<div class="gr-g bo wlk" id="grG" style="'+put(m.end?.6:m.p||0)+'">'+(fm()?RM.dress(sch()):lays(out('3'))+'<img class="bo-bk" src="'+R+'hb-bag.webp" alt="">')+'</div>';
  if(m.end)return head(L)+stage('br-street','',f.replace('class="gr-g','class="gr-g sx')+say(t('وصلت في الموعد!','I arrived on time!'))+end(m));
  return head(L)+stage('br-street',SS.map((x,i)=>{const q=pos(x);return '<img class="bo-sr'+((m.p||0)>x?' got':'')+'" data-i="'+i+'" src="'+R+'ui-star.webp" alt="" style="left:'+q[0]+'%;top:'+(q[1]-q[2]*.35)+'%;width:'+(4+q[2]*.16)+'%">'}).join('')+f,say(m.s?tg('اسحب البطل على الطريق إلى المدرسة.','اسحبي البنت على الطريق إلى المدرسة.','Drag along the path to school.'):t('ماذا نقول عندما نخرج من البيت؟','What do we say when we leave home?'))+(m.s?'':bigB('boDu','',t('بسم الله، توكلت على الله','Bismillah, tawakkaltu ala Allah'))))},
 mount(m){if(m.end||!m.s)return;const s=$('boI'),G=$('grG');m.p=m.p||0;K.hand(()=>$('grG'),()=>{const r=s.getBoundingClientRect(),q=pos(.6);return{x:r.left+r.width*q[0]/100,y:r.top+r.height*q[1]/100}},900);
  let dn=0,last=0;const S0=$('grS');const go=e=>{const r=s.getBoundingClientRect(),y=(e.clientY-r.top)/r.height*100+6;let p=(97-y)/(97-48);p=Math.max(0,Math.min(1,p));if(p<=m.p)return;m.p=Math.min(p,m.p+.03);G.style.cssText=put(m.p);if(Date.now()-last>260){last=Date.now();sfx('tap')}
    document.querySelectorAll('.bo-sr:not(.got)').forEach(x=>{if(m.p>=SS[+x.dataset.i]){x.classList.add('got');sfx('ok')}});if(m.p>=1&&!m.dn){m.dn=1;later(m,500,()=>win('bschool',tg('خرج مبكرا ووصل إلى المدرسة في الموعد.','خرجت مبكرة ووصلت إلى المدرسة في الموعد.','Early out, and at school on time.')))}};
  S0.onpointerdown=e=>{if(e.target.closest('button'))return;dn=1;try{S0.setPointerCapture(e.pointerId)}catch(x){}go(e)};S0.onpointermove=e=>{if(dn)go(e)};S0.onpointerup=S0.onpointercancel=()=>{dn=0}}};
act('boDu',()=>{const m=RM.m;m.s=1;sfx('ok');render();RM.spark()});
/* ================= football ================= */
X.bball={view(m){const L=t('كرة القدم','Football'),f='<div class="gr-g bo" id="grG" style="left:21%!important;top:47%;height:46%!important">'+lays(out('4'))+'</div>';m.n=m.n||0;
  if(m.end)return head(L)+stage('br-pitch','',girl('',out('4'),'joy')+say(t('خمسة أهداف! لعبة رائعة.','Five goals! What a game.'))+end(m));
  return head(L,'<i class="sw-n" id="boN">'+num(m.n)+'/'+num(5)+'</i>')+stage('br-pitch','<img class="bo-tg" id="boT" src="'+R+'ui-star.webp" alt="">'+f+'<img class="bo-ba" id="boK" src="'+R+'hb-ball.webp" alt="" draggable="false">',say(t('ادفع الكرة بإصبعك إلى المرمى.','Flick the ball into the goal.')))},
 mount(m){if(m.end)return;const s=$('boI'),S0=$('grS'),B=$('boK'),G=$('grG');K.hand(()=>$('boK'),()=>{const r=s.getBoundingClientRect();return{x:r.left+r.width*.5,y:r.top+r.height*.42}},1200);let a=0;
  const kick=x=>{if(m.fly)return;m.fly=1;const inn=x>33&&x<67,near=Math.abs(x-tx())<9;sfx('whoosh');B.style.cssText='left:'+Math.max(6,Math.min(94,x))+'%;top:'+(inn?41:30)+'%;width:5.5%;rotate:900deg';setTimeout(()=>{if(RM.m!==m)return;if(inn){m.n++;sfx(near?'win':'ok');G.classList.add('joy');setTimeout(()=>G.classList.remove('joy'),1500);const r=B.getBoundingClientRect();RM.spark(r.left,r.top);const n=$('boN');if(n)n.textContent=num(m.n)+'/'+num(5);talk(near?t('هدف رائع، أصبت النجمة!','Great goal, right on the star!'):t('هدف!','Goal!'))}else{sfx('no');talk(t('قريبة! حاول مرة أخرى.','So close! Try again.'))}
     setTimeout(()=>{if(RM.m!==m)return;if(m.n>=5){m.fly=0;return win('bball',t('لعب بنشاط ولم يغضب من أحد. الرياضة قوة.','He played well and was kind to everyone.'))}B.style.transition='none';B.style.cssText='transition:none';void B.offsetWidth;B.style.cssText='';m.fly=0},800)},620)};
  const tx=()=>{const r=s.getBoundingClientRect(),q=$('boT').getBoundingClientRect();return(q.left+q.width/2-r.left)/r.width*100};
  S0.onpointerdown=e=>{if(e.target.closest('button')||m.fly)return;a=[e.clientX,e.clientY];try{S0.setPointerCapture(e.pointerId)}catch(x){}};
  S0.onpointerup=e=>{if(!a)return;const r=s.getBoundingClientRect(),dx=e.clientX-a[0],dy=e.clientY-a[1];a=0;if(Math.hypot(dx,dy)<12)return kick(((e.clientX-r.left)/r.width*100-50)*.6+50);if(dy>-10)return;const k=(r.height*.43)/-dy;kick(50+dx*k/r.width*100*.8)}}};
/* the tile among the games */
const tile=()=>'<button class="gr-tile bo-t" data-a="grGo"><span class="gr-pv"><span class="gr-g mini">'+lays({t:'5',b:'5',s:'5',h:'1'})+'</span></span><span class="g"><b>'+t('يومي','My day')+'</b><small>'+t('أستيقظ وأغتسل وأصلي وألبس، ثم المدرسة واللعب','I wake up, wash, pray and dress, then school and play')+'</small></span></button>';
window.BOY={fig,girl,face,th,nm,wear,page,end,tile,lays,D};
if($('splash').hidden)render();
})();
