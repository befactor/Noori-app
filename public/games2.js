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
      g.order=['cone',...shuffle(options.slice()).slice(0,g.scoops),pick(sauces),pick(toppings)];
      g.options=options;
    } else {
      g.options=shuffle(fruits.slice()).slice(0,3+level);
      g.order=shuffle(g.options.slice()).slice(0,2+level).flatMap((f,i)=>Array(i===0?level+1:1).fill(f));
    }
    g.total=g.order.length+(g.id==='ice'?1:2);
  }
  function buildCone(g) {
    const added=g.order.slice(0,g.score);
    const height=68+(g.scoops-1)*39;
    return `<div class="g2-cone" style="--cap:${height}px">
      ${pic('cone',added.length?'':'ghost')}
      ${added.slice(1,g.scoops+1).map((f,i)=>`<span style="bottom:${68+i*39}px">${pic(f)}</span>`).join('')}
      ${added[g.scoops+1]?pic(added[g.scoops+1],'sauce'):''}
      ${added[g.scoops+2]?pic(added[g.scoops+2],added[g.scoops+2]):''}
    </div>`;
  }
  function bowl(g) {
    if(g.score>g.order.length) return pic('drink','g2-drink');
    const places=[[0,65],[-46,74],[46,75],[-24,108],[26,107],[1,145]];
    return `<div class="g2-bowl${g.blending?' mix':''}">${pic('bowl')}
      ${g.order.slice(0,g.score).map((f,i)=>`<span style="margin-left:${places[i][0]}px;bottom:${places[i][1]}px">${pic(f)}</span>`).join('')}
      ${pic('bowl','front')}</div>`;
  }
  function kitchen(g) {
    const ice=g.id==='ice', n=g.score, target=g.order[n];
    const stage=!ice?g.options:n===0?['cone']:n<=g.scoops?g.options:n===g.scoops+1?sauces:toppings;
    const blend=!ice && n===g.order.length;
    const prompt=!target? t('الطلب جاهز!','Order ready!'):
      !ice?t('أضف الفاكهة بالترتيب','Add the fruit in order'):
      n===0?t('ابدأ بالبسكويت','Start with the cone'):
      n<=g.scoops?t('اختر النكهة','Pick a flavor'):
      n===g.scoops+1?t('أضف الصوص','Add the sauce'):t('زيّن المثلجات','Add a topping');
    return `<div class="g2-shop ${g.id}">
      <div class="g2-request">${pic(ice?'cat':'panda','g2-friend')}
        <div class="g2-order" aria-label="${g.order.map(f=>t(...names[f])).join(', ')}">
          ${g.order.map((f,i)=>`<span class="${i<n?'done':i===n?'next':''}">${pic(f)}</span>`).join('')}
        </div>
      </div>
      ${ice?buildCone(g):bowl(g)}
    </div>
    ${message(g,g.blending?t('نخلط الفواكه…','Blending…'):blend?t('حان وقت الخلط','Time to blend'):prompt)}
    <div class="g2-tray">
    ${target?stage.map(f=>button(f,t(...names[f]),pic(f),'g2-choice'+(g.msg&&target===f?' hint':''))).join(''):
      blend?primary('blend',t('اخلط','Blend')):primary('serve',t('قدّم الطلب','Serve'))}
    </div>`;
  }

  // Lantern color, embossed motif and glow. Store only bounded indices per child.
  const hues=[0,70,146,205,-67,-136];
  const colors=['#12c9bc','#439cf3','#ae62ed','#ff7492','#93ce31','#ffa72b'];
  const colorNames=[['فيروزي','Teal'],['أزرق','Blue'],['بنفسجي','Purple'],['وردي','Pink'],['أخضر','Green'],['برتقالي','Orange']];
  const motifs=['star','crescent','heart','flower'];
  const motifNames=[['نجمة','Star'],['هلال','Moon'],['قلب','Heart'],['زهرة','Flower']];
  const glows=['#ffca44','#fffce2','#ffa2c8'];
  const lightNames=[['ذهبي','Gold'],['أبيض','White'],['وردي','Rose']];
  function motif(i) {
    if (i<2) return art('badge-'+motifs[i]);
    if (i===2) return shp('heart','#ffbc39');
    return '<svg viewBox="0 0 60 60">'+[0,60,120,180,240,300].map(a=>`<ellipse cx="30" cy="14" rx="8" ry="13" fill="#ffe68e" transform="rotate(${a} 30 30)"/>`).join('')+'<circle cx="30" cy="30" r="10" fill="#ff9630"/></svg>';
  }
  function lantern([c,m,l],lit) {
    return `<div class="g2-lamp${lit?' on':''}" style="--hue:${hues[c]||0}deg;--light2:${glows[l]||glows[0]}">
      ${pic('lamp')}${pic('lamp','glass')}${m>=0?`<span>${motif(m)}</span>`:''}</div>`;
  }
  function gallery() {
    const a=S.lanterns;
    return Array.isArray(a)?a.filter(d=>Array.isArray(d)&&d.length===3&&
      d.every((v,i)=>Number.isInteger(v)&&v>=0&&v<[6,4,3][i])).slice(0,5):[];
  }
  function workshop(g) {
    const titles=[t('اختر لون الزجاج','Choose the glass color'),t('اختر الزخرفة','Choose a pattern'),t('اختر نور الفانوس','Choose a light')];
    const options=[colorNames.slice(0,4+g.level),motifNames.slice(0,2+g.level),lightNames.slice(0,2+Math.min(1,g.level))];
    const rows=options.map((list,i)=>`<div class="g2-palette" role="group" aria-label="${titles[i]}">
      ${list.map((name,j)=>button('set'+i+j,t(...name),i===1?motif(j):`<i style="--paint:${(i?glows:colors)[j]}"></i>`,
        'g2-swatch'+(g.design[i]===j?' chosen':''))).join('')}</div>`).join('');
    const last=gallery();
    return `<div class="g2-night">${lantern(g.design,g.design[2]>=0)}
        <div class="g2-gallery">${last.map((d,i)=>button('copy'+i,t('اختر فانوسًا محفوظًا','Use saved lantern')+' '+num(i+1),lantern(d,true))).join('')}</div></div>
      ${message(g,titles[g.design.indexOf(-1)]||t('فانوسك جاهز!','Your lantern is ready!'))}
      ${rows}${g.score===3?primary('light',t('أضئ واحفظ','Light & save')):''}`;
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
      return button(key,t(a,e),washPic(key)+t(a,e),'g2-step'+(g.msg&&i===g.score?' hint':''));
    }).join('');
    return `<div class="g2-water">${washPic(g.score?washing[g.score-1][0]:'drop')}
      <strong>${g.score?washLine(g.score-1):t('بسم الله','In the name of Allah')}</strong>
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
      <div class="g2-sky" style="--speed:${10-2*g.level}s">
        ${g.letters.map((n,i)=>button(n,letterName(n),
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
    if (id==='lantern') { g.total=4; g.design=[-1,-1,-1]; }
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
  function actKitchen(g,v) {
    if (g.blending) return;
    if (g.score<g.order.length) {
      if (v!==g.order[g.score]) return retry(g,t('ابحث عن الصورة المحدّدة','Find the outlined picture'));
      advance(g);
    } else if (v==='blend'&&g.id==='juice'&&g.score===g.order.length) {
      g.blending=true;
      sfx('whoosh'); render();
      later(g,()=>{g.blending=false; advance(g);},850);
    } else if (v==='serve'&&g.score===g.total-1) finish(g);
  }
  function actLantern(g,v) {
    if (/^set\d\d$/.test(v)) g.design[+v[3]]=+v[4];
    else if (v.startsWith('copy')) g.design=gallery()[+v[4]].slice();
    else if (v==='light'&&g.score===3) {
      S.lanterns=[g.design.slice(),...gallery()].slice(0,5);
      save();
      return finish(g);
    }
    g.score=g.design.filter(val=>val!==-1).length;
    sfx('tap'); render();
  }
  function actWudu(g,v) {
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
    const b=$('app').querySelector(`.g2-float[data-v="${v}"]`);
    if (!b) return;
    if (+v!==g.target) {
      g.misses++; sfx('no'); speak(g);
      b.firstElementChild.animate([{translate:'-6px'},{translate:'6px'},{translate:'0px'}],220);
      $('app').querySelector('.g2-hint').textContent=t('جرّب مرة أخرى','Try again');
      return;
    }
    b.classList.add('pop'); sfx('ok'); g.waiting=true;
    say(letterName(g.target));
    later(g,()=>{
      g.waiting=false;
      if (++g.score===g.total) return finish(g);
      nextLetters(g); render();
      const round=g.score;
      later(g,()=>{if(round===g.score&&!g.waiting) speak(g);},400);
    },520);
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
    if(g.id==='ice'||g.id==='juice') actKitchen(g,v);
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
