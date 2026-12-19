/* Noori games. Keep the app's game entry, parental controls, review and timers. */
(function () {
  'use strict';
  const style = document.createElement('link');
  style.rel = 'stylesheet';
  style.href = 'games2.css';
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
      const options=flavors.slice(0,level+2);
      g.scoops=level+1;
      g.order=['cone',...shuffle(options.slice()).slice(0,g.scoops),pick(sauces),...toppings];
      g.options=options;
    } else {
      g.options=shuffle(fruits.slice()).slice(0,3+level);
      g.order=shuffle(g.options.slice()).slice(0,2+level).flatMap((f,i)=>Array(i===0?level+1:1).fill(f));
    }
    g.total=g.order.length+(g.id==='ice'?1:4);
  }
  function buildCone(g) {
    const added=g.order.slice(0,g.score);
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
        case 'pop':voice(310,1080,.17,.23);break;
        case 'splash':voice(4400,650,.48,.32,'noise');voice(340,850,.18,.16,'sine',.09);break;
        case 'pour':
          voice(800,2200,.77,.2,'noise');
          for(let i=0;i<6;i++)voice(190+i*35,510,.13,.1,'sine',i*.09);
          break;
        case 'blend':return voice(74,190,1.65,.072,'sawtooth');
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
    const pet=one('.v3-pet,.v3-guide,.g2-moon');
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
    if(d.swipe)return;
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
    if(d.swipe)return;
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
    const fly=animate(ghost,{transform:[from,ghost.style.transform],opacity:[1,ok?0:1]},ok?160:280);
    const clean=()=>{ghost.remove();source.classList.remove('v3-away');if(!cancel&&!ok)wobble(source)};
    if(fly)fly.onfinish=clean;else clean();
    if(cancel)return;
    if(ok){
      burst(to.x,to.y,d.g.id==='wudu');
      react('happy');bounce(d.zone.el);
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
    if(g.id==='lantern')return decorate(g,d);
    if(g.id==='wudu'){
      const key=d.zone.id;
      if(washing[g.score][0]!==key){
        g.misses++;speak(g);one('.g2-hint').textContent=washLine(g.score);
        one('[data-zone="'+washing[g.score][0]+'"]').classList.add('hint');return false;
      }
      sound('splash');d.zone.el.classList.add('v3-wash');g.waiting=true;
      later(g,()=>{g.waiting=false;gameAct(key);},410);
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
  function blender(g,pour){
    const parts=g.order.slice(0,g.score).map((f,i)=>`<span style="left:${[6,48,25,1,49,25][i]}%;bottom:${[0,2,22,40,42,60][i]}%">${pic(f)}</span>`).join('');
    const jug=`<div class="v3-jar" style="--fruit:${juices[g.order[0]]};--level:${g.fill||0}">
        <div class="v3-glass">${parts}<i class="v3-liquid"></i></div></div>`;
    const glass=`<div class="v3-cup" style="--fruit:${juices[g.order[0]]}">${g.score===g.total-1?'<i class="v3-straw"></i>':''}<div class="v3-glass">${g.score>g.order.length+1?'<i class="v3-liquid"></i>':''}</div></div>`;
    if(g.score===g.total-1)return piece('serve',t('قدّم العصير','Serve juice'),glass,'v3-ready');
    if(g.score>g.order.length+1)return `<div data-zone="glass" class="v3-ready">${glass}</div>`;
    if(pour)return piece('pour',t('صبّ العصير','Pour juice'),jug,'v3-decant')+`<div data-zone="glass" class="v3-empty">${glass}</div>`;
    return `<div data-zone="jar" class="v3-machine">${jug}<div class="v3-base"><i></i></div></div>`;
  }
  function kitchen(g) {
    const ice=g.id==='ice', n=g.score, target=g.order[n],ready=n===g.total-1;
    const blend=!ice&&n===g.order.length,pour=!ice&&n===g.order.length+1;
    const stage=!target?[]:!ice?g.options:flavors.includes(target)?g.options:sauces.includes(target)?sauces:[target];
    const prompt=ready?(ice?t('قدّم المثلجات للقطّة','Drag the cone to Kitty'):t('قدّم العصير للباندا','Drag the drink to Panda')):
      blend?t('اضغط باستمرار للخلط','Hold the button to blend'):pour?t('اسحب الخلّاط إلى الكوب','Drag the jug to the glass'):
      !ice?(target?t('اسحب الفاكهة إلى الخلّاط','Drag fruit into the blender'):t('أضف المصّاصة','Add the straw')):
      n===0?t('اسحب البسكويت إلى الحامل','Drag the cone to the stand'):
      n<=g.scoops?t('اسحب النكهة إلى البسكويت','Scoop onto the cone'):
      target==='sprinkles'?t('هزّ العلبة فوق المثلجات','Shake the jar over the scoop'):
      target==='cherry'?t('ضع الكرزة في الأعلى','Put the cherry on top'):t('اسحب الصوص فوق المثلجات','Drizzle sauce on top');
    return `<div class="g2-shop ${g.id}">
      <div class="g2-request"><div class="v3-pet ${ice?'kitty':'panda'}" ${ready?'data-zone="pet"':''}>${pic(ice?'cat':'panda')}<i></i></div>
        <div class="g2-order" aria-label="${g.order.map(f=>t(...names[f])).join(', ')}">
          ${g.order.map((f,i)=>`<span class="${i<n?'done':i===n?'next':''}">${pic(f)}</span>`).join('')}
        </div>
      </div>
      ${ice?`<div class="v3-stand"></div>${ready?piece('serve',t('قدّم الطلب','Serve'),buildCone(g),'v3-stack'):`<div data-zone="stand" class="v3-stack" style="height:${140+Math.min(n,g.scoops+1)*34}px">${buildCone(g)}</div>`}`:blender(g,pour)}
    </div>
    ${message(g,prompt)}
    <div class="g2-tray">
    ${target?stage.map(f=>piece(f,t(...names[f]),ingredient(f),'g2-choice'+(g.msg&&target===f?' hint':''))).join(''):
      blend?piece('blend',prompt,'<i></i><b>'+t('اخلط','Blend')+'</b>','btn v3-power'):
      ready||pour?'<span class="v3-direction">↟</span>':piece('straw',prompt,'<i class="v3-straw"></i>','g2-choice')}
    </div>`;
  }
  function blend(d){
    const g=d.g,jar=one('.v3-jar');
    d.motor=sound('blend');d.source.classList.add('v3-hold');jar.classList.add('v3-whirr');
    let prev=d.start;
    function step(now){
      if(drag!==d)return;
      if(blocked(g)||!jar.isConnected)return release(null,true);
      g.fill=clamp((g.fill||0)+(now-prev)/(1050+g.level*250),0,1);prev=now;
      jar.style.setProperty('--level',g.fill);
      d.source.firstChild.style.transform='scaleX('+g.fill+')';
      if(g.fill<1)d.frame=requestAnimationFrame(step);
      else { release(null);sound('pop');advance(g);react('happy'); }
    }
    d.frame=requestAnimationFrame(step);
  }
  function serveDrop(g,d){
    const key=d.key,n=g.score;
    if(key==='serve'){
      g.waiting=true;d.source.style.visibility='hidden';
      one('.v3-pet').classList.add('v3-yum');sound('pop');
      later(g,()=>finish(g),920);return true;
    }
    if(g.order[n]&&key!==g.order[n]){
      g.misses++;one('.g2-hint').textContent=t('ابحث عن الصورة المحدّدة','Find the outlined picture');
      one(`[data-piece="${g.order[n]}"]`).classList.add('hint');return false;
    }
    if(key==='sprinkles'&&!d.turns)return false;
    const drip=sauces.includes(key)||key==='pour';
    sound(drip?'pour':key==='sprinkles'?'sizzle':fruits.includes(key)?'splash':'pop');
    g.waiting=true;
    if(drip){
      const stream=document.createElement('i');stream.className='v3-stream';
      stream.style.background=key==='pour'?juices[g.order[0]]:key==='berry'?'#f53664':'#873a1d';
      d.zone.el.append(stream);
    }
    later(g,()=>{
      g.msg='';g.waiting=false;advance(g);react('happy');
      bounce(one('.v3-stack,.v3-jar,.v3-cup'));
    },drip?480:140);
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
    const palette=colorNames.slice(0,4+g.level).map((n,j)=>button('paint'+j,t(...n),`<i style="--paint:${colors[j]}"></i>`,
      'g2-swatch'+(g.paint===j?' chosen':''))).join('');
    const stamps=motifNames.map((n,j)=>piece('stamp'+j,t(...n),motif(j),'g2-swatch')).join('');
    return `<div class="g2-night">${lantern(g.design,g.lit,true)}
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
    sound('pop');
    if(!g.score){g.score=1;progress(g,one('.g2-progress'));one('.g2-hint').textContent=lampHint(g);}
  }
  document.addEventListener('pointerdown',e=>{
    const el=e.target.closest('[data-zone=lamp]');
    if(!el||!e.isPrimary||drag||blocked(G)||G.lit)return;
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
    sound('pop');render();return true;
  }
  function actLantern(g,v){
    if(v==='saveLamp'&&g.lit){
      S.lanterns=[g.design,...gallery()].slice(0,5);save();return finish(g);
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
    g.choices=shuffle([g.score,...others.slice(0,1+g.level)]);
  }
  function washLine(i) { return t(washing[i][3],washing[i][4]); }
  function washPic(key) {
    const useHijab = S.child.gender === 'girl' && (key === 'face' || key === 'head');
    return pic(useHijab ? key + '-girl' : key);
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
    return `<div class="g2-water"><div class="v3-source">${g.score?washPic(washing[g.score-1][0]):''}
        ${piece('water',t('قطرة ماء','Water drop'),pic('drop'),'v3-drop')}</div>
      <strong>${t('اسحب قطرة الماء إلى الصورة','Drag the drop to the picture')}</strong>
      <div class="g2-track">${steps}</div></div>
      <div class="g2-question">${speakBtn()}${message(g,help?washLine(g.score):g.score?t('ما الخطوة التالية؟','What comes next?'):t('بماذا نبدأ؟','What comes first?'))}</div>
      <div class="g2-steps">${choices}</div>`;
  }
  function nextLetters(g) {
    const alphabet=S.lang==='ar'?AR:EN;
    const pool=shuffle(alphabet.map((_,i)=>i).slice(0,[8,16,alphabet.length][g.level]));
    g.target=pool.find(i=>i!==g.target);
    g.letters=shuffle([g.target,...pool.filter(i=>i!==g.target).slice(0,g.level+1)]);
  }
  const letterName = i => S.lang==='ar'?LN[i]:EN[i];
  const letter = i => S.lang==='ar'?AR[i]:EN[i];
  function balloons(g) {
    return `<div class="g2-question">${speakBtn()}
        ${message(g,t('فرقع بالون حرف','Pop the letter'))}<b>${letter(g.target)}</b></div>
      <div class="g2-sky" style="--speed:${11-2*g.level}s">
        <div class="v3-combo"></div>${g.letters.map((n,i)=>button(n,letterName(n),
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
  newGame=function(id) {
    const entry=additions.find(a=>a[0]===id);
    if (!entry) {
      originalNew(id);
      G.misses=0;
      if(id==='seq') G.busy=true;
      G.total=id==='pairs'?G.cards.length/2:id==='seq'?[4,6,8][lvl()]:id==='arun'?10:8;
      return;
    }
    // Busy suppresses the six-second board redraw, which would restart moving targets.
    const g=G={id,entry,level:lvl(),score:0,misses:0,busy:true,tick:0,msg:'',round:0};
    if (id==='ice'||id==='juice') recipe(g);
    if (id==='wudu') { g.total=washing.length; washChoices(g); }
    if (id==='lantern') { g.total=4; g.design=blankLamp();g.paint=1; }
    if (id==='balloons') { g.total=[4,6,8][g.level]; nextLetters(g); }
    later(g,()=>{ if(!g.score) speak(g); },300);
  };
  tip=function(){
    if (V.v==='game' && G && (G.entry||G.over)) return null;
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
  function advance(g) { g.score++; sfx('ok'); render(); }
  function actWudu(g,v) {
    if(g.score>=washing.length)return;
    if (washing[g.score][0]!==v) {
      retry(g,washLine(g.score)); speak(g); return;
    }
    say(washLine(g.score));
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
  function pop(g,v) {
    const b=one(`.g2-float[data-v="${v}"]`);
    if(!b)return;
    const combo=one('.v3-combo');
    if(+v!==g.target){
      g.streak=0;g.misses++;sfx('no');speak(g);wobble(b.firstElementChild);
      combo.textContent='';one('.g2-hint').textContent=t('جرّب مرة أخرى','Try again');return;
    }
    const {x,y}=center(b);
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
      const pool=(S.lang==='ar'?AR:EN).map((_,i)=>i).slice(0,[8,16,30][g.level]);
      const index=g.letters.indexOf(old);
      g.letters[index]=pick(pool.filter(n=>!g.letters.includes(n)));
      g.target=pick(g.letters);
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
    },430);
  }

  gameAct=function(v) {
    const g=G;
    if (!g||g.over||timeUp||!isHere(g)||g.waiting) return;
    if (!g.entry) {
      if (g.lock || (g.busy && !g.arc)) return;
      const before=g.score;
      const wrongSeq=g.id==='seq'&&+v!==g.seq[g.pos];
      if (g.arc) g.msg='';
      originalAction(v);
      if (!isHere(g)) return;
      const missed=g.id==='seq'?wrongSeq:g.id==='pairs'?g.busy:!!g.msg;
      if (g.id!=='arun' && g.score===before && missed) g.misses++;
      if (g.id==='seq'&&(before!==g.score||wrongSeq)&&!g.over) g.busy=true;
      const target=$('app').querySelector(`.gplay [data-a=g][data-v="${v}"]`);
      if (target && !g.over && g.id!=='seq') {
        target.classList.add(missed?'g2-nudge':'g2-press');
      }
      return;
    }
    g.msg='';
    if(v==='speak') return speak(g);

    if(g.id==='lantern') actLantern(g,v);
    if(g.id==='wudu') actWudu(g,v);
    if(g.id==='balloons') pop(g,v);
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
    bar.querySelector('i').style.width=(100*n/g.total)+'%';
    bar.querySelector('bdi').textContent=num(n)+t(' من ',' / ')+num(g.total);
    bar.setAttribute('aria-valuenow',n);
  }
  let frame;
  render=function(){
    if(drag)release(null,true);
    cancelAnimationFrame(frame);
    originalRender();
    const app=$('app');
    if(V.v==='games') catalogue(app);
    if(V.v!=='game'||!G) return;
    const g=G;

    if(g.over) return;
    const board=app.querySelector('.g2-board,.gplay');
    if(!board) return;
    const bar=document.createElement('div');
    bar.className='g2-progress';
    bar.setAttribute('role','progressbar');
    bar.setAttribute('aria-label',t('التقدّم','Progress'));
    bar.setAttribute('aria-valuemax',g.total);
    bar.innerHTML='<span><i></i></span><bdi></bdi>';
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
