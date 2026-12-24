# ---------- characters ----------
FUR=0xf6b25e;FUR2=0xe08a3c;CREAM=0xfff0d6;INK=0x2a1a16;RED=0xe8283c;TEAL=0x19a7b5;NAVY=0x1d4a86;PEACH=0xf59a86
def cast():
    # Funk after ChatGPT's concept sheet: small sandy fennec, huge ears, red scarf, blue trainers. faces -z
    F0,F1,F2,CR=0xf2b66a,0xd98f45,0xb9713a,0xfff3df;SH_,SW=0x2456b8,0xffffff
    def fluff(k,f=9.):return lambda P:-np.abs(vnoise(P*np.array([f,f*.45,f]),3))*k
    t=sculpt([(ell((0,.24,.01),(.215,.27,.20)),F0),(ell((0,.44,0),(.185,.23,.17)),F0,.08),(ell((0,.30,-.11),(.15,.30,.12)),CR,.06),(ell((0,.08,.02),(.225,.19,.21)),F0,.08)],((-.4,-.2,-.4),(.4,.85,.4)),.02,.05,1900,fluff(.03))
    K.add('f_torso',bake_ao(t,.5,30,.7))
    hp=[(ell((0,.27,0),(.345,.29,.30)),F0),(ell((0,.18,-.18),(.25,.18,.2)),CR,.08),(ell((0,.17,-.35),(.12,.09,.13)),CR,.06),(ell((0,.215,-.47),(.05,.038,.038)),INK,.012)]
    for s in(-1,1):
        ro=rot(0,s*-.30,s*-.50)
        hp+=[(ell((s*.40,.66,.03),(.205,.42,.07),ro),F0,.09),(ell((s*.405,.65,-.045),(.135,.33,.05),ro),0xf7b0a0,.02,'paint'),(ell((s*.60,1.02,.03),(.10,.13,.08),ro),F1,.07,'paint'),
             (cap((s*.29,.17,.02),(s*.45,.09,.05),.10,.02),CR,.07),(cap((s*.28,.27,.05),(s*.44,.24,.10),.09,.02),F0,.07),
             (ell((s*.135,.31,-.285),(.066,.09,.05)),INK,.012),(ell((s*.112,.35,-.335),(.024,.028,.02)),0xffffff,.008),(ell((s*.24,.17,-.24),(.06,.035,.05)),0xffa48c,.02,'paint')]
    for x,z,h_ in((0,-.02,.17),(-.07,.06,.12),(.08,.05,.13),(.02,.12,.10),(-.03,-.12,.10)):hp.append((cap((x*.6,.50,z*.6),(x*1.5,.52+h_,z+.05),.075,.012),F0 if h_<.13 else 0xffd08a,.05))
    h=sculpt(hp,((-.95,-.1,-.62),(.95,1.25,.45)),.022,.05,5200,fluff(.022,8));h['C'][:,:3]*=(.93+.10*vnoise(h['V']*np.array([16,6,16]),5))[:,None];K.add('f_head',bake_ao(h,.5,30,.6))
    for s,nm in((-1,'f_armL'),(1,'f_armR')):
        a=sculpt([(cap((0,0,0),(s*.02,-.19,0),.082,.07),F0),(cap((s*.02,-.19,0),(0,-.34,-.05),.066,.058),F0),(ell((0,-.40,-.06),(.078,.082,.078)),F0,.03),(ell((0,-.45,-.09),(.05,.03,.045)),F1,.02)],((-.2,-.56,-.22),(.2,.16,.2)),.016,.04,650,fluff(.012,12));K.add(nm,bake_ao(a,.3,20,.5))
        l=sculpt([(ell((0,-.08,0),(.135,.19,.15)),F0),(cap((0,-.18,-.02),(0,-.34,0),.085,.065),F0,.04),(ell((0,-.405,-.055),(.095,.07,.165)),SH_,.015),(rbox((0,-.462,-.055),(.098,.022,.172),.02),SW,.008),(cap((-.06,-.35,-.12),(.06,-.35,-.12),.016),SW,.006),(cap((-.055,-.37,-.165),(.055,-.37,-.165),.014),SW,.006),(ell((0,-.36,.02),(.082,.03,.09)),SW,.01)],((-.22,-.52,-.28),(.22,.16,.22)),.014,.04,950);K.add('f_leg'+('L' if s<0 else 'R'),bake_ao(l,.3,20,.5))
    tl=sculpt([(cap((0,0,0),(0,.04,.2),.065,.11),F0),(ell((0,.12,.36),(.17,.17,.25),rot(-.45)),F0,.12),(ell((0,.32,.56),(.205,.24,.22),rot(-.4)),F0,.14),(ell((0,.58,.62),(.165,.23,.17)),CR,.12),(cap((0,.7,.62),(0,.92,.56),.11,.02),CR,.08)],((-.34,-.2,-.12),(.34,1.05,1.0)),.024,.1,1100,fluff(.05,8))
    tl['W']=np.clip(tl['V'][:,2]*.7+tl['V'][:,1]*.4,0,1);K.add('f_tail',bake_ao(tl,.4,24,.5))
    V=[];F=[];
    for i in range(9):
        for sx in(-1,1):V.append((sx*(.05+.10*i/8-.03*(i==8)),-.02,.095*i))
    for i in range(8):F+=[[2*i,2*i+1,2*i+3],[2*i,2*i+3,2*i+2]]
    F+=[f[::-1] for f in F];m=mk(V,F,12);m['N'][:]=(0,1,0);tint(m,RED);m['C'][:,:3]*=np.array([1-.18*(i%2) for i in range(9) for _ in (0,1)])[:,None];m['W']=np.array([v[2]/.8 for v in V]);K.add('f_scarf',m)
    # surfboard, nose lifted
    def bd(P):
        q=P.copy();t=q[...,2];q[...,1]=q[...,1]-.16*np.clip((-t-.35)/.85,0,1)**2;w=.33*np.clip(1-np.abs((t-.08)/1.28)**2.6,0.0001,1)**.5
        return np.maximum(np.sqrt((q[...,0]/np.maximum(w,.02))**2+(q[...,1]/.062)**2)-1,-.9)*.055
    def edge(P):
        t=P[...,2];w=.33*np.clip(1-np.abs((t-.08)/1.28)**2.6,0.0001,1)**.5;return np.abs(np.abs(P[...,0])-(w-.052))-.011
    b=sculpt([(bd,0xe8202f),(edge,0xffefd2,.010,'paint'),(lambda P:np.abs(P[...,0])-.010,0xffefd2,.010,'paint'),(lambda P:P[...,1]+.02+.0*P[...,0]-.16*np.clip((-P[...,2]-.35)/.85,0,1)**2,0xfff6e8,.02,'paint')],((-.42,-.14,-1.4),(.42,.3,1.4)),.018,.02,1700);K.add('f_board',bake_ao(b,.3,16,.4))
    sc=sculpt([(ell((0,0,0),(.235,.085,.215)),RED),(ell((0,.045,0),(.205,.07,.19)),0xff4452,.03),(ell((0,-.02,.20),(.075,.07,.06)),RED,.02),(cap((0,0,-.12),(0,-.17,-.15),.12,.02),RED,.05)],((-.32,-.26,-.32),(.32,.2,.34)),.018,.03,700);K.add('f_collar',bake_ao(sc,.3,20,.6))
    # glider: span 5.6, sail with ribs, frame and grip bar. origin at the grip
    o=[];A=np.array([0,1.75,-1.25]);B=np.array([0,1.5,1.0]);n=10
    for s in(-1,1):
        T=np.array([s*3.3,1.15,.65]);V=[];F=[]
        for i in range(n+1):
            u=i/n;le=A+(T-A)*u;te=B+(T-B)*u+np.array([0,0,-.42*math.sin(u*P_)])
            for j in range(5):
                v=j/4;p=le+(te-le)*v;p=p+np.array([0,.26*math.sin(v*P_)*math.sin((u*.8+.1)*P_),0]);V.append(p)
        for i in range(n):
            for j in range(4):a=i*5+j;f=[[a,a+1,a+6],[a,a+6,a+5]];F+=f if s>0 else [q[::-1] for q in f]
        m=mk(V,F,'none');V=np.array(V)
        for vi in range(len(V)):
            i=vi//5;j=vi%5;m['C'][vi,:3]=hexc(0xffd02e if i in(7,9) else 0xff7a1a);
            if j==4:m['C'][vi,:3]=hexc(0xfff0d0)
        m2={k:v.copy() for k,v in m.items()};m2['F']=m2['F'][:,::-1];m2['N']=-m2['N'];m2['V']=m2['V']-np.array([0,.015,0]);m2['C'][:,:3]*=.8;o+=[m,m2,tube([A,(A+T)/2,T],.055,6,'none',0xd9551e),tube([B+np.array([0,.02,0]),T],.03,5,'none',0xd9551e)]
        o+=[tube([(s*.42,.02,-.05),(s*.36,1.55,-.15)],.04,6,'none',0xd9551e),tube([(s*.42,.02,-.05),(s*1.7,1.42,0)],.02,4,'none',0xc9b38c)]
    o+=[tube([A,(0,1.72,-.2),B],.05,6,'none',0xd9551e),tube([(-.62,.02,-.05),(.62,.02,-.05)],.045,7,'none',0x3a2a2a)]
    st=star8(.42);V=[(x_,0,z_) for x_,z_ in st]+[(0,.02,0)];F=[[16,(i+1)%16,i] for i in range(16)];m=mk(V,F,'none');tint(m,0x19a7b5);m['N'][:]=(0,1,0);o.append(xf(m,(0,1.86,-.05),rot(.1)))
    K.add('glider',join(o))
    animals()
