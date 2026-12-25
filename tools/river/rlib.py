"""Offline mesh kit for the river game: signed-distance sculpting, box/cylinder building, baked AO, packing."""
import numpy as np, json, math
from skimage.measure import marching_cubes
import bpy
from mathutils.bvhtree import BVHTree
from mathutils import Vector
R=np.random.default_rng
# texture layers (order must match shaders)
L=dict(rock=0,moss=1,wood=2,bark=3,thatch=4,carved=5,alt=6,alt2=7,none=15)

# ---------- noise ----------
def _h(ix,iy,iz,s):
    n=(ix*374761393+iy*668265263+iz*2147483647*0+iz*1274126177+s*982451653)&0xffffffff
    n=((n^(n>>13))*1274126177)&0xffffffff
    return ((n^(n>>16))&0xffff)/65535.
def vnoise(p,s=0):
    p=np.asarray(p,float);i=np.floor(p).astype(np.int64);f=p-i;f=f*f*(3-2*f)
    r=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):
                w=(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2])
                r=r+w*_h(i[...,0]+a,i[...,1]+b,i[...,2]+c,s)
    return r*2-1
def fbm(p,o=4,s=0):
    a=.5;r=0;p=np.asarray(p,float)
    for k in range(o): r=r+a*vnoise(p,s+k);p=p*2.03+7.1;a*=.5
    return r

# ---------- sdf ----------
def ell(c,r,rot=None):
    c=np.array(c,float);r=np.array(r,float)*np.ones(3)
    def f(p):
        q=p-c
        if rot is not None:q=q@rot
        k0=np.linalg.norm(q/r,axis=-1);k1=np.linalg.norm(q/(r*r),axis=-1)
        return k0*(k0-1)/np.maximum(k1,1e-6)
    return f
def cap(a,b,ra,rb=None):
    a=np.array(a,float);b=np.array(b,float);rb=ra if rb is None else rb
    def f(p):
        ab=b-a;t=np.clip(((p-a)@ab)/(ab@ab),0,1);return np.linalg.norm(p-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t)
    return f
def rbox(c,h,r=.1,rot=None):
    c=np.array(c,float);h=np.array(h,float)
    def f(p):
        q=p-c
        if rot is not None:q=q@rot
        d=np.abs(q)-h+r
        return np.linalg.norm(np.maximum(d,0),axis=-1)+np.minimum(d.max(-1),0)-r
    return f
def rot(x=0,y=0,z=0):
    cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    return np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
def hexc(h): return np.array([(h>>16)&255,(h>>8)&255,h&255])/255.

def sculpt(prims,bounds,res=.03,k=.06,tris=2000,disp=None,smooth=0,layer='none',color=None):
    """prims: list of (sdf, colour hex or None, k or None, 'add'|'sub'). returns mesh"""
    lo,hi=np.array(bounds[0],float),np.array(bounds[1],float)
    n=np.ceil((hi-lo)/res).astype(int)+1
    ax=[lo[i]+np.arange(n[i])*res for i in range(3)]
    P=np.stack(np.meshgrid(*ax,indexing='ij'),-1)
    def ev(P,col=False):
        d=None;C=None
        for pr in prims:
            f,c=pr[0],pr[1];kk=pr[2] if len(pr)>2 and pr[2] is not None else k;op=pr[3] if len(pr)>3 else 'add'
            e=f(P);cc=hexc(c) if c is not None else np.array([.5,.5,.5])
            if d is None:d=e;C=np.broadcast_to(cc,P.shape).copy() if col else None;continue
            if op=='sub':
                h=np.clip(.5-.5*(d+e)/kk,0,1);d=d*(1-h)-e*h+kk*h*(1-h)
                if col and c is not None:C=C*(1-h[...,None])+cc*h[...,None]
            elif op=='paint':
                if col:
                    h=np.clip(.5-e/kk,0,1)[...,None];C=C*(1-h)+cc*h
            else:
                h=np.clip(.5+.5*(d-e)/kk,0,1)
                if col:
                    hc=np.clip(.5+.5*(d-e)/min(kk,.03),0,1)[...,None];C=C*(1-hc)+cc*hc
                d=d*(1-h)+e*h-kk*h*(1-h)
        if disp is not None:d=d+disp(P)
        return (d,C) if col else d
    # evaluate in slabs to save memory
    D=np.concatenate([ev(P[i:i+24]) for i in range(0,n[0],24)],0)
    D[0]=np.maximum(D[0],res);D[-1]=np.maximum(D[-1],res);D[:,0]=np.maximum(D[:,0],res);D[:,-1]=np.maximum(D[:,-1],res);D[:,:,0]=np.maximum(D[:,:,0],res);D[:,:,-1]=np.maximum(D[:,:,-1],res)
    V,F,_,_=marching_cubes(D,0,spacing=(res,)*3);V=V+lo;F=F[:,::-1].copy()
    # orientation check
    a=V[F[:,1]]-V[F[:,0]];b=V[F[:,2]]-V[F[:,0]];vol=(np.cross(a,b)*V[F[:,0]]).sum()
    if vol<0:F=F[:,::-1].copy()
    if tris and len(F)>tris:V,F=decimate(V,F,tris)
    _,C=ev(V,True)
    m=mk(V,F,layer);m['C'][:,:3]=C if color is None else hexc(color)
    return m
