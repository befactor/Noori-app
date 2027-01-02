/* Rabee: adhkar first, weekly habits table, choice of reciter, parents' lock, listening race and Ramadan.
   Every record stays in the same saved profile (S); nothing here deletes a child's progress. */
(function(){
'use strict';
const R='img/r/',A=()=>document.getElementById('app');
const im=(n,c,alt)=>'<img class="'+(c||'')+'" src="'+R+n+'.webp" alt="'+(alt||'')+'" draggable="false" onerror="this.style.visibility=\'hidden\'">';
const lg=d=>S.log[d]||(S.log[d]={p:[0,0,0,0,0],c:{},fast:0,adh:{}});
const act=(name,fn)=>{ACT[name]=fn},ACT={};
document.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(b&&ACT[b.dataset.a])ACT[b.dataset.a](b.dataset.v,b)});

/* ================= adhkar: all of them, one at a time in their order; the fifth one opens play ================= */
let AK={k:null,hi:0};
const said=m=>(todayLog().adh[m[0]]||0)>=adhNeed(m),every=()=>adhSync().concat(ADH),brief=x=>x.replace(/<br>.*/s,'').replace(/<[^>]+>/g,'');
const nowAk=()=>{const l=every();return l.find(m=>m[0]===(DH&&DH.id))||l.find(m=>m[0]===AK.k)||adhSync().find(m=>!said(m))||null};
/* one bead for each dhikr of this time; the fifth carries the lock of the games */
const beads7=m=>{const l=adhSync(),n=adhCount(),cur=l.findIndex(x=>m&&x[0]===m[0]);return '<div class="beads7"><button class="ar7" data-a="rbStep" data-v="-1" aria-label="'+t('السابق','Previous')+'">'+art4('ui-back')+'</button><button class="row7" data-a="rbAll" aria-label="'+t('كل الأذكار','All adhkar')+' '+num(l.filter(said).length)+'/'+num(l.length)+'">'+l.map((x,k)=>'<i class="'+(said(x)?'on ':'')+(k===cur?'now ':'')+(k===ADN-1?'key7':'')+'">'+(k===ADN-1?art4(n>=ADN?'ui-unlock':'ui-lock'):'')+'</i>').join('')+'</button><button class="ar7 nx7" data-a="rbStep" data-v="1" aria-label="'+t('التالي','Next')+'">'+art4('ui-back')+'</button></div>'};
/* what comes after the adhkar: the step that is still missing today, or play */
const then7=()=>{const g=jState();return !g.w?['data-a="go" data-v="surahs"','rt-mem',t('أحفظ القرآن','Memorize')]:!g.h?['data-a="nwDay"','ui-scroll',t('أسمع الحديث','Hear the hadith')]:unlocked()?['data-a="go" data-v="games"','ty-box',t('هيا نلعب','Let us play')]:['data-a="go" data-v="home"','ui-check',t('الرئيسية','Home')]};
function adhCard(){const l=adhSync(),m=nowAk(),end=!m,eve=isEve(),five=adhCount()>=ADN;
  const wrap=x=>scene4('scene4 dhikr4'+(end?' end4':''),eve?'sc-mosque':'br-street',(eve?t('أذكار المساء','Evening adhkar'):t('أذكار الصباح','Morning adhkar')),'data-a="leave"','rbAll',beads7(m)+x);
  if(end)return wrap('<div class="won4">'+art4('tch-cheer')+'<b>'+t('أحسنت'+nm()+'! قلت الأذكار كلها','Well done'+nm()+'! You said all the adhkar')+'</b>'+(todayLog().lk===2?'<small>'+t('الألعاب مغلقة من الوالدين اليوم.','Your parents locked the games today.')+'</small>':'')+'</div>'+
      '<button class="soft4" data-a="rbAll">'+t('كل الأذكار','All adhkar')+'</button>'+gold4(...then7()));
  const k=todayLog().adh[m[0]]||0,on=DH&&DH.id===m[0],hear=!!AF[m[0]],len=m[1].replace(/<[^>]+>/g,'').length,nx=five?then7():null;
  return wrap('<div class="verse4"><div class="ink4 fit4"><div class="dhikr '+(len<45?'xl':len<130?'lg':'')+'" lang="ar" dir="rtl">'+m[1]+'</div></div></div>'+
    '<div class="with7"><button class="sara4'+(hear&&!on&&!k?' call4':'')+'" '+(hear?'data-a="'+(on?'dhStop':'dhL')+'" data-v="'+m[0]+'"':'disabled')+'>'+art4(on?'tch-listen':'tch-point')+(hear?'<b>'+art4(on?'ui-pause':'ui-headphones')+(on?t('توقف','Stop'):t('استمع','Listen'))+'</b>':'<b>'+t('سبح معي','Say it with me')+'</b>')+'</button>'+
      (nx?'<button class="open7'+(AK.hi?' hi7':'')+'" '+nx[0]+'>'+art4(nx[1])+'<b>'+nx[2]+'</b></button>':'')+'</div>'+
    '<button class="sunBtn" data-a="adh" data-v="'+m[0]+'">'+art4('ui-check')+'<span>'+t('قلتها','I said it')+(m[2]>7?'<small dir="ltr">'+num(Math.min(k,m[2]))+' / '+num(m[2])+'</small>':m[2]>1?'<span class="beads4">'+[...Array(m[2])].map((_,i)=>'<i class="'+(i<k?'lit':'')+'"></i>').join('')+'</span>':'')+'</span></button>')}
act('rbStep',v=>{const l=adhSync(),m=nowAk(),i=l.findIndex(x=>m&&x[0]===m[0]);dhStop();sfx('tap');AK.k=l[i<0?(v>0?0:l.length-1):(i+ +v+l.length)%l.length][0];AK.hi=0;render()});
act('rbAk',v=>{closeModal();dhStop();AK.k=v;render()});
act('rbAll',()=>{const cur=nowAk();sheet4([['apGo','','rt-pray','بعد الصلاة','After the prayer'],['frGo','','pr-1','سنن الجمعة','Friday sunnahs']],
  [[isEve()?t('أذكار المساء','Evening adhkar'):t('أذكار الصباح','Morning adhkar'),adhSync()],[t('التسبيح','Tasbeeh'),ADH]].map(g=>'<h3>'+g[0]+'</h3><div class="pick4">'+g[1].map(m=>'<button data-a="rbAk" data-v="'+m[0]+'"'+(cur&&cur[0]===m[0]?' aria-current="true"':'')+'><span lang="ar" dir="rtl">'+brief(m[1])+'</span>'+(said(m)?art4('ui-check'):m[2]>1?'<small>×'+num(m[2])+'</small>':'')+'</button>').join('')+'</div>').join('')+'<p class="mute">'+t('القارئ: مشاري العفاسي','Reciter: Mishary Alafasy')+'</p>')});
/* the fifth one, said or listened to: the lock opens once a day, and the rest go on */
function five7(){if(adhCount()!==ADN||S.ad5===day())return;S.ad5=day();save();AK.hi=1;sfx('win');jState();if(unlocked()){todayLog().cel=1;save()}cheer(unlocked()?t('أحسنت'+nm()+'، فتحت الألعاب. نكمل بقية الأذكار؟','Well done'+nm()+', play is open. Shall we say the rest?'):t('أحسنت'+nm()+'، قلت خمسة أذكار. نكمل البقية؟','Well done'+nm()+', five adhkar. Shall we say the rest?'),true)}
const _r7=render;render=function(){if(V.v==='habits'&&!DH&&$('splash').hidden)five7();_r7()};
act('adh',v=>{const m=every().find(x=>x[0]===v);if(!m)return;const full=(todayLog().adh[v]||0)>=m[2];sfx('ok');AK.hi=0;if(said(m)&&(full||m[2]<=7)){dhStop();AK.k=null;
  five7();
  render()}});

