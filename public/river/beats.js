// Level vocabulary: each beat adds a stretch of river with its own set piece. All positions are (s along river, u across).
import {rng,lerp,clamp} from './engine.js';
const PI=Math.PI;
export const B={
  seg(L,len,o){L.p.seg(len,o);return L.s-len},
  apples(L,s0,s1,f,step=4.5,o={}){for(let s=s0;s<=s1;s+=step){const t=(s-s0)/Math.max(1,s1-s0);L.ap.push({s,u:f(t,s),h:o.h?o.h(t):undefined,abs:o.abs?o.abs(t,s):undefined})}},
  slalom(L,s0,s1,amp,waves=1.5,ph=0){B.apples(L,s0,s1,t=>Math.sin(t*PI*2*waves+ph)*amp)},
  ob(L,o){L.ob.push(Object.assign({r:1.4,top:1.6,hit:0},o))},
  rock(L,s,u,k=1,n){const r=L.r;L.ev.push(L=>{(L.clear=L.clear||[]).push([s,u,3,3]);L.put(n||['rockA','rockB','rockC'][r()*3|0],s,u,-.12,r()*6,k,k*(.9+r()*.4),k)});B.ob(L,{s,u,r:1.55*k,top:1.3*k,kind:'rock'})},
  gapU(L,u,r){},
  ramp(L,s,u=0,o={}){L.ramps.push(Object.assign({s,u,vy:12,glide:1,l:10.5,w:7.2,h:2.9},o));(L.clear=L.clear||[]).push([s,u,9,6]);B.apples(L,s-24,s-9,()=>u,5)},
  fall(L,d){L.p.falls.push({s:L.s,d})},
  cp(L){L.cps.push(L.s)},
  air(L,s0,s1,f,h0,h1,rings=0){B.apples(L,s0,s1,f,6,{h:t=>lerp(h0,h1,t)});},
  // --- beats -------------------------------------------------------------
  calm(L,len=90,o={}){const s=B.seg(L,len,Object.assign({w:9},o));B.slalom(L,s+12,s+len-8,o.amp??3.5,o.waves??1);return s},
  rocks(L,len=120,n=4,o={}){n+=L.more(1);const s=B.seg(L,len,Object.assign({w:9.5},o)),r=L.r;let side=r()<.5?-1:1;const pts=[[s,0]];for(let i=0;i<n;i++){const q=s+18+i*(len-28)/n,u=side*(1.2+r()*2.6);B.rock(L,q,u,.8+r()*.45);if(r()<.5)B.rock(L,q+3,side*(7.5+r()),.9);pts.push([q,-side*3.6]);side=-side}
    pts.push([s+len,0]);for(let i=1;i<pts.length;i++)B.apples(L,pts[i-1][0]+3,pts[i][0]+1,t=>lerp(pts[i-1][1],pts[i][1],t*t*(3-2*t)),4.6);return s},
  crocs(L,len=130,n=3,o={}){n+=L.more(1);const s=B.seg(L,len,Object.assign({w:10.5,L:.25,R:.25},o)),r=L.r;for(let i=0;i<n;i++){const q=s+26+i*(len-34)/n;L.act.push({t:'croc',s:q,u:0,a:(3.2+r()*2)*(i%2?1:-1),f:(.45+r()*.25)*(1.3+.35*L.hd),ph:r()*6})}B.gold(L,s+26+(n-1.5)*(len-34)/n,0);B.slalom(L,s+8,s+len-6,4.6,n*.55);return s},
  village(L,len=170,o={}){const s=B.seg(L,len,Object.assign({w:13,L:.05,R:.05},o)),r=L.r;L.ev.push(L=>{for(let q=s+16,i=0;q<s+len-10;q+=23,i++)for(const sd of[-1,1]){const n=['hutA','hutB','hutC'][(i+(sd>0?1:0))%3];const u=sd*(11.8+r()*2.2);(L.clear=L.clear||[]).push([q,u,8,9]);L.put(n,q+(sd>0?7:0),u,0,sd*PI/2+(r()-.5)*.5,1.05+r()*.2);if(r()<.7)L.put('jetty',q+(sd>0?7:0)+11,sd*(10.6+r()),0,PI/2+(r()-.5)*.1,.9);if(r()<.75)L.act.push({t:'monkey',s:q+(sd>0?7:0)+11,u:sd*(9.3),y:1.2,sd})}
      for(let q=s+36;q<s+len-20;q+=52)L.put('bridge',q,0,8.6,0,1.12,1.05,1.05)});
    B.slalom(L,s+10,s+len-10,4,2);for(let i=0;i<3;i++)B.crate(L,s+42+i*44,(i%2?3:-3));return s},
  crate(L,s,u){L.act.push({t:'crate',s,u})},
  crates(L,s,n=3){for(let i=0;i<n;i++)B.crate(L,s,(i-(n-1)/2)*2.4)},
  gate(L,len=70,o={}){const s=B.seg(L,len,Object.assign({w:7.2,L:1,R:1},o));L.ev.push(L=>{L.put('gate',s+len*.5,0,0,PI,1.05);(L.clear=L.clear||[]).push([s+len*.5,0,7,20])});B.apples(L,s+8,s+len-4,()=>0,4.5);B.cp(L);return s},
  arch(L,s,o={}){L.ev.push(L=>L.put('rockarch',s,0,o.y||0,(L.r()-.5)*.3,1.1,1.1,1.5))},
  // ramp, waterfall down, long glide through apples
  dropGlide(L,d=11,o={}){const s=B.seg(L,46,Object.assign({w:9},o));B.ramp(L,s+36,o.u||0,{glide:1});B.fall(L,-d);const a=L.s,len=o.glide||95;B.seg(L,len,Object.assign({w:12},o,{turn:o.turn2??0}));B.apples(L,a+4,a+len*.72,t=>Math.sin(t*PI*2)*(o.amp??3.6),5.5,{h:t=>lerp(d+4.4,1.2,Math.pow(t,1.05))});if(o.rings!==0)for(let i=0;i<3;i++)L.rings.push({s:a+14+i*17,u:Math.sin((14+i*17)/(len*.72)*PI*2)*(o.amp??3.6),h:lerp(d+4.4,1.2,(10+i*17)/(len*.72))});return s},
  // launch up a waterfall
  climb(L,d=8,o={}){const s=B.seg(L,64,Object.assign({w:11},o));B.ramp(L,s+38,0,{vy:15.5+d*.42,glide:1,boost:1});L.ob.push({s:s+56,u:0,r:99,kind:'spout',vy:16+d*.55});B.fall(L,d);const a=L.s;B.seg(L,60,Object.assign({w:11},o));B.apples(L,a-14,a+34,t=>0,6,{abs:null,h:null});for(const q of L.ap)if(q.s>=a-14.1&&q.s<=a+34&&q.u===0&&q.h===undefined){const t=(q.s-a+14)/48;q.up=[a,Math.sin(Math.min(1,t*1.25)*PI*.5)*(d+3.6)-Math.max(0,t-.45)*5]}return s},
  geysers(L,len=130,n=3,o={}){const s=B.seg(L,len,Object.assign({w:12,L:.1,R:.1},o)),r=L.r;for(let i=0;i<n;i++){const q=s+28+i*(len-36)/n,u=(i%2?1:-1)*(2+r()*2);L.act.push({t:'geyser',s:q,u,ph:r()*3});B.apples(L,q-14,q-3,()=>u,4.5);B.apples(L,q+7,q+27,t=>u*(1-t),6.5,{h:t=>1+5*Math.sin((.35+t*.65)*PI)})}return s},
  logs(L,len=110,n=3,o={}){n=Math.min(n,Math.floor((len-30)/25));const s=B.seg(L,len,Object.assign({w:9.5},o)),r=L.r;for(let i=0;i<n;i++){const q=s+22+i*(len-30)/n;const sd=i%2?1:-1;L.act.push({t:'log',s:q,u:sd*4.4,sd,mv:1+.7*L.hd});B.apples(L,q-8,q+8,()=>-sd*4,4.5)}return s},
  snake(L,len=140,o={}){const s=B.seg(L,len,Object.assign({w:11,L:.5,R:.5},o));for(let i=0;i<2;i++)L.act.push({t:'snake',s:s+38+i*58,u:i?3:-3,ph:i*2});B.slalom(L,s+8,s+len-8,5,1.5);return s},
  chute(L,n=4,o={}){let s=L.s;for(let i=0;i<n;i++){const q=B.seg(L,44,Object.assign({w:5.6,L:1,R:1},o,{turn:(i%2?-1:1)*(o.bend||38)}));B.apples(L,q+4,q+40,t=>(i%2?-1:1)*2.4*Math.sin(t*PI),4.5)}L.boosts=(L.boosts||[]).concat([[s+4,0],[s+92,0]]);return s},
  turtles(L,len=130,o={}){const s=B.seg(L,len,Object.assign({w:12.5,L:.1,R:.1},o));for(let i=0;i<3;i++){const u=[-3.5,3.2,0][i];L.act.push({t:'turtle',s:s+28+i*36,u});B.apples(L,s+20+i*36,s+44+i*36,()=>u,5,{h:t=>1+3.4*Math.sin(t*PI)})}return s},
  islands(L,len=150,o={}){const s=B.seg(L,len,Object.assign({w:15,L:.05,R:.05},o)),r=L.r;for(let i=0;i<3;i++){const q=s+30+i*42,u=[-4,4.5,-1][i];L.ev.push(L=>{(L.clear=L.clear||[]).push([q,u,7,6]);for(let k=0;k<3;k++)L.put('rockC',q+(k-1)*2.8,u+(r()-.5),-.25,r()*6,1.35-.2*Math.abs(k-1),.7,1.35);L.put(L.th.decor.isl||'palmA',q,u,.6,r()*6,.9+r()*.3);L.put('ferns',q+1.5,u+.6,.7,r()*6,1);L.put('ferns',q-1.8,u-.5,.6,r()*6,.9)});B.ob(L,{s:q,u,r:2.7,top:2.2,kind:'rock'});B.apples(L,q-16,q+16,t=>u+(u>0?-1:1)*(4.8*Math.sin(t*PI)+(1-Math.sin(t*PI))*2),4.6)}return s},
  cave(L,len=130,o={}){const s=B.seg(L,len,Object.assign({w:8,L:1,R:1,cave:1},o));for(let q=s+6;q<s+len;q+=11)B.arch(L,q,{y:-2.2});L.dark=(L.dark||[]).concat([[s-4,s+len+4]]);B.slalom(L,s+8,s+len-6,3.4,1.5);for(let i=0;i<2;i++)B.rock(L,s+38+i*48,(i?-1:1)*1.6,.85);return s},
  hoops(L,s,n=3){},
  // --- later worlds ------------------------------------------------------
  facade(L,len=70,o={}){const s=B.seg(L,len,Object.assign({w:6.6,L:1,R:1},o));L.ev.push(L=>{L.put('facade',s+len*.5,0,0,PI,1.02);(L.clear=L.clear||[]).push([s+len*.5,0,8,30])});B.apples(L,s+8,s+len-4,()=>0,4.5);B.cp(L);return s},
  boats(L,len=140,n=4,o={}){const lamp=o.lamp,s=B.seg(L,len,Object.assign({w:12,L:.15,R:.15},o)),r=L.r;for(let i=0;i<n;i++){const q=s+26+i*(len-34)/n,sd=i%2?1:-1;L.act.push({t:'boat',s:q,u:sd*4.6,mv:1.7+.7*L.hd,ph:r()*6,yaw:(r()-.5)*.3,lamp});B.apples(L,q-9,q+9,()=>-sd*4,4.5)}return s},
  lanterns(L,len=140,o={}){const s=B.seg(L,len,Object.assign({w:11,L:.4,R:.4},o)),r=L.r;for(let i=0;i<9;i++){const t=i/8;L.act.push({t:'lantern',s:s+16+t*(len-26),u:Math.sin(t*PI*3)*4.6})}for(let i=0;i<14;i++)L.act.push({t:'lantern',s:s+10+r()*len,u:(r()<.5?-1:1)*(7.6+r()*2)});B.slalom(L,s+20,s+len-6,4.6,1.5);return s},
  strings(L,s0,s1,y=8){L.ev.push(L=>{for(let s=s0;s<s1;s+=24)L.put('string',s,0,y,(L.r()-.5)*.3,1.15,1,1)})},
  ice(L,len=140,n=5,o={}){n=Math.min(n,Math.floor((len-32)/23));const s=B.seg(L,len,Object.assign({w:11.5,L:.4,R:.4},o)),r=L.r;let side=1;for(let i=0;i<n;i++){const q=s+24+i*(len-32)/n;L.act.push({t:'slab',s:q,u:side*(2.4+r()*2),mv:1.6+.6*L.hd,ph:r()*6,pen:i%2,k_:.9+r()*.35});B.apples(L,q-8,q+8,()=>-side*3.8,4.5);side=-side}for(let i=0;i<4;i++)L.act.push({t:'slab',s:s+14+i*len/4,u:(i%2?1:-1)*(9.2),mv:.3,ph:r()*6,pen:1,k_:1});return s},
  penguins(L,len=130,o={}){const s=B.seg(L,len,Object.assign({w:10.5},o));for(let i=0;i<5;i++)L.act.push({t:'penguin',s:s+18+i*7,u:[-5,5,-3,3.4,0][i],ph:i*1.7});B.slalom(L,s+10,s+len-8,4,1.5);return s},
  whale(L,s,u=0,dir=1){L.act.push({t:'whale',s,u,dir,sz:1.3})},
  skywhale(L,s,u,y,o={}){L.act.push(Object.assign({t:'whale',sky:1,s,u,y,sz:1.6},o))},
  whirls(L,len=130,n=3,o={}){const s=B.seg(L,len,Object.assign({w:10},o));for(let i=0;i<n;i++){const u=(i%2?1:-1)*3;L.act.push({t:'whirl',s:s+30+i*(len-40)/n,u});B.apples(L,s+20+i*(len-40)/n,s+40+i*(len-40)/n,()=>-u,4.5)}return s},
  falling(L,len=130,n=5,o={}){n=Math.min(n,Math.floor((len-40)/22));const s=B.seg(L,len,Object.assign({w:9.5},o)),r=L.r;let side=-1;for(let i=0;i<n;i++){const q=s+32+i*(len-40)/n;L.act.push({t:'fall',s:q,u:side*(1.5+r()*2.5),ph:r()*6,n:o.n});B.apples(L,q-8,q+8,()=>-side*3.4,4.5);side=-side}return s},
  // --- risk and reward ---------------------------------------------------
  gold(L,s,u,h){L.act.push({t:'gold',s,u,h})},
  // pairs of rocks with a gap that keeps moving
  gates(L,len=160,n=5,o={}){const s=B.seg(L,len,Object.assign({w:10},o)),r=L.r;let u=0,pu=0,ps=s+4;for(let i=0;i<n;i++){const q=s+30+i*(len-42)/n;u=(i%2?1:-1)*(1.4+r()*2.4)*(o.flip?-1:1);const g=3.5-.4*L.hd;for(const sd of[-1,1]){const x=u+sd*(g+1.5);B.rock(L,q,x,1);if(Math.abs(x)<6)B.rock(L,q+1,x+sd*3,.95);if(Math.abs(x)<3)B.rock(L,q-.5,x+sd*5.8,.9)}const a=pu,b=u;B.apples(L,ps+4,q,t=>lerp(a,b,t*t*(3-2*t)),4.6);pu=u;ps=q}B.gold(L,ps+9,pu>0?-3:3);return s},
  // an island chain splits the river: a quiet lane, or a fast lane full of gold
  twin(L,len=170,o={}){const s=B.seg(L,len,Object.assign({w:14.5,L:.15,R:.15},o)),r=L.r,sd=o.risk||(r()<.5?-1:1);L.ev.push(L=>{for(let q=s+34;q<s+len-24;q+=5.4){(L.clear=L.clear||[]).push([q,0,4,3]);L.put(['rockA','rockB','rockC'][r()*3|0],q,(r()-.5)*.8,-.15,r()*6,1.25,.9+r()*.5,1.25);if(r()<.8)L.put('ferns',q+2.4,(r()-.5),.55,r()*6,.8+r()*.4)}for(const e of[s+37,s+len-28])L.put(L.th.decor.isl||'palmA',e,0,.7,r()*6,.8)});
    for(let q=s+34;q<s+len-24;q+=2.7)B.ob(L,{s:q,u:0,r:1.75,top:1.5,kind:'rock'});
    L.rings.push({s:s+31,u:sd*7,h:1.7});L.boosts=(L.boosts||[]).concat([[s+31,sd*7,4]]);for(let i=0;i<3;i++){const q=s+58+i*(len-90)/3;B.rock(L,q,sd*(i%2?4.7:9.6),.9);B.gold(L,q+1,sd*(i%2?8.7:5))}
    B.apples(L,s+8,s+30,t=>-sd*6.5*t,4.6);B.apples(L,s+36,s+len-26,t=>-sd*(7+Math.sin(t*PI*4)*1.6),5);return s},
  // two ways: over the ramp for gold in the air, or past the hazard beside it
  fork(L,len=130,o={}){const s=B.seg(L,len,Object.assign({w:12},o)),sd=o.sd||(L.r()<.5?-1:1);B.ramp(L,s+40,sd*5,{w:6,vy:11.5});B.gold(L,s+53,sd*5,6.1);B.gold(L,s+63,sd*3.6,5);B.rock(L,s+44,-sd*7.6,1);B.apples(L,s+30,s+62,()=>-sd*3.4,4.6);L.act.push({t:'croc',s:s+84,u:0,a:4.4*sd,f:.75+.25*L.hd,ph:0});B.slalom(L,s+90,s+len-6,3.6,.75);return s},
  // rocks on one side, a sliding trunk on the other, one after the next
  weave(L,len=170,n=5,o={}){const s=B.seg(L,len,Object.assign({w:10.5},o));for(let i=0;i<n;i++){const q=s+30+i*(len-44)/n,sd=i%2?1:-1;if(i%2)L.act.push({t:'log',s:q,u:sd*4.8,sd,mv:1+.6*L.hd});else{B.rock(L,q,sd*2.2,1.05);B.rock(L,q+.8,sd*5.2,1)}B.apples(L,q-9,q+9,()=>-sd*4.4,4.6)}B.gold(L,s+30+(n-1)*(len-44)/n+5,((n-1)%2?1:-1)*6);return s},
  camels(L,s0,n=3){L.ev.push(L=>{for(let i=0;i<n;i++){const sd=i%2?1:-1,s=s0+i*17,w=L.p.W(s);L.act.push({t:'stand',n:'camel',s,u:sd*(w+3.2),y:.9,yaw:sd*PI/2+(L.r()-.5),sz:1.15});(L.clear=L.clear||[]).push([s,sd*(w+3),5,4])}})},
  glideLong(L,d,len,o={}){return B.dropGlide(L,d,Object.assign({glide:len},o))},
  end(L){const s=B.seg(L,80,{w:12,L:.3,R:.3});B.apples(L,s+6,s+66,()=>0,4);return s}
};
