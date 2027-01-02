# Lists the evening art that is present and measures the garments of "My room": python3 tools/assets.py
import glob, os, json
from PIL import Image
d='public/img/r/'
have=[os.path.basename(f)[:-5] for f in sorted(glob.glob(d+'*.webp')) if os.path.basename(f).split('-')[0] in ('ic','cv','gr','rt','rm','ed','ps','ho','cs','tf','ui','dy','bo','br','ty','gd','pl','st','sc','pf','pt','pz') or os.path.basename(f)[:6] in ('hb-sew','hb-coo','hb-gar','hb-poo','hb-rea')]
bb={}
for h in have:
    if h[:3] in ('gr-','bo-') and h[4:].isdigit():
        im=Image.open(d+h+'.webp').convert('RGBA'); b=im.getchannel('A').point(lambda a:255 if a>40 else 0).getbbox()
        if im.size!=(800,1200): print('SIZE',h,im.size)
        bb[('B' if h[0]=='b' else '')+h[3:]]=[round(b[0]/8),round(b[1]/12),round((b[2]-b[0])/8),round((b[3]-b[1])/12)]
open('public/have.js','w').write('/* made by tools/assets.py */\nwindow.RB_HAVE="'+' '.join(have)+'";window.ROOM_BB='+json.dumps(bb,separators=(',',':'))+';\n')
print(len(have),'pictures')
