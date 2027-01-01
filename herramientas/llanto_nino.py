# El llanto del nino de la esquina. Es un nino de verdad: "toddler cry 2 0803xx.wav" de BoilingSand (freesound.org/s/50666), CC BY 3.0.
# Nada mas se le baja el tono, para que suene mas grande, se emparejan los sollozos y se mete en un cuarto vacio.
import os, subprocess, numpy as np
from scipy.io import wavfile
from scipy import signal as S
from scipy.ndimage import maximum_filter1d
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte'); r=np.random.default_rng(12)
F,x=wavfile.read(f'{A}/originales/sonidos/llanto_toddler_cry_2.wav'); x=x/32768.; x=x[int(.36*F):int(4.02*F)]
y=S.resample_poly(x,115,100)                                                     # 13% mas grave y mas lento
y=S.sosfilt(S.butter(2,170,'highpass',fs=F,output='sos'),y)
v=np.hanning(int(.9*F)); v/=v.sum(); e=np.sqrt(S.fftconvolve(y*y,v,'same').clip(0)+1e-7); y=y*(e.max()/e)**.60   # al final ya no lloraba tan fuerte
k=int(.03*F); y[:k]*=np.linspace(0,1,k); y[-k:]*=np.linspace(1,0,k)
n=int(.9*F); ir=r.normal(size=n)*np.exp(-np.arange(n)/F*6.9/.75); ir=S.sosfilt(S.butter(1,2600,'lowpass',fs=F,output='sos'),ir); ir/=np.sqrt((ir**2).sum())
c=S.fftconvolve(y,ir); z=np.r_[y,np.zeros(len(c)-len(y))]+.42*c*np.sqrt((y**2).mean()/(c**2).mean())
j=int(.006*F)|1; z=1.9*z/abs(z).max(); v=np.hanning(j+2)[1:-1]; z=z*np.convolve(np.minimum(1,.85/np.maximum(maximum_filter1d(abs(z),2*j+1),1e-9)),v/v.sum(),'same')   # baja solo los picos
z=.85*z/abs(z).max(); a=f'{A}/originales/sonidos/llanto_nino.wav'; wavfile.write(a,F,(z*32767).astype('int16'))
subprocess.run(['ffmpeg','-v','error','-y','-i',a,'-ac','1','-map_metadata','-1','-c:a','libvorbis','-q:a','4',f'{A}/sonidos/llanto_nino.ogg'],check=True)
h=int(.02*F); d=np.array([np.sqrt((y[i:i+h]**2).mean()) for i in range(0,len(y)-h,h)]); d=np.convolve(d,np.hanning(7)/np.hanning(7).sum(),'same')
p,_=S.find_peaks(d,distance=17,prominence=.10*d.max()); print('dura',round(len(z)/F,2),'sollozos',[round(i*.02,2) for i in p],[round(float(d[i]/d.max()),2) for i in p])
