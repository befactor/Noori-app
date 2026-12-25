import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from rlib import *
P_=math.pi
K=Pack();only=set(a for a in sys.argv[1:] if not a.startswith('-'))
CARD=dict(leafa=0,leafb=1,fern=2,broad=3,bromo=4,bromr=5,grass=6,palm=7,vinea=8,vineb=9,moss=10,lotus=11,canopy=12,lily=13,special=11)

# ---------- rock ----------
def strata(seed,w,h,d,n,step=2.4,layer='rock',tris=1500,res=.2,crack=.35,round_=.35):
    r=R(seed);pr=[]
    y=-2.
    while y<h:
        hh=step*(.7+r.random()*.8);k=1-.32*max(0,y/h)**2
        for i in range(n):
            bx=(r.random()-.5)*w*.55*k;bz=(r.random()-.5)*d*.5*k;bw=w*(.3+.25*r.random())*k;bd=d*(.3+.25*r.random())*k
            pr.append((rbox((bx,y+hh/2,bz),(bw/2*1.25,hh/2+.12,bd/2*1.25),round_,rot((r.random()-.5)*.14,r.random()*.7-.35,(r.random()-.5)*.14)),None,.12))
        y+=hh
    def disp(P):return fbm(P*np.array([.55,.35,.55]),3,seed)*crack+np.maximum(0,.12-np.abs(vnoise(P*np.array([.6,.12,.6]),seed+5)))*2.2
    m=sculpt(pr,((-w*.62,-2,-d*.62),(w*.62,h+1.6,d*.62)),res,.12,tris,disp,layer=layer)
    m['C'][:,:3]=.5+.10*(vnoise(m['V']*.35,seed+9))[:,None];m=autosmooth(m,34);return bake_ao(m,3.2,36,1.05)
def rocks():
    K.add('cliffA',strata(1,8,15,7,3));K.add('cliffB',strata(2,9.5,20,8,3,3.),);K.add('cliffC',strata(3,7,10,7,3,2.))
    for i,nm in enumerate(('rockA','rockB','rockC')):
        r=R(20+i);pr=[(ell(((r.random()-.5)*1.6,.1+(j==0)*.25,(r.random()-.5)*1.6),(1.1+r.random()*.6,.8+r.random()*.6,1.+r.random()*.5),rot(r.random(),r.random()*3,r.random())),None,.25) for j in range(3)]
        m=sculpt(pr,((-3,-1,-3),(3,2.4,3)),.11,.25,420,lambda P:fbm(P*.9,3,30+i)*.55+np.maximum(0,.1-np.abs(vnoise(P*.7,40+i)))*1.5,layer='rock')
        m['C'][:,:3]=.5+.12*(vnoise(m['V']*.6,50+i))[:,None]
        K.add(nm,bake_ao(autosmooth(m,38),1.6,36,ground=-.3))
    # overhang arch of rock across the river (span 30)
    pr=[]
    r=R(77)
    for i in range(15):
        a=i/14*P_;x=math.cos(a)*17;y=math.sin(a)**.75*13.5-1
        pr.append((rbox((x,y,(r.random()-.5)*2),(2.7+r.random(),2.5+r.random()*1.2,3.4+r.random()*1.3),.5,rot(r.random()*.3,r.random()*.5,a+.2)),None,.5))
    for sx in(-1,1):pr.append((rbox((sx*18.5,3,0),(3.6,7,4.5),.6,rot(0,.2,.04*sx)),None,.5))
    m=sculpt(pr,((-24,-2,-6.4),(24,19,6.4)),.34,.5,3400,lambda P:fbm(P*.45,3,71)*.9+np.maximum(0,.1-np.abs(vnoise(P*np.array([.4,.15,.4]),75)))*3,layer='rock')
    m['C'][:,:3]=.5+.10*(vnoise(m['V']*.3,79))[:,None];K.add('rockarch',bake_ao(autosmooth(m,34),4.5,36))

# ---------- foliage ----------
def clump(r,c,rad,n,size,lay=0,up=.35,dark=.45,flat_=.8):
    out=[]
    for i in range(n):
        z=1-2*(i+.5)/n;a=i*2.39996+r.random();q=math.sqrt(1-z*z);d=np.array([q*math.cos(a),z*flat_+.12,q*math.sin(a)]);p=np.array(c)+d*rad*(.55+.35*r.random())
        yaw=math.atan2(d[0],d[2])+(r.random()-.5)*.9;pit=-math.asin(np.clip(d[1]/1.2,-1,1))*.75
        nn=d+np.array([0,up,0]);t=.5*(d[1]+1);sh=dark+(1-dark)*t
        s=size*(.8+.45*r.random())
        m=card(s,s,12 if r.random()<.8 else lay,p,rot(pit,yaw,(r.random()-.5)*1.2),(.35,.75),(.5,.5,.5),'center',nrm=nn,flip=r.random()<.5);m['C'][:,3]=sh;m['C'][:,:3]*=.88+.24*r.random();out.append(m)
    return out