/* ================= weekly habits table ================= */
const HB=[['bed','am','أرتب سريري','Make my bed','🛏️'],['teeth','am','أنظف أسناني','Brush my teeth','🪥'],['breakfast','am','أتناول فطوري','Eat breakfast','🥣'],['clothes','am','ألبس وأرتب ملابسي','Dress and fold clothes','👕'],['bag','am','أجهز حقيبتي','Pack my bag','🎒'],
 ['quran','pm','أقرأ القرآن','Read Quran','📖'],['help','pm','أساعد والدي','Help my parents','🍽️'],['homework','pm','أحل واجباتي','Do my homework','📝'],['ball','pm','ألعب رياضة','Play sport','⚽'],['plant','pm','أسقي النبات','Water the plant','🌱'],['water','pm','أشرب الماء','Drink water','💧'],
 ['toys','nt','أرتب ألعابي','Tidy my toys','🧸'],['bath','nt','أستحم','Take a bath','🛁'],['story','nt','أقرأ قصة','Read a story','📚'],['dua','nt','أقول دعاء النوم','Say the sleep dua','🤲'],['sleep','nt','أنام مبكرا','Sleep early','🌙']];
/* the five habits the app always had keep their ids, so their history shows in the table */
const OLD={d0:'quran',d1:'help',d2:'bed',d3:'teeth',d4:'story'},NEWID=k=>{for(const i in OLD)if(OLD[i]===k)return i;return 'k_'+k};
const keyOf=h=>OLD[h.id]||(/^k_/.test(h.id)?h.id.slice(2):null),lib=k=>HB.find(x=>x[0]===k);
const hName=h=>{const x=lib(keyOf(h));return x?t(x[2],x[3]):t(h.name,h.en||h.name)},hTime=h=>{const x=lib(keyOf(h));return x?x[1]:h.t||'pm'};
const mk=k=>{const x=lib(k);return{id:NEWID(k),name:x[2],en:x[3]}};
if((S.habSeed||0)<2){const o=S.custom.filter(h=>OLD[h.id]).length;if(o>=3)['breakfast','homework','toys','bath'].forEach(k=>{if(!S.custom.some(h=>h.id===NEWID(k)))S.custom.push(mk(k))});S.habSeed=2;save()}
const ico=(k,e)=>'<img class="rb-ic" src="'+R+k+'.webp" alt="" draggable="false" onerror="this.outerHTML=\'<span class=&quot;rb-ic&quot;>'+e+'</span>\'">';
const GR=[['am','صباحي','In the morning','tm-am','☀️'],['pm','بعد المدرسة','After school','tm-pm','🏠'],['nt','وقت النوم','Bedtime','tm-night','🌙']];
const DN=[['أحد','Sun'],['اثنين','Mon'],['ثلاثاء','Tue'],['أربعاء','Wed'],['خميس','Thu'],['جمعة','Fri'],['سبت','Sat']];
let WK=0;
function week(off){const d=new Date();d.setHours(12,0,0,0);d.setDate(d.getDate()-d.getDay()+7*(off||0));return [0,1,2,3,4,5,6].map(i=>{const x=new Date(d);x.setDate(d.getDate()+i);return x})}
function rowsOf(){return {pr:PR.map((p,i)=>({k:'p|'+i,n:t(p[0],p[1]),ic:ico('pr-'+i,['🌅','☀️','🌤️','🌇','🌃'][i]),f:l=>l.p&&l.p[i]})).concat([{k:'f|0',n:t('الصيام','Fasting'),ic:ico('tm-night','🌙'),f:l=>l.fast}]),
  h:g=>S.custom.filter(h=>hTime(h)===g).map(h=>{const x=lib(keyOf(h));return{k:'c|'+h.id,n:hName(h),ic:x?ico('hb-'+x[0],x[4]):hIcon(h),f:l=>l.c&&l.c[h.id]}})}}
const goalN=()=>S.wg||40,rewT=()=>S.wr&&S.rewards.includes(S.wr)?S.wr:S.rewards[0]||'';
function total(ds){const r=rowsOf(),all=r.pr.concat(r.h('am'),r.h('pm'),r.h('nt'));let n=0;ds.forEach(d=>{const l=S.log[day(d)];if(l)all.forEach(x=>{if(x.f(l))n++})});return n}
const CHK='<svg class="ck" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 13l4.5 4.5L19 7"/></svg>';
let WG='pr';
const wkGroups=()=>{const r=rowsOf();return [['pr','pr-1','صلاتي','Prayers',r.pr]].concat(GR.map(g=>[g[0],g[3],g[1],g[2],r.h(g[0])])).filter(g=>g[4].length)};
function weekCard(){const ds=week(WK),now=day(),gs=wkGroups(),g=gs.find(x=>x[0]===WG)||gs[0],tot=total(ds),go=goalN(),win=tot>=go;
  const line=x=>'<div class="wr4"><span>'+x.ic+'<b>'+esc(x.n)+'</b></span>'+ds.map((d,i)=>{const k=day(d),l=S.log[k],on=!!(l&&x.f(l)),fu=k>now;return '<button class="'+(on?'on':'')+(k===now?' td':'')+'" '+(fu?'disabled':'data-a="wk" data-v="'+esc(x.k)+'|'+k+'"')+' aria-label="'+esc(x.n)+' '+t(DN[i][0],DN[i][1])+'" aria-pressed="'+on+'"><i>'+(on?rIcon(thKey(),i%4):'')+'</i></button>'}).join('')+'</div>';
  return scene4('scene4 week4','br-street',WK===0?t('هذا الأسبوع','This week'):'<bdi dir="ltr">'+num(ds[0].getDate())+'/'+num(ds[0].getMonth()+1)+'</bdi>','data-a="leave"','wkMore',
    '<nav class="picks4">'+gs.map(x=>'<button data-a="wkTab" data-v="'+x[0]+'"'+(x===g?' aria-current="true"':'')+'>'+art4(x[1])+t(x[2],x[3])+'</button>').join('')+'</nav>'+
    '<div class="board4"><div class="wr4 wh4"><span></span>'+ds.map((d,i)=>'<b class="'+(day(d)===now?'td':'')+'">'+t(DN[i][0],DN[i][1])+'<small>'+num(d.getDate())+'</small></b>').join('')+'</div>'+g[4].map(line).join('')+'</div>'+
    '<div class="prize4'+(win?' won':'')+'">'+art4('ui-gift')+'<span><b>'+(win?t('وصلت! اطلب مكافأتك','You did it! Ask for your reward'):esc(rewT()||t('يختارها الوالدان','Parents choose')))+'</b><i><em style="width:'+Math.min(100,Math.round(tot/go*100))+'%"></em></i></span><strong dir="ltr">'+num(tot)+' / '+num(go)+'</strong></div>'+dayDock4())}
