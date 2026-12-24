import * as T from '../funk/three.module.min.js';
import * as SH from './shaders.js';
export {T};
export const V='1';
const PI=Math.PI,clamp=(x,a,b)=>x<a?a:x>b?b:x,lerp=(a,b,t)=>a+(b-a)*t,ss=(a,b,x)=>{x=clamp((x-a)/(b-a),0,1);return x*x*(3-2*x)};
export {clamp,lerp,ss};
export function rng(s){return()=>{s|=0;s=s+0x6D2B79F5|0;let t=Math.imul(s^s>>>15,1|s);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
const v3=(h)=>{const r=(h>>16&255)/255,g=(h>>8&255)/255,b=(h&255)/255;return new T.Vector3(r*r,g*g,b*b)};
export {v3};

// ---------------------------------------------------------------- renderer
export const G={};
export function initGL(canvas){
  const R=new T.WebGLRenderer({canvas,antialias:false,powerPreference:'high-performance',stencil:false,depth:false});
  R.autoClear=false;R.outputColorSpace=T.LinearSRGBColorSpace;R.toneMapping=T.NoToneMapping;R.info.autoReset=false;
  G.R=R;G.scene=new T.Scene();G.scene.matrixAutoUpdate=false;G.cam=new T.PerspectiveCamera(62,1,.25,900);G.cam.layers.enable(1);G.cam.layers.enable(0);
  G.rcam=new T.PerspectiveCamera(62,1,.25,900);G.rcam.layers.set(1);
  G.U={uTime:{value:0},uCam:{value:new T.Vector3()},uSunD:{value:new T.Vector3(.3,.6,-.7).normalize()},uSunC:{value:new T.Vector3(1,1,1)},uSkyC:{value:new T.Vector3()},uGndC:{value:new T.Vector3()},uFogA:{value:new T.Vector3()},uFogB:{value:new T.Vector3()},uFog:{value:new T.Vector4()},uExp:{value:1},uNoise:{value:noiseTex()},uGobo:{value:new T.Vector4(.012,1,.4,1)},uGlowP:{value:new T.Vector4()},uGlowC:{value:new T.Vector3()},
    uTiles:{value:null},uTint:{value:Array.from({length:8},()=>new T.Vector3(1,1,1))},uTS:{value:[.16,.22,.45,.35,.42,.2,.16,.2]},uMoss:{value:new T.Vector4(1,.5,.25,0)},uCards:{value:null},uCT:{value:Array.from({length:14},()=>new T.Vector3(1,1,1))},uWind:{value:1},uFlap:{value:9},uSeq:{value:0},uGlow:{value:1.2},uCE:{value:new T.Vector3()},
    uWN:{value:waveTex()},uSpr:{value:sprTex()},uFoamC:{value:new T.Vector3(1,1,1)},uDeep:{value:new T.Vector3()},uShal:{value:new T.Vector3()},uWakeC:{value:new T.Vector3()},uWP:{value:new T.Vector4(1,1,1,1)},uPl:{value:new T.Vector4(0,-99,0,0)}};
  G.fsq=new T.Mesh(new T.BufferGeometry(),null);G.fsq.geometry.setAttribute('position',new T.BufferAttribute(new Float32Array([-1,-1,0,3,-1,0,-1,3,0]),3));G.fsq.frustumCulled=false;G.fs=new T.Scene();G.fs.add(G.fsq);G.fcam=new T.Camera();
  const pm=(f,u)=>new T.RawShaderMaterial({glslVersion:T.GLSL3,vertexShader:SH.FS_V,fragmentShader:f,uniforms:u,depthTest:false,depthWrite:false});
  G.down=pm(SH.DOWN_F,{uT:{value:null},uPx:{value:new T.Vector2()},uTh:{value:0}});G.blur=pm(SH.BLUR_F,{uT:{value:null},uPx:{value:new T.Vector2()}});
  G.fin=pm(SH.FIN_F,{uT:{value:null},uB1:{value:null},uB2:{value:null},uG:{value:new T.Vector4(.5,.3,1.1,1.06)},uLift:{value:new T.Vector3()},uGain:{value:new T.Vector3(1,1,1)},uSpeed:{value:0},uTime:G.U.uTime,uUnder:{value:0}});
  return R;
}
export const QL=[{px:2.3e6,dpr:2,msaa:4,ref:.5,bloom:1,range:1},{px:1.3e6,dpr:1.6,msaa:4,ref:.38,bloom:1,range:.85},{px:8e5,dpr:1.3,msaa:2,ref:.3,bloom:1,range:.7},{px:5e5,dpr:1,msaa:0,ref:.24,bloom:0,range:.55},{px:3.4e5,dpr:1,msaa:0,ref:0,bloom:0,range:.45}];
G.q=0;
export function setQ(q){G.q=clamp(q,0,QL.length-1);resize()}
export function resize(){
  const w=Math.max(2,innerWidth),h=Math.max(2,innerHeight),q=QL[G.q];let d=Math.min(devicePixelRatio||1,q.dpr);d=Math.min(d,Math.sqrt(q.px/(w*h)));
  G.R.setPixelRatio(d);G.R.setSize(w,h,false);const W=Math.round(w*d),H=Math.round(h*d);
  for(const k of['rt','b1','b1b','b2','b2b','ref'])if(G[k]){G[k].dispose();G[k]=null}
  const rt=(w,h,o={})=>new T.WebGLRenderTarget(Math.max(4,w|0),Math.max(4,h|0),Object.assign({type:T.UnsignedByteType,format:T.RGBAFormat,depthBuffer:false,generateMipmaps:false,minFilter:T.LinearFilter,magFilter:T.LinearFilter},o));
  G.rt=rt(W,H,{depthBuffer:true,samples:q.msaa});if(q.bloom){G.b1=rt(W/4,H/4);G.b1b=rt(W/4,H/4);G.b2=rt(W/12,H/12);G.b2b=rt(W/12,H/12)}
  G.ref=q.ref?rt(W*q.ref,H*q.ref,{depthBuffer:true}):null;
  G.cam.aspect=w/h;G.port=h>=w;G.cam.updateProjectionMatrix();G.W=W;G.H=H;
  if(G.mats)for(const m of G.mats)if(m.userData.a2c){const on=q.msaa>0;if(on!==('A2C'in m.defines)){if(on)m.defines.A2C=1;else delete m.defines.A2C;m.alphaToCoverage=on;m.needsUpdate=true}}
}
function pass(m,t){G.fsq.material=m;G.R.setRenderTarget(t);G.R.render(G.fs,G.fcam)}
const pl=new T.Plane(),cp=new T.Vector4(),qv=new T.Vector4(),RM=new T.Matrix4();G.RM=RM;
export function renderFrame(refY,hooks){
  const R=G.R,c=G.cam,U=G.U;R.info.reset();c.updateMatrixWorld();U.uCam.value.setFromMatrixPosition(c.matrixWorld);
  if(G.ref&&c.position.y>refY+.2){ // planar reflection
    const r=G.rcam;const p=c.position,f=new T.Vector3(0,0,-1).applyQuaternion(c.quaternion),u=new T.Vector3(0,1,0).applyQuaternion(c.quaternion);
    r.position.set(p.x,2*refY-p.y,p.z);r.up.set(-u.x,u.y,-u.z).multiplyScalar(1);r.up.set(u.x,-u.y,u.z);r.lookAt(p.x+f.x,2*refY-p.y-f.y,p.z+f.z);r.projectionMatrix.copy(c.projectionMatrix);r.updateMatrixWorld();r.matrixWorldInverse.copy(r.matrixWorld).invert();
    RM.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1).multiply(r.projectionMatrix).multiply(r.matrixWorldInverse);
    pl.setFromNormalAndCoplanarPoint(new T.Vector3(0,1,0),new T.Vector3(0,refY-.02,0)).applyMatrix4(r.matrixWorldInverse);cp.set(pl.normal.x,pl.normal.y,pl.normal.z,pl.constant);
    const P=r.projectionMatrix.elements;qv.set((Math.sign(cp.x)+P[8])/P[0],(Math.sign(cp.y)+P[9])/P[5],-1,(1+P[10])/P[14]);cp.multiplyScalar(2/cp.dot(qv));P[2]=cp.x;P[6]=cp.y;P[10]=cp.z+1;P[14]=cp.w;
    U.uCam.value.copy(r.position);if(hooks)hooks(true);R.setRenderTarget(G.ref);R.clear();R.render(G.scene,r);if(hooks)hooks(false);U.uCam.value.copy(c.position);
    G.reflOn=1;
  }else G.reflOn=0;
  if(G.water){G.water.uniforms.uRef.value=G.ref?G.ref.texture:null;G.water.uniforms.uReflOn.value=G.reflOn;G.water.uniforms.uRefY.value=refY}
  R.setRenderTarget(G.rt);R.clear();R.render(G.scene,c);
  const F=G.fin.uniforms;F.uT.value=G.rt.texture;
  if(G.b1){const D=G.down.uniforms,B=G.blur.uniforms;D.uT.value=G.rt.texture;D.uPx.value.set(1/G.W,1/G.H);D.uTh.value=.78;pass(G.down,G.b1);
    B.uT.value=G.b1.texture;B.uPx.value.set(1/G.b1.width,0);pass(G.blur,G.b1b);B.uT.value=G.b1b.texture;B.uPx.value.set(0,1/G.b1.height);pass(G.blur,G.b1);
    D.uT.value=G.b1.texture;D.uPx.value.set(1/G.b1.width,1/G.b1.height);D.uTh.value=0;pass(G.down,G.b2);
    B.uT.value=G.b2.texture;B.uPx.value.set(1/G.b2.width,0);pass(G.blur,G.b2b);B.uT.value=G.b2b.texture;B.uPx.value.set(0,1/G.b2.height);pass(G.blur,G.b2);F.uB1.value=G.b1.texture;F.uB2.value=G.b2.texture;F.uG.value.x=G.bloom??.5}
  else{F.uB1.value=F.uB2.value=G.rt.texture;F.uG.value.x=0}
  pass(G.fin,null);
}
// ---------------------------------------------------------------- generated textures
function noiseTex(){const N=256,d=new Uint8Array(N*N*4),r=rng(7);
  for(let c=0;c<4;c++){const A=new Float32Array(N*N);let am=1,tot=0;for(let f=4;f<=64;f*=2){const g=new Float32Array(f*f);for(let i=0;i<g.length;i++)g[i]=r();for(let y=0;y<N;y++)for(let x=0;x<N;x++){const u=x/N*f,v=y/N*f,i=u|0,j=v|0;let a=u-i,b=v-j;a=a*a*(3-2*a);b=b*b*(3-2*b);const i1=(i+1)%f,j1=(j+1)%f;A[y*N+x]+=am*lerp(lerp(g[j*f+i],g[j*f+i1],a),lerp(g[j1*f+i],g[j1*f+i1],a),b)}tot+=am;am*=.55}
    let mn=9,mx=-9;for(const q of A){mn=Math.min(mn,q);mx=Math.max(mx,q)}for(let i=0;i<A.length;i++)d[i*4+c]=(A[i]-mn)/(mx-mn)*255}
  const t=new T.DataTexture(d,N,N,T.RGBAFormat);t.wrapS=t.wrapT=T.RepeatWrapping;t.minFilter=T.LinearMipmapLinearFilter;t.magFilter=T.LinearFilter;t.generateMipmaps=true;t.needsUpdate=true;return t}
function waveTex(){const N=256,h=new Float32Array(N*N),r=rng(3),w=[];for(let i=0;i<46;i++){const a=(r()-.5)*2.1,k=2+r()*r()*20;w.push([Math.round(Math.sin(a)*k),Math.round(Math.cos(a)*k)||1,r()*6.28,1/(1+k*.55)])}
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){let s=0;for(const q of w){const p=Math.sin((q[0]*x+q[1]*y)/N*6.2832+q[2]);s+=(1-Math.abs(p))*q[3]*1.3+p*q[3]*.6}h[y*N+x]=s}
  const d=new Uint8Array(N*N*4);for(let y=0;y<N;y++)for(let x=0;x<N;x++){const i=y*N+x,dx=h[y*N+(x+1)%N]-h[y*N+(x+N-1)%N],dy=h[((y+1)%N)*N+x]-h[((y+N-1)%N)*N+x];d[i*4]=clamp(128+dx*230,0,255);d[i*4+1]=clamp(128+dy*230,0,255);d[i*4+2]=clamp(h[i]*20+128,0,255);d[i*4+3]=255}
  const t=new T.DataTexture(d,N,N,T.RGBAFormat);t.wrapS=t.wrapT=T.RepeatWrapping;t.minFilter=T.LinearMipmapLinearFilter;t.magFilter=T.LinearFilter;t.generateMipmaps=true;t.anisotropy=4;t.needsUpdate=true;return t}
