# Los pasos de Luka sobre madera: suaves, sin crujido. Salen de las grabaciones propias de pasos en tierra
# (arte/sonidos/tierra*.ogg): se toma nada mas el golpe del pie, se le quita lo rasposo y se junta talon con punta.
import numpy as np, os, subprocess
from scipy.signal import butter, sosfiltfilt, resample_poly
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte','sonidos'); F=44100
def lee(n): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f'{R}/{n}.ogg','-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float)
def fil(x,t,f,o=2): return sosfiltfilt(butter(o,f,t,fs=F,output='sos'),x)
def golpe(x,cual,baja,cae):
    """el golpe mas fuerte que haya en x; baja: cuanto se le baja el tono; cae: que tan rapido se apaga"""
    e=np.convolve(x**2,np.ones(900)/900,'same'); i=int(e.argmax()) if cual==0 else int((e*(abs(np.arange(len(x))-e.argmax())>4500)).argmax())
    y=x[max(0,i-900):i+int(.16*F)]; y=resample_poly(y,baja,10); q=np.arange(len(y))/F
    a=int(abs(y[:int(.05*F)]).argmax())/F; y=y*np.where(q<a,np.exp(-((q-a)/.004)**2),np.exp(-(q-a)/cae))
    return y/abs(y).max()
for k in range(6):
    x=lee(f'tierra{k+1}'); z=lee(f'tierra{(k+2)%6+1}'); b=np.zeros(int(.34*F))
    a,g=fil(golpe(x,0,17,.030),'lowpass',620),fil(golpe(x,0,26,.040),'lowpass',260); talon=.55*g; talon[:len(a)]+=a; punta=fil(golpe(z,1,13,.022),'lowpass',900)
    for y,s,g in((talon,.004,1.),(punta,.070+.006*(k%3),.30)):
        y=y/abs(y).max()*g; i=int(s*F); m=min(len(y),len(b)-i); b[i:i+m]+=y[:m]
    b=fil(b,'highpass',85); b*=np.minimum(1,np.arange(len(b))[::-1]/(.06*F)); b=b/np.sqrt((b**2).mean())*.060; b=np.tanh(b/.5)*.5
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(F),'-ac','1','-i','-','-c:a','libvorbis','-q:a','5','-map_metadata','-1',f'{R}/paso_luka{k+1}.ogg'],input=b.astype('f4').tobytes(),check=True); print('paso_luka%d pico %.2f'%(k+1,abs(b).max()))
