# Genera las texturas originales (2048) y la version ligera para Android (512/1024).
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
N=2048
rng=np.random.default_rng(251)
def ruido(b,sx=1.,sy=1.,n=N):
    f=np.fft.fftfreq(n)*n
    X,Y=np.meshgrid(f*sx,f*sy); r=np.sqrt(X*X+Y*Y); r[0,0]=1
    a=np.fft.fft2(rng.standard_normal((n,n)))/r**b; a[0,0]=0
    a=np.real(np.fft.ifft2(a)); a=(a-a.mean())/a.std()
    return a
def s(a,lo,hi):
    t=np.clip((a-lo)/(hi-lo),0,1); return t*t*(3-2*t)
def mez(a,b,t): return a*(1-t[...,None])+np.array(b)*t[...,None]
def guarda(nom,col,alt=None,fz=6.,lig=512):
    im=Image.fromarray((np.clip(col,0,1)*255).astype('uint8'))
    im.save(f'{R}/originales/texturas/{nom}.png'); im.resize((lig,int(lig*im.height/im.width)),Image.LANCZOS).save(f'{R}/texturas/{nom}.png')
    if alt is not None:
        gx=(np.roll(alt,-1,1)-np.roll(alt,1,1))*fz; gy=(np.roll(alt,-1,0)-np.roll(alt,1,0))*fz
        n=np.dstack([-gx,gy,np.ones_like(gx)]); n/=np.linalg.norm(n,axis=2,keepdims=True)
        im=Image.fromarray(((n*.5+.5)*255).astype('uint8'))
        im.save(f'{R}/originales/texturas/{nom}_n.png'); im.resize((lig,lig),Image.LANCZOS).save(f'{R}/texturas/{nom}_n.png')
