/* Levels for Noori's games: a level map before each game, ten levels each, stars saved per child.
   Level n (0 to 9) sets window.GLN; the difficulty tier window.GLV (0, 1 or 2) feeds lvl().
   Games never give stickers here; the daily lock and screen time stay in charge. */
(function(){
  'use strict';
  const N=10;
  // What changes from level to level (index 0 = level 1). Games read these with gk(name, default).
  window.GLT={
    pairs:[3,3,4,4,5,5,5,6,6,6],        // matching pairs on the board
    seq:[3,4,4,5,5,6,6,7,7,8],          // longest sequence to repeat
    rounds:[5,6,6,7,7,8,8,9,9,10],      // questions in odd, count, next, goal and hoop
    run:[140,150,165,180,195,210,225,240,255,270], // learning-run speed
    iceS:[1,1,2,2,2,3,3,3,3,3],         // scoops in the ice cream order
    iceO:[2,3,3,3,4,4,4,4,4,4],         // flavours to choose from
    juiO:[3,3,4,4,4,5,5,5,6,6],         // fruits on the counter
    juiK:[2,2,2,3,3,3,4,4,4,5],         // different fruits in the order
    juiR:[1,1,1,2,2,2,2,3,3,3],         // how many of the first fruit
    paint:[4,4,4,5,5,5,6,6,6,6],        // lantern paint colours
    wudu:[1,1,1,2,2,2,3,3,3,3],         // wrong choices beside each wudu step
    bal:[4,4,5,5,6,6,7,7,8,8],          // balloons to pop
    balN:[1,1,2,2,2,2,3,3,3,3],         // extra balloons in the sky
    pool:[6,8,10,12,16,18,22,26,30,30], // letters that can appear
    sky:[11,10.5,10,9.5,9,8,7.5,7,6.5,6] // seconds for a balloon to float up
  };
  const tier=n=>n<3?0:n<7?1:2;
  const ok=()=>{try{return unlocked()&&!timeUp}catch(e){return false}};
  const T=(a,b)=>{try{return t(a,b)}catch(e){return a}};
  const NUM=n=>{try{return num(n)}catch(e){return String(n)}};
  function rec(id){S.glv=S.glv||{};const r=S.glv[id]=S.glv[id]||{u:1,s:{}};return r}
  function name(id){try{const g=GAMES.find(a=>a[0]===id);if(g)return T(g[1],g[2]);if(ARC&&ARC[id])return T(ARC[id][0],ARC[id][1])}catch(e){}return id}
  const THEMES=[['#FFE08A','#FFB866'],['#B8F2C8','#6FD3A0'],['#BFE3FF','#7FB8FF'],['#FFD1E8','#FF8FB8'],['#E2D4FF','#B49CFF'],['#FFF1B8','#FFC94D'],['#C8F7F0','#5CD6C9'],['#FFD8C2','#FF9D6C'],['#DDE8FF','#8EA6FF'],['#FFE6A8','#F2B33D']];
  const css=document.createElement('style');
  css.textContent='#glm{position:fixed;inset:0;z-index:9000;background:linear-gradient(180deg,#8FD8FF,#FFF3D6 60%,#FFD59A);overflow-y:auto;-webkit-overflow-scrolling:touch;padding:calc(max(12px,env(safe-area-inset-top)) + 8px) 16px 40px;box-sizing:border-box;color:#2E2A5C;font-family:inherit}'+
   '#glm .glh{display:flex;align-items:center;gap:10px;max-width:560px;margin:0 auto 6px}#glm .glh h2{flex:1;margin:0;font-size:24px;text-align:center}#glm .glh button{border:0;border-radius:18px;padding:8px 14px;font:inherit;font-weight:700;background:#fff;color:#2E2A5C;box-shadow:0 4px 0 rgba(0,0,0,.12)}'+
   '#glm .glsub{text-align:center;font-weight:700;margin:0 0 10px}#glm .glp{position:relative;max-width:420px;margin:0 auto}'+
   '#glm .gln{position:relative;display:flex;flex-direction:column;align-items:center;justify-content:center;width:96px;height:96px;border-radius:50%;border:5px solid #fff;font:inherit;font-weight:800;font-size:30px;color:#2E2A5C;box-shadow:0 7px 0 rgba(0,0,0,.15);margin:0 0 18px}'+
   '#glm .gln small{font-size:14px;letter-spacing:1px;color:#E89B00;line-height:1}#glm .gln small i{font-style:normal;opacity:.3}'+
   '#glm .gln.lock{filter:grayscale(.9);opacity:.7}#glm .gln.lock:after{content:"🔒";position:absolute;top:-6px;right:-6px;font-size:22px}'+
   '#glm .gln.cur{animation:glp 1.3s ease-in-out infinite;outline:5px solid #FFC23D}@keyframes glp{50%{transform:scale(1.08)}}'+
   '#glm .gln.sp:before{content:"🎁";position:absolute;top:-10px;left:-8px;font-size:22px}'+
   '#glm .glrow{display:flex}#glm .glrow:nth-child(odd){justify-content:flex-start}#glm .glrow:nth-child(even){justify-content:flex-end}'+
   '#glm .glrow:nth-child(4n+2){justify-content:center}#glm .glrow:nth-child(4n){justify-content:center}'+
   '.gl-badge{display:inline-block;background:#FFC23D;color:#2E2A5C;font-weight:800;border-radius:14px;padding:3px 10px;font-size:15px;margin-inline-start:6px;white-space:nowrap}'+
   '.gl-tile{position:absolute;top:6px;inset-inline-end:6px;background:#fff;color:#2E2A5C;border-radius:12px;padding:1px 7px;font-size:12px;font-weight:800;box-shadow:0 2px 0 rgba(0,0,0,.12);pointer-events:none}'+
   '.gl-next{margin-top:8px}';
  document.head.appendChild(css);

  let pass=false;
  function start(id,n){window.GLID=id;window.GLN=n;window.GLV=tier(n);close();
    const b=document.createElement('button');b.type='button';b.dataset.a='game';b.dataset.v=id;b.hidden=true;(document.getElementById('app')||document.body).appendChild(b);
    pass=true;try{b.click()}finally{pass=false;b.remove()}}
  function close(){const m=document.getElementById('glm');if(m)m.remove()}
  function picker(id){close();const r=rec(id);const m=document.createElement('div');m.id='glm';m.setAttribute('role','dialog');
    let total=0;for(const k in r.s)total+=r.s[k]||0;
    let rows='';for(let i=0;i<N;i++){const s=r.s[i]||0,lock=i+1>r.u,cur=i+1===r.u&&!s,th=THEMES[i];
      rows+='<div class="glrow"><button type="button" class="gln'+(lock?' lock':'')+(cur?' cur':'')+(i===4||i===9?' sp':'')+'" data-gl="'+i+'" style="background:radial-gradient(circle at 35% 30%,'+th[0]+','+th[1]+')" aria-label="'+T('المرحلة ','Level ')+NUM(i+1)+'">'+NUM(i+1)+'<small>'+'★'.repeat(s)+'<i>'+'★'.repeat(3-s)+'</i></small></button></div>'}
    m.innerHTML='<div class="glh"><button type="button" data-glx="1">'+T('رجوع','Back')+'</button><h2>'+name(id)+'</h2><span style="width:64px"></span></div><p class="glsub">'+T('اختر المرحلة','Pick a level')+' · ⭐ '+NUM(total)+' / '+NUM(N*3)+'</p><div class="glp">'+rows+'</div>';
    m.addEventListener('click',e=>{const x=e.target.closest('[data-glx]');if(x){close();return}const b=e.target.closest('[data-gl]');if(!b)return;const n=+b.dataset.gl;
      if(n+1>rec(id).u){try{cheer(T('أنه المرحلة ','Finish level ')+NUM(n)+T(' أولا',' first'))}catch(err){}return}
      try{sfx('tap')}catch(err){}start(id,n)});
    document.body.appendChild(m);const c=m.querySelector('.gln.cur');if(c)c.scrollIntoView({block:'center'})}

  // Open the level map instead of the game when a game is picked from the games list.
  document.addEventListener('click',e=>{if(pass)return;const b=e.target.closest('[data-a="game"]');if(!b)return;
    let v;try{v=V}catch(err){return}if(!v||v.v!=='games'||!ok())return;
    e.preventDefault();e.stopImmediatePropagation();picker(b.dataset.v)},true);

  // After each render: level badges on tiles, the level in the game header, saving the result and the Next button.
  function after(){let v;try{v=V}catch(e){return}const app=document.getElementById('app');if(!app)return;
    if(v.v==='games'){window.GLV=null;window.GLN=null;
      app.querySelectorAll('[data-a="game"][data-v]').forEach(b=>{if(b.querySelector('.gl-tile'))return;const r=(S.glv||{})[b.dataset.v];const u=r?Math.min(N,r.u):1;
        if(getComputedStyle(b).position==='static')b.style.position='relative';b.insertAdjacentHTML('beforeend','<span class="gl-tile">'+T('مرحلة ','Lv ')+NUM(u)+'</span>')});return}
    if(v.v!=='game'||!G||window.GLID!==G.id||window.GLN==null)return;
    const n=window.GLN;
    const head=app.querySelector('.row b');if(head&&!head.querySelector('.gl-badge'))head.insertAdjacentHTML('beforeend','<span class="gl-badge">'+T('المرحلة ','Level ')+NUM(n+1)+'</span>');
    if(!G.over)return;
    const res=app.querySelector('.g2-result');
    const stars=res?res.querySelectorAll('.g2-stars img:not(.empty)').length:(G.score?1:0);
    const lost=G.id==='arun'&&!G.win;
    if(!G._gl){G._gl=1;if(!lost&&stars>0){const r=rec(G.id);r.s[n]=Math.max(r.s[n]||0,stars);r.u=Math.max(r.u,Math.min(N,n+2));try{save()}catch(e){}}}
    if(res&&!res.querySelector('.gl-next')){
      if(!lost&&stars>0&&n<N-1)res.insertAdjacentHTML('beforeend','<button type="button" class="btn gl-next" data-gln="'+(n+1)+'">'+T('المرحلة التالية','Next level')+' ▶</button>');
      res.insertAdjacentHTML('beforeend','<button type="button" class="btn ghost gl-next" data-glmap="1">'+T('خريطة المراحل','Level map')+'</button>')}}
  document.addEventListener('click',e=>{const b=e.target.closest('[data-gln],[data-glmap]');if(!b||!G)return;e.preventDefault();e.stopImmediatePropagation();
    const id=G.id;if(b.dataset.glmap){picker(id);return}if(!ok()){try{lockMsg()}catch(err){}return}start(id,+b.dataset.gln)},true);
  const _render=render;render=function(){_render.apply(this,arguments);try{after()}catch(e){}};
  window.GL={picker,start,rec,tier};
})();
