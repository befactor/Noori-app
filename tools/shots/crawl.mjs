import {start,BASE} from './lib.mjs';import fs from 'fs';
const OUT=(process.argv[2]||'before')+'/';fs.mkdirSync(OUT,{recursive:true});const only=process.argv[3];
const day=(()=>{const d=new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0')})();
const base=(open)=>({lang:'ar',child:{name:'سلمى',age:6,gender:'girl',traits:''},pin:'1234',lock:true,theme:'noor',goal:5,surahs:{1:{stage:'done'},114:{stage:'done'},113:{stage:'learn'}},stickers:4,ay:{[day]:open?5:2},log:{[day]:{p:[1,0,0,0,0],c:{},fast:0,adh:{},open:open?1:0,hd:open?1:0}}});
const info=[];
async function shot(p,n){await p.waitForTimeout(700);for(let k=0;k<2;k++)try{await p.screenshot({path:OUT+n+'.png',animations:'disabled',timeout:9000});break}catch(e){console.log('shot fail',n)}info.push([n,...await p.evaluate(()=>[document.documentElement.scrollHeight,[...document.querySelectorAll('button')].filter(e=>e.offsetWidth).length,(document.querySelector('#app').innerText||'').split(/\s+/).length])].join(' '))}
if(!only||only==='first'){const {b,p}=await start();if(only==='first'&&process.env.NO_DUA)await p.route('**/dua.mp3',r=>r.abort());await p.goto(BASE);await p.waitForTimeout(1500);await shot(p,'01-splash');if(await p.isVisible('#duaSpeak'))await p.tap('#duaSpeak');
 const t0=Date.now();await p.waitForFunction(()=>{const s=document.querySelector('#startBtn');return document.querySelector('#splash').hidden||!s.hidden},null,{timeout:60000}).catch(()=>{});console.log('splash ms',Date.now()-t0+2200);
 if(await p.isVisible('#startBtn')){await shot(p,'02-splash-ready');await p.click('#startBtn')}
 await shot(p,'03-pin');for(const [k,sel] of [['04-name','[data-a=pinNo]']]){if(await p.isVisible(sel)){await p.click(sel);await shot(p,k)}}
 if(await p.isVisible('#kidName')){await p.fill('#kidName','سلمى');await shot(p,'05-theme');await p.tap('[data-a=nameSet]')}
 {await p.waitForTimeout(3000);await shot(p,'06-home-first')}
 console.log('first errs',p.errs);await b.close()}
if(!only||/^m/.test(only)){const {b,p}=await start();const part=only||'main',P=k=>part==='main'||part===k;
 const seed=async open=>{await p.goto(BASE+'privacy.html');await p.evaluate(s=>{localStorage.clear();localStorage.setItem('noori.v1',JSON.stringify(s));sessionStorage.setItem('noori.dua','1')},base(open));await p.goto(BASE);await p.waitForTimeout(1200)};
 const st=(v,x)=>p.evaluate(([v,x])=>{V=Object.assign({v},x||{});document.querySelector('#modal').innerHTML='';render();scrollTo(0,0)},[v,x]);
 const act=(a,v)=>p.evaluate(([a,v])=>{const e=document.createElement('button');e.dataset.a=a;if(v!=null)e.dataset.v=v;document.querySelector('#app').appendChild(e);e.click();e.remove()},[a,v]);
 if(P('m1')){await seed(false);await shot(p,'10-home');await p.evaluate(()=>scrollTo(0,9999));await shot(p,'11-home-bottom');
 await p.evaluate(()=>go('games'));await shot(p,'12-locked');
 await seed(true);await st('surahs');await shot(p,'20-quran');await p.evaluate(()=>{const b=document.querySelector('#app [data-a=lesson]');b&&b.click()});await shot(p,'21-lesson');await p.evaluate(()=>scrollTo(0,800));await shot(p,'22-lesson-down');
 await st('home',{sub:'naw'});await shot(p,'30-hadith');await act('nwOpen','0');await shot(p,'31-hadith-one');
 await st('habits');await shot(p,'32-day');await p.evaluate(()=>scrollTo(0,800));await shot(p,'33-day-down');
 }if(P('m2')){await seed(true);await st('home',{sub:'stories'});await shot(p,'40-stories');await st('home',{sub:'story',si:0});await shot(p,'41-story');await p.evaluate(()=>{const b=document.querySelector('#app [data-a=stPg],#app [data-a=narGo],#app [data-a=next]');b&&b.click()});await shot(p,'42-story-page');
 for(const [n,s] of [['43-sahaba','sahaba'],['44-tafsir','tafsir'],['45-ramadan','ramadan'],['46-stickers','book'],['47-room','room']]){await st('home',{sub:s});await shot(p,n)}
 await act('avEdit');await shot(p,'48-avatar');await seed(true);await act('pfMan');await shot(p,'49-pin-ask');
 }if(P('m3')){await seed(true);await st('games');await shot(p,'50-games');await p.evaluate(()=>scrollTo(0,844));await shot(p,'51-games-down');await p.evaluate(()=>scrollTo(0,1688));await shot(p,'51b-games-down2');
 for(const g of await p.evaluate(()=>GAMES.map(x=>x[0]).concat(['ice','juice','lantern','wudu','balloons']).filter((x,i,a)=>a.indexOf(x)===i))){await st('games');await act('game',g);await shot(p,'6-'+g+'-a');await p.evaluate(()=>{const b=[...document.querySelectorAll('#glm button,#glm [data-l]')].find(x=>!x.disabled&&/1/.test(x.textContent));b&&b.click()});await shot(p,'6-'+g+'-b')}
 }if(P('m4')){await seed(true);await st('games');await act('draw');await shot(p,'70-draw');await seed(true);await st('print');await shot(p,'71-print');await p.evaluate(()=>scrollTo(0,800));await shot(p,'72-print-down');
 for(const n of ['set','trend','rew','story']){await p.evaluate(n=>{ptab=n},n);await st('parent');await shot(p,'8-parent-'+n)}
 }console.log('errs',[...new Set(p.errs)]);await b.close()}
fs.appendFileSync(OUT+'info.txt',info.join('\n')+'\n');console.log(info.join('\n'));
