/* Rabee: her day in "My room". The child feeds the girl, leads her to the prayer, brushes her teeth, puts her to bed,
   and plays one new activity every day; finishing the day's activity opens a new piece in the wardrobe.
   Nothing is lost on a day that is missed, and she is never sad or hungry when the child comes back. */
(function(){
'use strict';
const {act}=window.RB,{HAVE}=window.RB2,RM=window.ROOM,{X,st,R,im,pic,nm2}=RM,A=()=>$('app');
const dy=(k,c)=>'<img class="'+(c||'')+'" src="'+R+'dy-'+k+'.webp" alt="" draggable="false">',fr=k=>'<img src="img/g/'+k+'.webp" alt="" draggable="false">';
const thing=k=>k.startsWith('g/')?fr(k.slice(2)):/^(rt|ui|ed|rm)-/.test(k)?im(k):dy(k);
/* what was done today */
const log=()=>{const s=st();if(!s.did||s.did.d!==day())s.did={d:day(),l:{}};return s.did.l},did=k=>!!log()[k],mark=k=>{log()[k]=1;save()};
const dayNo=()=>{const d=new Date();return Math.floor(Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())/864e5)};
const PN=[['صلاة الفجر','Fajr'],['صلاة الظهر','Dhuhr'],['صلاة العصر','Asr'],['صلاة المغرب','Maghrib'],['صلاة العشاء','Isha']];
const FOOD={egg:['البيض','the egg'],manousheh:['الزعتر','the manousheh'],cheese:['الجبن','the cheese'],yoghurt:['اللبن والعسل','the yoghurt'],sandwich:['الشطيرة','the sandwich'],salad:['السلطة','the salad'],maamoul:['المعمول','the maamoul'],dates:['التمر','the dates'],'rt-lunch':['الأرز والدجاج','rice and chicken'],'rt-dinner':['الشوربة','the soup'],'g/apple':['التفاح','the apple'],'g/banana':['الموز','the banana'],'g/grapes':['العنب','the grapes'],'g/orange':['البرتقال','the orange'],'g/strawberry':['الفراولة','the strawberry'],water:['الماء','the water'],milk:['الحليب','the milk'],juice:['العصير','the juice']};
const MEAL=[['الفطور','Breakfast',['egg','manousheh','cheese','yoghurt','g/banana'],'milk','hb-breakfast'],['الغداء','Lunch',['rt-lunch','salad','yoghurt','g/orange'],'water','rt-lunch'],['وجبة خفيفة','Snack',['g/apple','g/strawberry','sandwich','g/grapes','maamoul'],'juice','apple'],['العشاء','Dinner',['rt-dinner','cheese','dates','sandwich'],'water','rt-dinner']];
const ACTS=[['comb','أمشط شعرها','Comb her hair','hairbrush'],['wash','نغسل الملابس','Wash the clothes','washer'],['sky','ملابس الطقس','Dress for the weather','sun'],['gift','هدية لجدتي','A gift for grandma','ui-gift'],['tea','شاي لجدتي','Tea for grandma','pot'],['rab','أرنبي الصغير','My little rabbit','rab'],['deco','أزين غرفتي','Decorate my room','lantern']];
const todayAct=()=>ACTS[dayNo()%7];
const left=()=>RM.GIFT.length-(st().gf||0),giftDue=()=>left()>0&&st().gd!==day();
/* ---------- the room itself ---------- */
const side=tm=>{const a=[],T=todayAct();
  a.push({a:'dyGo',v:'pray:'+tm,p:im('rt-pray'),l:t(PN[tm][0],PN[tm][1]),ok:did('pray'+tm)});
  if(tm<4)a.push({a:'dyGo',v:'meal:'+tm,p:tm===2?fr('apple'):im(MEAL[tm][4]),l:t(MEAL[tm][0],MEAL[tm][1]),ok:did('meal'+tm)});
  if(tm===0||tm===4)a.push({a:'dyGo',v:'teeth:'+tm,p:im('hb-teeth'),l:t('الأسنان','Teeth'),ok:did('teeth'+tm)});
  if(tm<4)a.push({a:'dyGo',v:'acts',p:thing(T[3]),l:t('نشاطي','Play'),td:1,ok:did(T[0])});
  else{a.push({a:'grC',v:'',p:dy('basket'),l:t('الخزانة','Tidy')});a.push({a:'dyGo',v:'sleep',p:im('hb-sleep'),l:t('النوم','Sleep'),ok:did('sleep')})}
  return a};
const decor=()=>(st().dec||[]).map(d=>'<span class="dy-d" style="left:'+d[1]+'%;top:'+d[2]+'%">'+dy(d[0])+'</span>').join('');
const LOVE=[['أحبك!','I love you!'],['هيا نلعب معا!','Let\'s play together!'],['شكرا لأنك تعتنين بي.','Thank you for looking after me.'],['ما أجمل هذا اليوم!','What a lovely day!'],['أنت صديقتي المفضلة.','You are my best friend.']];
let tp=0,sayI=0;
const hint=()=>{const tm=RM.tm,h=[];if(!did('pray'+tm))h.push(t('حان وقت '+PN[tm][0]+'، هيا نصلي معا!','It is time for '+PN[tm][1]+', let\'s pray together!'));if(tm<4&&!did('meal'+tm))h.push(t('هل نأكل '+MEAL[tm][0]+' معا؟','Shall we have '+MEAL[tm][1].toLowerCase()+' together?'));if(!did(todayAct()[0])&&tm<4)h.push(t('نشاط اليوم: '+todayAct()[1]+'.','Today: '+todayAct()[2]+'.'));return h};
document.addEventListener('click',e=>{const g=e.target.closest&&e.target.closest('.gr-g.tap');if(!g||RM.m||Date.now()-tp<350)return;tp=Date.now();sfx('ok');RM.joy();RM.spark();const y=$('grY'),h=hint(),l=LOVE.map(x=>t(x[0],x[1])),a=[];l.forEach((x,i)=>{a.push(x);if(h[i%Math.max(h.length,1)]&&i<3)a.push(h[i%h.length])});if(y)y.textContent=a[sayI++%a.length]});
/* ---------- shared pieces of the activities ---------- */
const head=(ti,x)=>'<div class="dy-h"><button class="gr-x" data-a="dyBack" aria-label="'+t('رجوع','Back')+'"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button><b>'+ti+'</b>'+(x||'<i></i>')+'</div>';
const BG=['am','pm','pm','pm','nt'],bgs=()=>{const m=RM.m||{};return m.k==='meal'||m.k==='pray'||m.k==='teeth'?BG[+m.v||0]:'pm'},scene=(h,c,bg)=>'<div class="gr-s dy-s '+(c||'')+'" id="grS" style="background-image:url('+R+'gr-room-'+(bg||bgs())+'.webp)">'+h+'</div>';
const say=x=>'<div class="gr-say" id="grY">'+x+'</div>',talk=x=>{const y=$('grY');if(y){y.textContent=x;y.classList.remove('shk')}};
const inO=()=>{const o=Object.assign({},st().on);['g','t','o','f'].forEach(k=>delete o[k]);return o}; /* indoors: no bag, hat, coat or scarf */
const big=(o,f)=>RM.girl('gr-girl'+(f?'-'+f:''),o||inO(),'big');
const face=f=>{const i=document.querySelector('#grS .gr-g img[alt]:not([alt=""])');if(i){const u=R+'gr-girl'+(f?'-'+f:'')+RM.GV;if(!i.src.endsWith(u))i.src=u}};
['open','chew','teeth','sleep','joy'].forEach(f=>{let d=0;const go=()=>{if(d++)return;['open','chew','teeth','sleep','joy'].forEach(q=>{new Image().src=R+'gr-girl-'+q+RM.GV})};if(f==='open')document.addEventListener('click',e=>{if(V.sub==='room')go()},{passive:true})});
const mouth=()=>{const g=document.querySelector('#grS .gr-g');if(!g)return{x:0,y:0,r:60};const r=g.getBoundingClientRect();return{x:r.left+r.width*.504,y:r.top+r.height*.268,r:r.width*.15}};
const bub=(n,x,y,c)=>{const s=$('grS');if(!s)return;const r=s.getBoundingClientRect();for(let i=0;i<n;i++){const e=document.createElement('i');e.className='dy-b '+(c||'');const z=8+Math.random()*20;e.style.cssText='width:'+z+'px;height:'+z+'px;left:'+((x||r.left+r.width/2)-r.left+(Math.random()-.5)*110)+'px;top:'+((y||r.top+r.height*.6)-r.top+(Math.random()-.5)*70)+'px;animation-delay:'+(Math.random()*.3)+'s';s.appendChild(e);setTimeout(()=>e.remove(),1500)}};
const tray=h=>'<div class="dy-t">'+h+'</div>',it=(i,h,l,c)=>'<button class="dy-i '+(c||'')+'" data-i="'+i+'">'+h+(l?'<b>'+l+'</b>':'')+'</button>';
const bigB=(a,v,l,c)=>'<button class="btn dy-ok '+(c||'')+'" data-a="'+a+'" data-v="'+(v||'')+'">'+l+'</button>';
/* drag a thing onto a target, or just tap it; use(i,el) is called when it arrives */
function drags(o){document.querySelectorAll('#app .dy-i[data-i]').forEach(b=>{b.onpointerdown=e=>{if(b.classList.contains('off')||b._b)return;e.preventDefault();const im=b.querySelector('img,.gr-th'),r=im.getBoundingClientRect(),g=im.cloneNode(true);g.className+=' dy-gh';g.style.cssText+=';width:'+r.width+'px;height:'+r.height+'px;left:'+r.left+'px;top:'+r.top+'px';let mv=0;const sx=e.clientX,sy=e.clientY,T=()=>{const q=o.at?o.at(b.dataset.i):mouth();return q};
    try{b.setPointerCapture(e.pointerId)}catch(x){}
    b.onpointermove=q=>{const dx=q.clientX-sx,dy=q.clientY-sy;if(!mv&&Math.hypot(dx,dy)<8)return;if(!mv){mv=1;document.body.appendChild(g);b.classList.add('up')}g.style.transform='translate('+dx+'px,'+dy+'px) scale(1.12)';const p=T(),n=Math.hypot(q.clientX-p.x,q.clientY-p.y)<p.r*2.4;if(o.near)o.near(n,b.dataset.i)};
    const end=q=>{b.onpointermove=b.onpointerup=b.onpointercancel=null;b.classList.remove('up');const p=T(),fly=()=>{if(!g.isConnected)document.body.appendChild(g);b._b=1;g.style.transition='transform .34s ease-in';void g.offsetWidth;g.style.transform='translate('+(p.x-r.left-r.width/2)+'px,'+(p.y-r.top-r.height/2)+'px) scale('+(o.end||.35)+')';if(o.near)o.near(true,b.dataset.i);setTimeout(()=>{g.remove();b._b=0;if(o.use)o.use(b.dataset.i,b)},350)};
      if(q.type==='pointercancel'){g.remove();if(o.near)o.near(false);return}
      if(!mv)return fly();if(Math.hypot(q.clientX-p.x,q.clientY-p.y)<Math.max(p.r*2.6,90))return fly();g.style.transition='transform .25s';g.style.transform='none';if(o.near)o.near(false);setTimeout(()=>g.remove(),250)};
    b.onpointerup=b.onpointercancel=end}})}
/* rub something over a round area until it is done */
function rub(o){const s=$('grS'),tool=$('dyTool');if(!s||!tool)return;let dn=0,lx=0,ly=0,got=0,end=0;const pos=e=>{const r=s.getBoundingClientRect();tool.style.left=(e.clientX-r.left)+'px';tool.style.top=(e.clientY-r.top)+'px'};
  const add=(d,e)=>{if(end)return;got+=d;const p=$('dyP');if(p)p.style.width=Math.min(100,got/o.need*100)+'%';if(o.tick)o.tick(e,got/o.need);if(got>=o.need){end=1;tool.style.opacity=0;o.done()}};
  s.onpointerdown=e=>{if(e.target.closest('button'))return;dn=1;lx=e.clientX;ly=e.clientY;pos(e);tool.classList.add('on');try{s.setPointerCapture(e.pointerId)}catch(x){}const a=o.at();if(Math.hypot(lx-a.x,ly-a.y)<a.r*1.6)add(o.need/14,e)};
  s.onpointermove=e=>{if(!dn||end)return;pos(e);const a=o.at(),d=Math.hypot(e.clientX-lx,e.clientY-ly);lx=e.clientX;ly=e.clientY;if(Math.hypot(e.clientX-a.x,e.clientY-a.y)<a.r*1.6)add(Math.min(d,60),e)};
  s.onpointerup=s.onpointercancel=()=>{dn=0;tool.classList.remove('on')}}
const bar='<div class="bar dy-p"><i id="dyP" style="width:0"></i></div>';
/* the end of an activity */
function win(k,msg){const m=RM.m;if(!m||m.end)return;m.end=1;m.msg=msg;mark(k);sfx('win');render();RM.spark()}
const endCard=m=>{const g=m.k===todayAct()[0]&&giftDue();return '<div class="dy-end"><h2>'+t('أحسنت'+nm(),'Well done'+nm())+'!</h2><p>'+m.msg+'</p>'+(g?'<button class="btn dy-gb" data-a="dyGo" data-v="box">'+im('ui-gift')+t('افتحي هدية اليوم','Open today\'s gift')+'</button>':'')+'<div>'+(m.k==='pray'||m.k==='sleep'?'':'<button class="btn '+(g?'ghost':'')+'" data-a="dyGo" data-v="'+m.k+(m.v==null?'':':'+m.v)+'">'+t('مرة أخرى','Again')+'</button>')+'<button class="btn '+(m.k==='pray'?'':'ghost')+'" data-a="dyBack">'+t('غرفتي','My room')+'</button></div></div>'};
const back=()=>{const m=RM.m;if(m&&m.old){const o=st().on;Object.keys(o).forEach(k=>delete o[k]);Object.assign(o,m.old);save()}RM.close()};
act('dyBack',back);
act('dyGo',v=>{const [k,n]=v.split(':'),m=RM.m;if(m&&m.old&&k!=='pray')back();sfx('tap');RM.open(k,Object.assign({v:n},INIT[k]?INIT[k](n):{}))});
const INIT={};
/* ================= the list of activities ================= */
X.acts={view(){const T=todayAct(),n=RM.HOB[RM.today()];return head(t('نشاطي','My activities'))+'<button class="dy-td" data-a="dyGo" data-v="'+T[0]+'">'+thing(T[3])+'<span><small>'+t('نشاط اليوم','Today\'s activity')+'</small><b>'+t(T[1],T[2])+'</b><em>'+(did(T[0])?t('تم اليوم، ويمكنك اللعب ثانية','Done today, play again if you like'):giftDue()?t('بعده تفتحين قطعة جديدة للخزانة','It opens a new piece for the wardrobe'):'')+'</em></span>'+(giftDue()?im('ui-gift'):'')+'</button><div class="dy-g">'+
  ACTS.filter(x=>x!==T).map(x=>'<button data-a="dyGo" data-v="'+x[0]+'" class="'+(did(x[0])?'ok':'')+'">'+thing(x[3])+'<b>'+t(x[1],x[2])+'</b></button>').join('')+RM.HOB.map(x=>'<button data-a="dyHob" data-v="'+x[0]+'" class="'+(x===n?'td':'')+'">'+im(x[3])+'<b>'+t(x[1],x[2])+'</b></button>').join('')+'<button data-a="dyGo" data-v="album">'+dy('frame')+'<b>'+t('ألبوم الصور','Photo album')+'</b></button></div>'}};
act('dyHob',v=>RM.goHob(v));
/* ================= meals ================= */
INIT.meal=v=>{const M=MEAL[+v],n=dayNo(),f=[0,1,2].map(i=>M[2][(n+i)%M[2].length]);return{s:0,w:0,f:f.concat(M[3]),b:[0,0,0,0]}};
const YUM=[['لذيذ!','Yummy!'],['شكرا لك!','Thank you!'],['أحب هذا الطعام!','I love this!'],['لقمة أخرى من فضلك!','One more bite, please!']];
X.meal={view(m){const M=MEAL[+m.v],full=m.b.reduce((a,x)=>a+x,0);if(m.end)return head(t(M[0],M[1]))+scene(big(null,'')+say(t('شبعت، الحمد لله!','I am full, alhamdulillah!'))+'<div class="dy-tb"></div>'+endCard(m));
  const tx=[m.w?t('الآن نجفف يديها بالمنشفة.','Now dry her hands with the towel.'):t('نغسل يديها قبل الطعام: ضعي الصابون.','Wash her hands before eating: use the soap.'),t('ماذا نقول قبل أن نأكل؟','What do we say before we eat?'),full?'':t('أطعميها لقمة لقمة. نأكل باليمين.','Feed her bite by bite. We eat with the right hand.')][m.s];
  return head(t(M[0],M[1]))+scene(big()+say(tx||t('أطعميها لقمة لقمة.','Feed her bite by bite.'))+'<div class="dy-tb"></div>'+(m.s===1?bigB('dyBis','',t('بسم الله','Bismillah')):full>=6?bigB('dyHam','',t('الحمد لله','Alhamdulillah'),'sm'):''))+
   (m.s===0?tray(it('soap',dy('soap'),t('الصابون','Soap'),m.w?'off':'')+it('towel',dy('towel'),t('المنشفة','Towel'),m.w?'':'off')):tray(m.f.map((f,i)=>it(i,thing(f).replace('<img','<img style="transform:scale('+(1-m.b[i]*.17)+')"'),t(FOOD[f][0],FOOD[f][1]),(m.s===1?'off ':'')+(m.b[i]>=3?'gone':''))).join('')))},
 mount(m){if(m.end){face('joy');return}
  if(m.s===0)return drags({at:()=>{const s=$('grS').getBoundingClientRect();return{x:s.left+s.width/2,y:s.bottom-60,r:80}},end:.8,use(i){if(i==='soap'){m.w=1;sfx('swish');bub(22,0,$('grS').getBoundingClientRect().bottom-70)}else{m.s=1;sfx('ok')}setTimeout(()=>{if(RM.m===m)render()},i==='soap'?700:100)}});
  if(m.s===2){let ch=0;drags({near(n){if(ch)return;face(n?'open':'')},use(i,b){const f=m.f[i];m.b[i]++;ch=1;face('open');sfx(i==3?'flip':'tap');const g=b.querySelector('img');if(g)g.style.transform='scale('+(1-m.b[i]*.17)+')';if(m.b[i]>=3)b.classList.add('gone');
     setTimeout(()=>{face('chew');const e=document.querySelector('.gr-g.big');if(e)e.classList.add('chw');const p=mouth();bub(5,p.x,p.y+10,'cr')},130);const n=m.b.reduce((a,x)=>a+x,0);talk(m.b[i]>=3?t('ما شاء الله، فرغ الطبق!','All gone, masha Allah!'):t(YUM[n%4][0],YUM[n%4][1]));if(i==3)talk(t('نشرب على ثلاث مرات.','We drink in three sips.'));
     setTimeout(()=>{if(RM.m!==m)return;ch=0;const e=document.querySelector('.gr-g.big');if(e)e.classList.remove('chw');face(m.b[i]>=3?'joy':'');sfx('ok');if(n===6||n>=12){const s=$('grS');if(s&&!s.querySelector('.dy-ok'))s.insertAdjacentHTML('beforeend',bigB('dyHam','',t('الحمد لله','Alhamdulillah'),'sm'))}},1150)}})}}};
act('dyBis',()=>{const m=RM.m;m.s=2;sfx('ok');render();RM.spark()});
act('dyHam',()=>win('meal'+RM.m.v,t('أكلت البنت طعاما طيبا، وقالت: الحمد لله.','She ate well and said alhamdulillah.')));
/* ================= prayer ================= */
INIT.pray=v=>({s:0,old:Object.assign({},st().on)});
X.pray={view(m){const p=+m.v,S3=[[im('rt-wudu'),'الوضوء','Wudu'],[pic('p2'),'ثوب الصلاة','Prayer dress'],[im('rt-pray'),'نصلي معا','Pray together']];
  const tx=[t('حان وقت '+PN[p][0]+'. نبدأ بالوضوء.','It is time for '+PN[p][1]+'. We start with wudu.'),t('توضأنا، والآن ثوب الصلاة.','We made wudu, now the prayer dress.'),t('هيا نقف باتجاه القبلة ونصلي.','Let\'s face the qiblah and pray.')][m.s];
  return head(t(PN[p][0],PN[p][1]))+(m.end?scene('<img class="dy-ps" src="'+R+'ps-7-g.webp" alt="">'+say(t('تقبل الله صلاتك!','May Allah accept your prayer!'))+endCard(m)):scene(RM.girl('gr-girl')+say(tx))+tray(S3.map((x,i)=>'<button class="dy-i dy-st '+(i<m.s?'ok':i===m.s?'nx':'')+'" data-a="dyPr" data-v="'+i+'"><em>'+num(i+1)+'</em>'+x[0]+'<b>'+t(x[1],x[2])+'</b></button>').join('')))}};
act('dyPr',v=>{const m=RM.m,i=+v;if(i>m.s){sfx('no');talk(m.s===0?t('نتوضأ أولا.','Wudu comes first.'):t('نلبس ثوب الصلاة أولا.','The prayer dress comes first.'));return}
  const ret=(st1)=>ok=>{V={v:'games',sub:'room'};if(ok&&m.s===st1)m.s=st1+1;if(ok&&st1===2){m.s=2;win('pray'+m.v,t('صليت مع البنت '+PN[+m.v][0]+'.','You prayed '+PN[+m.v][1]+' with her.'));return}render();if(ok){sfx('ok');RM.spark()}};
  if(i===0)SALAH.start('wu',0,ret(0));else if(i===1){RM.wear('p2',true);if(m.s===1)m.s=2;sfx('ok');render();RM.spark()}else SALAH.start('pr',+m.v,ret(2))});
/* ================= teeth ================= */
INIT.teeth=()=>({s:0});
X.teeth={view(m){return head(t('ننظف أسنانها','Brush her teeth'))+scene(big(null,m.end?'joy':'teeth')+say(m.end?t('أسناني نظيفة وتلمع!','My teeth are clean and shiny!'):m.s?t('والآن المضمضة بالماء.','Now rinse with water.'):t('حركي الفرشاة على أسنانها.','Move the brush over her teeth.'))+(m.end?endCard(m):m.s?'':'<span class="dy-tool br" id="dyTool">'+dy('brush')+'</span>'))+(m.end?'':m.s?tray(it('w',dy('water'),t('الماء','Water'))):tray(bar))},
 mount(m){if(m.end)return;if(m.s)return drags({use(){sfx('swish');const p=mouth();bub(18,p.x,p.y);face('chew');setTimeout(()=>{if(RM.m===m)win('teeth'+m.v,t('ابتسامة نظيفة تفرح كل من يراها.','A clean smile makes everyone happy.'))},900)}});
  let n=0;rub({at:mouth,need:1500,tick(e){if(++n%4===0){const s=$('grS').getBoundingClientRect(),q=document.createElement('i');q.className='dy-f';q.style.cssText='left:'+(e.clientX-s.left+(Math.random()-.5)*26)+'px;top:'+(e.clientY-s.top+(Math.random()-.5)*16)+'px';$('grS').appendChild(q)}if(n%14===0)sfx('swish')},done(){sfx('ok');m.s=1;setTimeout(()=>{if(RM.m===m)render()},300)}})}};
/* ================= sleep ================= */
INIT.sleep=()=>({s:0});
X.sleep={view(m){return head(t('وقت النوم','Bedtime'))+'<div class="gr-s dy-s bed'+(m.s>1?' off':'')+'" id="grS" style="background-image:url('+R+'dy-bed.webp)"><u></u>'+say([t('نقول معا دعاء النوم.','Let\'s say the bedtime dua together.'),t('أطفئي المصباح لتنام.','Tap the lamp to turn it off.'),t('تصبحين على خير!','Good night!')][m.s])+(m.s===0?bigB('dySl','',t('باسمك اللهم أموت وأحيا','Bismika Allahumma amutu wa ahya')):m.s===1?'<button class="dy-lamp" data-a="dySl" aria-label="'+t('المصباح','The lamp')+'"></button>':'<i class="z">z</i><i class="z b">z</i><i class="z c">z</i>')+'</div>'+(m.s>1?tray(bigB('dyMor','',t('صباح جديد','A new morning'))+bigB('dyBack','',t('غرفتي','My room'),'ghost')):'')}};
act('dySl',()=>{const m=RM.m;m.s++;sfx(m.s>1?'flip':'ok');if(m.s>1)mark('sleep');render()});act('dyMor',()=>{RM.close();const b=document.querySelector('[data-a=grT][data-v="0"]');if(b)b.click()});
/* ================= combing ================= */
const hairOf=()=>{const o=Object.assign({},st().on);['h','t','p','w','f'].forEach(k=>delete o[k]);if(!o.r)o.r='5';return o};
INIT.comb=()=>({s:0,o:hairOf()});
X.comb={view(m){const l=[1,2,3,4,5,6].map(i=>'r'+i).filter(id=>RM.have(id)&&(id!=='r6'||(st().gf||0)>RM.GIFT.indexOf('r6')));return head(t('أمشط شعرها','Comb her hair'))+scene(big(m.o,m.end?'joy':'')+say(m.end?t('شعري جميل، شكرا لك!','My hair is lovely, thank you!'):m.s?t('أي تسريحة تختارين لي؟','Which style will you choose for me?'):t('مرري الفرشاة على شعرها برفق.','Brush her hair gently.'))+(m.end?endCard(m):m.s?bigB('dyCo','',t('هذه أجمل!','This one!'),'sm'):'<span class="dy-tool hb" id="dyTool">'+dy('hairbrush')+'</span>'),'','')+(m.end?'':m.s?tray(l.map(id=>'<button class="dy-i '+(m.o.r===id.slice(1)?'nx':'')+'" data-a="dyHr" data-v="'+id+'">'+pic(id)+'</button>').join('')):tray(bar))},
 mount(m){if(m.end||m.s)return;let n=0;rub({at:()=>{const r=document.querySelector('#grS .gr-g').getBoundingClientRect();return{x:r.left+r.width*.5,y:r.top+r.height*.2,r:r.width*.27}},need:2600,tick(e){if(++n%9===0)RM.spark(e.clientX,e.clientY);if(n%16===0)sfx('swish')},done(){m.s=1;sfx('ok');face('joy');setTimeout(()=>{if(RM.m===m)render()},500)}})}};
act('dyHr',v=>{RM.m.o.r=v.slice(1);sfx('tap');render()});act('dyCo',()=>{const m=RM.m;RM.wear('r'+m.o.r,true);win('comb',t('مشطت شعرها برفق وصار مرتبا.','You brushed her hair gently.'))});
/* ================= washing ================= */
const WL=['d2','b5','k2','d6','b2'];
INIT.wash=()=>({s:0,in:[],up:[]});
X.wash={view(m){const tx=[t('ضعي الملابس في الغسالة.','Put the clothes in the washer.'),t('أضيفي الصابون.','Add the soap.'),t('اضغطي على الغسالة لتعمل.','Tap the washer to start it.'),t('علقي الملابس على الحبل لتجف.','Hang the clothes up to dry.'),t('حركي المكواة على الفستان.','Move the iron over the dress.')][m.s];
  if(m.end)return head(t('نغسل الملابس','Wash the clothes'))+scene(RM.girl('gr-girl-joy')+say(t('ملابسي نظيفة ومرتبة!','My clothes are clean and tidy!'))+endCard(m));
  const L=t('نغسل الملابس','Wash the clothes');
  if(m.s<3)return head(L)+scene('<button class="dy-w'+(m.s===2?' go':'')+'" data-a="dyWs" id="dyW">'+dy('washer')+'<span>'+m.in.slice(-3).map(x=>pic(x)).join('')+'</span></button>'+say(tx),'w')+tray(m.s===0?WL.map(x=>it(x,pic(x),'',m.in.includes(x)?'gone':'')).join(''):m.s===1?it('soapbox',dy('soapbox'),t('الصابون','Soap')):bar);
  if(m.s===3)return head(L)+scene('<div class="dy-ln">'+WL.map(x=>'<span class="'+(m.up.includes(x)?'':'no')+'">'+pic(x)+'</span>').join('')+'</div>'+dy('sun','dy-sn')+say(tx),'w')+tray(WL.map(x=>it(x,pic(x),'',m.up.includes(x)?'gone':'')).join(''));
  return head(L)+scene('<div class="dy-ir" id="dyIr">'+pic('d2')+'</div>'+say(tx)+'<span class="dy-tool ir" id="dyTool">'+dy('iron')+'</span>','w')+tray(bar)},
 mount(m){if(m.end)return;const at=q=>()=>{const e=document.querySelector(q);if(!e)return{x:0,y:0,r:1};const r=e.getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height*.55,r:Math.max(60,r.width*.3)}};
  if(m.s===0)drags({at:at('#dyW'),use(x){m.in.push(x);sfx('flip');if(m.in.length>=WL.length)m.s=1;render()}});
  if(m.s===1)drags({at:at('#dyW'),end:.6,use(){m.s=2;sfx('ok');bub(12);render()}});
  if(m.s===3)drags({at:at('.dy-ln'),end:.8,use(x){m.up.push(x);sfx('ok');if(m.up.length>=WL.length)m.s=4;render()}});
  if(m.s===4){let n=0;rub({at:()=>{const r=$('dyIr').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height/2,r:r.width*.32}},need:1700,tick(e,k){$('dyIr').style.setProperty('--w',1-Math.min(1,k));if(++n%12===0){sfx('swish');bub(3,e.clientX,e.clientY-20,'st')}},done(){setTimeout(()=>{if(RM.m===m)win('wash',t('ساعدت في غسل الملابس وترتيبها.','You helped wash and iron the clothes.'))},300)}})}}};
