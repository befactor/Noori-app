// Shared GLSL for the river world. Colours are handled in "gamma 2" space: sample*sample in, sqrt out.
export const COMMON=`
precision highp float;precision highp int;precision highp sampler2DArray;
uniform mat4 projectionMatrix,viewMatrix,modelMatrix;uniform float uTime;uniform vec3 uCam,uSunD,uSunC,uSkyC,uGndC,uFogA,uFogB;uniform vec4 uFog;/*density,mist,mistHeight,waterY*/
uniform float uExp;uniform sampler2D uNoise;uniform vec4 uGobo;/*scale,strength,minimum,speed*/uniform vec4 uGlowP;uniform vec3 uGlowC;
vec3 tone(vec3 c){c*=uExp;c=(c*(2.51*c+.03))/(c*(2.43*c+.59)+.14);return sqrt(clamp(c,0.,1.));}
vec4 nz(vec2 p){return texture(uNoise,p);}
float gobo(vec3 p){vec2 q=p.xz+uSunD.xz/max(uSunD.y,.3)*-p.y;float a=nz(q*uGobo.x+uTime*uGobo.w*.004).r*.62+nz(q*uGobo.x*2.7-uTime*uGobo.w*.006).g*.38;return mix(1.,mix(uGobo.z,1.,smoothstep(.40,.60,a)),uGobo.y);}
vec3 fogc(vec3 v){float s=max(dot(normalize(vec3(v.x,v.y*.5,v.z)),normalize(vec3(uSunD.x,uSunD.y*.35,uSunD.z))),0.);return mix(uFogA,uFogB,s*s*s*.85+.1*max(v.y,0.));}
vec3 fog(vec3 c,vec3 wp){vec3 d=wp-uCam;float l=length(d);vec3 v=d/l;float f=1.-exp(-pow(l*uFog.x,1.55));
 float h=max(wp.y-uFog.w,0.);float m=(1.-exp(-max(l-10.,0.)*uFog.y))*exp(-h/uFog.z);m*=.72+.5*nz(wp.xz*.006+vec2(uTime*.004,0.)).b;
 return mix(c,fogc(v),clamp(f+m*(1.-f),0.,1.));}
vec3 lit(vec3 alb,vec3 n,vec3 wp,float ao,float wrap){float g=gobo(wp);float d=clamp((dot(n,uSunD)+wrap)/(1.+wrap),0.,1.);
 vec3 amb=mix(uGndC,uSkyC,n.y*.5+.5);vec3 c=alb*(amb*ao+uSunC*d*g*(.35+.65*ao));
 vec3 gd=uGlowP.xyz-wp;c+=alb*uGlowC*uGlowP.w/(1.+dot(gd,gd)*.03)*max(dot(n,normalize(gd))*.6+.4,0.);return c;}
`;
const VTX=`
in vec4 aP;in vec4 aN;in vec4 aC;in vec2 aU;uniform float uS;
#ifdef INST
in vec4 iA;in vec4 iB;
#endif
out vec3 vW,vN,vL,vLN;out vec4 vC;out vec2 vU;flat out int vLy;out float vWv;out float vB;out float vR;
uniform float uWind,uFlap;
void main(){vec3 p=aP.xyz*uS;vec3 n=normalize(aN.xyz);vLy=int(aP.w+.5);vWv=aN.w/127.;vU=aU;vC=aC;
#ifdef FLAPS
 float fl=0.;
 #ifdef INST
 fl=iB.w*40.;
 #endif
 float w=vWv;p.y+=sin(uTime*uFlap+fl+p.z*.4)*w*w*.75;p.x*=1.-.22*w*abs(sin(uTime*uFlap+fl));
#endif
#ifdef INST
 vec3 s=iB.xyz;vL=p*s;vLN=n;p*=s;n=normalize(n/s);float c=cos(iA.w),q=sin(iA.w);p=vec3(c*p.x+q*p.z,p.y,-q*p.x+c*p.z)+iA.xyz;n=vec3(c*n.x+q*n.z,n.y,-q*n.x+c*n.z);vB=iA.y;vR=iB.w;
#else
 vL=p;vLN=n;p=(modelMatrix*vec4(p,1.)).xyz;n=normalize(mat3(modelMatrix)*n);vB=-1e3;vR=.5;
#endif
#ifndef FLAPS
 float wv=vWv*uWind;p+=vec3(sin(uTime*1.3+p.x*.22+p.z*.17),sin(uTime*2.1+p.x*.5)*.4,cos(uTime*1.1+p.z*.25))*wv*.22+vec3(sin(uTime*4.3+p.x*2.+p.y*1.7),0.,cos(uTime*3.7+p.z*2.))*wv*.045;
#endif
 vW=p;vN=n;gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);}`;
