/* Noori new design: swaps the old drawings for the new illustrations.
   It only changes pictures and classes; every button keeps its own action. */
(function(){
  var N='img/n/';
  var NAVI={home:'mascot',surahs:'ic-quran',games:'ic-games',print:'ic-print',habits:'ic-habits'};
  function pic(n,c){return '<img class="nz'+(c?' '+c:'')+'" src="'+N+n+'.webp" alt="" draggable="false">'}
  function st(){try{return (typeof V!=='undefined'&&V)?V:{}}catch(e){return {}}}
  function child(){try{return (typeof S!=='undefined'&&S&&S.child)?S.child:{}}catch(e){return {}}}
  function isEmoji(el){return el&&!el.querySelector('img,svg')&&/[\u2600-\u27BF\uD83C-\uDBFF]/.test(el.textContent||'')}

  function deco(){
    var v=st(),c=child(),b=document.body;
    var view=(v.v||'')+(v.sub?'-'+v.sub:'');
    if(b.dataset.view!==view)b.dataset.view=view;
    var g=c.gender==='girl'?'girl':'boy';
    if(b.dataset.g!==g)b.dataset.g=g;
    var app=document.getElementById('app');if(!app)return;

    /* Teacher Sara beside every hint bubble */
    app.querySelectorAll('.teach').forEach(function(t){
      if(t.querySelector('img.tch'))return;
      var f=t.querySelector(':scope>svg,:scope>img');
      t.insertAdjacentHTML('afterbegin',pic('teacher','tch'));
      var im=t.querySelector('img.tch');
      if(f){f.classList.add('nz-old');im.addEventListener('click',function(){f.dispatchEvent(new MouseEvent('click',{bubbles:true}))})}
    });

    /* Bottom navigation */
    var nav=document.getElementById('nav');
    if(nav)nav.querySelectorAll('button').forEach(function(el){
      if(el.querySelector('img.nz'))return;var n=NAVI[el.dataset.v];if(!n)return;
      [].slice.call(el.children).forEach(function(ch){if(ch.tagName==='SPAN'&&!ch.classList.contains('lk')&&isEmoji(ch))ch.classList.add('nz-old')});
      el.insertAdjacentHTML('afterbegin',pic(n,'nvi'));
    });

    /* Rewards: clapping teacher on certificates */
    app.querySelectorAll('.cert').forEach(function(el){
      if(el.querySelector('img.chr'))return;el.insertAdjacentHTML('afterbegin',pic('teacher-cheer','chr'));
    });
  }

  var tm=0;function later(){clearTimeout(tm);tm=setTimeout(deco,0)}
  function start(){
    deco();
    var mo=new MutationObserver(later);
    ['app','nav'].forEach(function(id){var e=document.getElementById(id);if(e)mo.observe(e,{childList:true,subtree:true})});
    window.addEventListener('pageshow',later);
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();