function sprTex(){const c=document.createElement('canvas');c.width=512;c.height=128;const g=c.getContext('2d');g.fillStyle='#000';g.fillRect(0,0,512,128);const r=rng(5);g.globalCompositeOperation='lighter';
  const blob=(x,y,q,a)=>{const k=g.createRadialGradient(x,y,0,x,y,q);k.addColorStop(0,`rgba(255,255,255,${a})`);k.addColorStop(.5,`rgba(255,255,255,${a*.45})`);k.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=k;g.fillRect(x-q,y-q,q*2,q*2)};
  for(let i=0;i<46;i++){const a=r()*6.28,d=Math.sqrt(r())*26,q=14+r()*20;blob(64+Math.cos(a)*d,64+Math.sin(a)*d,q,.12)}g.globalCompositeOperation='multiply';{const k=g.createRadialGradient(64,64,22,64,64,62);k.addColorStop(0,'#fff');k.addColorStop(1,'#000');g.fillStyle=k;g.fillRect(0,0,128,128)}g.globalCompositeOperation='lighter';
  blob(192,64,30,1);blob(192,64,18,1);blob(320,64,60,.8);blob(320,64,16,1);
  g.fillStyle='#fff';g.beginPath();g.moveTo(448,16);g.quadraticCurveTo(486,64,448,112);g.quadraticCurveTo(410,64,448,16);g.fill();
  const t=new T.CanvasTexture(c);t.generateMipmaps=true;t.minFilter=T.LinearMipmapLinearFilter;t.flipY=false;return t}