export const SOLID_V=COMMON+VTX;
export const SOLID_F=COMMON+`
in vec3 vW,vN,vL,vLN;in vec4 vC;in vec2 vU;flat in int vLy;in float vWv,vB,vR;out vec4 o;
uniform sampler2DArray uTiles;uniform vec3 uTint[8];uniform float uTS[8];uniform vec4 uMoss;/*amount,threshold,softness,side*/uniform float uSeq,uFade,uRim,uGlow;uniform vec3 uEmit;
vec3 tri(int l,vec3 p,vec3 n){vec3 w=pow(abs(n),vec3(5.));w/=w.x+w.y+w.z;float s=uTS[l];vec3 c=vec3(0.);
 if(w.x>.04)c+=texture(uTiles,vec3(p.zy*s,l)).rgb*w.x;if(w.y>.04)c+=texture(uTiles,vec3(p.xz*s,l)).rgb*w.y;if(w.z>.04)c+=texture(uTiles,vec3(p.xy*s,l)).rgb*w.z;return c*c*uTint[l];}
void main(){
 #ifdef DITHER
 if(uFade<1.){float h=fract(52.98*fract(dot(floor(gl_FragCoord.xy),vec2(.0671,.00584))));if(h>uFade)discard;}
 #endif
 vec3 n=normalize(vN),v=normalize(uCam-vW);if(!gl_FrontFacing)n=-n;vec3 alb;float ao=vC.a;vec3 em=uEmit;float gl=0.;
 if(vLy<8){alb=tri(vLy,vL,vLN)*vC.rgb*vC.rgb*4.;
  if(vLy==0||vLy==5||vLy==3||vLy==6||vLy==7){float nn=nz(vL.xz*.09+vL.y*.05+vR).r*.6+nz(vL.xy*.21+vR).g*.4;float k=vLy==3?.45:1.;
   float m=smoothstep(uMoss.y-uMoss.z,uMoss.y+uMoss.z,n.y*.75+(nn-.5)*1.9+(1.-ao)*.25-(vLy==3?.12:0.))*uMoss.x*k;
   if(m>.01){vec3 mc=tri(1,vL,vLN);alb=mix(alb,mc*(.75+.5*nn),m);n=normalize(n+(vec3(nn)-.5)*.35*m);}}
  float wt=smoothstep(1.1,.0,vW.y-vB-.25*nz(vW.xz*.2).r)*step(-900.,vB);alb*=1.-.55*wt;gl=wt*.5;
 }else alb=vC.rgb*vC.rgb;
 if(vLy==13)em+=alb*uGlow;if(vLy==16){float fc=pow(1.-abs(dot(n,v)),1.5);em+=alb*(.55+1.5*fc)*uGlow*.45;}
 if(vLy==14){float k=fract(uSeq-vWv*1.0);k=smoothstep(.72,.98,k);alb=mix(alb,vec3(.75,1.,.12),k);em+=vec3(.7,1.,.1)*k*1.6;}
 vec3 c=lit(alb,n,vW,ao,.25);
 float fr=pow(1.-max(dot(n,v),0.),3.);c+=mix(uSkyC,uSunC,.4)*fr*(uRim+gl)*ao*(.3+.7*max(n.y+.4,0.));
 vec3 h=normalize(v+uSunD);float sp=vLy==12?0.:pow(max(dot(n,h),0.),vLy>=8?42.:22.)*(vLy>=8?.22:.10+gl*.5);c+=uSunC*sp*ao*gobo(vW);
 c+=em;o=vec4(tone(fog(c,vW)),1.);}`;