act('wkTab',v=>{WG=v;sfx('tap');render()});
act('wkMore',()=>sheet4([['wkEdit','','ui-gift','للوالدين: الجدول والمكافأة','Parents: chart and reward'],WK<0&&['wkGo',-WK,'ui-repeat','هذا الأسبوع','This week'],['wkGo',-1,'tm-am','الأسبوع السابق','Previous week']]));
act('wkGo',v=>{closeModal();WK=Math.min(0,WK+ +v);render()});
act('wk',v=>{const p=v.split('|'),k=p[0],id=p[1],d=p[2];if(!/^\d{4}-\d\d-\d\d$/.test(d)||d>day())return;const l=lg(d);let on;
  if(k==='p'){l.p=l.p||[0,0,0,0,0];on=l.p[+id]=l.p[+id]?0:1}else if(k==='c'){l.c=l.c||{};on=l.c[id]=!l.c[id]}else on=l.fast=l.fast?0:1;
  save();render();if(!on){sfx('tap');return}sfx('ok');
  const ds=week(WK),w=day(ds[0]);S.wd=S.wd||{};
  if(WK===0&&total(ds)>=goalN()&&!S.wd[w]){S.wd[w]=1;save();try{boom()}catch(e){}sfx('win');modal('<h2>'+t('وصلت إلى هدف الأسبوع','You reached the weekly goal')+esc(nm())+'!</h2><div class="rb-big">'+rIcon(thKey(),0)+'</div><p>'+(rewT()?t('مكافأتك: ','Your reward: ')+'<b>'+esc(rewT())+'</b>':'')+'</p><button class="btn" data-a="close">'+t('الحمد لله','Alhamdulillah')+'</button>');return}
  if(k==='p')say(t('تقبل الله صلاتك'+nm(),'May Allah accept your prayer'+nm()));else if(k==='f')say(t('تقبل الله صيامك'+nm(),'May Allah accept your fast'+nm()));else say(t('بارك الله فيك'+nm(),'Well done'+nm()))});
/* parents (PIN): picture cards of habits, the goal and the reward */
let HT='pm',HE='';
function wkModal(){const top=document.querySelector('#modal .card'),y=top?top.scrollTop:0;
  modal('<h2>'+t('جدول العادات','Habits chart')+'</h2><p class="mute">'+t('اضغط على الصورة لتضيف العادة أو تخفيها. ما أنجزه الطفل يبقى محفوظا.','Tap a picture to add or hide a habit. What the child has done stays saved.')+'</p>'+
   GR.map(g=>'<h3>'+t(g[1],g[2])+'</h3><div class="hbg">'+HB.filter(x=>x[1]===g[0]).map(x=>{const on=S.custom.some(h=>h.id===NEWID(x[0]));return '<button class="hbc '+(on?'on':'')+'" data-a="wkHb" data-v="'+x[0]+'" aria-pressed="'+on+'">'+ico('hb-'+x[0],x[4])+'<b>'+t(x[2],x[3])+'</b></button>'}).join('')+S.custom.filter(h=>!keyOf(h)&&hTime(h)===g[0]).map(h=>'<button class="hbc on" data-a="wkCd" data-v="'+esc(h.id)+'">'+hIcon(h)+'<b>'+esc(h.name)+'</b></button>').join('')+'</div>').join('')+
   '<h3>'+t('عادة أخرى','Another habit')+'</h3><div class="chips">'+GR.map(g=>'<button class="chip '+(HT===g[0]?'on':'')+'" data-a="wkT" data-v="'+g[0]+'">'+t(g[1],g[2])+'</button>').join('')+'</div><div class="row"><label class="field" style="flex:1">'+t('اسم العادة','Habit name')+'<input id="wkIn" maxlength="24"></label><button class="btn ghost sm wk-emo" data-a="wkEm" aria-label="'+t('اختر الصورة','Choose the picture')+'" style="align-self:flex-end">'+(HE?emo(HE):t('الصورة','Picture'))+'</button><button class="btn sm" data-a="wkAdd" style="align-self:flex-end">'+t('أضف','Add')+'</button></div>'+
   '<h3>'+t('هدف الأسبوع','Weekly goal')+'</h3><div class="row wk-goal"><button class="btn ghost sm" data-a="wkG" data-v="-5">−</button><b>'+num(goalN())+' '+t('نقطة','points')+'</b><button class="btn ghost sm" data-a="wkG" data-v="5">+</button></div>'+
   '<h3>'+t('المكافأة','Reward')+'</h3><div class="chips">'+S.rewards.map((r,i)=>'<button class="chip '+(rewT()===r?'on':'')+'" data-a="wkR" data-v="'+i+'">'+esc(r)+'</button>').join('')+'</div>'+
   '<button class="btn" data-a="wkEnd">'+t('تم','Done')+'</button>');const c=document.querySelector('#modal .card');if(c)c.scrollTop=y}
act('wkEdit',()=>askPin(()=>{closeModal();wkModal()}));
act('wkHb',v=>{const id=NEWID(v),had=S.custom.some(h=>h.id===id);S.custom=had?S.custom.filter(h=>h.id!==id):S.custom.concat([mk(v)]);save();wkModal()});
act('wkCd',(v,b)=>{if(!b.dataset.sure){b.dataset.sure=1;b.querySelector('b').textContent=t('إخفاء؟','Remove?');return}S.custom=S.custom.filter(h=>h.id!==v);save();wkModal()});
act('wkT',v=>{HT=v;const n=$('wkIn').value;wkModal();$('wkIn').value=n});
const wkAdd=()=>{const n=$('wkIn').value.trim();if(!n){$('wkIn').focus();return}if(!HE){wkPick(n,true);return}S.custom.push({id:'h'+Date.now(),name:n,t:HT,e:HE});HE='';save();wkModal()};
const wkPick=(n,add)=>emoPick(e=>{HE=e;wkModal();$('wkIn').value=n;if(add)wkAdd()},()=>{wkModal();$('wkIn').value=n});
act('wkAdd',wkAdd);act('wkEm',()=>wkPick($('wkIn').value.trim()));
act('wkG',v=>{S.wg=Math.max(5,Math.min(200,goalN()+ +v));save();wkModal()});
act('wkR',v=>{S.wr=S.rewards[+v];save();wkModal()});
act('wkEnd',()=>{closeModal();render()});


/* ================= choice of reciter ================= */
function recBtn(){return '<button class="btn ghost sm rb-rec" data-a="recOpen">🎧 '+t('القارئ: ','Reciter: ')+esc(recName())+'</button>'}
let SA=null;const saStop=()=>{if(SA){SA.pause();SA=null}document.querySelectorAll('[data-a="recTry"].on').forEach(b=>b.classList.remove('on'))};
function recModal(){modal('<h2>'+t('اختر القارئ','Choose the reciter')+'</h2><div class="list">'+RECS.map(r=>'<div class="item rcr '+(recNow()[0]===r[0]?'on':'')+'"><button class="btn ghost sm" data-a="recTry" data-v="'+r[0]+'" aria-label="'+t('استمع','Listen')+'">🔊</button><b class="g">'+t(r[2],r[3])+'</b><button class="btn sm" data-a="recSet" data-v="'+r[0]+'">'+(recNow()[0]===r[0]?'✓ '+t('المختار','Chosen'):t('اختره','Choose'))+'</button></div>').join('')+'</div><button class="btn ghost" data-a="recEnd">'+t('إغلاق','Close')+'</button>')}
act('recOpen',()=>{if(typeof IL!=='undefined'&&IL&&!IL.paused){const b=document.querySelector('#app [data-a="ilPause"]');if(b)b.click()}stopAu();recModal()});
act('recTry',(v,b)=>{const on=b.classList.contains('on');saStop();if(on)return;SA=new Audio(recUrl(1,1,v));b.classList.add('on');SA.onended=SA.onerror=saStop;const q=SA.play();q&&q.catch(saStop)});
act('recSet',v=>{saStop();S.rec=v;save();auOk=true;recModal();const id=V.id;if(V.v==='parent'||V.v==='surahs')render();sfx('ok')});
act('recEnd',()=>{saStop();closeModal();render()});

