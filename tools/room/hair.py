# dark hair behind the cheeks instead of a hole, as for the bob
from fn import *
import os,shutil
S='/home/claude/noori-app/public/img/r/';O='/tmp/g/old/'
hd=(rgba('/tmp/g/out/gr-girl.webp')[...,3]/255);h0=rgba('/tmp/g/out/gr-r0.webp')[...,3]/255
for n in ('r5','r6'):
    if n=='r5' and not os.path.exists(O+'gr-r5.webp'):shutil.copy(S+'gr-r5.webp',O)
    if n=='r6' and not os.path.exists(O+'gr-r6.webp'):shutil.copy('/tmp/g/out/gr-r6.webp',O)
    r=rgba(O+'gr-%s.webp'%n);ra=r[...,3]/255
    if n=='r6':
        q=r[...,:3];pu=(q[...,2]>q[...,1]+6)&(Y>330);co=nd.binary_erosion(ra>.95,iterations=5)&~pu;ed=~nd.binary_erosion(ra>.9,iterations=5)&(Y>300);r[...,:3]=np.where((pu|ed)[...,None],near(q,co),q)
    ho=(ra<.98)&(hd<.6)&(np.maximum(hd,h0)<.98)&(Y>200)&(Y<386)
    for y in range(200,392):
        xs=np.where(ra[y]>.9)[0];ho[y]&=(X[0]>xs.min()+20)&(X[0]<xs.max()-20)
    ho=nd.binary_opening(ho,iterations=2)
    ho=nd.binary_dilation(ho,iterations=2)&(ra<.98)&(hd<.6)
    dk=np.zeros((1200,800,3))+np.array([44,26,18]);al=np.where(ho,1,ra);c=np.where((ra>.02)[...,None]&~ho[...,None],r[...,:3],dk)
    c=np.where((ho&(ra>.02))[...,None],r[...,:3]*ra[...,None]+dk*(1-ra[...,None]),c);print(n,ho.sum())
    save(c,al,n)