def tree(seed,h,limbs,spread,crown,size,lean=0.,n=11,lay=0,buttress=True,tr=.55,vines=0):
    r=R(seed);so=[];ca=[];top=np.array([lean,h*.72,0])
    pts=[np.array([lean*math.copysign(abs(t)**1.8,t),h*.72*t,math.sin(t*3+seed)*.35*t]) for t in np.linspace(-.12,1,9)]
    so.append(tube(pts,[tr*(1.5 if i==0 else 1.15-.6*i/8) for i in range(9)],8,'bark',jag=.18,seed=seed))
    if buttress:
        for i in range(5):
            a=i/5*2*P_+r.random()*.6;so.append(tube([(math.cos(a)*tr*2.6,-.9,math.sin(a)*tr*2.6),(math.cos(a)*tr*1.5,.15,math.sin(a)*tr*1.5),(math.cos(a)*tr*.6,1.5,math.sin(a)*tr*.6)],[tr*.22,tr*.34,tr*.3],5,'bark'))
    for i in range(limbs):
        a=i/limbs*2*P_+r.random()*.7;t0=.62+.38*r.random();b=pts[-1]*t0+np.array([0,0,0]);b=np.array([lean*t0**1.8,h*.72*t0,0]);L_=spread*(.65+.5*r.random());e=b+np.array([math.cos(a)*L_,h*(.14+.2*r.random()),math.sin(a)*L_]);mid=(b+e)/2+np.array([0,-.25,0])
        so.append(tube([b,mid,e],[tr*.5,tr*.34,tr*.16],5,'bark'));ca+=clump(r,e+np.array([0,.3,0]),crown*(.62+.3*r.random()),n-3,size*.78,lay,flat_=.55)
        for q_ in range(2):
            a2=a+(q_-.5)*1.5;ca+=clump(r,e+np.array([math.cos(a2)*crown*.85,-.4+r.random()*1.3,math.sin(a2)*crown*.85]),crown*.45,5,size*.6,lay,flat_=.55)
        for v in range(vines):
            q=b+(e-b)*(.35+.6*r.random());hh=2.5+3.5*r.random();ca.append(card(hh*.28,hh,CARD['vineb'],q,rot(0,r.random()*6),(1,0),anchor='top',nrm=(0,.6,1)))
    ca+=clump(r,top+np.array([0,h*.22,0]),crown*.95,n+1,size*.85,lay,flat_=.6)+clump(r,top+np.array([crown*.7,h*.29,crown*.3]),crown*.55,5,size*.62,lay)
    s=join(so);return bake_ao(s,1.5,24),join(ca)
def cluster(items,seed,spread):
    r=R(seed);o=[]
    for lay,w,h,n in items:
        for i in range(n):
            a=r.random()*2*P_;d=spread*math.sqrt(r.random());y=(r.random()*2*P_);s=.75+.5*r.random()
            c=card(w*s,h*s,CARD[lay],(math.cos(a)*d,-.05*h,math.sin(a)*d),rot(-.18-.2*r.random(),y),(0,.7),nrm=(math.cos(a)*.5,1,math.sin(a)*.5),flip=r.random()<.5);c['C'][:2,3]=.35;c['C'][:,:3]*=.85+.3*r.random();o.append(c)
    return join(o)
