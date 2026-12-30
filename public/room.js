/* Rabee: "My room", the girls' game. The girl wakes up in pyjamas and is dressed for each time of the day;
   five hobbies change with the day of the week, and the clothes go back into the wardrobe at night.
   Pictures: img/r/gr-*.webp, all garments on the same 800x1200 canvas, so they only need stacking. */
(function(){
'use strict';
const {act}=window.RB,{HAVE}=window.RB2,R='img/r/',A=()=>$('app');
/* id, Arabic, English, emoji while the picture is not there */
const G=[['d','👗',['فستان مرجاني','Coral dress'],['فستان سماوي','Sky dress'],['فستان نعناعي','Mint dress'],['فستان العيد','Eid dress'],['فستان بنفسجي','Lavender dress'],['فستان أصفر','Yellow dress'],['ثوب مطرز','Embroidered thobe'],['فستان رمضان','Ramadan dress'],['فستان وردي للعيد','Pink Eid dress'],['فستان شتوي','Winter dress']],
['b','👚',['بلوزة بيضاء','White blouse'],['بلوزة مخططة','Striped blouse'],['بلوزة القلب','Heart blouse'],['كنزة صوف','Woolly jumper'],['كنزة النجمة','Star sweatshirt'],['بلوزة خضراء مزهرة','Green flowered blouse'],['بلوزة الورد','Rose blouse'],['بلوزة الأقحوان','Daisy blouse'],['كنزة الفراشة','Butterfly jumper'],['بلوزة الساتان','Satin blouse']],
['k','🩱',['تنورة كحلية','Navy skirt'],['تنورة وردية','Pink skirt'],['تنورة جينز','Denim skirt'],['تنورة مزهرة','Flowered skirt'],['تنورة خمرية','Burgundy skirt'],['تنورة خضراء','Green skirt'],['تنورة الورد','Rose skirt'],['تنورة الأقحوان','Daisy skirt'],['تنورة الفراشات','Butterfly skirt'],['تنورة الهلال','Crescent skirt']],
['h','🧕',['حجاب أبيض','White hijab'],['حجاب منقط','Dotted hijab'],['حجاب فيروزي','Turquoise hijab'],['حجاب ليلكي','Lilac hijab'],['حجاب ذهبي الحافة','Gold edge hijab'],['حجاب كحلي','Navy hijab'],['حجاب مرجاني','Coral hijab'],['حجاب زيتي','Green hijab'],['حجاب خمري','Burgundy hijab']],
['r','🎀',['ذيل حصان','Ponytail'],['ضفيرتان','Two braids'],['كعكتان','Two buns'],['شعر قصير وطوق','Bob and hairband'],['شعر مجعد','Curls'],['شعر طويل وفراشة','Long hair and butterfly']],
['n','📿',['عقد لؤلؤ','Pearl necklace'],['عقد الهلال','Crescent necklace'],['عقد الزهرة','Flower necklace']],['c','⭕',['سوار ذهبي','Gold bracelet'],['سوار خرز','Bead bracelet'],['سوار شريط','Ribbon bracelet']],['e','✨',['أقراط نجوم','Star earrings'],['أقراط لؤلؤ','Pearl earrings'],['أقراط زهور','Flower earrings']],
['s','👟',['حذاء رياضي','Trainers'],['حذاء وردي','Pink shoes'],['حذاء المدرسة','School shoes'],['صندل ذهبي','Gold sandals'],['حذاء المطر','Rain boots'],['حذاء شتوي','Winter boots']],['g','🎒',['حقيبة المدرسة','School bag'],['حقيبة صغيرة','Small bag'],['مظلة','Umbrella']],
['u','🏫',['زي المدرسة','School uniform'],['ملابس الرياضة','Sports clothes']],['p','🕌',['ثوب الصلاة الوردي','Pink prayer dress'],['ثوب الصلاة البنفسجي','Purple prayer dress']],['w','🏊',['ثوب السباحة','Swimsuit']],['a','🍳',['مريول المطبخ','Apron']],
['o','🧥',['معطف وردي','Pink coat'],['معطف المطر','Raincoat'],['سترة مطرزة','Flowered cardigan']],['f','🧣',['وشاح الشتاء','Winter scarf']],['t','👒',['قبعة الشمس','Sun hat'],['قبعة الصوف','Woolly hat'],['طوق الزهور','Flower crown']],['l','👓',['نظارة وردية','Pink glasses'],['نظارة القلوب','Heart sunglasses']],
['y','🌙',['بيجاما الغيوم','Cloud pyjamas'],['بيجاما الأرانب','Bunny pyjamas'],['قميص نوم القلوب','Heart nightgown'],['بيجاما النجوم','Star pyjamas']]];
const OF=k=>G.find(x=>x[0]===k),nm2=id=>{const x=OF(id[0])[+id.slice(1)+1];return t(x[0],x[1])};
const TAB=[['q','أطقم','Sets',['q']],['d','فساتين','Dresses',['d','u','p','w']],['b','بلايز','Tops',['b','a']],['k','تنانير','Skirts',['k']],['h','الرأس','Head',['h','r']],['j','زينة','Jewellery',['n','c','e','l']],['s','أحذية','Shoes',['s','g']],['o','معاطف','Coats',['o','f','t']]],TBN=[['y','بيجاما','Pyjamas',['y']],TAB[4],TAB[6]];
/* pieces that open one by one, each after a day's activity */
const GIFT=['d9','t3','o3','l2','s6','r6','d8','k6','f1','g3','h9','y3','d7','b6','t1'],open1=id=>{const i=GIFT.indexOf(id);return i<0||i<(st().gf||0)||(st().gx||[]).includes(id)};
/* what goes with what: a top brings its own skirt, and the ready sets are matched from head to foot */
const WITH={1:'4',2:'2',3:'1',4:'9',5:'3',6:'6',7:'7',8:'8',9:'9',10:'10'},WTOP={1:'3',2:'2',3:'5',4:'1',5:'7',6:'6',7:'7',8:'8',9:'9',10:'10'},TUCK={7:1,8:1,10:1};
const SETS=[[{b:'7',k:'7',h:'7',s:'2'},'طقم الورد','Rose set'],[{b:'8',k:'8',h:'1',s:'1',g:'2'},'طقم الأقحوان','Daisy set'],[{b:'9',k:'9',h:'4',s:'2'},'طقم الفراشات','Butterfly set'],[{b:'10',k:'10',h:'5',s:'4'},'طقم الهلال','Crescent set'],[{b:'2',k:'2',h:'2',s:'2'},'طقم الفراولة','Strawberry set'],[{b:'1',k:'4',h:'7',s:'1'},'طقم الربيع','Spring set'],[{b:'5',k:'3',h:'6',s:'1'},'طقم النجمة','Star set'],[{b:'6',k:'6',h:'8',s:'3'},'طقم الحديقة','Garden set'],[{b:'3',k:'1',h:'3',s:'3'},'طقم القلب','Heart set'],[{b:'4',k:'9',h:'4',s:'6'},'طقم الشتاء','Winter set']];
const setOn=x=>Object.keys(x[0]).every(k=>st().on[k]===x[0][k]),setOpen=x=>Object.keys(x[0]).every(k=>open1(k+x[0][k])&&have(k+x[0][k]));
const Z='k b d u y w p a n o c r h f t e l g'.split(' '),Z2='b k d u y w p a n o c r h f t e l g'.split(' '),FULL='duwpy'; /* shoes go under the girl: her trousers, and any skirt, come over them */
const BB=window.ROOM_BB||{}; /* where each garment lies on the canvas: x, y, width, height in parts of a hundred */
const boy=()=>avOf(S).g!=='girl'&&!!window.BOY; /* the boys have a day of their own in the same rooms, kept apart: S.broom */
const st=()=>boy()?S.broom||(S.broom={on:{},stars:{},garden:[]}):S.room||(S.room={on:{},stars:{},garden:[]});
const can=ks=>ks[0]==='q'||[...ks].some(k=>OF(k).slice(2).some((_,i)=>have(k+(i+1))))||!HAVE.has('gr-girl'),nd=(o,ks)=>!can(ks)||[...ks].some(k=>o[k]);
const im=(k,e)=>HAVE.has(k)||/^(hb|pr|tm)-/.test(k)?'<img src="'+R+k+'.webp" alt="" draggable="false">':'<span class="pc-e">'+(e||'')+'</span>';
const ho=(k,e)=>im('ho-'+k,e);
let WR=0,TM=0,TB='q',TP=0,MG=null,JOY=0,NM='';const TBI={d:'d1',b:'b2',k:'k4',h:'h3',r:'r2',j:'n1',s:'s3',o:'o1',y:'y1'};
const GV='.webp?v=4';/* raise when a garment is redrawn, so phones drop the old one */const file=id=>'gr-'+id,have=id=>HAVE.has(file(id));
const TMS=[/* the wardrobe of each time of the day: what suits it */['am','الصباح','Morning','pr-0','صباح الخير! البسي للمدرسة: زي أو بلوزة وتنورة، وحذاء وحقيبة.','Good morning! Dress for school: a uniform or a top and skirt, shoes and a bag.',o=>dressed(o)&&nd(o,'hr')&&nd(o,'s')&&nd(o,'g')],
['pm','الظهر','Noon','rt-pray','رجعت من المدرسة. البسي ثيابا مريحة للبيت.','Back from school. Wear something comfortable at home.',o=>(o.d||(o.b&&o.k))&&!o.g],
['pm','العصر','Afternoon','rt-sew','وقت اللعب! افتحي نشاطي واختاري ماذا نفعل معا.','Play time! Open my activities and pick what we do together.',null],
['pm','المغرب','Evening','ed-visit','سنزور جدتي. البسي أجمل ثيابك واختاري زينة.','We are visiting grandma. Wear your best and choose jewellery.',o=>(o.d||(o.b&&o.k))&&nd(o,'hr')&&nd(o,'s')&&nd(o,'nce')],
['nt','الليل','Night','tm-night','اقترب وقت النوم. اختاري لي بيجاما.','Bedtime is near. Choose my pyjamas.',o=>!!o.y]];
const HOB=[['sew','الخياطة','Sewing','rt-sew'],['read','القراءة','Reading','hb-story'],['cook','الطبخ','Cooking','rt-cook'],['plant','الزراعة','Planting','rt-garden'],['swim','السباحة','Swimming','rt-swim']];
const today=()=>[0,1,2,3,4,2,3][new Date().getDay()];
const dressed=o=>!!(o.d||o.u||(o.b&&o.k));
const pic=(id,c)=>{if(!have(id))return '<span class="pc-e">'+(OF(id[0])||['','👗'])[1]+'</span>';const b=BB[id]||[0,0,100,100],w=id==='g1'?b[2]*.62:b[2],h=b[3]*1.5,s=Math.max(w,h);/* square window around the garment */
  return '<span class="gr-th"><img src="'+R+file(id)+GV+'" alt="" draggable="false" style="aspect-ratio:2/3;width:'+(9200/s)+'%;left:'+(50-(b[0]+w/2)*92/s)+'%;top:'+(50-(b[1]*1.5+h/2)*92/s)+'%"></span>'};
const lay=(id,k)=>'<img class="gl" data-k="'+(k||id[0])+'" src="'+R+file(id)+GV+'" alt="" draggable="false">';
/* what she wears when nothing is chosen: pyjama top b0, trousers k0, slippers s0, and a lined headscarf */
const layers=outfit=>{
  // Display layers only. Keep the chosen hairstyle, wardrobe and task checks intact.
  const o={...outfit};
  if(!boy()){
    if(TM>0&&TM<4&&![...'kbduwpy'].some(k=>o[k])){o.d='2';o.s=o.s||'2'}
    delete o.r;
    if(!o.p&&!o.w&&!o.h)o.h='2'
  }
  const any=k=>[...k].some(x=>o[x]),w=[];if(!any('kduwpy'))w.push('k0');if(!any('bduwpy'))w.push('b0');if(!any('hpw'))w.push('r0');
  const tr=w.includes('k0')?'k0':o.u==='2'?'u2':o.y&&o.y!=='3'?'y'+o.y:'',bt=o.s==='5'||o.s==='6',bo=bt&&tr?lay('s'+o.s,'s'):'',cut=x=>x.replace('class="gl"','class="gl cut"'); /* boots go over trousers and under skirts */
  return {under:bo?'':lay(o.s?'s'+o.s:'s0','s'),over:w.filter(x=>x!=='b0').map(x=>x==='k0'&&bo?cut(lay(x))+bo:lay(x)).join('')+(TUCK[o.b]&&o.k?Z2:Z).map(k=>{const id=k+o[k];return(o[k]&&have(id)?(bo&&id===tr?cut(lay(id))+bo:lay(id)):'')+(k==='b'&&w.includes('b0')?lay('b0'):'')}).join('')}};
const mini=o=>'<span class="gr-g mn-d">'+dress(o)+'</span>',setB=i=>{const x=SETS[i],on=setOn(x);return '<button class="gr-i '+(on?'on':'')+'" data-a="grQ" data-v="'+i+'" aria-label="'+t(x[1],x[2])+'" aria-pressed="'+on+'">'+mini(x[0])+'<b>'+t(x[1],x[2])+'</b></button>'};
const dress=(o,base)=>{const l=layers(o);return l.under+'<img class="'+(o.g==='3'?'nohand':'')+'" src="'+R+(base&&HAVE.has(base)?base:'gr-girl')+GV+'" alt="'+t('البنت','The girl')+'"><i class="scarfLining"></i>'+l.over};
const girl=(base,o,c)=>boy()?BOY.girl(base,o,(JOY&&!base?'joy ':'')+(c||'')):'<div class="gr-g'+(JOY&&!base?' joy':'')+(c?' '+c:'')+'" id="grG">'+dress(o||st().on,base||(JOY?'gr-girl-joy':''))+'</div>';
function wear(id,on){const o=st().on,k=id[0],n=id.slice(1),is=o[k]===n;if(is&&!on){delete o[k];if(k==='k'&&TUCK[o.b])delete o.b;save();return false}
  o[k]=n;if(FULL.includes(k)){[...FULL,'b','k'].forEach(x=>{if(x!==k)delete o[x]});delete o.a;if('pwy'.includes(k))['o','f','t','l'].forEach(x=>delete o[x]);if(k==='p'||k==='w'){delete o.h;delete o.r;delete o.e;delete o.n;if(k==='w'){delete o.s;delete o.g;delete o.c}}}
  if('bk'.includes(k)){[...FULL].forEach(x=>delete o[x]);const mt=k==='b'?WITH[n]:o.b?0:WTOP[n];if(mt){const q=k==='b'?'k':'b';o[q]=open1(q+mt)&&have(q+mt)?mt:'1'}}if(k==='h'){delete o.r;delete o.e}if(k==='r')delete o.h;if(k==='e'&&!o.r){delete o.h;o.r='1'}if('hrneoftl'.includes(k)&&(o.p||o.w)){delete o.p;delete o.w}if('of'.includes(k)&&o.y)delete o.y;if(k==='o')delete o.a;if(k==='a')delete o.o;
  save();return true}
const done=()=>{if(boy())return false;const f=TMS[TM][6];return f&&f(st().on)};
function page(){const T=TMS[TM],o=st().on,h=HOB[today()],ok=done();
  /* everything on one phone screen: the times of the day, the girl, the drawers and the clothes */
  const tm='<div class="dy-h"><button class="gr-x" data-a="grWx" aria-label="'+t('رجوع','Back')+'"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button><b>'+t('ملابسي','My clothes')+'</b><i></i></div>';
  const go=ok?['grWx','',t('أنا جاهزة','I am ready')]:0,D=window.DAY;
  const sc='<div class="gr-s '+T[0]+'" style="'+(HAVE.has('gr-room-'+T[0])?'background-image:url('+R+'gr-room-'+T[0]+'.webp)':'')+'" id="grS">'+(D?D.decor():'')+girl('',null,'tap')+'<div class="gr-say" id="grY">'+(ok?t('ما شاء الله، أنت جاهزة!','Masha Allah, you are ready!'):t(T[4],T[5]))+'</div>'+
   (D?'<button class="dy-cam" data-a="dyCam" aria-label="'+t('صورة للألبوم','A photo for the album')+'"><svg viewBox="0 0 24 24"><path d="M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13" r="3.6"/></svg></button>':'')+(go?'<button class="gr-go" data-a="'+go[0]+'" data-v="'+go[1]+'">'+go[2]+'</button>':'')+(NM?'<div class="gr-nm">'+NM+'</div>':'')+'</div>';
  const tabs=(TM===4&&can(['y'])?TBN:TAB).filter(x=>can(x[3]));if(!tabs.some(x=>x[0]===TB))TB=tabs[0][0];
  const tb=tabs.find(x=>x[0]===TB),qs=TB==='q'?SETS.map((x,i)=>i).filter(i=>setOpen(SETS[i])):0,all=qs?qs.map(i=>'q'+i):tb[3].flatMap(k=>OF(k).slice(2).map((_,i)=>k+(i+1))).filter(id=>id[0]==='q'||((have(id)||!HAVE.has('gr-girl'))&&open1(id))),pg=all.length>10,np=Math.ceil(all.length/9);if(TP>=np)TP=0;const ids=pg?all.slice(TP*9,TP*9+9):all;NM='';
  return tm+sc+'<div class="gr-w"><div class="gr-tb n'+tabs.length+'">'+tabs.map(x=>'<button class="'+(TB===x[0]?'on':'')+'" data-a="grB" data-v="'+x[0]+'">'+(x[0]==='q'?mini(SETS[0][0]):pic(TBI[x[0]]))+'<b>'+t(x[1],x[2])+'</b></button>').join('')+'</div><div class="gr-it'+(qs?' two sets':pg?' two':ids.length===6?' six':ids.length>5?' two':'')+'">'+ids.map(id=>id[0]==='q'?setB(+id.slice(1)):'<button class="gr-i '+(o[id[0]]===id.slice(1)?'on':'')+'" data-a="grW" data-v="'+id+'" aria-label="'+nm2(id)+'" aria-pressed="'+(o[id[0]]===id.slice(1))+'">'+pic(id)+'<b>'+nm2(id)+'</b></button>').join('')+(pg?'<button class="gr-more" data-a="grM" aria-label="'+t('المزيد','More')+'"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg><small>'+num(TP+1)+'/'+num(np)+'</small></button>':'')+'</div></div>'}
const spark=(x,y)=>{const s=$('grS')||document.querySelector('.mg');if(!s)return;const r=s.getBoundingClientRect();for(let i=0;i<9;i++){const e=document.createElement('i');e.className='gr-sp';e.textContent=['✨','⭐','💛'][i%3];e.style.cssText='left:'+(x==null?50:(x-r.left)/r.width*100)+'%;top:'+(y==null?45:(y-r.top)/r.height*100)+'%;--x:'+(Math.cos(i*.7)*(50+i*7)).toFixed(0)+'px;--y:'+(Math.sin(i*.7)*(50+i*7)).toFixed(0)+'px';s.appendChild(e);setTimeout(()=>e.remove(),900)}};
let was=false;
function put(id,on){const w=wear(id,on);NM=w?nm2(id)+(id[0]==='n'&&(st().on.h||st().on.p||st().on.w)?' '+t('تحت الحجاب','under the hijab'):''):'';sfx(w?'ok':'tap');const ok=done();JOY=ok&&!was?1:0;render();if(w)spark();
  if(ok&&!was){sfx('win');star(TM);setTimeout(()=>{JOY=0;const g=$('grG');if(g&&V.sub==='room'&&!MG)g.outerHTML=girl('',null,'tap')},1800)}was=ok}
act('grQ',v=>{if(Date.now()-sup<250)return;const x=SETS[+v],o=st().on,on=setOn(x);sfx(on?'tap':'ok');Object.keys(o).forEach(k=>{if(!'nc'.includes(k))delete o[k]});if(!on)Object.assign(o,x[0]);save();NM=on?'':t(x[1],x[2]);const ok=done();JOY=!on?1:0;render();if(!on){spark();setTimeout(()=>{JOY=0;const g=$('grG');if(g&&V.sub==='room'&&!MG)g.outerHTML=girl('',null,'tap')},1500)}if(ok&&!was){sfx('win');star(TM)}was=ok});
const star=i=>{const s=st().stars,k=day()+i;if(!s[k]){Object.keys(s).forEach(x=>{if(!x.startsWith(day()))delete s[x]});s[k]=1;save()}};
act('grWr',()=>{WR=1;MG=null;TB='q';TP=0;was=done();sfx('tap');render();scrollTo(0,0)});act('grWx',()=>{WR=0;const K=window.DAY&&DAY.K;if(done()&&K)K.mark('gwear'+TM);sfx('tap');render();scrollTo(0,0)});
act('grT',v=>{TM=+v;WR=0;MG=null;TP=0;was=done();if(TM===0&&!Object.keys(st().on).length)was=false;sfx('tap');render();scrollTo(0,0)});
act('grM',()=>{TP++;sfx('tap');render()});act('grB',v=>{TB=v;TP=0;const y=scrollY;render();scrollTo(0,y)});
let sup=0;act('grW',v=>{if(Date.now()-sup<250)return;put(v)});
act('grOut',()=>{MG=null;WR=0;V={v:'games'};render();scrollTo(0,0)});
/* drag a garment from the wardrobe to the girl */
let DG=null;
document.addEventListener('pointerdown',e=>{const b=e.target.closest&&e.target.closest('.gr-i');if(b)DG={b,x:e.clientX,y:e.clientY,id:b.dataset.v,q:b.dataset.a==='grQ'}});
document.addEventListener('pointermove',e=>{if(!DG)return;if(!DG.g){if(DG.y-e.clientY<14||Math.abs(e.clientX-DG.x)>Math.abs(e.clientY-DG.y)*1.4)return;DG.g=DG.b.querySelector('.gr-th,.pc-e,.mn-d').cloneNode(true);DG.g.classList.add('gr-gh');document.body.appendChild(DG.g)}DG.g.style.left=e.clientX+'px';DG.g.style.top=e.clientY+'px'});
const dgEnd=e=>{if(!DG)return;const d=DG;DG=null;if(!d.g)return;d.g.remove();sup=Date.now();const s=$('grS');if(!s||e.type!=='pointerup')return;const r=s.getBoundingClientRect();if(e.clientX>r.left&&e.clientX<r.right&&e.clientY>r.top&&e.clientY<r.bottom){if(d.q){sup=0;if(!setOn(SETS[+d.id]))d.b.click();sup=Date.now()}else put(d.id,true)}};
['pointerup','pointercancel'].forEach(n=>document.addEventListener(n,dgEnd));

/* ================= putting the clothes away ================= */
/* ================= hobbies ================= */
const goHob=v=>{const o=st().on,old=Object.assign({},o);TP=0;if(boy()){}else if(v==='swim'){Object.keys(o).forEach(k=>delete o[k]);o.w='1'}else if(v==='cook'){if(!dressed(o)||o.p)Object.assign(o,{d:'2',s:'2'},o.h||o.r?{}:{h:'2'});['o','p','y','w','g','t','f'].forEach(k=>delete o[k]);o.a='1'}
  if(X[v]){const n=st()['n_'+v]||0;MG=Object.assign({k:v,n,s:0,old},X[v].init?X[v].init(n):{});render();scrollTo(0,0)}else hob(v)};act('grH',goHob);
const hob=v=>{const n=(st()['n_'+v]||0);MG={k:v,n,s:0,x:0};if(v==='read')MG.st=(n*3+2)%20;if(v==='read'){const a=[0,1,2];do a.sort(()=>Math.random()-.5);while(a.join()==='0,1,2');MG.a=a;MG.p=[]}render();scrollTo(0,0);if(v==='sew')sew()};
const fin=(b)=>{const m=MG;if(!m||m.end)return;m.end=1;m.msg=b;const k='n_'+m.k;st()[k]=(st()[k]||0)+1;save();star(2);sfx('win');render();spark()};
act('mgAgain',()=>hob(MG.k));act('mgBack',()=>{MG=null;render();scrollTo(0,0)});
const PT=[[[50,86],[20,58],[12,36],[24,20],[40,22],[50,34],[60,22],[76,20],[88,36],[80,58]],[[50,12],[61,38],[89,40],[67,58],[75,86],[50,70],[25,86],[33,58],[11,40],[39,38]],[[50,14],[68,22],[86,40],[78,62],[62,84],[38,84],[22,62],[14,40],[32,22]]],PC=['#FF7EB6','#FFB74D','#7E8BFF'];
function sew(){const m=MG,sv=$('sewS');if(!sv)return;const P=PT[m.n%3];let dn=false;const at=e=>{const r=sv.getBoundingClientRect();return[(e.clientX-r.left)/r.width*100,(e.clientY-r.top)/r.height*100]};
  const mv=e=>{if(!dn||m!==MG||m.end)return;const p=at(e),nd=$('sewN');nd.setAttribute('x',p[0]-1);nd.setAttribute('y',p[1]-(HAVE.has('ho-needle')?17:4));const q=P[m.s%P.length];if(Math.hypot(p[0]-q[0],p[1]-q[1])<8){m.s++;sfx('tap');const ln=P.slice(0,Math.min(m.s,P.length)).concat(m.s>P.length?[P[0]]:[]);$('sewL').setAttribute('points',ln.map(x=>x.join()).join(' '));[...sv.querySelectorAll('.hl')].forEach((c,i)=>{c.classList.toggle('ok',i<m.s);c.classList.toggle('nx',i===m.s%P.length)});if(m.s>P.length)fin(t('خطت وسادة جميلة!','You sewed a lovely cushion!'))}};
  sv.onpointerdown=e=>{dn=true;try{sv.setPointerCapture(e.pointerId)}catch(x){}mv(e)};sv.onpointermove=mv;sv.onpointerup=sv.onpointercancel=()=>{dn=false}}
act('rdP',v=>{const m=MG,n=m.p.length;if(m.a[+v]!==n){sfx('no');const b=document.querySelector('[data-a=rdP][data-v="'+v+'"]');if(b){b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk')}return}m.p.push(+v);sfx('ok');if(m.p.length===3)fin(t('رتبت القصة كما حدثت.','You put the story in order.'));else render()});
act('rdO',()=>{const i=MG.st;MG=null;V={v:'home',sub:'story',si:i,pg:0};render();scrollTo(0,0)});
const X={};function game(){const m=MG;if(X[m.k])return X[m.k].view(m);const hd=ti=>'<div class="dy-h"><button class="gr-x" data-a="mgBack" aria-label="'+t('رجوع','Back')+'"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button><b>'+ti+'</b><i></i></div>',H=HOB.find(x=>x[0]===m.k),
  end=x=>'<div class="card gr-end"><h2>'+t('أحسنت'+nm(),'Well done'+nm())+'!</h2><p>'+(m.msg||'')+'</p>'+(x||'')+'<div class="row" style="justify-content:center"><button class="btn" data-a="mgAgain">'+t('مرة أخرى','Again')+'</button><button class="btn ghost" data-a="mgBack">'+t('غرفتي','My room')+'</button></div></div>';
  if(m.k==='sew'){const P=PT[m.n%3],c=PC[m.n%3];return hd(t(H[1],H[2]))+(m.end?'<div class="card mg">'+(m.n%3===0&&HAVE.has('ho-cushion')?'<span class="sew-c">'+ho('cushion')+'</span></div>':'<svg class="sew-d" viewBox="0 0 100 100"><polygon points="'+P.map(x=>x.join()).join(' ')+'" fill="'+c+'" stroke="#fff" stroke-width="2.5" stroke-dasharray="4 3" stroke-linejoin="round"/></svg></div>')+end():'<div class="card mg"><p class="mg-q">'+t('اسحبي الإبرة من ثقب إلى الذي بعده.','Drag the needle from one hole to the next.')+'</p><svg id="sewS" class="sew" viewBox="0 0 100 100"><polygon points="'+P.map(x=>x.join()).join(' ')+'" fill="'+c+'" opacity=".45"/><polyline id="sewL" points="" fill="none" stroke="'+c+'" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'+P.map((x,i)=>'<circle class="hl'+(i===0?' nx':'')+'" cx="'+x[0]+'" cy="'+x[1]+'" r="3.4"/>').join('')+''+(HAVE.has('ho-needle')?'<image id="sewN" href="'+R+'ho-needle.webp" width="18" height="18" x="'+(P[0][0]-1)+'" y="'+(P[0][1]-17)+'"/>':'<text id="sewN" x="'+(P[0][0]-1)+'" y="'+(P[0][1]-4)+'" font-size="12">🪡</text>')+'</svg></div>')}
  if(m.k==='read')return hd(t(H[1],H[2]))+'<div class="card mg k-read"><p class="mg-q">'+t('رتبي صور القصة: ماذا حدث أولا؟','Put the story pictures in order: what came first?')+'<br><b>'+STX(m.st)[1]+'</b></p><div class="rd-g">'+m.a.map((k,i)=>{const n=m.p.indexOf(i);return '<button class="'+(n>=0?'ok':'')+'" data-a="rdP" data-v="'+i+'" '+(n>=0?'disabled':'')+'><img src="img/s'+m.st+'_'+k+'.webp" alt="">'+(n>=0?'<i>'+num(n+1)+'</i>':'')+'</button>'}).join('')+'</div></div>'+(m.end?end('<button class="btn" data-a="rdO">'+t('أقرأ القصة كلها','Read the whole story')+'</button>'):'');
  return ''}
const _vg=vGames;vGames=function(){return V.sub==='room'?(unlocked()?(MG?game():WR&&!boy()?page():BOY.page()):_vg()):_vg()};
const _tip=tip;tip=function(){return V.v==='games'&&V.sub==='room'?null:_tip()};
const tile=()=>boy()?BOY.tile():'<button class="gr-tile" data-a="grGo"><span class="gr-pv">'+(HAVE.has('gr-girl')?'<span class="gr-g mini">'+dress({s:'2',d:'2',h:'2'})+'</span>':'<img src="'+R+'ch-g2.webp" alt="">')+'</span><span class="g"><b>'+t('غرفتي','My room')+'</b><small>'+t('أستيقظ وأصلي وأغتسل وألبس، ثم المدرسة واللعب','I wake up, pray, wash and dress, then school and play')+'</small></span></button>';
act('grGo',()=>{if(!unlocked()){lockMsg();return}if(!st().on)st().on={};const h=new Date().getHours();MG=null;WR=0;TM=h<4?4:h<11?0:h<15?1:h<17?2:h<20?3:4;TB='q';was=done();V={v:'games',sub:'room'};render();scrollTo(0,0)});
const _r=render;render=function(){_r();const a=A();if(!a)return;if(V.v==='games'&&V.sub==='room'){$('nav').hidden=true;a.classList.add('in-room');document.body.classList.add('gr-one');if(MG&&X[MG.k]){const f=X[MG.k].mount;if(f)f(MG)}else if(MG&&!MG.end){if(MG.k==='sew')sew()}return}a.classList.remove('in-room');document.body.classList.remove('gr-one');
  if(V.v==='games'&&!V.sub&&(boy()||avOf(S).g==='girl')&&unlocked()&&!(typeof DR!=='undefined'&&DR.on)&&!a.querySelector('.gr-tile')){const r=a.querySelector('.row');if(r)r.insertAdjacentHTML('afterend',tile())}};
window.ROOM={open1,done,TMS,mini,ho,sup:0,dressed,FULL,GV,goHob(v){MG=null;render();goHob(v)},wear,st,layers,G,X,HOB,GIFT,today,dress,girl,pic,im,nm2,have,wearOn:o=>Object.assign({},o),spark,star,R,day,open(k,o){WR=0;MG=Object.assign({k},o||{});render();scrollTo(0,0)},close(){MG=null;was=done();render();scrollTo(0,0)},get m(){return MG},get tm(){return TM},joy(){JOY=1;const g=$('grG');if(g)g.outerHTML=girl('',null,'tap');setTimeout(()=>{JOY=0;const q=$('grG');if(q&&V.sub==='room'&&!MG)q.outerHTML=girl('',null,'tap')},1700)}};
if($('splash').hidden)render();
})();