act('dyWs',(v,b)=>{const m=RM.m;if(m.s!==2||m.on)return;m.on=1;b.classList.add('run');sfx('whoosh');const p=$('dyP');if(p){p.style.transition='width 2.6s linear';p.style.width='100%'}const k=setInterval(()=>bub(5),350);setTimeout(()=>{clearInterval(k);if(RM.m!==m)return;m.on=0;m.s=3;sfx('ok');render()},2700)});
/* ================= the weather ================= */
const SKY=[['sun','الجو مشمس وحار. ماذا ألبس؟','It is sunny and hot. What do I wear?',['d6','t1','l1']],['rain','السماء تمطر! ماذا ألبس؟','It is raining! What do I wear?',['o2','s5','g3']],['snow','الثلج ينزل والجو بارد جدا. ماذا ألبس؟','It is snowing and very cold. What do I wear?',['o1','t2','f1']],['wind','الريح قوية والجو بارد. ماذا ألبس؟','It is windy and cold. What do I wear?',['o3','f1','s6']]];
INIT.sky=()=>{const n=st().n_sky||0,w=(dayNo()+n)%4,ok=SKY[w][3],ot=[...new Set(SKY.flatMap((x,i)=>i===w?[]:x[3]))].filter(x=>!ok.includes(x)&&!(w===3&&['o1','t2'].includes(x))&&!(w===2&&['o3','s6'].includes(x))&&!ok.some(y=>y[0]===x[0]&&0)).sort(()=>Math.random()-.5).slice(0,3);return{w,o:{b:'1',k:'1',h:'4'},got:[],c:ok.concat(ot).sort(()=>Math.random()-.5)}};
X.sky={view(m){const W=SKY[m.w];return head(t('ملابس الطقس','Dress for the weather'))+scene('<div class="dy-sky '+W[0]+'">'+[...Array(W[0]==='sun'?0:14)].map((_,i)=>'<i style="left:'+(i*7.3+2)+'%;animation-delay:-'+(i*.37%2)+'s"></i>').join('')+'</div>'+dy(W[0],'dy-sn')+RM.girl(m.end?'gr-girl-joy':'gr-girl',m.o)+say(m.end?t('أنا جاهزة لهذا الجو، شكرا!','I am ready for this weather, thank you!'):t(W[1],W[2]))+(m.end?endCard(m):''),'out')+(m.end?'':tray(m.c.map(x=>it(x,pic(x),nm2(x),m.got.includes(x)?'gone':'')).join('')).replace('dy-t"','dy-t x3"'))},
 mount(m){if(m.end)return;drags({at:()=>{const r=document.querySelector('#grS .gr-g').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height*.45,r:90}},end:.9,use(x,b){if(!SKY[m.w][3].includes(x)){sfx('no');b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk');talk(t(nm2(x)+' ليوم آخر. ماذا يناسب هذا الجو؟','That is for another day. What suits this weather?'));return}
   m.got.push(x);if(x[0]==='d'){delete m.o.b;delete m.o.k}m.o[x[0]]=x.slice(1);if(m.got.length>=3){st().n_sky=(st().n_sky||0)+1;win('sky',t('اخترت الملابس المناسبة للجو.','You chose the right clothes for the weather.'))}else{sfx('ok');render();RM.spark()}}})}};