export const CARD_F=COMMON+`
in vec3 vW,vN,vL,vLN;in vec4 vC;in vec2 vU;flat in int vLy;in float vWv,vB,vR;out vec4 o;
uniform sampler2DArray uCards;uniform vec3 uCT[14],uCE;uniform float uFade;uniform vec3 uEmit;
void main(){float cd=length(vW-uCam);if(cd<11.){float h=fract(52.98*fract(dot(floor(gl_FragCoord.xy),vec2(.0671,.00584))));if(h>(cd-3.5)/7.5)discard;}vec4 t=texture(uCards,vec3(vU,vLy));
 vec2 dx=dFdx(vU*512.),dy=dFdy(vU*512.);float ml=max(0.,.5*log2(max(dot(dx,dx),dot(dy,dy))));float a=t.a*(1.+ml*.28);
 #ifdef A2C
 a=clamp((a-.45)/max(fwidth(a),1e-4)+.5,0.,1.);if(a<.02)discard;
 #else
 if(a<.45)discard;a=1.;
 #endif
 vec3 alb=t.rgb*t.rgb*uCT[vLy]*vC.rgb*vC.rgb*4.*(.8+.4*fract(vR*7.3));vec3 n=normalize(vN),v=normalize(uCam-vW);float ao=vC.a;
 vec3 c=lit(alb,n,vW,ao*ao*.6+ao*.4,.45);
 float bk=pow(max(dot(-v,uSunD),0.),2.5)*.9+.22;c+=alb*alb*uSunC*bk*2.4*gobo(vW)*ao;
 c+=uEmit*alb+uCE*alb*step(10.5,float(vLy))*step(float(vLy),11.5);o=vec4(tone(fog(c,vW)),a);}`;