def decimate(V,F,tris):
    me=bpy.data.meshes.new('t');me.from_pydata(V.tolist(),[],F.tolist());ob=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(ob)
    md=ob.modifiers.new('d','DECIMATE');md.ratio=tris/len(F);md.use_collapse_triangulate=True
    dg=bpy.context.evaluated_depsgraph_get();e=ob.evaluated_get(dg).to_mesh()
    V2=np.array([v.co[:] for v in e.vertices]);e.calc_loop_triangles();F2=np.array([t.vertices[:] for t in e.loop_triangles])
    bpy.data.objects.remove(ob);bpy.data.meshes.remove(me);return V2,F2

# ---------- mesh ops ----------
def normals(V,F):
    a=V[F[:,1]]-V[F[:,0]];b=V[F[:,2]]-V[F[:,0]];n=np.cross(a,b);N=np.zeros_like(V)
    for i in range(3):np.add.at(N,F[:,i],n)
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def mk(V,F,layer='rock',color=(.5,.5,.5),N=None,UV=None):
    V=np.asarray(V,float);F=np.asarray(F,int);n=len(V)
    return dict(V=V,F=F,N=normals(V,F) if N is None else np.asarray(N,float),C=np.tile(np.r_[np.array(color),1.],(n,1)),L=np.full(n,L[layer] if isinstance(layer,str) else layer),W=np.zeros(n),UV=np.zeros((n,2)) if UV is None else np.asarray(UV,float))
def flat(m):
    """split vertices so faces are flat shaded"""
    F=m['F'].reshape(-1);r={k:m[k][F].copy() for k in('V','C','L','W','UV')};r['F']=np.arange(len(F)).reshape(-1,3);r['N']=normals(r['V'],r['F']);return r
def autosmooth(m,ang=40):
    """split at sharp edges: facets sharper than ang keep hard edges"""
    V,F=m['V'],m['F'];a=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);ar=np.linalg.norm(a,axis=1,keepdims=True);fn=a/np.maximum(ar,1e-9);c=math.cos(math.radians(ang))
    inc=[[] for _ in V]
    for fi,f in enumerate(F):
        for k in range(3):inc[f[k]].append((fi,k))
    nv={k:[] for k in('V','N','C','L','W','UV')};NF=F.copy();cnt=0
    for vi,l in enumerate(inc):
        groups=[]
        for fi,k in l:
            for g in groups:
                if fn[fi]@g['n']/max(np.linalg.norm(g['n']),1e-9)>c:g['n']=g['n']+a[fi];g['i'].append((fi,k));break
            else:groups.append(dict(n=a[fi].copy(),i=[(fi,k)]))
        for g in groups:
            for key in('V','C','L','W','UV'):nv[key].append(m[key][vi])
            nv['N'].append(g['n']/max(np.linalg.norm(g['n']),1e-9))
            for fi,k in g['i']:NF[fi,k]=cnt
            cnt+=1
    return dict(V=np.array(nv['V']),N=np.array(nv['N']),C=np.array(nv['C']),L=np.array(nv['L']),W=np.array(nv['W']),UV=np.array(nv['UV']),F=NF)