def foliage():
    s,c=tree(5,15,6,4.6,2.9,4.4,vines=1);K.add('treeA',s,c)
    s,c=tree(8,19,7,5.6,3.1,4.8,vines=1,tr=.75);K.add('treeB',s,c)
    s,c=tree(11,10,5,3.4,2.3,3.5,lay=1,tr=.4);K.add('treeC',s,c)
    s,c=tree(14,8.5,4,2.8,1.9,3.1,lean=7.5,tr=.5,vines=2);K.add('treeL',s,c)
    # canopy mound to crown the cliff tops cheaply
    r=R(31);o=[]
    for i in range(6):o+=clump(r,((r.random()-.5)*9,1.2+r.random()*2.4,(r.random()-.5)*5),2.6,8,4.6,i%2)
    K.add('canopy',None,join(o))
    r=R(32);K.add('bush',None,join(clump(r,(0,.7,0),1.15,9,2.1,0)+clump(r,(1.3,.4,.4),.8,6,1.6,1)))
    K.add('ferns',None,cluster([('fern',2.4,1.9,6)],41,.55))
    K.add('broad',None,cluster([('broad',2.7,2.7,5),('fern',2,1.5,2)],42,.6))
    K.add('bromo',None,cluster([('bromo',1.9,1.6,5)],43,.15));K.add('bromr',None,cluster([('bromr',2.,1.7,5)],44,.15))
    K.add('grass',None,cluster([('grass',1.6,1.5,7)],45,.7))
    # hanging vine curtain
    r=R(46);o=[]
    for i in range(5):
        hh=5.5+3*r.random();o.append(card(hh*.9,hh,CARD['vinea'],((i-2)*1.7,0,.25*r.random()+.12*(i%2)),rot(0,(r.random()-.5)*.5),(1,0),(.5*(.8+.4*r.random()),)*3,'top',nrm=(0,.35,1),flip=i%2==0))
    K.add('vines',None,join(o))
    r=R(47);K.add('lianas',None,join([card(1.9,7.5,CARD['vineb'],((i-1)*1.3,0,0),rot(0,i*1.1),(1,0),(.5,)*3,'top',nrm=(0,.4,1)) for i in range(3)]))
    # palm
    def palm(seed,h,lean,nf=13,fl=3.7):
        r=R(seed);pts=[(lean*t*t,h*t,0) for t in np.linspace(-.08,1,9)];s=tube(pts,[.34 if i==0 else .24-.1*i/8 for i in range(9)],7,'bark',jag=.16,seed=seed);o=[];top=np.array(pts[-1])
        for i in range(nf):
            a=i*2.39996;el=.85-1.25*i/nf;seg=5;V=[];UV=[];W=[];wd=.72
            d=np.array([math.cos(a),0,math.sin(a)]);sd=np.array([-d[2],0,d[0]])
            for j in range(seg+1):
                t=j/seg;p=top+d*(fl*t*math.cos(el*.6))+np.array([0,fl*(math.sin(el)*t-.62*t*t),0])
                for sx,uo in((-1,0),(1,1)):V.append(p+sd*sx*wd+np.array([0,-.12 if sx else 0,0]));UV.append([uo,t]);W.append(.15+.7*t)
            F=[]
            for j in range(seg):F+=[[2*j,2*j+1,2*j+3],[2*j,2*j+3,2*j+2]]
            m=mk(V,F,CARD['palm'],UV=UV);m['W']=np.array(W);m['N'][:]=(d*.45+np.array([0,1,0]))/1.1;m['C'][:,3]=.6+.4*(1-i/nf);o.append(m)
        return bake_ao(s,1,20),join(o)
    s,c=palm(3,7.5,1.8);K.add('palmA',s,c);s,c=palm(4,5.2,-1.4,11,3.2);K.add('palmB',s,c)
    # lily pads lie flat on the water
    def pad(sz,x,z,a,y=.05):m=card(2,2,CARD['lily'],(0,0,0),rot(-P_/2,0),(0,0),anchor='center',nrm=(0,1,0));m=xf(m,(x,y,z),rot(0,a),sz);m['N'][:]=(0,1,0);return m
    K.add('lily',None,pad(1,0,0,0));K.add('lilies',None,join([pad(1,0,0,.4),pad(.7,1.8,.6,2.),pad(.55,-1.3,1.2,4.,.06),pad(.42,.9,-1.5,1.,.06)]))
    K.add('lotus',None,join([pad(.75,0,0,1.)]+[card(.95,.8,CARD['lotus'],(0,.0,0),rot(-.25,a),(0,0),nrm=(0,1,0)) for a in(0,P_/2)]))

