# the second set: faces, more clothes, and the small things of the daily activities
from fn import *
import colorsys
OUT='/tmp/g/out/'
def sm(m,k=.7):return np.clip(nd.gaussian_filter(m.astype(float),k)*1.15-.05,0,1)
def put(c,a,m,n,er=1):
    core=nd.binary_erosion(m,iterations=er)&(a>.95)
    if not core.any():core=m&(a>.9)
    save(np.where(core[...,None],c,near(c,core)),a*sm(m),n)
# faces: the girl with another look, only the face changes
g=rgba(OUT+'gr-girl.webp');E=np.clip(1.25-np.sqrt(((X-403)/92.)**2+((Y-278)/100.)**2)*1.0,0,1);E=np.clip(E*4,0,1)
for n in ('open','chew','sleep','teeth'):
    f=load('f-'+n).astype(float);o=g.copy();o[...,:3]=g[...,:3]*(1-E[...,None])+f*E[...,None]
    Image.fromarray(np.clip(o,0,255).astype('uint8')).save(OUT+'gr-girl-%s.webp'%n,quality=90,method=6,alpha_quality=95)
for n in ('d7','d8','d9','d10','y1','y2','y3','u2'):cloth(n,'d')
for n in ('b5','b6'):cloth(n,'b')
teal=load('b3').astype(float);hj=load('h').astype(float);gk=np.array(Image.open(REF+'basek.png').convert('RGB')).astype(float)
def diff(n,ref,t):
    c,a=key(load(n));return c,a,(np.abs(load(n).astype(float)-ref).max(2)>t)&(a>.02)
def coat(n):
    c,a,d=diff(n,teal,30);navy=(c[...,2]>c[...,0]+24)&(c[...,1]<95)&(Y>640)
    m=(a>.02)&(Y>330)&(Y<860)&~navy&~((Y>640)&(c[...,0]<c[...,2]+6))
    sk=skin2(c);m&=~nd.binary_dilation((sk&HND),iterations=1)
    face=(Y<350)|(sk&(Y<405)&(abs(X-403)<62));m&=~face
    if n=='o3':
        tq=(c[...,2]>c[...,0]+50)&(c[...,1]>c[...,0]+40);m&=~nd.binary_dilation(big(tq,2),iterations=1)
    else:m=nd.binary_fill_holes(m)
    hair=(c.max(2)<95)&(Y<390);m&=~hair
    m=big(nd.binary_opening(m,iterations=2),1);put(c,a,m,n,2)
for n in ('o1','o2','o3'):coat(n)
def add(n,ref,reg,t=26,close=2,k=1,er=2,mn=0,fill=True,no=False):
    c,a,d=diff(n,ref,t)
    if no:bl=((c[...,2]>c[...,0]+12)&(c[...,2]>c[...,1]+6))|((n=='f1')&(c[...,2]>c[...,1]+18)&(c[...,2]>c[...,0]-35)&(c[...,2]>90));d=d&~nd.binary_dilation(bl,iterations=1)
    m=nd.binary_closing(d&reg,iterations=close);m=big(nd.binary_opening(m,iterations=1),k,mn)
    if fill:m=nd.binary_fill_holes(m)
    m&=(a>.02)
    if no:m&=~nd.binary_dilation(big(bl&m,99,12),iterations=1);m=big(m,k,mn)
    put(c,a,m,n,er);return c,a,m
add('f1',hj,(Y>320)&(Y<640),no=1)
add('t1',hj,Y<330,no=1);add('t2',hj,Y<330,no=1);add('t3',hj,(Y<280),k=3,mn=200,fill=False,no=1)
add('l1',base,(Y>190)&(Y<330),t=22,close=1,fill=False,er=1);add('l2',base,(Y>180)&(Y<330))
c,a,m=add('g3',gk,(X>540)&(Y>600)&(Y<1150),t=24,close=3)
for n in ('s5','s6'):
    c,a=key(load(n));lil=(c[...,2]>c[...,1]+20)&(c[...,2]>c[...,0]-12)
    star=(np.abs(c-base).max(2)<26)
    m=(a>.02)&(Y>985)&~nd.binary_dilation(big(lil&(Y<1040),2),iterations=1);m&=~(star&(Y<1060))
    m=big(nd.binary_opening(m,iterations=1),2,400);m&=~((c[...,1]>c[...,0]+3)&(Y<1070));m=big(nd.binary_opening(m,iterations=2),2,400);m=nd.binary_fill_holes(m);put(c,a,m,n,2)