// ---- water ----
export const WATER_V=COMMON+`
in vec3 position;in vec4 aW;/*s,u,halfwidth,edge*/uniform mat4 uRM;out vec3 vW;out vec4 vA;out vec4 vR;
void main(){vW=position;vA=aW;vR=uRM*vec4(position,1.);gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`;
export const WATER_F=COMMON+`
in vec3 vW;in vec4 vA;in vec4 vR;out vec4 o;
uniform sampler2D uRef,uWN;uniform vec3 uDeep,uShal,uFoamC;uniform vec4 uWP;/*reflect, ripple, speed, foam*/uniform float uReflOn,uRefY;uniform vec4 uPl;/*player xyz, shadow*/uniform vec3 uLip;
void main(){vec3 d=uCam-vW;float dist=length(d);vec3 v=d/dist;vec2 fl=vec2(vA.y,vA.x);float t=uTime*uWP.z;
 vec2 a=texture(uWN,fl*vec2(.085,.050)+vec2(.01,.055)*t).xy*2.-1.,b=texture(uWN,fl*vec2(.21,.12)+vec2(-.02,.10)*t).xy*2.-1.,c2=texture(uWN,fl*vec2(.031,.017)+vec2(.004,.02)*t).xy*2.-1.;
 float near=1./(1.+dist*.02);vec2 rp=(a*.38+b*.30*near+c2*.45)*uWP.y;vec3 n=normalize(vec3(rp.x*.22,1.,rp.y*.22));
 float g=gobo(vW);float e=vA.z-abs(vA.y);/*metres to bank*/float ed=e+(nz(fl*.055).r-.5)*1.6;
 vec3 body=mix(uShal,uDeep,smoothstep(.0,5.5,ed));vec3 under=body*(mix(uGndC,uSkyC,.75)*.55+uSunC*uSunD.y*.62*g);
 under*=.86+.35*nz(fl*.018+vec2(0.,t*.006)).g;
 float cs=max(dot(n,v),0.);float fr=mix(.05,1.,pow(1.-cs,4.))*uWP.x;
 vec2 uv=vR.xy/vR.w;vec2 off=rp*vec2(.012,.045)*clamp(dist*.05,.22,1.2);vec3 r;
 vec3 R=reflect(-v,n);R.y=abs(R.y);vec3 sk=mix(fogc(R),uSkyC*.9,smoothstep(.1,.8,R.y));
 if(uReflOn>.5&&abs(vW.y-uRefY)<.6){vec3 q=vec3(0.);float sp=mix(.010,.045,smoothstep(4.,60.,dist));for(int i=0;i<5;i++){float k=float(i)-1.6;q+=texture(uRef,clamp(abs(uv+off*(1.+k*.22)+vec2(k*.0012,k*sp*.5)),.002,.998)).rgb;}q*=.2;r=q*q*1.12;}else r=sk*sk*.0+tone(sk)*tone(sk);
 vec3 c=mix(under,r,clamp(fr,0.,.94));
 // sun glitter
 vec3 h=normalize(v+uSunD);float sp=pow(max(dot(normalize(vec3(rp.x*.5,1.,rp.y*.5)),h),0.),220.);c+=uSunC*sp*.35*g*smoothstep(8.,34.,dist);
 // current streaks and flecks
 float st=nz(vec2(fl.x*.16,fl.y*.022+t*.05)).r;float fk=smoothstep(.66,.70,nz(fl*vec2(.61,.19)+vec2(0.,t*.05)).g*.55+nz(vec2(fl.x*.37-fl.y*.09,fl.y*.113+fl.x*.05+t*.03)).b*.55)*smoothstep(.50,.64,nz(fl*.017).b);
 c+=uFoamC*(smoothstep(.62,.8,st)*.03+fk*.10*near*smoothstep(9.,26.,dist))*uWP.w;
 // bank foam: one crisp line that breathes, one loose line outside
 float wob=(nz(fl*vec2(.13,.13)+vec2(t*.012,t*.02)).r-.5)*1.1+sin(uTime*1.1+vA.x*.35)*.07;float l1=ed-.55-wob*.55;float ln=smoothstep(.15,.03,abs(l1))+smoothstep(.02,-.35,l1)*.32;
 float l2=ed-1.6-wob;ln+=smoothstep(.10,.0,abs(l2))*smoothstep(.45,.62,nz(fl*.19+t*.01).g)*.6;c=mix(c,uFoamC*(uSkyC*.8+uSunC*.7*g),clamp(ln,0.,1.)*vA.w);
 // waterfall lip and landing foam
 float lp=vA.x-uLip.x;
 // soft shadow of the surfer
 vec2 ps=vW.xz-uPl.xz;c*=1.-uPl.w*exp(-dot(ps,ps)*1.1);
 o=vec4(tone(fog(c,vW)),1.);}`;
// flat foam rings around rocks and posts
export const RING_V=COMMON+`
in vec3 position;in vec2 aR;in vec4 iA;in vec4 iB;out vec3 vW;out vec2 vR;out float vP;
void main(){vec3 p=position;float c=cos(iA.w),q=sin(iA.w);vec2 dir=normalize(p.xz+1e-4);p.xz=p.xz*iB.xz+dir*aR.y*1.25;p.y=.05;p=vec3(c*p.x+q*p.z,p.y,-q*p.x+c*p.z)+iA.xyz;vW=p;vR=aR;vP=iB.w;gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);}`;
export const RING_F=COMMON+`
in vec3 vW;in vec2 vR;in float vP;out vec4 o;uniform vec3 uFoamC;
void main(){float t=uTime;float w=(nz(vW.xz*.11+vP+vec2(t*.01,0.)).r-.5)*.75+sin(t*1.2+vR.x*3.+vP*20.)*.045;float l=vR.y-.34-w*.5;
 float a=smoothstep(.115,.02,abs(l))+smoothstep(0.,-.3,l)*.30*step(l,0.);float l2=vR.y-.74-w;a+=smoothstep(.07,.0,abs(l2))*smoothstep(.45,.6,nz(vW.xz*.17).g)*.55;
 if(a<.02)discard;vec3 c=uFoamC*(uSkyC*.8+uSunC*.7*gobo(vW));o=vec4(tone(fog(c,vW)),clamp(a,0.,1.)*smoothstep(1.,.85,vR.y));}`;