# ---------- built things ----------
def hut(seed,w,d,wallh,roofh,plat=2.6,stilt=3.4,balcony=True):
    r=R(seed);o=[];pl=plat
    def log(a,b,rad=.12,c=0x9a5a38):o.append(tube([a,((a[0]+b[0])/2+.02,(a[1]+b[1])/2,(a[2]+b[2])/2),b],[rad*1.08,rad*.95,rad],6,'wood',c))
    ox=w/2+1.2;oz=d/2+1.2
    for x in(-ox+.3,0,ox-.3):
        for z in(-oz+.3,oz-.3):log((x+(r.random()-.5)*.25,-stilt,z+(r.random()-.5)*.25),(x,pl+(1.0 if balcony else 0),z),.15)
    for z in(-oz+.3,oz-.3):log((-ox,pl-.25,z),(ox,pl-.25,z),.12);log((-ox+.4,pl-1.6,z),(ox-.4,pl-.3,z),.08)
    for x in(-ox+.3,ox-.3):log((x,pl-1.5,-oz+.3),(x,pl-.3,oz-.3),.08)
    n=int(2*ox/.42)
    for i in range(n):o.append(box(.39,.12,2*oz+(r.random()-.5)*.35,'wood',.03,(.62*(.85+.3*r.random()),.44,.33),(-ox+(i+.5)*2*ox/n,pl+(r.random()-.5)*.03,0)))
    if balcony:
        for z in(-oz+.25,oz-.25):log((-ox,pl+.95,z),(ox,pl+.95,z),.07);log((-ox,pl+.5,z),(ox,pl+.5,z),.05)
        for x in(-ox+.25,ox-.25):log((x,pl+.95,-oz),(x,pl+.95,oz),.07);log((x,pl+.5,-oz),(x,pl+.5,oz),.05)
    # walls: vertical planks with window
    def wall(x0,z0,x1,z1,win):
        L_=math.hypot(x1-x0,z1-z0);n=int(L_/.36);a=math.atan2(x1-x0,z1-z0)-P_/2
        for i in range(n):
            t=(i+.5)/n;x=x0+(x1-x0)*t;z=z0+(z1-z0)*t;c=(.58*(.8+.4*r.random()),.36,.25)
            if win and .36<t<.64:
                o.append(box(.35,wallh*.36,.12,'wood',.03,c,(x,pl+wallh*.18,z),rot(0,a)));o.append(box(.35,wallh*.22,.12,'wood',.03,c,(x,pl+wallh*.89,z),rot(0,a)))
            else:o.append(box(.35,wallh+(r.random()-.5)*.1,.12,'wood',.03,c,(x,pl+wallh/2,z),rot(0,a)))
        if win:
            mx,mz=(x0+x1)/2,(z0+z1)/2;g=box(L_*.27,wallh*.42,.05,'none',.02,0xffc766,(mx,pl+wallh*.57,mz),rot(0,a));g['L'][:]=13;o.append(g)
            for s in(-1,0,1):o.append(box(.07,wallh*.44,.16,'wood',.02,0x7a4228,(mx+math.cos(a)*s*L_*.137,pl+wallh*.57,mz-math.sin(a)*s*L_*.137),rot(0,a)))
            for s in(-1,1):o.append(box(L_*.33,.09,.18,'wood',.02,0x7a4228,(mx,pl+wallh*(.57+s*.21),mz),rot(0,a)))
    wx,wz=w/2,d/2;wall(-wx,wz,wx,wz,1);wall(wx,-wz,-wx,-wz,1);wall(-wx,-wz,-wx,wz,1);wall(wx,wz,wx,-wz,1)
    for x in(-wx,wx):
        for z in(-wz,wz):log((x,pl,z),(x,pl+wallh+.3,z),.15,0x86492c)
    # thatched roof: layered skirts
    V=[];F=[];ns=28;rows=[];yb=pl+wallh-.35
    prof=[(1.32,-.28),(1.36,-.05),(1.2,.10),(1.19,.02),(1.0,.30),(.99,.22),(.76,.50),(.75,.42),(.5,.72),(.49,.64),(.22,.92),(.1,1.04),(.02,1.1)]
    for k,(q,y) in enumerate(prof):
        for i in range(ns):
            a=i/ns*2*P_;ca,sa=math.cos(a),math.sin(a);p=.62+.38*min(1,q);sq=(abs(ca)**3.2+abs(sa)**3.2)**(-1/3.2);sq=sq*(.75+.25*q)+(1-(.75+.25*q))
            j=(r.random()-.5)*(.13 if k<12 else 0);V.append((ca*sq*(wx+.55)*q+j,yb+y*roofh+(r.random()-.5)*.10*(k%2==0 or k<2),sa*sq*(wz+.55)*q+j))
    for k in range(len(prof)-1):
        for i in range(ns):a=k*ns+i;b=k*ns+(i+1)%ns;F+=[[a,a+ns,b+ns],[a,b+ns,b]]
    m=autosmooth(mk(V,F,'thatch'),38);o.append(m)
    # under-roof dark
    m2=mk([(V[i][0]*.98,V[i][1]+.02,V[i][2]*.98) for i in range(ns)]+[(0,yb+.5,0)],[[i,(i+1)%ns,ns] for i in range(ns)],'thatch');tint(m2,(.2,.16,.12));o.append(m2)
    o.append(tube([(0,yb+roofh*1.0,0),(0,yb+roofh*1.22,0)],[.2,.1],6,'wood',0x7a4228))
    return bake_ao(join(o),1.8,30,1.1)
def rope(a,b,sag,n=12):return [(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t-sag*4*t*(1-t),a[2]+(b[2]-a[2])*t) for t in np.linspace(0,1,n)]
def star8(r1,r2=None):
    # outline of the eight-point star made of two squares
    r2=r2 or r1*math.cos(P_/4)/math.cos(P_/8);return [(math.cos(i*P_/8)*(r1 if i%2==0 else r2),math.sin(i*P_/8)*(r1 if i%2==0 else r2)) for i in range(16)]
