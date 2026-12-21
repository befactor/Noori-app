/* Noori games: extra delight layer for every game (sparkles, cheers, confetti, tappable friends).
   Pure visual feedback on top of the games; it never changes scores, levels or locks. */
(function(){
  'use strict';
  if(window.__joy)return;window.__joy=1;
  const reduced=matchMedia('(prefers-reduced-motion: reduce)');
  const inGame=()=>typeof V!=='undefined'&&V.v==='game'&&typeof G!=='undefined'&&G;
  const tt=(a,b)=>typeof t==='function'?t(a,b):a;
  const css=`
.jy-fx{position:fixed;left:0;top:0;pointer-events:none;z-index:9998}
.jy-star{position:fixed;width:14px;height:14px;margin:-7px 0 0 -7px;pointer-events:none;z-index:9998;
 background:var(--c,#ffd23f);clip-path:polygon(50% 0,61% 35%,98% 35%,68% 57%,79% 91%,50% 70%,21% 91%,32% 57%,2% 35%,39% 35%)}
.jy-dot{position:fixed;width:9px;height:9px;margin:-4px 0 0 -4px;border-radius:50%;pointer-events:none;z-index:9998;background:var(--c,#fff)}
.jy-ring{position:fixed;width:16px;height:16px;margin:-8px 0 0 -8px;border-radius:50%;border:3px solid var(--c,#ffd23f);pointer-events:none;z-index:9998}
.jy-word{position:fixed;left:50%;top:30%;transform:translate(-50%,-50%);z-index:9999;pointer-events:none;
 font-weight:900;font-size:34px;line-height:1.1;font-family:inherit;color:#fff;padding:.25em .7em;border-radius:22px;white-space:nowrap;
 background:linear-gradient(135deg,#ff7aa8,#ffb23f);box-shadow:0 8px 0 #0002,0 0 0 5px #fff;text-shadow:0 3px 0 #0003}
.jy-word.big{background:linear-gradient(135deg,#7a5cff,#21c7d8);font-size:40px}
.jy-plus{position:fixed;z-index:9999;pointer-events:none;font-weight:900;font-size:26px;line-height:1;font-family:inherit;color:#ffb000;text-shadow:0 2px 0 #fff,0 0 8px #fff}
.jy-conf{position:fixed;top:-20px;width:10px;height:16px;border-radius:3px;pointer-events:none;z-index:9997}
.jy-heart{position:fixed;z-index:9999;pointer-events:none;font-size:26px}
.jy-amb{position:absolute;inset:0;overflow:hidden;pointer-events:none;z-index:-1;border-radius:inherit}
.jy-amb i{position:absolute;bottom:-30px;width:16px;height:16px;border-radius:50%;
 background:radial-gradient(circle at 35% 30%,#fff,#ffffff55 45%,#ffffff22 70%);border:1px solid #ffffff88;animation:jy-rise linear infinite}
.jy-amb b{position:absolute;font-size:20px;animation:jy-fly ease-in-out infinite;opacity:.9}
@keyframes jy-rise{to{transform:translateY(-120vh) translateX(30px)}}
@keyframes jy-fly{0%,100%{transform:translate(0,0) rotate(-8deg)}25%{transform:translate(40px,-18px) rotate(8deg)}50%{transform:translate(80px,6px) rotate(-6deg)}75%{transform:translate(30px,20px) rotate(6deg)}}
.jy-hop{animation:jy-hop .6s cubic-bezier(.3,1.6,.5,1)}
@keyframes jy-hop{30%{transform:translateY(-22px) scale(1.08,.94)}55%{transform:translateY(0) scale(.94,1.08)}75%{transform:translateY(-6px)}}
.jy-spin{animation:jy-spin .8s cubic-bezier(.3,1.4,.5,1)}
@keyframes jy-spin{50%{transform:translateY(-26px) rotate(180deg) scale(1.1)}to{transform:rotate(360deg)}}
.jy-tilt{animation:jy-tilt .5s}
@keyframes jy-tilt{25%{transform:rotate(-9deg)}50%{transform:rotate(7deg)}75%{transform:rotate(-4deg)}}
.jy-nudge{animation:jy-nudge 1.2s ease-in-out 2}
@keyframes jy-nudge{50%{transform:scale(1.07);filter:drop-shadow(0 0 10px #ffe36e)}}
.jy-pet-tap{cursor:pointer}
`;
  const st=document.createElement('style');st.textContent=css;document.head.append(st);
  const pal=['#ffd23f','#ff5d8f','#2ee6c2','#a67bff','#58c4ff','#ff9f1c'];
  const pick=a=>a[Math.floor(Math.random()*a.length)];
  function anim(el,frames,ms,ease='cubic-bezier(.2,.7,.3,1)'){
    document.body.append(el);
    if(!el.animate){setTimeout(()=>el.remove(),ms);return}
    const a=el.animate(frames,{duration:ms,easing:ease,fill:'forwards'});a.onfinish=()=>el.remove();
  }
  function spark(x,y,n=8,spread=60,kind='jy-star'){
    if(reduced.matches)return;
    for(let i=0;i<n;i++){
      const e=document.createElement('i');e.className=kind;e.style.left=x+'px';e.style.top=y+'px';e.style.setProperty('--c',pick(pal));
      const a=Math.PI*2*i/n+Math.random()*.6,r=spread*(.55+Math.random()*.6),dx=Math.cos(a)*r,dy=Math.sin(a)*r;
      anim(e,[{transform:'translate(0,0) scale(.3) rotate(0deg)',opacity:1},{transform:`translate(${dx}px,${dy-20}px) scale(1.15) rotate(160deg)`,opacity:1,offset:.6},{transform:`translate(${dx*1.15}px,${dy+25}px) scale(.4) rotate(300deg)`,opacity:0}],650+Math.random()*250);
    }
  }
  function ring(x,y,c,size=4){
    if(reduced.matches)return;
    const e=document.createElement('i');e.className='jy-ring';e.style.left=x+'px';e.style.top=y+'px';e.style.setProperty('--c',c||pick(pal));
    anim(e,[{transform:'scale(.4)',opacity:1},{transform:`scale(${size})`,opacity:0}],520);
  }
  let px=innerWidth/2,py=innerHeight/2,down=false,lastTrail=0,lastTouch=Date.now();
  addEventListener('pointerdown',e=>{px=e.clientX;py=e.clientY;down=true;lastTouch=Date.now();if(!inGame())return;ring(px,py,null,2.6);spark(px,py,5,28,'jy-dot')},true);
  addEventListener('pointermove',e=>{px=e.clientX;py=e.clientY;if(!down||!inGame()||reduced.matches)return;const n=performance.now();if(n-lastTrail<45)return;lastTrail=n;
    const s=document.createElement('i');s.className='jy-star';s.style.left=px+'px';s.style.top=py+'px';s.style.setProperty('--c',pick(pal));
    anim(s,[{transform:'scale(1) rotate(0)',opacity:1},{transform:`translate(${(Math.random()-.5)*30}px,${18+Math.random()*20}px) scale(.2) rotate(200deg)`,opacity:0}],600)},true);
  addEventListener('pointerup',()=>{down=false},true);
  addEventListener('pointercancel',()=>{down=false},true);

  const pet=()=>document.querySelector('.v3-pet,.gmsc,.g2-moon');
  function hop(el,cls='jy-hop'){if(!el||reduced.matches)return;el.classList.remove('jy-hop','jy-spin','jy-tilt');void el.offsetWidth;el.classList.add(cls);setTimeout(()=>el.classList.remove(cls),900)}
  const words=[['أحسنت','Well done'],['رائع','Great'],['ممتاز','Excellent'],['ما شاء الله','Amazing'],['جميل جدا','Lovely']];
  let streak=0,okCount=0,wordAt=0;
  function word(txt,big){
    if(reduced.matches)return;
    document.querySelectorAll('.jy-word').forEach(e=>e.remove());
    const e=document.createElement('div');e.className='jy-word'+(big?' big':'');e.textContent=txt;
    anim(e,[{transform:'translate(-50%,-50%) scale(.2) rotate(-12deg)',opacity:0},{transform:'translate(-50%,-50%) scale(1.15) rotate(3deg)',opacity:1,offset:.25},{transform:'translate(-50%,-50%) scale(1) rotate(0)',opacity:1,offset:.7},{transform:'translate(-50%,-90%) scale(.9)',opacity:0}],1300);
  }
  function plus(x,y){
    if(reduced.matches)return;
    const e=document.createElement('b');e.className='jy-plus';e.textContent='+1 ★';e.style.left=x+'px';e.style.top=y+'px';
    anim(e,[{transform:'translate(-50%,-50%) scale(.5)',opacity:1},{transform:'translate(-50%,-160%) scale(1.2)',opacity:1,offset:.5},{transform:'translate(-50%,-260%) scale(1)',opacity:0}],900);
  }
  function confetti(n=70,ms=2600){
    if(reduced.matches)return;
    for(let i=0;i<n;i++){
      const e=document.createElement('i');e.className='jy-conf';e.style.left=(Math.random()*100)+'vw';e.style.background=pick(pal);
      const drift=(Math.random()-.5)*160,rot=360+Math.random()*720,d=ms*(.6+Math.random()*.6);
      setTimeout(()=>anim(e,[{transform:'translateY(0) rotate(0)'},{transform:`translate(${drift}px,${innerHeight+60}px) rotate(${rot}deg)`}],d,'linear'),Math.random()*ms*.5);
    }
  }
  function fireworks(k=5){
    if(reduced.matches)return;
    for(let i=0;i<k;i++)setTimeout(()=>{const x=innerWidth*(.15+Math.random()*.7),y=innerHeight*(.15+Math.random()*.35);ring(x,y,pick(pal),6);spark(x,y,14,110)},i*320);
  }
  let lastG=null;
  function good(){
    if(G!==lastG){lastG=G;streak=0}
    streak++;okCount++;
    const b=document.querySelector('.g2-board,.gplay');
    let x=px,y=py;if(b&&!down){const r=b.getBoundingClientRect();if(y<r.top||y>r.bottom){x=r.left+r.width/2;y=r.top+r.height/2}}
    spark(x,y,10,70);ring(x,y,'#ffe36e',4);plus(x,y-20);
    const p=pet();hop(p,streak>=3&&streak%3===0?'jy-spin':'jy-hop');
    const now=Date.now();
    if(streak>=3&&streak%3===0){word((typeof num==='function'?num(streak):streak)+' × '+tt('رائع','Great'),true);fireworks(2)}
    else if(okCount%2===0&&now-wordAt>1500){const w=pick(words);word(tt(w[0],w[1]));wordAt=now}
  }
  function bad(){
    streak=0;
    const p=pet();hop(p,'jy-tilt');
    if(!reduced.matches){const e=document.createElement('b');e.className='jy-heart';e.textContent='💭';e.style.left=px+'px';e.style.top=py+'px';
      anim(e,[{transform:'translate(-50%,-50%) scale(.4)',opacity:1},{transform:'translate(-50%,-140%) scale(1)',opacity:0}],700)}
  }
  let lastWin=0;
  function win(){const n=Date.now();if(n-lastWin<3000)return;lastWin=n;confetti(90,2800);fireworks(6);hop(pet(),'jy-spin');streak=0}
  // Hook the shared sound helper, which every game calls on right, wrong and win.
  function hook(){
    if(typeof sfx!=='function'||sfx.__joy)return;
    const orig=sfx;
    const wrapped=function(k,a){
      const r=orig.apply(this,arguments);
      try{if(inGame()){if(k==='ok')good();else if(k==='no')bad();else if(k==='win')win()}}catch(_){}
      return r;
    };
    wrapped.__joy=1;sfx=wrapped;
  }
  hook();setInterval(hook,2000);
  // Watch for the end of a game (result screen) to throw confetti.
  let wasOver=false;
  setInterval(()=>{
    const over=!!(inGame()&&G.over);
    if(over&&!wasOver)win();
    wasOver=over;
    if(!inGame()){streak=0;return}
    ambient();
    // Idle helper: after a quiet moment, the friend waves and the instruction pulses.
    if(Date.now()-lastTouch>7000&&!G.over){lastTouch=Date.now();hop(pet(),'jy-hop');const h=document.querySelector('.g2-hint,.v3-say,.al-say');if(h){h.classList.remove('jy-nudge');void h.offsetWidth;h.classList.add('jy-nudge')}}
  },400);
  // Gentle bubbles and butterflies behind each game board.
  function ambient(){
    if(reduced.matches)return;
    const b=document.querySelector('.g2-board,.gplay');
    if(!b||b.querySelector(':scope>.jy-amb'))return;
    if(getComputedStyle(b).position==='static')b.style.position='relative';b.style.isolation='isolate';
    const a=document.createElement('div');a.className='jy-amb';a.setAttribute('aria-hidden','true');
    let h='';for(let i=0;i<7;i++)h+=`<i style="left:${8+i*13}%;width:${8+(i*5)%14}px;height:${8+(i*5)%14}px;animation-duration:${7+(i*3)%6}s;animation-delay:-${i*1.3}s"></i>`;
    ['🦋','🐝','🦋'].forEach((c,i)=>{h+=`<b style="left:${10+i*30}%;top:${12+i*9}%;animation-duration:${5+i}s;animation-delay:-${i}s">${c}</b>`});
    a.innerHTML=h;b.prepend(a);
  }
  // Tap the friend: a little jump, a giggle and hearts.
  addEventListener('click',e=>{
    if(!inGame())return;
    const p=e.target.closest&&e.target.closest('.v3-pet,.gmsc,.g2-moon');if(!p)return;
    hop(p,'jy-spin');try{typeof sfx==='function'&&sfx('tap')}catch(_){}
    if(reduced.matches)return;
    const r=p.getBoundingClientRect();
    for(let i=0;i<4;i++){const h=document.createElement('b');h.className='jy-heart';h.textContent=pick(['💖','💛','💜','⭐']);h.style.left=(r.left+r.width/2)+'px';h.style.top=(r.top+10)+'px';
      anim(h,[{transform:'translate(-50%,0) scale(.4)',opacity:1},{transform:`translate(${(i-1.5)*28-12}px,-90px) scale(1.1)`,opacity:0}],900+i*100)}
  },true);
})();