/* ================= the gift ================= */
INIT.gift=()=>({s:0});
/* what she wears to visit grandma, when she is still in pyjamas */
const outO=()=>{const o=st().on;return RM.dressed(o)?o:{d:'2',h:'4',s:'2'}};
const door=(m,x,l)=>scene('<img class="dy-dr" src="'+R+'ed-visit.webp" alt="">'+RM.girl('gr-girl-joy',outO())+'<span class="dy-hd">'+x+'</span>'+say(l)+endCard(m));
const wrapd=m=>'<span class="dy-bx w'+m.p+'"><i></i>'+dy('bow'+m.b)+'</span>';
X.gift={view(m){const L=t('هدية لجدتي','A gift for grandma');if(m.end)return head(L)+door(m,wrapd(m),t('هذه لك يا جدتي!','This is for you, grandma!'));
  const tx=[t('ماذا نهدي جدتي؟','What shall we give grandma?'),t('ضعي الهدية في العلبة.','Put the gift in the box.'),t('اختاري ورق التغليف.','Choose the wrapping paper.'),t('اختاري الشريط.','Choose the ribbon.'),t('الهدية جاهزة! هيا إلى جدتي.','The gift is ready! Let\'s go to grandma.')][m.s];
  const mid=m.s===0?'':m.s===1?dy('box','dy-bo'):m.s===2?dy('box','dy-bo'):m.s===3?'<span class="dy-bx w'+m.p+'"><i></i></span>':wrapd(m);
  return head(L)+scene('<div class="dy-mid" id="dyMid">'+mid+'</div><div class="dy-tb"></div>'+say(tx),'w')+tray(m.s===0?['shawl','perfume','frame'].map((x,i)=>it(x,dy(x),[t('شال','Shawl'),t('عطر','Perfume'),t('لوحة','Picture')][i])).join(''):m.s===1?it(m.g,dy(m.g)):m.s===2?[1,2,3].map(i=>it(i,dy('wrap'+i))).join(''):m.s===3?[1,2].map(i=>it(i,dy('bow'+i))).join(''):bigB('dyGv','',t('أعطيها لجدتي','Give it to grandma')))},
 mount(m){if(m.end||m.s>3)return;drags({at:()=>{const r=$('dyMid').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height/2,r:80}},end:.7,use(x){if(m.s===0)m.g=x;if(m.s===2)m.p=x;if(m.s===3)m.b=x;m.s++;sfx('ok');render();RM.spark()}})}};