def animals():
    G1,G2,G3=0x4f9a35,0x86c552,0xe6e2a8
    # crocodile: only what shows above the water. faces -z, length 5
    p=[(ell((0,-.02,.4),(.62,.34,1.5)),G1),(ell((0,.02,-1.25),(.42,.26,.62)),G1,.2),(rbox((0,.0,-2.05),(.33,.16,.72),.15),G1,.18),(rbox((0,-.12,-2.1),(.35,.07,.74),.06),0xd9dd9a,.05),(cap((0,.0,1.7),(.25,-.05,3.0),.26,.06),G1,.25)]
    for s in(-1,1):p+=[(ell((s*.22,.32,-1.32),(.19,.21,.19)),G1,.06),(ell((s*.235,.36,-1.45),(.125,.14,.09)),0xffffff,.01),(ell((s*.225,.365,-1.525),(.07,.09,.04)),INK,.008),(ell((s*.205,.40,-1.56),(.022,.026,.015)),0xffffff,.004),(ell((s*.12,.13,-2.75),(.07,.05,.07)),G2,.04)]
    for i in range(9):p.append((ell((0,.33-.03*abs(i-3),-.55+i*.3),(.07,.13,.1)),0x2f7a30,.05))
    K.add('croc',bake_ao(sculpt(p,((-.8,-.45,-3),(.8,.6,3.2)),.05,.1,1800),.5,24,.8,ground=-.05))
    # monkey sitting, faces +z
    BR,TA=0x8a5232,0xf3c99a
    p=[(ell((0,.38,0),(.26,.36,.23)),BR),(ell((0,.36,.1),(.18,.27,.16)),TA,.04),(ell((0,.95,0),(.31,.29,.27)),BR,.05),(ell((-.1,.98,.17),(.13,.14,.12)),TA,.03),(ell((.1,.98,.17),(.13,.14,.12)),TA,.03),(ell((0,.86,.22),(.17,.12,.12)),TA,.04)]
    for s in(-1,1):p+=[(ell((s*.33,.97,0),(.1,.12,.05)),TA,.03),(ell((s*.1,1.0,.285),(.042,.055,.03)),INK,.008),(ell((s*.09,1.02,.31),(.014,.016,.012)),0xffffff,.004),(cap((s*.2,.55,0),(s*.38,.3,.15),.075),BR,.04),(cap((s*.38,.3,.15),(s*.25,.12,.32),.065),BR,.04),(cap((s*.15,.12,.05),(s*.3,.08,.32),.1,.07),BR,.05),(ell((s*.3,.05,.4),(.08,.05,.12)),TA,.03)]
    p.append((cap((0,.1,-.15),(.3,.02,-.5),.05),BR,.04));p.append((cap((.3,.02,-.5),(.5,.4,-.6),.045),BR,.04))
    K.add('monkey',bake_ao(sculpt(p,((-.6,-.08,-.75),(.65,1.35,.6)),.026,.04,2000),.4,24,.7))
    # parrot: body + wings; W on wings drives the flap. faces -z
    def bird(nm,c1,c2,c3,beak,L_=1.,neck=0,leg=0):
        p=[(ell((0,0,0),(.16,.17,.36),rot(.1)),c1),(ell((0,.12+neck*.35,-.34-neck*.35),(.135,.135,.15)),c1,.07),(ell((0,-.05,-.12),(.13,.13,.22)),c3,.05),(cap((0,0,.3),(0,-.03,.3+.75*L_),.09,.03),c2,.07)]
        if neck:p.append((cap((0,.05,-.25),(0,.12+neck*.35,-.34-neck*.35),.07),c1,.06))
        p.append((cap((0,.11+neck*.35,-.44-neck*.35),(0,.05+neck*.33,-.52-neck*.62),.05,.015),beak,.015))
        for s in(-1,1):p.append((ell((s*.1,.16+neck*.35,-.40-neck*.35),(.03,.035,.03)),INK,.006))
        if leg:
            for s in(-1,1):p.append((cap((s*.05,-.05,.25),(s*.05,-.08,1.0),.02),beak,.02))
        b=sculpt(p,((-.35,-.3,-1.25),(.35,.62,1.25)),.03,.05,700);bake_ao(b,.3,16,.4);o=[b]
        for s in(-1,1):
            V=[];F=[];C=[]
            for i in range(7):
                u=i/6;x=s*(.1+1.15*u);ch=.42*(1-u**2.2)+.05
                for j,(z,c) in enumerate(((-.16+.18*u,c1),(-.16+.18*u+ch*.5,c1 if u<.5 else c2),(-.16+.3*u+ch,c2))):V.append((x,.06-.03*j,z));C.append(hexc(c))
            for i in range(6):
                for j in range(2):a=i*3+j;f=[[a,a+1,a+4],[a,a+4,a+3]];F+=f if s>0 else [q[::-1] for q in f]
            F+=[q[::-1] for q in F];m=mk(V,F,'none');m['N'][:]=(0,1,0);m['C'][:,:3]=np.array(C);m['W']=np.array([abs(v[0])/1.25 for v in V]);o.append(m)
        K.add(nm,join(o))
    bird('parrot',0x1f7fe0,0x123f9e,0xffc62e,0x2a2a33);bird('parrotr',0xe8322e,0x1c62c9,0xffb52e,0xf3e3c0);bird('heron',0xffffff,0xd6dee8,0xffffff,0xf0a030,.35,1,1)
    # turtle, wide friendly back
    SH=0x9a5a30
    p=[(ell((0,0,0),(1.5,.85,1.75)),SH),(ell((0,.05,-2.05),(.5,.42,.55)),0x9ccf7a,.15),(cap((0,-.1,-1.4),(0,0,-1.9),.3),0x9ccf7a,.12)]
    for s in(-1,1):p+=[(ell((s*1.55,-.25,-.95),(.85,.13,.42),rot(0,s*.5)),0x9ccf7a,.1),(ell((s*1.3,-.25,1.2),(.55,.12,.35),rot(0,-s*.5)),0x9ccf7a,.1),(ell((s*.30,.24,-2.38),(.15,.17,.12)),0xffffff,.02),(ell((s*.29,.25,-2.47),(.085,.11,.06)),INK,.012)]
    for x,z in((0,0),(0,.95),(0,-.95),(.8,.5),(-.8,.5),(.8,-.5),(-.8,-.5)):p.append((ell((x,.78-(x*x+z*z)*.24,z),(.36,.14,.36)),0xc98240,.06))
    K.add('turtle',bake_ao(sculpt(p,((-2.6,-.7,-2.8),(2.6,1.1,2.1)),.07,.12,2200),.7,24,.8))
    # snake head, cute. faces -z
    p=[(ell((0,0,0),(.42,.3,.55)),0x7fbf3f),(ell((0,-.05,-.35),(.34,.2,.35)),0x9bd455,.1)]
    for s in(-1,1):p+=[(ell((s*.24,.23,-.2),(.13,.14,.13)),0x7fbf3f,.05),(ell((s*.265,.26,-.28),(.08,.09,.06)),0xffffff,.01),(ell((s*.27,.265,-.33),(.045,.06,.03)),INK,.008)]
    K.add('snakehead',bake_ao(sculpt(p,((-.6,-.4,-.9),(.6,.5,.7)),.035,.06,800),.4,20,.7))
    # golden hoop with eight star gems
    o=[tube([(math.cos(a)*2.1,math.sin(a)*2.1,0) for a in np.linspace(0,2*P_,49)],.13,8,'none',0xffc531,capd=False)]
    for i in range(8):
        a=i/8*2*P_;st=star8(.34);V=[(x_,y_,.12) for x_,y_ in st]+[(x_,y_,-.12) for x_,y_ in st]+[(0,0,.2),(0,0,-.2)];F=[]
        for k in range(16):F+=[[32,k,(k+1)%16],[33,(k+1)%16+16,k+16],[k,k+16,(k+1)%16+16],[k,(k+1)%16+16,(k+1)%16]]
        m=autosmooth(mk(V,F,'none'),30);tint(m,0x35d0d8 if i%2 else 0xfff1c0);o.append(xf(m,(math.cos(a)*2.1,math.sin(a)*2.1,0)))
    K.add('hoop',join(o))
    # apple and pearl-shell reward
    p=[(ell((-.05,0,0),(.33,.36,.34)),0xffb81f),(ell((.05,0,0),(.33,.36,.34)),0xffb81f,.05),(cap((0,.28,0),(.05,.52,0),.035),0x7a4228,.02),(ell((.17,.47,0),(.17,.05,.09),rot(0,0,.4)),0x7fd04a,.02)]
    K.add('apple',sculpt(p+[(ell((0,.42,0),(.12,.1,.12)),None,.06,'sub')],((-.5,-.5,-.5),(.5,.65,.5)),.035,.05,420))
