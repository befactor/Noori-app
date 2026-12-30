/* Funk, the 3D platformer, as one more game in Noori's games list.
   It opens over the app in a full-screen frame, only while games are unlocked
   and screen time is left, and closes itself when time runs out. */
(function(){
  function ok(){try{return unlocked()&&!timeUp}catch(e){return false}}
  function prof(){try{return (S.child&&S.child.name)||'me'}catch(e){return 'me'}}
  function ar(){try{return S.lang!=='en'}catch(e){return true}}
  var ICON='<img class="cv-p" src="img/n/ic-game-funk.webp" alt="" draggable="false">';
  var css=document.createElement('style');
  css.textContent='.cv-t{display:flex;flex-direction:column;align-items:center;gap:2px;text-align:center;border:0;border-radius:24px;padding:7px 7px 11px;box-shadow:0 6px 0 rgba(0,0,0,.12);font:inherit;cursor:pointer;min-width:0}.cv-p{display:block;width:100%;aspect-ratio:1;object-fit:cover;border-radius:18px;margin-bottom:4px}.cv-t b{font-size:19px}.cv-t span{font-size:13.5px;line-height:1.5;opacity:.9}.fk-tile{background:linear-gradient(160deg,#ffe0a8,#ffb866);color:#3c1905}'+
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
    var b=document.createElement('button');b.type='button';b.className='fk-tile cv-t';
    b.innerHTML=ICON+'<b>Funk</b><span>'+(ar()?'مغامرة ثلاثية الأبعاد: اجمع التفاح':'3D adventure: collect the apples')+'</span>';
    b.onclick=open;
    var rv=host.querySelector('.rv-tile');host.insertBefore(b,rv?rv.nextSibling:host.firstChild);
  }
  function start(){
    add();
    var app=document.getElementById('app');
    if(app)new MutationObserver(function(){setTimeout(add,0)}).observe(app,{childList:true,subtree:true});
    window.addEventListener('pagehide',close);
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();
