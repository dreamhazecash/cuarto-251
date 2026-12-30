# Reloj viejo, rechinidos y toquidos. Los dos ultimos salen de grabaciones propias (arte/originales/voces).
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
exec('def golpe_madera'+T.split('def golpe_madera')[1].split('\n')[0])
import scipy.io.wavfile as wv, scipy.signal as sg
rng=np.random.default_rng(251)
# --- campanada: primero se mueve la maquina, luego pega el martillo. Escandalosa y larga.
n=int(8.0*F); z=np.arange(n)/F; y=np.zeros(int(8.8*F))
for k in range(9): pon(y,fil(rn(int(.03*F)),'bandpass',[900,3800])*np.exp(-np.arange(int(.03*F))/F*140)*.16,.05+k*.062)
b=np.zeros(n)
for m,a,d in((.5,.30,.40),(1,1.,.50),(1.006,.55,.55),(2.01,.70,.85),(2.74,.62,1.1),(3.02,.38,1.3),(4.07,.45,1.8),(5.43,.40,2.6),(6.81,.26,3.8),(8.9,.18,6.)): b+=a*np.sin(2*np.pi*174*m*z+m)*np.exp(-z*d)
b*=1+.16*np.sin(2*np.pi*4.1*z)*np.exp(-z*.4); b*=np.minimum(1,z/.002); pon(y,np.tanh(b*.9)*.8,.72); pon(y,golpe_madera(240,55,.4)*.5,.715)
guarda('campana',sala(y,2.8,3200,.38),.95)
def tic(f,a): m=int(.10*F); q=np.arange(m)/F; return a*(fil(rn(m),'bandpass',[f,f*2.4])*np.exp(-q*110)+.5*np.sin(2*np.pi*f*.42*q)*np.exp(-q*60))
y=np.zeros(int(4*F)); [pon(y,tic(1500 if k%2==0 else 1050,1.),.02+k) for k in range(4)]; e=sala(y,.7,2600,.3); L=int(4*F); c=e[:L].copy(); c[:len(e)-L]+=e[L:]; guarda('tictac',c,.5)
y=np.zeros(int(5.0*F)); [pon(y,tic(1500 if k%2==0 else 1050,.9),4.5*(k/64)**.5) for k in range(65)]; pon(y,golpe_madera(150,30,.5),4.55); guarda('tictac_rapido',sala(y,.8,3000,.3),.75)
# --- grabaciones
def lee_(n): r,x=wv.read(D_+'/../arte/originales/voces/'+n+'.wav'); x=x/32768.; g=np.gcd(r,F); return sg.resample_poly(x,F//g,r//g)
def orilla(x,a=.01,b=.03): x=x.copy(); i,j=int(a*F),int(b*F); x[:i]*=np.linspace(0,1,i); x[-j:]*=np.linspace(1,0,j); return x
r=fil(lee_('rechinido')[int(.26*F):int(2.92*F)],'highpass',110); r=orilla(r,.04,.12); r/=abs(r).max()
nv=lambda x,k: np.interp(np.arange(0,len(x),k),np.arange(len(x)),x)
guarda('puerta1',sala(r,1.1,3600,.30),.62)
guarda('puerta2',sala(orilla(nv(r,.66),.05,.2),1.8,2300,.42),.75)      # lenta y pesada
guarda('puerta3',sala(orilla(nv(r[:int(1.35*F)],1.12),.02,.18),.8,4200,.25),.5)   # corta
guarda('puerta4',sala(orilla(fil(nv(r,.88),'lowpass',1300),.2,.3),1.3,1500,.4),.34)   # casi no se oye
guarda('puerta5',sala(orilla(nv(r,1.25)[::-1],.10,.03),1.0,3000,.3),.5)   # al cerrar
k=fil(lee_('toquidos'),'highpass',60); e=[(.20,1.45),(3.42,4.20),(5.63,6.95)]
for i,(a,b) in enumerate(e): q=orilla(k[int(a*F):int(b*F)],.002,.08); guarda(f'toca{i+1}',sala(q/abs(q).max(),1.3,2600,.32),.85)