// waterfall sheet: aF = across(0..1), along(0 lip..1 base), width m, drop m
export const FALL_V=COMMON+`
in vec3 position;in vec4 aF;out vec3 vW;out vec4 vF;void main(){vW=position;vF=aF;gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`;
export const FALL_F=COMMON+`
in vec3 vW;in vec4 vF;out vec4 o;uniform vec3 uDeep,uShal,uFoamC;uniform float uUp;
void main(){float x=vF.x*vF.z,y=vF.y*vF.w,t=uTime;float acc=y*(.35+.4*vF.y);
 float a=nz(vec2(x*.10,acc*.045-t*.42)).r,b=nz(vec2(x*.27+.3,acc*.07-t*.68)).g,c2=nz(vec2(x*.045+.7,acc*.02-t*.22)).b;float f=a*.45+b*.35+c2*.35;
 float w=smoothstep(.50-.26*vF.y,.74-.16*vF.y,f+.03);float st=nz(vec2(x*.55,acc*.03-t*.55)).g;
 vec3 wat=mix(uDeep*1.2,uShal,.45+.5*st);float g=mix(.75,1.,gobo(vW));vec3 L=(uSkyC*.62+uSunC*.34*g);vec3 c=mix(wat*L*1.5,uFoamC*L*(.72+.40*st),clamp(w*.85+.12,0.,1.));
 c+=uFoamC*L*pow(vF.y,4.)*.25;c+=uFoamC*L*smoothstep(.06,.0,vF.y)*.4;
 #ifdef EDGE
 float al=smoothstep(1.,.35,vF.y+(a-.5)*.5);
 #else
 float e=min(vF.x,1.-vF.x)*vF.z;float al=smoothstep(0.,.5,e+(b-.5)*1.6);al*=smoothstep(1.,.86,vF.y+(a-.5)*.2);
 #endif
 
 if(al<.02)discard;o=vec4(tone(fog(c,vW)),al);}`;
// slanted light shafts
export const RAY_V=COMMON+`
in vec3 position;in vec3 aR;out vec3 vW,vR;void main(){vW=position;vR=aR;gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`;
export const RAY_F=COMMON+`
in vec3 vW,vR;out vec4 o;void main(){float d=length(vW-uCam);float a=smoothstep(0.,.35,vR.x)*smoothstep(1.,.65,vR.x)*smoothstep(0.,.3,vR.y)*smoothstep(1.,.55,vR.y);a*=.55+.45*sin(uTime*.5+vR.z*9.+vR.x*7.)*nz(vec2(vR.x*.4+vR.z,uTime*.01)).r;a*=smoothstep(8.,24.,d)*smoothstep(135.,60.,d);o=vec4(uSunC*.036*a,1.);}`;
// surfboard wake ribbon: aK = across(-1..1), age(0..1), length
export const WAKE_V=COMMON+`
in vec3 position;in vec3 aK;out vec3 vW,vK;void main(){vW=position;vK=aK;gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`;
export const WAKE_F=COMMON+`
in vec3 vW,vK;out vec4 o;uniform vec3 uFoamC,uWakeC;
void main(){float x=abs(vK.x),t=vK.y;float n=nz(vec2(vK.x*.35,vK.z*.05)).r,n2=nz(vec2(vK.x*.9+.4,vK.z*.13)).g;float ed=1.-(n-.5)*.34-t*.05;
 float core=smoothstep(.46,.38,x+(n2-.5)*.16);float a=smoothstep(ed,ed-.07,x);float rim=smoothstep(.13,.02,abs(x-ed+.07));
 vec3 L=uSkyC*.85+uSunC*.7*gobo(vW);vec3 c=mix(uFoamC*.42,uWakeC*.8,core);c=mix(c,uFoamC*.95,max(rim*.55*smoothstep(.35,.6,n),smoothstep(.60,.70,n2)*(.6-.3*core)));
 a*=mix(.50,.62,core)+rim*.18;a*=smoothstep(.0,.035,t);a*=smoothstep(1.,.45,t);if(a<.01)discard;o=vec4(tone(fog(c*L,vW)),clamp(a,0.,1.));}`;
