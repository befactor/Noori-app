from cut import *
import sys
SRC='/home/claude/noori-app/public/img/r/'
OLD='/tmp/g/old/'
import os,shutil
os.makedirs(OLD,exist_ok=True)
for n in ('girl','girl-joy'):
    if not os.path.exists(OLD+'gr-%s.webp'%n): shutil.copy(SRC+'gr-%s.webp'%n,OLD)
def rgba(p):return np.array(Image.open(p).convert('RGBA')).astype(float)
def big(m,k=1,mn=0):
    l,n=nd.label(m);
    if not n:return m&False
    s=nd.sum(m,l,range(1,n+1));o=np.argsort(-s)[:k];r=np.zeros_like(m)
    for i in o:
        if s[i]>mn:r|=l==i+1
    return r
def skin2(c):return skin(c)&(c[...,2]>84)&(c[...,0]-c[...,1]<92)
def near(src,ok):
    i=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True);return src[i[0],i[1]]
hem=708.9-.000816*(X-400)**2
base=np.array(Image.open(REF+'base.png').convert('RGB')).astype(float)
def bases():
    g=rgba(OLD+'gr-girl.webp');c=g[...,:3];a=g[...,3]/255
    sk=skin(c)&(a>.5)
    neck=big(sk&(Y>330)&(Y<405)&(abs(X-403)<55),1);hl=big(sk&(Y>630)&(X<270),1);hr=big(sk&(Y>630)&(X>530),1)
    hands=nd.binary_dilation(hl|hr,iterations=1)&(a>.05)
    top=(a>.02)&(Y>374)&(Y<=hem)&~hands&~neck&~((Y<405)&(abs(X-403)<52)&sk)
    top=big(top,1)
    global TOPM;TOPM=nd.binary_erosion(top,iterations=1)
    ga=a*top; b0c=near(c,top&(a>.9))
    b0c=np.where((top&(a>.9))[...,None],c,b0c)
    save(b0c,ga,'b0')
    # slippers and ankles, a little taller so the trouser hem covers their top
    pant=(c[...,2]>c[...,0]-14)&(c[...,2]>c[...,1]+18)|((c[...,0]>225)&(c[...,1]>195)&(c[...,2]<190))
    legs=(a>.02)&(Y>hem)&(Y<1064)&~(sk&(Y>1054))
    legs=big(nd.binary_opening(legs,iterations=1)|(legs&(Y<1050)),1)
    foot=(a>.02)&(Y>1052)&~legs
    fc=np.where((foot&(a>.9))[...,None],c,near(c,foot&(a>.9)));fa=a*foot
    ext=(Y>=1048)&(Y<1066)
    row=1067;m=fa[row]>.5
    for y in range(1046,1067):
        w=(fa[y]<.95)&m;fc[y][w]=c[row][w];fa[y][w]=fa[row][w]
    save(fc,fa,'s0')
    for n in ('girl','girl-joy'):
        g=rgba(OLD+'gr-%s.webp'%n);c=g[...,:3].copy();a=g[...,3]/255
        head=(Y<=374)|neck|((Y<405)&(abs(X-403)<52)&sk)
        A=a*(head|hands);C=c.copy();PA=a*legs;PC=c.copy()
        # trousers go on up under the top
        for y in range(600,712):
            pass
        star=((c[...,0]>225)&(c[...,1]>190)&(c[...,2]<195)&(a>.9))[:,300:500].any(1)
        ax=min((q for q in range(716,790) if not star[q-9:q+10].any()),default=721)
        for y in range(606,ax):
            sy=2*ax-y;PC[y,295:505]=c[sy,295:505];PA[y,295:505]=a[sy,295:505]
        # neck goes on down under the collar
        ns=(A>.9)&head&sk&(Y>375);nc=near(c,ns);z=TOPM&(((X-403)/50.)**2+((Y-380)/44.)**2<1)
        w=z&(Y>374)&(A<.95);C[w]=nc[w];A[w]=1
        # wrists go on up under the cuffs
        for h,dx in ((hl,.40),(hr,-.40)):
            ys=np.where(h.any(1))[0];y0=ys.min();core=nd.binary_erosion(h,iterations=1)
            st=core&(Y<y0+22)
            yy,xx=np.where(st)
            for t in range(1,30):
                ny=yy-t;nx=np.round(xx+dx*t).astype(int);ok=A[ny,nx]<.95
                C[ny[ok],nx[ok]]=c[yy[ok],xx[ok]];A[ny[ok],nx[ok]]=1
        sil=SIL&(Y<345)
        if n=='girl':
            r=A*((Y<372)&(Y>0)&~nd.binary_erosion(sil,iterations=3)&~((Y>345)&(abs(X-403)<62)))
            save(C,r,'r0');save(PC,PA,'k0')
        A=A*np.where(Y<345,sil,1)
        save(C,A,n)