# the long hair with the butterfly
c,a=key(load('r6'));d=np.abs(load('r6').astype(float)-base).max(2)
r0=rgba(OUT+'gr-r0.webp')[...,3]>40
dark=(c.max(2)<150)&(c[...,0]>c[...,2]+4)&(c[...,0]-c[...,2]<95)&(c[...,1]<c[...,0])
fc=((X-403)/88.)**2+((Y-290)/100.)**2<1
m=(a>.02)&(Y<540)&((dark&~fc)|(r0&(Y<230))|((d>40)&(Y>170)&(Y<240)&(X<330)))
bf=big((c[...,0]>185)&(c[...,1]>140)&(c[...,2]<130)&(c[...,1]-c[...,2]>60)&(Y>160)&(Y<250)&(X<330),1);bf=nd.binary_dilation(nd.binary_fill_holes(nd.binary_closing(bf,iterations=3)),iterations=2)&(a>.02);m|=bf
m=nd.binary_closing(m,iterations=2);m=big(nd.binary_opening(m,iterations=1),2,900);m=nd.binary_fill_holes(m)&~(fc&skin(c));m&=~(skin(c)&(Y>150)&(Y<360)&(np.abs(X-403)<140));m|=bf;put(c,a,m,'r6',2)
# recolours of drawn pieces
def hsv(p,q,f):
    im=rgba(p);x=im[...,:3]/255;mx=x.max(2);mn=x.min(2);d=mx-mn+1e-6;h=np.where(mx==x[...,0],((x[...,1]-x[...,2])/d)%6,np.where(mx==x[...,1],(x[...,2]-x[...,0])/d+2,(x[...,0]-x[...,1])/d+4))/6;s=d/(mx+1e-6)
    h,s,v=f(h,s,mx);i=np.floor(h*6).astype(int)%6;F=h*6-np.floor(h*6);p_=v*(1-s);q_=v*(1-F*s);t_=v*(1-(1-F)*s)
    o=np.choose(i[...,None],[np.dstack(z) for z in ((v,t_,p_),(q_,v,p_),(p_,v,t_),(p_,q_,v),(t_,p_,v),(v,p_,q_))])
    im[...,:3]=np.clip(o,0,1)*255;Image.fromarray(im.astype('uint8')).save(OUT+'gr-%s.webp'%q,quality=90,method=6,alpha_quality=95)
rgb=load('h');c,a=key(rgb);al=np.load('/tmp/g/hm.npy');core=nd.binary_erosion(al>.9,iterations=2)&(a>.95);L=(c@np.array([.25,.45,.3]));L=L/np.percentile(L[core],60)
def tint(rgb,g,lift):
    t=np.array(rgb,float);s=np.clip(L,0,1.7)**g;o=t*s[...,None];hi=np.clip(s-1,0,1)[...,None];return np.clip(o+(255-t)*hi*lift,0,255)
for n,q in (('h7',((236,128,140),.6,.5)),('h8',((122,160,112),.65,.45)),('h9',((142,38,66),.85,.35))):
    k=tint(*q);save(np.where(core[...,None],k,near(k,core)),al,n)
GREEN['h8']=60
k=tint((122,160,112),.65,.45);save(np.where(core[...,None],k,near(k,core)),al,'h8')
hsv(OUT+'gr-k1.webp','k5',lambda h,s,v:(np.full_like(h,.955),np.clip(s*.95,0,1),np.clip(v*1.25,0,1)))
hsv(OUT+'gr-k3.webp' if 0 else OUT+'gr-k2.webp','k6',lambda h,s,v:(np.full_like(h,.44),np.clip(s*.8,0,1),np.clip(v*.86,0,1)))
hsv(OUT+'gr-p1.webp','p2',lambda h,s,v:(np.full_like(h,.795),np.clip(np.maximum(s,.12)*.9+.27,0,1),np.clip(v*.8,0,1)))
# the star pyjamas as one piece
a=Image.open(OUT+'gr-k0.webp').convert('RGBA');a.alpha_composite(Image.open(OUT+'gr-b0.webp').convert('RGBA'));a.save(OUT+'gr-y4.webp',quality=90,method=6,alpha_quality=95)