// billboards: mist, spray, drops, leaves, fireflies ...
export const SPR_V=COMMON+`
in vec3 position;in vec4 iA;/*xyz,size*/in vec4 iB;/*rot,alpha,frame,aspect*/in vec4 iC;/*rgb,mode*/out vec2 vU;out float vA;out vec3 vW;out vec4 vC;
void main(){vec3 r=vec3(viewMatrix[0][0],viewMatrix[1][0],viewMatrix[2][0]),u=vec3(viewMatrix[0][1],viewMatrix[1][1],viewMatrix[2][1]);if(iC.w>.5&&iC.w<1.5){u=vec3(0.,1.,0.);r=normalize(cross(u,uCam-iA.xyz));}
 vec2 q=position.xy;float c=cos(iB.x),s=sin(iB.x);q=vec2(c*q.x-s*q.y,s*q.x+c*q.y);q.x*=iB.w;vec3 p=iA.xyz+(r*q.x+u*q.y)*iA.w;
 float d=length(iA.xyz-uCam);vA=iB.y*(iC.w>1.5?1.:smoothstep(2.,14.,d));vU=vec2((position.x+.5+iB.z)*.25,position.y+.5);vW=p;vC=iC;gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);}`;
export const SPR_F=COMMON+`
in vec2 vU;in float vA;in vec3 vW;in vec4 vC;out vec4 o;uniform sampler2D uSpr;
void main(){float t=texture(uSpr,vU).r;float a=t*vA;if(vC.w<.2)a*=smoothstep(-.2,2.6,vW.y-uFog.w+.9);a*=smoothstep(2.,6.,length(vW-uCam));if(a<.004)discard;vec3 c=vC.w>2.5?vC.rgb:vC.rgb*(uSkyC*.8+uSunC*.6*mix(1.,gobo(vW),.5));c=vC.w>2.5?c:fog(c,vW);o=vec4(tone(c),a);}`;
// sky dome and distant scenery ring
export const SKY_V=COMMON+`in vec3 position;out vec3 vD;void main(){vD=position;vec4 p=projectionMatrix*viewMatrix*vec4(position*300.+uCam,1.);gl_Position=p.xyww;}`;
export const SKY_F=COMMON+`in vec3 vD;out vec4 o;uniform sampler2D uSky;uniform vec4 uSkyP;/*repeat,offset,gain,top*/
void main(){vec3 d=normalize(vD);float az=atan(d.x,-d.z)/6.2831853;float el=asin(clamp(d.y,-1.,1.))/1.5708;float v=clamp(el/uSkyP.w,.004,.996);
 vec3 t=textureLod(uSky,vec2(az*uSkyP.x+uSkyP.y,v),0.).rgb;vec3 c=t*t*uSkyP.z;float s=max(dot(d,uSunD),0.);c+=uSunC*(pow(s,350.)*.6+pow(s,14.)*.06);float k=exp(-max(d.y,0.)*7.)*.9;c=mix(c,fogc(d),k);o=vec4(tone(c),1.);}`;