// ---------------------------------------------------------------- image arrays
const loadImg=u=>new Promise(r=>{const i=new Image();i.onload=()=>r(i);i.onerror=()=>r(null);i.src=u});
export {loadImg};
export async function arrayTex(urls,N,fallback){
  const im=await Promise.all(urls.map(u=>u?loadImg(u):null));const d=new Uint8Array(N*N*4*urls.length);const c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d',{willReadFrequently:true});
  im.forEach((i,k)=>{g.clearRect(0,0,N,N);if(i){g.save();g.translate(0,N);g.scale(1,-1);g.drawImage(i,0,0,N,N);g.restore()}else fallback(g,N,k);const p=g.getImageData(0,0,N,N).data;
    bleed(p,N);d.set(p,N*N*4*k)});
  const t=new T.DataArrayTexture(d,N,N,urls.length);t.format=T.RGBAFormat;t.minFilter=T.LinearMipmapLinearFilter;t.magFilter=T.LinearFilter;t.wrapS=t.wrapT=urls.length>8?T.ClampToEdgeWrapping:T.RepeatWrapping;t.generateMipmaps=true;t.anisotropy=4;t.needsUpdate=true;return t}
function bleed(p,N){ // fill transparent texels with nearby colour so mipmaps never pick up a halo
  let any=false;for(let i=3;i<p.length;i+=64)if(p[i]<250){any=true;break}if(!any)return;let L=[];let w=N,src=new Float32Array(N*N*4);for(let i=0;i<N*N;i++){const a=p[i*4+3]/255,k=a>.5?1:a*a;src[i*4]=p[i*4]*k;src[i*4+1]=p[i*4+1]*k;src[i*4+2]=p[i*4+2]*k;src[i*4+3]=k}L.push([src,w]);
  while(w>1){const n=w/2,d=new Float32Array(n*n*4),s=L[L.length-1][0];for(let y=0;y<n;y++)for(let x=0;x<n;x++)for(let c=0;c<4;c++)d[(y*n+x)*4+c]=s[(2*y*w+2*x)*4+c]+s[(2*y*w+2*x+1)*4+c]+s[((2*y+1)*w+2*x)*4+c]+s[((2*y+1)*w+2*x+1)*4+c];L.push([d,n]);w=n}
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){const i=(y*N+x)*4;if(p[i+3]>200)continue;for(let l=1;l<L.length;l++){const[s,n]=L[l],j=((y>>l)*n+(x>>l))*4;if(s[j+3]>.4){const k=s[j+3];p[i]=s[j]/k;p[i+1]=s[j+1]/k;p[i+2]=s[j+2]/k;break}}}}
export function tex2(img,o={}){const t=new T.Texture(img);t.flipY=true;t.minFilter=o.mip?T.LinearMipmapLinearFilter:T.LinearFilter;t.magFilter=T.LinearFilter;t.generateMipmaps=!!o.mip;t.wrapS=T.RepeatWrapping;t.wrapT=T.ClampToEdgeWrapping;t.needsUpdate=true;return t}
// ---------------------------------------------------------------- models
export const MD={};
export async function loadModels(base){
  const[j,b]=await Promise.all([fetch(base+'models.json?v='+V).then(r=>r.json()),fetch(base+'models.bin?v='+V).then(r=>r.arrayBuffer())]);
  for(const k in j){const e=j[k],m={meta:e};for(const w of['s','c'])if(e[w]){const[vo,n,io,ic,sc]=e[w],g=new T.BufferGeometry();
      const f=new Int16Array(b,vo,n*10),i8=new Int8Array(b,vo,n*20),u8=new Uint8Array(b,vo,n*20),u16=new Uint16Array(b,vo,n*10);
      const ib=new T.InterleavedBuffer(f,10);const mkI=(A,ty,size,off,norm,stride)=>{const nb=new T.InterleavedBuffer(A,stride);return new T.InterleavedBufferAttribute(nb,size,off,norm)};
      g.setAttribute('aP',new T.InterleavedBufferAttribute(ib,4,0,false));g.setAttribute('aN',mkI(i8,0,4,8,false,20));g.setAttribute('aC',mkI(u8,0,4,12,true,20));g.setAttribute('aU',mkI(u16,0,2,8,true,10));
      g.setIndex(new T.BufferAttribute(new Uint16Array(b,io,ic),1));m[w]={g,sc,n,f}}
    MD[k]=m}
}
export function outline(name,y0=0,bins=40){ // waterline footprint of a solid model at height y0
  const m=MD[name];if(m['o'+y0])return m['o'+y0];const{g,sc,f}=m.s,ix=g.index.array,r=new Float32Array(bins),P=i=>[f[i*10]*sc,f[i*10+1]*sc-y0,f[i*10+2]*sc];
  for(let i=0;i<ix.length;i+=3){const t=[P(ix[i]),P(ix[i+1]),P(ix[i+2])];const c=[];for(let k=0;k<3;k++){const a=t[k],b=t[(k+1)%3];if((a[1]<0)!==(b[1]<0)){const q=a[1]/(a[1]-b[1]);c.push([a[0]+(b[0]-a[0])*q,a[2]+(b[2]-a[2])*q])}}
    if(c.length==2)for(let q=0;q<=6;q++){const x=lerp(c[0][0],c[1][0],q/6),z=lerp(c[0][1],c[1][1],q/6),a=Math.atan2(x,z),b=((a/(2*PI)*bins)%bins+bins)%bins|0;r[b]=Math.max(r[b],Math.hypot(x,z))}}
  for(let k=0;k<bins;k++)if(!r[k]){let a=0,n=0;for(let j=1;j<bins/2&&!n;j++){for(const q of[k-j,k+j]){const v=r[(q+bins)%bins];if(v){a+=v;n++}}}r[k]=n?a/n:0}
  return m['o'+y0]=r}
