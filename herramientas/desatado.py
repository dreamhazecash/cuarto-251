# La casa desatada: todo lo que suena en los 4 segundos que llora el nino de la esquina. Una sola mezcla, para que no truene.
# Azotes de puertas y cajones, cuadros contra la pared, la tapa del deposito, sillas, el reloj y el piso. Sin rechinidos.
# Sale de las grabaciones que ya estan en arte/sonidos. Si se cambian por otras, se vuelve a correr y ya.
import os, subprocess, numpy as np
from scipy.io import wavfile
from scipy import signal as S
from scipy.ndimage import maximum_filter1d
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte'); F=44100; r=np.random.default_rng(2)
FIN=4.06
def lee(n):
    b=subprocess.run(['ffmpeg','-v','error','-i',f'{A}/sonidos/{n}.ogg','-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True,check=True).stdout; return np.frombuffer(b,'f4').astype(float)
def fil(x,t,f,o=2): return S.sosfilt(S.butter(o,f,t,fs=F,output='sos'),x)
def corta(x,a,b,e=.004,s=.03):
    y=x[int(a*F):int(b*F)].copy(); i,j=int(e*F),int(s*F); y[:i]*=np.linspace(0,1,i); y[-j:]*=np.linspace(1,0,j); return y/abs(y).max()
def tono(x,k): return S.resample(x,max(8,int(len(x)/k)))
M=np.zeros((int(5.2*F),2)); E=np.zeros_like(M)
def pon(x,t,g,lado,lejos):   # lado -1..1; lejos 0..1: mas opaco, mas bajito y con mas eco
    x=fil(x,'lowpass',9000*(1-lejos)**2+900,1)*g*(1-.45*lejos); i=int(t*F); x=x[:max(0,len(M)-i)]; a=(lado*.8+1)*np.pi/4
    for c,k in((0,np.cos(a)),(1,np.sin(a))): M[i:i+len(x),c]+=x*k; E[i:i+len(x),c]+=x*k*(.25+.9*lejos)
GOLPES=[.38,1.50,2.78,3.95]; OLA=.38   # los mismos de scripts/principal.gd
fuerza=lambda t:.60+.40*t/4
# cuatro pasadas: las puertas se azotan una tras otra, del fondo de la casa hasta la de enfrente
P=[corta(lee(n),a,b,.004,.08) for n,a,b in(('azota_251',.08,1.4),('azota_bano',.05,1.2),('cierra1',.05,.9),('cerrada_fuerte',.18,1.1),('cierra2',.05,.9))]
grave=lambda x:x+1.1*fil(tono(x,.55)[:len(x)],'lowpass',170)   # mas peso
for s in GOLPES:
    f=fuerza(s)
    for i,(k,l,d) in enumerate(((3,-.5,.80),(1,.7,.68),(4,-.6,.52),(1,.85,.38),(0,.9,.22))): pon(grave(tono(P[k],r.uniform(.78,.92))),s-OLA+OLA*i/5,(.62+.07*i)*f,l,d)
    pon(grave(tono(P[0],.80)),s,.80*f,0,.10)                                              # la ultima retumba en el piso
    for i in range(4): pon(tono(P[4],r.uniform(1.25,1.5)),s-OLA+OLA*i/3,.26*f,-.3+.2*i,.6)   # el archivero, cajon por cajon
# lo que sigue temblando entre azote y azote: fuerte despues del golpe, y se va calmando
def queda(t): q=[s for s in GOLPES if s<=t+.05]; return fuerza(t)*(.35+.65*max(0,1-(t-q[-1])/.85)) if q else 0
q=lee('toca2'); Q=[corta(q,a-.01,a+.15) for a in(.03,.25,.47)]
for lado,paso,lejos in((-.8,.26,.35),(.6,.23,.5),(.95,.31,.65)):   # cuadros contra la pared
    t=.45
    while t<FIN: pon(tono(Q[r.integers(3)],r.uniform(.95,1.2)),t,.26*queda(t),lado,lejos); t+=paso*r.uniform(.7,1.3)
T=corta(lee('tapa'),.97,1.18); t=.5                                # la tapa del deposito
while t<FIN: pon(tono(T,r.uniform(.82,.98)),t,.42*queda(t),.75,.25); t+=r.choice([.16,.24,.33])
I=lee('silla_cae')
for t,a,b,l in((.60,.08,.75,.5),(1.72,.85,1.5,-.7),(3.0,.45,1.3,.8)): pon(corta(I,a,b,.004,.1),t,.28*fuerza(t),l,.4)
for s in GOLPES[1:]: pon(grave(tono(P[2],r.uniform(.95,1.05))),s-OLA*.7,.34*fuerza(s),.85,.5)   # el ropero: nada mas el azote. Su puerta y la cama traen rechinido, no usarlas
R=corta(lee('arrastra'),.5,2.0,.1,.3); pon(R,.55,.15,-.5,.5); pon(R[::-1],2.2,.22,.5,.5)
B=corta(lee('campana'),.68,2.4,.002,.8)                            # el reloj da campanadas
for t in(.75,1.55,2.25,2.85,3.5): pon(B,t,.15*fuerza(t),-.1,.1)
n=int(FIN*F); g=fil(r.normal(size=n),'bandpass',[32,95]); g/=abs(g).max(); z=np.arange(n)/F; g*=np.interp(z,[0,.34,1.5,4.06],[0,.35,.55,1.]); M[:n]+=.24*g[:,None]   # el piso
# se calla de golpe: nada mas queda el eco del cuarto
n=int(FIN*F); k=int(.012*F); f=np.ones(len(M)); f[n-k:n]=np.linspace(1,0,k); f[n:]=0; M*=f[:,None]; E*=f[:,None]
m=int(.8*F); w=np.zeros_like(M)
for c in(0,1): ir=fil(r.normal(size=m)*np.exp(-np.arange(m)/F*6.9/.7),'lowpass',2400,1); ir/=np.sqrt((ir**2).sum()); w[:,c]=S.fftconvolve(E[:,c],ir)[:len(M)]
y=M+.55*w; y=np.stack([fil(y[:,c],'highpass',30) for c in(0,1)],1)
def tope(y,T,ms=6):   # baja solo los picos, sin torcer la onda
    j=int(ms*F/1000)|1; p=maximum_filter1d(abs(y).max(1) if y.ndim>1 else abs(y),2*j+1); v=np.hanning(j+2)[1:-1]; g=np.convolve(np.minimum(1,T/np.maximum(p,1e-9)),v/v.sum(),'same'); return y*(g[:,None] if y.ndim>1 else g)
y=y/abs(y).max(); y=tope(y*1.7,.62); y=y*.62/abs(y).max(); y=y[:int(4.95*F)]; y[-2000:]*=np.linspace(1,0,2000)[:,None]
if __name__=='__main__':
    o=f'{A}/originales/sonidos/desatado.wav'; wavfile.write(o,F,(y*32767).astype('int16'))
    subprocess.run(['ffmpeg','-v','error','-y','-i',o,'-map_metadata','-1','-c:a','libvorbis','-q:a','5',f'{A}/sonidos/desatado.ogg'],check=True)
    h=int(.2*F); print('rms cada .2 s',[int(20*np.log10(np.sqrt((y[i:i+h]**2).mean())+1e-5)) for i in range(0,len(y)-h,h)])
