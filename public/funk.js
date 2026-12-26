/* Funk, the 3D platformer, as one more game in Noori's games list.
   It opens over the app in a full-screen frame, only while games are unlocked
   and screen time is left, and closes itself when time runs out. */
(function(){
  function ok(){try{return unlocked()&&!timeUp}catch(e){return false}}
  function prof(){try{return (S.child&&S.child.name)||'me'}catch(e){return 'me'}}
  function ar(){try{return S.lang!=='en'}catch(e){return true}}
  var ICON='<svg viewBox="0 0 64 64" aria-hidden="true"><circle cx="32" cy="34" r="22" fill="#f6c98b"/><path d="M14 22 10 4l16 10zM50 22l4-18-16 10z" fill="#f6c98b"/><path d="M15 19 13 9l8 6zM49 19l2-10-8 6z" fill="#f29b8b"/><ellipse cx="32" cy="42" rx="11" ry="8" fill="#fff3dc"/><circle cx="24" cy="32" r="4" fill="#fff"/><circle cx="40" cy="32" r="4" fill="#fff"/><circle cx="25" cy="33" r="2.2" fill="#3a2412"/><circle cx="41" cy="33" r="2.2" fill="#3a2412"/><circle cx="32" cy="40" r="2.6" fill="#3a2412"/><path d="M14 52q18 8 36 0" stroke="#e23d3d" stroke-width="5" fill="none" stroke-linecap="round"/></svg>';
  var css=document.createElement('style');
  css.textContent='.fk-tile{display:flex;flex-direction:column;align-items:center;gap:6px;text-align:center;border:0;border-radius:24px;padding:14px 10px;background:linear-gradient(160deg,#ffe0a8,#ffb866);box-shadow:0 6px 0 rgba(0,0,0,.12);color:#3c1905;font:inherit;cursor:pointer}'+
    '.fk-tile svg{width:64px;height:64px;animation:fkbob 2.4s ease-in-out infinite}.fk-tile b{font-size:18px}.fk-tile span{font-size:14px;opacity:.85}'+
    '@keyframes fkbob{50%{transform:translateY(-5px) rotate(-4deg)}}@media (prefers-reduced-motion:reduce){.fk-tile svg{animation:none}}'+
    '#fk{position:fixed;inset:0;z-index:9999;background:#3c1905}#fk iframe{width:100%;height:100%;border:0;display:block}'+
    '#fk button{position:fixed;top:calc(max(10px,env(safe-area-inset-top)) + 46px);left:max(10px,env(safe-area-inset-left));z-index:2;border:0;border-radius:20px;padding:8px 18px;font:700 16px system-ui,sans-serif;background:rgba(255,255,255,.9);color:#3c1905}';
  document.head.appendChild(css);
  var timer=null;
  function close(){var f=document.getElementById('fk');if(f)f.remove();clearInterval(timer);timer=null}
  function open(){
    if(!ok()){try{lockMsg()}catch(e){}return}
    close();
    var f=document.createElement('div');f.id='fk';
    f.innerHTML='<iframe src="funk/index.html?v=8&p='+encodeURIComponent(prof())+'" allow="fullscreen; autoplay" title="Funk"></iframe><button type="button">'+(ar()?'رجوع':'Back')+'</button>';
    f.querySelector('button').onclick=close;
    document.body.appendChild(f);
    timer=setInterval(function(){if(!ok())close()},1000);
  }
  function add(){
    var v;try{v=V}catch(e){return}
    if(!v||v.v!=='games'||document.querySelector('.fk-tile'))return;
    try{if(DR&&DR.on)return}catch(e){}
    var host=document.querySelector('#app .g2-tiles')||(document.querySelector('#app .ln-h')?null:document.querySelector('#app .gtl'));
    if(!host)return;
    var b=document.createElement('button');b.type='button';b.className='fk-tile';
    b.innerHTML=ICON+'<b>Funk</b><span>'+(ar()?'مغامرة ثلاثية الأبعاد: اجمع التفاح':'3D adventure: collect the apples')+'</span>';
    b.onclick=open;
    host.appendChild(b);
  }
  function start(){
    add();
    var app=document.getElementById('app');
    if(app)new MutationObserver(function(){setTimeout(add,0)}).observe(app,{childList:true,subtree:true});
    window.addEventListener('pagehide',close);
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();