export function ringGeo(name){const m=MD[name];if(m.ring)return m.ring;const r=outline(name),n=r.length,p=[],a=[],ix=[];for(let i=0;i<=n;i++){const k=i%n,an=(i+.5)/n*2*PI,q=r[k];for(const o of[-.25,.2,.6,1]){p.push(Math.sin(an)*Math.max(.02,q*(o<0?.93:1)),0,Math.cos(an)*Math.max(.02,q*(o<0?.93:1)));a.push(an,o)}}
  for(let i=0;i<n;i++)for(let j=0;j<3;j++){const b=i*4+j;ix.push(b,b+4,b+5,b,b+5,b+1)}const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setAttribute('aR',new T.Float32BufferAttribute(a,2));g.setIndex(ix);return m.ring=g}
// ---------------------------------------------------------------- materials
G.mats=[];
export function mat(fs,vs,def,own={},o={}){const U=Object.assign({},G.U,own);const m=new T.RawShaderMaterial(Object.assign({glslVersion:T.GLSL3,vertexShader:vs,fragmentShader:fs,uniforms:U,defines:def},o));m.userData.a2c=!!o.a2c;delete m.a2c;G.mats.push(m);return m}
export function modelMat(part,sc,def,own={}){const c=part=='c';const d=Object.assign({},def);const on=c&&QL[G.q].msaa>0;if(on)d.A2C=1;
  const U=Object.assign({uS:{value:sc},uFade:{value:1},uRim:{value:.35},uEmit:{value:new T.Vector3()}},own);const m=new T.RawShaderMaterial({glslVersion:T.GLSL3,vertexShader:SH.SOLID_V,fragmentShader:c?SH.CARD_F:SH.SOLID_F,uniforms:Object.assign({},G.U,U),defines:d,side:c?T.DoubleSide:T.FrontSide,alphaToCoverage:on});m.userData.a2c=c;G.mats.push(m);return m}