y,x=np.mgrid[0:N,0:N]/N
# --- papel tapiz: 1 loseta = 1.6 m
u=(x*4)%1-.5; v=(y*4+(np.floor(x*4)%2)*.5)%1-.5
r=np.hypot(u*1.35,v); a=np.arctan2(v,u*1.35)
flor=s(.30+.09*np.cos(6*a)+.03*np.cos(12*a)-r,-.01,.012)-s(.20+.07*np.cos(6*a+np.pi)-r,-.01,.012)+s(.07-r,-.01,.01)
tallo=s(.018-abs(u+.09*np.sin(v*2*np.pi*2)),-.004,.004)*(r>.34)
dib=np.clip(flor+tallo,0,1)
raya=s(np.cos(x*2*np.pi*4),.93,.97)
fino=ruido(.6); man=ruido(1.7); gote=ruido(1.5,3.,.35)
c=np.ones((N,N,3))*[.36,.31,.215]
c=mez(c,[.235,.17,.115],dib*.8); c=mez(c,[.21,.15,.10],raya*.6)
c*=(1+.05*fino)[...,None]
c=mez(c,[.13,.095,.06],s(gote,.5,2.4)*.8); c=mez(c,[.17,.16,.09],s(man,.9,2.3)*.7)
pel=s(ruido(1.55)+.12*fino,1.72,1.80)
bor=s(gaussian_filter(pel,7,mode='wrap'),.03,.4)*(1-pel)
c=mez(c,[.42,.38,.31],pel*.9); c=mez(c,[.09,.065,.045],bor*.5)
guarda('papel',c,gaussian_filter(dib*.25+fino*.05-pel*1.,1.5,mode='wrap'),1.6)
# --- piso de duela
nd=8; k=np.floor(x*nd).astype(int); fx=(x*nd)%1
off=rng.random(nd)[k]; yy=(y*1+off)%1; corte=np.minimum(yy,1-yy)*N
g=ruido(1.0,.5,9.); g2=ruido(1.4,1.,14.)
tono=rng.uniform(.72,1.15,nd)[k]
c=np.ones((N,N,3))*[.27,.175,.105]*tono[...,None]*(1+.16*g+.10*g2)[...,None]
gap=np.maximum(1-s(np.minimum(fx,1-fx)*N/nd,2,7),1-s(corte,2,6))
desg=s(ruido(1.6)+.25*g,.5,1.9)
c=mez(c,[.33,.27,.20],desg*.45); c=mez(c,[.07,.05,.035],s(ruido(1.8),.7,2.2)*.7); c=mez(c,[.015,.01,.008],gap)
guarda('piso',c,gaussian_filter(-gap*1.6+g*.10,1.2,mode='wrap'),1.5)
# --- madera oscura
g=ruido(1.0,.8,10.);vet=np.sin((x*9+.35*ruido(2.2,1.,3.))*2*np.pi)
vet=gaussian_filter(vet,1.5,mode='wrap')
c=np.ones((N,N,3))*[.185,.105,.06]*(1+.20*g+.10*vet)[...,None]
c=mez(c,[.30,.22,.15],s(ruido(1.3)+.4*g,1.5,2.6)*.6); c=mez(c,[.04,.028,.02],s(man,.6,2.3)*.6)
guarda('madera',c,gaussian_filter(g*.12+vet*.04,1.,mode='wrap'),1.5)
# --- techo
m=ruido(1.8); q=abs(ruido(1.55)); gr=(1-s(q,0,.022))*s(ruido(2.),.2,.9)
c=np.ones((N,N,3))*[.33,.30,.25]*(1+.05*ruido(.7))[...,None]
an=s(.25-abs(m-1.1),0,.25)
c=mez(c,[.19,.14,.085],s(m,.4,1.6)*.5); c=mez(c,[.14,.095,.05],an*.5); c=mez(c,[.05,.04,.03],gr*.9)
guarda('techo',c,gaussian_filter(-gr+.05*fino,1.2,mode='wrap'),1.2)
# --- cobija a cuadros
h=.5+.5*np.sin(x*2*np.pi*256)*np.sin(y*2*np.pi*256)
def b(t,lo,hi): t=t%1; return ((t>lo)&(t<hi)).astype(float)
bx,by=b(x*4,.0,.45),b(y*4,.0,.45); lx,ly=b(x*4,.68,.74),b(y*4,.68,.74)
c=np.ones((N,N,3))*[.30,.27,.235]
for m_,col,o in((bx,[.17,.20,.25],.6),(by,[.17,.20,.25],.6),(lx,[.40,.15,.10],.7),(ly,[.40,.15,.10],.7)): c=mez(c,col,m_*o)
c*=(.86+.18*h+.05*fino)[...,None]; c=mez(c,[.12,.10,.07],s(man,.6,2.2)*.6)
guarda('cobija',c,gaussian_filter(ruido(2.1),6,mode='wrap')*1.2+h*.06,1.5)
# --- tela de abrigo
c=np.ones((N,N,3))*[.17,.135,.10]*(.85+.2*h+.10*fino)[...,None]; c=mez(c,[.08,.065,.05],s(man,.3,2)*.6)
guarda('tela',c,h*.10+fino*.06,1.5)
# --- alfombra del pasillo (se repite a lo largo)
u=x-.5; v=(y*2)%1-.5
c=np.ones((N,N,3))*[.25,.075,.055]
ro=abs(u)*2.4+abs(v)*2
for lo,hi,col in((.0,.18,[.33,.25,.13]),(.30,.38,[.33,.25,.13]),(.55,.92,[.12,.075,.07]),(.95,1.0,[.33,.25,.13])): c=mez(c,col,((ro>lo)&(ro<hi)&(abs(u)<.36)).astype(float)*.85)
c=mez(c,[.30,.23,.125],((abs(u)>.38)&(abs(u)<.41)|(abs(u)>.46)).astype(float)); c=mez(c,[.09,.06,.05],((abs(u)>.41)&(abs(u)<.46)).astype(float))
c*=(.8+.2*h+.12*fino)[...,None]; c=mez(c,[.13,.10,.075],s(ruido(1.6)+.6*np.exp(-(u/.15)**2),.3,2.0)*.75)
guarda('alfombra',c,h*.1+fino*.1,1.5)
# --- retratos viejos con la cara borrada
for i in range(3):
    W,H=768,1024; im=Image.new('RGB',(W,H),(46,36,24)); d=ImageDraw.Draw(im)
    ropa=[(24,20,22),(38,22,18),(22,26,24)][i]; piel=(134,108,80)
    d.ellipse((90,610,W-90,1400),fill=ropa); d.rectangle((335,500,433,680),fill=(112,88,64))
    d.ellipse((235,170,533,560),fill=(26,18,13)); d.ellipse((280,225,488,540),fill=piel)
    if i==1: d.ellipse((225,330,330,760),fill=(26,18,13)); d.ellipse((440,330,545,760),fill=(26,18,13))
    if i==2: d.rectangle((225,120,543,265),fill=(18,15,13)); d.rectangle((160,250,608,285),fill=(18,15,13))
    d.polygon([(300,640),(468,640),(384,790)],fill=(150,138,112))
    im=im.filter(ImageFilter.GaussianBlur(13)); a=np.asarray(im)/255.
    yy,xx=np.mgrid[0:H,0:W]
    m=np.exp(-(((xx-384)/92)**2+((yy-375)/118)**2)**2)
    n=ruido(1.0,.4,3.,1024)[:H,:W]
    cor=np.clip(xx+(28*n*m),0,W-1).astype(int); a=a[yy,cor]
    a=mez(a,[.10,.075,.055],m*np.clip(.70+.22*n,0,1))
    a*=(1+.07*ruido(.8,1,1,1024)[:H,:W])[...,None]; gr=1-s(abs(ruido(1.3,1,1,1024)[:H,:W]),0,.03); a=mez(a,[.05,.04,.03],gr*.5)
    a*=(1-.55*np.clip(np.hypot((xx-384)/500,(yy-512)/640),0,1)**2)[...,None]
    guarda(f'retrato{i+1}',a,None,lig=256)
