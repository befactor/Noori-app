from sheet3 import *
im=Image.open('/tmp/hf/G.png').convert('RGB')
sets=[(207,'7'),(567,'8'),(929,'9'),(1286,'10')]
for i,(cx,n) in enumerate(sets):
    c=fig(im,int(cx*2720/1500)-13,int(68*2720/1500));o,a=key(c);c=o
    fg=(a>.02)
    # only this figure
    body=big(nd.binary_erosion(fg,iterations=3),1);body=nd.binary_dilation(body,iterations=4)&fg
    sk=skin(c)&(c[...,0]-c[...,2]>60)
    neck=nd.binary_dilation(big(sk&(Y>300)&(Y<440)&(abs(X-410)<75),1),iterations=1)&(Y<450)
    hz=(Y>610)&(Y<780)&((X<275)|(X>545))
    hands=nd.binary_dilation(big(sk&hz&(X<400),1)|big(sk&hz&(X>400),1),iterations=2)
    legs=(Y>1000)&(abs(X-410)<110)
    print(n,'neck',neck.sum(),'hands',hands.sum())
    np.savez_compressed('/tmp/cut/g%s.npz'%n,c=c.astype('uint8'),a=a,body=body,neck=neck,hands=hands,sk=sk)
    v=np.where(body[...,None],c,255).astype('uint8');v[neck]=[255,0,0];v[hands]=[0,0,255]
    Image.fromarray(v).save('/tmp/cut/v%s.png'%n)
