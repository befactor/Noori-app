from sheet3 import *
K=1.8133*S
A=Image.open('/tmp/hf/A.png').convert('RGB');B=Image.open('/tmp/hf/B.png').convert('RGB');F=Image.open('/tmp/hf/F.png').convert('RGB')
q=1500/1100.
FIG={1:(A,206,500),2:(A,568,None),3:(A,930,494),4:(A,1294,494),5:(B,152*q,982*q-844),6:(B,417*q,992*q-844),7:(B,683*q,973*q-844),8:(B,948*q,1014*q-844)}
CX={i:v[1] for i,v in FIG.items()}
def register(im,cx,ref=None):
    c=fig(im,cx*1.8133,68*1.8133);
    if ref is None:return c,(0,0)
    best=None;r=ref[150:360:2,280:530:2].astype(int)
    for dx in range(-14,15):
        for dy in range(-8,9):
            t=c[150+dy:360+dy:2,280+dx:530+dx:2].astype(int);d=np.abs(t-r).mean()
            if best is None or d<best[0]:best=(d,dx,dy)
    d,dx,dy=best;print('reg',round(d,1),dx,dy);return np.roll(np.roll(c,-dy,0),-dx,1),(dx,dy)
ref=None;D={}
for i,(im,cx,hem) in FIG.items():
    rgb,(dx,dy)=register(im,cx,ref)
    if ref is None:ref=rgb
    if i==4:
        z=rgb.astype(float);d=np.sqrt(((z-np.median(z[:60].reshape(-1,3),0))**2).sum(2));a=np.clip((d-38)/50,0,1);a[nd.binary_erosion(d>88,iterations=1)]=1;c=np.where((a>.98)[...,None],z,near(z,nd.binary_erosion(a>.98,iterations=2)))
    else:c,a=key(rgb)
    fg=a>.02;body=big(nd.binary_erosion(fg,iterations=3),1);body=nd.binary_dilation(body,iterations=4)&fg
    if i==4:
        c3,a3,b3,_=D[3];yy=(Y>372)&(Y<700);a=np.where(yy,a3*b3,a);body=np.where(yy,b3,body);c=np.where(yy[...,None],z,c)
    D[i]=(c,a,body,None if hem is None else 105+(hem-68)*K-dy)
def ext(n,up,part):  # draw the hidden upper edge longer
    p=OUT+n+'.webp';t=np.array(Image.open(p).convert('RGBA')).astype(float);al=t[...,3]>200
    rows=np.where(al.sum(1)>20)[0];y0=rows[0]+(16 if part=='b' else 7);src=t[y0:y0+3].mean(0)
    if part=='b':src=src.copy();src[:,:3]=np.median(t[y0:y0+30][t[y0:y0+30,:,3]>200][:,:3],0)
    for y in range(y0-up,y0):t[y]=src*[.97,.97,.97,1]
    t[y0-up-20:y0-up]=0
    Image.fromarray(np.clip(t,0,255).astype('uint8')).save(p,quality=90,method=6,alpha_quality=95)
for i,(c,a,body,hem) in D.items():
    sk=skin(c)&(c[...,0]-c[...,2]>60)&(a>.5)&body
    face=nd.binary_dilation(big(sk&(Y<440)&(abs(X-403)<150),1),iterations=2)
    if i in (1,2,6,7): # heads: bare, prayer cap, woollen hat, goggles
        coll=105+(262-68)*K
        hd=body&(Y<coll+40)&(face|(Y<coll-26));hd&=~((Y>coll-26)&~face);hd|=body&(abs(X-403)<50)&(Y>330)&(Y<(402 if i!=6 else 385));hd=nd.binary_fill_holes(hd)&body
        put(c,a,big(hd,1),'bo-h%d'%i,1)
    clothes=body&(Y>340)&~face&~((c.max(2)<105)&(Y<395)&(abs(X-403)>70))
    if i==2:
        below=clothes&(Y>105+(700-68)*K)
        hz=105+(746-68)*K;top=big(nd.binary_opening(clothes&(Y<hz),iterations=1),3,500);put(c,a,top&(Y>345),'bo-t2',1)
        put(c,a,big(body&(Y>=hz),2,200),'bo-s2',1);continue
    be=body&(Y>hem);l,_=nd.label(nd.binary_opening(be,iterations=1));mid=np.bincount(l[int(hem)+25,340:470])[1:].argmax()+1
    cen=nd.binary_dilation(l==mid,iterations=2)&be
    top=clothes&~cen;top=big(top,3,600);put(c,a,top,'bo-t%d'%i,1)
    ank=105+((731 if i in(1,) else 742 if i in (4,) else 748)-68)*K
    if i==1:ank=105+(747-68)*K
    if i==5:ank=105+((1168*q-844)-68)*K
    if i==6:ank=105+((1138*q-844)-68)*K
    if i==7:ank=105+((1170*q-844)-68)*K
    if i==8:ank=105+((1168*q-844)-68)*K
    put(c,a,cen&(Y<=ank),'bo-b%d'%i,1);put(c,a,big(cen&(Y>ank),2,150),'bo-s%d'%i,1)
    ext('bo-b%d'%i,44,'b')
    if i!=7:ext('bo-s%d'%i,16,'s')
# faces: soft oval patches that lie over any of the heads
E=np.clip(1.22-np.sqrt(((X-403)/98.)**2+((Y-285)/92.)**2),0,1);E=np.clip(E*4,0,1)
for n,cx in (('open',152*q),('chew',417*q),('teeth',683*q),('sleep',948*q)):
    rgb,_=register(F,cx,ref);c,a=key(rgb)
    im=np.dstack([np.clip(c,0,255),255*np.clip(E,0,1)*(a>.9)]).astype('uint8');Image.fromarray(im).save(OUT+'bo-f-%s.webp'%n,quality=90,method=6,alpha_quality=95)
