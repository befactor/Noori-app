/* Noori games. Keep the app's game entry, parental controls, review and timers. */
(function () {
  'use strict';
  const style = document.createElement('link');
  style.rel = 'stylesheet';
  style.href = 'games2.css?v=more1';
  document.head.append(style);

  const additions = [
    ['ice','متجر المثلجات','Ice cream shop','حضّر طلب القطّة','Make a cone for Kitty'],
    ['juice','عصير الفواكه','Juice bar','عُدّ واخلط وقدّم','Count, blend and serve'],
    ['lantern','فانوس رمضان','Ramadan lantern','زيّن فانوسك وأضئه','Design it and light it'],
    ['wudu','خطوات الوضوء','Wudu steps','رتّب خطوات الوضوء','Put the steps in order'],
    ['balloons','بالونات الحروف','Letter balloons','فرقع بالون الحرف','Pop the matching letter']
  ];
  GAMES.push(...additions);
  const names = {
    cone:['بسكويت','Cone'],pink:['فراولة','Strawberry'],green:['فستق','Pistachio'],
    yellow:['فانيليا','Vanilla'],cocoa:['شوكولاتة','Chocolate'],
    syrup:['صوص الشوكولاتة','Chocolate sauce'],berry:['صوص الفراولة','Berry sauce'],
    sprinkles:['حلوى ملوّنة','Sprinkles'],cherry:['كرز','Cherry'],
    strawberry:['فراولة','Strawberry'],banana:['موز','Banana'],apple:['تفاح','Apple'],
    grapes:['عنب','Grapes'],orange:['برتقال','Orange'],kiwi:['كيوي','Kiwi']
  };
  const washing = [
    ['hands','الكفّان','Hands','أغسل كفّيّ','I wash my hands'],
    ['mouth','الفم','Mouth','أتمضمض بالماء','I rinse my mouth'],
    ['nose','الأنف','Nose','أستنشق الماء وأستنثر','I rinse my nose gently'],
    ['face','الوجه','Face','أغسل وجهي','I wash my face'],
    ['arms','الذراعان','Arms','أغسل يديّ إلى المرفقين، اليمنى ثم اليسرى','I wash up to my elbows, right then left'],
    ['head','الرأس','Head','أمسح رأسي','I wipe my head'],
    ['ears','الأذنان','Ears','أمسح أذنيّ','I wipe my ears'],
    ['feet','القدمان','Feet','أغسل قدميّ إلى الكعبين، اليمنى ثم اليسرى','I wash my feet to the ankles, right then left']
  ];
  const flavors = ['pink','green','yellow','cocoa'];
  const sauces = ['syrup','berry'], toppings = ['sprinkles','cherry'];
  const fruits = ['strawberry','banana','apple','grapes','orange','kiwi'];
  const pick = a => a[rnd(a.length)];
  const pic = (id,cls='',path='g') => `<img src="img/${path}/${id}.webp" alt="" draggable="false" class="${cls}">`;
  const art = (id,cls) => pic(id,cls,'n');
  const button = (value,label,content,cls='') =>
    `<button type="button" class="${cls}" data-a="g" data-v="${value}" aria-label="${esc(label)}">${content}</button>`;
  const primary = (id,title) => button(id,title,title,'btn g2-action');
  const speakBtn = () => button('speak',t('استمع من جديد','Listen again'),
    '<svg viewBox="0 0 24 24" width="25" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 9h4l5-5v16l-5-5H3zM16 8q4 4 0 8m3-11q7 7 0 14"/></svg>','g2-speak');
  const gameName = g => t(g.entry[1],g.entry[2]);
  const isHere = g => G===g && V.v==='game';
  const later = (g,fn,ms) => setTimeout(()=>{ if(isHere(g)) fn(); },ms);
  const message = (g,normal) => `<div class="g2-hint${g.msg?' retry':''}" role="status">${g.msg||normal}</div>`;

  // Place new entries together, leaving drawing and the arcade topic selector intact.
  function catalogue(app) {
    const first = app.querySelector('.gtl');
    if (!first || app.querySelector('.g2-list')) return;
    const section = document.createElement('section');
    section.className='g2-list';
    section.innerHTML=`<h2>${t('نلعب ونبتكر','Play & create')}</h2><div class="g2-tiles"></div>`;
    for (const [id] of additions) {
      const b = app.querySelector(`[data-a=game][data-v="${id}"]`);
      if (!b) continue;
      b.removeAttribute('style');
      b.className='g2-tile';
      b.insertAdjacentHTML('afterbegin',art('ic-game-'+id));
      section.lastElementChild.append(b);
    }
    first.closest('.card').before(section);
  }

  function recipe(g) {
    const level=g.level;
    if (g.id==='ice') {
      g.scoops=gk('iceS',level+1);
      const options=flavors.slice(0,Math.max(g.scoops,gk('iceO',level+2)));
      g.order=['cone',...shuffle(options.slice()).slice(0,g.scoops),pick(sauces),...toppings];
      g.options=options;
    } else {
      g.options=shuffle(fruits.slice()).slice(0,gk('juiO',3+level));
      g.order=shuffle(g.options.slice()).slice(0,gk('juiK',2+level)).flatMap((f,i)=>Array(i===0?gk('juiR',level+1):1).fill(f));
    }
    g.served??=0;g.base??=0;
    g.customers=g.level===2?3:2;
    g.steps=g.order.length+(g.id==='ice'?1:4);
    g.total=g.steps*g.customers;
  }
  function buildCone(g) {
    const added=g.order.slice(0,g.score-g.base);
    const height=68+(g.scoops-1)*39;
    return `<div class="g2-cone" style="--cap:${height}px">
      ${pic('cone',added.length?'':'ghost')}
      ${added.slice(1,g.scoops+1).map((f,i)=>`<span style="bottom:${68+i*39}px">${pic(f)}</span>`).join('')}
      ${added[g.scoops+1]?pic(added[g.scoops+1],'sauce'):''}
      ${added[g.scoops+2]?pic(added[g.scoops+2],added[g.scoops+2]):''}
      ${added[g.scoops+3]?pic('cherry','cherry'):''}
    </div>`;
  }
  const reduced=matchMedia('(prefers-reduced-motion: reduce)');
  const one=s=>$('app').querySelector(s);
  const clamp=(n,min,max)=>Math.min(max,Math.max(min,n));
  function animate(el,frames,duration=350) {
    if(el && !reduced.matches) return el.animate(frames,{duration,easing:'ease-out'});
  }
  const bounce=el=>animate(el,{transform:['scale(1.15,.8)','scale(.9,1.15)','scale(1.05,.95)','scale(1)']});
  const wobble=el=>animate(el,{transform:['rotate(-12deg)','rotate(10deg)','rotate(-6deg)','rotate(0)']});
  function sound(kind) {
    if(S.mute||timeUp) return;
    try {
      const c=ac||(ac=new (window.AudioContext||window.webkitAudioContext)());
      if(c.state==='suspended') c.resume();
      const now=c.currentTime;
      function voice(from,to,duration,vol,type='sine',delay=0){
        const t0=now+delay,amp=c.createGain();
        let src;
        if(type==='noise'){
          src=c.createBufferSource();
          const buf=c.createBuffer(1,Math.ceil(c.sampleRate*duration),c.sampleRate);
          const data=buf.getChannelData(0);
          for(let i=0;i<data.length;i++) data[i]=2*Math.random()-1;
          src.buffer=buf;
          const filter=c.createBiquadFilter();
          filter.type='bandpass'; filter.frequency.setValueAtTime(from,t0);
          filter.frequency.exponentialRampToValueAtTime(to,t0+duration);
          src.connect(filter); filter.connect(amp);
        } else {
          src=c.createOscillator(); src.type=type;
          src.frequency.setValueAtTime(from,t0);
          src.frequency.exponentialRampToValueAtTime(to,t0+duration);
          src.connect(amp);
        }
        amp.gain.setValueAtTime(.001,t0);
        amp.gain.linearRampToValueAtTime(vol,t0+.016);
        amp.gain.exponentialRampToValueAtTime(.001,t0+duration);
        amp.connect(c.destination); src.start(t0); src.stop(t0+duration);
        return src;
      }
      switch(kind){
        case 'coin':voice(920,1060,.14,.15);voice(1420,1600,.18,.09,'sine',.09);break;
        case 'pad0':case 'pad1':case 'pad2':case 'pad3':{
          const f=[392,494,587,784][+kind[3]];
          voice(f*.99,f,.39,.13);voice(f*2,f*2,.23,.037);break;
        }
        case 'pop':voice(310,1080,.17,.23);break;
        case 'splash':voice(4400,650,.48,.32,'noise');voice(340,850,.18,.16,'sine',.09);break;
        case 'pour':
          voice(800,2200,.77,.2,'noise');
          for(let i=0;i<6;i++)voice(190+i*35,510,.13,.1,'sine',i*.09);
          break;
        case 'clink':voice(1390,1385,.21,.07);voice(2110,2100,.27,.04,'sine',.055);break;
        case 'blend':return voice(74,190,5.85,.06,'sawtooth');
        case 'toot':voice(471,569,.19,.12);voice(470,512,.32,.12,'sine',.2);break;
        case 'sizzle':voice(8200,3800,.42,.19,'noise');break;
        case 'whoosh':voice(360,2600,.33,.35,'noise');break;
        case 'boing':voice(360,90,.33,.16,'triangle');voice(100,320,.25,.1,'sine',.13);break;
      }
    }catch(_){} // Devices without audio still get visual feedback.
  }
  function burst(x,y,water=false){
    if(reduced.matches)return;
    const palette=water?['#18bdfc','#7beaff','#fff']:['#ffb820','#ff5087','#1ae6c2','#ad76ff','#ffea4f'];
    for(let i=0;i<13;i++){
      const b=document.createElement('i'),a=i*2.4,r=32+rnd(60);
      b.className='v3-bit'; b.style.cssText=`left:${x}px;top:${y}px;background:${pick(palette)}`;
      if(water) b.style.borderRadius='50%';
      document.body.append(b);
      const dx=Math.round(Math.cos(a)*r),dy=Math.round(Math.sin(a)*r);
      const motion=animate(b,{transform:['scale(.5)',`translate(${dx}px,${dy-22}px) rotate(120deg)`,`translate(${dx*1.2}px,${dy+48}px) rotate(275deg) scale(.5)`],opacity:[1,1,0]},480+rnd(240));
      if(motion) motion.onfinish=()=>b.remove(); else b.remove();
    }
  }
  function react(mood){
    const pet=one('.v3-pet,.gmsc,.g2-moon');
    if(!pet)return;
    pet.dataset.mood=mood;
    if(mood==='oops')wobble(pet);else bounce(pet);
    setTimeout(()=>{if(pet.dataset.mood===mood)delete pet.dataset.mood;},800);
  }
  const piece=(key,label,html,cls='')=>`<button type="button" data-piece="${key}" class="${cls}" aria-label="${esc(label)}">${html}</button>`;
  function center(el){
    const r=el.getBoundingClientRect();
    return {x:r.left+r.width/2,y:r.top+r.height/2};
  }
  // One captured pointer owns the piece until release, cancellation or a view change.
  let drag=null;
  const blocked=g=>!isHere(g)||g.over||g.waiting||timeUp||!!document.querySelector('#modal .card');
  function grab(e){
    const source=e.target.closest('[data-piece]');
    if(!source||drag||!e.isPrimary||e.button!==0||!G||blocked(G))return;
    e.preventDefault();
    source.setPointerCapture(e.pointerId);
    const key=source.dataset.piece,x=e.clientX,y=e.clientY;
    const d=drag={g:G,source,key,id:e.pointerId,x,y,x0:x,y0:y,start:performance.now(),turns:0,
      zones:[...$('app').querySelectorAll('[data-zone]')].map(el=>({el,r:el.getBoundingClientRect(),id:el.dataset.zone}))};
    react('wow');
    if(key==='blend')return blend(d);
    d.swipe=source.hasAttribute('data-swipe');
    if(d.swipe){if(key==='kick'||key==='throw')aimStart(d);return;}
    const r=source.getBoundingClientRect(),ghost=document.createElement('div');
    ghost.className='v3-lift';
    ghost.setAttribute('aria-hidden','true');
    ghost.style.width=r.width+'px';ghost.style.height=r.height+'px';
    const copy=source.cloneNode(true);
    copy.removeAttribute('data-piece');copy.removeAttribute('data-a');copy.tabIndex=-1;
    ghost.append(copy);
    d.ghost=ghost;d.home=center(source);
    document.body.append(ghost);source.classList.add('v3-away');
    sound('whoosh');move(e);
  }
  function place(d,x,y,angle=0,scale=1.09){
    d.ghost.style.transform=`translate3d(${x}px,${y}px,0) translate(-50%,-50%) rotate(${angle}deg) scale(${scale})`;
  }
  function move(e){
    const d=drag;
    if(!d||e.pointerId!==d.id)return;
    const x=e.clientX,y=e.clientY;
    d.x=x;d.y=y;
    if(d.aim)aimMove(d);
    if(d.key==='water'&&!reduced.matches&&e.timeStamp>(d.nextDrop||0)){
      d.nextDrop=e.timeStamp+56;
      bead(x,y-7,0,30);
    }
    if(!d.ghost)return;
    const dist=({r})=>Math.hypot(x-clamp(x,r.left,r.right),y-clamp(y,r.top,r.bottom));
    const z=d.zones.filter(z=>dist(z)<36).sort((a,b)=>dist(a)-dist(b))[0];
    if(z!==d.zone){
      d.zone?.el.classList.remove('v3-near');
      z?.el.classList.add('v3-near');d.zone=z;d.pivot=x;d.dir=0;d.turns=0;
    }
    if(z&&d.key==='sprinkles'&&Math.abs(x-d.pivot)>12){
      const dir=Math.sign(x-d.pivot);
      if(d.dir&&d.dir!==dir){d.turns++;sound('sizzle');burst(x,y)}
      d.pivot=x;d.dir=dir;
    }
    const tilt=z&&(sauces.includes(d.key)||['pour','sprinkles'].includes(d.key));
    d.ghost.classList.toggle('v3-tip',!!tilt);
    place(d,x,y-28,reduced.matches?0:tilt?(d.key==='pour'?62:130):clamp((x-d.x0)*.1,-12,12)-4);
  }
  function release(e,cancel=false){
    const d=drag;
    if(!d||e&&d.id!==e.pointerId)return;
    drag=null;cancel=cancel||blocked(d.g)||!d.source.isConnected;
    d.zone?.el.classList.remove('v3-near');
    if(d.key==='blend'){
      cancelAnimationFrame(d.frame);d.motor?.stop();d.source.classList.remove('v3-hold');
      one('.v3-jar')?.classList.remove('v3-whirr');
      return;
    }
    if(d.swipe){
      d.aim?.remove();d.targets?.forEach(el=>el.classList.remove('al-aimed'));
      d.source.classList.remove('al-gripped');
      if(d.key==='throw')one('.gm-stands')?.classList.remove('gm-watch');
      if(!cancel)swipe(d);return;
    }
    const {ghost,source,home,key}=d;
    const tapped=Math.hypot(d.x-d.x0,d.y-d.y0)<9;
    // A short tap is also a motor-accessible alternative for single-target tasks.
    if(tapped&&d.zones.length===1){
      d.zone=d.zones[0];Object.assign(d,center(d.zone.el));
      if(key==='sprinkles'&&performance.now()-d.start>400)d.turns=1;
    }
    const ok=!cancel&&d.zone&&accept(d);
    const to=ok?{x:d.x,y:d.y}:home;
    const from=ghost.style.transform;
    place(d,to.x,to.y,0,ok?.5:1);
    const pouring=ok&&(sauces.includes(key)||key==='sprinkles'||key==='pour');
    const fly=!pouring&&animate(ghost,{transform:[from,ghost.style.transform],opacity:[1,ok?0:1]},ok?160:280);
    const clean=()=>{ghost.remove();source.classList.remove('v3-away');if(!cancel&&!ok)wobble(source)};
    if(fly)fly.onfinish=clean;else clean();
    if(cancel)return;
    if(d.g.customers)chain(d.g,!!ok);
    if(ok){
      burst(to.x,to.y,d.g.id==='wudu');
      react('happy');if(key!=='pour')bounce(d.zone.el);
    }else{
      react('oops');sound('boing');
      if(key==='sprinkles'&&d.zone){
        const hint=one('.g2-hint');
        if(hint)hint.textContent=t('حرّك العلبة يمينًا ويسارًا','Wiggle the jar side to side');
      }
    }
  }
  document.addEventListener('pointerdown',grab);
  document.addEventListener('pointermove',move);
  document.addEventListener('pointerup',e=>release(e));
  document.addEventListener('pointercancel',e=>release(e,true));
  document.addEventListener('lostpointercapture',e=>release(e,true));
  window.addEventListener('blur',()=>release(null,true));
  window.addEventListener('devicemotion',e=>{
    const a=e.acceleration;
    if(drag?.key==='sprinkles'&&drag.zone&&a&&Math.hypot(a.x,a.y,a.z)>9) drag.turns++;
  });
  function accept(d){
    const g=d.g;
    if(g.id==='ice'||g.id==='juice')return serveDrop(g,d);
    if(g.id==='next'||g.id==='count')return puzzleDrop(g,d);
    if(g.id==='lantern')return decorate(g,d);
    if(g.id==='wudu'){
      const key=d.zone.id;
      if(washing[g.score][0]!==key){
        g.misses++;chain(g,false);speak(g);one('.g2-hint').textContent=washLine(g.score);
        one('[data-zone="'+washing[g.score][0]+'"]').classList.add('hint');return false;
      }
      rinse(g,key,d.zone.el);
      return true;
    }
    return false;
  }

  const juices={strawberry:'#ff517e',orange:'#ff9821',grapes:'#a966cb',kiwi:'#83cb35',banana:'#ffda59',apple:'#ff6544'};
  function ingredient(f){
    if(flavors.includes(f))return `<span class="v3-tub" style="--fruit:${({pink:'#ff88aa',green:'#a2d863',yellow:'#ffdf73',cocoa:'#aa6843'})[f]}">${pic(f)}</span>`;
    if(sauces.includes(f)||f==='sprinkles')return `<span class="v3-bottle" style="--fruit:${f==='berry'?'#f53664':f==='syrup'?'#873a1d':'#66e0de'}">${pic(f)}</span>`;
    return pic(f);
  }
  // All shop rewards last for this play session only.
  const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
  const coin='<i class="al-coin" aria-hidden="true"></i>';
  function chain(g,good){
    g.streak=good?(g.streak||0)+1:0;
    const tag=one('.al-chain');
    if(tag){
      tag.textContent=g.streak>1?'×'+num(g.streak):'';
      if(good)bounce(tag);
    }
  }
  function floatUp(el,symbol='♥'){
    if(!el||reduced.matches)return;
    const f=document.createElement('b'),p=center(el);
    f.className='al-float';f.textContent=symbol;
    f.style.left=p.x+'px';f.style.top=p.y+'px';document.body.append(f);
    const a=animate(f,{transform:['translate(-50%,-20%) scale(.4)','translate(-50%,-130%) scale(1.24)','translate(-50%,-250%)'],opacity:[1,1,0]},800);
    a.onfinish=()=>f.remove();
  }
  function liquid(){
    return `<i class="v3-liquid"><b></b>${repeat(7,i=>`<u style="left:${6+i*13}%;animation-delay:-${i*.4}s"></u>`)}</i>`;
  }
  function blender(g,pour){
    const n=g.score-g.base,filled=n>g.order.length+1;
    const parts=g.order.slice(0,n).map((f,i)=>`<span style="left:${[4,48,25,1,49,15,47][i]}%;bottom:${[0,2,22,40,42,59,63][i]}%;--d:${i*.08}s">${pic(f)}</span>`).join('');
    const jug=`<div class="v3-jar" style="--fruit:${juices[g.order[0]]};--level:${g.fill||0}">
        <div class="v3-glass">${pour?'':parts}${liquid()}<div class="al-chop">${repeat(14,i=>`<i style="--c:${juices[g.order[i%g.order.length]]};--d:-${i*.143}s;--x:${(i*37)%80-40}px"></i>`)}</div></div></div>`;
    const glass=`<div class="v3-cup" style="--fruit:${juices[g.order[0]]};--level:${filled?1:0}">${n===g.steps-1?'<i class="v3-straw"></i>':''}<div class="v3-glass">${liquid()}</div></div>`;
    if(n===g.steps-1)return piece('serve',t('قدّم العصير','Serve juice'),glass,'v3-ready');
    if(filled)return `<div data-zone="glass" class="v3-ready">${glass}</div>`;
    if(pour)return piece('pour',t('صبّ العصير','Pour juice'),jug,'v3-decant')+`<div data-zone="glass" class="v3-empty">${glass}</div>`;
    return `<div data-zone="jar" class="v3-machine">${jug}<div class="v3-base"><i></i></div></div>`;
  }
  function kitchen(g) {
    const cat=(g.id==='ice')!==(g.served===1);
    return `<div class="g2-shop ${g.id}" dir="ltr">
      <div class="al-gulls"><i></i><i></i></div>
      <div class="al-sign">${art('ic-game-'+g.id)}<bdi>${num(g.served+1)}/${num(g.customers)}</bdi></div>
      <div class="al-counter"></div>
      <div class="g2-request">
        <div class="al-walk"><div class="v3-pet ${cat?'kitty':'panda'}">${pic(cat?'cat':'panda')}<i></i></div></div>
        <div class="g2-order" aria-label="${g.order.map(f=>t(...names[f])).join(', ')}">
          ${g.order.map(f=>`<span>${pic(f)}</span>`).join('')}
        </div>
      </div>
      <div class="al-desk"></div>
      <div class="al-work"></div>
    </div>${message(g,'')}<div class="g2-tray"></div>`;
  }
  // Keep the walking customer and counter mounted between ingredient drops.
  function prepare(g,key){
    const ice=g.id==='ice',n=g.score-g.base,target=g.order[n],ready=n===g.steps-1;
    const blend=!ice&&n===g.order.length,pour=!ice&&n===g.order.length+1;
    const stage=!target?[]:!ice?g.options:flavors.includes(target)?g.options:sauces.includes(target)?sauces:[target];
    const prompt=ready?t('قدّم الطلب للزبون','Serve your customer'):
      blend?t('اضغط باستمرار للخلط','Hold the button to blend'):pour?t('اسحب الخلّاط إلى الكوب','Drag the jug to the glass'):
      !ice?(target?t('اسحب الفاكهة إلى الخلّاط','Drag fruit into the blender'):t('أضف المصّاصة','Add the straw')):
      n===0?t('اسحب البسكويت إلى الحامل','Drag the cone to the stand'):
      n<=g.scoops?t('اسحب النكهة إلى البسكويت','Scoop onto the cone'):
      target==='sprinkles'?t('هزّ العلبة فوق المثلجات','Shake the jar over the scoop'):
      target==='cherry'?t('ضع الكرزة في الأعلى','Put the cherry on top'):t('اسحب الصوص فوق المثلجات','Drizzle sauce on top');
    const shop=one('.g2-shop');
    shop.classList.toggle('al-pour',pour);
    if(ready)one('.v3-pet').dataset.zone='pet';
    one('.g2-order').querySelectorAll('span').forEach((s,i)=>s.className=i<n?'done':i===n?'next':'');
    one('.al-work').innerHTML=ice?'<div class="v3-stand"></div>'+(ready?piece('serve',prompt,buildCone(g),'v3-stack'):`<div data-zone="stand" class="v3-stack" style="height:${140+Math.min(n,g.scoops+1)*34}px">${buildCone(g)}</div>`):blender(g,pour);
    one('.g2-hint').textContent=prompt;
    one('.g2-tray').innerHTML=target?stage.map(f=>piece(f,t(...names[f]),ingredient(f),'g2-choice')).join(''):
      blend?piece('blend',prompt,'<i></i><b>'+t('اخلط','Blend')+'</b>','btn v3-power'):
      ready||pour?`<span class="al-guide">${pic(ready?(ice?'cherry':'drink'):'drink')}<b>${ready?'↖':'→'}</b>${ready?pic(one('.kitty')?'cat':'panda'):''}</span>`:piece('straw',prompt,'<i class="v3-straw"></i>','g2-choice');
    if(!key)return;
    const landed=flavors.includes(key)?one('.g2-cone span:last-child'):fruits.includes(key)?one('.v3-glass span:last-of-type'):one('.g2-cone>:last-child,.v3-cup .v3-straw');
    if(!sauces.includes(key)&&key!=='sprinkles')
      animate(landed,{transform:['translateY(-60px) rotate(-18deg)','scale(1.23,.65)','translateY(-10px) scale(.86,1.14)','scale(1)']},470);
  }
  // Let the children watch the topping settle before offering the next item.
  function topCone(key){
    const rain=key==='sprinkles',cone=one('.g2-cone');
    const tip=document.createElement('div');tip.className='al-tip';
    tip.innerHTML=ingredient(key);cone.append(tip);
    const topping=document.createElement('div');
    topping.className=rain?'al-rain':'al-ribbon';
    if(rain){
      topping.innerHTML=repeat(23,i=>`<i style="--land:${(i*29%67)-33}px;--angle:${i*83}deg;background:hsl(${i*67} 94% 56%);animation-delay:${i*.027}s"></i>`);
    }else{
      topping.style.background=key==='berry'?'#ed2864':'#792601';
    }
    cone.append(topping);
    if(rain)wobble(cone);
    const finish=document.createElement('img');
    finish.src='img/g/'+key+'.webp';finish.alt='';finish.className=rain?'sprinkles':'sauce';
    cone.append(finish);
    animate(finish,[{opacity:0},{opacity:0,offset:.43},{opacity:1}],rain?1020:820);
  }
  // Keep a miniature of the child's actual order in reach of the customer's mouth.
  function taste(g,source,pet){
    const snack=document.createElement('div');
    snack.className='gm-taste';snack.setAttribute('aria-hidden','true');
    const drink=g.id==='juice';
    snack.append(source.querySelector(drink?'.v3-cup':'.g2-cone').cloneNode(true));
    if(drink){
      snack.classList.add('gm-sip');
      pet.parentElement.append(snack);
      sound('clink');
    }else pet.append(snack);
    pet.classList.add('gm-happy');
    sound('pop');
    later(g,()=>{snack.remove();pet.classList.remove('gm-happy')},800);
  }
  function sale(g,source){
    g.waiting=true;
    const pet=one('.v3-pet'),shop=one('.g2-shop'),tip=one('.g2-hint');
    const a=center(source),b=center(pet),dest=center(one('.al-bank'));
    const dx=b.x-a.x,dy=b.y-a.y;
    source.classList.remove('v3-away');
    source.style.pointerEvents='none';
    animate(source,{transform:['scale(1)',`translate(${dx*.58}px,${dy*.7-36}px) rotate(-14deg) scale(.78)`,`translate(${dx}px,${dy+24}px) scale(.37)`],opacity:[1,1,.15]},510);
    one('.g2-tray').innerHTML=art('badge-star','al-thanks');
    tip.textContent=t('لذيذ! شكرًا لك','Yum! Thank you!');
    shop.classList.add('al-sold');
    const tasting=!reduced.matches;
    if(tasting)later(g,()=>{
      source.style.visibility='hidden';taste(g,source,pet);
    },430);
    later(g,()=>{
      source.style.visibility='hidden';pet.classList.add('v3-yum');sound('pop');
      floatUp(pet);burst(b.x,b.y);
      const token=document.createElement('div');token.innerHTML=coin;token.className='al-pay';
      token.style.left=b.x+33+'px';token.style.top=b.y+'px';document.body.append(token);
      setTimeout(()=>token.remove(),600);
      const pos=center(token);
      animate(token,{transform:['scale(.4)','translateY(-46px) scale(1.5)',`translate(${dest.x-pos.x}px,${dest.y-pos.y}px) scale(.85)`]},540);
      later(g,()=>{
        token.remove();g.served++;sound('coin');one('.al-bank b').textContent=num(g.served);
        bounce(one('.al-bank'));one('.al-walk').classList.add('al-bye');
        later(g,()=>{
          g.waiting=false;
          if(g.served===g.customers)return finish(g);
          g.base=++g.score;g.fill=0;recipe(g);render();
        },reduced.matches?80:480);
      },reduced.matches?90:530);
    },reduced.matches?80:tasting?1240:490);
  }
  function blend(d){
    const g=d.g,jar=one('.v3-jar');
    jar.classList.add('al-mixing');
    d.motor=sound('blend');d.source.classList.add('v3-hold');jar.classList.add('v3-whirr');
    const parts=[...jar.querySelectorAll('.v3-glass span')],chop=jar.querySelector('.al-chop');
    const sm=(a,b,x)=>{const t=clamp((x-a)/(b-a),0,1);return t*t*(3-2*t)};
    let prev=d.start;
    function show(p){
      // fruit whirl in a circle, get smaller, then turn into juice
      const n=parts.length||1,spin=reduced.matches?0:(2.2*p+3.5*p*p)*(2.6+g.level*.3);
      parts.forEach((el,i)=>{
        const a=spin+i*6.283/n,r=34*(1-.45*p),sc=reduced.matches?1:1-sm(.3,.85,p);
        if(!reduced.matches)el.style.transform=`translate(${r*Math.cos(a)*1.29}%,${-r*Math.sin(a)*1.33-p*19}%) rotate(${a*80}deg) scale(${sc})`;
        el.style.opacity=reduced.matches?1-sm(.3,.85,p):Number(sc>.02);
      });
      if(chop)chop.style.opacity=(sm(.2,.4,p)*(1-sm(.8,1,p))).toFixed(3);
      g.level2=sm(.15,1,p);jar.style.setProperty('--level',(.04+.96*g.level2).toFixed(3));
    }
    function step(now){
      if(drag!==d)return;
      if(blocked(g)||!jar.isConnected)return release(null,true);
      g.fill=clamp((g.fill||0)+Math.max(0,now-prev)/(2600+g.level*300),0,1);prev=now;
      show(g.fill);
      d.source.firstChild.style.transform='scaleX('+g.fill+')';
      if(g.fill<1)d.frame=requestAnimationFrame(step);
      else { jar.style.setProperty('--level',1);release(null);sound('pop');advance(g);react('happy'); }
    }
    d.frame=requestAnimationFrame(step);
  }
  function serveDrop(g,d){
    const key=d.key,n=g.score-g.base;
    if(key==='serve'){sale(g,d.source);return true}
    if(g.order[n]&&key!==g.order[n]){
      g.misses++;one('.g2-hint').textContent=t('ابحث عن الصورة المحدّدة','Find the outlined picture');
      one(`[data-piece="${g.order[n]}"]`).classList.add('hint');return false;
    }
    if(key==='sprinkles'&&!d.turns)return false;
    const drip=sauces.includes(key)||key==='pour';
    sound(drip?'pour':key==='sprinkles'?'sizzle':fruits.includes(key)?'splash':'pop');
    g.waiting=true;
    if(sauces.includes(key)||key==='sprinkles')topCone(key);
    if(key==='pour'){
      const stream=document.createElement('i');stream.className='v3-stream';
      stream.style.background=juices[g.order[0]];
      d.zone.el.append(stream);
      const pitcher=one('.v3-decant'),glass=one('.v3-empty');
      // Pin the lower lip above the stream. Counter-rotate the juice so its surface
      // stays horizontal under gravity as the child empties the pitcher.
      const dx=glass.offsetLeft-pitcher.offsetLeft;
      const pourFrames=[[0,0,-57],[.21,60,5],[.51,78,31],[.82,104,76],[1,0,96]];
      animate(pitcher,pourFrames.map(([offset,angle])=>{
        if(!angle)return {offset,transform:'translate(0px,0px) rotate(0deg)'};
        const r=angle*Math.PI/180;
        const x=dx-57*Math.cos(r)-72*Math.sin(r);
        const y=-66-57*Math.sin(r)+72*Math.cos(r);
        return {offset,transform:`translate(${x}px,${y}px) rotate(${angle}deg)`};
      }),1260);
      animate(one('.v3-empty .v3-liquid'),[{transform:'scaleY(0)'},{transform:'scaleY(0)',offset:.28},{transform:'scaleY(1)'}],1130);
      if(!reduced.matches){
        const juice=one('.v3-decant .v3-liquid');
        juice.classList.add('al-pouring');
        animate(juice,pourFrames.map(([offset,angle,height])=>({
          offset,transform:`rotate(${-angle}deg) translateY(${height}px)`
        })),1260);
      }
    }
    later(g,()=>{
      g.msg='';g.waiting=false;advance(g,key);react('happy');
      bounce(one('.v3-stack,.v3-jar,.v3-cup'));
    },reduced.matches?100:key==='pour'?1240:key==='sprinkles'?1080:drip?810:125);
    return true;
  }

  // Three glass panels, free-positioned decorations and a per-child gallery.
  const hues=[0,70,146,205,-67,-136];
  const colors=['#12c9bc','#439cf3','#ae62ed','#ff7492','#93ce31','#ffa72b'];
  const colorNames=[['فيروزي','Teal'],['أزرق','Blue'],['بنفسجي','Purple'],['وردي','Pink'],['أخضر','Green'],['برتقالي','Orange']];
  const motifs=['star','crescent','heart','flower'];
  const motifNames=[['نجمة','Star'],['هلال','Moon'],['قلب','Heart'],['زهرة','Flower']];
  function motif(i) {
    if (i<2) return art('badge-'+motifs[i]);
    if (i===2) return shp('heart','#ffbc39');
    return '<svg viewBox="0 0 60 60">'+[0,60,120,180,240,300].map(a=>`<ellipse cx="30" cy="14" rx="8" ry="13" fill="#ffe68e" transform="rotate(${a} 30 30)"/>`).join('')+'<circle cx="30" cy="30" r="10" fill="#ff9630"/></svg>';
  }
  const blankLamp=()=>({panels:[-1,-1,-1],stickers:[],candle:false});
  const candle='<i class="v3-candle"></i>';
  function lantern(d,lit,edit=false){
    const cuts=[[18,40],[40,60],[60,82]];
    const panes=d.panels.map((p,i)=>{
      const [l,r]=cuts[i];
      return `<div class="v3-pane" style="clip-path:inset(0 ${100-r}% 0 ${l}%);--hue:${hues[p]||0}deg">${pic('lamp','glass')}</div>`;
    }).join('');
    const decor=d.stickers.map(([j,x,y])=>`<span style="left:${x}%;top:${y}%">${motif(j)}</span>`).join('');
    return `<div class="g2-lamp v3-lantern${lit?' on':''}" style="--light2:#ffcc4f" ${edit?'data-zone="lamp"':''}>
      ${pic('lamp')}${panes}${decor}${d.candle?candle:''}</div>`;
  }
  function gallery(){
    if(!Array.isArray(S.lanterns))return [];
    const inRange=(v,max)=>Number.isInteger(v)&&v>=0&&v<max;
    // Bring forward the single-color designs saved by the original game.
    return S.lanterns.slice(0,5).map(d=>Array.isArray(d)?
      {panels:[d[0],d[0],d[0]],stickers:[[d[1],50,54]],candle:true}:d)
      .filter(d=>Array.isArray(d?.panels)&&d.panels.length===3&&d.panels.every(p=>p===-1||inRange(p,6))
        &&Array.isArray(d.stickers)&&d.stickers.length<=12&&d.stickers.every(s=>Array.isArray(s)&&
        inRange(s[0],4)&&inRange(s[1],101)&&inRange(s[2],101)));
  }
  function lampHint(g){
    if(!g.score)return t('اختر لونًا ومرّر إصبعك على الزجاج','Pick a color and paint the glass');
    if(g.score===1)return t('اسحب الزينة إلى الفانوس','Drag decorations onto the lantern');
    if(g.score===2)return t('اسحب الشمعة إلى الداخل','Drag the candle inside');
    return t('المس الفانوس لإضاءته','Tap the lantern to light it');
  }
  function workshop(g){
    const last=gallery();
    const palette=colorNames.slice(0,gk('paint',4+g.level)).map((n,j)=>button('paint'+j,t(...n),`<i style="--paint:${colors[j]}"></i>`,
      'g2-swatch'+(g.paint===j?' chosen':''))).join('');
    const stamps=motifNames.map((n,j)=>piece('stamp'+j,t(...n),motif(j),'g2-swatch')).join('');
    return `<div class="g2-night ${g.lit?'al-festival':''}">
      <div class="al-lights" aria-hidden="true">${repeat(13,i=>`<i style="left:${i*37%100}%;top:${i*19%94}%;animation-delay:-${i*.53}s"></i>`)}
      ${repeat(3,i=>pic('lamp','al-far'))}</div>${lantern(g.design,g.lit,true)}
      ${g.lit?`<div class="gm-flies" aria-hidden="true">${repeat(12,i=>{
        const a=i*2.4;
        return `<i style="--x:${Math.cos(a)*110}px;--y:${Math.sin(a)*117}px;--delay:${i*.05}s"></i>`;
      })}</div>`:''}
      <div class="g2-gallery">${last.map((d,i)=>button('copy'+i,t('اختر فانوسًا محفوظًا','Use saved lantern')+' '+num(i+1),lantern(d,true))).join('')}</div></div>
      ${message(g,g.lit?t('فانوسك جاهز!','Your lantern is ready!'):lampHint(g))}
      ${g.lit?primary('saveLamp',t('احفظ في المعرض','Save to gallery')):`<div class="g2-palette">${palette}</div>
      <div class="g2-palette">${stamps}${g.score===2?piece('candle',t('شمعة','Candle'),candle,'g2-swatch'):''}</div>`}`;
  }
  function paintPane(g,el,x){
    const r=el.getBoundingClientRect();
    const i=clamp(Math.floor(((x-r.left)/r.width-.2)*5),0,2);
    if(g.design.panels[i]===g.paint)return;
    g.design.panels[i]=g.paint;
    el.querySelectorAll('.v3-pane')[i].style.setProperty('--hue',hues[g.paint]+'deg');
    const pane=el.querySelectorAll('.v3-pane')[i];
    animate(pane.querySelector('img'),[{clipPath:'circle(0% at '+(28+22*i)+'% 60%)'},{clipPath:'circle(25% at '+(28+22*i)+'% 60%)'}],370);
    burst(x,r.top+r.height*.57);chain(g,true);
    sound('pop');
    if(!g.score){g.score=1;progress(g,one('.g2-progress'));one('.g2-hint').textContent=lampHint(g);}
  }
  document.addEventListener('pointerdown',e=>{
    const el=e.target.closest('[data-zone=lamp]');
    if(!el||!e.isPrimary||drag||blocked(G))return;
    if(G.lit){
      // A tap on either side nudges the hanging lamp in that direction.
      const d=e.clientX<center(el).x?-1:1;
      animate(el,{transform:[0,10,-6,3,0].map(a=>`rotate(${d*a}deg)`)},1120);
      sound('coin');
      for(const firefly of one('.gm-flies').children){
        const p=center(firefly);
        animate(firefly,{translate:['0 0',`${e.clientX-p.x}px ${e.clientY-p.y}px`,'0 0']},900);
      }
      return;
    }
    if(G.design.candle){
      G.lit=true;sound('sizzle');burst(e.clientX,e.clientY);render();return;
    }
    el.setPointerCapture(e.pointerId);paintPane(G,el,e.clientX);
  });
  document.addEventListener('pointermove',e=>{
    const el=e.target.closest('[data-zone=lamp]');
    if(el&&el.hasPointerCapture(e.pointerId)&&!blocked(G))paintPane(G,el,e.clientX);
  });
  function decorate(g,d){
    if(!g.score||g.lit||g.design.candle)return false;
    if(d.key==='candle'){
      g.design.candle=true;g.score=3;
    }else{
      const r=d.zone.r;
      const x=clamp(Math.round(100*(d.x-r.left)/r.width),14,86);
      const y=clamp(Math.round(100*(d.y-r.top)/r.height),19,87);
      g.design.stickers.push([+d.key[5],x,y]);
      if(g.design.stickers.length>12)g.design.stickers.shift();
      g.score=2;
    }
    sound('pop');render();
    const item=one(d.key==='candle'?'.g2-night>[data-zone] .v3-candle':'.g2-night>[data-zone] span:last-child');
    animate(item,{transform:['scale(.4) rotate(-80deg)','scale(1.27) rotate(12deg)','scale(1)']},450);
    return true;
  }
  function actLantern(g,v){
    if(v==='saveLamp'&&g.lit){
      g.waiting=true;
      const lamp=one('[data-zone=lamp]');
      const p=center(lamp);
      burst(p.x,p.y);sound('whoosh');
      animate(lamp,{transform:['none','translateY(20px) scale(.9)','translateY(-260px) scale(.28)'],opacity:[1,1,0]},810);
      S.lanterns=[g.design,...gallery()].slice(0,5);save();
      return later(g,()=>finish(g),reduced.matches?0:775);
    }
    if(v.startsWith('paint')){
      g.paint=+v[5];g.design.candle=false;g.score=Math.min(2,g.score);
    }else if(v.startsWith('copy')){
      g.design=gallery()[+v[4]];g.design.candle=g.lit=false;g.score=2;
    }
    sfx('tap');render();
  }


  function washChoices(g) {
    const others=shuffle(washing.map((_,i)=>i).filter(i=>i!==g.score));
    g.choices=shuffle([g.score,...others.slice(0,gk('wudu',1+g.level))]);
  }
  function washLine(i) { return t(washing[i][3],washing[i][4]); }
  function washPic(key) {
    const useHijab = S.child.gender === 'girl' && (key === 'face' || key === 'head');
    return pic(useHijab ? key + '-girl' : key);
  }
  function bead(x,y,dx,rise){
    const dot=document.createElement('i');
    dot.className='gm-dew';
    dot.style.left=x+'px';dot.style.top=y+'px';
    document.body.append(dot);
    const splash=animate(dot,[
      {transform:'scale(.42)'},
      {transform:`translate(${dx*.67}px,${-rise}px) rotate(45deg)`,offset:.38},
      {transform:`translate(${dx}px,58px) scale(.54,1.2)`,opacity:0}
    ],dx?600:350);
    if(splash)splash.onfinish=()=>dot.remove();else dot.remove();
  }
  function rinse(g,key,el){
    if(g.waiting)return;
    sound('splash');g.waiting=true;
    const goal=one('.g2-track .now'),from=center(el),to=center(goal);
    el.classList.add('al-rinse');
    if(!reduced.matches){
      const spray=key==='head'||key==='ears'?24:64;
      for(let i=-4;i<=4;i++)bead(from.x,from.y,i*spray*.25,spray*(1.35-Math.abs(i)*.17));
    }
    const wave=document.createElement('div');wave.className='al-basin';
    wave.innerHTML=repeat(8,i=>`<i style="left:${i*12+4}%;animation-delay:${i*.04}s"></i>`);
    el.append(wave);
    const im=el.querySelector('img');
    animate(im,{transform:['none','rotate(9deg) translateY(-4px)','rotate(-8deg)','none']},470);
    later(g,()=>{
      animate(im,{transform:['none',`translate(${to.x-from.x}px,${to.y-from.y+14}px) scale(.32)`]},315);
      el.classList.add('al-to-track');bounce(goal);
    },390);
    later(g,()=>{g.waiting=false;actWudu(g,key)},reduced.matches?140:704);
  }
  function wudu(g) {
    const help=g.score<g.total&&(!g.level||g.msg);
    const steps=washing.map(([key,a,e],i)=>`<span class="${i===g.score?'now':''}">
      ${i<g.score?washPic(key):num(i+1)}</span>`).join('');
    if(g.waiting) return `<div class="g2-water">${washPic('feet')}<strong>${washLine(7)}</strong><div class="g2-track">${steps}</div></div>`;
    const choices=g.choices.map(i=>{
      const [key,a,e]=washing[i];
      return `<button class="g2-step" data-zone="${key}" data-a="g" data-v="${key}">${washPic(key)}${t(a,e)}</button>`;
    }).join('');
    return `<div class="g2-water">
      <div class="al-fountain" aria-hidden="true">${repeat(3,i=>`<i style="animation-delay:-${i*.54}s"></i>`)}</div>
      <div class="v3-source">${g.score?washPic(washing[g.score-1][0]):''}
        ${piece('water',t('قطرة ماء','Water drop'),pic('drop'),'v3-drop')}</div>
      <strong>${t('اسحب قطرة الماء إلى الصورة','Drag the drop to the picture')}</strong>
      <div class="g2-track">${steps}</div></div>
      <div class="g2-question">${speakBtn()}${message(g,help?washLine(g.score):g.score?t('ما الخطوة التالية؟','What comes next?'):t('بماذا نبدأ؟','What comes first?'))}</div>
      <div class="g2-steps">${choices}</div>`;
  }
  function nextLetters(g) {
    const alphabet=S.lang==='ar'?AR:EN;
    const pool=shuffle(alphabet.map((_,i)=>i).slice(0,Math.min(alphabet.length,gk('pool',[8,16,99][g.level]))));
    g.target=pool.find(i=>i!==g.target);
    g.letters=shuffle([g.target,...pool.filter(i=>i!==g.target).slice(0,gk('balN',g.level+1))]);
  }
  const letterName = i => S.lang==='ar'?LN[i]:EN[i];
  const letter = i => S.lang==='ar'?AR[i]:EN[i];
  function balloons(g) {
    return `<div class="g2-question">${speakBtn()}
        ${message(g,t('فرقع بالون حرف','Pop the letter'))}<b>${letter(g.target)}</b></div>
      <div class="g2-sky" style="--speed:${gk('sky',11-2*g.level)}s">
        <div class="al-skyline" aria-hidden="true"><div class="al-gulls"><i></i><i></i></div>
          <i class="al-cloud"></i><i class="al-cloud"></i>
          <div class="al-rainbow"></div>${art('mascot','al-pilot')}
          <div class="al-tally">${repeat(g.total,i=>`<i class="${i<g.score?'al-lit':''}"></i>`)}</div>
        </div><div class="v3-combo"></div>${g.letters.map((n,i)=>button(n,letterName(n),
          `<span style="--tone:${[0,145,224,67][(i+g.score)%4]}deg">${pic('balloon')}<b>${letter(n)}</b></span>`,
          'g2-float')).join('')}
      </div>`;
  }
  function prompt(g) {
    if (g.id==='balloons') return t('أين حرف '+letterName(g.target)+'؟','Find '+letterName(g.target));
    if (g.id==='wudu') return washLine(Math.min(g.score,7));
    return t(g.entry[3],g.entry[4]);
  }
  function speak(g) {
    if (!g.over && !timeUp && !S.mute) say(prompt(g));
  }

  const originalNew=newGame, originalAction=gameAct, originalView=vGame;
  const originalRender=render, originalTip=tip;
  const games={ice:kitchen,juice:kitchen,lantern:workshop,wudu,balloons};
  // Legacy streaks are appended to body by a private callback, sometimes
  // after render. Keep the counter but localize the English banner.
  const streaks=new MutationObserver(records=>{
    for(const record of records)for(const el of record.addedNodes){
      if(!el.classList?.contains('g20tst'))continue;
      if(!G||G.over||V.v!=='game')el.remove();
      else if(S.lang==='en')el.textContent=el.textContent.replace(/^.*?(?=[0-9])/, '★ ');
    }
  });
  newGame=function(id) {
    document.querySelectorAll('.cheer,.conf,.g20tst,.g20fx').forEach(el=>el.remove());
    const entry=additions.find(a=>a[0]===id);
    if (!entry) {
      originalNew(id);
      G.misses=0;
      if(['seq','count','next'].includes(id)) G.busy=true;
      G.total=id==='pairs'?G.cards.length/2:id==='seq'?gk('seq',[4,6,8][lvl()]):id==='arun'?10:gk('rounds',8);
      return;
    }
    // Busy suppresses the six-second board redraw, which would restart moving targets.
    const g=G={id,entry,level:lvl(),score:0,misses:0,busy:true,tick:0,msg:'',round:0};
    if (id==='ice'||id==='juice') recipe(g);
    if (id==='wudu') { g.total=washing.length; washChoices(g); }
    if (id==='lantern') { g.total=4; g.design=blankLamp();g.paint=1; }
    if (id==='balloons') { g.total=gk('bal',[4,6,8][g.level]); nextLetters(g); }
    later(g,()=>{ if(!g.score) speak(g); },300);
  };
  tip=function(){
    if (V.v==='game' && G && (G.entry||G.over||['pairs','odd','seq','count','next','afoot','abask','arun'].includes(G.id))) return null;
    return originalTip();
  };
  function finish(g) {
    g.over=true;
    g.score=g.total;
    render();
    cheer(t('ما شاء الله!','Wonderful!'),true);
  }
  function retry(g,text) {
    g.misses++;
    g.msg=text||t('جرّب من جديد','Try again');
    sfx('no');
    render();
  }
  function advance(g,key) {
    g.score++;sfx('ok');
    if(g.customers&&one('.al-work')){
      prepare(g,key);progress(g,one('.g2-progress'));
    }else render();
  }
  function actWudu(g,v) {
    if(g.score>=washing.length)return;
    if (washing[g.score][0]!==v) {
      retry(g,washLine(g.score)); speak(g); return;
    }
    chain(g,true);say(washLine(g.score));
    g.score++;
    if (g.score===g.total) {
      g.waiting=true;
      sfx('ok');
      render();
      later(g,()=>finish(g),2600);
    } else {
      washChoices(g); sfx('ok'); render();
    }
  }
  function catchLetter(x,y,end){
    if(reduced.matches)return;
    const bird=document.createElement('div');
    bird.className='gm-swift';
    bird.setAttribute('aria-hidden','true');
    bird.innerHTML=`<svg viewBox="0 0 70 58">
      <path fill="#247cc3" d="M16 32L0 21L4 40L21 43"/>
      <ellipse fill="#19bfdf" cx="33" cy="34" rx="24" ry="19"/>
      <ellipse fill="#fff5d2" cx="38" cy="40" rx="16" ry="12"/>
      <circle fill="#47dcf2" cx="45" cy="21" r="18"/>
      <path fill="#ff982e" d="M58 22Q66 19 70 25L59 29Z"/>
      <circle cx="50" cy="19" r="6" fill="#133057"/><circle cx="52" cy="17" r="2.3" fill="white"/>
      <ellipse fill="#ff8886" cx="44" cy="27" rx="5" ry="3"/>
      <path class="gm-wing" fill="#3489df" d="M35 30Q3 2 6 26T35 36Z"/></svg>`;
    bird.style.left=x-77+'px';bird.style.top=y-41+'px';
    document.body.append(bird);
    const dx=end.x-x,dy=end.y-y;
    const fly=animate(bird,{transform:['translate(-95px,75px) rotate(-25deg)','translate(0,-25px)',`translate(${dx}px,${dy}px) scale(.75)`,`translate(${dx+58}px,${dy-65}px) scale(.6)`],opacity:[0,1,1,0]},790);
    fly.onfinish=()=>bird.remove();
  }
  function pop(g,v) {
    const b=one(`.g2-float[data-v="${v}"]`);
    if(!b)return;
    const combo=one('.v3-combo');
    if(+v!==g.target){
      g.streak=0;g.misses++;sfx('no');speak(g);wobble(b.firstElementChild);
      combo.textContent='';one('.g2-hint').textContent=t('جرّب مرة أخرى','Try again');return;
    }
    const {x,y}=center(b);
    const slot=one('.al-tally').children[g.score],end=center(slot);
    const token=document.createElement('strong');token.className='al-letter';
    token.textContent=letter(g.target);token.style.left=x+'px';token.style.top=y+'px';
    document.body.append(token);
    catchLetter(x,y,end);
    const flight=animate(token,{transform:['scale(1.35)','translateY(-27px) scale(1.5)',`translate(${end.x-x}px,${end.y-y}px) scale(.35)`]},528);
    if(flight)flight.onfinish=()=>token.remove();else token.remove();
    later(g,()=>{slot.classList.add('al-lit');bounce(slot);bounce(one('.al-pilot'));sound('coin')},400);
    burst(x,y);sound('pop');b.classList.add('pop');g.waiting=true;
    g.streak=(g.streak||0)+1;
    if(g.streak>1){
      combo.textContent='★ × '+num(g.streak);bounce(combo);sfx('ok');
    }
    say(letterName(g.target));
    later(g,()=>{
      g.waiting=false;
      if(++g.score===g.total)return finish(g);
      const old=g.target;
      // Replace only the popped balloon. Other lanes keep their flight and letters.
      const pool=(S.lang==='ar'?AR:EN).map((_,i)=>i).slice(0,gk('pool',[8,16,30][g.level]));
      const index=g.letters.indexOf(old);
      g.letters[index]=pick(pool.filter(n=>!g.letters.includes(n)));
      g.target=pick(g.letters);
      bounce(one('.g2-question b'));
      const lane=one(`.g2-float[data-v="${v}"]`);
      if(!lane)return;
      const n=g.letters[index];
      lane.dataset.v=n;lane.querySelector('b').textContent=letter(n);lane.setAttribute('aria-label',letterName(n));
      lane.classList.remove('pop');lane.style.animationDelay='0s';
      lane.getAnimations().forEach(a=>{a.currentTime=0;});
      progress(g,one('.g2-progress'));
      one('.g2-question b').textContent=letter(g.target);
      one('.g2-hint').textContent=t('فرقع بالون حرف','Pop the letter');
      const round=g.score;
      later(g,()=>{if(round===g.score&&!g.waiting)speak(g);},400);
    },590);
  }

  gameAct=function(v) {
    const g=G;
    if (!g||g.over||timeUp||!isHere(g)||g.waiting) return;
    if (!g.entry) {
      if (g.lock || (g.busy && (g.id==='seq'||g.id==='pairs'))) return;
      if(g.id==='count'&&g.packed.length!==g.n)return;
      if(g.id==='odd'&&+v===g.ans&&!g.popping){
        const item=one(`.gplay .gcard[data-v="${v}"]`);
        const {x,y}=center(item);
        burst(x,y);sound('pop');g.waiting=true;
        item.classList.add('al-bloom');
        one('.gm-swarm').querySelectorAll('i').forEach((bee,i)=>{
          const p=center(bee),dx=(x-p.x)*(i?-1:1),dy=y-p.y;
          animate(bee,{transform:['none',`translate(${dx*.52}px,${dy*.48-22}px) rotate(-25deg)`,
            `translate(${dx+(i?21:-21)}px,${dy-12}px) rotate(12deg)`],opacity:[1,1,.87]},560);
        });
        floatUp(item,'★');
        animate(item,{transform:['scale(1)','scale(1.24) rotate(9deg)','scale(.12)'],opacity:[1,1,0]},540);
        later(g,()=>{g.waiting=false;g.popping=true;gameAct(v);g.popping=false;},527);return;
      }
      const before=g.score;
      const wrongSeq=g.id==='seq'&&+v!==g.seq[g.pos];
      if (g.arc) g.msg='';
      originalAction(v);
      if (!isHere(g)) return;
      if(!g.over&&g.score>before){
        chain(g,true);floatUp(one('.gmsc'),'★');
      }
      if(g.id==='seq')lightShow(g);
      if(g.id==='odd'&&g.msg)wobble(one(`.gcard[data-v='${v}']`));
      const missed=g.id==='seq'?wrongSeq:g.id==='pairs'?g.busy:!!g.msg;
      if (g.id!=='arun' && g.score===before && missed){g.misses++;chain(g,false)}
      if (g.id==='seq'&&(before!==g.score||wrongSeq)&&!g.over) g.busy=true;
      const target=$('app').querySelector(`.gplay [data-a=g][data-v="${v}"]`);
      if (target && !g.over && !g.arc && !['seq','pairs','odd'].includes(g.id)) {
        target.classList.add(missed?'g2-nudge':'g2-press');
      }
      return;
    }
    g.msg='';
    if(v==='speak') return speak(g);

    if(g.id==='lantern') actLantern(g,v);
    if(g.id==='wudu'){
      if(washing[g.score]?.[0]===v)rinse(g,v,one(`[data-zone="${v}"]`));
      else {chain(g,false);actWudu(g,v)}
    }
    if(g.id==='balloons') pop(g,v);
  };

  const shellArt=`<svg viewBox="0 0 80 80" aria-hidden="true">
    <path fill="#f38384" d="M23 62Q-4 41 10 29Q10 17 22 18Q29 6 40 13Q54 6 59 18Q74 17 71 32Q84 44 55 62L57 70H22Z"/>
    ${repeat(5,i=>`<ellipse fill="${i%2?'#ffb8a4':'#ffdcc0'}" cx="40" cy="37" rx="9" ry="25" transform="rotate(${i*21-42} 40 60)"/>`)}
    <ellipse cx="40" cy="60" rx="18" ry="6" fill="#c44266"/><circle cx="40" cy="51" r="11" fill="#ffe6a1"/><circle cx="37" cy="48" r="6" fill="white"/></svg>`;
  // Follow the original playback clock so sound, flashes and the child's turn agree.
  function lightShow(g){
    const pads=one('.pads'),label=one('.v3-instruction');
    if(!pads||!label||g.over)return;
    pads.classList.toggle('al-repeat',!g.busy);
    label.textContent=g.busy?t('راقب الأضواء','Watch the lights'):t('دورك! كرّر الترتيب','Your turn! Repeat the pattern');
    one('.al-sequence')?.querySelectorAll(':scope > i').forEach((el,i)=>el.classList.toggle('al-earned',i<g.pos));
    const lit=pads.querySelector('.lit');
    if(lit){bounce(lit.firstElementChild);bounce(one('.gmsc'))}
  }
  const oldLight=lightPad;
  lightPad=function(){
    oldLight();
    if(G?.id!=='seq'||!isHere(G)||timeUp)return;
    lightShow(G);
    const pad=one('.pads .lit');
    if(!pad||G.lit<0)return;
    sound('pad'+G.lit);
    if(reduced.matches)return;
    const row=one('.al-sequence'),spots=row.children;
    if(G.busy)G.demoStep=((G.demoStep??-1)+1)%spots.length;
    else G.demoStep=-1;
    const spot=spots[G.busy?G.demoStep:G.pos];
    if(!spot)return;
    const from=center(pad),to=center(spot),dx=from.x-to.x,dy=from.y-to.y;
    const star=document.createElement('i');star.className='gm-note-star';
    spot.append(star);
    const flight=animate(star,{transform:[`translate(${dx}px,${dy}px) rotate(-90deg) scale(1.8)`,`translate(${dx*.44+26}px,${dy*.37}px) rotate(-25deg) scale(1.38)`,'none']},G.busy?430:235);
    flight.onfinish=()=>star.remove();
  };
  function legacyBoard(g,board){
    const all=s=>[...board.querySelectorAll(s)];
    const hint=text=>board.insertAdjacentHTML('afterbegin',`<p class="v3-instruction">${text}</p>`);
    const swipable=(el,key)=>{
      el.dataset.piece=key;el.dataset.swipe='';el.removeAttribute('data-a');
    };
    board.classList.add('v3-'+g.id);
    if(g.id==='pairs'){
      hint(t('اعثر على كلّ زوج','Find every matching pair'));
      board.insertAdjacentHTML('afterbegin',`<div class="al-reef" aria-hidden="true">${repeat(14,i=>`<i style="left:${i*7}%;animation-delay:-${i*.59}s"></i>`)}</div>`);
      const open=[];
      all('.gcard').forEach((el,i)=>{
        const card=g.cards[i];
        const visible=card.done||g.open.includes(i);
        if(visible)open.push(i);
        el.setAttribute('aria-label',t('بطاقة ','Card ')+num(i+1));
        // Render one face at a time. Flattened 3D layers on WebKit can show both.
        el.innerHTML=`<span class="al-shell">${visible?shp(card.k,card.c):shellArt}</span>`;
        if(card.done)el.insertAdjacentHTML('beforeend','<i class="gm-pearl" aria-hidden="true"></i>');
        if(!g.shown)animate(el,{opacity:[0,1],transform:['translateY(36px) rotate(-12deg)','none']},220+i*32);
        if(card.done&&g.shown&&!g.matched?.includes(i)){
          const {x,y}=center(el);burst(x,y,true);el.classList.add('al-found');
        }
        if(g.shown&&visible!==g.shown.includes(i)){
          // Hinge the shell at its base. Keep the shape on a flat layer on iOS.
          if(visible&&!reduced.matches){
            el.insertAdjacentHTML('beforeend',`<span class="al-shell gm-lid">${shellArt}</span>`);
            animate(el.firstChild,{transform:['scale(.25)','scale(1.1)','scale(1)'],opacity:[0,1,1]},365);
            sound('pop');
          }else if(!visible)el.firstChild.classList.add('gm-close');
        }
      });
      g.shown=open;g.matched=open.filter(i=>g.cards[i].done);
    }
    if(g.id==='odd'){
      hint(t('المس الشكل المختلف','Tap the odd one out'));
      board.insertAdjacentHTML('afterbegin','<i class="al-butter"></i><i class="al-cloud"></i><div class="gm-swarm" aria-hidden="true"><i><b></b></i><i><b></b></i></div>');
      all('.gcard').forEach((card,i)=>{
        card.style.setProperty('--delay',(-i*.54)+'s');
        card.insertAdjacentHTML('afterbegin','<i class="al-petals"></i>');
        if(!g.msg)animate(card,{transform:['translateY(26px) scale(.42)','scale(1.08)','none'],opacity:[0,1,1]},260+i*28);
      });
    }
    if(g.id==='seq'){
      g.demoStep=-1;
      hint(t('راقب الأضواء','Watch the lights'));
      board.insertAdjacentHTML('afterbegin',`<div class="al-lights">${repeat(12,i=>`<i style="left:${i*8}%;top:${i*43%100}%;animation-delay:-${i*.35}s"></i>`)}</div>`);
      one('.pads').insertAdjacentHTML('beforebegin',`<div class="al-sequence">${repeat(g.seq.length,()=>'<i></i>')}</div>`);
      all('.pad').forEach((el,i)=>{
        el.innerHTML=[art('badge-star'),art('badge-crescent'),motif(3),motif(2)][i];
        el.style.setProperty('--color',el.style.backgroundColor);
      });
      lightShow(g);
    }
    if(g.id==='count'){
      if(g.binRound!==g.round){g.binRound=g.round;g.packed=[];}
      const area=one('.gplay .shapes');
      const label=t('اسحب الأشكال إلى السلّة','Drag the shapes into the basket');
      hint(label);
      area.innerHTML=Array.from({length:g.n},(_,i)=>piece(i,label,shp(g.k,g.c),'v3-token'+(g.packed.includes(i)?' packed':''))).join('');
      area.insertAdjacentHTML('afterend',`<div data-zone="basket" class="v3-basket"><div class="al-stack"></div><b>${num(g.packed.length)}</b></div>`);
      board.insertAdjacentHTML('afterbegin',`<div class="al-picnic">${pic(g.round%2?'panda':'cat')}</div><i class="al-cloud"></i>`);
      g.packed.forEach((_,i)=>packItem(g,i));
      const basket=one('.v3-basket');
      basket.setAttribute('role','button');basket.tabIndex=0;
      basket.setAttribute('aria-label',t('عُدّ الأشكال مرة أخرى','Count again'));
      basket.insertAdjacentHTML('beforeend','<i class="gm-again" aria-hidden="true">↻</i>');
      const recount=()=>{
        if(blocked(g)||!g.packed.length)return;
        const tiles=[...basket.querySelectorAll('.al-stack i')];
        const turn=++g.recount;
        tiles.forEach((tile,i)=>later(g,()=>{
          if(!tile.isConnected||blocked(g)||g.recount!==turn)return;
          basket.querySelector('b').textContent=num(i+1);
          tile.classList.add('gm-counting');
          setTimeout(()=>tile.classList.remove('gm-counting'),540);
          bounce(tile);say(num(i+1));
        },i*760));
      };
      g.recount=0;
      basket.addEventListener('click',recount);
      basket.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();recount()}});

      // A touch immediately after a drag may have no compatibility click.
      for(const b of all('[data-a=g]')){
        // Suppress the delayed compatibility click on the next round or result.
        b.addEventListener('touchend',e=>e.preventDefault(),{passive:false});
        b.addEventListener('pointerup',e=>{
          if(e.isPrimary&&e.pointerType==='touch'&&!b.disabled&&!blocked(g)){
            e.preventDefault();
            b.removeAttribute('data-a');
            g.waiting=true;bounce(b);
            later(g,()=>{g.waiting=false;gameAct(b.dataset.v)},180);
          }
        });
      }
      enableCount(g);
    }
    if(g.id==='next'){
      hint(t('اسحب الشكل الناقص إلى الفراغ','Drag the next shape into the gap'));
      const train=one('.gplay .shapes');
      train.querySelector('b').dataset.zone='gap';
      train.querySelectorAll('svg').forEach((shape,i)=>{
        const wagon=document.createElement('i');
        wagon.style.setProperty('--wheel',i*.075+'s');
        shape.before(wagon);wagon.append(shape);
      });
      train.insertAdjacentHTML('beforebegin',`<div class="al-rail" aria-hidden="true">
        <div class="al-engine">${pic('cat')}<b></b><i></i><i></i><u></u><u></u><u></u></div></div>`);
      const engine=one('.al-engine');
      engine.parentElement.removeAttribute('aria-hidden');
      engine.setAttribute('role','button');engine.tabIndex=0;
      engine.setAttribute('aria-label',t('كرّر النمط','Replay the pattern'));
      const whistle=()=>{
        if(blocked(g))return;
        const turn=g.whistle=(g.whistle||0)+1;
        sound('toot');bounce(engine.querySelector('img'));
        all('.shapes i').forEach((wagon,i)=>later(g,()=>{
          if(!wagon.isConnected||blocked(g)||g.whistle!==turn)return;
          sound('pop');bounce(wagon);
          wagon.classList.add('gm-point');
          setTimeout(()=>wagon.classList.remove('gm-point'),355);
        },i*370));
      };
      engine.addEventListener('click',whistle);
      engine.addEventListener('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();whistle()}});
      for(const el of all('.gcard')){
        el.dataset.piece=el.dataset.v;el.removeAttribute('data-a');
      }
    }
    if(g.id==='afoot'){
      hint(t('اسحب الكرة نحو الإجابة','Swipe the ball at the answer'));
      const ball=one('.mgobj'),keeper=one('.keeper');
      swipable(ball,'kick');
      one('.goal').insertAdjacentHTML('beforebegin',`<div class="al-fans" aria-hidden="true">${repeat(8,i=>`<span style="--delay:${i*28}ms">${pic(i%2?'cat':'panda')}<i></i></span>`)}</div>`);
      ball.style.transform='none';
      keeper.innerHTML=art(S.child.gender==='girl'?'girl':'boy');
      keeper.style.cssText='left:33.33%;display:flex';
      if(g.pick>=0)shotArc(g,ball,g.pick);
    }
    if(g.id==='abask'){
      hint(t('ارمِ الكرة الصحيحة نحو السلّة','Flick the right ball into the hoop'));
      const rim=one('.hoop');
      rim.innerHTML=`<rect x="7" y="3" width="106" height="58" rx="10" fill="#e1f6ff" stroke="#ec4c53" stroke-width="5"/>
        <rect x="39" y="22" width="42" height="35" fill="white" stroke="#388acf" stroke-width="3"/>
        <g class="al-net" stroke="white" fill="none" stroke-width="2">
        <path d="M31 58L42 87H78L89 58M35 69H85M38 78H82M35 59L61 87L85 58M48 59L73 87L87 67M33 67L48 87L72 59M60 59L82 80M60 59L38 80"/></g>
        <ellipse cx="60" cy="58" rx="31" ry="7" fill="#7c372a88" stroke="#ff8927" stroke-width="6"/>`;
      rim.insertAdjacentHTML('beforebegin',`<div class="al-city" aria-hidden="true">${repeat(10,i=>`<i style="height:${24+i*49%75}%"></i>`)}</div>`);
      rim.insertAdjacentHTML('beforebegin',`<div class="gm-stands" aria-hidden="true">
        ${repeat(2,side=>`<div>${repeat(3,i=>pic((side+i)%2?'panda':'cat'))}<b>${repeat(5,()=>'<i></i>')}</b></div>`)}
      </div>`);
      all('.bb').forEach((el,i)=>{
        el.style.transform='none';swipable(el,'throw');
        if(g.pick===-1)el.classList.add('al-dribble');
        if(i===g.pick)shotArc(g,el,i);
      });
    }
    if(g.id==='arun'){
      swipable($('runc'),'run');
      hint(t('المس للقفز • اسحب للجانب أو للأسفل','Tap to jump • Swipe sideways or down'));
    }
  }
  function packItem(g,index,origin){
    const bin=one('.al-stack'),tile=document.createElement('i');
    tile.innerHTML=shp(g.k,g.c);
    tile.style.left=(index%5)*29+'px';
    tile.style.bottom=Math.floor(index/5)*15+'px';
    bin.append(tile);
    if(!origin)return;
    const end=center(tile),dx=origin.x-end.x,dy=origin.y-end.y;
    animate(tile,{transform:[`translate(${dx}px,${dy}px) scale(1.28)`,`translate(${dx*.42}px,${dy*.6-38}px) rotate(44deg)`,'translateY(6px) scale(1.2,.74)','none']},385);
    bounce(one('.v3-basket b'));
    const buddy=one('.al-picnic img');
    animate(buddy,{transform:['none','translateY(-15px) rotate(9deg)','scaleY(.92)','none']},510);
    bin.querySelectorAll('i').forEach((other,i)=>{
      if(i!==index)animate(other,[{transform:'none',offset:.5},{transform:'translateY(-10px) rotate(10deg)'},{transform:'none'}],460+i*18);
    });
    if(g.n===index+1){floatUp(one('.al-picnic'));sound('coin')}
  }
  function enableCount(g){
    const complete=g.packed.length===g.n;
    one('.v3-basket b').textContent=num(g.packed.length);
    if(complete)one('.v3-instruction').textContent=t('كم شكلًا في السلّة؟','How many in the basket?');
    for(const b of $('app').querySelectorAll('.gplay [data-a=g]'))b.disabled=!complete;
  }
  function puzzleDrop(g,d){
    const i=+d.key;
    if(g.id==='count'){
      if(g.packed.includes(i))return false;
      const start=center(d.source);
      g.recount++;g.packed.push(i);d.source.classList.add('packed');enableCount(g);
      packItem(g,g.packed.length-1,start);
      sound('pop');say(num(g.packed.length));
      return true;
    }
    const ok=g.opts[i]===g.ansItem;
    if(!ok){g.misses++;wobble(d.zone.el);return false;}
    const o=g.opts[i];
    d.zone.el.innerHTML=shp(o.k,o.c);sound('pop');
    const train=one('.v3-next');
    train.classList.add('al-go');
    sound('toot');
    train.querySelectorAll('.shapes i').forEach((wagon,i)=>animate(wagon,
      [{transform:'none',offset:i*.085},{transform:'translateY(-12px) rotate(6deg)'},{transform:'none'}],465));
    later(g,()=>sound('whoosh'),230);
    g.waiting=true;later(g,()=>{g.waiting=false;gameAct(d.key)},917);
    return true;
  }
  function kickLane(d){
    const dx=d.x-d.x0,dy=d.y0-d.y,r=d.goal;
    const aim=d.x0+dx*clamp((d.y0-r.top-r.height/2)/Math.max(1,dy),1,3);
    return clamp(Math.floor(3*(aim-r.left)/r.width),0,2);
  }
  // Measure once on touch down. The preview and the kick share the same lane math.
  function aimStart(d){
    if(d.g.lock)return;
    d.source.classList.add('al-gripped');sound('pop');
    const foot=d.key==='kick';
    d.goal=one(foot?'.goal':'.hoop').getBoundingClientRect();
    d.targets=foot?Array.from(one('.goal').querySelectorAll('.gz')):[one('.hoop')];
    d.points=d.targets.map(center);d.startPos=center(d.source);
    d.aim=document.createElement('div');d.aim.className='al-aim';
    d.aim.innerHTML='<i></i>'.repeat(9);
    document.body.append(d.aim);
  }
  function aimMove(d){
    const foot=d.key==='kick',lane=foot?kickLane(d):0;
    if(d.lane===lane)return;
    d.lane=lane;
    if(foot){
      const stand=one('.al-fans');
      stand.style.setProperty('--lean',(lane-1)*11+'deg');
      animate(one('.keeper img'),{transform:['none',`translateX(${(lane-1)*22}%) rotate(${(lane-1)*12}deg)`,'none']},440);
    }
    d.targets.forEach((el,i)=>el.classList.toggle('al-aimed',lane===i));
    if(!foot)one('.gm-stands').classList.add('gm-watch');
    const from=d.startPos,to=d.points[lane];
    Array.from(d.aim.children).forEach((dot,i)=>{
      const f=(i+1)/10;
      dot.style.transform=`translate3d(${from.x+(to.x-from.x)*f}px,${from.y+(to.y+(foot?24:17)-from.y)*f-(foot?184:468)*f*(1-f)}px,0) scale(${1.2-.6*f})`;
    });
  }
  function shotArc(g,ball,index){
    const foot=g.id==='afoot',hit=index===g.q.a;
    const goal=foot?one(`.gz[data-v="${index}"]`):one('.hoop');
    const start=center(ball),end=center(goal);
    const dx=end.x-start.x,dy=end.y-start.y+(foot?24:17);
    const arc=[];
    for(let k=0;k<=20;k++){
      const f=k/20;
      const x=dx*f,y=dy*f-4*(foot?46:117)*f*(1-f);
      arc.push(`translate3d(${x}px,${y}px,0) scale(${1-.6*f}) rotate(${f*360}deg)`);
    }
    if(!hit)arc.push(...arc.slice(0,-1).reverse());
    else if(!foot)arc.push(...[8,17,28,42,57,72].map(y=>`translate(${dx}px,${dy+y}px) scale(.39)`));
    ball.style.zIndex='3';
    ball.style.transform=arc.at(-1);
    const ms=hit?580:760;
    if(!reduced.matches)ball.animate({transform:arc},{duration:ms,easing:'linear'});
    if(foot){
      const keeper=one('.keeper');
      const offset=hit?(index===0?1:-1):index-1;
      animate(keeper,{transform:['translateX(0)',`translateX(${100*offset}%) rotate(${offset*32}deg)`,'translateX(0)']},800);
    }
    later(g,()=>{
      if(!ball.isConnected)return;
      if(hit){
        burst(end.x,end.y);bounce(goal);
        if(foot){
          one('.al-fans')?.classList.add('al-roar');
          floatUp(one('.keeper'),'★');
          animate(one('.goal'),{transform:['none','scale(1.06,.93)','none']},380);
        }else{
          sfx('swish');floatUp(goal,'★');
          one('.gm-stands').classList.add('gm-swish');
          for(const bank of one('.gm-stands').children){
            const fan=bank.children[1];
            floatUp(fan);
            bounce(fan);
          }
          animate(one('.al-net'),{transform:['none','scale(.71,1.48) rotate(5deg)','scale(1.2,.8)','none']},390);
        }
      }
      else {
        sound('boing');
        if(foot)bounce(one('.keeper img'));
        else for(const bank of one('.gm-stands').children)wobble(bank);
      }
    },460);
    if(!hit){g.waiting=true;later(g,()=>{g.waiting=false;g.pick=-1},ms)}
  }
  function swipe(d){
    const g=d.g,dx=d.x-d.x0,dy=d.y-d.y0;
    if(g.lock||g.waiting)return;
    if(d.key==='run'){
      const R=g.R;
      if(Math.abs(dx)>20&&Math.abs(dx)>Math.abs(dy))return gameAct(dx>0?'R':'L');
      if(Math.abs(dy)<18){
        const r=d.source.getBoundingClientRect();
        const lane=clamp(Math.floor((d.x-r.left)/r.width*3),0,2);
        if(lane!==R.lane){R.lane=lane;sfx('whoosh');return}
      }
      R.action=dy>18?'slide':'jump';R.actionAt=performance.now();
      sound(dy>18?'whoosh':'boing');return;
    }
    if(d.key==='throw'){
      if(dy<-20||Math.hypot(dx,dy)<10)gameAct(d.source.dataset.v);
      else wobble(d.source);
      return;
    }
    if(dy>-16){wobble(d.source);return}
    if(d.goal)gameAct(String(kickLane(d)));
  }
  // The old canvas touchend handler would otherwise move the runner a second time.
  document.addEventListener('touchstart',e=>{
    if(e.target.matches('#runc[data-swipe]'))e.stopImmediatePropagation();
  },{capture:true,passive:true});
  document.addEventListener('click',e=>{
    if(e.target.closest('#runc[data-swipe]'))e.stopImmediatePropagation();
  },true);

  // Keep the three lanes, spawn rate, quiz cycle and ten-item goal of the original.
  // A floating garden in two cached layers, with the original three lane centres.
  function oval(c,x,y,w,h,color,angle=0){
    c.fillStyle=color;c.beginPath();c.ellipse(x,y,w,h,angle,0,Math.PI*2);c.fill();
  }
  function scenery(near){
    const strip=document.createElement('canvas');
    strip.width=360;strip.height=600;
    const c=strip.getContext('2d');
    for(const x of [6,354]){
      for(let j=0;j<3;j++){
        const y=46+200*j+(x===6?0:71);
        if(near){
          oval(c,x,y,43,35,'#58bbc7');
          oval(c,x,y-4,43,34,'#d0fcff');
          for(let i=0;i<4;i++){
            const dx=x+22*Math.sin(i*2.4),dy=y-9+17*Math.cos(i*2.4);
            oval(c,dx,dy,21,18,'#fff');
            oval(c,dx,dy+1,19,15,'#f4fdff');
          }
        }else{
          oval(c,x,y+18,68,42,'#2882c4');
          oval(c,x,y+12,65,40,'#844fa9');
          oval(c,x,y+2,67,36,'#139878');
          oval(c,x,y-4,66,34,'#95e569');
          for(let i=0;i<7;i++){
            const dx=x+39*Math.sin(i*2.4),dy=y-14+19*Math.cos(i*2.4);
            oval(c,dx,dy,19,18,'#19a990');
            oval(c,dx,dy-5,17,15,'#39d19a');
            oval(c,dx+3,dy-12,8,5,'#90ee80');
          }
          for(let i=0;i<10;i++){
            const dx=x+51*Math.sin(i*2.4),dy=y+18*Math.cos(i*2.4);
            for(let k=0;k<5;k++)oval(c,dx+4*Math.sin(k*1.257),dy+4*Math.cos(k*1.257),3,3,i%2?'#fff':'#ffb3cd');
            oval(c,dx,dy,3,3,'#ff9c1d');
          }
        }
      }
    }
    return strip;
  }
  function road(c,R){
    if(!R.layers){
      R.layers=[scenery(false),scenery(true)];
      R.sky=c.createLinearGradient(0,0,0,520);
      R.sky.addColorStop(0,'#3967d4');R.sky.addColorStop(.43,'#36adf7');R.sky.addColorStop(1,'#59e8ec');
    }
    c.fillStyle=R.sky;c.fillRect(0,0,360,520);
    const dist=reduced.matches?0:R.dist;
    R.layers.forEach((strip,i)=>{
      const y=(dist*(i?1.2:.52))%600;
      c.drawImage(strip,0,y-600);c.drawImage(strip,0,y);
    });
    c.fillStyle='#fff2';c.fillRect(27,0,306,520);
    c.fillStyle='#fffffd33';c.fillRect(R.px-49,0,98,520);
    c.strokeStyle='#ffffffa8';c.lineWidth=3;c.setLineDash([13,15]);
    c.lineDashOffset=-dist%28;
    for(const x of [129,231]){c.beginPath();c.moveTo(x,0);c.lineTo(x,520);c.stroke()}
    c.setLineDash([]);
    for(let i=0;i<14;i++){
      const y=(dist*.8+i*129)%520,x=38+(i*69)%284;
      oval(c,x,y,1.5,5,'#ffffffaa');oval(c,x,y,4,1.5,'#ffffffaa');
    }
  }
  // Keep the cheering balconies in the gutters, clear of the three quiz lanes.
  function balconies(c,R,ts){
    if(!R.fans)R.fans=['cat','panda'].map(id=>{
      const image=new Image();image.src='img/g/'+id+'.webp';return image;
    });
    const cheering=ts-R.flare<730;
    const lift=reduced.matches?0:cheering?Math.abs(Math.sin((ts-R.flare)/108))*16:0;
    R.fans.forEach((fan,i)=>{
      const y=208+127*i;
      c.save();c.translate(i?342:18,y);c.scale(i?-1:1,1);
      c.save();c.translate(3,-30-lift);
      c.rotate(reduced.matches?0:Math.sin(ts/(cheering?63:240))*.27);
      c.fillStyle='#9b5183';c.fillRect(-1,-31,3,34);
      c.fillStyle=cheering?'#ff4371':'#ffd741';c.beginPath();c.moveTo(0,-31);
      c.lineTo(21,-23);c.lineTo(0,-15);c.fill();c.restore();
      if(fan.naturalWidth)c.drawImage(fan,-19,-40-lift,40,40);
      oval(c,0,3,24,9,'#94c4ff');
      for(let j=-1;j<=1;j++)oval(c,j*13,j*j*3-3,11,7,'#fff');
      c.restore();
    });
  }
  function runner(c,R,ts){
    const p=clamp((ts-(R.actionAt||-1000))/620,0,1);
    const phase=reduced.matches?0:Math.sin(p*Math.PI);
    const jump=R.action==='jump'?phase:0,slide=R.action==='slide'?phase:0;
    const im=R.avatar||(R.avatar=avImg()),glide=reduced.matches?0:Math.sin(ts/147);
    c.save();c.translate(R.px,440);
    oval(c,0,43,34-10*jump,8,'#243b5433');
    const bank=clamp((78+102*R.lane-R.px)/300,-.27,.27);
    c.translate(0,-jump*85+slide*12-glide*4);c.rotate(bank-slide*.28);
    const cheer=!reduced.matches&&ts-R.flare<410?Math.sin((ts-R.flare)/410*Math.PI):0;
    c.scale(1+.09*slide+.09*cheer,1-.36*slide+.09*cheer);
    if(!reduced.matches){
      for(let i=0;i<10;i++){
        const d=(R.dist*.62+i*19)%94;
        oval(c,25*Math.sin(i*2.3+ts/270),39+d,4-d/29,6-d/21,i%2?'#ffffca':'#fdaedf');
      }
    }
    // Embroidered flying carpet, gold fringe and a round portrait window.
    for(let i=-3;i<=3;i++)oval(c,i*12,42+glide*2,3,9,'#ffcb47',i*.11);
    for(const [y,color,w] of [[37,'#7a3e9c',48],[33,'#ffbb32',49],[30,'#eb4879',44]])oval(c,0,y,w,12,color);
    for(const k of [-1,1]){
      oval(c,33*k,24,18,8,'#ffec85',k*-.48);
      oval(c,43*k,18,6,6,'#ffad21');
    }
    oval(c,0,-4,37,37,ts<R.hurt?'#ff576f':'#ffbf22');
    oval(c,0,-4,34,34,'white');
    c.beginPath();c.arc(0,-4,31,0,7);c.clip();
    if(im?.naturalWidth)c.drawImage(im,-34,-38,68,68);
    c.restore();
  }
  function flyingTile(c,item,x,ts){
    c.save();c.translate(x,item.y);
    const flap=reduced.matches?0:Math.sin(ts/100)*.32;
    for(const k of [-1,1]){
      oval(c,k*36,1,14,6,'#d6edff',k*(flap-.37));
      oval(c,k*36,-6,17,7,'#fff',k*(flap-.37));
    }
    c.fillStyle='#dc8821';c.beginPath();c.roundRect(-35,-29,70,70,17);c.fill();
    c.fillStyle='#ffcd45';c.beginPath();c.roundRect(-36,-36,72,72,17);c.fill();
    runDraw(c,item,0,0,31);
    c.restore();
  }

  runLoop=function(ts){
    const g=G;
    if(!g||g.id!=='arun'||!isHere(g)||g.over)return;
    const R=g.R,cv=$('runc');
    if(!cv||blocked(g)||document.hidden){
      R.last=0;requestAnimationFrame(runLoop);return;
    }
    const dt=Math.min(.05,R.last?(ts-R.last)/1000:0),speed=gk('run',150+lvl()*45);
    R.last=ts;R.dist=(R.dist||0)+dt*speed;R.sp-=dt;
    if(R.sp<=0){
      R.sp=1.15;
      R.items.push({lane:rnd(3),y:-40,tp:g.q.tp,i:Math.random()<.5?g.q.i:g.q.o[rnd(3)]});
    }
    const c=cv.getContext('2d');

    const goal=78+102*R.lane;
    R.px=R.px==null||reduced.matches?goal:R.px+(goal-R.px)*Math.min(1,dt*15);
    road(c,R);
    balconies(c,R,ts);
    for(const item of R.items){
      item.y+=speed*dt;
      const x=78+102*item.lane;
      if(Math.abs(item.y-442)<34&&item.lane===R.lane){
        item.hit=true;
        if(item.i===g.q.i&&item.tp===g.q.tp){
          g.score=++R.got;sfx('coin');chain(g,true);R.flare=ts;
          const rect=cv.getBoundingClientRect();
          burst(rect.left+x*rect.width/360,rect.top+item.y*rect.height/520);
          if(R.got%3===0&&R.got<10){g.q=quiz();say(t(...g.q.s))}
        }else if(ts-R.actionAt<620){
          R.flare=ts;sound('whoosh'); // Dodge a distractor by jumping or sliding.
        }else{
          R.lives--;chain(g,false);R.hurt=ts+480;sfx('no');
        }
        continue;
      }
      flyingTile(c,item,x,ts);
    }
    R.items=R.items.filter(i=>!i.hit&&i.y<560);
    runner(c,R,ts);
    if(!reduced.matches&&ts-R.flare<420){
      const u=(ts-R.flare)/420;
      c.save();c.globalAlpha=1-u;c.strokeStyle='#fffd82';c.lineWidth=6;
      c.beginPath();c.arc(R.px,438,37+u*52,0,7);c.stroke();c.restore()
    }
    c.save();c.fillStyle='#273461';c.beginPath();c.roundRect(6,6,348,54,18);c.fill();
    c.fillStyle='white';c.font='bold 18px "Readex Pro",sans-serif';c.textAlign='center';c.textBaseline='middle';
    c.direction=S.lang==='ar'?'rtl':'ltr';c.fillText(t(...g.q.s),152,34,255);
    runDraw(c,{tp:g.q.tp,i:g.q.i},319,33,21);
    c.fillStyle='#de3063';c.font='bold 23px sans-serif';c.textAlign='right';c.fillText('♥'.repeat(Math.max(0,R.lives)),328,81);c.restore();
    if(R.got>=10||R.lives<=0){
      g.over=true;g.busy=false;g.win=R.got>=10;render();
      if(g.win){winFx();praise(true)}else sfx('no');
      return;
    }
    requestAnimationFrame(runLoop);
  };

  function result(g) {
    const lost=g.id==='arun'&&!g.win;
    const mistakes=g.R?3-g.R.lives:g.misses;
    const rating=lost?Math.ceil(g.score*2/g.total):mistakes===0?3:mistakes<=2?2:1;
    const headline=lost?t('لنحاول من جديد','Let’s try again'):
      t(S.child.gender==='girl'?'أحسنتِ':'أحسنتَ','Well done');
    const stars=[0,1,2].map(i=>art('badge-star',i>=rating?'empty':'')).join('');
    return `<section class="g2-result">
      <div class="g2-prize ${g.id==='lantern'?'g2-night':''}">
        ${art('mascot','g2-moon')}
        ${g.id==='lantern'?lantern(g.design,true):g.entry?art('ic-game-'+g.id,'g2-mini'):''}
      </div>
      <div class="g2-stars" role="img" aria-label="${num(rating)} / ${num(3)}">${stars}</div>
      ${g.customers?`<div class="al-bank">${coin} <b>${num(g.served)}</b></div>`:''}
      <h2>${headline}${lost?'':esc(nm())}!</h2>
      <p>${g.id==='lantern'?t('حفظنا فانوسك في المعرض','Lantern saved to your gallery'):
        t('النتيجة','Score')+' <bdi>'+num(g.score)+t(' من ',' / ')+num(g.total)+'</bdi>'}</p>
      <button class="btn" data-a="game" data-v="${g.id}">${t('العب مرة أخرى','Play again')}</button>
    </section>`;
  }
  vGame=function() {
    if(!G.entry&&!G.over) return originalView();
    const g=G, legacy=GAMES.find(a=>a[0]===g.id);
    const title=g.entry?gameName(g):legacy?t(legacy[1],legacy[2]):t(ARC[g.id][0],ARC[g.id][1]);
    const header=back(title).replace('</div>',`<button class="btn ghost sm g2-voice" data-a="tMute">${S.mute?t('الصوت','Unmute'):t('كتم','Mute')}</button></div>`);
    const body=g.over?result(g):`<section class="g2-board ${g.id}">${games[g.id](g)}</section>`;
    return header+reviewStrip()+body;
  };

  function progress(g,bar) {
    const n=Math.min(g.total,g.score);
    bar.querySelector('i').style.transform='scaleX('+(n/g.total)+')';
    bar.querySelector('bdi').textContent=num(n)+t(' من ',' / ')+num(g.total);
    bar.setAttribute('aria-valuenow',n);
  }
  let frame;
  render=function(){
    if(drag&&isHere(drag.g)&&!timeUp)return;
    if(drag)release(null,true);
    cancelAnimationFrame(frame);
    originalRender();
    streaks.disconnect();
    if(V.v==='game'&&G&&!G.entry)streaks.observe(document.body,{childList:true});
    const app=$('app');
    if(V.v==='games') catalogue(app);
    if(V.v!=='game'||!G) return;
    const g=G;

    if(g.over){
      document.querySelector('.g20tst')?.remove();
      react('happy');
      if(!g.celebrated&&(!g.R||g.win)){
        g.celebrated=true;
        const p=center(one('.g2-stars'));
        burst(p.x-65,p.y);burst(p.x+65,p.y);sound('coin');
      }
      return;
    }
    const board=app.querySelector('.g2-board,.gplay');
    if(!board) return;
    if(!g.entry)legacyBoard(g,board);
    const bar=document.createElement('div');
    bar.className='g2-progress';
    bar.setAttribute('role','progressbar');
    bar.setAttribute('aria-label',t('التقدّم','Progress'));
    bar.setAttribute('aria-valuemax',g.total);
    bar.innerHTML='<span><i></i></span><bdi></bdi>';
    bar.insertAdjacentHTML('beforeend',`<strong class="al-chain" dir="ltr">${g.streak>1?'×'+num(g.streak):''}</strong>`);
    if(g.customers){
      bar.insertAdjacentHTML('beforeend',`<div class="al-bank">${coin}<b>${num(g.served)}</b></div>`);
      prepare(g);
    }
    board.before(bar);
    progress(g,bar);
    if(g.id==='arun'){
      let last=g.score;
      const watch=()=>{
        if(!isHere(g)||g.over||!bar.isConnected) return;
        if(last!==g.score){ last=g.score; progress(g,bar); }
        frame=requestAnimationFrame(watch);
      };
      frame=requestAnimationFrame(watch);
    }
  };
})();
