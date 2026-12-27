import {T,G,MD,Kind,Sprites,mat,actor,modelMat,rng,lerp,clamp,ss,v3,arrayTex,tex2,loadImg,outline,V} from './engine.js';
import * as SH from './shaders.js';
const PI=Math.PI,DS=2;
export const W={};
const CARDS=['c-leaf-a','c-leaf-b','c-fern','c-broad','c-brom-o','c-brom-r','c-grass','c-palm','c-vine-a','c-vine-b','c-moss','c-lotus','c-canopy','c-lily'];
const TILES=['t-rock','t-moss','t-wood','t-bark','t-thatch','t-carved',null,null];
const texCache={};
const flatFill=(g,N,k)=>{g.fillStyle=['#5b6570','#5f8a34','#8a5436','#6b4a30','#c9a052','#8d9086','#888','#888'][k%8];g.fillRect(0,0,N,N)};
const cardFill=(g,N,k)=>{const r=rng(k+1);for(let i=0;i<60;i++){const a=r()*6.28,d=Math.sqrt(r())*N*.36;g.fillStyle=`hsl(${95+r()*30} 60% ${20+r()*30}%)`;g.beginPath();g.ellipse(N/2+Math.cos(a)*d,N/2+Math.sin(a)*d,N*.08,N*.04,r()*6,0,7);g.fill()}};
const url=n=>n&&`tex/${n}.webp?v=${V}`;
export async function themeTex(th){
  const tl=TILES.map((t,i)=>(th.tiles&&th.tiles[i])||t),cl=CARDS.map((t,i)=>(th.cards&&th.cards[i])||t);const kt='T'+tl.join(),kc='C'+cl.join();
  for(const k in texCache)if(k!==kt&&k!==kc&&k[0]!='S'&&k[0]!='F'){texCache[k].dispose();delete texCache[k]}
  const[a,b,s,f]=await Promise.all([texCache[kt]||arrayTex(tl.map(url),512,flatFill),texCache[kc]||arrayTex(cl.map(url),512,cardFill),loadImg(url(th.sky)),loadImg(url(th.far))]);
  texCache[kt]=a;texCache[kc]=b;G.U.uTiles.value=a;G.U.uCards.value=b;for(const k of['skyT','farT'])if(W[k]){W[k].dispose();W[k]=null}
  W.skyT=s?tex2(s):gradSky(th);W.skyT.wrapS=T.RepeatWrapping;W.farT=f?tex2(f,{mip:true}):null}
function gradSky(th){const c=document.createElement('canvas');c.width=1024;c.height=512;const g=c.getContext('2d'),k=g.createLinearGradient(0,0,0,512);k.addColorStop(0,th.skyTop||'#3f8fd8');k.addColorStop(1,th.skyBot||'#cfe9f2');g.fillStyle=k;g.fillRect(0,0,1024,512);
  const r=rng(9);for(let i=0;i<26;i++){const x=r()*1024,y=120+r()*330,s=30+r()*70;for(let j=0;j<14;j++){const q=s*(.3+r()*.6),X=x+(r()-.5)*s*3,Y=y-(r())*s*.8;for(const o of[-1024,0,1024]){const h=g.createRadialGradient(X+o,Y,0,X+o,Y,q);h.addColorStop(0,'rgba(255,255,255,.35)');h.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=h;g.fillRect(X+o-q,Y-q,q*2,q*2)}}}return tex2(c)}
