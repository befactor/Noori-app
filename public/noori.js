/* Noori new design: swaps the old drawings for the new illustrations.
   Preserve existing actions, profile storage and lesson sequencing. */
(function(){
  var N='img/n/';
  var GAMEI=['pairs','odd','seq','count','next','afoot','abask','arun'];
  var NAVI={home:'mascot',surahs:'ic-quran',games:'ic-games',print:'ic-print',habits:'ic-habits'};
  function pic(n,c){return '<img class="nz'+(c?' '+c:'')+'" src="'+N+n+'.webp" alt="" draggable="false">'}
  function st(){try{return (typeof V!=='undefined'&&V)?V:{}}catch(e){return {}}}
  function child(){try{return (typeof S!=='undefined'&&S&&S.child)?S.child:{}}catch(e){return {}}}
  function isEmoji(el){return el&&!el.querySelector('img,svg')&&/[\u2600-\u27BF\uD83C-\uDBFF]/.test(el.textContent||'')}

  // index.html uses style 2 for the hijab. Normalize the display copy,
  // including profiles created before a parent changed the child's gender.
  if(typeof avOf==='function' && typeof avModal==='function'){
    var readAvatar=avOf, openEditor=avModal;
    avOf=function(profile){
      var avatar=readAvatar(profile);
      if(profile && profile.child && profile.child.gender) avatar.g=profile.child.gender;
      if(avatar.g==='girl') avatar.hs=2;
      return avatar;
    };
    avModal=function(){
      if(AVT.g==='girl') AVT.hs=2;
      openEditor();
      var modal=document.getElementById('modal');
      modal.querySelectorAll('[data-a="avSet"][data-k="g"]').forEach(function(btn){
        btn.textContent=btn.textContent.replace(/^(👧|👦)\s*/,'');
      });
      if(AVT.g==='girl'){
        modal.querySelectorAll('[data-a="avSet"][data-k="hs"]').forEach(function(btn){
          btn.hidden=btn.dataset.v!=='2';
        });
      }
    };
  }

  function deco(){
    var v=st(),c=child(),b=document.body;
    var view=(v.v||'')+(v.sub?'-'+v.sub:'');
    if(b.dataset.view!==view)b.dataset.view=view;
    var g=c.gender==='girl'?'girl':'boy';
    if(b.dataset.g!==g)b.dataset.g=g;
    var app=document.getElementById('app');if(!app)return;

    var ar=document.documentElement.dir!=='ltr';
    var draw=app.querySelector('.gtl [data-a="draw"] .emo');
    if(draw&&!draw.querySelector('.nz')){
      draw.dataset.icon='draw';
      draw.innerHTML=pic('ic-draw');
    }
    /* 3D icon for each game in the games list */
    app.querySelectorAll('.item[data-a="game"][data-v]').forEach(function(b){
      var e=b.querySelector('.emo');
      if(e&&!e.querySelector('.nz')&&GAMEI.indexOf(b.dataset.v)>=0){e.dataset.icon='game';e.innerHTML=pic('ic-game-'+b.dataset.v);}
    });
    var sound=app.querySelector('.bgmb');
    if(sound){
      sound.setAttribute('aria-label',ar?'صوت الخلفية':'Background audio');
      sound.setAttribute('aria-pressed',String(!sound.classList.contains('off')));
    }
    var firstDhikr=app.querySelector('.item.dh');
    var adhkar=firstDhikr && firstDhikr.closest('.card');
    var heading=adhkar && adhkar.querySelector('h2');
    var banner=app.querySelector('.bnr');
    if(heading&&banner&&!app.querySelector('.nz-jump')){
      var jump=document.createElement('button');
      jump.className='btn sm nz-jump';
      jump.textContent=heading.textContent;
      jump.addEventListener('click',function(){
        adhkar.tabIndex=-1;
        adhkar.focus({preventScroll:true});
        adhkar.scrollIntoView({block:'start'});
      });
      banner.after(jump);
    }

    /* During recitation the lesson uses the child’s avatar for their turn. */
    app.querySelectorAll('.teach').forEach(function(t){
      if(t.querySelector('img.tch'))return;
      var f=t.querySelector(':scope>svg,:scope>img');
      var myTurn=v.v==='lesson' && typeof IL!=='undefined' && IL && IL.turn==='c';
      t.insertAdjacentHTML('afterbegin',myTurn ? pic(g,'tch nz-pupil') : pic('teacher','tch'));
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
    document.addEventListener('click',function(e){
      if(e.target.closest('.bgmb'))later();
    });
    window.addEventListener('pageshow',later);
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();

/* Tab icon: the Noori mascot */
(function(){if(!document.querySelector('link[rel~="icon"]')){var l=document.createElement('link');l.rel='icon';l.href='img/n/mascot.webp';document.head.appendChild(l)}})();

/* Load Funk, the 3D platformer, into the games list */
(function(){var s=document.createElement('script');s.src='funk.js?v=20261220b';document.body.appendChild(s);var r=document.createElement('script');r.src='river.js?v=3';document.body.appendChild(r)})();
/* Levels for every Noori game */
(function(){var s=document.createElement('script');s.src='glevels.js?v=20261220b';document.body.appendChild(s)})();