def shoes():
    for n in ('s1','s2','s3','s4'):
        rgb=load(n);c,a=key(rgb)
        lil=((c[...,2]>c[...,1]+20)&(c[...,2]>c[...,0]-12)&(Y<1066))
        leg=(Y<1066)&(lil|(np.abs(c-base).max(2)<30))
        m=(Y>=1056)&~nd.binary_dilation(leg,iterations=1)
        a=a*m;c=np.where((a>.9)[...,None],c,near(c,a>.9))
        row=1069;w0=a[row]>.5
        for y in range(1046,1070):
            w=(a[y]<.95)&w0;c[y][w]=c[row][w];a[y][w]=a[row][w]
        save(c,a,n)
def hij():
    rgb=load('h');c,a=key(rgb)
    blue=(c[...,2]>c[...,0]+28)&(c[...,2]>c[...,1]+8)&(a>.02)&(Y<540)
    blue=big(nd.binary_closing(blue,iterations=2),1)
    # face hole
    hole=nd.binary_fill_holes(blue)&~blue;face=big(hole,1);m=nd.binary_fill_holes(blue)&~face
    al=a*np.clip(nd.gaussian_filter(m.astype(float),.7)*1.15-.05,0,1)
    out=~nd.binary_dilation(a<.5,iterations=2)
    core=nd.binary_erosion(m,iterations=2)&(a>.95)
    def fix(c):return np.where(core[...,None],c,near(c,core))
    np.save('/tmp/g/hm.npy',al)
    L=(c@np.array([.25,.45,.3]))
    L=L/np.percentile(L[core],60)
    def tint(rgb,g,lift):
        t=np.array(rgb,float);s=np.clip(L,0,1.7)**g
        o=t*s[...,None];hi=np.clip(s-1,0,1)[...,None];return np.clip(o+(255-t)*hi*lift,0,255)
    save(fix(tint((236,234,240),.38,.6)),al,'h1')
    save(fix(tint((38,190,206),.72,.5)),al,'h3')
    save(fix(tint((183,150,232),.55,.5)),al,'h4')
    save(fix(tint((36,56,140),.85,.35)),al,'h6')
    for n in ('h2','h5'):
        d,_=key(load(n));save(fix(d),al,n)
G0=rgba(OLD+'gr-girl.webp');sk0=skin(G0[...,:3])&(G0[...,3]>100)
HND=nd.binary_dilation(big(sk0&(Y>630)&(Y<760),2),iterations=3)
NCK=nd.binary_dilation(big(sk0&(Y>330)&(Y<405)&(abs(X-403)<55),1),iterations=2)
def cloth(n,kind):
    ref=base if kind!='b' else np.array(Image.open(REF+'basek.png').convert('RGB')).astype(float)
    c,a=key(load(n));sk=skin2(c);same=np.abs(c-ref).max(2)<34
    m=a>.02
    if kind=='w':
        f=big(nd.binary_opening(same&(Y<390)&m,iterations=1),1);face=nd.binary_fill_holes(nd.binary_closing(f|(sk&(Y<390)&(((X-403)/110.)**2+((Y-270)/112.)**2<1)),iterations=4))
        fh=nd.binary_opening(face&(Y<203)&sk&(np.abs(c-ref).max(2)>14),iterations=1);fh=nd.binary_dilation(fh,iterations=2)&face&(Y<203)
        m&=~face;m|=fh
    else:
        m&=(Y>355);nk=big((sk|same)&(NCK|(Y<374))&m,1);m&=~nk;m&=~((Y<374)&same)
        m&=~nd.binary_fill_holes(nk)
    ha=(sk|same)&HND&m;ha=nd.binary_opening(ha,iterations=1);m&=~nd.binary_dilation(ha,iterations=1)
    if kind=='b':
        navy=(c[...,2]>c[...,0]+18)&(c[...,0]<=c[...,1]+14)&(c[...,1]<92)&(Y>640)&(X>255)&(X<550)
        navy|=same&(Y>640)&(X>255)&(X<550)
        low=big(navy,1);m&=~nd.binary_fill_holes(low);m&=(Y<745)
    else:
        an=(Y>1054)&(sk|same)&(X>325)&(X<478);m&=~an;m&=(Y<1077)
        if n not in('d4','d6','p1'):m&=~((Y>1053)&(c[...,0]>c[...,1]+25)&(c[...,1]>c[...,2]+15)&(X>325)&(X<478))
    m=big(m,1);m=nd.binary_opening(m,iterations=1);m=big(m,1)
    # fill pinholes left by highlights
    h=nd.binary_fill_holes(m)&~m;l,k=nd.label(h)
    for q in range(1,k+1):
        w=l==q
        if w.sum()<260 and (a[w]>.9).all():m|=w
    al=a*np.clip(nd.gaussian_filter(m.astype(float),.7)*1.15-.05,0,1)
    core=nd.binary_erosion(m,iterations=2)&(a>.97)
    c=np.where((nd.binary_erosion(m,iterations=1)&(a>.97))[...,None],c,near(c,core))
    save(c,al,n)
