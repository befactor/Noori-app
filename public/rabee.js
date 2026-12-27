/* Rabee: adhkar first, weekly habits table, choice of reciter, parents' lock, listening race and Ramadan.
   Every record stays in the same saved profile (S); nothing here deletes a child's progress. */
(function(){
'use strict';
const R='img/r/',A=()=>document.getElementById('app');
const im=(n,c,alt)=>'<img class="'+(c||'')+'" src="'+R+n+'.webp" alt="'+(alt||'')+'" draggable="false" onerror="this.style.visibility=\'hidden\'">';
const lg=d=>S.log[d]||(S.log[d]={p:[0,0,0,0,0],c:{},fast:0,adh:{}});
const act=(name,fn)=>{ACT[name]=fn},ACT={};
document.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(b&&ACT[b.dataset.a])ACT[b.dataset.a](b.dataset.v,b)});

/* ================= adhkar: one at a time, five complete the day ================= */
let AK={i:null,all:false};
const said=m=>(todayLog().adh[m[0]]||0)>=adhNeed(m);
function dhRow(a){const L=todayLog(),n=L.adh[a[0]]||0,on=DH&&DH.id===a[0];
  return '<div class="item dh"><div class="g"><div class="dhikr" lang="ar" dir="rtl">'+a[1]+'</div><div class="row"><button class="btn ghost sm" data-a="'+(on?'dhStop':'dhL')+'" data-v="'+a[0]+'">'+(on?t('أوقف','Stop'):t('استمع','Listen'))+'</button><button class="btn sm rb-said" data-a="adh" data-v="'+a[0]+'">✓ '+t('قلتها','I said it')+'</button></div></div><span class="pill '+(n>=a[2]?'ok':'')+'">'+num(Math.min(n,a[2]))+'/'+num(a[2])+'</span></div>'}
function adhCard(){const list=adhSync(),n=Math.min(ADN,adhCount()),done=n>=ADN;
  let i=DH?list.findIndex(m=>m[0]===DH.id):-1;if(i<0)i=AK.i!=null?AK.i:list.findIndex(m=>!said(m));if(i<0||i>=list.length)i=0;
  const dots='<div class="rb-five" role="img" aria-label="'+num(n)+'/'+num(ADN)+'">'+[0,1,2,3,4].map(k=>'<i class="'+(k<n?'on':'')+'">'+(k<n?rIcon(thKey(),k):num(k+1))+'</i>').join('')+'</div>';
  const g=jState(),left=[g.w?'':t('الحفظ','memorizing'),g.h?'':t('الحديث','the hadith')].filter(Boolean);
  const end=done?'<div class="rb-done"><b>'+t('اكتمل ذكرك اليومي','Your daily dhikr is complete')+'</b><span>'+(unlocked()?t('الألعاب مفتوحة الآن.','The games are open now.'):todayLog().lk===2?t('الألعاب مغلقة من الوالدين اليوم.','Your parents locked the games today.'):t('بقي لفتح الألعاب: ','Left to open the games: ')+left.join(t(' و',' and ')))+'</span>'+(unlocked()?'<button class="btn" data-a="go" data-v="games">'+t('هيا نلعب','Let us play')+'</button>':'')+'</div>':'';
  return '<div class="card" id="rbAdh"><div class="row"><h2 style="flex:1">'+(isEve()?t('أذكار المساء','Evening adhkar'):t('أذكار الصباح','Morning adhkar'))+'</h2><span class="pill '+(done?'ok':'go')+'">'+num(n)+'/'+num(ADN)+'</span></div>'+dots+end+
   (AK.all?'<div class="list">'+list.map(dhRow).join('')+'</div><h3>'+t('التسبيح','Tasbeeh')+'</h3><div class="list">'+ADH.map(dhRow).join('')+'</div>':
    '<div class="rb-one">'+dhRow(list[i])+'<div class="row rb-nav"><button class="btn ghost sm" data-a="rbAk" data-v="'+((i+list.length-1)%list.length)+'">'+t('السابق','Previous')+'</button><span class="mute">'+num(i+1)+t(' من ',' of ')+num(list.length)+'</span><button class="btn ghost sm" data-a="rbAk" data-v="'+((i+1)%list.length)+'">'+t('التالي','Next')+'</button></div></div>')+
   '<button class="btn ghost sm" data-a="rbAll">'+(AK.all?t('اعرض ذكرا واحدا','Show one at a time'):t('كل الأذكار والتسبيح','All adhkar and tasbeeh'))+'</button></div>'}
