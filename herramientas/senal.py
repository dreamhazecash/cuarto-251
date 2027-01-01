# La senal: pocas rayas, como hechas con la una. Sale en la tele y, chiquita, en la pared del bano.
# Es inventada, no es copia de ningun simbolo de verdad.
import numpy as np, os, sys
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
D=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','texturas'); r=np.random.default_rng(13); N=1024
i=Image.new('L',(N,N),0); d=ImageDraw.Draw(i)
def raya(P,w,n=2,suelta=11,pico=True):
    P=np.array(P,float)
    if n>1: w*=.72; n+=2
    if len(P)>2:   # curva suave que pasa por los puntos
        q=[]; E=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]])
        for a,b,c,e in zip(E,E[1:],E[2:],E[3:]):
            t=np.linspace(0,1,30)[:,None]; q.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t**2+(3*b-a-3*c+e)*t**3))
        P=np.vstack(q)
    for k in range(n):
        L=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; L+=np.arange(len(L))*1e-6; m=max(int(L[-1]/4),6); t=np.linspace(0,L[-1],m)
        q=np.stack([np.interp(t,L,P[:,j]) for j in(0,1)],1)+np.stack([gaussian_filter(r.normal(size=m),12)*suelta*2.4 for _ in(0,1)],1)+r.normal(size=2)*suelta*.5
        u=np.linspace(0,1,m); g=w*(1+.9*gaussian_filter(r.normal(size=m),7))*(np.clip(u/.10,.25,1)*np.clip((1-u)/.45,.10,1) if pico else 1)
        if r.random()<.5 and n>1: g=g[::-1]
        for (x,y),z in zip(q,g): z=max(z,2.4)/2; d.ellipse((x-z,y-z,x+z,y+z),fill=int(r.uniform(205,255)))
def gota(x,y,l): raya([(x,y),(x+r.normal(0,3),y+l*.5),(x+r.normal(0,4),y+l)],12,1,1.5,False); d.ellipse((x-10,y+l-11,x+10,y+l+17),fill=240)
# dos cuernos disparejos, la espina en garfio y una tachadura
raya([(520,250),(508,480),(522,720),(566,890),(668,900),(700,812)],36,3)
raya([(514,500),(352,462),(238,330),(262,140)],34,3); raya([(516,520),(660,470),(778,350),(762,196)],34,3)
raya([(300,690),(520,655),(742,700)],28,3)
gota(300,690,130); gota(742,700,90)
g=gaussian_filter(r.normal(size=(N,N)),3); g=(g-g.min())/(g.max()-g.min()); f=gaussian_filter(r.normal(size=(N,N)),(1,14)); f/=f.std()
m=np.asarray(i.filter(ImageFilter.GaussianBlur(1.6)))/255.; m=m*np.clip(.30+1.65*g,0,1)*np.clip(1.15+.14*f,0,1)
o=np.ones((N,N,4)); o[...,3]=np.clip(m,0,1); Image.fromarray((o*255).astype('uint8'),'RGBA').resize((512,512),Image.LANCZOS).save(f'{D}/senal.png')