hij();cloth('w1','w')
if os.path.exists('/tmp/g/hf/p1.png'):cloth('p1','w')
def silh(n):return nd.binary_fill_holes(rgba('/tmp/g/out/gr-%s.webp'%n if os.path.exists('/tmp/g/out/gr-%s.webp'%n) else SRC+'gr-%s.webp'%n)[...,3]>250)
for q in ():pass
SIL=nd.binary_erosion(silh('h1')&silh('w1')&silh('p1'),iterations=2)
bases();shoes()
for n in ('d1','d2','d3','d4','d5','d6','u1'):cloth(n,'d')
for n in ('b1','b2','b3','b4'):cloth(n,'b')

# the bob: dark hair behind the cheeks instead of a hole
r=rgba(SRC.replace('/home/claude/noori-app/public/img/r/',OLD)+'gr-r4.webp') if os.path.exists(OLD+'gr-r4.webp') else rgba(SRC+'gr-r4.webp')
if not os.path.exists(OLD+'gr-r4.webp'):shutil.copy(SRC+'gr-r4.webp',OLD)
hd=(rgba('/tmp/g/out/gr-girl.webp')[...,3]/255);h0=rgba('/tmp/g/out/gr-r0.webp')[...,3]/255;ra=r[...,3]/255
u=np.maximum(ra,np.maximum(hd,h0));hole=(u<.98)&(Y>215)&(Y<388)
for y in range(215,388):
    xs=np.where(ra[y]>.9)[0];hole[y]&=(X[0]>xs.min()+26)&(X[0]<xs.max()-26)
hole=nd.binary_dilation(hole,iterations=2)&(ra<.98)&(hd<.6)&(Y>215)&(Y<381)&(X>262)&(X<548)
dk=np.zeros((1200,800,3))+np.array([44,26,18]);al=np.where(hole,1,ra);c=np.where((ra>.02)[...,None]&~hole[...,None],r[...,:3],dk)
c=np.where((hole&(ra>.02))[...,None],r[...,:3]*ra[...,None]+dk*(1-ra[...,None]),c)
save(c,al,'r4')

for n in ('k1','k2','k3','k4'):
    if not os.path.exists(OLD+'gr-%s.webp'%n):shutil.copy(SRC+'gr-%s.webp'%n,OLD)
    g=rgba(OLD+'gr-%s.webp'%n);a=g[...,3]/255;w=[]
    for y in range(600,800):
        xs=np.where(a[y]>.5)[0]
        if len(xs):w.append((y,xs.min(),xs.max()))
    print(n,w[0],w[len(w)//4],w[len(w)//2],w[-1])
    # the waist sits inside the blouse, never wider than her hips
    lim=np.where(Y<830,np.interp(Y,[600,640,670,700,740,790,830],[92,99,110,123,142,166,190]),999);a=a*np.clip(lim-abs(X-400)+1,0,1)
    save(g[...,:3],a,n)