def join(ms):
    o=0;F=[]
    for m in ms:F.append(m['F']+o);o+=len(m['V'])
    r={k:np.concatenate([m[k] for m in ms]) for k in('V','N','C','L','W','UV')};r['F']=np.concatenate(F);return r
def xf(m,t=(0,0,0),r=None,s=1):
    m={k:v.copy() for k,v in m.items()};s=np.array(s,float)*np.ones(3);m['V']=m['V']*s;m['N']=m['N']/s
    if r is not None:m['V']=m['V']@r.T;m['N']=m['N']@r.T
    m['N']/=np.maximum(np.linalg.norm(m['N'],axis=1,keepdims=True),1e-9);m['V']=m['V']+np.array(t,float)
    if np.prod(s)<0:m['F']=m['F'][:,::-1]
    return m
def tint(m,c,j=0,seed=0):
    m['C'][:,:3]=hexc(c) if isinstance(c,int) else np.array(c)
    if j:m['C'][:,:3]*=1+j*(R(seed).random()-.5)*2
    return m
def box(w,h,d,layer='wood',bev=.04,color=None,c=(0,0,0),rt=None):
    """bevelled box"""
    b=min(bev,w*.45,h*.45,d*.45);x,y,z=w/2,h/2,d/2;V=[];idx={}
    for sx in(-1,1):
        for sy in(-1,1):
            for sz in(-1,1):
                for ax in range(3):
                    p=[sx*(x-b),sy*(y-b),sz*(z-b)];p[ax]=[sx*x,sy*y,sz*z][ax];idx[(sx,sy,sz,ax)]=len(V);V.append(p)
    F=[]
    def q(a,b_,c_,d_):F.extend([[a,b_,c_],[a,c_,d_]])
    for ax in range(3):
        u,v=(ax+1)%3,(ax+2)%3
        for s in(-1,1):
            def k(a,b_):
                t=[0,0,0];t[ax]=s;t[u]=a;t[v]=b_;return idx[(*t,ax)]
            q(k(-1,-1),k(1,-1),k(1,1),k(-1,1))
        for a in(-1,1):
            for b_ in(-1,1):
                def e(t_,face):
                    t=[0,0,0];t[ax]=t_;t[u]=a;t[v]=b_;return idx[(*t,face)]
                q(e(-1,u),e(1,u),e(1,v),e(-1,v))
    for sx in(-1,1):
        for sy in(-1,1):
            for sz in(-1,1):F.append([idx[(sx,sy,sz,0)],idx[(sx,sy,sz,1)],idx[(sx,sy,sz,2)]])
    V=np.array(V,float);F=np.array(F);n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);cn=V[F].mean(1);fl=(n*cn).sum(1)<0;F[fl]=F[fl][:,::-1]
    m=autosmooth(mk(V,F,layer),50)
    if color is not None:tint(m,color)
    return xf(m,c,rt)
def tube(pts,rad,seg=7,layer='wood',color=None,capd=True,jag=0,seed=0):
    pts=np.array(pts,float);n=len(pts);rad=np.array(rad,float)*np.ones(n);T_=np.gradient(pts,axis=0);T_/=np.linalg.norm(T_,axis=1,keepdims=True)
    up=np.array([0,1,0.]) if abs(T_[0][1])<.9 else np.array([1.,0,0]);V=[];rg=R(seed);X=np.cross(up,T_[0]);X/=np.linalg.norm(X)
    for i in range(n):
        X=X-T_[i]*(X@T_[i]);X/=np.linalg.norm(X);Y=np.cross(T_[i],X)
        for j in range(seg):
            a=j/seg*2*math.pi;V.append(pts[i]+(X*math.cos(a)+Y*math.sin(a))*rad[i]*(1+jag*(rg.random()-.5)))
    F=[]
    for i in range(n-1):
        for j in range(seg):
            a,b=i*seg+j,i*seg+(j+1)%seg;F+=[[a,b,b+seg],[a,b+seg,a+seg]]
    if capd:
        V.append(pts[0]);V.append(pts[-1]);c0,c1=len(V)-2,len(V)-1
        for j in range(seg):F+=[[c0,(j+1)%seg,j],[c1,(n-1)*seg+j,(n-1)*seg+(j+1)%seg]]
    m=autosmooth(mk(V,F,layer),60)
    if color is not None:tint(m,color)
    return m
