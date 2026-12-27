from sheet3 import *
K=1.8133*S
C={'7':207,'8':567,'9':929,'10':1286}
WA={'7':412,'8':412,'9':452,'10':411}
CUFF={'7':[(71,456),(98,469),(320,469),(352,455)],'8':[(431,452),(458,467),(682,467),(710,452)],'9':[(789,457),(817,469),(1042,470),(1071,458)],'10':[(1149,452),(1177,468),(1400,468),(1431,452)]}
HEM={'7':[(150,712),(170,715.5),(210,719),(255,716),(275,713)],'8':[(505,714),(520,717),(572,722),(625,718),(640,716)],'9':[(865,713),(880,717),(930,724),(990,718),(1005,714)],'10':[(1220,717),(1230,719),(1290,723.5),(1345,720.5),(1360,718)]}
def P(n,p):return (410+(p[0]-C[n])*K,105+(p[1]-68)*K)
def line(x,a,b):return a[1]+(x-a[0])*(b[1]-a[1])/(b[0]-a[0])
for n in C:
    z=np.load('/tmp/cut/g%s.npz'%n);c=z['c'].astype(float);a=z['a'];body=z['body']
    sk=skin(c)&(c[...,0]-c[...,2]>60)&body&(a>.5)
    w=P(n,(0,WA[n]))[1]
    wl=w+ (0 if n=='9' else 0)
    below=body&(Y>wl);S0=nd.binary_opening(below,iterations=1);l,k=nd.label(S0);mid=l[int(wl)+40,410];sk0=nd.binary_dilation(l==mid,iterations=2)&below
    q=[P(n,p) for p in CUFF[n]]
    arms=below&~sk0
    left=arms&(X<400)&(Y<line(X,q[0],q[1])+1);right=arms&(X>400)&(Y<line(X,q[2],q[3])+1)
    top=body&(Y<=wl)&(Y>374)
    if n=='10':
        cx,cy=P(n,(1293,262));top&=~(((X-cx)/(38*K))**2+((Y-cy)/(20.5*K))**2<1)&~(Y<cy-2)
    else:
        nk=big(sk&(Y<432)&(abs(X-410)<62),1);nk=nd.binary_dilation(nk,iterations=2);top&=~nk
        top&=~((Y<P(n,(0,263))[1])&(abs(X-410)>60))
    b=top|left|right;b=big(nd.binary_opening(b,iterations=1),3,900);b=nd.binary_fill_holes(b)&(a>.02)
    # skirt
    h=[P(n,p) for p in HEM[n]];hy=np.interp(X[0],[p[0] for p in h],[p[1] for p in h],left=1200,right=1200)
    ks=sk0&(Y<=hy[None,:]+.5);ks&=~(((X<h[0][0])|(X>h[-1][0]))&(Y>1040))
    ks=big(nd.binary_opening(ks,iterations=1),1);ks=nd.binary_dilation(ks,iterations=1)&sk0&(Y<=hy[None,:]+1)
    put(c,a,ks,'gr-k'+n,2);put(c,a,b,'gr-b'+n,2)
    if n!='9': # tucked blouse: the last part is drawn longer, it goes under the waistband or hangs over trousers
        im=np.array(Image.open(OUT+'gr-b%s.webp'%n).convert('RGBA')).astype(float);y1=int(wl)-3;t=im.copy()
        al=im[y1-2,:,3]>200;L0=410
        while al[L0-1]:L0-=1
        R0_=410
        while al[R0_+1]:R0_+=1
        D=96
        for y in range(y1-14,690):
            f=min(1,(y-(y1-14))/14.);gr=max(0,y-y1)*.16;src=np.interp(np.arange(800),[L0-gr,R0_+gr],[L0+1,R0_-1],left=-1,right=-1);ok=src>=0
            yy=y-D if y-D<y1 else y-2*D
            v=im[yy][np.clip(src,0,799).astype(int)];v[:,3]=255
            hemy=688-((np.arange(800)-410)/90.)**2*7;v[:,3]*=np.clip(hemy-y,0,1)
            if y<=y1:t[y]=np.where(ok[:,None],im[y]*(1-f)+v*f,im[y])
            else:
                keep=(np.arange(800)<L0-22)|(np.arange(800)>R0_+22);t[y]=np.where(ok[:,None],v,np.where(keep[:,None],im[y],0))
        Image.fromarray(np.clip(t,0,255).astype('uint8')).save(OUT+'gr-b%s.webp'%n,quality=90,method=6,alpha_quality=95)
    else: # skirt under a jumper: draw its hidden waist
        im=np.array(Image.open(OUT+'gr-k9.webp').convert('RGBA')).astype(float);y1=int(wl)+4;t=im.copy()
        row=im[y1+2:y1+8].mean(0);xs=np.where(row[:,3]>120)[0];l0,r0=xs[0],xs[-1]
        for y in range(600,y1+2):
            k=(y1+2-y)/(y1+2-600.);l1=l0+(330-l0)*k;r1=r0+(490-r0)*k
            s=np.interp(np.arange(800),[l1,r1],[l0+1,r0-1],left=-1,right=-1);ok=s>=0;v=row[np.clip(s,0,799).astype(int)]
            t[y]=np.where(ok[:,None],v,0);t[y,:,3]=np.where(ok,255,0)
        Image.fromarray(np.clip(t,0,255).astype('uint8')).save(OUT+'gr-k9.webp',quality=90,method=6,alpha_quality=95)