/* ================= listening race for children who do not read yet (3 to 5; anyone can switch) ================= */
const K=window.DWK,LC=[['red','#E5484D'],['blue','#2D8CFF'],['green','#2FA84F']];
const LR=window.LRace={st:()=>L,want:()=>S.rmode?S.rmode==='l':S.child.age<6,start};
let L=null,la=null,tok=0;
const aud=()=>la||(la=new Audio());
function play(sid,ay){return new Promise(res=>{const a=aud(),my=++tok;let end=false;const fin=ok=>{if(end)return;end=true;a.onended=a.onerror=null;res(my===tok?{ok,d:isFinite(a.duration)?a.duration:3}:null)};a.onended=()=>fin(true);a.onerror=()=>fin(false);a.src=recUrl(sid,ay);const q=a.play();q&&q.catch(()=>{if(my===tok)fin(false)})})}
const quiet=()=>{tok++;if(la)try{la.onended=la.onerror=null;la.pause()}catch(e){}};
const wait=ms=>new Promise(r=>setTimeout(r,ms));
function start(id){const s=K.sObj(id),n=s.v.length,p=S.surahs[id]||{},w=i=>s.v[i].split(/\s+/).length;
  const hi=p.stage==='done'?n-1:Math.max(0,Math.min(n-1,(p.ay||0)));let lo=0;
  /* up to three short ayahs in a row from what the child already knows */
  const ok=[];for(let a=0;a<=hi;a++){let k=a,c=w(a);while(k<hi&&k-a<2&&c+w(k+1)<=26){k++;c+=w(k)}ok.push([a,k])}
  const best=Math.max(...ok.map(x=>x[1]-x[0])),c=ok.filter(x=>x[1]-x[0]===best),pk=c[rnd(c.length)];lo=pk[0];
  const st=[];for(let a=lo;a<=pk[1];a++){st.push(['say',a]);st.push(['find',a])}
  L={id,st,i:0,miss:0,over:false,ph:'',opt:[],lit:-1,held:0};quiet();go('surahs',{race:1,lr:1});setTimeout(step,500)}
function draw(){if(V.lr&&V.v==='surahs')render()}
async function step(){const me=L;if(!me||me.over||!V.lr)return;const [k,a]=me.st[me.i],my=()=>L===me&&V.lr&&me.st[me.i]&&me.st[me.i][1]===a&&me.st[me.i][0]===k;
  if(k==='say'){me.ph='hear';me.held=0;draw();const r=await play(me.id,a);if(!r||!my())return;if(!r.ok)return fail();me.need=Math.max(1200,Math.min(9000,r.d*650));me.ph='hold';draw();say(t('دورك الآن'+nm(),'Your turn'+nm()))}
  else{const s=K.sObj(me.id),n=s.v.length,o=[a],q=shuffle([...Array(n).keys()].filter(x=>x!==a&&s.v[x]!==s.v[a]).sort((x,y)=>s.v[x].length-s.v[y].length).slice(0,6)),m=Math.min(S.child.age>=5?3:2,n);while(o.length<m&&q.length)o.push(q.pop());
    me.opt=shuffle(o);me.lit=-1;me.ph='ask';draw();let r=await play(me.id,a);if(!r||!my())return;if(!r.ok)return fail();await wait(450);
    for(let i=0;i<me.opt.length;i++){if(!my()||me.ph!=='ask')return;me.lit=i;draw();r=await play(me.id,me.opt[i]);if(!r||!my())return;if(!r.ok)return fail();await wait(300)}
    me.lit=-1;me.ph='pick';draw()}}
function fail(){if(!L)return;L.ph='net';draw()}
function next(){const me=L;me.i++;me.ph='go';me.lit=-1;sfx('ok');move();
  if(me.i>=me.st.length){me.over=true;const o=K.sst(me.id);if(me.miss<=2)o.r=1;S.rv=S.rv||{};S.rv[me.id]=day();save();K.keepStars(me.id);setTimeout(()=>{if(L===me){sfx('win');draw();say(t('أحسنت'+nm(),'Well done'+nm()))}},900)}
  else setTimeout(()=>{if(L===me)step()},1000)}
const pos=()=>(3+72*L.i/L.st.length).toFixed(1)+'%';
function move(){const c=$('lrCar');if(c){c.style.right=pos();c.classList.remove('go');void c.offsetWidth;c.classList.add('go')}document.querySelectorAll('.lr-dots i').forEach((x,j)=>x.classList.toggle('on',j<L.i))}
const sw=()=>'<div class="chips lr-sw"><button class="chip '+(LR.want()?'on':'')+'" data-a="lrMode" data-v="l">👂 '+t('أستمع','I listen')+'</button><button class="chip '+(LR.want()?'':'on')+'" data-a="lrMode" data-v="r">🔤 '+t('أقرأ','I read')+'</button></div>';
function html(){const s=K.sObj(L.id),car=S.car||0;
  const hd='<div class="row"><button class="btn ghost sm" data-a="dwOut">'+t('رجوع','Back')+'</button><b style="flex:1">'+t('سباق الاستماع · ','Listening race · ')+esc(sName(s))+'</b><span class="pill">★ '+num(K.allStars())+'</span></div>'+sw();
  const road='<div class="lr-road art"><img class="lr-gate" src="'+R+'lr-gate.webp" alt="" onerror="this.remove()"><span class="lr-car" id="lrCar" style="right:'+pos()+'"><img class="lr-kid" src="'+chHead()+'" alt=""><img src="'+R+'lr-car.webp" alt="" onerror="this.outerHTML=DWK.carSvg(DWK.CARS['+car+'][0])"></span></div><div class="lr-dots">'+L.st.map((x,j)=>'<i class="'+(j<L.i?'on':'')+'"></i>').join('')+'</div>';
  if(L.over){const st=L.miss<=2?3:L.miss<=5?2:1;return hd+road+'<div class="card lr-end"><h2>'+t('وصلت إلى خط النهاية'+nm()+'!','You reached the finish line'+nm()+'!')+'</h2><div class="bigst">'+K.starRow(st)+'</div><button class="btn lr-big" data-a="lrGo" data-v="'+L.id+'" aria-label="'+t('سباق جديد','New race')+'">🔁<span>'+t('سباق جديد','New race')+'</span></button><button class="btn ghost" data-a="dwOut">'+t('خريطة السور','Surah map')+'</button></div>'}
  let b;
  if(L.ph==='net')b='<p>'+t('لم يصل صوت القارئ. تأكد من الإنترنت ثم أعد.','The recitation did not load. Check the internet and try again.')+'</p><button class="btn" data-a="lrAgain">'+t('أعد المحاولة','Try again')+'</button>';
  else if(L.st[Math.min(L.i,L.st.length-1)][0]==='say'||L.ph==='hear'||L.ph==='hold'){const on=L.ph==='hold';b='<div class="lr-ear '+(L.ph==='hear'?'on':'')+'">👂<i></i><i></i><i></i></div><button class="lr-mic '+(on?'on':'')+'" id="lrMic" '+(on?'':'disabled')+' aria-label="'+t('اضغط مطولا وأنت تكرر الآية','Hold while you repeat the ayah')+'"><svg viewBox="0 0 120 120"><circle cx="60" cy="60" r="54"/><circle class="p" id="lrP" cx="60" cy="60" r="54"/></svg><span>🎤</span>'+(on?'<em>👆</em>':'')+'</button><p class="mute">'+(on?t('اضغط على الميكروفون وكرر الآية بصوتك','Hold the microphone and repeat the ayah'):t('استمع إلى الآية','Listen to the ayah'))+'</p>'}
  else b='<button class="lr-ear lr-q '+(L.ph==='ask'&&L.lit<0?'on':'')+'" data-a="lrAgain" aria-label="'+t('اسمع الآية مرة أخرى','Hear the ayah again')+'">👂<i></i><i></i><i></i></button><div class="lr-lamps n'+L.opt.length+'">'+L.opt.map((o,i)=>'<button class="lr-lamp '+(L.lit===i?'lit':'')+'" style="--k:'+LC[i][1]+'" data-a="lrPick" data-v="'+i+'" '+(L.ph==='pick'?'':'disabled')+' aria-label="'+t('الفانوس ','Lantern ')+num(i+1)+'"><img src="'+R+'lr-lamp-'+LC[i][0]+'.webp" alt="" onerror="this.outerHTML=\'<span class=lr-lf>🏮</span>\'"></button>').join('')+'</div><p class="mute">'+(L.ph==='pick'?t('أي فانوس قال الآية التي سمعتها؟','Which lantern said the ayah you heard?'):t('استمع إلى الفوانيس','Listen to the lanterns'))+'</p>';
  return hd+road+'<div class="card lr-card">'+b+'</div>'}
