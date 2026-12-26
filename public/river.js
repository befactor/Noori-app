/* Funk's River, the 3D surfing game, as one more game in Noori's games list.
   It opens over the app in a full-screen frame, only while games are unlocked
   and screen time is left, and closes itself when time runs out. */
(function(){
  function ok(){try{return unlocked()&&!timeUp}catch(e){return false}}
  function prof(){try{return (S.child&&S.child.name)||'me'}catch(e){return 'me'}}
  function ar(){try{return S.lang!=='en'}catch(e){return true}}
  var ICON='<span class="rv-pic"></span>';
  var css=document.createElement('style');
  css.textContent='.rv-tile{position:relative;display:flex;flex-direction:column;align-items:center;gap:5px;text-align:center;border:0;border-radius:24px;padding:8px 8px 12px;background:linear-gradient(160deg,#a8ecdf,#4fb9b4);box-shadow:0 6px 0 rgba(0,0,0,.12);color:#06363c;font:inherit;cursor:pointer;grid-column:1/-1}'+
    '.rv-pic{display:block;width:100%;height:150px;border-radius:18px;background:url(river/tex/lv-jungle.webp?v=2) center 62%/cover;animation:rvp 15s infinite}'+
    '@keyframes rvp{0%,18%{background-image:url(river/tex/lv-jungle.webp?v=2)}20%,38%{background-image:url(river/tex/lv-rose.webp?v=2)}40%,58%{background-image:url(river/tex/lv-night.webp?v=2)}60%,78%{background-image:url(river/tex/lv-blossom.webp?v=2)}80%,98%{background-image:url(river/tex/lv-sky.webp?v=2)}}'+
    '.rv-tile b{font-size:20px}.rv-tile span{font-size:14px;opacity:.9}.rv-tile .rv-pic{opacity:1}@media (prefers-reduced-motion:reduce){.rv-pic{animation:none}}'+
    '#rv{position:fixed;inset:0;z-index:9999;background:#0b3c45}#rv iframe{width:100%;height:100%;border:0;display:block}'+
    '#rv button{position:fixed;top:calc(max(12px,env(safe-area-inset-top)) + 60px);left:14px;z-index:2;border:0;border-radius:20px;padding:8px 16px;font:700 15px system-ui,sans-serif;background:rgba(255,255,255,.82);color:#06363c}';
  document.head.appendChild(css);
  var timer=null;
  function close(){var f=document.getElementById('rv');if(f)f.remove();clearInterval(timer);timer=null}
  function open(){
    if(!ok()){try{lockMsg()}catch(e){}return}
    close();
    var f=document.createElement('div');f.id='rv';
    f.innerHTML='<iframe src="river/index.html?v=3&l='+(ar()?'ar':'en')+'&p='+encodeURIComponent(prof())+'" allow="fullscreen; autoplay" title="Funk River"></iframe><button type="button">'+(ar()?'رجوع':'Back')+'</button>';
    f.querySelector('button').onclick=close;
    document.body.appendChild(f);
    timer=setInterval(function(){if(!ok())close()},1000);
  }
  function add(){
    var v;try{v=V}catch(e){return}
    if(!v||v.v!=='games'||document.querySelector('.rv-tile'))return;
    try{if(DR&&DR.on)return}catch(e){}
    var host=document.querySelector('#app .g2-tiles')||(document.querySelector('#app .ln-h')?null:document.querySelector('#app .gtl'));
    if(!host)return;
    var b=document.createElement('button');b.type='button';b.className='rv-tile';
    b.innerHTML=ICON+'<b>'+(ar()?'نهر فنك':"Funk\'s River")+'</b><span>'+(ar()?'تزلج واقفز وطر فوق الشلالات: عشر مراحل':'Surf, jump and glide over waterfalls: ten worlds')+'</span>';
    b.onclick=open;
    host.insertBefore(b,host.firstChild);
  }
  function start(){
    add();
    var app=document.getElementById('app');
    if(app)new MutationObserver(function(){setTimeout(add,0)}).observe(app,{childList:true,subtree:true});
    window.addEventListener('pagehide',close);
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();
