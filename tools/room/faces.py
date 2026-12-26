# the other looks of the girl: only the face changes; no green at the jaw, no strip of the old chin in the hair layer
from fn import *
import os,shutil
OUT='/tmp/g/out/';O='/tmp/g/old/'
if not os.path.exists(O+'gr-r0-first.webp'):shutil.copy(OUT+'gr-r0.webp',O+'gr-r0-first.webp')
def wr(o,n):Image.fromarray(np.clip(o,0,255).astype('uint8')).save(OUT+'gr-%s.webp'%n,quality=92,method=6,alpha_quality=95)
r=rgba(O+'gr-r0-first.webp');sk=skin(r[...,:3])&(Y>334)&(abs(X-403)<100);sk=nd.binary_dilation(sk,iterations=2)&(Y>332)&(abs(X-403)<104)&~((r[...,:3].max(2)<105));r[...,3]=np.where(sk,0,r[...,3]);wr(r,'r0')
g=rgba(OUT+'gr-girl.webp');E=np.clip((1.25-np.sqrt(((X-403)/92.)**2+((Y-278)/100.)**2))*4,0,1)
for n in ('open','chew','sleep','teeth'):
    c,a=key(load('f-'+n));ok=(a>.97)&~nd.binary_dilation(a<.5,iterations=2);cf=np.where(ok[...,None],c,near(c,ok))
    F=E
    if n!='open': # the closed mouth keeps the girl's own jaw, so a hijab still closes around it
        ins=nd.binary_erosion(g[...,3]>200,iterations=9);E=np.minimum(F,np.clip((352-Y)/16.,0,1))*np.where(Y>300,nd.gaussian_filter(nd.binary_erosion(ins|(Y<300),iterations=2).astype(float),3),1)
    o=g.copy();o[...,:3]=g[...,:3]*(1-E[...,None])+cf*E[...,None]
    if n!='open':
        o[...,3]=g[...,3];wr(o,'girl-'+n);E=F;continue
    jaw=(Y>318)&(E>.5);o[...,3]=np.where(jaw,np.minimum(g[...,3],nd.gaussian_filter(a,.5)*255),g[...,3])
    # where the new chin is lower than the old one
    low=jaw&(a>.5)&(g[...,3]<250);o[...,3]=np.where(low,np.maximum(o[...,3],a*255),o[...,3]);wr(o,'girl-'+n)
