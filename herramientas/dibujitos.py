# Lo que trae Luka, rayado como con lapiz.
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','texturas'); r=np.random.default_rng(8); N=768
def raya(d,P,w=9,n=2):
    P=np.array(P,float)
    for k in range(n):
        L=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; t=np.linspace(0,L[-1],max(8,int(L[-1]/9))); q=np.stack([np.interp(t,L,P[:,i]) for i in(0,1)],1); j=np.stack([gaussian_filter(r.normal(size=len(t)),6)*17 for _ in(0,1)],1); q=q+j+r.normal(size=2)*3
        for a,b in zip(q[:-1],q[1:]): z=w*r.uniform(.75,1.15)/2; d.line([tuple(a),tuple(b)],fill=int(r.uniform(190,255)),width=int(z*2)); d.ellipse((b[0]-z,b[1]-z,b[0]+z,b[1]+z),fill=230)
def ova(cx,cy,a,b,i=0,f=6.6,g=0): t=np.linspace(i,f,60); x,y=a*np.cos(t),b*np.sin(t); return [(cx+u*np.cos(g)-v*np.sin(g),cy+u*np.sin(g)+v*np.cos(g)) for u,v in zip(x,y)]
def raye(d,cx,cy,a,b,m,paso=26):
    for o in np.arange(-a,a,paso): h=b*np.sqrt(max(0,1-(o/a)**2)); raya(d,[(cx+o-h*.35,cy+h*.9),(cx+o+h*.35,cy-h*.9)],5,1)
def hoja(n,f):
    i=Image.new('L',(N,N),0); f(ImageDraw.Draw(i)); a=np.asarray(i.filter(ImageFilter.GaussianBlur(1.6)))/255.
    g=gaussian_filter(r.normal(size=(N,N)),1.3); g=(g-g.min())/(g.max()-g.min()); a=a*np.clip(.30+1.35*g,0,1)
    o=np.ones((N,N,4)); o[...,3]=a; Image.fromarray((o*255).astype('uint8'),'RGBA').resize((192,192),1).save(f'{D}/trae_{n}.png'); print(n)
def llave(d):
    raya(d,ova(210,250,110,96,g=.7)); raya(d,ova(210,250,58,48,g=.7),7)
    raya(d,[(285,335),(590,640)],10); raya(d,[(315,305),(618,612),(590,640)],10); raya(d,[(520,520),(585,455),(622,492),(560,556)],9); raya(d,[(590,590),(640,540),(668,568),(618,614)],9)
def antena(d):
    raya(d,[(110,660),(330,440)],20,2); raya(d,[(330,440),(500,270)],13,2); raya(d,[(500,270),(640,130)],7,2); raya(d,ova(655,113,20,20),10); raya(d,ova(105,668,34,26,g=-.8),9); raya(d,[(318,424),(345,452)],9); raya(d,[(488,258),(514,284)],8)
def oso(d):
    for s in(-1,1): raya(d,ova(384+s*108,130,48,46)); raya(d,ova(384+s*44,232,9,11),13,1); raya(d,ova(384+s*170,470,44,96,g=s*-.6)); raya(d,ova(384+s*100,672,66,52))
    raya(d,ova(384,226,138,116)); raya(d,ova(384,490,140,164)); raya(d,ova(384,268,48,34),7); raya(d,ova(384,252,14,9),12,1); raya(d,[(384,262),(384,284),(360,296)],6,1); raye(d,384,520,96,104,0)
hoja('llave',llave); hoja('antena',antena); hoja('oso',oso)
