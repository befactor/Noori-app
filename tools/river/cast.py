# ---------- characters ----------
FUR=0xf6b25e;FUR2=0xe08a3c;CREAM=0xfff0d6;INK=0x2a1a16;RED=0xe8283c;TEAL=0x19a7b5;NAVY=0x1d4a86;PEACH=0xf59a86
def cast():
    # Funk faces -z. pivots: torso at hips, head at neck, limbs at joint
    t=sculpt([(ell((0,.3,0),(.235,.36,.205)),FUR),(ell((0,.3,-.09),(.17,.30,.15)),CREAM,.05),
        (ell((0,.36,0),(.262,.27,.235)),TEAL,.03),(cap((-.12,.6,.02),(-.13,.2,.19),.045),0xffd24a,.02,'paint'),(cap((.12,.6,.02),(.13,.2,.19),.045),0xffd24a,.02,'paint'),
        (rbox((0,.30,.235),(.10,.10,.03),.02),0xffd24a,.015),(ell((0,.06,0),(.25,.17,.225)),NAVY,.03),
        (cap((-.09,.665,.03),(.09,.665,.03),.14),RED,.04),(ell((0,.66,0),(.215,.085,.20)),RED,.03)],((-.42,-.2,-.42),(.42,.9,.42)),.02,.05,2600)
    K.add('f_torso',bake_ao(t,.5,30,.8))
    hp=[(ell((0,.30,0),(.345,.315,.315)),FUR),(ell((0,.2,-.2),(.24,.18,.2)),CREAM,.08),(ell((0,.19,-.37),(.13,.095,.13)),CREAM,.05),(ell((0,.235,-.49),(.05,.04,.04)),INK,.015)]
    for s in(-1,1):
        ro=rot(0,s*-.25,s*-.42)
        hp+=[(ell((s*.33,.71,.02),(.155,.36,.075),ro),FUR,.07),(ell((s*.33,.69,-.055),(.095,.27,.045),ro),PEACH,.02,'paint'),(ell((s*.455,.98,.02),(.075,.12,.07),ro),0x8a4a2a,.05,'paint'),
             (ell((s*.135,.33,-.30),(.062,.085,.05)),INK,.012),(ell((s*.115,.37,-.345),(.022,.026,.02)),0xffffff,.008),(ell((s*.24,.18,-.25),(.06,.035,.05)),0xff9d86,.02,'paint')]
    # swim-goggle strap round the back, goggles up on the forehead
    hp+=[(lambda P:np.maximum(np.abs((P[...,1]-.44)-(P[...,2])*-.28)-.038,np.abs(ell((0,.30,0),(.36,.33,.33))(P))-.018),0x2456b8,.012)]
    for s in(-1,1):hp+=[(ell((s*.12,.545,-.235),(.095,.07,.05),rot(-.5)),0x2456b8,.01),(ell((s*.12,.56,-.262),(.07,.05,.04),rot(-.5)),0x9be8ff,.008)]
    hp+=[(rbox((0,.375,.335),(.06,.05,.025),.015),0xffffff,.01)]
    h=sculpt(hp,((-.72,-.1,-.62),(.72,1.2,.45)),.02,.05,5200);K.add('f_head',bake_ao(h,.5,30,.7))
    for s,nm in((-1,'f_armL'),(1,'f_armR')):
        a=sculpt([(cap((0,0,0),(s*.03,-.2,0),.078,.068),FUR),(cap((s*.03,-.2,0),(0,-.36,-.05),.064,.058),FUR),(ell((0,-.42,-.06),(.078,.085,.078)),CREAM,.03),(cap((0,.02,0),(s*.01,-.07,0),.095),TEAL,.02)],((-.2,-.56,-.22),(.2,.16,.2)),.016,.04,700);K.add(nm,bake_ao(a,.3,20,.5))
        l=sculpt([(cap((0,0,0),(0,-.2,-.03),.115,.095),NAVY),(cap((0,-.17,-.03),(0,-.36,0),.082,.07),FUR,.02),(ell((0,-.41,-.07),(.09,.06,.15)),0x8a4a2a,.03)],((-.2,-.52,-.28),(.2,.16,.2)),.016,.04,650);K.add('f_leg'+('L' if s<0 else 'R'),bake_ao(l,.3,20,.5))
    tl=sculpt([(cap((0,0,0),(0,.05,.2),.06,.10),FUR),(ell((0,.16,.34),(.15,.15,.22),rot(-.5)),FUR,.1),(ell((0,.36,.5),(.17,.21,.19),rot(-.4)),FUR2,.12),(ell((0,.62,.53),(.12,.19,.13)),CREAM,.1)],((-.3,-.15,-.12),(.3,.95,.85)),.02,.1,900)
    tl['W']=np.clip(tl['V'][:,2]*.8+tl['V'][:,1]*.4,0,1);K.add('f_tail',bake_ao(tl,.4,24,.6))
    V=[];F=[];
    for i in range(9):
        for sx in(-1,1):V.append((sx*(.07+.055*i/8),-.02-.0*i,.10*i))
    for i in range(8):F+=[[2*i,2*i+1,2*i+3],[2*i,2*i+3,2*i+2]]
    F+=[f[::-1] for f in F];m=mk(V,F,'none');m['N'][:]=(0,1,0);tint(m,RED);m['C'][-4:,:3]=hexc(0xffd24a);m['W']=np.array([v[2]/.8 for v in V]);K.add('f_scarf',m)
    # surfboard, nose lifted
    def bd(P):
        q=P.copy();t=q[...,2];q[...,1]=q[...,1]-.16*np.clip((-t-.35)/.85,0,1)**2;w=.33*np.clip(1-np.abs((t-.08)/1.28)**2.6,0.0001,1)**.5
        return np.maximum(np.sqrt((q[...,0]/np.maximum(w,.02))**2+(q[...,1]/.062)**2)-1,-.9)*.055
    b=sculpt([(bd,0xff3d55),(lambda P:np.abs(P[...,0])-.045,0xfff4e0,.012,'paint'),(lambda P:np.abs(np.abs(P[...,2]-.62)-.05)-.028,0xffd24a,.012,'paint'),(lambda P:-(P[...,1]+.02),None,.01,'paint') if False else (lambda P:np.maximum(P[...,2]+.82-.0*P[...,0],-9),0xffd24a,.012,'paint')],((-.42,-.14,-1.4),(.42,.3,1.4)),.02,.02,1300);K.add('f_board',bake_ao(b,.3,16,.4))
    # glider: span 5.6, sail with ribs, frame and grip bar. origin at the grip
    o=[];A=np.array([0,1.75,-1.25]);B=np.array([0,1.5,1.0]);n=10
    for s in(-1,1):
        T=np.array([s*2.9,1.12,.75]);V=[];F=[]
        for i in range(n+1):
            u=i/n;le=A+(T-A)*u;te=B+(T-B)*u+np.array([0,0,-.42*math.sin(u*P_)])
            for j in range(5):
                v=j/4;p=le+(te-le)*v;p=p+np.array([0,.26*math.sin(v*P_)*math.sin((u*.8+.1)*P_),0]);V.append(p)
        for i in range(n):
            for j in range(4):a=i*5+j;f=[[a,a+1,a+6],[a,a+6,a+5]];F+=f if s>0 else [q[::-1] for q in f]
        m=mk(V,F,'none');V=np.array(V)
        for vi in range(len(V)):
            i=vi//5;j=vi%5;m['C'][vi,:3]=hexc(0xffb233 if (i//2)%2==0 else 0xff9120);
            if j==4:m['C'][vi,:3]=hexc(0xfff0d0)
        m2={k:v.copy() for k,v in m.items()};m2['F']=m2['F'][:,::-1];m2['N']=-m2['N'];m2['V']=m2['V']-np.array([0,.015,0]);m2['C'][:,:3]*=.8;o+=[m,m2,tube([A,(A+T)/2,T],.055,6,'none',0xd9551e),tube([B+np.array([0,.02,0]),T],.03,5,'none',0xd9551e)]
        o+=[tube([(s*.42,.02,-.05),(s*.36,1.55,-.15)],.04,6,'none',0xd9551e),tube([(s*.42,.02,-.05),(s*1.7,1.42,0)],.02,4,'none',0xc9b38c)]
    o+=[tube([A,(0,1.72,-.2),B],.05,6,'none',0xd9551e),tube([(-.62,.02,-.05),(.62,.02,-.05)],.045,7,'none',0x3a2a2a)]
    st=star8(.42);V=[(x_,0,z_) for x_,z_ in st]+[(0,.02,0)];F=[[16,(i+1)%16,i] for i in range(16)];m=mk(V,F,'none');tint(m,0x19a7b5);m['N'][:]=(0,1,0);o.append(xf(m,(0,1.86,-.05),rot(.1)))
    K.add('glider',join(o))
    animals()
