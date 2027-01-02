# Lo que se oye en lo negro: respira en las ultimas, "No me sueltes" y el ultimo aire.
# Los respiros son una grabacion de verdad (freesound, ver CREDITOS.md). La frase es PROVISIONAL, de computadora y en puro susurro, hasta grabar la voz.
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'freesound_sonidos.py')).read(); exec(T.split('# --- la mecedora')[0])
import tempfile,pyworld as pw
from scipy.io import wavfile
LENTO=.86   # mas lento y mas grave, como cinta: asi suena a mujer, y a que le cuesta
def lento(x): n=int(len(x)/LENTO); return np.interp(np.arange(n)*LENTO,np.arange(len(x)),x)
r=calla(fil(lee('respiros'),110,'highpass'),.0016,.7)
antes=lento(corta(r,1.25,4.98,.05,.25)); ultimo=lento(corta(r,12.62,14.45,.06,.7))
antes/=rms(antes); ultimo/=rms(ultimo); ultimo*=np.interp(np.linspace(0,1,len(ultimo)),[0,.5,1],[1,.7,.15])
# --- la frase
f=tempfile.mktemp('.wav'); subprocess.run(['pico2wave','-l','es-ES','-w',f,'No me sueltes.'],check=True); q,v=wavfile.read(f); os.remove(f); v=resample_poly(v/32768.,441,160); i=np.where(abs(v)>.01)[0]; v=np.ascontiguousarray(np.pad(v[max(0,i[0]-300):i[-1]+600],(900,900)))
f0,t=pw.harvest(v,F,f0_floor=70,f0_ceil=450); sp=pw.cheaptrick(v,f0,t,F); K=sp.shape[1]; k=np.arange(K); sp=np.array([np.interp(k/1.05,k,z) for z in sp]); M=len(f0); m=int(M*1.95); u=np.interp(np.linspace(0,1,m),[0,.20,.38,.80,1],[0,.20,.36,.78,1])*(M-1); a=u.astype(int); b=np.minimum(a+1,M-1); w=(u-a)[:,None]; sp=sp[a]*(1-w)+sp[b]*w; z=np.linspace(0,1,m); g=np.random.default_rng(7)
vo=np.interp(u,np.arange(M),(f0>0).astype(float))>.5; tono=np.where(vo,np.interp(z,[0,.3,.6,1],[182,196,176,142])*(1+.02*np.convolve(g.normal(size=m),np.ones(11)/3.3,'same')),0.)
ap=np.clip(np.linspace(0,1,K)[None,:]**.4*np.interp(z,[0,.5,1],[1.05,1.1,1.6])[:,None]+.08,.02,1)
con=pw.synthesize(tono.copy(order='C'),sp.copy(order='C'),ap.copy(order='C'),F); sin_=pw.synthesize(np.zeros(m),sp.copy(order='C'),np.ones_like(sp),F); n=min(len(con),len(sin_))
con=fil(con[:n],130,'highpass'); sin_=fil(sin_[:n],420,'highpass'); y=.42*con/rms(con)*np.interp(np.linspace(0,1,n),[0,.5,.85,1],[.9,1,.5,0])+.80*sin_/rms(sin_); y=fil(y,6800,'lowpass'); y*=np.interp(np.linspace(0,1,n),[0,.03,.5,.85,1],[0,1,.9,.5,0]); y/=rms(y)
# --- todo junto: el mismo cuarto chiquito para las dos cosas
P=[(0.15,antes*.62),(0.15+len(antes)/F+.10,y*.95)]; P.append((P[1][0]+n/F+.45,ultimo*.60)); N=int((P[2][0]+len(ultimo)/F+.1)*F); o=np.zeros(N)
for s,x in P: i=int(s*F); x=x[:N-i]; o[i:i+len(x)]+=x
h=np.random.default_rng(3).normal(size=int(.35*F))*np.exp(-np.arange(int(.35*F))/F*18); h=fil(h,[200,2800],'bandpass'); h[:int(.006*F)]=0; h/=np.sqrt((h**2).sum()); from scipy.signal import fftconvolve; o=o+.16*fftconvolve(o,h)[:N]; o[-int(.3*F):]*=np.linspace(1,0,int(.3*F))
guarda('no_me_sueltes',o,-22,.85); print('dura',round(N/F,2),'frase a los',round(P[1][0],2),'ultimo aire a los',round(P[2][0],2))