const _vs=vSurahs;vSurahs=function(){return V.lr&&L?html():_vs()};
const _goL=go;go=function(v,o){if(!(o&&o.lr))quiet();_goL(v,o);AK={k:null,more:false};if(v!=='habits')WK=0};
act('lrMode',v=>{const id=V.lr&&L?L.id:(window.dwR()||{}).id;S.rmode=v;save();if(!id)return;quiet();if(v==='l')start(id);else{L=null;K.raceFull(id)}});
act('lrGo',v=>start(+v));act('dwOut',()=>{quiet();L=null});
act('lrAgain',()=>{if(L){quiet();step()}});
act('lrPick',(v,b)=>{if(!L||L.ph!=='pick')return;const a=L.st[L.i][1],s=K.sObj(L.id);if(L.opt[+v]===a||s.v[L.opt[+v]]===s.v[a]){b.classList.add('yes');next()}else{L.miss++;sfx('no');b.classList.add('no');setTimeout(()=>{if(L&&L.ph==='pick'){quiet();step()}},700)}});
/* hold to recite: the car drives only while the child is holding */
let hold=0;const hTick=ts=>{if(!hold||!L||L.ph!=='hold')return;L.held+=Math.min(60,ts-hold);hold=ts;const p=Math.min(1,L.held/L.need),c=$('lrP');if(c)c.style.strokeDashoffset=339*(1-p);const k=$('lrCar');if(k)k.style.right=(3+72*(L.i+p)/L.st.length).toFixed(1)+'%';if(p>=1){hold=0;next();return}requestAnimationFrame(hTick)};
document.addEventListener('pointerdown',e=>{const m=e.target.closest&&e.target.closest('#lrMic');if(!m||!L||L.ph!=='hold')return;e.preventDefault();m.classList.add('dn');hold=performance.now();requestAnimationFrame(hTick)});
['pointerup','pointercancel'].forEach(n=>document.addEventListener(n,()=>{hold=0;const m=$('lrMic');if(m)m.classList.remove('dn')}));
document.addEventListener('contextmenu',e=>{if(e.target.closest&&e.target.closest('#lrMic'))e.preventDefault()});

/* ================= Ramadan ================= */
/* first day of Ramadan and length of the month by the Umm al-Qura calculation; the sighting can move it a day */
const RT=[['2026-02-18',30],['2027-02-08',29],['2028-01-28',29],['2029-01-16',29],['2030-01-05',30],['2030-12-26',29],['2031-12-16',29],['2032-12-04',30],['2033-11-23',30],['2034-11-12',30],['2035-11-01',30],['2036-10-21',29]];
const UT=s=>Date.UTC(+s.slice(0,4),+s.slice(5,7)-1,+s.slice(8,10)),D1=864e5;
window.ramadan=function(today){const n=UT(today||window.RSIM||day());for(const [s,len] of RT){const adj=(S.rm||{})[s]||{s:0,l:0},a=UT(s)+adj.s*D1,m=Math.max(29,Math.min(30,len+(adj.l||0))),e=a+m*D1;
  if(n<a)return{k:'before',left:(a-n)/D1,key:s,date:a};if(n<e)return{k:'in',d:(n-a)/D1+1,left:(e-n)/D1,key:s,len:m};if(n<e+3*D1)return{k:'eid',d:(n-e)/D1+1,key:s}}return{k:'none'}};
const dy=n=>S.lang==='ar'?(n===1?'يوم واحد':n===2?'يومان':n<=10?num(n)+' أيام':num(n)+' يوما'):n+(n===1?' day':' days');
const dfmt=ms=>new Date(ms).toLocaleDateString(S.lang==='ar'?'ar-EG-u-nu-latn':'en-GB',{day:'numeric',month:'long',year:'numeric',timeZone:'UTC'});
function rmTile(){const r=ramadan();return r.k==='in'?t('اليوم ','Day ')+num(r.d):r.k==='eid'?t('عيد مبارك','Eid Mubarak'):r.k==='before'?t('بعد ','In ')+dy(r.left):''}
function rmHtml(){const r=ramadan();let c='';
  if(r.k==='in')c='<div class="rm-n"><small>'+t('اليوم','Today is day')+'</small><b>'+num(r.d)+'</b><small>'+t('من رمضان','of Ramadan')+'</small></div><div class="rm-e">'+(r.left===1?t('العيد المتوقع غدا إن شاء الله','Eid is expected tomorrow, insha Allah'):t('العيد المتوقع بعد ','Eid is expected in ')+dy(r.left))+'</div><div class="rm-days">'+[...Array(r.len)].map((_,i)=>'<i class="'+(i+1<r.d?'p':i+1===r.d?'n':'')+'">'+num(i+1)+'</i>').join('')+'</div>';
  else if(r.k==='eid')c='<div class="rm-n eid"><small>'+t('تقبل الله منا ومنكم','May Allah accept from us and you')+'</small><b>'+t('عيد مبارك','Eid Mubarak')+'</b><small>'+esc(S.child.name||'')+'</small></div>';
  else if(r.k==='before')c='<div class="rm-n"><small>'+t('بقي على رمضان','Until Ramadan')+'</small><b>'+num(r.left)+'</b><small>'+(S.lang==='ar'?(r.left>=3&&r.left<=10?'أيام':'يوما'):'days')+'</small></div><div class="rm-e">'+t('أول رمضان المتوقع: ','Expected first day: ')+dfmt(r.date)+'</div>';
  const w=week(0),wd=(d,i)=>'<button class="'+(S.log[day(d)]&&S.log[day(d)].fast?'on':'')+'" '+(day(d)>day()?'disabled':'data-a="fastD" data-v="'+day(d)+'"')+'>'+t(DN[i][0],DN[i][1])+'<b>'+num(d.getDate())+'</b></button>';
  return '<div class="row"><button class="btn ghost sm" data-a="leave">'+t('رجوع','Back')+'</button><b style="flex:1">'+t('رمضان','Ramadan')+'</b></div><div class="card rm-c">'+c+'</div>'+
   '<button class="card rm-g" data-a="rmDraw">'+im('ic-ramadan','rm-i')+'<span><b>'+t('ألوان رمضان','Ramadan colours')+'</b><small>'+t('لون الفانوس والهلال والمسجد وغيرها','Colour the lantern, the crescent, the mosque and more')+'</small></span></button>'+
   '<div class="card"><h2>'+t('صيامي هذا الأسبوع','My fasting this week')+'</h2><div class="wk">'+w.map(wd).join('')+'</div></div>'+
   (r.key?'<button class="btn ghost sm" data-a="rmSet">'+t('للوالدين: تعديل موعد رمضان','Parents: adjust the Ramadan date')+'</button><p class="mute rm-m">'+t('المواعيد محسوبة، وثبوت الهلال قد يغيرها يوما.','Dates are calculated; the moon sighting can move them by a day.')+'</p>':'')}