act('dyGv',()=>win('gift',t('تهادوا تحابوا. فرحت جدتي بالهدية كثيرا.','Give gifts and you will love one another. Grandma was so happy.')));
/* ================= tea ================= */
INIT.tea=()=>({p:0,u:0,n:0,c:0});
X.tea={view(m){const L=t('شاي لجدتي','Tea for grandma');const rd=m.p>1&&m.u&&m.n&&m.c;if(m.end)return head(L)+door(m,'<span class="dy-ty">'+dy('tray')+dy('tea')+dy('tea')+'</span>',t('تفضلي الشاي يا جدتي!','Here is your tea, grandma!'));
  return head(L)+scene('<div class="dy-tb"></div><div class="dy-mid tea" id="dyMid">'+dy('tray','tr')+'<span class="g1">'+dy(m.p>0?'tea':'glass')+'</span><span class="g2">'+dy(m.p>1?'tea':'glass')+'</span>'+(m.c?dy('maamoul','mm'):'')+(m.n?dy('mint','mt'):'')+'</div>'+say(rd?t('الشاي جاهز!','The tea is ready!'):m.p<2?t('صبي الشاي في الكأسين.','Pour the tea into the two glasses.'):t('أضيفي السكر والنعناع والمعمول.','Add the sugar, the mint and the maamoul.')),'w')+tray(rd?bigB('dyTe','',t('قدميه لجدتي باليمين','Serve it with your right hand')):it('p',dy('pot'),t('الشاي','Tea'),m.p>1?'gone':'')+it('u',dy('sugar'),t('السكر','Sugar'),m.p<2?'off':m.u?'gone':'')+it('n',dy('mint'),t('النعناع','Mint'),m.p<2?'off':m.n?'gone':'')+it('c',dy('maamoul'),t('المعمول','Maamoul'),m.p<2?'off':m.c?'gone':''))},
 mount(m){if(m.end)return;drags({at:i=>{const e=document.querySelector(i==='p'?(m.p?'.g2':'.g1'):'#dyMid'),r=e.getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+(i==='p'?-10:r.height/2),r:80}},end:.8,use(i){m[i]++;sfx(i==='p'?'swish':'ok');render();RM.spark()}})}};