act('rbAk',v=>{dhStop();AK.i=+v;render()});
act('rbAll',()=>{dhStop();AK.all=!AK.all;render()});
let was5=null;
act('adh',v=>{const m=MORN.concat(ADH).find(x=>x[0]===v);if(!m)return;if(said(m)){AK.i=null;if(!AK.all)render()}sfx('ok')});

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
function weekCard(){const ds=week(WK),now=day(),r=rowsOf();
  const line=x=>{let c=0;const cs=ds.map((d,i)=>{const k=day(d),l=S.log[k],on=!!(l&&x.f(l)),fu=k>now;if(on)c++;return '<button class="wc c'+i+(on?' on':'')+(k===now?' td':'')+(fu?' fu':'')+'" '+(fu?'disabled':'data-a="wk" data-v="'+esc(x.k)+'|'+k+'"')+' aria-label="'+esc(x.n)+' '+t(DN[i][0],DN[i][1])+'" aria-pressed="'+on+'">'+(on?rIcon(thKey(),i%4):k===now?CHK:'')+'</button>'}).join('');
    return '<div class="wr"><span class="wn">'+x.ic+'<b>'+esc(x.n)+'</b></span>'+cs+'<span class="wp">'+num(c)+'/'+num(7)+'</span></div>'};
  const head=(cls,ic,n)=>'<div class="wg '+cls+'">'+ic+'<b>'+n+'</b></div>';
  const tot=total(ds),go=goalN(),rng=num(ds[0].getDate())+'/'+num(ds[0].getMonth()+1)+' – '+num(ds[6].getDate())+'/'+num(ds[6].getMonth()+1);
  return '<div class="card" id="rbWeek"><h2 class="wt">'+t('جدولي الأسبوعي','My weekly chart')+'</h2><div class="row wk-nav"><button class="btn ghost sm" data-a="wkGo" data-v="-1" aria-label="'+t('الأسبوع السابق','Previous week')+'">'+t('السابق','Previous')+'</button><b dir="rtl">'+(WK===0?t('هذا الأسبوع','This week'):rng)+'</b><button class="btn ghost sm" data-a="wkGo" data-v="1" '+(WK>=0?'disabled':'')+' aria-label="'+t('الأسبوع التالي','Next week')+'">'+t('التالي','Next')+'</button></div>'+
   '<p class="wk-how"><i class="on">'+rIcon(thKey(),0)+'</i><span>'+t('اضغط الدائرة عندما تنجز','Tap the circle when you have done it')+'</span></p>'+
   '<div class="wtb"><div class="wr wh"><span class="wn"><b>'+esc(S.child.name||t('عاداتي','My habits'))+'</b></span>'+ds.map((d,i)=>'<span class="wd c'+i+(day(d)===now?' td':'')+'">'+(day(d)===now?'<em>'+t('اليوم','Today')+'</em>':'')+t(DN[i][0],DN[i][1])+'<i>'+num(d.getDate())+'</i></span>').join('')+'<span class="wp">'+t('المجموع','Total')+'</span></div>'+
   head('pr',ico('pr-1','🕌'),t('صلواتي وصيامي','Prayers and fasting'))+r.pr.map(line).join('')+
   GR.map(g=>{const x=r.h(g[0]);return x.length?head(g[0],ico(g[3],g[4]),t(g[1],g[2]))+x.map(line).join(''):''}).join('')+'</div>'+
   '<div class="wf"><div class="a"><span>'+t('المكافأة','Reward')+'</span><b>'+esc(rewT()||t('يختارها الوالدان','Parents choose'))+'</b></div><div class="b"><span>'+t('الهدف','Goal')+'</span><b>'+num(go)+'</b></div><div class="c"><span>'+t('المجموع','Total')+'</span><b>'+num(tot)+'</b></div></div>'+
   '<div class="bar"><i style="width:'+Math.min(100,Math.round(tot/go*100))+'%"></i></div>'+(tot>=go?'<p class="rb-win">'+t('وصلت إلى هدف الأسبوع، اطلب مكافأتك','You reached the weekly goal, ask for your reward')+'</p>':'')+
   '<button class="btn ghost sm" data-a="wkEdit">'+t('للوالدين: تعديل الجدول والمكافأة','Parents: edit the chart and reward')+'</button></div>'}
