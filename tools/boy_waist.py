"""Gives the boy's trousers a real waist: the fabric goes on upwards from the hips and ends in a waistband, high enough
to stay under every shirt. Reads the first pictures (with the flat band) from the folder given, writes public/img/r/bo-b*.webp."""
import sys,numpy as np
from PIL import Image,ImageDraw,ImageFilter
src=sys.argv[1];out='public/img/r/'
TOP=648;BAND=34;rng=np.random.default_rng(4)
KIND={1:'cord',3:'button',4:'cord',5:'jeans',6:'button',7:'cord',8:'button'}
for i,kind in KIND.items():
    a=np.array(Image.open(f'{src}/bo-b{i}.webp').convert('RGBA')).astype(np.float32);H,W=a.shape[:2]
    t=np.where((a[...,3]>128).any(1))[0][0];y0=t+48          # first row of real fabric
    st=a[y0:y0+(26 if i==1 else 10)].copy();n=len(st);up=y0-TOP;raw=a[y0].copy()
    if i==8:                                                  # the gap between the legs starts at once here: close it
        cc=W//2+4
        for y in range(n):
            L,Rr=st[y,cc-52:cc-46].mean(0),st[y,cc+46:cc+52].mean(0);k=np.linspace(0,1,92)[:,None];st[y,cc-46:cc+46]=(L*(1-k)+Rr*k)*np.where(abs(k-.5)<.02,np.array([[.8,.8,.8,1]]),1);st[y,cc-46:cc+46,3]=255
    idx=[(k%(2*n-2)) for k in range(1,up+1)];idx=[k if k<n else 2*n-2-k for k in idx]
    ext=st[idx][::-1].copy()                                  # mirrored upwards, so there is no seam
    r=np.where(st[0,:,3]>128)[0];x0,x1=r.min(),r.max();cx=(x0+x1)/2
    yy=np.linspace(0,1,up)[:,None]                            # 0 at the waist, 1 at the hips
    # the waist is a little narrower than the hips
    new=np.zeros_like(ext);half=(x1-x0)/2
    for y in range(up):
        s=1-.055*(1-y/up)**1.4;xs=np.arange(W);sx=(xs-cx)/s+cx;l=np.clip(np.floor(sx).astype(int),0,W-2);f=(sx-l)[:,None]
        new[y]=ext[y,l]*(1-f)+ext[y,l+1]*f
    u=(np.arange(W)-cx)/half
    fold=1+.03*np.sin(u*9+yy*3)*(1-abs(u[None]))+rng.normal(0,.008,(up,W))
    side=1-.16*np.clip(abs(u)-.72,0,1)/.28
    new[...,:3]*=(fold*(1-(1-side[None])*(1-yy)))[...,None]
    if i==8:                                                  # the shade between the legs comes on softly
        g=raw[cc-46:cc+46].copy();bad=g[:,3]<250;g[bad,:3]=g[~bad,:3].min(0);g[:,3]=255
        for y in range(up-34,up):
            f=((y-up+34)/34)**1.6;new[y,cc-46:cc+46]=new[y,cc-46:cc+46]*(1-f)+g*f
    # waistband
    b=new[:BAND].copy();m=b[...,:3][b[...,3]>200].mean(0);tone=.86 if m.mean()>110 else 1.16
    if kind!='button' or i==6:tone=tone if kind!='jeans' else .82
    v=np.linspace(0,1,BAND)[:,None,None];b[...,:3]=(b[...,:3]*.35+m*.65)*tone*(1.07-.2*abs(v-.42))*side[None,:,None]
    if kind=='cord':b[...,:3]*=(1+.075*np.sin(np.arange(W)*.62))[None,:,None]
    new[:BAND]=b;new[BAND:BAND+3,:,:3]*=.74;new[BAND+3:BAND+8,:,:3]*=.93
    a[y0-up:y0]=new;im=Image.fromarray(np.clip(a,0,255).astype(np.uint8))
    # details, drawn large and made small
    S=4;d=Image.new('RGBA',(W*S,120*S),(0,0,0,0));g=ImageDraw.Draw(d);c=cx*S;q=lambda y:y*S
    line=(214,158,78,255) if kind=='jeans' else tuple(int(v) for v in np.clip(m*(.7 if m.mean()>110 else 1.55),0,255))+(210,)
    wl=lambda k:c+k*half*S*.93
    for y in (5,BAND-5):
        x=wl(-.95)
        while x<wl(.95):g.line([x,q(y),x+9*S/2,q(y)],fill=line,width=5);x+=8*S
    if kind in('button','jeans'):
        for k in(-.62,.62):
            x=wl(k);g.rounded_rectangle([x-5*S,q(-2),x+5*S,q(BAND+4)],3*S,fill=tuple(int(v) for v in np.clip(m*tone*1.1,0,255))+(255,),outline=line,width=4)
        cb=(226,178,86) if kind=='jeans' else tuple(int(v) for v in np.clip(m*(.55 if m.mean()>110 else 1.9),0,255))
        R=7*S;y=q(BAND/2);g.ellipse([c-R,y-R,c+R,y+R],fill=cb+(255,),outline=tuple(int(v*.6) for v in cb)+(255,),width=5);g.ellipse([c-R*.55,y-R*.6,c-R*.05,y-R*.1],fill=(255,255,255,150))
        g.line([c+2*S,q(BAND+2),c+2*S,q(min(110,up+6))],fill=tuple(int(v*.62) for v in m)+(150,),width=6)
    else:
        w=(248,246,238,255);e=(170,170,168,255)
        for s2 in(-1,1):
            pts=[(c+s2*3*S,q(BAND/2)),(c+s2*8*S,q(BAND/2+10)),(c+s2*(9)*S,q(BAND+16))];g.line(pts,fill=e,width=5*S,joint='curve');g.line(pts,fill=w,width=int(3.2*S),joint='curve');x,y=pts[-1];g.ellipse([x-3.4*S,y-3*S,x+3.4*S,y+4*S],fill=w,outline=e,width=4)
        g.ellipse([c-5*S,q(BAND/2)-4*S,c+5*S,q(BAND/2)+4*S],fill=w,outline=e,width=4)
    d=d.resize((W,120),Image.LANCZOS);al=im.getchannel('A').crop((0,TOP,W,TOP+120));k=Image.new('RGBA',im.size,(0,0,0,0));k.paste(d,(0,TOP));ka=k.getchannel('A');from PIL import ImageChops
    k.putalpha(ImageChops.multiply(ka,Image.eval(im.getchannel('A'),lambda v:255 if v>100 else 0)));im=Image.alpha_composite(im,k)
    # round upper corners
    A=np.array(im);r=9
    xs=np.where(A[TOP+r+2,:,3]>128)[0];l,rr=xs.min(),xs.max()
    for y in range(r):
        dx=int(round(r-(r*r-(r-y)**2)**.5));A[TOP+y,:l+dx,3]=0;A[TOP+y,rr-dx+1:,3]=0
    im=Image.fromarray(A);im.save(f'{out}bo-b{i}.webp',quality=90,method=6)
