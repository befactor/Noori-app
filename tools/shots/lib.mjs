import chromium from '@sparticuz/chromium';import {chromium as pw} from 'playwright';
export const BASE=process.env.BASE||'http://127.0.0.1:8099/';
export async function start(o={}){const b=await pw.launch({executablePath:await chromium.executablePath(),args:[...chromium.args,'--no-proxy-server','--autoplay-policy=no-user-gesture-required'],headless:true});
const c=await b.newContext({viewport:{width:o.w||390,height:o.h||844},deviceScaleFactor:o.dpr||1,hasTouch:true,isMobile:true,locale:'ar',reducedMotion:process.env.RM?'reduce':'no-preference'});
await c.route(/^https?:\/\/(?!127)/,r=>r.abort());
const p=await c.newPage();p.errs=[];p.on('pageerror',e=>p.errs.push(String(e.message).slice(0,200)));p.on('dialog',d=>d.dismiss());return {b,c,p}}
export const btns=p=>p.evaluate(()=>[...document.querySelectorAll('button,[data-a],input,select,a')].filter(e=>{const r=e.getBoundingClientRect();return r.width&&r.height&&getComputedStyle(e).visibility!=='hidden'}).map(e=>{const r=e.getBoundingClientRect();return (e.id?'#'+e.id:'')+'['+(e.dataset.a||'')+(e.dataset.v?':'+e.dataset.v:'')+'] '+(e.innerText||e.placeholder||e.getAttribute('aria-label')||'').replace(/\s+/g,' ').slice(0,40)+' @'+Math.round(r.y)+' '+Math.round(r.width)+'x'+Math.round(r.height)}));