export function actor(name,def={},own={}){const g=new T.Group(),m=MD[name];g.userData.mats=[];for(const p of['s','c'])if(m[p]){const mt=modelMat(p,m[p].sc,def,own);const o=new T.Mesh(m[p].g,mt);o.frustumCulled=false;o.layers.enable(1);g.add(o);g.userData.mats.push(mt)}return g}
// instanced kind: items sorted along the river; only the visible window is uploaded
export class Kind{
  constructor(name,o={}){this.name=name;this.items=[];this.range=o.range||230;this.o=o;this.last=-1}
  add(s,x,y,z,yaw,sx,sy,sz,r){this.items.push([s,x,y,z,yaw,sx,sy??sx,sz??sx,r??Math.random()])}
  build(scene){this.items.sort((a,b)=>a[0]-b[0]);const n=this.items.length;if(!n)return;let mx=0,j=0;for(let i=0;i<n;i++){while(this.items[i][0]-this.items[j][0]>this.range+60)j++;mx=Math.max(mx,i-j+1)}
    this.cap=mx+2;this.a=new T.InstancedBufferAttribute(new Float32Array(this.cap*4),4);this.b=new T.InstancedBufferAttribute(new Float32Array(this.cap*4),4);this.a.setUsage(T.DynamicDrawUsage);this.b.setUsage(T.DynamicDrawUsage);this.ms=[];
    const mk=(g,mt,l,ro)=>{const q=new T.InstancedBufferGeometry();q.index=g.index;for(const k in g.attributes)q.setAttribute(k,g.attributes[k]);q.setAttribute('iA',this.a);q.setAttribute('iB',this.b);const m=new T.Mesh(q,mt);m.frustumCulled=false;m.matrixAutoUpdate=false;m.renderOrder=ro;if(l)m.layers.enable(1);scene.add(m);this.ms.push(m)};
    const m=MD[this.name],d=Object.assign({INST:1},this.o.def||{});
    if(m.s)mk(m.s.g,modelMat('s',m.s.sc,d,this.o.own),this.o.refl!==false,this.o.ro||1);if(m.c)mk(m.c.g,modelMat('c',m.c.sc,d,this.o.own),this.o.refl!==false&&this.o.cardRefl!==false,3);
    if(this.o.ring)mk(ringGeo(this.name),mat(SH.RING_F,SH.RING_V,{},{}, {transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2}),false,6)}
  window(s,k){if(!this.ms)return;const lo=s-(this.o.back||16),hi=s+this.range*k;let c=0;for(const i of this.items){if(i[0]<lo)continue;if(i[0]>hi||c>=this.cap)break;if(i.dead)continue;this.a.setXYZW(c,i[1],i[2],i[3],i[4]);this.b.setXYZW(c,i[5],i[6],i[7],i[8]);c++}
    for(const m of this.ms){m.geometry.instanceCount=c;m.visible=c>0}this.a.needsUpdate=this.b.needsUpdate=true}
}
// dynamic billboards
export class Sprites{
  constructor(scene,n,o={}){this.n=n;this.p=[];const g=new T.InstancedBufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute([-.5,-.5,0,.5,-.5,0,.5,.5,0,-.5,.5,0],3));g.setIndex([0,1,2,0,2,3]);this.at=['iA','iB','iC'].map(k=>{const a=new T.InstancedBufferAttribute(new Float32Array(n*4),4);a.setUsage(T.DynamicDrawUsage);g.setAttribute(k,a);return a});this.g=g;
    this.m=new T.Mesh(g,mat(SH.SPR_F,SH.SPR_V,{},{},{transparent:true,depthWrite:false,side:T.DoubleSide,blending:o.add?T.AdditiveBlending:T.NormalBlending}));this.m.frustumCulled=false;this.m.renderOrder=o.ro||9;if(o.refl)this.m.layers.enable(1);scene.add(this.m)}
  emit(o){if(this.p.length>=this.n)this.p.shift();this.p.push(Object.assign({x:0,y:0,z:0,vx:0,vy:0,vz:0,g:0,s:1,gs:0,a:1,r:0,vr:0,f:0,w:1,l:1,t:0,c:[1,1,1],m:0,drag:0,fin:.12},o))}
  step(dt){for(const p of this.p){p.t+=dt;p.vy-=p.g*dt;const k=1-p.drag*dt;p.vx*=k;p.vz*=k;p.vy*=k;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;p.s+=p.gs*dt;p.r+=p.vr*dt;if(p.fy!==undefined&&p.y<p.fy){p.t=p.l}}this.p=this.p.filter(p=>p.t<p.l)}
  flush(cam,extra=[]){const L=this.p.concat(extra);const cx=cam.position.x,cy=cam.position.y,cz=cam.position.z;for(const p of L)p.d=(p.x-cx)**2+(p.y-cy)**2+(p.z-cz)**2;L.sort((a,b)=>b.d-a.d);const n=Math.min(this.n,L.length),o=L.length-n;for(let i=0;i<n;i++){const p=L[i+o],k=p.l?p.t/p.l:.5;const a=p.l?p.a*Math.min(1,k/p.fin)*(1-ss(.45,1,k)):p.a;this.at[0].setXYZW(i,p.x,p.y,p.z,p.s);this.at[1].setXYZW(i,p.r,a,p.f,p.w);this.at[2].setXYZW(i,p.c[0],p.c[1],p.c[2],p.m)}for(const a of this.at)a.needsUpdate=true;this.g.instanceCount=n;this.m.visible=n>0}
}
