import numpy as np
from PIL import Image
from scipy import ndimage as nd
REF='/tmp/refs-wt/'
def key(rgb):
    a=rgb.astype(float);ex=a[...,1]-np.maximum(a[...,0],a[...,2])
    bg=(ex>112)|((a[...,1]>1.75*np.maximum(a[...,0],a[...,2]))&(ex>45))
    fg=~nd.binary_dilation(bg,iterations=2)
    idx=nd.distance_transform_edt(~fg,return_distances=False,return_indices=True)
    col=a[idx[0],idx[1]];e0=np.minimum(col[...,1]-np.maximum(col[...,0],col[...,2]),90)
    al=np.where(fg,1,np.clip(1-(ex-e0)/(140-e0),0,1));al[bg]=0
    out=np.where(fg[...,None],a,col)
    # shed specks
    lab,n=nd.label(al>.3);sz=nd.sum(al>.3,lab,range(1,n+1)) if n else []
    for i,s in enumerate(sz):
        if s<60: al[lab==i+1]=0
    return out,al
def skin(a):
    r,g,b=a[...,0],a[...,1],a[...,2];return (r>175)&(r-b>45)&(r-g>28)&(g-b>8)&(g>95)
def smooth(m,s=.8):return np.clip((nd.gaussian_filter(m.astype(float),s)-.25)*2,0,1)
GREEN={'d3':60}
def save(col,al,name):
    col=col.copy();e=nd.binary_dilation(al<.5,iterations=6)
    lim=np.maximum(col[...,0],col[...,2])+GREEN.get(name,2);col[...,1]=np.where(e,np.minimum(col[...,1],lim),col[...,1])
    im=np.dstack([np.clip(col,0,255),np.clip(al*255,0,255)]).astype('uint8');im[im[...,3]<6]=0
    Image.fromarray(im).save('/tmp/g/out/gr-%s.webp'%name,quality=90,method=6,alpha_quality=95)
def load(n):return np.array(Image.open('/tmp/g/hf/'+n+'.png').convert('RGB').resize((800,1200)))
Y,X=np.mgrid[0:1200,0:800]