act('wkGo',v=>{WK=Math.min(0,WK+ +v);render()});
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

vHabits=function(){adhSync();return back(t('أذكاري وعاداتي','My adhkar and habits'))+adhCard()+weekCard()};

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
const _goL=go;go=function(v,o){if(!(o&&o.lr))quiet();_goL(v,o);AK.i=null;if(v!=='habits')WK=0};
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
  modal('<h2>'+t('اختر شخصيتك','Choose your character')+'</h2><div class="avrow ch-g"><button class="chip '+(g==='boy'?'on':'')+'" data-a="avSet" data-k="g" data-v="boy">'+t('ولد','Boy')+'</button><button class="chip '+(g==='girl'?'on':'')+'" data-a="avSet" data-k="g" data-v="girl">'+t('بنت','Girl')+'</button></div><div class="ch-grid">'+[1,2,3,4].map(i=>'<button class="ch-c '+((a.ch||1)===i?'on':'')+'" data-a="avSet" data-k="ch" data-v="'+i+'" aria-label="'+t(CHN[g][i-1][0],CHN[g][i-1][1])+'"><img src="'+R+'ch-'+g[0]+i+'.webp" alt=""></button>').join('')+'</div><div class="row"><button class="btn" data-a="avSave">'+t('هذا أنا','This is me')+'</button><button class="btn ghost" data-a="close">'+t('إلغاء','Cancel')+'</button></div>')};