function rmModal(){const k=ramadan().key;if(!k)return;const a=(S.rm=S.rm||{})[k]||(S.rm[k]={s:0,l:0}),len=RT.find(x=>x[0]===k)[1]+(a.l||0),ch=(act,v,on,x)=>'<button class="chip '+(on?'on':'')+'" data-a="'+act+'" data-v="'+v+'">'+x+'</button>';
  modal('<h2>'+t('موعد رمضان','Ramadan date')+'</h2><p class="mute">'+t('أول يوم من رمضان حسب ثبوت الهلال في بلدكم:','First day of Ramadan by the sighting in your country:')+'</p><div class="chips rm-ch">'+[-1,0,1].map(x=>ch('rmS',x,a.s===x,dfmt(UT(k)+x*D1))).join('')+'</div><p class="mute">'+t('عدد أيام الشهر:','Days in the month:')+'</p><div class="chips rm-ch">'+[29,30].map(x=>ch('rmL',x,len===x,num(x))).join('')+'</div><button class="btn" data-a="wkEnd">'+t('تم','Done')+'</button>')}
act('rmSet',()=>askPin(()=>{closeModal();rmModal()}));
act('rmS',v=>{const k=ramadan().key;S.rm[k].s=+v;save();rmModal()});
act('rmL',v=>{const k=ramadan().key;S.rm[k].l=+v-RT.find(x=>x[0]===k)[1];save();rmModal()});
act('rmDraw',()=>{if(!unlocked()){lockMsg();return}go('games');const b=document.querySelector('#app [data-a="game"][data-v="lantern"]');if(b)b.click()});

/* ================= the child's character: eight illustrated children ================= */
const chOf=a=>'ch-'+(a.g==='girl'?'g':'b')+(a.ch>=1&&a.ch<=4?a.ch:1);
const CHN={boy:[['بالطاقية','With a cap'],['بالحقيبة','With a school bag'],['لاعب الكرة','Football player'],['القارئ','The reader']],girl:[['بالحقيبة','With a school bag'],['بسلة الزهور','With a flower basket'],['بالحجاب الأصفر','With a yellow hijab'],['القارئة','The reader']]};
window.chHead=()=>R+chOf(avOf(S))+'-h.webp';
const _av=avOf;avOf=function(s){const a=_av(s);a.ch=(s&&s.av&&s.av.ch)||1;return a};
avSvg=function(a){return '<svg viewBox="0 0 100 100" aria-hidden="true"><rect width="100" height="100" fill="'+(a.g==='girl'?'#FFE3EE':'#D5F0FF')+'"/><image href="'+R+chOf(a)+'-h.webp" x="2" y="4" width="96" height="96"/></svg>'};
avModal=function(){const a=AVT,g=a.g==='girl'?'girl':'boy';
  modal('<section class="prompt4 avatar4"><h2>'+t('شخصيتي','My character')+'</h2><div>'+['boy','girl'].map(k=>'<button class="soft4" aria-pressed="'+(k===g)+'" data-a="avSet" data-k="g" data-v="'+k+'">'+(k==='girl'?t('بنت','Girl'):t('ولد','Boy'))+'</button>').join('')+'</div><div>'+CHN[g].map((n,j)=>'<button aria-pressed="'+(a.ch===j+1)+'" data-a="avSet" data-k="ch" data-v="'+(j+1)+'" aria-label="'+t(...n)+'">'+art4('ch-'+g[0]+(j+1))+'</button>').join('')+'</div><button class="sunBtn" data-a="avSave">'+t('هذا أنا','This is me')+'</button><button class="soft4" data-a="close">'+t('إلغاء','Cancel')+'</button></section>')};

