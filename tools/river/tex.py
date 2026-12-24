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
    r=random.Random(seed);W=Image.new('RGBA',(1024,1024),(0,0,0,0));n=95
    for i in range(n):
        t=i/n;a=r.random()*6.283;d=math.sqrt(r.random())*(.40-.10*t);x=512+math.cos(a)*d*1024;y=512+math.sin(a)*d*930+(40-100*t);s=int(1024*(.15+.10*r.random()))
        im=src[0 if r.random()<.72 else -1].resize((s,s),Image.LANCZOS).rotate(r.random()*70-35,Image.BICUBIC,expand=True)
        k=(.36+.62*t)*(1.08-.5*(y/1024));rgb=ImageEnhance.Brightness(im.convert('RGB')).enhance(max(.18,k*1.15));im2=Image.merge('RGBA',(*rgb.split(),im.getchannel('A')));W.alpha_composite(im2,(max(0,int(x-im.width/2)),max(0,int(y-im.height/2)))) if x+im.width/2<1024 and y+im.height/2<1024 else None
    save(fit(W,512,3),name)
if 'leaf-b' in have:canopy([fit(op('leaf-b')),fit(op('leaf-a'))],'c-canopy',4)
if 'blossom' in have:canopy([fit(op('blossom'))],'c-canopy-p',5)
if 'autumn' in have:canopy([fit(op('autumn'))],'c-canopy-a',6)
