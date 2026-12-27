/* Funk's River, the 3D surfing game, as one more game in Noori's games list.
   It opens over the app in a full-screen frame, only while games are unlocked
   and screen time is left, and closes itself when time runs out. */
(function(){
  function ok(){try{return unlocked()&&!timeUp}catch(e){return false}}
  function prof(){try{return (S.child&&S.child.name)||'me'}catch(e){return 'me'}}
  function ar(){try{return S.lang!=='en'}catch(e){return true}}
  /* the sound the parents chose (S.rv, parents' page): the water, or one surah */
  function snd(){try{var x=S.rv;if(!x||x.m!=='surah')return '&snd=water';var q=Q.find(function(y){return y.id===+x.su}),r=RECS.find(function(y){return y[0]===x.r})||recNow();return q?'&snd=surah&su='+q.id+'&n='+q.v.length+'&rb='+encodeURIComponent('https://everyayah.com/data/'+r[1]+'/'):'&snd=water'}catch(e){return ''}}
  window.RVSND=snd;
  var ICON='<img class="cv-p" src="img/r/cv-river.webp" alt="" draggable="false">';
  var css=document.createElement('style');
  css.textContent='.rv-tile{background:linear-gradient(160deg,#a8ecdf,#4fb9b4);color:#06363c}'+
    '#rv{position:fixed;inset:0;z-index:9999;background:#0b3c45}#rv iframe{width:100%;height:100%;border:0;display:block}'+
    '#rv button{position:fixed;top:calc(max(12px,env(safe-area-inset-top)) + 60px);left:14px;z-index:2;border:0;border-radius:20px;padding:8px 16px;font:700 15px system-ui,sans-serif;background:rgba(255,255,255,.82);color:#06363c}';
  document.head.appendChild(css);
  var timer=null;
  function close(){var f=document.getElementById('rv');if(f)f.remove();clearInterval(timer);timer=null}
  function open(){
    if(!ok()){try{lockMsg()}catch(e){}return}
    close();
    var f=document.createElement('div');f.id='rv';
    f.innerHTML='<iframe src="river/index.html?v=4&l='+(ar()?'ar':'en')+'&p='+encodeURIComponent(prof())+snd()+'" allow="fullscreen; autoplay" title="Funk River"></iframe><button type="button">'+(ar()?'رجوع':'Back')+'</button>';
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
    var b=document.createElement('button');b.type='button';b.className='rv-tile cv-t';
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
