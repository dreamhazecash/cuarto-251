# Caratula del reloj, polvo del cuarto 246, su marca en la pared y las pisadas.
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'texturas.py')).read().split('# --- papel tapiz')[0])
from PIL import Image, ImageDraw, ImageFont, ImageFilter
D_=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','texturas') if 'os' in dir() else None
import os; D_=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','texturas')
rg=np.random.default_rng(3); campo=lambda s_,n=1024:(lambda g:(g-g.mean())/g.std())(gaussian_filter(rg.normal(size=(n,n)),s_,mode='wrap'))
def im(rgb,a,n): Image.fromarray((np.clip(np.dstack([rgb,a]),0,1)*255).astype('uint8'),'RGBA').save(f'{D_}/{n}.png'); print(n)
# caratula con numeros romanos
M=1024; i=Image.new('RGB',(M,M),(196,178,138)); d=ImageDraw.Draw(i); f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',92)
for r_,w_ in((500,10),(488,3),(400,3)): d.ellipse((512-r_,512-r_,512+r_,512+r_),outline=(28,20,14),width=w_)
for m in range(60):
    a=m*np.pi/30; r0=404 if m%5 else 400; r1=430 if m%5 else 444; d.line([(512+r0*np.sin(a),512-r0*np.cos(a)),(512+r1*np.sin(a),512-r1*np.cos(a))],fill=(28,20,14),width=4 if m%5 else 12)
for k,n in enumerate(['XII','I','II','III','IIII','V','VI','VII','VIII','IX','X','XI']):
    t=Image.new('L',(330,140),0); ImageDraw.Draw(t).text((165,70),n,font=f,fill=255,anchor='mm'); t=t.rotate(-k*30,expand=True,resample=3); a=k*np.pi/6; c=(int(512+338*np.sin(a)-t.width/2),int(512-338*np.cos(a)-t.height/2)); i.paste((28,20,14),c,t)
c=np.asarray(i)/255.; v=campo(60); c=c*(1-.22*np.clip(v,0,2)[...,None]); c=c*(1-.10*np.clip(campo(4),0,2)[...,None]); g=abs(campo(26)); c=c*(1-.35*(g<.012)[...,None])
Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).resize((512,512),3).save(f'{D_}/caratula.png')
# suela: izquierda, talon abajo
def suela(w,h):
    u=Image.new('L',(w*4,h*4),0); d=ImageDraw.Draw(u); W,H=w*4,h*4
    t=np.linspace(0,1,80); cx=.50+.05*np.sin(t*np.pi*1.2); an=np.interp(t,[0,.10,.30,.48,.62,.80,.93,1],[.15,.31,.40,.38,.27,.29,.27,.15]); P=[(W*(c_-a_*.95),H*(.02+.96*q)) for q,c_,a_ in zip(t,cx,an)]+[(W*(c_+a_),H*(.02+.96*q)) for q,c_,a_ in list(zip(t,cx,an))[::-1]]
    d.polygon(P,fill=255); d.rectangle((0,H*.635,W,H*.665),fill=0); return np.asarray(u.resize((w,h),3))/255.
s0=suela(128,320); n_=campo(2.2)[:320,:128]; n2=campo(9)[:320,:128]
a=np.clip(gaussian_filter(s0,1.2)*(1.05+.10*n_+.16*n2),0,1); im(np.ones((320,128,3))*[.02,.018,.016],a*.92,'pisada')
# polvo: toda la planta del 246 (4.64 x 5 m). u = x de -5.80 a -1.16 ; v = z de -5 a 0
W_,H_=1024,1104; mx=lambda x:(x+5.80)/4.64*W_; mz=lambda z:(z+5.0)/5.0*H_
g=lambda q:np.resize(campo(q,1104),(1104,1104))[:H_,:W_]
al=.80+.07*g(3)+.10*g(34); X,Z=np.meshgrid(np.arange(W_)/W_*4.64-5.80,np.arange(H_)/H_*5-5)
al-=.22*np.exp(-((Z+2.0+(-1.35-X)*.62)/.25)**2)*(X>-4.9)*np.interp(X,[-4.9,-3.2,-1.16],[0,.3,1])   # la entrada esta un poco mas pisada
ap=np.ones((H_,W_)); rx0,rx1,rz0,rz1=mx(-5.80),mx(-5.43),mz(-4.65),mz(-4.05); L=Image.new('L',(W_,H_),0); ImageDraw.Draw(L).rectangle((rx0,rz0,rx1,rz1),fill=255); q=np.asarray(L.filter(ImageFilter.GaussianBlur(1.6)))/255.; ap*=1-q*.985
or_=np.asarray(L.filter(ImageFilter.GaussianBlur(9)))/255.*(1-q); al=al+.75*or_                # el polvo se junta en la orilla
def pisa(px,pz,ang,izq,l=.255):
    global ap
    e=int(l/5.0*H_*1.0); t=Image.fromarray((np.clip(s0,0,1)*255).astype('uint8')).resize((int(e*.40),e),3)
    if not izq: t=t.transpose(0)
    t=t.rotate(ang,expand=True,resample=3); u=Image.new('L',(W_,H_),0); u.paste(t,(int(mx(px)-t.width/2),int(mz(pz)-t.height/2))); ap*=1-.90*np.asarray(u)/255.
A,B=np.array([-1.35,-1.95]),np.array([-5.16,-4.37]); u=(B-A)/np.linalg.norm(B-A); pr=np.array([-u[1],u[0]]); ang=np.degrees(np.arctan2(-u[0],-u[1]))
for k in range(10): p=A+(B-A)*k/9; sd=1 if k%2 else -1; pisa(*(p+pr*sd*.085),ang,k%2==0)
pisa(*(B+u*.02-pr*.085),ang,True)                                                                                  # los dos pies juntos: ahi se acaban
c=np.ones((H_,W_,3))*[.40,.375,.335]*(1+.05*g(2)+.06*g(20))[...,None]; im(c,np.clip(al,0,1)*ap,'polvo')
# lo que el reloj tapo en la pared: papel sin manchar y orilla de mugre
w,h=256,1024; L=Image.new('L',(w,h),0); d=ImageDraw.Draw(L); q=lambda x0,y0,x1,y1:d.rectangle((w*x0,h*y0,w*x1,h*y1),fill=255)
q(.08,.05,.92,.30); q(.17,.30,.83,.76); q(.08,.76,.92,1.); d.pieslice((w*.08,-h*.0+4,w*.92,h*.11),180,360,fill=255)
m=np.asarray(L.filter(ImageFilter.GaussianBlur(2)))/255.; o=np.asarray(L.filter(ImageFilter.GaussianBlur(13)))/255.*(1-m); o=o/o.max()
c=np.ones((h,w,3))*[.74,.64,.42]*m[...,None]+np.array([.05,.035,.02])*(1-m)[...,None]; im(c,np.clip(m*.50+o*.80,0,1)*(1+.05*campo(3)[:h,:w]),'marca_reloj')
