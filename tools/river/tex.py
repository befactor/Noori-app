"""art pack (branch river-art) -> game textures in public/river/tex. usage: tex.py <art dir> <out dir>"""
import sys,os,glob,random,math
from PIL import Image,ImageEnhance,ImageFilter
A,O=sys.argv[1],sys.argv[2];os.makedirs(O,exist_ok=True)
def op(n):return Image.open(f'{A}/{n}.webp')
def fit(im,N=512,pad=6,anchor='c'):
    im=im.convert('RGBA');bb=im.getchannel('A').point(lambda v:255 if v>20 else 0).getbbox();im=im.crop(bb);W=Image.new('RGBA',(N,N),(0,0,0,0));q=im.resize((N-2*pad,N-pad if anchor!='c' else N-2*pad),Image.LANCZOS);W.paste(q,(pad,{'c':pad,'b':pad,'t':0}[anchor]),q);return W
def save(im,n,q=84):im.save(f'{O}/{n}.webp',quality=q,method=6,alpha_quality=90)
have={os.path.basename(f)[:-5] for f in glob.glob(A+'/*.webp')}
for n,a in dict(**{'leaf-a':'c','leaf-b':'c','fern':'b','broad':'b','brom-o':'b','brom-r':'b','grass':'b','palm':'b','vine-a':'t','vine-b':'t','moss':'t','lotus':'c','lily':'c','blossom':'c','autumn':'c','pine':'b','crystal':'b','mushroom':'b','cactus-flower':'b'}).items():
    if n in have:save(fit(op(n),anchor=a),'c-'+n)
for n in have:
    if n.startswith('t-'):save(op(n).convert('RGB').resize((512,512),Image.LANCZOS),n,82)
    if n.startswith('sky-'):save(op(n).convert('RGB').resize((2048,1024),Image.LANCZOS),n,80)
    if n.startswith('far-'):save(op(n).convert('RGBA').resize((2048,768),Image.LANCZOS),n,82)
# dense canopy cards: many small clumps, dark behind, bright in front
def canopy(src,name,seed):
    r=random.Random(seed);W=Image.new('RGBA',(1024,1024),(0,0,0,0));sub=[(512+(r.random()-.5)*150,540,250)]+[(512+math.cos(a)*(250+60*r.random()),520+math.sin(a)*(215+70*r.random()),95+75*r.random()) for a in [i*.698+r.random()*.4 for i in range(9)]]
    its=[]
    for (cx,cy,cr) in sub:
        for i in range(int(cr*cr/900)+7):
            a=r.random()*6.283;d=math.sqrt(r.random())*cr;x=cx+math.cos(a)*d;y=cy+math.sin(a)*d*.85;up=(cy-y)/cr;its.append((up*.5+r.random()*.9,x,y,up))
    its.sort()
    for k,(o,x,y,up) in enumerate(its):
        s=int(1024*(.10+.075*r.random()));im=src[0 if r.random()<.85 else -1].resize((s,s),Image.LANCZOS).rotate(r.random()*90-45,Image.BICUBIC,expand=True)
        b=(.34+.58*k/len(its))*(1.+.28*up)*(1.18-.42*y/1024)*(.88+.24*r.random());rgb=ImageEnhance.Brightness(im.convert('RGB')).enhance(max(.16,b*1.25));im2=Image.merge('RGBA',(*rgb.split(),im.getchannel('A')));X=int(x-im.width/2);Y=int(y-im.height/2)
        if X>=0 and Y>=0 and X+im.width<1024 and Y+im.height<1024:W.alpha_composite(im2,(X,Y))
    save(fit(W,512,3),name)
if 'leaf-b' in have:canopy([fit(op('leaf-b')),fit(op('leaf-a'))],'c-canopy',4)
if 'blossom' in have:canopy([fit(op('blossom'))],'c-canopy-p',5)
if 'autumn' in have:canopy([fit(op('autumn'))],'c-canopy-a',6)
