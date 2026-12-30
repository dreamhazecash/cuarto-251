# El camino a la casa (viento y pasos en tierra), el radio que busca senal, puertas viejas y lo que se arrastra.
# Todo sale de grabaciones propias (arte/originales/voces, no se suben a GitHub), menos el lamento del viento.
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
import scipy.io.wavfile as wv, scipy.signal as sg
rng=np.random.default_rng(300)
def lee_(n): r,x=wv.read(D_+'/../arte/originales/voces/'+n+'.wav'); x=x/32768.; g=np.gcd(r,F); return sg.resample_poly(x,F//g,r//g)
def orilla(x,a=.01,b=.03): x=x.copy(); i,j=int(a*F),int(b*F); x[:i]*=np.linspace(0,1,i); x[-j:]*=np.linspace(1,0,j); return x
nv=lambda x,k: np.interp(np.arange(0,len(x),k),np.arange(len(x)),x)
rms=lambda v: np.sqrt(np.mean(v**2)+1e-12)
# --- cada paso por separado, para que caigan con las piernas
c=fil(lee_('camina_tierra'),'highpass',70)
for i,(a,b) in enumerate([(1.14,1.80),(1.86,2.44),(2.44,3.08),(3.14,3.76),(3.82,4.42),(4.50,5.16)]):
    q=orilla(c[int(a*F):int(b*F)],.02,.14); q=np.tanh(q/abs(q).max()*1.5); guarda(f'tierra{i+1}',q,.62)
# --- el radio busca senal: tal cual, sin el silencio del principio ni el clic del final
q=lee_('radio_busca')[int(.50*F):int(14.88*F)]; q=fil(q,'highpass',120); q=orilla(q,.02,.9); q=q/np.percentile(abs(q),99.7); guarda('radio_busca',np.tanh(q*.9),.80)
# --- puertas
r=fil(lee_('rechinido')[int(.26*F):int(2.92*F)],'highpass',110); r=orilla(r,.04,.12); r/=abs(r).max()
k=fil(lee_('puerta_cerrada'),'highpass',95); k=orilla(k[int(1.18*F):int(1.34*F)],.002,.06); k/=abs(k).max()
guarda('puerta_casa',sala(orilla(nv(r,.70),.12,.35),1.6,2600,.30),.80)               # pesada y lenta, casi 4 segundos
guarda('tabla',sala(orilla(fil(nv(r[int(1.3*F):int(2.1*F)],.62),'lowpass',1100),.06,.4),1.0,1500,.35),.5)       # una duela que cede
# --- lo que se arrastra: la misma tierra raspando, mas lenta, en jalones
g=np.concatenate([c[int(a*F):int(b*F)] for a,b in [(1.24,1.52),(1.90,2.10),(2.56,2.80),(3.20,3.42),(3.88,4.10),(4.58,4.82)]]); g=nv(g,.62)
def raspa(d):
    n=int(d*F); y=np.zeros(n+F); m=int(.16*F); w=np.hanning(m); p=0
    while p<n: i=rng.integers(0,len(g)-m); z=g[i:i+m]*w; y[p:p+m]+=z/rms(z)*rng.uniform(.6,1); p+=int(m*rng.uniform(.22,.34))
    return y[:n]
y=np.zeros(int(8.6*F))
for s_,d,a in((.1,1.7,.8),(2.35,2.1,1.),(5.05,1.5,.9),(6.95,1.3,.6)):
    z=raspa(d); t=np.linspace(0,1,len(z)); z*=np.interp(t,[0,.12,.55,.85,1],[0,.55,1,.7,0])*(1+.35*np.sin(2*np.pi*(3.1+rng.uniform(-.5,.5))*t*d)); pon(y,z*a,s_)
    pon(y,orilla(fil(nv(r[int(.9*F):int(1.9*F)],.45),'lowpass',420),.2,.6)*.9*a,s_+.25)
y=fil(y,'lowpass',1500)+.7*fil(y,'lowpass',260); guarda('arrastra',sala(y,1.2,1500,.32),.80)
# --- el viento: sopla, llora bajito (cuatro notas que van cayendo) y trae un susurro
import re
V=open(os.path.join(D_,'voces.py')).read(); amb={'__file__':os.path.join(D_,'voces.py')}; exec(V.split("arma('mama_oscura'")[0],amb)
L=26.0; C=1.5; n=int((L+C)*F); t=np.arange(n)/F
def lento(ps,sem): q=np.random.default_rng(sem); return np.interp(t,np.linspace(0,L+C,ps),q.uniform(0,1,ps))
# el soplo es de verdad: viento en unos arboles. Solo los pedazos sin golpecitos, encimados para que no se note que se repite
x=fil(lee_('viento_arboles'),'highpass',190,3); limp=[x[int(a*F):int(b*F)] for a,b in((.3,5.2),(6.7,13.5))]
q_=np.random.default_rng(5); b=np.zeros(n+4*F); p=0; k=0; cr=int(1.4*F)
while p<n:
    g_=limp[k%2]; d=min(int(q_.uniform(4.2,min(6.6,len(g_)/F))*F),len(g_)); j=q_.integers(0,len(g_)-d+1); w=g_[j:j+d].copy(); w/=rms(w)
    w=w[::-1].copy() if k%4>1 else w; w[:cr]*=np.sin(np.linspace(0,np.pi/2,cr)); w[-cr:]*=np.cos(np.linspace(0,np.pi/2,cr)); b[p:p+d]+=w; p+=d-cr; k+=1
b=b[:n]/rms(b[:n]); q_=np.random.default_rng(21); ts=[0.]
while ts[-1]<L+C: ts.append(ts[-1]+q_.uniform(1.6,4.6))   # rafagas disparejas
al=[q_.uniform(.0,.35) if j%2==0 else q_.uniform(.6,1.) for j in range(len(ts))]; from scipy.interpolate import PchipInterpolator
raf=.28+.72*np.clip(PchipInterpolator(ts,al)(t),0,1); g_=fil(b,'lowpass',900); b=(g_+raf*(b-g_))*raf; b/=rms(b)   # al soplar fuerte se abre
def gime(notas,q_,sem):
    # ruido muy angosto que se resbala de una nota a otra
    f=np.repeat(notas,int(6.5*F)); f=np.pad(f,(0,n-len(f)),mode='wrap').astype(float); f=sg.sosfiltfilt(sg.butter(1,.55,fs=F,output='sos'),np.pad(f,F,mode='edge'))[F:-F]
    f*=1+.012*np.sin(2*np.pi*.31*t+sem)+.006*np.sin(2*np.pi*4.3*t)
    a=sg.sosfilt(sg.butter(2,q_,fs=F,output='sos'),np.random.default_rng(sem).normal(size=n))+1j*sg.sosfilt(sg.butter(2,q_,fs=F,output='sos'),np.random.default_rng(sem+50).normal(size=n))
    o=np.real(a*np.exp(2j*np.pi*np.cumsum(f)/F)); return o/rms(o)
nota=np.array([440.,392.,349.2,329.6]); m=gime(nota,5,11)+.55*gime(nota/2,4,12)+.30*gime(np.array([523.3,493.9,440.,415.3]),6,13)
env_=np.clip(np.sin(np.pi*((t-.6)%6.5)/6.5),0,1)**1.6
z=amb['capa'](amb['y'],1,1.10,1.7,1,True); z=amb['f'](z,800,5200); z/=rms(z); su=np.zeros(n)
for s_,a,b_,k_ in((3.2,0.,3.6,.8),(10.4,3.6,7.4,1.),(18.6,7.2,11.6,.8)): q=orilla(z[int(a*F):int(b_*F)],.8,1.2); pon(su,q*k_,s_)
se=su/rms(su); su=sg.fftconvolve(su,np.random.default_rng(8).normal(size=int(2.6*F))*np.exp(-6*np.arange(int(2.6*F))/(2.6*F)))[:n]; su=.75*se+su/rms(su); su/=rms(su)
o=b+.30*m*env_+.22*su; guarda('viento',bucle(o,C),.60)
guarda('viento_dentro',bucle(fil(fil(b+.24*m*env_,'lowpass',520),'lowpass',700),C),.5)
