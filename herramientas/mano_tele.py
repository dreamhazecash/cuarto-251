# La mano que sale de la tele: agarra la orilla de abajo. Saca arte/modelos/mama_agarra.obj
import os,sys,numpy as np; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import manos as M
# palma sobre la orilla, dedos doblados hacia abajo por fuera
h={}
for f,a,ab in(('index',(.98,.92,.45),-.06),('middle',(1.04,.98,.50),-.01),('ring',(1.08,1.00,.50),.04),('pinky',(1.06,.92,.45),.12)): h.update(M.dedo(f,a,ab))
h.update(M.pulgar((.30,.1,.5,.5)))
k=M.F['middle']; d=M.P0[k[1]]-M.P0[k[0]]; d/=np.linalg.norm(d); n=M.PALMA-(M.PALMA@d)*d; n/=np.linalg.norm(n)
a=np.array([0,.26,.966]); b=np.array([0,-.966,.26]); Rm=np.stack([a,b,np.cross(a,b)],1)@np.stack([d,n,np.cross(d,n)],1).T
c=h[k[1]][1]
M.exporta('mama_agarra',h,c,Rm,1.0,0)