def extras():
    r=R(61)
    # crystal cluster (glowing, layer 13 body tinted per vertex)
    def prism(c,h,rd,rt,col,cap_=.28):
        V=[];n=6
        for k,(y,q) in enumerate(((0,.8),(h*(1-cap_),1.),(h,0.06))):
            for i in range(n):a=i/n*2*P_;V.append((math.cos(a)*rd*q,y,math.sin(a)*rd*q))
        F=[]
        for k in range(2):
            for i in range(n):a=k*n+i;b=k*n+(i+1)%n;F+=[[a,a+n,b+n],[a,b+n,b]]
        F+=[[2*n,2*n+(i+1)%n,2*n+i] for i in range(1,n-1)]
        m=flat(mk(V,F,16));tint(m,col);t=np.clip(m['V'][:,1]/h,0,1);m['C'][:,:3]*=(.45+.75*t)[:,None];return xf(m,c,rt)
    for nm,cols in(('crysA',(0x9a5cff,0xc58bff,0x5fd0ff)),('crysB',(0x3fd8e8,0x8ff4ff,0x7f7bff))):
        o=[prism((0,-.4,0),4.6,.72,rot(.05,0,.06),cols[0])]
        for i in range(9):a=i/9*2*P_+r.random();h=1.5+2.2*r.random();o.append(prism((math.cos(a)*.7,-.4,math.sin(a)*.7),h,.28+.22*r.random(),rot(math.sin(a)*(.35+.4*r.random()),0,-math.cos(a)*(.35+.4*r.random())),cols[i%3]))
        K.add(nm,bake_ao(join(o),1.6,16,.5))
    # mushrooms, pine, cactus, blossom shrubs as crossed cards using the 'special' slot
    def cross(w,h,n=3,lay='special',wd=(0,.35)):return join([card(w,h,CARD[lay],(0,-.05*h,0),rot(0,i/n*P_+.3),wd,nrm=(0,1,.4)) for i in range(n)])
    K.add('special',None,cross(2.6,2.4));K.add('pine',None,cross(4.4,9.5,3))
    # floating lantern (eight sided, lit)
    o=[box(1.15,.16,1.15,'wood',.04,(.5,.3,.2),(0,.12,0))]
    def ngon(rs,ys,n,lay,col):
        V=[(math.cos(i/n*2*P_)*q,y,math.sin(i/n*2*P_)*q) for q,y in zip(rs,ys) for i in range(n)];F=[]
        for k in range(len(rs)-1):
            for i in range(n):a=k*n+i;b=k*n+(i+1)%n;F+=[[a,a+n,b+n],[a,b+n,b]]
        m=autosmooth(mk(V,F,lay),25);tint(m,col);return m
    o+=[ngon((.40,.50,.44),(.22,.75,1.25),8,13,0xffb648),ngon((.52,.5,.30,.05),(1.22,1.34,1.6,1.85),8,'none',0x19808a),ngon((.46,.46),(.18,.28),8,'none',0xe0a63a)]
    for i in range(8):
        a=(i)/8*2*P_;o.append(tube([(math.cos(a)*.42,.22,math.sin(a)*.42),(math.cos(a)*.53,.75,math.sin(a)*.53),(math.cos(a)*.46,1.25,math.sin(a)*.46)],.03,4,'none',0xe0a63a,capd=False))
    K.add('lantern',join(o))
    # hanging string of small lanterns, 24 m
    o=[tube(rope((-12,0,0),(12,0,0),1.7,20),.035,4,'none',0x3a2a22,capd=False)]
    for i in range(1,10):
        t=i/10;x=-12+24*t;y=-1.7*4*t*(1-t);c=(0xffb648,0xff7a4a,0x6fe0d0)[i%3];o.append(xf(join([ngon((.14,.30,.30,.14),(-.75,-.6,-.25,-.1),8,13,c),ngon((.17,.05),(-.1,.02),8,'none',0x8a4a22)]),(x,y,0)))
    K.add('string',join(o))
    # little boat with awning
    V=[];F=[];n=13
    for i in range(n):
        t=i/(n-1)*2-1;w_=.95*(1-abs(t)**2.4)**.7+.03;y0=-.35+.55*abs(t)**3;yt=.45+.75*abs(t)**2.6
        for x,y in((-w_,yt),(-w_*.72,y0),(0,y0-.12),(w_*.72,y0),(w_,yt)):V.append((t*3.4,y,x))
    for i in range(n-1):
        for j in range(4):a=i*5+j;F+=[[a,a+1,a+6],[a,a+6,a+5]]
    o=[autosmooth(mk(V,[f[::sg] for f in F],'wood',(.62,.40,.28)),50) for sg in(1,-1)]
    for sd in(-1,1):o.append(tube([(V[i*5+(0 if sd<0 else 4)][0],V[i*5][1]+.02,V[i*5+(0 if sd<0 else 4)][2]) for i in range(n)],.07,5,'none',0x19a7b5))
    for x in(-1.1,1.1):
        for z in(-.75,.75):o.append(tube([(x,.3,z),(x,1.9,z)],.05,5,'wood',0x7a4228))
    V=[];F=[]
    for i in range(8):
        a=i/7*P_
        for x in(-1.45,1.45):V.append((x,1.75+math.sin(a)*.62,-math.cos(a)*.95))
    for i in range(7):F+=[[2*i,2*i+1,2*i+3],[2*i,2*i+3,2*i+2]]
    for sg in(1,-1):
        m=mk(V,[f[::sg] for f in F],'none')
        for i in range(8):m['C'][2*i:2*i+2,:3]=hexc((0xff7a3a,0xfff0d0)[i%2])
        o.append(m)
    o.append(box(1.1,.5,.9,'thatch',.1,(.5,.45,.4),(0,.35,0)));K.add('boat',bake_ao(join(o),.9,20))
    # floating island (origin at grass level)
    pr=[]
    for i in range(9):
        a=i*2.4;d=2.6*math.sqrt(i/9);pr.append((ell((math.cos(a)*d,-1.0-.5*r.random(),math.sin(a)*d),(1.9,1.1+.5*r.random(),1.8)),None,.7))
    pr+=[(cap((0,-1.4,0),(.4,-6.6,.3),2.5,.25),None,.8),(cap((1.6,-1.4,.8),(1.9,-4.4,1.2),1.2,.2),None,.6),(cap((-1.7,-1.4,-.8),(-2.1,-4.0,-1.),1.1,.2),None,.6)]
    m=sculpt(pr,((-5.4,-7.4,-5.4),(5.4,1.4,5.4)),.24,.5,1500,lambda P:fbm(P*np.array([.7,.35,.7]),3,64)*.7,layer='rock');K.add('isle',bake_ao(autosmooth(m,36),2.5,30))
    # rose-rock facade: columns, frieze, star window (surf through the doorway)
    o=[]
    c1,c2=(.62,.52,.48),(.54,.44,.40)
    for sx in(-1,1):
        o.append(box(9,30,7,'rock',.5,c2,(sx*12.6,11,-1.5)))
        for k in(0,1):
            x=sx*(8.6+k*4.4);o.append(tube([(x,-2,2.6),(x,4,2.6),(x,11.5,2.6)],[1.0,.95,.82],12,'none',(.80,.46,.36)));o.append(box(2.7,.9,2.7,'none',.12,(.86,.53,.42),(x,.3,2.6)));o.append(box(2.6,.8,2.6,'none',.12,(.88,.56,.44),(x,11.8,2.6)));o.append(box(2.0,.5,2.0,'none',.1,(.80,.46,.36),(x,11.2,2.6)))
        o.append(tube([(sx*10.8,15.2,2.2),(sx*10.8,20.2,2.2)],[.75,.65],10,'none',(.80,.46,.36)));o.append(box(6.8,1.0,2.4,'none',.12,(.88,.56,.44),(sx*10.8,20.8,2.0)))
        st=star8(1.3);V=[(x_+sx*10.8,y_+17.5,1.95+.12) for x_,y_ in st]+[(sx*10.8,17.5,2.3)];m=mk(V,[[16,i,(i+1)%16] for i in range(16)],'none');tint(m,(.95,.72,.42));o.append(m)
    o+=[box(26,1.5,4.6,'none',.15,(.86,.54,.43),(0,13.0,1.4)),box(27.5,.7,5.4,'none',.12,(.92,.62,.48),(0,14.1,1.5)),box(15.5,8,5,'rock',.3,c1,(0,18,-1.8)),box(17,1.0,5.6,'none',.12,(.88,.56,.44),(0,22.2,-1.4))]
    V=[(-8.2,22.7,1),(8.2,22.7,1),(0,27,1),(-8.2,22.7,-4),(8.2,22.7,-4),(0,27,-4)];m=flat(mk(V,[[0,1,2],[3,5,4],[0,2,5],[0,5,3],[1,4,5],[1,5,2]],'rock'));tint(m,c1);o.append(m)
    st=star8(2.4);V=[(x_,y_+18.2,.95) for x_,y_ in st]+[(x_*1.1,y_*1.1+18.2,.6) for x_,y_ in st]+[(0,18.2,1.3)];F=[]
    for i in range(16):F+=[[32,i,(i+1)%16],[i,i+16,(i+1)%16+16],[i,(i+1)%16+16,(i+1)%16]]
    m=autosmooth(mk(V,F,'none'),25);tint(m,(.97,.75,.42));o.append(m);K.add('facade',bake_ao(join(o),3.4,30))
    # ice slab
    m=sculpt([(rbox((0,-.05,0),(1.7,.42,1.4),.22,rot(0,.3)),None),(rbox((.9,.0,.5),(1.0,.45,1.1),.2,rot(0,.9)),None,.1),(rbox((-.3,.42,-.1),(.9,.30,.8),.2,rot(.1,.5)),None,.1)],((-2.6,-.8,-2.3),(2.6,1.1,2.3)),.12,.1,420,lambda P:fbm(P*.8,2,81)*.2,layer='rock');K.add('slab',bake_ao(autosmooth(m,30),.8,20))