/* ================= learning games: choose what to learn, then the game; the question is heard before play ================= */
const WN=['صفر','واحد','اثنان','ثلاثة','أربعة','خمسة','ستة','سبعة','ثمانية','تسعة','عشرة','أحد عشر','اثنا عشر','ثلاثة عشر','أربعة عشر','خمسة عشر','ستة عشر','سبعة عشر','ثمانية عشر','تسعة عشر','عشرون'];
window.nWord=n=>S.lang==='ar'?WN[n]||String(n):String(n);
const TPI={mix:()=>'<i>أ</i><i>B</i><i>3</i>',let:()=>'<i>أ</i><i>ب</i><i>ت</i>',en:()=>'<i>A</i><i>B</i><i>C</i>',num:()=>'<i>1</i><i>2</i><i>3</i>',shp:()=>[0,1,2].map(i=>shp(SH[i],['#FF7EB6','#4FC3F7','#FFB74D'][i])).join(''),col:()=>[0,1,3].map(i=>'<u style="background:'+CLR[i][2]+'"></u>').join('')};
const TPO=['mix','let','en','num','shp','col'],tpOf=()=>TOP2.find(x=>x[0]===S.topic)||TOP2[0],spk='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9h4l5-5v16l-5-5H3zM16 8q4 4 0 8m3-11q7 7 0 14"/></svg>';
const lnCard=()=>'<div class="card" id="lnPick"><h2>'+t('ماذا تحب أن تتعلم باللعب اليوم؟','What would you like to learn by playing today?')+'</h2><div class="ln-g">'+TPO.map((k,i)=>{const x=TOP2.find(y=>y[0]===k);return '<button class="ln-t c'+i+'" data-a="lnT" data-v="'+k+'"><span dir="ltr">'+TPI[k]()+'</span><b>'+t(x[1],x[2])+'</b></button>'}).join('')+'</div></div>';
const lnPage=()=>{const x=tpOf(),i=TPO.indexOf(x[0]);return '<div class="row"><button class="btn ghost sm" data-a="lnB">'+t('رجوع','Back')+'</button><b style="flex:1">'+t('ألعاب الحركة والتعلم','Action games that teach')+'</b></div><div class="ln-t ln-h c'+i+'"><span dir="ltr">'+TPI[x[0]]()+'</span><b>'+t(x[1],x[2])+'</b></div><div class="card"><h2>'+t('اختر اللعبة','Choose the game')+'</h2><div class="list">'+Object.keys(ARC).map(k=>'<button class="item" data-a="game" data-v="'+k+'"><span class="g"><b>'+t(ARC[k][0],ARC[k][1])+'</b><span class="mute">'+t(ARC[k][2],ARC[k][3])+'</span></span></button>').join('')+'</div></div>'};
const _vg=vGames;vGames=function(){return V.sub==='learn'?lnPage():_vg()+lnCard()};
act('lnT',v=>{if(!unlocked()){lockMsg();return}S.topic=v;save();V={v:'games',sub:'learn'};render();window.scrollTo(0,0)});
act('lnB',()=>{V={v:'games'};render();const c=$('lnPick');if(c)c.scrollIntoView({block:'center'})});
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
  if(V.v==='home'&&!V.sub){const hr=$('hero');if(hr&&!hr.querySelector('.rb-ch'))hr.insertAdjacentHTML('beforeend','<img class="rb-ch" src="'+R+chOf(avOf(S))+'.webp" alt="" draggable="false">');const tl=a.querySelector('.tiles.tl2');if(tl&&!tl.querySelector('[data-v="ramadan"]')){const h='<button class="tile kid" style="--c:#8E7BEF" data-a="sub" data-v="ramadan"><span class="tk">'+im('ic-ramadan')+'</span><b>'+t('رمضان','Ramadan')+'</b><span class="mute">'+rmTile()+'</span></button>',g=tl.querySelector('[data-v="stories"]');if(g)g.insertAdjacentHTML('afterend',h);else tl.insertAdjacentHTML('beforeend',h)}}
  if(V.v==='surahs'&&!V.race&&!V.cert&&!a.querySelector('.rb-rec')){const m=a.querySelector('.map,.list');if(m)m.insertAdjacentHTML('beforebegin',recBtn())}
  if(V.v==='surahs'&&V.race&&!V.lr&&!a.querySelector('.lr-sw')){const r=a.querySelector('.row');if(r)r.insertAdjacentHTML('afterend',sw())}
  if(V.v==='lesson'&&!a.querySelector('.rb-rec')){const c=a.querySelector('.card');if(c)c.insertAdjacentHTML('beforebegin',recBtn())}
  if(V.v==='game'&&G&&G.arc)aqDraw();
  if(V.v==='games'&&V.sub!=='learn'&&!(typeof DR!=='undefined'&&DR.on)&&unlocked()&&!a.querySelector('.rb-lk')){const r=a.querySelector('.row');if(r)r.insertAdjacentHTML('beforeend','<button class="btn ghost sm rb-lk" data-a="jLock">🔒 '+t('أغلق الألعاب','Lock games')+'</button>')}
  if(V.v==='parent'&&ptab==='set'&&!a.querySelector('#rbLock')){const c=a.querySelector('.card');if(c){const pc=$('cLim')&&$('cLim').closest('.card');if(pc)pc.insertAdjacentHTML('afterend',scCard());c.insertAdjacentHTML('beforebegin',lockCard());c.insertAdjacentHTML('afterend','<div class="card"><h2>'+t('صوت القارئ','Reciter')+'</h2>'+recBtn()+'</div>')}}};
if($('splash').hidden)render();
})();