act('dyTe',()=>win('tea',t('قدمت الشاي لجدتك بأدب، فدعت لك.','You served grandma politely, and she made dua for you.')));
/* ================= the rabbit ================= */
INIT.rab=()=>({d:{},f:''});
const RB=[['carrot','الجزرة','Carrot','joy','يأكل الجزرة بفرح!','He loves the carrot!'],['bowl','الماء','Water','joy','شرب الماء، شكرا!','He drank his water!'],['petbrush','الفرشاة','Brush','joy','فراؤه ناعم الآن!','His fur is soft now!'],['lettuce','الخس','Lettuce','eat','قضمة خضراء لذيذة!','A tasty green bite!'],['petbed','السرير','Bed','sleep','نام الأرنب، اخفضي صوتك.','He is asleep, shh.']];
X.rab={view(m){const n=Object.keys(m.d).length;return head(t('أرنبي الصغير','My little rabbit'))+scene('<div class="dy-mid rab" id="dyMid">'+(m.f==='sleep'?dy('petbed','pb'):'')+dy('rab'+(m.f?'-'+m.f:''),'rb '+(m.f||''))+'</div>'+say(m.tx||t('أطعمي الأرنب واسقيه ومشطي فراءه.','Feed the rabbit, give him water and brush him.'))+(m.end?endCard(m):''),'w')+(m.end?'':tray(RB.map((x,i)=>it(i,dy(x[0]),t(x[1],x[2]),m.d[i]?'gone':i===4&&n<4?'off':'')).join('')))},
 mount(m){if(m.end)return;drags({at:()=>{const r=$('dyMid').getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height*.5,r:90}},end:.6,use(i){const x=RB[i];m.d[i]=1;m.f=x[3];m.tx=t(x[4],x[5]);sfx('ok');render();if(x[3]!=='sleep')RM.spark();setTimeout(()=>{if(RM.m!==m)return;if(i==4)return win('rab',t('الراحمون يرحمهم الرحمن. أحسنت إلى الأرنب.','The merciful are shown mercy by the Most Merciful.'));if(m.f===x[3]){m.f='';const r=document.querySelector('.dy-mid .rb');if(r){r.src=R+'dy-rab.webp';r.className='rb'}}},1700)}})}};