/* ================= learning games: choose what to learn, then the game; the question is heard before play ================= */
const WN=['صفر','واحد','اثنان','ثلاثة','أربعة','خمسة','ستة','سبعة','ثمانية','تسعة','عشرة','أحد عشر','اثنا عشر','ثلاثة عشر','أربعة عشر','خمسة عشر','ستة عشر','سبعة عشر','ثمانية عشر','تسعة عشر','عشرون'];
window.nWord=n=>S.lang==='ar'?WN[n]||String(n):String(n);
const TPI={mix:()=>'<i>أ</i><i>B</i><i>3</i>',let:()=>'<i>أ</i><i>ب</i><i>ت</i>',en:()=>'<i>A</i><i>B</i><i>C</i>',num:()=>'<i>1</i><i>2</i><i>3</i>',shp:()=>[0,1,2].map(i=>shp(SH[i],['#FF7EB6','#4FC3F7','#FFB74D'][i])).join(''),col:()=>[0,1,3].map(i=>'<u style="background:'+CLR[i][2]+'"></u>').join('')};
const TPO=['mix','let','en','num','shp','col'],tpOf=()=>TOP2.find(x=>x[0]===S.topic)||TOP2[0],spk='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9h4l5-5v16l-5-5H3zM16 8q4 4 0 8m3-11q7 7 0 14"/></svg>';
/* the toy shelf: four boxes, big pictures, and one tap starts the level the child reached */
let GT='toys';
const lvOf=id=>Math.min(10,((S.glv||{})[id]||{}).u||1),stOf=id=>{const x=((S.glv||{})[id]||{}).s||{};return Object.values(x).reduce((a,b)=>a+b,0)};
const gm4=(id,cl)=>{const g=GAMES.find(x=>x[0]===id)||ARC[id]&&[id,...ARC[id]];if(!g)return '';return '<div class="toy4 '+(cl||'')+'"><button data-a="game" data-v="'+id+'"><img src="img/n/ic-game-'+id+'.webp" alt="" draggable="false"><b>'+t(g[1],g[2])+'</b></button><button class="lv4" data-a="gmap" data-v="'+id+'" aria-label="'+t('خريطة المراحل','Level map')+'">'+art4('n/badge-star')+num(lvOf(id))+'</button></div>'};
const pl4=(a,v,img,ar,en,cl)=>'<div class="toy4 '+(cl||'')+'"><button data-a="'+a+'" data-v="'+v+'"><img src="img/'+img+'.webp" alt="" draggable="false"><b>'+t(ar,en)+'</b></button></div>';
const GTB=[['toys','n/ic-games','ألعاب','Toys'],['think','n/ic-game-next','أفكر','Think'],['learn','ty-blocks','أتعلم','Learn'],['pray','pr-1','أصلي','Pray']];
const play4=()=>{const girl=avOf(S).g==='girl',h=new Date().getHours(),B={
  toys:()=>'<div class="g2-tiles toys4 t3">'+pl4('draw','','n/ic-draw','أرسم وألون','Draw','wide')+['ice','juice','balloons','lantern'].map(x=>gm4(x)).join('')+'</div>',
  think:()=>'<div class="toys4 t2">'+['pairs','odd','seq','count','next'].map((x,i)=>gm4(x,i?'':'wide')).join('')+'</div>',
  learn:()=>'<nav class="picks4 top4">'+TPO.map(k=>{const x=TOP2.find(y=>y[0]===k);return '<button data-a="lnT" data-v="'+k+'"'+(tpOf()[0]===k?' aria-current="true"':'')+' aria-label="'+t(x[1],x[2])+'"><span dir="ltr">'+TPI[k]()+'</span>'+t(x[1],x[2]).replace(/^حروف /,'').replace(/ letters$/i,'')+'</button>'}).join('')+'</nav><div class="toys4 t2">'+Object.keys(ARC).map((x,i)=>gm4(x,i?'':'wide')).join('')+'</div>',
  pray:()=>'<p class="cap5">'+t('أشاهد الصلاة كاملة','Watch the whole prayer')+'</p><nav class="picks4 pr5" aria-label="'+t('أشاهد الصلاة كاملة','Watch the whole prayer')+'">'+[['الفجر','Fajr'],['الظهر','Dhuhr'],['العصر','Asr'],['المغرب','Maghrib'],['العشاء','Isha']].map((x,i)=>'<button data-a="slShow" data-v="'+i+'">'+art4('pr-'+i)+t(x[0],x[1])+'</button>').join('')+'</nav><div class="toys4 t2">'+pl4('wuShow',0,'g/drop','الوضوء خطوة بخطوة','Wudu, step by step','wide')+gm4('wudu')+pl4('slGo',0,'r/ps-2-'+(girl?'g':'b'),'أرتب خطوات الصلاة','Put the prayer in order')+pl4('slGo',1,'r/ps-5-'+(girl?'g':'b'),'ماذا نقول في الصلاة؟','What do we say in prayer?')+pl4('apGo','','r/rt-pray','أذكار بعد الصلاة','After the prayer')+'</div>'};
  return scene4('scene4 play4','br-room-pm',t('ألعب','Play'),'data-a="leave"','gmMore','<nav class="picks4">'+GTB.map(x=>'<button data-a="gmT" data-v="'+x[0]+'"'+(x[0]===GT?' aria-current="true"':'')+'>'+art4(x[1])+t(x[2],x[3])+'</button>').join('')+'</nav>'+B[GT]()+dock4('games'))};
const _vg=vGames;vGames=function(){if(V.sub==='learn'){GT='learn';delete V.sub}return V.sub||typeof DR!=='undefined'&&DR.on?_vg():play4()};
const _tpg=tip;tip=function(){return V.v==='games'||V.v==='game'||V.v==='print'?null:_tpg()};
window.toyTab=v=>{GT=v;delete V.sub};
act('gmT',v=>{GT=v;sfx('tap');render()});
act('gmap',v=>{if(!unlocked()){lockMsg();return}closeModal();GL.picker(v)});
act('gmMore',()=>sheet4([['tMute','',S.mute?'ui-headphones':'ui-pause',S.mute?'شغل الصوت':'اكتم الصوت',S.mute?'Sound on':'Mute'],['jLock','','ui-lock','للوالدين: أغلق الألعاب','Parents: lock games']],'<p class="mute">'+t('الرقم على كل لعبة هو المرحلة. اضغط عليه لترى كل المراحل. الصعوبة حسب العمر: ','The number on each game is its level. Tap it to see all levels. Difficulty by age: ')+num(S.child.age)+'</p>'));
/* inside a game: the same round buttons, and the light bulb holds the rest */
const _vgm=vGame;vGame=function(){const h=_vgm(),i=h.indexOf('</div>'),x=h.slice(0,i).match(/<b(?: [^>]*)?>([\s\S]*?)<\/b>/);if(!/^<div class="row">/.test(h)||!x)return h;return '<div class="row readTop4"><button data-a="leave" aria-label="'+t('رجوع','Back')+'">'+art4('ui-back')+'</button><b>'+x[1]+'</b><button data-a="gmHelp" aria-label="'+t('خيارات','Options')+'">'+art4('ui-bulb')+'</button></div>'+h.slice(i+6)};
/* drawing: what is not needed at every moment waits behind the light bulb */
const DRM=[['dSave','','n/ic-draw','احفظ الصورة','Save picture'],['dClr','','ui-hide','امسح الكل','Clear all']];
act('drMore',()=>sheet4(DRM,'<h3>'+t('اختر صورة للتلوين','Pick a picture to color')+'</h3><div class="pg4">'+DPG.map(p=>'<button data-a="dPage" data-v="'+p[0]+'">'+(p[0]==='free'?'<i></i>':'<img src="img/r/cp-'+p[0]+'.webp" alt="" loading="lazy">')+'<b>'+t(p[2],p[3])+'</b></button>').join('')+'</div>'));
document.addEventListener('click',e=>{const b=e.target.closest('#modal .kit4 [data-a]');if(b&&/^(dSave|dClr|dPage|pitem|ptype)$/.test(b.dataset.a))closeModal()},true);
act('gmHelp',()=>{const id=G&&G.id;if(!id)return;sheet4([['gmAgain',id,'ui-repeat','من الأول','Start again'],['gmap',id,'ui-flag','كل المراحل','All levels'],['tMute','',S.mute?'ui-headphones':'ui-pause',S.mute?'شغل الصوت':'اكتم الصوت',S.mute?'Sound on':'Mute']].concat(id==='lantern'?DRM:[]))});
act('gmAgain',v=>{closeModal();GL.start(v,window.GLN==null?lvOf(v)-1:window.GLN)});
{const _rg=render;render=function(){_rg.apply(this,arguments);const a=$('app');if(a){const g=V.v==='game'&&!!G;a.classList.toggle('ing4',g);document.body.classList.toggle('ingame4',g);if(g)a.dataset.g=G.id;else delete a.dataset.g}}}
act('lnT',v=>{if(!unlocked()){lockMsg();return}S.topic=v;save();sfx('tap');GT='learn';V={v:'games'};render()});
const _go=go;go=function(v,o){const back=v==='games'&&V.v==='game'&&G&&G.arc;_go(v,o);if(back&&V.v==='games'){V.sub='learn';render()}};
/* true when the teacher really has a voice for the whole sentence */
const canSay=x=>{if(S.mute)return false;if(S.lang!=='ar')return canSpeak();try{if(window.saraHas&&saraHas(x)&&VC&&VC.state==='running')return true;const p=VC&&VC.state==='running'&&vParse2(x);return !!p&&!p.rest}catch(e){return false}};
let AQ=0,aqEnd=null;
window.askQ=function(g){const my=++AQ,x=t(g.q.s[0],g.q.s[1]),said=canSay(x);g.ask=g.waiting=true;g.askPic=!said;
  aqEnd=()=>{if(my!==AQ)return;AQ++;g.ask=g.waiting=false;if(G===g&&V.v==='game')aqDraw()};const end=aqEnd;aqDraw();
  if(said){sayL(x,S.lang,()=>setTimeout(end,250));setTimeout(end,9000)}else setTimeout(end,3500)};
