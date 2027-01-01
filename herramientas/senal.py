# La senal: un circulo con una gota, rayado a mano. Sale en la tele y, chiquita, en la pared del bano.
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','texturas'); r=np.random.default_rng(251); N=1024
i=Image.new('L',(N,N),0); d=ImageDraw.Draw(i)
def raya(P,w,n=2,suelta=16):
    P=np.array(P,float)
    for k in range(n):
        L=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; t=np.linspace(0,L[-1],int(L[-1]/7)); q=np.stack([np.interp(t,L,P[:,j]) for j in(0,1)],1)
        q+=np.stack([gaussian_filter(r.normal(size=len(t)),9)*suelta*2.2 for _ in(0,1)],1)+r.normal(size=2)*suelta*.45
        g=w*(1+.35*gaussian_filter(r.normal(size=len(t)),5)*3)*np.clip(np.minimum(np.arange(len(t))/9+.35,(len(t)-np.arange(len(t)))/14+.15),0,1)
        for (x,y),z in zip(q,g): z=max(z,2)/2; d.ellipse((x-z,y-z,x+z,y+z),fill=int(r.uniform(205,255)))
t=np.linspace(-1.9,4.75,150); raya(np.c_[512+372*np.cos(t),512+366*np.sin(t)],15,1,20)
for k in range(4): a0=r.uniform(-2.6,3.6); t=np.linspace(a0,a0+r.uniform(3.6,6.9),150); raya(np.c_[512+r.normal(0,9)+(372+r.normal(0,11))*np.cos(t),512+r.normal(0,9)+(366+r.normal(0,11))*np.sin(t)],15,1,17)
t=np.linspace(0,1,90); a=np.pi*(-.5+2*t)   # la gota: punta arriba, panza abajo
gx=np.cos(a+np.pi/2+np.pi/2)*0; u=np.linspace(0,2*np.pi,120); X=150*np.sin(u)*np.sin(u/2)**1.5; Y=-210*np.cos(u)
for k in range(5): z=slice(r.integers(0,16),120-r.integers(0,16)); raya(np.c_[512-X*r.uniform(.94,1.07)+r.normal(0,6),530+Y*r.uniform(.95,1.05)+r.normal(0,7)][z],15,1,9)
g=gaussian_filter(r.normal(size=(N,N)),3); g=(g-g.min())/(g.max()-g.min()); f=gaussian_filter(r.normal(size=(N,N)),(1,14)); f/=f.std()
m=np.asarray(i.filter(ImageFilter.GaussianBlur(2.2)))/255.; m=m*np.clip(.15+1.75*g,0,1)*np.clip(1.15+.16*f,0,1)
o=np.ones((N,N,4)); o[...,3]=np.clip(m,0,1); Image.fromarray((o*255).astype('uint8'),'RGBA').resize((256,256),Image.LANCZOS).save(f'{D}/senal.png')