def built():
    K.add('hutA',hut(1,4.6,4.2,2.5,3.0));K.add('hutB',hut(2,3.6,3.6,2.3,3.4,plat=3.6,stilt=4.4));K.add('hutC',hut(3,5.8,4.4,2.4,3.1,plat=2.2))
    # rope bridge spanning 26 m on x
    r=R(5);o=[];W_=26;base=rope((-W_/2,0,0),(W_/2,0,0),2.2,44)
    for i,(x,y,z) in enumerate(base):
        if i%1==0:o.append(box(.46,.09,1.5,'wood',.02,(.6*(.8+.4*r.random()),.40,.28),(x,y+(r.random()-.5)*.05,z),rot(0,(r.random()-.5)*.12,(r.random()-.5)*.08)))
    for z in(-.75,.75):
        o.append(tube(rope((-W_/2,0,z),(W_/2,0,z),2.2,16),.06,5,'wood',0xb98a56));top=rope((-W_/2,1.35,z),(W_/2,1.35,z),2.0,16);o.append(tube(top,.055,5,'wood',0xb98a56))
        for i in range(1,43,3):
            t=i/43;x=-W_/2+W_*t;o.append(tube([(x,-2.2*4*t*(1-t),z),(x,1.35-2.0*4*t*(1-t),z)],.035,4,'wood',0xb98a56,capd=False))
    for x in(-W_/2,W_/2):
        for z in(-.8,.8):o.append(tube([(x,-3,z),(x,1.8,z)],[.2,.15],7,'wood',0x7a4228))
    K.add('bridge',bake_ao(join(o),1,16))
    # jetty
    o=[];n=14
    for i in range(n):o.append(box(.56,.13,3.0+(r.random()-.5)*.3,'wood',.03,(.62*(.8+.4*r.random()),.42,.3),((i-n/2+.5)*.6,1.1+(r.random()-.5)*.04,0),rot(0,(r.random()-.5)*.05)))
    for x in(-3.9,-1.3,1.3,3.9):
        for z in(-1.35,1.35):o.append(tube([(x,-3,z),(x,1.1+(.9 if abs(x)>2 else .1),z)],[.17,.14],7,'wood',0x7a4228));
    for z in(-1.2,1.2):o.append(tube([(-4.3,.92,z),(4.3,.92,z)],.11,6,'wood',0x86492c))
    K.add('jetty',bake_ao(join(o),1.4,24))
    # floating crate / barrel / log
    o=[box(1.15,1.15,1.15,'wood',.05,(.66,.45,.3))]
    for a in(-1,1):
        for b in(-1,1):
            o+=[box(.2,1.3,.2,'wood',.04,(.42,.25,.17),(a*.54,0,b*.54)),box(1.3,.2,.2,'wood',.04,(.42,.25,.17),(0,a*.54,b*.54)),box(.2,.2,1.3,'wood',.04,(.42,.25,.17),(a*.54,b*.54,0))]
    K.add('crate',bake_ao(join(o),.6,24))
    s=tube([(-3.4+.68*i,.0+.1*math.sin(i*1.7),0) for i in range(11)],[.42,.5,.5,.47,.5,.52,.48,.5,.48,.5,.44],10,'bark',jag=.12);s2=tube([(1.2,.3,0),(1.7,1.1,.3)],[.18,.13],6,'bark');K.add('log',bake_ao(join([s,s2]),.8,20,ground=-.1))
    # gate: mossy arch with eight-point stars
    r=R(9);o=[]
    def stone(w,h,d,c,rt=None,l='rock',col=None):o.append(box(w,h,d,l,.16,col or (.5*(.82+.36*r.random()),)*3,c,rt))
    for sx in(-1,1):
        y=-2
        while y<12.5:
            h=1.5+.7*r.random()
            stone(5.2+(r.random()-.5)*.5,h,6+(r.random()-.5)*.5,(sx*(9.6+(r.random()-.5)*.25),y+h/2,0),rot(0,(r.random()-.5)*.05));y+=h
        o.append(box(3.5,8.5,.5,'carved',.1,(.56,.56,.52),(sx*9.6,5.6,3.05)));o.append(box(5.6,.45,6.5,'none',.08,(.20,.58,.56),(sx*9.6,10.9,0)));o.append(box(5.7,.5,6.6,'none',.08,(.86,.60,.27),(sx*9.6,1.1,0)))
        st=star8(1.25);V=[(x_+sx*9.6,y_+6.6,3.42) for x_,y_ in st]+[(x_*1.05+sx*9.6,y_*1.05+6.6,3.2) for x_,y_ in st]+[(sx*9.6,6.6,3.6)];F=[]
        for i in range(16):F+=[[32,i,(i+1)%16],[i,i+16,(i+1)%16+16],[i,(i+1)%16+16,(i+1)%16]]
        m=autosmooth(mk(V,F,'none'),20);tint(m,(.95,.72,.30));o.append(m);o.append(box(6.6,1.1,7.2,'carved',.2,(.6,.6,.55),(sx*9.6,12.6,0)))
    N=13
    for i in range(N):
        a=(i+.5)/N*P_;rr=8.9;x=math.cos(a)*rr;y=9.6+math.sin(a)*rr*.86;stone(2.75,3.4,5.6+(i%2)*.5,(x,y,0),rot(0,0,a-P_/2+(r.random()-.5)*.03),'carved' if i%2==0 else 'rock')
    y=18.2
    for k,wd in enumerate((21,17,12)):
        n=int(wd/3)
        for i in range(n):stone(wd/n*.98,1.7,5-(k*.7),((i-(n-1)/2)*wd/n,y+k*1.65+(r.random()-.5)*.15,0),rot(0,(r.random()-.5)*.06))
    # star medallion
    for z,rad,col,ly in((3.1,2.7,(.62,.62,.56),'carved'),(3.5,2.1,(.93,.68,.26),'none'),(3.72,1.35,(.98,.80,.42),'none')):
        st=star8(rad);V=[(x_,y_+16.2,z) for x_,y_ in st]+[(x_*1.04,y_*1.04+16.2,z-.6) for x_,y_ in st]+[(0,16.2,z+.1)];F=[]
        for i in range(16):F+=[[32,i,(i+1)%16],[i,i+16,(i+1)%16+16],[i,(i+1)%16+16,(i+1)%16]]
        m=autosmooth(mk(V,F,ly),30);tint(m,col);o.append(m)
    ga=join(o);r=R(10);ca=[]
    for i in range(11):
        x=(i-5)*1.75+(r.random()-.5);yy=9.6+math.sqrt(max(0,1-(x/8.9)**2))*7.65-1.2;hh=2.5+r.random()*3.5
        ca.append(card(hh*.75,hh,CARD['vinea'],(x,yy+1.6,2.95),rot(0,(r.random()-.5)*.6),(1,0),anchor='top',nrm=(0,.4,1)))
    for i in range(16):
        x=(r.random()-.5)*21;q=clump(r,(x,22.6-abs(x)*.28,(r.random()-.5)*3),1.2,5,2.6,i%2);ca+=q
    for i in range(9):
        x=(i-4)*2.3+(r.random()-.5);ca.append(card(2.4,2.1,CARD['bromo' if i%2 else 'bromr'],(x,22.2-abs(x)*.30,2.2),rot(-.1,(r.random()-.5)*.6),(0,.4),nrm=(0,1,.8)))
    for sx in(-1,1):
        for i in range(4):ca.append(card(2.6,2.2,CARD['fern'],(sx*(8+r.random()*4),13.2,2.5+r.random()),rot(.1,(r.random()-.5)),(0,.6),nrm=(0,1,.6)))
    K.add('gate',bake_ao(ga,3.2,32),join(ca))
    extras()
    # ramp: curved deck, cream edges, seven chevrons (layer 14, W = order)
    wd,ln,ht=7.2,10.5,2.9;n=14;V=[];prof=[(ln/2-ln*t,-.35+(ht+.35)*(t**1.45)) for t in np.linspace(0,1,n)];o=[]
    def deck(x0,x1,dy,lay,c):
        V=[];F=[]
        for z,y in prof:V+=[(x0,y+dy,z),(x1,y+dy,z)]
        for i in range(n-1):F+=[[2*i,2*i+1,2*i+3],[2*i,2*i+3,2*i+2]]
        m=mk(V,F,lay);tint(m,c);return m
    o.append(deck(-wd/2+.35,wd/2-.35,0,'none',0xff3558))
    for s in(-1,1):o.append(deck(s*wd/2-(0 if s<0 else .38),s*wd/2+(.38 if s<0 else 0),.09,'none',0xfff1d8))
    V=[];F=[]
    for s in(-1,1):
        b=len(V)
        for z,y in prof:V+=[(s*wd/2,y+.09,z),(s*wd/2*.96,-1.2,z)]
        for i in range(n-1):q=[[b+2*i,b+2*i+1,b+2*i+3],[b+2*i,b+2*i+3,b+2*i+2]];F+=[f if s<0 else f[::-1] for f in q]
    m=mk(V,F,'none');tint(m,0xd92f58);o.append(m)
    m=mk([(-wd/2,ht+.09,-ln/2),(wd/2,ht+.09,-ln/2),(-wd/2*.96,-1.2,-ln/2),(wd/2*.96,-1.2,-ln/2)],[[0,1,3],[0,3,2]],'none');tint(m,0xb8224a);o.append(m)
    def yat(z):t=(ln/2-z)/ln;return -.35+(ht+.35)*(t**1.45)
    for c in range(6):
        z0=ln/2-1.9-c*1.4;V=[];F=[]
        for i in range(9):
            x=-2.2+4.4*i/8;zz=z0+abs(x)*.42
            for dz in(0,-.72):zq=zz+dz;V.append((x,yat(zq)+.045,zq))
        for i in range(8):F+=[[2*i,2*i+2,2*i+3],[2*i,2*i+3,2*i+1]]
        m=mk(V,F,'none');m['N'][:]=(0,1,.25);m['L'][:]=14;m['W'][:]=c/6;tint(m,0x2a1230);o.append(m)
    m=join(o);m['N']/=np.linalg.norm(m['N'],axis=1,keepdims=True);K.add('ramp',m,None,len=ln,h=ht,w=wd)

exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'cast.py')).read())
todo=dict(rocks=rocks,foliage=foliage,built=built,cast=cast)
if __name__=='__main__':
    for k,f in todo.items():
        if not only or k in only:f()
    d=[a[1:] for a in sys.argv[1:] if a.startswith('-')];K.save(d[0] if d else os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../public/river'))