def animals():
    G1,G2,G3=0x5f8f3c,0x86b552,0xe6e2a8
    # crocodile: only what shows above the water. faces -z, length 5
    p=[(ell((0,-.02,.4),(.62,.34,1.5)),G1),(ell((0,.02,-1.25),(.42,.26,.62)),G1,.2),(rbox((0,-.02,-2.1),(.26,.13,.75),.12),G2,.15),(cap((0,.0,1.7),(.25,-.05,3.0),.26,.06),G1,.25)]
    for s in(-1,1):p+=[(ell((s*.22,.24,-1.35),(.13,.14,.14)),G2,.05),(ell((s*.245,.29,-1.45),(.075,.08,.06)),0xffffff,.01),(ell((s*.25,.295,-1.505),(.04,.05,.03)),INK,.008),(ell((s*.12,.13,-2.75),(.07,.05,.07)),G2,.04)]
    for i in range(9):p.append((ell((0,.33-.03*abs(i-3),-.55+i*.3),(.07,.13,.1)),0x47722e,.05))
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
    SH=0x4d8a4a
    p=[(ell((0,0,0),(1.5,.85,1.75)),SH),(ell((0,.05,-2.05),(.5,.42,.55)),0x9ccf7a,.15),(cap((0,-.1,-1.4),(0,0,-1.9),.3),0x9ccf7a,.12)]
    for s in(-1,1):p+=[(ell((s*1.55,-.25,-.95),(.85,.13,.42),rot(0,s*.5)),0x9ccf7a,.1),(ell((s*1.3,-.25,1.2),(.55,.12,.35),rot(0,-s*.5)),0x9ccf7a,.1),(ell((s*.33,.2,-2.35),(.1,.12,.09)),INK,.01),(ell((s*.31,.25,-2.42),(.035,.04,.03)),0xffffff,.006)]
    for x,z in((0,0),(0,.95),(0,-.95),(.8,.5),(-.8,.5),(.8,-.5),(-.8,-.5)):p.append((ell((x,.78-(x*x+z*z)*.24,z),(.36,.14,.36)),0x7fb95e,.06))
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
