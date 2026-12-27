# third set: four figures side by side on green (2720x1530) -> garments on the 800x1200 canvas
from cut import *
import sys
R='/home/claude/noori-app/public/img/r/';OUT='/tmp/g/out/'
S=.7855
def big(m,k=1,mn=0):
    l,n=nd.label(m)
    if not n:return m&False
    s=nd.sum(m,l,range(1,n+1));o=np.argsort(-s)[:k];r=np.zeros_like(m)
    for i in o:
        if s[i]>mn:r|=l==i+1
    return r
def near(src,ok):
    i=nd.distance_transform_edt(~ok,return_distances=False,return_indices=True);return src[i[0],i[1]]
def sm(m,k=.7):return np.clip(nd.gaussian_filter(m.astype(float),k)*1.15-.05,0,1)
def fig(im,cx,top,by=105):  # centre x and head top in sheet pixels
    w,h=im.size;x0=cx-403/S;y0=top-by/S
    return np.array(im.transform((800,1200),Image.AFFINE,(1/S,0,x0,0,1/S,y0),Image.BICUBIC,fillcolor=(0,200,60)).convert('RGB'))
def put(c,a,m,n,er=1,k=.7):
    core=nd.binary_erosion(m,iterations=er)&(a>.95)
    if not core.any():core=m&(a>.9)
    im=np.where(core[...,None],c,near(c,core));al=a*sm(m,k)
    im=np.dstack([np.clip(im,0,255),np.clip(al*255,0,255)]).astype('uint8');im[im[...,3]<6]=0
    Image.fromarray(im).save(OUT+n+'.webp',quality=90,method=6,alpha_quality=95)
