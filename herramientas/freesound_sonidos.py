# La mecedora, la silla que cae y los ultimos respiros. Son grabaciones de freesound.org con licencia libre: ver CREDITOS.md.
# Los originales van en arte/originales/freesound (no se suben a GitHub).
import os,subprocess,numpy as np
from scipy.signal import butter,sosfiltfilt,resample_poly
D=os.path.dirname(os.path.abspath(__file__)); A=D+'/../arte/'; F=44100
lee=lambda n:np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',A+f'originales/freesound/{n}.wav','-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float)
fil=lambda x,c,t,o=2: sosfiltfilt(butter(o,c,t,fs=F,output='sos'),x)
rms=lambda x: np.sqrt((x**2).mean())
def corta(x,a,b,en=.01,sale=.05):
    y=x[int(a*F):int(b*F)].copy(); n,m=int(en*F),int(sale*F); y[:n]*=np.linspace(0,1,n); y[-m:]*=np.linspace(1,0,m); return y
def calla(x,piso,baja):   # lo que queda por debajo del piso es puro ruido del cuarto: baja parejo, sin deformar nada
    h=int(.03*F); e=np.sqrt(np.convolve(x*x,np.ones(h)/h,'same')); g=np.clip(e/piso,0,1)**baja; return x*np.convolve(g,np.hanning(2*h)/np.hanning(2*h).sum(),'same')
def guarda(n,x,db,tope=.80):
    x=x*10**(db/20)/rms(x); k=abs(x)>tope*.7; x[k]=np.sign(x[k])*(tope*.7+tope*.3*np.tanh((abs(x[k])-tope*.7)/(tope*.3)))
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(F),'-ac','1','-i','-','-map_metadata','-1','-c:a','libvorbis','-q:a','5',A+f'sonidos/{n}.ogg'],input=x.astype('f4').tobytes(),check=True); print(n,'%.2f s'%(len(x)/F),'pico %.2f'%abs(x).max(),'rms %.1f'%(20*np.log10(rms(x))),'topado %.2f%%'%(100*k.mean()))

# --- la mecedora: ocho medias vueltas. Empieza y acaba en un silencio, asi se repite sin que se note
x=calla(fil(lee('mecedora'),75,'highpass'),.0026,.8)
VUELTAS=[22.72,24.61,26.33,28.43,30.00,32.04,33.66,35.50,36.75]   # los silencios: ahi se voltea
guarda('mecedora',corta(x,VUELTAS[0],VUELTAS[-1],.03,.03),-21.5); print('VUELTAS en cuartos.gd:',[round(v-VUELTAS[0],2) for v in VUELTAS])
guarda('mecedora_una',corta(x,26.33,28.43,.05,.12),-21)

# --- la silla: un golpe, rebota y se queda quieta
s=fil(lee('silla'),45,'highpass'); guarda('silla_cae',corta(s,.84,2.75,.004,.45),-19,.92)