// ------------------------------------------------------------------ river path
export class Path{
  constructor(){this.segs=[];this.falls=[];this.len=0}
  seg(len,o={}){this.segs.push(Object.assign({s0:this.len,len,turn:0,w:9,L:1,R:1,cave:0},o));this.len+=len;return this}
  bake(){const n=Math.ceil(this.len/DS)+90;this.n=n;const A=k=>this[k]=new Float32Array(n);['X','Z','H','w','cl','cr','cv'].forEach(A);let i=0;const cur=new Float32Array(n);
    for(let k=0;k<n;k++){const s=k*DS;while(i<this.segs.length-1&&s>=this.segs[i].s0+this.segs[i].len)i++;const g=this.segs[i],p=s<g.s0+g.len;cur[k]=p?g.turn/g.len*PI/180:0;this.w[k]=g.w;this.cl[k]=g.L;this.cr[k]=g.R;this.cv[k]=g.cave}
    const blur=(a,r)=>{const b=a.slice();for(let k=0;k<n;k++){let t=0,c=0;for(let j=-r;j<=r;j++){const q=k+j;if(q<0||q>=n)continue;t+=b[q];c++}a[k]=t/c}};
    blur(cur,7);blur(cur,5);blur(this.w,6);blur(this.w,4);blur(this.cl,6);blur(this.cr,6);blur(this.cv,4);
    for(let k=1;k<n;k++){this.H[k]=this.H[k-1]+cur[k]*DS;this.X[k]=this.X[k-1]+Math.sin(this.H[k])*DS;this.Z[k]=this.Z[k-1]-Math.cos(this.H[k])*DS}
    this.falls.sort((a,b)=>a.s-b.s);return this}
  Y(s){let y=0;for(const f of this.falls)if(s>=f.s)y+=f.d;else break;return y}
  g(a,s){const q=clamp(s/DS,0,this.n-1.001),i=q|0;return lerp(a[i],a[i+1],q-i)}
  at(s,u=0,o={}){const h=this.g(this.H,s),c=Math.cos(h),n=Math.sin(h);let x=this.g(this.X,s),z=this.g(this.Z,s);if(s<0){x+=n*s;z-=c*s}o.x=x+c*u;o.z=z+n*u;o.h=h;o.y=this.Y(s);return o}
  W(s){return this.g(this.w,s)}
}
// ------------------------------------------------------------------ builder: turns a level script into geometry, items and obstacles
export class Level{
  constructor(def){this.def=def;this.th=def.theme;this.p=new Path();this.r=rng(def.seed||1);this.ev=[];this.ob=[];this.ap=[];this.ramps=[];this.cps=[0];this.act=[];this.mist=[];this.rings=[];this.keep=[];this.bugs=[]}
  get s(){return this.p.len}
  more(k){return this.p.len>240?k*(this.hd>.25||this.p.len>900?1:0):0}
  build(scene){
    this.scene=scene;this.hd=(this.def.n||0)/9;this.def.script(this);this.finish=this.p.len;this.p.seg(170,{w:12,L:.5,R:.5});this.p.bake();const K=this.K={};
    this.k=(n,o)=>K[n]||(K[n]=new Kind(n,Object.assign({range:230},this.kO[n]||{},o||{})));
    this.kO={cliffA:{ring:1,range:260},cliffB:{ring:1,range:280},cliffC:{ring:1,range:240},rockA:{ring:1,range:170},rockB:{ring:1,range:170},rockC:{ring:1,range:170},ferns:{range:95,refl:false},grass:{range:85,refl:false},bromo:{range:120},bromr:{range:120},broad:{range:110,refl:false},bush:{range:150},vines:{range:170},lianas:{range:120,refl:false},lily:{range:130,refl:false},lilies:{range:130,refl:false},lotus:{range:110,refl:false},treeA:{range:230},treeB:{range:250},treeC:{range:210},treeL:{range:200},canopy:{range:300},hutA:{range:220},hutB:{range:220},hutC:{range:220},bridge:{range:240},jetty:{range:170,ring:0},gate:{range:330},ramp:{range:260},rockarch:{range:300},palmA:{range:200},palmB:{range:200},crysA:{ring:1,range:200},crysB:{ring:1,range:200},special:{range:130},pine:{range:220},isle:{range:320},facade:{range:330},string:{range:200},slab:{ring:1}};
    this.water();for(const e of this.ev)e(this);for(const r of this.ramps)this.put('ramp',r.s,r.u);this.banks();this.decor();this.sky();for(const f of this.p.falls)this.fall(f);if(this.th.sideFalls!==0)this.sideFalls();if(this.th.rays)this.rays();if(this.th.noBanks)this.skyEdges();
    for(const k in K)K[k].build(scene);this.ob.sort((a,b)=>a.s-b.s);this.ap.sort((a,b)=>a.s-b.s);this.lastWin=-99;
    // apples and rings
    this.apK=new Kind('apple',{range:120,refl:false,own:{uRim:{value:.8},uEmit:{value:new T.Vector3(.16,.09,.0)}}});for(const a of this.ap){const q=this.p.at(a.s,a.u);a.x=q.x;a.z=q.z;a.y=(a.abs??(q.y+(a.h??.95)));this.apK.items.push(a.it=[a.s,a.x,a.y,a.z,0,1.25,1.25,1.25,0])}this.apK.build(scene);
    this.mi=new Sprites(scene,this.th.noBanks?230:150,{ro:8});this.fx=new Sprites(scene,260,{ro:11,refl:true});this.gl=new Sprites(scene,90,{ro:12,add:true});
    return this}
  put(name,s,u,y=0,yaw=0,sx=1,sy,sz){const q=this.p.at(s,u);this.k(name).add(s,q.x,q.y+y,q.z,-q.h+yaw,sx,sy,sz,this.r())}
  geo(attrs,ix){const g=new T.BufferGeometry();for(const k in attrs)g.setAttribute(k,new T.Float32BufferAttribute(attrs[k][0],attrs[k][1]));g.setIndex(ix);return g}
  addMesh(g,m,ro,refl){const o=new T.Mesh(g,m);o.frustumCulled=false;o.matrixAutoUpdate=false;o.renderOrder=ro;if(refl)o.layers.enable(1);this.scene.add(o);this.keep.push(o);return o}
  water(){const p=this.p,P=[],A=[],I=[],C=[-1,-.86,-.7,-.45,-.2,0,.2,.45,.7,.86,1],nc=C.length;let row=0;const edges=[-60,...p.falls.map(f=>f.s),p.len+165];
    for(let e=0;e<edges.length-1;e++){const a=edges[e],b=edges[e+1],n=Math.ceil((b-a)/3);for(let i=0;i<=n;i++){const s=lerp(a,b,i/n),y=p.Y(clamp(s,a+.01,b-.01)),w=p.W(Math.max(0,s)),ext=this.th.noBanks?w+.7:w+7+14*(1-Math.min(p.g(p.cl,Math.max(0,s)),p.g(p.cr,Math.max(0,s))));for(const c of C){const u=c*ext,q=p.at(s,u);P.push(q.x,y,q.z);A.push(s,u,w,0+1)}if(i<n)for(let j=0;j<nc-1;j++){const k=(row)*nc+j;I.push(k,k+1,k+nc+1,k,k+nc+1,k+nc)}row++}}
    const W_=G.water=mat(SH.WATER_F,SH.WATER_V,{},{uRM:{value:G.RM},uRef:{value:null},uReflOn:{value:0},uRefY:{value:0},uLip:{value:new T.Vector3()}});this.addMesh(this.geo({position:[P,3],aW:[A,4]},I),W_,4,false)}
  banks(){const p=this.p,th=this.th;const cliff=[[-1.6,-2.2],[-.2,-.1],[.7,3.2],[1.5,7],[2.6,11.5],[5,15.5],[13,17.5],[34,20]],low=[[-2.2,-1.2],[0,.06],[1.2,.5],[3.2,1.0],[7,1.9],[14,3.4],[26,7.5],[46,15]];
    for(const sd of[-1,1]){const P=[],N=[],C=[],I=[],arr=sd<0?p.cl:p.cr,nc=8,edges=[-60];for(const f of p.falls){edges.push(f.s-.01,f.s+.01)}edges.push(p.len+165);const S=[];for(let s=-60;s<p.len+165;s+=3)S.push(s);for(const f of p.falls)S.push(f.s-.02,f.s+.02);S.sort((a,b)=>a-b);
      const r=rng(this.def.seed*7+sd);const jit=[];for(let j=0;j<nc;j++)jit.push(0);
      for(const s of S){const q0=Math.max(0,s),w=p.W(q0),k=ss(0,1,p.g(arr,q0)),y0=p.Y(s);for(let j=0;j<nc;j++){const o=lerp(low[j][0],cliff[j][0],k)+(j>1?(r()-.5)*(.6+j*.35):0),h=lerp(low[j][1],cliff[j][1],k)*(th.bankH||1)+(j>1?(r()-.5)*(.25+j*.22):0);const q=p.at(s,sd*(w+o));P.push(q.x,y0+h,q.z)}}
      const n=S.length;for(let i=0;i<n-1;i++)for(let j=0;j<nc-1;j++){const a=i*nc+j;sd>0?I.push(a,a+1,a+nc+1,a,a+nc+1,a+nc):I.push(a,a+nc+1,a+1,a,a+nc,a+nc+1)}
      const g=this.geo({position:[P,3]},I);g.computeVertexNormals();const cnt=P.length/3,aP=new Float32Array(cnt*4),aN=new Float32Array(cnt*4),aC=new Float32Array(cnt*4),aU=new Float32Array(cnt*2);const nn=g.attributes.normal.array;
      for(let i=0;i<cnt;i++){const s=S[(i/nc)|0],k=p.g(arr,Math.max(0,s));const lay=th.bankLayer??0;aP.set([P[i*3],P[i*3+1],P[i*3+2],lay],i*4);aN.set([nn[i*3]*127,nn[i*3+1]*127,nn[i*3+2]*127,0],i*4);const v=.5*(.8+.3*r());const ao=[.5,.55,.7,.75,.85,1,1,1][i%nc];aC.set([v,v,v,lerp(1,ao,.6+k*.4)],i*4)}
      const h=new T.BufferGeometry();h.setAttribute('aP',new T.BufferAttribute(aP,4));h.setAttribute('aN',new T.BufferAttribute(aN,4));h.setAttribute('aC',new T.BufferAttribute(aC,4));h.setAttribute('aU',new T.BufferAttribute(aU,2));h.setIndex(g.index);
      if(!th.noBanks)this.addMesh(h,modelMat('s',1,{}),2,true)}}
  decor(){const p=this.p,th=this.th,r=this.r,D=th.decor;const pick=a=>{let t=0;for(const q of a)t+=q[1];let x=r()*t;for(const q of a){x-=q[1];if(x<=0)return q[0]}return a[0][0]};
    const free=(s,u)=>!this.clear.some(c=>Math.abs(c[0]-s)<c[2]&&Math.abs(c[1]-u)<c[3]);this.clear=this.clear||[];
    for(const sd of[-1,1]){const arr=sd<0?p.cl:p.cr;
      if(D.cliffs)for(let s=-40;s<p.len+160;s+=5.2+r()*2.4){const q=Math.max(0,s),k=p.g(arr,q),w=p.W(q);if(p.falls.some(f=>Math.abs(f.s-s)<4.5))continue;if(r()<k*1.15-.1){const n=pick(D.cliffs),sc=.85+r()*.45,hh={cliffA:15,cliffB:20,cliffC:10}[n]||12;const rad={cliffA:3.6,cliffB:4.3,cliffC:3.3}[n]*sc;const u=sd*(w+rad*.62+r()*.9);
            this.put(n,s,u,0,r()*6.28,sc,sc*(.8+r()*.4)*(D.cliffH||1),sc);const top=hh*sc*.92*(D.cliffH||1);
            if(D.top&&r()<.8)this.put(pick(D.top),s,u+sd*(1.2+r()*3),top*.86,r()*6.28,.75+r()*.5);
            if(D.vines&&r()<D.vines)this.put(r()<.8?'vines':'lianas',s,sd*(w-.25+r()*.5),top*(.55+r()*.4),sd>0?-PI/2+(r()-.5)*.5:PI/2+(r()-.5)*.5,.8+r()*.5);
            if(D.ledge)for(let j=0;j<4;j++)if(r()<.7)this.put(pick(D.ledge),s+(r()-.5)*4,sd*(w+.4+r()*1.2),1.5+r()*top*.7,r()*6.28,.7+r()*.6)}
          if(r()<k*.75){const sc=1.25+r()*.6;this.put(r()<.6?'cliffB':'cliffA',s+3,sd*(w+11+r()*7),-1+4*r(),r()*6.28,sc,sc*(1+r()*.35)*(D.cliffH||1),sc);if(D.top&&r()<.8)this.put(pick(D.top),s+3,sd*(w+12+r()*6),(18+r()*4)*sc*.95*(D.cliffH||1),r()*6.28,1+r()*.6)}}
      // waterline: rocks, ferns, bushes
      if(D.edge)for(let s=-30;s<p.len+150;s+=D.edgeStep||3.1){const q=Math.max(0,s),k=p.g(arr,q),w=p.W(q);if(r()<.72){const n=pick(D.edge);const u=sd*(w+(n[0]=='r'?(-.3+r()*1.1):.7+r()*(1.2+2.2*(1-k))));if(free(s,u))this.put(n,s,u,n.startsWith('rock')?-.1:(.25+(1-k)*.35*Math.abs(Math.abs(u)-w)),r()*6.28,(n.startsWith('rock')?.55:.75)+r()*.7)}}
      // trees behind low banks
      if(D.trees)for(let s=-40;s<p.len+160;s+=D.treeStep||4.6){const q=Math.max(0,s),k=p.g(arr,q),w=p.W(q);if(r()<(1-k)*1.05){const o=3.5+r()*13;const n=pick(D.trees),u=sd*(w+o);if(free(s,u))this.put(n,s,u,.4+o*.16,r()*6.28,.8+r()*.5)}if(r()<(1-k)*.6){const o=17+r()*12;this.put(pick(D.back||D.trees),s,sd*(w+o),2.5+o*.16,r()*6.28,1.2+r()*.6)}}
      if(D.lean&&th.lean!==0)for(let s=30;s<p.len;s+=38+r()*46){const q=s,w=p.W(q);if(p.falls.some(f=>s-f.s>-16&&s-f.s<125)||p.g(p.cv,q)>.2)continue;const k=p.g(arr,q);this.put(D.lean,s,sd*(w+1.6),k>.5?3+r()*4:.3,sd>0?PI:0,.9+r()*.35)}
    }
    if(D.pads)for(let s=10;s<p.len;s+=7){const w=p.W(s);if(w>8.5&&r()<D.pads){const sd=r()<.5?-1:1,u=sd*(w-1.3-r()*2.4);if(free(s,u))this.put(r()<.75?'lilies':'lotus',s,u,.02,r()*6.28,.9+r()*.8)}}
    if(D.mist)for(let s=20;s<p.len+150;s+=20+r()*16){const w=p.W(s);const q=p.at(s,(r()-.5)*w*1.4);this.mist.push({s,x:q.x,y:q.y+3+r()*5,z:q.z,s_:26+r()*18,a:D.mist*(.6+r()*.7),r:0,f:0,w:1.7,ph:r()*6})}}
  fall(f){const p=this.p,hi=f.d<0?p.Y(f.s-.1):p.Y(f.s+.1),dr=Math.abs(f.d),lo=hi-dr,w=p.W(f.s)+2.2,P=[],A=[],I=[],nx=9,ny=14,dir=f.d<0?1:-1;for(let j=0;j<=ny;j++){const t=j/ny,out=.15+Math.sqrt(t)*.9+t*(dr*.16),y=hi+.03-t*t*dr*.55-t*dr*.45;for(let i=0;i<=nx;i++){const k=i/nx,u=(k-.5)*2*w,q=p.at(f.s+dir*(out+Math.sin(k*9+f.s)*.16*t),u);P.push(q.x,j?y:hi+.03,q.z);A.push(k,t,w*2,dr)}}
    for(let j=0;j<ny;j++)for(let i=0;i<nx;i++){const a=j*(nx+1)+i;I.push(a,a+1,a+nx+2,a,a+nx+2,a+nx+1)}
    this.addMesh(this.geo({position:[P,3],aF:[A,4]},I),mat(SH.FALL_F,SH.FALL_V,{},{uUp:{value:f.d>0?1:0}},{transparent:true,side:T.DoubleSide}),5,true);f.hi=hi;f.lo=lo;f.dir=dir;f.w=w;
    const b=p.at(f.s+dir*(1.6+dr*.16),0),r=this.r;for(let i=0;i<16;i++){const q=p.at(f.s+dir*(1.5+dr*.14+r()*5),(r()-.5)*w*1.9);this.mist.push({s:f.s,x:q.x,y:lo+.6+r()*dr*.45,z:q.z,s_:5+r()*8,a:.36+.2*r(),r:r()*6,f:0,w:1.1,ph:r()*6,rise:1,h:lo})}
    // rocks break the straight lip
    for(const sd of[-1,1]){this.put('rockA',f.s+dir*.4,sd*(w-1.6),f.d<0?-.5:-dr*.0-.3,r()*6,1.1,1.2,1.);this.put('rockC',f.s+dir*2.5,sd*(w-2.2),f.d<0?-.2:-.2,r()*6,1.1,.9,1.1)}if(f.d>0){for(const u of[-.45,.5]){const q=p.at(f.s-.5,u*w);this.k('rockB').add(f.s,q.x,hi-.35,q.z,r()*6,.75,.6,.6,r())}}}
  sheet(s,sd,wd,ht,y1){const p=this.p,w=p.W(s),P=[],A=[],I=[],nx=5,ny=10,o=p.at(s,0),y0=o.y;for(let j=0;j<=ny;j++){const t=j/ny,out=.2+Math.sqrt(t)*1.1+t*1.2;for(let i=0;i<=nx;i++){const k=i/nx,q=p.at(s+(k-.5)*wd*(1+.25*t),sd*(w+1.9-out));P.push(q.x,lerp(y0+ht,y0-.1,t*t*.55+t*.45),q.z);A.push(k,t,wd,ht)}}for(let j=0;j<ny;j++)for(let i=0;i<nx;i++){const a=j*(nx+1)+i;I.push(a,a+1,a+nx+2,a,a+nx+2,a+nx+1)}
    this.sheets=this.sheets||{P:[],A:[],I:[]};const b=this.sheets.P.length/3;this.sheets.P.push(...P);this.sheets.A.push(...A);this.sheets.I.push(...I.map(i=>i+b));for(let i=0;i<6;i++){const q=p.at(s+(this.r()-.5)*wd,sd*(w-1.2-this.r()*1.6));this.mist.push({s,x:q.x,y:y0+.6+this.r()*1.8,z:q.z,s_:3+this.r()*3.5,a:.34,r:this.r()*6,f:0,w:1.1,ph:this.r()*6,rise:1})}}
  sideFalls(){const p=this.p,r=this.r;for(const sd of[-1,1])for(let s=50+r()*50;s<p.len;s+=75+r()*70){if(p.g(sd<0?p.cl:p.cr,s)<.8||p.g(p.cv,s)>.1||p.falls.some(f=>Math.abs(f.s-s)<16))continue;this.sheet(s,sd,3+r()*2.5,9+r()*5)}
    if(this.sheets)this.addMesh(this.geo({position:[this.sheets.P,3],aF:[this.sheets.A,4]},this.sheets.I),mat(SH.FALL_F,SH.FALL_V,{},Object.assign({uUp:{value:1}},this.th.lava?{uDeep:{value:new T.Vector3(1.3,.05,.0)},uShal:{value:new T.Vector3(3.2,.35,.02)},uFoamC:{value:new T.Vector3(6,2.3,.35)}}:{}),{transparent:true,side:T.DoubleSide}),5,true)}
  rays(){const p=this.p,r=this.r,P=[],A=[],I=[],d=G.U.uSunD.value;const S=this.sunV();for(let s=20;s<p.len;s+=11+r()*14){const w=p.W(s),q=p.at(s,(r()-.5)*w*1.7),L=26,wd=2+r()*3.5,y=q.y-.5,b=P.length/3,h=q.h,rx=Math.cos(h),rz=Math.sin(h),k=r();for(const t of[0,1])for(const i of[0,1]){P.push(q.x+S[0]*L*t+rx*(i-.5)*wd,y+S[1]*L*t,q.z+S[2]*L*t+rz*(i-.5)*wd);A.push(i,t,k)}I.push(b,b+1,b+3,b,b+3,b+2)}
    this.addMesh(this.geo({position:[P,3],aR:[A,3]},I),mat(SH.RAY_F,SH.RAY_V,{},{},{transparent:true,depthWrite:false,side:T.DoubleSide,blending:T.AdditiveBlending}),8,false)}
  skyEdges(){const p=this.p,r=this.r,e=[-60,...p.falls.map(f=>f.s),p.len+165];for(const sd of[-1,1]){const P=[],A=[],I=[];let row=0;for(let k=0;k<e.length-1;k++){const n=Math.ceil((e[k+1]-e[k])/4);for(let i=0;i<=n;i++){const s=lerp(e[k],e[k+1],i/n),y=p.Y(clamp(s,e[k]+.01,e[k+1]-.01)),w=p.W(Math.max(0,s))+.68;for(let j=0;j<5;j++){const t=j/4,q=p.at(s,sd*(w+Math.sqrt(t)*1.1+t*.8));P.push(q.x,y+.02-t*t*9-t*3,q.z);A.push((s+400)/60%1*.98+.01,t,60,12)}if(i<n)for(let j=0;j<4;j++){const a=row*5+j;I.push(a,a+5,a+1,a+1,a+5,a+6)}row++}}
      this.addMesh(this.geo({position:[P,3],aF:[A,4]},I),mat(SH.FALL_F,SH.FALL_V,{EDGE:1},{uUp:{value:1}},{transparent:true,side:T.DoubleSide}),5,true)}
    for(let s=-30;s<p.len+160;s+=5){for(let k=0;k<2;k++){const sd=k?1:-1,o=14+r()*46,q=p.at(s,sd*o);this.mist.push({s,x:q.x,y:q.y-11-r()*7,z:q.z,s_:26+r()*22,a:.85,r:r()*6,f:0,w:1.5,ph:r()*6,cl:1})}}
    for(let s=20;s<p.len+150;s+=15+r()*9){const sd=r()<.5?-1:1,o=17+r()*34,sc=.8+r()*1.7,y=-5+r()*15;const u=sd*(o+sc*4);this.put('isle',s,u,y,r()*6,sc,sc*(.8+r()*.5),sc);const n=(['treeA','treeC','palmA','treeB'])[r()*4|0];this.put(n,s,u,y+.6*sc,r()*6,sc*.62);this.put('bush',s+1,u+1.6*sc,y+.7*sc,r()*6,sc*.9);this.put('ferns',s-1,u-1.4*sc,y+.6*sc,r()*6,sc);if(r()<.6)this.put('vines',s,u-sd*4.4*sc,y-.4,sd>0?-PI/2:PI/2,.8*sc)}}
  sunV(){const a=this.th.sun[0]*PI/180,e=this.th.sun[1]*PI/180;return[Math.sin(a)*Math.cos(e),Math.sin(e),-Math.cos(a)*Math.cos(e)]}
  sky(){const th=this.th,s=new T.SphereGeometry(1,40,20,0,PI*2,0,PI*.62);const m=mat(SH.SKY_F,SH.SKY_V,{},{uSky:{value:W.skyT},uSkyP:{value:new T.Vector4(...(th.skyP||[2,.1,1,.62]))}},{side:T.BackSide,depthWrite:false});this.addMesh(s,m,-10,true);
    if(W.farT)for(const L of th.farL||[[250,-10,118,5,.0,.40,.8],[205,-14,84,6,.37,.22,1]]){const g=new T.CylinderGeometry(1,1,1,48,1,true);const q=mat(SH.FAR_F,SH.FAR_V,{},{uFar:{value:W.farT},uFT:{value:new T.Vector3(...(th.farT||[1,1,1])).multiplyScalar(L[6])},uFR:{value:new T.Vector4(L[0],L[1],L[2],0)},uFR2:{value:new T.Vector4(L[3],L[4],L[5],0)}},{side:T.BackSide,transparent:true,depthWrite:false});q.userData.y=L[1];this.addMesh(g,q,-9+(250-L[0])*.01,true);(this.far=this.far||[]).push(q)}}
  apply(){const th=this.th,U=G.U,c=th.col;const az=th.sun[0]*PI/180,el=th.sun[1]*PI/180;this.sunAz=az;U.uSunD.value.set(Math.sin(az)*Math.cos(el),Math.sin(el),-Math.cos(az)*Math.cos(el));
    const S=(u,h,k=1)=>U[u].value.copy(v3(h)).multiplyScalar(k);S('uSunC',c.sun[0],c.sun[1]);S('uSkyC',c.sky[0],c.sky[1]);S('uGndC',c.gnd[0],c.gnd[1]);S('uFogA',c.fogA[0],c.fogA[1]);S('uFogB',c.fogB[0],c.fogB[1]);S('uDeep',c.deep);S('uShal',c.shal);S('uFoamC',c.foam||0xffffff);S('uWakeC',c.wake||0x8fe3dc);
    U.uFog.value.set(...th.fog,0);U.uGobo.value.set(...(th.gobo||[.010,1,.30,1]));U.uExp.value=th.exp||1;U.uWP.value.set(...(th.wp||[1,1,1,1]));U.uMoss.value.set(...(th.moss||[1,.45,.22,0]));
    for(let i=0;i<8;i++){const t=(th.tint&&th.tint[i])||[1,1,1];U.uTint.value[i].set(...t)}for(let i=0;i<14;i++){const t=(th.ct&&th.ct[i])||th.ctAll||[1,1,1];U.uCT.value[i].set(...t)}
    U.uTS.value=(th.ts||[.13,.24,.45,.32,.42,.19,.16,.2]);const g=th.grade||{};G.bloom=g.bloom??.5;G.fin.uniforms.uG.value.set(.5,g.vig??.28,g.sat??1.08,g.con??1.05);G.fin.uniforms.uLift.value.set(...(g.lift||[0,.004,.012]));G.fin.uniforms.uGain.value.set(...(g.gain||[1,1,1]));U.uGlowP.value.set(0,0,0,0);U.uGlowC.value.set(...(th.lampC||[1,.8,.5]));U.uGlow.value=th.glow??1.2;U.uCE.value.set(...(th.ce||[0,0,0]));this.lampA=th.lamp||0}
  update(s,dt,t,q){if(Math.abs(s-this.lastWin)>8){this.lastWin=s;for(const k in this.K)this.K[k].window(s,q);this.apK.window(s,1)}}
  dispose(){G.scene.traverse(o=>{if(o.geometry)o.geometry.dispose()});for(const m of G.mats)m.dispose();G.mats.length=0;G.scene.clear()}
}