const aqSoon=g=>{g.ask=g.waiting=true;setTimeout(()=>{if(G===g&&!g.over&&V.v==='game')askQ(g);else g.ask=g.waiting=false},30)};
const _an=arcNext;arcNext=function(){_an();aqSoon(G)};
const _ngr=newGame;newGame=function(id){_ngr(id);if(G&&G.id==='arun')aqSoon(G)};
function aqDraw(){const c=document.querySelector('#app .card.gplay'),g=G;if(!c)return;c.querySelectorAll('.aq,.aq-re').forEach(e=>e.remove());if(!g||!g.arc||g.over||V.v!=='game')return;
  if(!g.ask){c.insertAdjacentHTML('beforeend','<button class="aq-re" data-a="aqAgain" aria-label="'+t('اسمع السؤال مرة أخرى','Hear the question again')+'">'+spk+'</button>');return}
  const q=g.q;c.insertAdjacentHTML('beforeend','<div class="aq'+(g.askPic?' pic':'')+'"><button class="aq-ear" data-a="aqAgain" aria-label="'+t('اسمع السؤال مرة أخرى','Hear the question again')+'">'+spk+'</button><b>'+t(q.s[0],q.s[1])+'</b>'+(g.askPic?'<span class="aq-p">'+optH(q.tp,q.i)+'</span>':'')+'<button class="btn" data-a="aqGo">'+t('ابدأ اللعب','Start')+'</button></div>')}
act('aqAgain',()=>{if(G&&G.arc&&!G.over&&!G.lock&&(G.ask||!G.waiting))askQ(G)});
act('aqGo',()=>{shh();if(aqEnd)aqEnd()});

window.RB={im,ico,lib,keyOf,NEWID,HB,hName,weekCard,adhCard,wkModal,RT,UT,D1,dfmt,dy,lg,act,DN,rmModal,chOf};
/* ================= screens ================= */
const _tip=tip;tip=function(){if(V.v==='home'&&V.sub==='ramadan')return null;if(V.v==='surahs'&&V.lr)return null;return _tip()};
const lockCard=()=>{const d=todayLog();return '<div class="card" id="rbLock"><h2>'+t('الألعاب اليوم','Games today')+'</h2><p class="mute">'+(unlocked()?t('مفتوحة الآن.','Open now.'):d.lk===2?t('أغلقتها حتى نهاية اليوم. تعود غدا إلى خطوات اليوم.','You locked them until the end of today. Tomorrow the daily steps apply again.'):t('مغلقة حتى يكمل الطفل خطوات اليوم.','Closed until the daily steps are done.'))+'</p>'+(unlocked()?'<button class="btn" data-a="jLock">🔒 '+t('أغلق الألعاب الآن','Lock the games now')+'</button>':'<button class="btn" data-a="jOpen">🔓 '+t('افتح الألعاب اليوم','Open the games today')+'</button>')+'</div>'};
const SCN=[['games','الألعاب','Games'],['draw','الرسم والتلوين','Drawing'],['stories','القصص','Stories'],['print','المطبوعات','Printables'],['book','الملصقات','Stickers'],['quran','القرآن','Quran'],['hadith','الأحاديث','Hadith'],['habits','العادات والأذكار','Habits and adhkar'],['ramadan','رمضان (العداد والصيام)','Ramadan (counter and fasting)']];
const scCard=()=>'<div class="card" id="rbSc"><h2>'+t('ما الذي يحسب من وقت الشاشة','What counts as screen time')+'</h2><p class="mute">'+t('القسم غير المحسوب يوقف العداد ويبقى مفتوحا بعد انتهاء الوقت. يمكنك تغييره في أي يوم.','A section that does not count pauses the timer and stays open when time is up. Change it any day.')+'</p><div class="list">'+SCN.map(x=>'<button class="item sc-r" data-a="scT" data-v="'+x[0]+'" role="switch" aria-checked="'+counts(x[0])+'"><b class="g">'+t(x[1],x[2])+'</b><small>'+(counts(x[0])?t('يحسب','Counts'):t('لا يحسب','Free'))+'</small><span class="sc-s '+(counts(x[0])?'on':'')+'"><i></i></span></button>').join('')+'</div><p class="mute">'+t('حسب اليوم: ','Counted today: ')+num(Math.floor((S.cu[day()]||0)/60))+t(' دقيقة',' min')+(S.limit?t(' من ',' of ')+num(S.limit+(S.extra[day()]||0)):t(' · لا يوجد حد يومي',' · no daily limit'))+'</p></div>';
act('scT',v=>{S.sc=Object.assign({},S.sc);S.sc[v]=counts(v)?0:1;save();scSync();const c=$('rbSc');if(c)c.outerHTML=scCard()});
const _rr=render;render=function(){if($('splash').hidden&&scGate())return;_rr();const a=A();if(!a)return;
  if(V.v==='home'&&V.sub==='ramadan'){$('nav').hidden=true;a.innerHTML=(window.rmPage||rmHtml)();return}

  if(V.v==='surahs'&&!V.race&&!V.cert&&!a.querySelector('.rb-rec')){const m=a.querySelector('.map,.list');if(m)m.insertAdjacentHTML('beforebegin',recBtn())}
  if(V.v==='surahs'&&V.race&&!V.lr&&!a.querySelector('.lr-sw')){const r=a.querySelector('.row');if(r)r.insertAdjacentHTML('afterend',sw())}
  if(V.v==='lesson'&&!a.querySelector('.rb-rec')){const c=a.querySelector('.card');if(c)c.insertAdjacentHTML('beforebegin',recBtn())}
  if(V.v==='game'&&G&&G.arc)aqDraw();
  if(V.v==='games'&&V.sub!=='learn'&&!(typeof DR!=='undefined'&&DR.on)&&unlocked()&&!a.querySelector('.rb-lk')){const r=a.querySelector('.row');if(r)r.insertAdjacentHTML('beforeend','<button class="btn ghost sm rb-lk" data-a="jLock">🔒 '+t('أغلق الألعاب','Lock games')+'</button>')}
  if(V.v==='parent'&&ptab==='set'&&!a.querySelector('#rbLock')){const c=a.querySelector('.card');if(c){const pc=$('cLim')&&$('cLim').closest('.card');if(pc)pc.insertAdjacentHTML('afterend',scCard());c.insertAdjacentHTML('beforebegin',lockCard());c.insertAdjacentHTML('afterend','<div class="card"><h2>'+t('صوت القارئ','Reciter')+'</h2>'+recBtn()+'</div>')}}};
if($('splash').hidden)render();
})();
