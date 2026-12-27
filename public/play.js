/* Rabee: the room's hands-on games. Things are dragged where they belong: ingredients into the bowl, clothes onto the
   wardrobe, toys into the toy box, the spade into the soil. A tap does the same for the smallest children, and a moving
   hand shows what to do when nothing happens for a while. */
(function(){
'use strict';
const {act}=window.RB,{HAVE}=window.RB2,RM=window.ROOM,{X,st,R,pic,nm2,ho}=RM,K=window.DAY.K,{dy,head,scene,say,talk,big,face,bub,tray,it,bigB,drags,rub,bar,win,endCard}=K;
const cen=q=>()=>{const e=document.querySelector(q);if(!e)return{x:innerWidth/2,y:innerHeight/2,r:60};const r=e.getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height/2,r:Math.max(60,r.width*.42)}};
const boy=()=>avOf(S).g!=='girl';
/* she or he: Arabic feminine, Arabic masculine, English */
const g=(f,m,e)=>t(boy()?m:f,e);
const fin=(m,x)=>{const k='n_'+m.k;st()[k]=(st()[k]||0)+1;RM.star(2);win(m.k,x)};
const later=(m,ms,f)=>setTimeout(()=>{if(RM.m===m&&!m.end)f()},ms);
const list=RM.HOB,ti=k=>{const h=list.find(x=>x[0]===k);return t(h[1],h[2])};

/* ================= cooking: fill the bowl, mix, bake, decorate ================= */
const IN=[['egg','البيض','Eggs',2],['milk','الحليب','Milk',1],['flour','الطحين','Flour',1],['butter','الزبدة','Butter',1]],TP=['strawberry','cherry','blueberry','choco','heart','sprinkles'];
X.cook={init:()=>({c:[0,0,0,0],d:[]}),view(m){const L=ti('cook'),n=m.c.reduce((a,x)=>a+x,0);
  const cake='<span class="pk-cake" id="pkC">'+ho('cake')+m.d.map(x=>'<i style="left:'+x[1]+'%;top:'+x[2]+'%">'+ho(x[0])+'</i>').join('')+'</span>';
  if(m.end)return head(L)+scene(big(null,'joy')+'<div class="dy-tb"></div>'+cake+say(t('كعكة لذيذة، الحمد لله!','A delicious cake, alhamdulillah!'))+endCard(m),'pk');
  const tx=[t('ضع المقادير في الوعاء.','Put everything into the bowl.'),t('اخلط العجين.','Mix the batter.'),t('أدخل العجين إلى الفرن.','Put it in the oven.'),t('الكعكة تنضج الآن. ننتظر قليلا.','The cake is baking. Wait a little.'),t('زين الكعكة كما تحب.','Decorate the cake as you like.')],fx=['ضعي المقادير في الوعاء.','اخلطي العجين.','أدخلي العجين إلى الفرن.','الكعكة تنضج الآن. ننتظر قليلا.','زيني الكعكة كما تحبين.'];
  const s=say(boy()?tx[m.s]:t(fx[m.s],tx[m.s]));
  if(m.s<2)return head(L)+scene(big(null,'')+'<div class="dy-tb"></div><span class="pk-bowl" id="pkB">'+ho('bowl')+'<i class="fl" style="--f:'+Math.min(1,n/5)+'"></i></span>'+(m.s?'<span class="dy-tool wk" id="dyTool">'+ho('whisk')+'</span>':'')+s,'pk')+
     tray(m.s?bar:IN.map((x,i)=>it(i,ho(x[0]),t(x[1],x[2])+(x[3]>1?' <em>'+num(x[3]-m.c[i])+'</em>':''),m.c[i]>=x[3]?'gone':'')).join(''));
  if(m.s<4)return head(L)+scene('<span class="pk-oven'+(m.s===3?' on':'')+'" id="pkO">'+ho('oven')+(m.s===3?'<b>'+ho('cake')+'</b><u></u><u></u><u></u>':'')+'</span>'+s,'pk')+tray(m.s===3?bar:it('p','<span class="pk-tin">'+ho('bowl')+'<i class="fl" style="--f:1"></i></span>',t('العجين','The batter')));
  return head(L)+scene('<div class="dy-tb lg"></div>'+cake+s+(m.d.length>2?bigB('pkE','',t('الكعكة جاهزة!','The cake is ready!'),'sm'):''),'pk')+tray(TP.map((x,i)=>it(i,ho(x),'')).join(''))},
 mount(m){if(m.end){face('joy');return}
  if(m.s===0)return drags({at:cen('#pkB'),end:.55,use(i){m.c[i]++;sfx(i==1?'swish':'flip');const p=cen('#pkB')();bub(i==2?14:7,p.x,p.y-20,'cr');render();if(m.c.every((x,j)=>x>=IN[j][3]))later(m,500,()=>{m.s=1;sfx('ok');render()})}});
  if(m.s===1){let n=0;return rub({at:cen('#pkB'),need:2400,tick(e,k){const f=document.querySelector('.pk-bowl .fl');if(f)f.style.setProperty('--m',k);if(++n%10===0)sfx('swish')},done(){m.s=2;sfx('ok');later(m,350,render)}})}
  if(m.s===2)return drags({at:cen('#pkO'),end:.5,use(){m.s=3;sfx('ok');render()}});
  if(m.s===3){const p=$('dyP');if(p){void p.offsetWidth;p.style.transition='width 3.2s linear';p.style.width='100%'}if(!m.bk){m.bk=1;later(m,3400,()=>{m.s=4;sfx('win');render()})}return}
  drags({free:1,at:()=>{const r=$('pkC').getBoundingClientRect(),n=m.d.length;return{x:r.left+r.width*(.32+(n*.17)%.4),y:r.top+r.height*(.34+(n%3)*.05),r:r.width*.42}},end:.62,use(i,b,p){const r=$('pkC').getBoundingClientRect();if(m.d.length<16)m.d.push([TP[i],Math.max(16,Math.min(84,(p.x-r.left)/r.width*100)),Math.max(18,Math.min(80,(p.y-r.top)/r.height*100))]);sfx('ok');render()}})}};
act('pkE',()=>fin(RM.m,g('صنعت كعكة لذيذة ونظيفة.','صنعت كعكة لذيذة ونظيفة.','You made a delicious cake.')));

/* ================= planting: the tool follows the finger and does the work ================= */
const HUE=[0,55,-35,100,-70,170],flw=x=>{const i=typeof x==='number'?x:Math.max(0,['🌷','🌻','🌹','🌼','🌺','🪻'].indexOf(x));return '<span class="fl-w" style="--h:'+HUE[i%6]+'deg">'+ho('flower')+'</span>'};
const TL=[['spade','ho-spade','المجرفة','Spade'],['seeds','ho-seeds','البذور','Seeds'],['can','ho-can','إبريق الماء','Water'],['sun',HAVE.has('gd-sun')?'gd-sun':'dy-sun','الشمس','Sun']],ST=['spade','seeds','spade','can','sun'];
const TX=[['احفري حفرة: حركي المجرفة على التراب.','احفر حفرة: حرك المجرفة على التراب.','Dig a hole: move the spade over the soil.'],['ضعي البذور في الحفرة.','ضع البذور في الحفرة.','Put the seeds in the hole.'],['غطي البذور بالتراب.','غط البذور بالتراب.','Cover the seeds with soil.'],['اسقي البذور بالماء.','اسق البذور بالماء.','Water the seeds.'],['ضعي الشمس في السماء لتكبر الزهرة.','ضع الشمس في السماء لتكبر الزهرة.','Put the sun in the sky so the flower grows.']];
const spot=m=>{const k=m.p||0;return [ '<b class="h" style="--k:'+k+'">'+ho('hole')+'</b>',
   '<b class="h" style="--k:1">'+ho('hole')+'</b>'+[...Array(4)].map((_,i)=>i<k*4?'<i class="sd" style="left:'+(38+i*8)+'%"></i>':'').join(''),
   '<b class="h" style="--k:'+(1-k*.6)+'">'+ho('hole')+'</b><b class="md" style="--k:'+k+'">'+ho('mound')+'</b>',
   '<b class="md" style="--k:'+(1-Math.max(0,(k-.35)/.65))+'">'+ho('mound')+'</b><b class="wt" style="--k:'+k+'"></b><b class="sp" style="--k:'+Math.max(0,(k-.35)/.65)+'">'+ho('sprout')+'</b>',
   '<b class="sp" style="--k:'+(1-k)+'">'+ho('sprout')+'</b><b class="bd" style="--k:'+(k<.6?k/.6:0)+'">'+ho('bud')+'</b><b class="fw" style="--k:'+Math.max(0,(k-.5)*2)+'">'+flw(m.n%6)+'</b>'][m.s]};
X.plant={init:()=>({p:0}),view(m){const L=ti('plant'),gd=(st().garden||[]);
  if(m.end)return head(L)+scene('<div class="pn-gd">'+gd.slice(-12).map(flw).join('')+'</div>'+say(t('ما أجمل حديقتي!','My garden is so lovely!'))+endCard(m),'pn');
  return head(L)+scene('<div class="pn-sk"></div><div class="pn-sp" id="pnS">'+spot(m)+'</div>'+say(g(...TX[m.s])),'pn')+tray(TL.map((x,i)=>it(i,'<img src="'+R+x[1]+'.webp" alt="" draggable="false">',t(x[2],x[3]),ST[m.s]===x[0]?'nx':'wait')).join(''))},
 mount(m){if(m.end)return;const s=$('grS'),me=ST[m.s],at=cen('#pnS'),paint=()=>{/* keep the pictures that are there and change only their size, or they blink while the child works */
   const e=$('pnS');if(!e)return;const T=document.createElement('template');T.innerHTML=spot(m);const n=[...T.content.children],o=[...e.children];if(o.length>n.length||o.some((x,i)=>x.className!==n[i].className)){e.innerHTML=spot(m);return}n.forEach((x,i)=>{if(!o[i])e.appendChild(document.importNode(x,true));else if(o[i].style.cssText!==x.style.cssText)o[i].style.cssText=x.style.cssText})};
  const bits=(x,y,c,n)=>{const r=s.getBoundingClientRect();for(let i=0;i<n;i++){const e=document.createElement('i');e.className='pn-b '+c;e.style.cssText='left:'+(x-r.left+(Math.random()-.5)*40)+'px;top:'+(y-r.top)+'px;--x:'+((Math.random()-.5)*130).toFixed(0)+'px;--y:'+(c==='wa'?90+Math.random()*50:-40-Math.random()*60).toFixed(0)+'px';s.appendChild(e);setTimeout(()=>e.remove(),750)}};
  const need={spade:900,seeds:260,can:1000,sun:1}[me];
  const next=()=>{if(m.go)return;m.go=1;sfx('ok');RM.spark();later(m,me==='can'?700:450,()=>{if(m.drop)m.drop();m.go=0;m.s++;m.p=0;if(m.s>=ST.length){st().garden=gd2();fin(m,g('كبرت زهرتك! من يزرع خيرا يحصد خيرا.','كبرت زهرتك! من يزرع خيرا يحصد خيرا.','Your flower has grown! Plant good and you will see good.'))}else render()})};
  const gd2=()=>(st().garden||[]).concat(m.n%6).slice(-24);
  const grow=()=>{m.go=1;const sk=document.querySelector('.pn-sk');if(sk)sk.classList.add('on');sfx('ok');let k=0;const f=()=>{if(RM.m!==m||m.end)return;k+=.04;m.p=Math.min(1,k);paint();if(k<1)setTimeout(f,60);else{m.go=0;next()}};f()};
  let snd=0;const work=(d,x,y)=>{if(m.go)return;m.w=(m.w||0)+d;m.p=Math.min(1,m.w/need);paint();if(Date.now()-snd>170){snd=Date.now();sfx(me==='can'?'swish':'tap');bits(x,y+(me==='can'?10:14),me==='can'?'wa':me==='seeds'?'se':'so',me==='can'?6:5)}if(m.p>=1){m.w=0;next()}};
  window.DAY.K.hand(()=>document.querySelector('.dy-i.nx'),at,1800);
  document.querySelectorAll('#app .dy-i[data-i]').forEach(b=>{const k=TL[+b.dataset.i][0],im=b.querySelector('img');b.onpointerdown=e=>{if(m.go||b._b)return;e.preventDefault();if(k!==me){sfx('no');b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk');window.DAY.K.hand(()=>document.querySelector('.dy-i.nx'),at,400);return}
    const r=im.getBoundingClientRect(),z=k==='sun'?1.5:1.7,G=im.cloneNode(true);G.className='dy-gh pn-t '+k;G.style.cssText='width:'+r.width*z+'px;height:'+r.height*z+'px';const tip={spade:[.12,.9],seeds:[.5,.12],can:[.1,.42],sun:[.5,.5]}[k],pos=(x,y,ov)=>{G.style.left=(x-r.width*z*tip[0])+'px';G.style.top=(y-r.height*z*tip[1])+'px';G.classList.toggle('do',!!ov)};
    let mv=0,lx=e.clientX,ly=e.clientY,tm=0;m.drop=()=>{clearInterval(tm);G.remove();b.onpointermove=b.onpointerup=b.onpointercancel=null;m.drop=null};try{b.setPointerCapture(e.pointerId)}catch(x){}
    const over=(x,y)=>{if(k==='sun'){const q=s.getBoundingClientRect();return x>q.left&&x<q.right&&y>q.top&&y<q.top+q.height*.55}const p=at();return Math.hypot(x-p.x,y-p.y)<p.r*1.45};
    b.onpointermove=q=>{if(!mv&&Math.hypot(q.clientX-e.clientX,q.clientY-e.clientY)<7)return;if(!mv){mv=1;document.body.appendChild(G);b.classList.add('up');if(k!=='sun')tm=setInterval(()=>{if(over(lx,ly))work(26,lx,ly)},130)}const d=Math.hypot(q.clientX-lx,q.clientY-ly);lx=q.clientX;ly=q.clientY;const o=over(lx,ly);pos(lx,ly,o);if(o&&k!=='sun')work(Math.min(40,d)*1.1,lx,ly)};
    const end=q=>{clearInterval(tm);b.onpointermove=b.onpointerup=b.onpointercancel=null;b.classList.remove('up');if(mv){const o=over(lx,ly);G.remove();if(k==='sun'&&o&&q.type==='pointerup')grow();else if(!m.go)window.DAY.K.hand(()=>document.querySelector('.dy-i.nx'),at);return}
      /* a tap: the tool goes and works by itself */
      b._b=1;document.body.appendChild(G);const p=k==='sun'?(()=>{const q2=s.getBoundingClientRect();return{x:q2.left+q2.width*.8,y:q2.top+q2.height*.28}})():at();pos(p.x,p.y,1);let n=0;const iv=setInterval(()=>{if(RM.m!==m||m.end||++n>9||m.go||k==='sun'){clearInterval(iv);G.remove();b._b=0;if(k==='sun'&&RM.m===m&&!m.go)grow();return}pos(p.x+(n%2?16:-16),p.y+(n%3)*5,1);work(need*.13,p.x,p.y)},k==='sun'?500:170)};
    b.onpointerup=b.onpointercancel=end}})}};

/* ================= swimming: the child follows the finger ================= */
X.swim={init:()=>({x:50,got:0}),view(m){const L=ti('swim');if(m.end)return head(L)+scene('<div class="sw-w"></div><span class="sw-g">'+me()+'</span>'+say(t('سباحة رائعة!','Great swimming!'))+endCard(m),'swm');
  return head(L,'<i class="sw-n" id="swN">'+num(m.got)+' / '+num(10)+'</i>')+scene('<div class="sw-w"></div><span class="sw-g" id="swM" style="left:'+m.x+'%">'+me()+'</span>'+say(g('اسبحي بإصبعك إلى نجوم البحر، وابتعدي عن القنديل.','اسبح بإصبعك إلى نجوم البحر، وابتعد عن القنديل.','Swim with your finger to the starfish, away from the jellyfish.')),'swm')},
 mount(m){if(m.end)return;const f=$('grS'),M=$('swM');let last=0,sp=300,run=1;const go=e=>{if(e.target.closest&&e.target.closest('button'))return;const r=f.getBoundingClientRect();m.x=Math.max(12,Math.min(88,(e.clientX-r.left)/r.width*100));M.style.left=m.x+'%'};
  let dn=0;f.onpointerdown=e=>{dn=1;go(e)};f.onpointermove=e=>{if(dn||e.pointerType==='mouse')go(e)};f.onpointerup=f.onpointercancel=()=>{dn=0};
  window.DAY.K.hand(()=>$('swM'),()=>{const r=f.getBoundingClientRect();return{x:r.left+r.width*.8,y:r.bottom-r.height*.2}},1500);
  const step=ts=>{if(!run||RM.m!==m||m.end||!document.body.contains(f))return;const dt=Math.min(50,ts-(last||ts));last=ts;sp-=dt;if(sp<=0){sp=1050;const e=document.createElement('span'),gd=m.nx==null||m.nx<3||Math.random()<.76;m.nx=(m.nx||0)+1;e.className='sw-o'+(gd?'':' bad');e._x=14+Math.random()*72;e._y=-10;e._g=gd;e.innerHTML=ho(gd?'star':'jelly');e.style.left=e._x+'%';f.appendChild(e)}
    f.querySelectorAll('.sw-o').forEach(e=>{e._y+=dt*.021;e.style.top=e._y+'%';if(!e._h&&e._y>66&&e._y<88&&Math.abs(e._x-m.x)<15){e._h=1;if(e._g){m.got++;sfx('ok');e.classList.add('got');const n=$('swN');if(n)n.textContent=num(m.got)+' / '+num(10);const r=e.getBoundingClientRect();bub(6,r.left+r.width/2,r.top+r.height/2);if(m.got>=10){run=0;setTimeout(()=>{if(RM.m===m)fin(m,g('جمعت نجوم البحر كلها. ما أنشطك!','جمعت نجوم البحر كلها. ما أنشطك!','You collected all the starfish!'))},400)}}else{sfx('no');M.classList.remove('wob');void M.offsetWidth;M.classList.add('wob')}}if(e._y>112)e.remove()});requestAnimationFrame(step)};requestAnimationFrame(step)}};
const me=()=>ho('ring')+'<span class="sw-h">'+'<span class="sw-f">'+(boy()?BOY.lays({h:'7',t:'7',b:'7',s:'7'}):RM.dress({w:'1'}))+'</span>'+'</span>';

/* ================= tidying: each thing goes to its own place on the wardrobe, toys go into the toy box ================= */
const HM={T:'rail',B:'shelf',H:'dr1',S:'low',d:'rail',u:'rail',p:'rail',k:'rail',a:'rail',o:'rail',y:'rail',b:'shelf',w:'shelf',f:'shelf',t:'shelf',h:'dr1',n:'dr2',c:'dr2',e:'dr2',l:'dr2',s:'low',g:'low'};
/* places in parts of a hundred of the wardrobe picture */
const ZN={rail:[23,18,30,44],shelf:[54,10,23,62],dr1:[22,74,28,15],dr2:[50,74,28,15],low:[23,56,30,18]};
const TY=[['ty-ball','hb-ball','الكرة','The ball'],['dy-teddy','dy-teddy','الدب','The teddy'],['ty-car','','السيارة','The car'],['ty-blocks','','المكعبات','The blocks'],['ty-train','','القطار','The train'],['ty-dino','','الديناصور','The dinosaur'],['ty-bunny','','الأرنب','The bunny'],['ty-rocket','','الصاروخ','The rocket']].map(x=>[HAVE.has(x[0])?x[0]:x[1],x[2],x[3]]).filter(x=>x[0]);
const zone=x=>x[0]==='!'?'box':HM[x[0]],nmT=x=>{if(x[0]!=='!')return /[A-Z]/.test(x[0])?BOY.nm(x[0].toLowerCase(),x.slice(1)):nm2(x);const y=TY[+x.slice(1)];return t(y[1],y[2])},pc=x=>x[0]==='!'?'<img src="'+R+TY[+x.slice(1)][0]+'.webp" alt="" draggable="false">':/[A-Z]/.test(x[0])?BOY.th(x[0].toLowerCase(),x.slice(1)):pic(x);
const boxed=()=>HAVE.has('ty-box')?'<img src="'+R+'ty-box.webp" alt="">':dy('box');
function pick(n){const o=st().on,l=boy()?['T3','B3','S3','T5','S4']:Object.keys(o).filter(k=>HM[k]&&!'u'.includes(k)).map(k=>k+o[k]).slice(0,5);if(!boy())['d1','h3','b2','n1','s1','k4','b3','h2','c1'].forEach(x=>{if(l.length<6&&!l.includes(x)&&!l.some(y=>zone(y)===zone(x)&&zone(x)!=='rail'))l.push(x)});const q=TY.map((_,i)=>'!'+i).sort((a,b)=>(+a.slice(1)*7+n*3)%8-(+b.slice(1)*7+n*3)%8).slice(0,3);const r=[];while(l.length||q.length){if(l.length)r.push(l.shift());if(l.length)r.push(l.shift());if(q.length)r.push(q.shift())}return r}
const PUT={rail:(i,n)=>'left:'+(21+i*(n>4?2.6:n>2?4:7))+'%;top:21.500%;width:24%',shelf:i=>'left:'+(i%2?64.5:53)+'%;top:'+[11,11,27,27,42.5,42.5][i%6]+'%;width:14.500%',low:i=>'left:'+(24+i*12)+'%;top:58%;width:15%',dr1:i=>'left:'+(25+i*8)+'%;top:70%;width:12%',dr2:i=>'left:'+(54+i*7)+'%;top:71%;width:10%',box:i=>'left:'+(16+i*22)+'%;top:'+(i%2?-4:4)+'%;width:34%'};
const inside=(m,z)=>(m.in[z]||[]).map((x,i,a)=>'<span class="cz-i '+z+(x[0]==='!'?' ty':'')+(x===m.new?' nw':'')+'" style="'+PUT[z](i,a.length)+'">'+pc(x)+'</span>').join('');
X.closet={init:n=>({l:pick(n),in:{}}),view(m){const L=t('أرتب الخزانة والألعاب','Tidy the wardrobe and toys'),lf=m.l.filter(x=>!Object.values(m.in).flat().includes(x));
  const w='<div class="cz" id="cz"><img class="bg" src="'+R+(boy()?'bo':'gr')+'-closet.webp" alt="">'+inside(m,'rail')+inside(m,'shelf')+inside(m,'low')+['dr1','dr2'].map(z=>'<div class="cz-d '+z+((m.in[z]||[]).length?' op':'')+'">'+'</div>'+inside(m,z)+'<div class="cz-f '+z+((m.in[z]||[]).length?' op':'')+'"></div>').join('')+Object.keys(ZN).map(z=>'<u class="cz-z" data-z="'+z+'" style="left:'+ZN[z][0]+'%;top:'+ZN[z][1]+'%;width:'+ZN[z][2]+'%;height:'+ZN[z][3]+'%"></u>').join('')+'</div>'+
    '<div class="cz-b" id="czB"><div class="cz-bi">'+inside(m,'box')+'</div>'+boxed()+'<u class="cz-z" data-z="box" style="inset:0"></u></div>';
  if(m.end)return head(L)+'<div class="gr-s dy-s cl'+(boy()?' b':'')+'" id="grS">'+w+say(t('كل شيء في مكانه. ما أجمل الترتيب!','Everything is in its place. How lovely!'))+endCard(m)+'</div>';
  return head(L,'<i class="sw-n">'+num(m.l.length-lf.length)+' / '+num(m.l.length)+'</i>')+'<div class="gr-s dy-s cl'+(boy()?' b':'')+'" id="grS">'+w+say(m.tx||g('اسحبي كل شيء إلى مكانه: الثياب إلى الخزانة، والألعاب إلى الصندوق.','اسحب كل شيء إلى مكانه: الثياب إلى الخزانة، والألعاب إلى الصندوق.','Drag each thing to its place: clothes to the wardrobe, toys to the box.'))+'</div>'+tray(lf.slice(0,4).map(x=>it(x,pc(x),nmT(x))).join(''))},
 mount(m){if(m.end)return;const zr=z=>{const e=document.querySelector('.cz-z[data-z="'+z+'"]');return e?e.getBoundingClientRect():{left:0,top:0,width:1,height:1,right:1,bottom:1}},mid=x=>{const r=zr(zone(x));return{x:r.left+r.width/2,y:r.top+r.height/2,r:50}};
  drags({at:mid,end:.8,wait:m.in&&Object.keys(m.in).length?4200:1600,near(n,x){document.querySelectorAll('.cz-z').forEach(e=>e.classList.toggle('on',!!n&&!!x&&e.dataset.z===zone(x)))},
   miss(x,px,py){const r=zr(zone(x)),k=26;if(px>r.left-k&&px<r.right+k&&py>r.top-k&&py<r.bottom+k)return true;/* another place: it goes back, and the right place lights up */
     const c=$('cz').getBoundingClientRect(),b=$('czB').getBoundingClientRect(),on=q=>px>q.left&&px<q.right&&py>q.top&&py<q.bottom;if(on(c)||on(b)){sfx('no');const e=document.querySelector('.cz-z[data-z="'+zone(x)+'"]');if(e){e.classList.add('hn');setTimeout(()=>e.classList.remove('hn'),1500)}}return false},
   use(x){const z=zone(x);(m.in[z]=m.in[z]||[]).push(x);m.new=x;m.tx=[t('أحسنت!','Well done!'),t('مكانها صحيح!','That is the right place!'),t('ما شاء الله، غرفة مرتبة!','Masha Allah, a tidy room!')][Object.values(m.in).flat().length%3];sfx('ok');const dn=Object.values(m.in).flat().length>=m.l.length;render();m.new=null;if(dn)later(m,700,()=>{RM.star(4);m.old=null;const o=st().on;Object.keys(o).forEach(k=>delete o[k]);save();fin(m,t('رتبت الثياب والألعاب. النظافة من الإيمان.','You tidied the clothes and the toys.'))})}})}};
act('grC',()=>RM.goHob('closet'));
if($('splash').hidden)render();
})();