def card(w,h,layer,c=(0,0,0),r=None,wind=(0,1),color=(.5,.5,.5),anchor='bottom',bend=0,nrm=None,seg=1,flip=False):
    """textured quad, atlas layer stored in L; UV 0..1"""
    V=[];UV=[];W=[]
    for i in range(seg+1):
        t=i/seg;y=t*h if anchor=='bottom' else(-(1-t)*h if anchor=='top' else(t-.5)*h);z=bend*(t*t if anchor!='top' else(1-t)**2)
        for sx in(0,1):V.append([(sx-.5)*w,y,z]);UV.append([1-sx if flip else sx,t]);W.append(wind[0]+(wind[1]-wind[0])*t)
    F=[]
    for i in range(seg):F+=[[2*i,2*i+1,2*i+3],[2*i,2*i+3,2*i+2]]
    m=mk(V,F,layer,color,UV=UV);m['W']=np.array(W)
    m=xf(m,(0,0,0),r)
    if nrm is not None:m['N'][:]=np.array(nrm)/np.linalg.norm(nrm)
    m['V']+=np.array(c,float);return m
def bake_ao(m,dist=2.,rays=40,strength=1.,ground=None,extra=None,mn=.12):
    V=m['V'].tolist();F=m['F'].tolist()
    if extra is not None:
        o=len(V);V=V+extra['V'].tolist();F=F+(extra['F']+o).tolist()
    bv=BVHTree.FromPolygons(V,F);g=(1+5**.5)/2;D=[]
    for i in range(rays):
        z=1-(i+.5)/rays;a=2*math.pi*i/g;r=math.sqrt(1-z*z);D.append((r*math.cos(a),r*math.sin(a),z))
    D=np.array(D);key={};out=np.ones(len(m['V']))
    for i,(v,n) in enumerate(zip(m['V'],m['N'])):
        kk=tuple(np.round(np.r_[v,n],2))
        if kk in key:out[i]=key[kk];continue
        up=np.array([0,0,1.]) if abs(n[2])<.9 else np.array([1.,0,0]);t=np.cross(up,n);t/=np.linalg.norm(t)+1e-9;b=np.cross(n,t);occ=0;w=0;o=Vector((v+n*.02*max(dist,.5)).tolist())
        for d in D:
            dd=t*d[0]+b*d[1]+n*d[2];ww=d[2]+.15;w+=ww;h=bv.ray_cast(o,Vector(dd.tolist()),dist)
            if h[0] is not None:occ+=ww*(1-h[3]/dist)**.6
            elif ground is not None and dd[1]<0 and (ground-v[1])/dd[1]<dist and (ground-v[1])/dd[1]>0:occ+=ww*.5
        out[i]=max(mn,1-occ/w*strength);key[kk]=out[i]
    m['C'][:,3]=out;return m

# ---------- packing ----------
class Pack:
    def __init__(s):s.b=bytearray();s.j={}
    def add(s,name,solid=None,cards=None,**meta):
        e=dict(meta)
        for k,m in(('s',solid),('c',cards)):
            if m is None:continue
            V=m['V'];n=len(V);sc=float(np.abs(V).max())/32000
            a=np.zeros(n,dtype=[('p','<i2',4),('n','i1',4),('c','u1',4),('u','<u2',2)])
            a['p'][:,:3]=np.round(V/sc);a['p'][:,3]=m['L'];a['n'][:,:3]=np.round(np.clip(m['N'],-1,1)*127);a['n'][:,3]=np.round(np.clip(m['W'],0,1)*127)
            a['c']=np.round(np.clip(m['C'],0,1)*255);a['u']=np.round(np.clip(m['UV'],0,1)*65535)
            while len(s.b)%4:s.b.append(0)
            vo=len(s.b);s.b+=a.tobytes();io=len(s.b);s.b+=m['F'].astype('<u2' if n<65536 else '<u4').tobytes()
            e[k]=[vo,n,io,int(m['F'].size),sc]
        s.j[name]=e;print(name,{k:(v[1],v[3]//3) for k,v in e.items() if k in'sc'},flush=True)
    def save(s,d):
        open(d+'/models.bin','wb').write(s.b);json.dump(s.j,open(d+'/models.json','w'),separators=(',',':'));print('total',len(s.b)//1024,'KB')
