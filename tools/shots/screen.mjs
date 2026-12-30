// node screen.mjs <outdir> <screen> [width] [ar|en] [world] [new|locked|open]
// One fresh local storage context per run. Opening itself is covered by crawl.mjs first.
import {start,BASE} from './lib.mjs';
import fs from 'node:fs';
const [out='shots',screen='setup',width='390',lang='ar',theme='noor',mode='open']=process.argv.slice(2);
const w=Number(width),h=w===320?640:w===430?932:844;
const {b,p}=await start({w,h});
const tap=async(a,v)=>{await p.locator(a.startsWith('#')||a.startsWith('.')||a.startsWith('[')?a:'[data-a="'+a+'"]'+(v==null?'':'[data-v="'+v+'"]')).first().tap({timeout:3500});await p.waitForTimeout(140)};
const pin=async()=>p.fill('#pinIn','1234');
const routes={
  hadithTools:async()=>{await routes.hadith();await tap('hTools')},
  hadithLate:async()=>{await p.evaluate(()=>{S.naw=Object.fromEntries(Array.from({length:26},(_,i)=>[i,1]))});await routes.hadithMap()},
  repeat:async()=>{await routes.lessonTools();await tap('qRead')},
  fullSurah:async()=>{await routes.lessonTools();await tap('dwAll')},
  lessonTools:async()=>{await routes.lesson();await tap('qTray')},
  readyDay:async()=>{await routes.day();await tap('rtReady');await p.waitForSelector('[data-a=rtT]')},
  day:async()=>{await tap('.shelf4 [data-v=habits]')},
  adhkar:async()=>{await routes.explore();await tap('go','habits');await p.waitForSelector('#rbAdh')},
  hadithFailed:async()=>{await p.route('**/hs/*',r=>r.abort());await p.route('**/nm/*',r=>r.abort());await routes.hadith();await p.waitForSelector('[role=alert]');if(await p.evaluate(()=>todayLog().hd||S.naw?.[0]))throw Error('unearned credit')},
  hadith:async()=>{await routes.hadithMap();await tap('.lantern4 .sunBtn')},
  hadithMap:async()=>{await routes.explore();await tap('sub','naw')},
  reciteResult:async()=>{await routes.recite();await tap('slfO');await tap('slfY')},
  recite:async()=>{await routes.lessonTools();await tap('ilManual')},
  lessonPin:async()=>{await routes.lesson();await tap('safeHome')},
  lesson:async()=>{await routes.indexQ();await tap('.book4 .sunBtn')},
  indexQ:async()=>{await tap('sub','explore');await tap('go','surahs')},
  map:async()=>{await tap('.daily4')},
  avatar:async()=>{await tap('profiles');await tap('avEdit')},
  explore:async()=>{await tap('sub','explore')},
  today:async()=>{},
  expiry:async()=>{await p.evaluate(()=>upMsg())},
  paused:async()=>{await p.evaluate(()=>{todayLog().lk=2;lockMsg()})},
  lock:async()=>{await p.evaluate(()=>{todayLog().lk=0;todayLog().open=0;lockMsg()})},
  profiles:async()=>{await tap('profiles')},
  wrongPin:async()=>{await tap('settings4');await p.fill('#pinIn','2222')},
  pin:async()=>{await tap('settings4')},
  setupChild:async()=>{await p.fill('#newPin','١٢٣٤');await p.fill('#newPin2','1234');await tap('[data-choice=girl]');await tap('[data-age="4"]');await p.fill('#kidName','★')},
  setup:async()=>{},
  setupConfirm:async()=>{await p.fill('#newPin','1234');await p.fill('#newPin2','1111')},
};
try{
  fs.mkdirSync(out,{recursive:true});
  await p.goto(BASE+'privacy.html');
  const open=mode==='open',day=new Date().toLocaleDateString('sv-SE');
  const seed=screen.startsWith('setup')?{lang}:{v18:1,lang,theme,child:{name:'★',age:4,gender:process.env.BOY?'boy':'girl',traits:''},pin:'1234',lock:true,goal:5,
    surahs:mode==='new'?{}:{1:{stage:'done',ms:12000},114:{stage:'done',ms:35000},113:{stage:'rep',ay:1,rep:1,link:false,ms:12000}},
    stickers:4,ay:{[day]:open?5:2},log:{[day]:{p:[1,0,0,0,0],c:{},fast:0,adh:{},open:open?1:0,hd:open?1:0}}};
  await p.evaluate(s=>{localStorage.setItem('noori.v1',JSON.stringify(s));sessionStorage.setItem('noori.dua','1')},seed);
  await p.goto(BASE);
  await p.waitForTimeout(430);
  await routes[screen]();
  await p.waitForTimeout(520);
  await p.screenshot({path:out+'/'+screen+'-'+width+'-'+lang+'.png',animations:'disabled'});
  console.log(screen,lang,w,await p.evaluate(()=>[V.v,V.sub,document.documentElement.scrollHeight,document.documentElement.scrollWidth]));
  if(p.errs.length)throw Error(p.errs.join(', '));
} finally {await b.close()}
