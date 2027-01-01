# La regadera y el lavabo: grabaciones propias (arte/originales/voces/regadera.wav y lavabo.wav). De cada uno: cuando se abre, el chorro corriendo y cuando se cierra.
# La regadera lleva el chillido de su llave, el de verdad.
import os,subprocess,numpy as np
from scipy.signal import butter,sosfiltfilt
D=os.path.dirname(os.path.abspath(__file__)); A=D+'/../arte/'; F=44100
def lee(n): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',A+f'originales/voces/{n}.wav','-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float)
x=lee('regadera')
fil=lambda x,f,t,o=2: sosfiltfilt(butter(o,f,t,fs=F,output='sos'),x)
x=fil(x,85,'highpass'); x=fil(x,10500,'lowpass',1)
x=x-.62*fil(x,[150,235],'bandpass')-.5*fil(x,[465,530],'bandpass')   # el zumbido del cuarto
cor=lambda a,b: x[int(a*F):int(b*F)].copy()
def parejo(y,v=.9):   # quita los altibajos lentos
    n=int(v*F); e=np.sqrt(np.convolve(np.pad(y**2,(n,n),'reflect'),np.ones(n)/n,'same')[n:-n]); return y*(np.median(e)/e)**.8
R=.030; C=int(.7*F); q=np.linspace(0,np.pi/2,C)
T=[parejo(cor(a,b)) for a,b in((4.9,9.1),(12.7,16.7),(21.6,23.85))]; T=[t*R/np.sqrt((t**2).mean()) for t in T]
y=T[0]
for t in T[1:]: m=y[-C:]*np.cos(q)+t[:C]*np.sin(q); y=np.r_[y[:-C],m,t[C:]]
y=np.r_[y[-C:]*np.cos(q)+y[:C]*np.sin(q),y[C:-C]]      # se repite sin que se note
g=R/np.sqrt((cor(4.9,9.1)**2).mean())                  # la misma ganancia, para que peguen entre si
def sobre(y,P): return y*np.interp(np.arange(len(y))/F,*zip(*P))
a=sobre(cor(1.86,4.95)*g,[(0,0),(.06,.62),(1.15,.50),(1.9,.85),(3.05,0)])   # el primer chorro sale con fuerza; aqui no tanta
# al cerrarla: se corta, escurre y quedan unas gotas
c=sobre(cor(9.05,11.55)*g,[(0,0),(.12,1),(1.5,1),(2.45,0)])
K=.125/np.sqrt((y**2).mean())   # y sin picos: pegado a la tina se oye al doble
def guarda(n,s,K):
    s=s*K; h=abs(s)>.34; s[h]=np.sign(s[h])*(.34+.20*np.tanh((abs(s[h])-.34)/.20)); print(n,'%.2f s'%(len(s)/F),'pico %.2f'%abs(s).max(),'rms %.1f'%(20*np.log10(np.sqrt((s**2).mean()))),'limitado %.1f%%'%(100*h.mean()))
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(F),'-ac','1','-i','-','-map_metadata','-1','-c:a','libvorbis','-q:a','5',A+f'sonidos/{n}.ogg'],input=s.astype('f4').tobytes(),check=True)
# la llave: chilla tantito y luego sale el agua
ll=fil(cor(1.18,1.86)*g*.30,500,'highpass'); m=int(.03*F); ll[:m]*=np.linspace(0,1,m); ll[-2*m:]*=np.linspace(1,0,2*m)
for n,s in(('regadera_llave',ll),('regadera',y),('regadera_abre',a),('regadera_cierra',c)): guarda(n,s,K)

# --- el lavabo. El cuarto zumba parejo: se le resta con un filtro fijo, sacado de cuando no corre el agua
from scipy.signal import welch,firwin2,fftconvolve
x=fil(lee('lavabo'),100,'highpass'); N=4096
W=lambda L: np.mean([welch(cor(p,q),F,nperseg=N)[1] for p,q in L],0)
R_=W([(.1,1.1),(4.6,6.1),(9.7,11.2)]); S_=W([(1.8,4.1),(6.9,9.0),(11.9,13.5)]); H=np.sqrt(np.clip(1-R_/S_,.03,1)); H=np.convolve(np.pad(H,2,'edge'),np.ones(5)/5,'valid'); H[0]=0
x=fftconvolve(x,firwin2(2049,np.fft.rfftfreq(N,1/F)/(F/2),H),'same'); x=fil(x,9500,'lowpass',1)
C=int(.45*F); q=np.linspace(0,np.pi/2,C); g=R/np.sqrt((cor(6.9,9.0)**2).mean())
T=[parejo(cor(p,r),.6) for p,r in((1.8,4.15),(6.9,9.05),(11.9,13.55))]; T=[t*R/np.sqrt((t**2).mean()) for t in T]; y=T[0]
for t in T[1:]: m=y[-C:]*np.cos(q)+t[:C]*np.sin(q); y=np.r_[y[:-C],m,t[C:]]
y=np.r_[y[-C:]*np.cos(q)+y[:C]*np.sin(q),y[C:-C]]
K=.110/np.sqrt((y**2).mean())
guarda('lavabo',y,K); guarda('lavabo_abre',sobre(cor(6.36,7.70)*g,[(0,0),(.03,1),(.5,1),(1.33,0)]),K); guarda('lavabo_cierra',sobre(cor(9.0,9.75)*g,[(0,0),(.06,1),(.3,1),(.74,0)]),K)