for n in C:
    im=Image.open(OUT+'gr-k%s.webp'%n).convert('RGBA');y0=640;z=(1095-y0)/(1031.-y0)
    lo=im.transform((800,1200),Image.AFFINE,(1,0,0,0,1/z,y0-y0/z),Image.BICUBIC);p=np.array(im);p[y0:]=np.array(lo)[y0:];Image.fromarray(p).save(OUT+'gr-k%s.webp'%n,quality=90,method=6,alpha_quality=95)
for n in C:
    for q in 'bk':
        im=Image.open(OUT+'gr-%s%s.webp'%(q,n)).convert('RGBA');o=Image.new('RGBA',(800,1200));dy=-9 if q=='b' else -9
        o.paste(im,(-9,dy));
        if q=='k':pass
        o.save(OUT+'gr-%s%s.webp'%(q,n),quality=90,method=6,alpha_quality=95)
# look: on the girl, in the app's order
R0=lambda f:Image.open(f).convert('RGBA')
W=Image.new('RGBA',(8*400,1200),(253,236,220,255))
def doll(l,tuck):
    o=Image.new('RGBA',(800,1200));seq=['s2','girl']+(l if tuck else l)
    for q in seq:
        f=OUT+'gr-%s.webp'%q
        import os
        o.alpha_composite(R0(f if os.path.exists(f) else R+'gr-%s.webp'%q))
    return o
L=[(['r0','b7','k7'],1),(['r0','b8','k8'],1),(['r0','k9','b9'],0),(['r0','b10','k10'],1),(['b8','k1','h6'],1),(['k7','b2','h2'],0),(['r0','k0','b10'],0),(['k9','b1','h4'],0)]
for i,(l,k) in enumerate(L):
    d=doll(l,k).resize((800,1200));W.alpha_composite(d.crop((200,60,600,1180)),(i*400,40)) if 0 else W.alpha_composite(d.resize((420,630)).crop((10,0,410,630)),(i*400,0))
W.crop((0,0,3200,640)).convert('RGB').resize((1920,384)).save('/tmp/s/dolls.jpg')
W2=Image.new('RGBA',(3200,1200),(253,236,220,255))
for i in range(4):W2.alpha_composite(doll(*L[i]),(i*800,0))
W2.convert('RGB').resize((1600,600)).save('/tmp/s/dolls4.jpg')
