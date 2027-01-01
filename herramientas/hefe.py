# Logo de HEFE Estudio que sale al abrir el juego. Lo anima scripts/hefe.gd.
# Cada imagen dice que tan atras queda cada punto de las capas (0 = la cara, 255 = nada).
# Uso: python3 herramientas/hefe.py
import numpy as np, subprocess, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont
RAIZ=os.path.dirname(os.path.abspath(__file__))+'/../'; O=RAIZ+'arte/hefe/'; os.makedirs(O,exist_ok=True)
SS=1.5; U=214*SS; H=2.0; M=.16; DM=int(190*SS); DIR=np.array([.50,.866])
def lienzo(w): return Image.new('L',(int((w+2*M)*U),int((H+.12)*U)),0)
def pt(x,y): return ((x+M)*U,(H+.06-y)*U)
# Las letras son Modak (OFL), infladas y a la misma altura
MODAK=ImageFont.truetype(RAIZ+'arte/originales/fuentes/Modak-Regular.ttf',900)
def glifo(c):
    b=MODAK.getbbox(c.upper()); i=Image.new('L',(b[2]-b[0]+8,b[3]-b[1]+8),0); ImageDraw.Draw(i).text((4-b[0],4-b[1]),c.upper(),font=MODAK,fill=255); i=i.crop(i.getbbox())
    return i.resize((round(i.width*H*U/i.height),round(H*U)),Image.LANCZOS)
def letra(c):
    g=glifo(c); im=lienzo(g.width/U); x,y=pt(0,H); im.paste(g,(int(x),int(y))); return im.point(lambda v:255 if v>127 else 0)
WH=glifo('h').width/U
GORDO=1.38
def persona(im,cx,lado,cab):
    d=ImageDraw.Draw(im); L=lambda P:d.polygon([pt(cx+x*lado*GORDO,y) for x,y in P],fill=255); V=U
    L([(-.055,1.72),(.055,1.72),(.070,1.62),(.155,1.55),(.182,1.40),(.158,1.10),(.162,.80),(.198,.36),(-.198,.36),(-.162,.80),(-.158,1.10),(-.182,1.40),(-.155,1.55),(-.070,1.62)])
    L([(-.115,.40),(-.014,.40),(-.024,.05),(-.014,0),(-.13,0),(-.108,.05)]); L([(.115,.40),(.014,.40),(.024,.05),(.014,0),(.13,0),(.108,.05)])
    L([(.09,1.54),(.170,1.49),(.207,1.12),(.212,.95),(.11,.93),(.09,1.2)]); L([(.12,1.07),(.50,1.045),(.50,.925),(.12,.915)])
    L([(-.11,1.54),(-.170,1.49),(-.207,1.10),(-.202,.80),(-.155,.76),(-.12,1.1)])
    q=int(.8*V); c=Image.new('L',(q,q),0); e=ImageDraw.Draw(c); m=q/2; r=(.148*V,.160*V); e.ellipse([m-r[0],m-r[1],m+r[0],m+r[1]],fill=255); e.rectangle([m-.062*V,m,m+.062*V,m+.2*V],fill=255)
    c=c.rotate(cab,center=(m,m+.17*V),resample=Image.BICUBIC); x,y=pt(cx,1.83); im.paste(255,(int(x-m),int(y-m)),c)
def gente(a):
    im=lienzo(WH); r=.43*GORDO; persona(im,WH/2-r,1,0); persona(im,WH/2+r,-1,a)
    return im.filter(ImageFilter.GaussianBlur(9*SS)).point(lambda v:255 if v>84 else 0)  # tambien infladas
def hondo(im):
    # a que distancia de la cara queda cada punto de las capas
    a=np.asarray(im)>127; h,w=a.shape; R=np.full((h+int(DM*DIR[1])+2,w+int(DM*DIR[0])+2),-1,'i2')
    for k in range(DM,-1,-1):
        dx,dy=int(round(k*DIR[0])),int(round(k*DIR[1])); v=R[dy:dy+h,dx:dx+w]; v[a]=k
    return R
ANG=[0,-4,-9,-15,-21,-27,-31]

def guarda(n,im):
    R=hondo(im).astype(float); v=np.where(R<0,255,np.where(R==0,0,np.clip(np.round(R*254/DM),1,254))).astype('uint8'); Image.fromarray(v).save(O+n+'.png',optimize=True); print(n,v.shape)
for c in 'hef': guarda(c,letra(c))
for i,g in enumerate(ANG): guarda('gente%d'%i,gente(g))
FT=ImageFont.truetype('/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf',58); P='ESTUDIO'; w=[FT.getlength(c) for c in P]; im=Image.new('L',(int(sum(w)+30*6)+8,74),0); d=ImageDraw.Draw(im); x=4
for c,q in zip(P,w): d.text((x,4),c,font=FT,fill=255); x+=q+30
Image.merge('LA',(Image.new('L',im.size,255),im)).convert('RGBA').save(O+'estudio.png',optimize=True)
# --- sonido: cuatro toquidos, un rechinido y el portazo. Todo es de grabaciones propias
F=48000; T=3.8; P=RAIZ+'arte/'
def lee(p): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',P+p,'-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True).stdout,'f4').astype(float)
y=np.zeros(int(T*F))
def pon(x,t,g): i=int(t*F); x=x[:len(y)-i]; y[i:i+len(x)]+=x*g
def orilla(x,a,b): x=x.copy(); n,m=int(a*F),int(b*F); x[:n]*=np.linspace(0,1,n); x[-m:]*=np.linspace(1,0,m)**1.5; return x
q=lee('originales/voces/toquidos.wav')[int(5.87*F):int(7.05*F)]; q=orilla(q,.01,.30); pon(q/abs(q).max(),.35-.04,.72)
r=lee('sonidos/rechina_poco1.ogg'); pon(orilla(r/abs(r).max(),.02,.12),1.83,.50)
az=lee('sonidos/azota_final.ogg'); az/=abs(az).max(); k=int(np.argmax(abs(az)>.45)); pon(az,2.72-k/F,1.0)
y=np.tanh(y*1.1)/np.tanh(1.1); n=int(.12*F); y[-n:]*=np.linspace(1,0,n); y*=.94/abs(y).max()
subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(F),'-ac','1','-i','-','-map_metadata','-1','-c:a','libvorbis','-q:a','5',P+'sonidos/hefe.ogg'],input=y.astype('f4').tobytes(),check=True)