/* ================= decorating ================= */
const DC=['stars','moon','plant','shelf','lantern','crescent','teddy','cushion','house'],DP={stars:[40,24],moon:[70,90],plant:[10,78],shelf:[24,34],lantern:[30,92],crescent:[64,28],teddy:[14,92],cushion:[52,94],house:[68,74]};
INIT.deco=()=>({d:(st().dec||[]).map(x=>x.slice())});
X.deco={view(m){return head(t('أزين غرفتي','Decorate my room'))+scene(m.d.map((d,i)=>'<span class="dy-d'+(m.end?'':' mv')+'" data-d="'+i+'" style="left:'+d[1]+'%;top:'+d[2]+'%">'+dy(d[0])+'</span>').join('')+(m.end?RM.girl('gr-girl-joy'):'')+say(m.end?t('ما أجمل غرفتنا!','Our room is so lovely!'):t('اختاري الزينة واسحبيها إلى مكانها.','Pick a decoration and drag it into place.'))+(m.end?endCard(m):''))+(m.end?'':tray('<div class="dy-dc">'+DC.map(x=>'<button data-a="dyDc" data-v="'+x+'" class="'+(m.d.some(d=>d[0]===x)?'nx':'')+'">'+dy(x)+'</button>').join('')+'<button class="btn" data-a="dyDe" '+(m.d.length?'':'disabled')+'>'+t('تم','Done')+'</button></div>'))},
 mount(m){if(m.end)return;document.querySelectorAll('.dy-d.mv').forEach(e=>{e.onpointerdown=p=>{p.preventDefault();try{e.setPointerCapture(p.pointerId)}catch(x){}const s=$('grS').getBoundingClientRect();e.classList.add('up');e.onpointermove=q=>{const d=m.d[+e.dataset.d];d[1]=Math.round(Math.max(6,Math.min(94,(q.clientX-s.left)/s.width*100)));d[2]=Math.round(Math.max(20,Math.min(95,(q.clientY-s.top)/s.height*100)));e.style.left=d[1]+'%';e.style.top=d[2]+'%'};e.onpointerup=e.onpointercancel=()=>{e.onpointermove=null;e.classList.remove('up');sfx('tap')}}})}};
