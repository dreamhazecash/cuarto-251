# El +13 encerrado a mano, para el aviso de despues del logo. Dibujo propio, con la letra del titulo.
import os,math,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
W,H=720,600; r=np.random.default_rng(13); cx,cy=W/2,H/2
im=Image.new('L',(W,H)); d=ImageDraw.Draw(im); f=ImageFont.truetype(A+'/fuentes/ReenieBeanie.ttf',430)
B=[]
for q in '+13':
    i=Image.new('L',(900,900)); ImageDraw.Draw(i).text((200,200),q,font=f,fill=255); b=i.getbbox(); B.append([v-200 for v in b])
sep=[24,42]; x=cx-(sum(b[2]-b[0] for b in B)+sum(sep))/2; lo=min(b[1] for b in B); hi=max(b[3] for b in B)
for q,b,e in zip('+13',B,sep+[0]): d.text((x-b[0],cy-(lo+hi)/2),q,font=f,fill=245); x+=b[2]-b[0]+e
# la rueda, dos vueltas
for v in range(2):
    a0=-2.2+v*.5; p=r.uniform(0,6.28,3)
    for i in range(2600):
        a=a0+i/2599*6.63; q=1+.018*math.sin(2*a+p[0])+.010*math.sin(3*a+p[1])+.02*(i/2599-.5)*(1 if v else -1); g=5+2.2*math.sin(a*1.7+p[2]); X,Y=cx+290*q*math.cos(a),cy+245*q*math.sin(a); d.ellipse((X-g,Y-g,X+g,Y+g),fill=205 if v==0 else 150)
n=np.asarray(Image.fromarray((r.random((H//6+1,W//6+1))*255).astype('u1')).resize((W,H),Image.BICUBIC),float)/255
a=np.asarray(im.filter(ImageFilter.GaussianBlur(.8)),float)*(.80+.20*n); o=np.full((H,W,4),255,'u1'); o[...,3]=a.clip(0,255); Image.fromarray(o).save(A+'/texturas/mas13.png',optimize=True)