export const FAR_V=COMMON+`in vec3 position;in vec2 uv;uniform vec4 uFR;/*radius,y0,height,rot*/out vec2 vU;out vec3 vD;void main(){vec3 p=vec3(position.x*uFR.x,uFR.y+uv.y*uFR.z,position.z*uFR.x);vU=uv;vD=p;vec4 q=projectionMatrix*viewMatrix*vec4(p+vec3(uCam.x,0.,uCam.z),1.);q.z=q.w*.99999;gl_Position=q;}`;
export const FAR_F=COMMON+`in vec2 vU;in vec3 vD;out vec4 o;uniform sampler2D uFar;uniform vec3 uFT;uniform vec4 uFR2;/*repeat,offset,haze,blend*/
void main(){vec4 t=texture(uFar,vec2(vU.x*uFR2.x+uFR2.y,vU.y));if(t.a<.01)discard;vec3 c=t.rgb*t.rgb*uFT;vec3 d=normalize(vD);c=mix(c,fogc(d),clamp(uFR2.z+(1.-uFR2.z)*smoothstep(.55,.0,vU.y),0.,1.));o=vec4(tone(c),t.a);}`;
export const WIND_V=COMMON+`in vec3 position,color;out vec3 vC;void main(){vC=color;gl_Position=projectionMatrix*viewMatrix*vec4(position,1.);}`;
export const WIND_F=`precision highp float;in vec3 vC;out vec4 o;void main(){o=vec4(vC,1.);}`;
// post
export const FS_V=`precision highp float;in vec3 position;out vec2 vU;void main(){vU=position.xy*.5+.5;gl_Position=vec4(position.xy,0.,1.);}`;
export const DOWN_F=`precision highp float;in vec2 vU;out vec4 o;uniform sampler2D uT;uniform vec2 uPx;uniform float uTh;void main(){vec3 c=vec3(0.);for(int i=0;i<4;i++){vec2 q=vec2(i&1,i>>1)*2.-1.;vec3 t=texture(uT,vU+q*uPx).rgb;t*=t;float l=max(t.r,max(t.g,t.b));c+=uTh>0.?t*smoothstep(uTh,1.05,l):t;}o=vec4(sqrt(c*.25),1.);}`;
export const BLUR_F=`precision highp float;in vec2 vU;out vec4 o;uniform sampler2D uT;uniform vec2 uPx;void main(){vec3 c=texture(uT,vU).rgb*.227;c+=(texture(uT,vU+uPx*1.385).rgb+texture(uT,vU-uPx*1.385).rgb)*.316;c+=(texture(uT,vU+uPx*3.231).rgb+texture(uT,vU-uPx*3.231).rgb)*.0703;o=vec4(c,1.);}`;
export const FIN_F=`precision highp float;in vec2 vU;out vec4 o;uniform sampler2D uT,uB1,uB2;uniform vec4 uG;/*bloom,vignette,saturation,contrast*/uniform vec3 uLift,uGain;uniform float uSpeed,uTime,uUnder;
void main(){vec2 q=vU-.5;vec3 c=texture(uT,vU).rgb;if(uSpeed>.01){vec3 s=c;for(int i=1;i<5;i++)s+=texture(uT,.5+q*(1.-float(i)*.011*uSpeed*dot(q,q)*4.)).rgb;c=s*.2;}
 c+=(texture(uB1,vU).rgb*.6+texture(uB2,vU).rgb*.9)*uG.x;float l=dot(c,vec3(.3,.58,.12));c=mix(vec3(l),c,uG.z);c=(c-.5)*uG.w+.5;c=c*uGain+uLift*(1.-c);c*=1.-uG.y*smoothstep(.25,.95,length(q*vec2(.9,.75))*1.5);
 float g=fract(sin(dot(gl_FragCoord.xy,vec2(12.9898,78.233)))*43758.5453);o=vec4(c+(g-.5)*.012,1.);}`;
