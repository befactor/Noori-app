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
  const css=document.createElement('style');
  css.textContent=`
   #glm{position:fixed;inset:0;z-index:9000;overflow-y:auto;overscroll-behavior:contain;color:#303362;background:#9bd951;font-family:inherit;font-weight:800;isolation:isolate;scroll-padding-top:130px}
   #glm *{box-sizing:border-box}
   #glm .glh{position:sticky;z-index:3;top:0;background:linear-gradient(#fff,#fff9db);padding:max(10px,env(safe-area-inset-top)) 10px 11px;border-bottom:4px solid #ffd160;border-radius:0 0 28px 28px;box-shadow:0 5px 0 #326b371f,0 10px 20px #26523526}
   #glm .glbar{max-width:520px;margin:auto;display:grid;grid-template-columns:1fr auto 1fr;align-items:center;gap:6px}
   #glm .glbar h2{display:flex;align-items:center;text-align:center;gap:5px;font:inherit;font-size:clamp(17px,4.7vw,24px);margin:0;color:#293669;line-height:1.25;max-width:50vw}
   #glm .glbar h2 img{height:43px;width:43px;object-fit:contain}
   #glm button{font:inherit;cursor:pointer;touch-action:manipulation;-webkit-tap-highlight-color:transparent}
   #glm .glh button{justify-self:start;display:grid;place-items:center;border:3px solid white;border-radius:17px;background:linear-gradient(#65dbff,#3388ed);box-shadow:0 4px #2d65bc,0 6px 9px #344a6726;width:48px;height:44px}
   #glm .glh button:after{content:"";width:13px;height:13px;border:solid white;border-width:0 0 5px 5px;border-radius:2px;transform:rotate(45deg);margin-left:5px}
   #glm:dir(rtl) .glh button:after{transform:rotate(-135deg);margin-left:-5px}
   #glm .gltotal{display:flex;justify-self:end;align-items:center;border-radius:30px;padding:1px 8px 1px 0;background:#ffe9a2;box-shadow:inset 0 2px 2px #db903377;color:#81462d;white-space:nowrap;font-size:15px;line-height:1}
   #glm .gltotal img{width:30px;margin:-1px 3px -1px -3px}
   #glm .glsub{display:flex;align-items:center;justify-content:center;gap:9px;color:#646294;font-size:15px;margin:9px 0 0;line-height:1.4}
   #glm .glsub:after,#glm .glsub:before{content:"";width:40px;border-bottom:3px dotted #f9ba53}
   #glm .glgarden{background:#acd836 url(img/n/map-tile.webp) center top / 100% auto repeat-y;max-width:610px;margin:auto}
   #glm .glp{position:relative;max-width:470px;margin:auto}
   #glm .glpath{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}
   #glm .gln{position:absolute;transform:translate(-50%,-50%);width:80px;height:78px;border-radius:50%;border:4px solid #fffdf3;display:grid;place-content:center;justify-items:center;gap:1px;color:white;font-size:30px;line-height:1.05;text-shadow:0 2px 1px #07588885;background:radial-gradient(ellipse at 40% 0,#72fbe4,#11bab1 63%,#0891a8);box-shadow:inset 0 4px 1px #ffffff5e,0 6px var(--rim,#087d92),0 10px 0 #62452436,0 15px 13px #476d2f55}
   #glm .gln small{display:flex;gap:2px;font-size:15px;color:#ffe66c;line-height:1}
   #glm .gln small b{color:#26446a55;text-shadow:0 1px #ffffff4d}
   #glm .gln small span{text-shadow:0 1px #c26b00}
   #glm .gln small :nth-child(2){transform:translateY(-2px) scale(1.15)}
   #glm .gln.lock{background:linear-gradient(#e7eaff,#adb8e1);--rim:#7d84b8;color:#545585;text-shadow:0 1px white}
   #glm .lock i{position:absolute;top:-2px;right:-10px;background:#665f99;border-radius:12px;width:29px;height:29px;border:2px solid white}
   #glm .lock i:before,#glm .lock i:after{content:"";position:absolute;left:50%;transform:translateX(-50%);border:2px solid white}
   #glm .lock i:before{top:5px;width:11px;height:10px;box-sizing:border-box;border-radius:7px}
   #glm .lock i:after{top:11px;width:14px;height:10px;box-sizing:border-box;border-radius:3px;background:white}
   #glm .gln.cur{background:radial-gradient(ellipse at 40% 5%,#ffdd62,#ff902d 62%,#ff6234);--rim:#df5421;outline:5px solid #ffe750;text-shadow:0 2px #ca5229}
   #glm .gln:active{scale:.96}
   #glm .glpal{position:absolute;width:25%;pointer-events:none;transform:translate(-50%,-50%);filter:drop-shadow(0 5px 3px #77391c42)}
   #glm .cur+.glpal{animation:glfloat 2s ease-in-out infinite}
   @keyframes glfloat{50%{transform:translate(-50%,-54%) scale(1.05)}}
   @media(prefers-reduced-motion:reduce){#glm .cur+.glpal{animation:none}}
   @media(max-height:480px){#glm .glsub{display:none}#glm .glh{padding:4px 18px 8px}#glm .glp{max-width:375px}}
   @media(max-width:360px){#glm .glbar h2 img{display:none}}
   `+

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
    const xs=[156,260,183,91,164,265,190,94,148,242],y=i=>76+i*105,h=y(N-1)+94;
    let rows='',path='M'+xs[0]+' '+y(0),done='';
    for(let i=0;i<N;i++){
      const s=r.s[i]||0,lock=i+1>r.u,cur=i+1===r.u&&!s;
      if(i){
        const mid=y(i)-52.5;
        path+=` C ${xs[i-1]} ${mid} ${xs[i]} ${mid} ${xs[i]} ${y(i)}`;
        if(!lock)done=path;
      }
      const stars=Array.from({length:3},(_,j)=>j<s?'<span>★</span>':'<b>★</b>').join('');
      rows+=`<button type="button" class="gln${lock?' lock':''}${cur?' cur':''}${i===4||i===9?' sp':''}" data-gl="${i}"
        style="left:${xs[i]/3.6}%;top:${y(i)}px" aria-disabled="${lock}" aria-label="${T('المرحلة ','Level ')+NUM(i+1)}">
        ${NUM(i+1)}<small aria-hidden="true">${stars}</small>${lock?'<i></i>':''}</button>`;
      const art=cur?'mascot':i===9?'badge-trophy':i===4?'badge-medal':'';
      if(art)rows+=`<img class="glpal" alt="" src="img/n/${art}.webp" style="top:${y(i)}px;left:${(xs[i]+(xs[i]<181?98:-98))/3.6}%">`;
    }
    m.setAttribute('aria-label',name(id));
    m.innerHTML=`<div class="glh"><div class="glbar">
      <button type="button" data-glx="1" aria-label="${T('رجوع','Back')}"></button>
      <h2><img alt="" src="img/n/ic-game-${id}.webp">${name(id)}</h2>
      <span class="gltotal" dir="ltr"><img alt="★" src="img/n/badge-star.webp">${NUM(total)} / ${NUM(N*3)}</span>
    </div><p class="glsub">${T('اختر المرحلة','Pick a level')}</p></div>
    <div class="glgarden"><div class="glp" dir="ltr" style="height:${h}px">
      <svg class="glpath" viewBox="0 0 360 ${h}" preserveAspectRatio="none" fill="none" stroke-linecap="round" aria-hidden="true">
        <path d="${path}" stroke="#a26529" opacity=".33" stroke-width="41" transform="translate(0 4)"/>
        <path d="${path}" stroke="#fff8d7" stroke-width="39"/><path d="${path}" stroke="#ffc765" stroke-width="30"/>
        ${done?`<path d="${done}" stroke="#31d3b9" stroke-width="30"/>`:''}
        <path d="${path}" stroke="#fff" stroke-width="5" stroke-dasharray="6 11"/>
      </svg>${rows}</div></div>`;

    m.addEventListener('click',e=>{const x=e.target.closest('[data-glx]');if(x){close();return}const b=e.target.closest('[data-gl]');if(!b)return;const n=+b.dataset.gl;
      if(n+1>rec(id).u){try{cheer(T('أنه المرحلة ','Finish level ')+NUM(n)+T(' أولا',' first'))}catch(err){}return}
      try{sfx('tap')}catch(err){}start(id,n)});
    document.body.appendChild(m);const c=m.querySelector('.gln.cur');if(c)c.scrollIntoView({block:'center'})}

  // A game picked from the shelf starts at once on the level the child reached; its star opens the map.
  document.addEventListener('click',e=>{if(pass)return;const b=e.target.closest('[data-a="game"]');if(!b)return;
    let v;try{v=V}catch(err){return}if(!v||v.v!=='games'||!ok())return;
    e.preventDefault();e.stopImmediatePropagation();const id=b.dataset.v;try{sfx('tap')}catch(err){}start(id,Math.min(N,rec(id).u)-1)},true);

  // After each render: level badges on tiles, the level in the game header, saving the result and the Next button.
  function after(){let v;try{v=V}catch(e){return}const app=document.getElementById('app');if(!app)return;
    if(v.v==='games'){window.GLV=null;window.GLN=null;
      app.querySelectorAll('[data-a="game"][data-v]').forEach(b=>{if(b.querySelector('.gl-tile')||b.closest('.toy4'))return;const r=(S.glv||{})[b.dataset.v];const u=r?Math.min(N,r.u):1;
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