# --- dibujo de Luka con su mama
W,H=1024,768; im=Image.new('RGB',(W,H),(196,184,152)); d=ImageDraw.Draw(im)
def cray(pts,col,w=9):
    for _ in range(3):
        q=[(px+rng.normal(0,2.6),py+rng.normal(0,2.6)) for px,py in pts]; d.line(q,fill=col,width=w//2+1,joint='curve')
def circ(cx,cy,r,col,w=9): cray([(cx+r*np.cos(t)*(1+.04*np.sin(3*t)),cy+r*np.sin(t)) for t in np.linspace(0,6.6,40)],col,w)
def raya_(x0,y0,x1,y1,col):
    n=int((y1-y0)/9); cray([(x0 if i%2 else x1,y0+i*9) for i in range(n)],col,8)
az,ro_,ne,ca,am=(52,72,120),(140,44,38),(38,32,30),(96,58,34),(178,140,44)
cray([(40,690),(300,682),(600,694),(985,684)],(70,92,50),16)
circ(420,220,62,ca); raya_(375,290,465,470,ro_); cray([(420,284),(420,470)],ro_); cray([(395,470),(388,680)],ne); cray([(445,470),(455,684)],ne)
cray([(465,330),(560,470)],ne); cray([(375,330),(300,440)],ne); cray([(362,200),(345,330)],ca,16); cray([(478,200),(497,330)],ca,16)
circ(640,410,48,ca); raya_(605,465,678,580,az); cray([(622,580),(618,684)],ne); cray([(660,580),(666,684)],ne); cray([(605,490),(560,470)],ne); cray([(678,490),(730,560)],ne)
for cx,cy in((622,402),(655,402)): circ(cx,cy,4,ne,6)
cray([(620,428),(640,440),(660,427)],ne,6)
for t in np.linspace(0,30,60): cray([(420+42*np.cos(t*1.7),220+42*np.sin(t*2.3)),(420+42*np.cos(t*2.9+1),220+42*np.sin(t*1.3+2))],ne,8)   # cara de mama rayada
circ(880,120,52,am)
for t in np.linspace(0,5.5,8): cray([(880+70*np.cos(t),120+70*np.sin(t)),(880+105*np.cos(t),120+105*np.sin(t))],am)
a=np.asarray(im.filter(ImageFilter.GaussianBlur(.8)))/255.; n=ruido(1.,1,1,1024)[:H,:W]
a=a*(1+.05*n)[...,None]; a=mez(a,[.36,.28,.17],s(ruido(1.7,1,1,1024)[:H,:W],.3,2.)*.6)
guarda('dibujo',a,None,lig=512)