act('dyDc',v=>{const m=RM.m,i=m.d.findIndex(d=>d[0]===v);if(i>=0)m.d.splice(i,1);else m.d.push([v,DP[v][0],DP[v][1]]);sfx('tap');render()});
act('dyDe',()=>{const m=RM.m;st().dec=m.d;win('deco',t('زينت الغرفة، وستبقى الزينة فيها.','The decorations will stay in the room.'))});
/* ================= the album ================= */
act('dyCam',()=>{const s=st(),o=Object.assign({},s.on);s.alb=(s.alb||[]).filter(x=>JSON.stringify(x.o)!==JSON.stringify(o)).concat({o,t:RM.tm}).slice(-12);save();sfx('flip');const g=$('grS');if(g){g.insertAdjacentHTML('beforeend','<i class="dy-fl"></i>');setTimeout(()=>{const f=g.querySelector('.dy-fl');if(f)f.remove()},600)}const y=$('grY');if(y)y.textContent=t('صورة جميلة! تجدينها في الألبوم داخل نشاطي.','Lovely photo! It is in the album under Play.')});
X.album={view(){const a=(st().alb||[]).slice().reverse();return head(t('ألبوم الصور','Photo album'))+(a.length?'<div class="dy-al">'+a.map((x,i)=>'<button data-a="dyAl" data-v="'+i+'" style="background-image:url('+R+'gr-room-'+['am','pm','pm','pm','nt'][x.t]+'.webp)">'+RM.girl('gr-girl',x.o).replace('id="grG"','')+'</button>').join('')+'</div><p class="dy-n">'+t('اضغطي على صورة لتلبس البنت مثلها.','Tap a photo to wear that outfit again.')+'</p>':'<div class="dy-no">'+dy('frame')+'<p>'+t('الألبوم فارغ. ألبسي البنت ثم اضغطي على الكاميرا في غرفتها.','The album is empty. Dress her, then tap the camera in her room.')+'</p></div>')}};
act('dyAl',v=>{const x=(st().alb||[]).slice().reverse()[+v],o=st().on;Object.keys(o).forEach(k=>delete o[k]);Object.assign(o,x.o);save();sfx('ok');RM.close();RM.spark()});
/* ================= the day's new piece ================= */
INIT.box=()=>({s:0,id:RM.GIFT[st().gf||0]});
X.box={view(m){return head(t('هدية اليوم','Today\'s gift'))+scene(m.s?'<div class="dy-new"><i></i>'+pic(m.id)+'</div>'+say(t('قطعة جديدة: '+nm2(m.id)+'!','A new piece: '+nm2(m.id)+'!')):'<button class="dy-op" data-a="dyOp">'+im('ui-gift')+'</button>'+say(t('اضغطي على الهدية لتفتحيها.','Tap the gift to open it.')),'w')+(m.s?tray(bigB('dyWr','',t('البسيها الآن','Wear it now'))+bigB('dyBack','',t('غرفتي','My room'),'ghost')):'')}};
act('dyOp',()=>{const m=RM.m,s=st();if(m.s)return;if(!giftDue())return back();m.s=1;{s.gf=(s.gf||0)+1;s.gd=day();save()}sfx('win');try{boom()}catch(e){}render();RM.spark()});
act('dyWr',()=>{RM.wear(RM.m.id,true);sfx('ok');RM.close();RM.joy();RM.spark()});
window.DAY={side,decor,did,todayAct,hint};
if($('splash').hidden)render();
})();
