# cuts the picture grids of small things into single pictures
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from fn import near
N={'food':'egg manousheh cheese sandwich salad yoghurt water milk juice','care':'brush hairbrush soap towel spray washer basket soapbox iron','tea':'pot tea glass tray maamoul dates sugar mint vase','gift':'shawl perfume frame box wrap1 wrap2 wrap3 bow1 bow2','room':'stars moon plant shelf lantern crescent teddy cushion house','rabbit':'rab rab-eat rab-sleep rab-joy carrot lettuce bowl petbrush petbed','sky':'sun rain snow wind'}
GR={'mint','lettuce','plant','salad','carrot','wrap3','wind','vase','rab-eat','tea'}
for g,names in N.items():
    im=np.array(Image.open('/tmp/g/hf/g-%s.png'%g).convert('RGB')).astype(float);H,W=im.shape[:2];ns=names.split();k=3 if len(ns)==9 else 2
    bgc=np.median(im[:12].reshape(-1,3),0);d=np.sqrt(((im-bgc)**2).sum(2));ex=im[...,1]-np.maximum(im[...,0],im[...,2]);e0=bgc[1]-max(bgc[0],bgc[2])
    ob=nd.binary_dilation(d>48,iterations=5);lab,n=nd.label(ob);cen=nd.center_of_mass(ob,lab,range(1,n+1));sz=nd.sum(d>48,lab,range(1,n+1))
    for i,nm in enumerate(ns):
        cy,cx=i//k,i%k;sel=[j+1 for j in range(n) if sz[j]>30 and int(cen[j][0]*k/H)==cy and int(cen[j][1]*k/W)==cx]
        z=np.isin(lab,sel);ys,xs=np.where(z&(d>48));y0,y1,x0,x1=max(ys.min()-4,0),ys.max()+5,max(xs.min()-4,0),xs.max()+5
        c=im[y0:y1,x0:x1];D=d[y0:y1,x0:x1];E=ex[y0:y1,x0:x1];Z=z[y0:y1,x0:x1]
        if nm in GR:
            al=np.clip((D-26)/50,0,1)
        else:
            al=np.clip(1-(E-12)/(e0-22),0,1);al=np.where(E>e0*.93,0,al)
        al=al*Z;solid=nd.binary_erosion(al>.97,iterations=1)
        a3=al[...,None];un=np.clip((c-bgc*(1-a3))/np.maximum(a3,.12),0,255)
        col=np.where((al>.97)[...,None],c,un)
        if nm not in GR:
            lim=np.maximum(col[...,0],col[...,2])+4;col[...,1]=np.minimum(col[...,1],lim)
        else:
            e=(al<.97);nc=near(c,solid);col=np.where(e[...,None],nc,c)
        if nm=='rab-eat':
            yy,xx=np.mgrid[0:col.shape[0],0:col.shape[1]];ou=((xx/col.shape[1]-.5)**2/.03+(yy/col.shape[0]-.62)**2/.012)>1;lim=np.maximum(col[...,0],col[...,2])+3;col[...,1]=np.where(ou,np.minimum(col[...,1],lim),col[...,1])
        o=Image.fromarray(np.dstack([np.clip(col,0,255),al*255]).astype('uint8'));s=320/max(o.size);o=o.resize((round(o.width*s),round(o.height*s)),Image.LANCZOS)
        q=Image.new('RGBA',(320,320));q.paste(o,((320-o.width)//2,(320-o.height)//2));q.save('/tmp/g/out/dy-%s.webp'%nm,quality=88,method=6)
Image.open('/tmp/g/hf/bed.png').convert('RGB').resize((800,1001),Image.LANCZOS).save('/tmp/g/out/dy-bed.webp',quality=84,method=6)
