# Voces provisionales del final del inicio, mientras se graban las buenas.
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
g=np.random.default_rng(7)
def tiembla(x,f,hz,hondo): f=np.asarray(f,float); t=np.arange(len(f))*.005; q=np.interp(t,np.arange(0,t[-1]+.1,.045),g.normal(size=len(np.arange(0,t[-1]+.1,.045)))); return f*(1+hondo*np.sin(2*np.pi*hz*t+.5*np.sin(2*np.pi*1.7*t))+.018*q)
v=voz('¿Mamá?'); L=len(v)/F
m=mundo(v,lambda x,f:tiembla(x,np.where(f>0,f*1.58,0),6.3,.055),[(0,0.),(1,L*1.25)],1.22,.30); t=np.arange(len(m))/F; m=m*(1-.22*(.5+.5*np.sin(2*np.pi*6.3*t))); guarda('luka_mama_que',sala(m,1.1,2900,.22),.55)
v=voz('¡Mamá!'); L=len(v)/F
def grita(x,f): f=np.where(f>0,np.median(f[f>0])*1.95*(1+.10*np.sin(np.pi*np.clip(x,0,1))-.13*np.clip((x-.7)/.3,0,1)),0); return tiembla(x,f,7.1,.045)
m=mundo(v,grita,[(0,0.),(.42,L*.42),(.80,L*1.05),(1,L*1.45)],1.22,.20,.35); m=np.tanh(m/abs(m).max()*1.9); guarda('luka_mama_grita',sala(m,2.0,3200,.38),.92)
