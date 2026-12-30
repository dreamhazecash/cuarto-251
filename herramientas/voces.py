# Voz de la mama: sale de una grabacion propia (arte/originales/voces/ayuda.wav, no se sube a GitHub).
import os, subprocess, numpy as np, scipy.io.wavfile as w, scipy.signal as s, pyworld as pw
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte'); O=R+'/originales/voces/'
r,x=w.read(O+'ayuda.wav'); x=x/32768.; x=s.sosfiltfilt(s.butter(3,80,'high',fs=r,output='sos'),x)
# quitar el ruido del cuarto, suave para no dejar voz metalica
q,t,Z=s.stft(x,r,nperseg=2048,noverlap=1536); P=abs(Z)**2; ru=np.mean(P[:,(t>1.65)&(t<2.7)],1,keepdims=True)
G=np.clip(1-2.2*ru/(s.convolve2d(P,np.ones((3,5))/15,'same')+1e-14),.06,1); G=s.convolve2d(G,np.ones((3,3))/9,'same'); _,y=s.istft(Z*G,r,nperseg=2048,noverlap=1536)
y=y[int(.38*r):int(7.95*r)]; a=int(.06*r); y[:a]*=np.linspace(0,1,a); a=int(.25*r); y[-a:]*=np.linspace(1,0,a); y=np.ascontiguousarray(y)
def mujer(y,tono,forma,aire):
    F,t=pw.harvest(y,r,f0_floor=90,f0_ceil=420); F=pw.stonemask(y,F,t,r); sp=pw.cheaptrick(y,F,t,r,f0_floor=90); ap=pw.d4c(y,F,t,r); K=sp.shape[1]; k=np.arange(K)
    sp=np.array([np.interp(k/forma,k,z) for z in sp]).copy(order='C'); ap=np.array([np.interp(k/forma,k,z) for z in ap]).copy(order='C')
    ap=np.clip(ap+aire*np.linspace(0,1,K)**.5,0,1); return pw.synthesize(F*tono,sp,ap.copy(order='C'),r)
def cuarto(v,seg,corte,sem,cuanto):
    N=int(seg*r); g=np.random.default_rng(sem).normal(size=N)*np.exp(-6.5*np.arange(N)/N); g=s.sosfilt(s.butter(2,[200,corte],'band',fs=r,output='sos'),g); g[:int(.018*r)]=0; g/=np.sqrt((g**2).sum())
    e=s.fftconvolve(v,g); o=np.pad(v,(0,len(e)-len(v))); return o+e*cuanto
def sale(o,n):
    a=int(.5*r); o=np.pad(o,(int(.4*r),0)); o[-a:]*=np.linspace(1,0,a); o=o/abs(o).max()*.7; w.write(O+n+'.wav',r,(o*32767).astype(np.int16))
    F,t=pw.harvest(np.ascontiguousarray(o),r,f0_floor=80,f0_ceil=600); F=F[F>0]; e=np.array([np.sqrt(np.mean(o[i:i+4410]**2)) for i in range(0,len(o)-4410,4410)]); print(n,round(len(o)/r,1),'f0',np.percentile(F,[10,50,90]).round(),'dB alto/bajo',(20*np.log10(np.percentile(e,[90,30])+1e-6)).round())
def capa(y,tono,forma,lento,aire,susurro=False,cae=0.):
    F,t=pw.harvest(y,r,f0_floor=90,f0_ceil=420); F=pw.stonemask(y,F,t,r); sp=pw.cheaptrick(y,F,t,r,f0_floor=90); ap=pw.d4c(y,F,t,r); K=sp.shape[1]; k=np.arange(K)
    sp=np.array([np.interp(k/forma,k,z) for z in sp]); ap=np.array([np.interp(k/forma,k,z) for z in ap]); ap=np.clip(ap+aire*np.linspace(0,1,K)**.5,0,1)
    M=len(F); c=np.arange(M)*.005; F=F*tono*(1+.010*np.sin(2*np.pi*4.7*c)+.012*np.sin(2*np.pi*.6*c))
    # cada frase se va cayendo de tono al final
    v=np.convolve(np.r_[F]>0,np.ones(60),'same')>0; b=np.flatnonzero(np.diff(np.r_[0,v.astype(int),0]))
    for i,j in zip(b[::2],b[1::2]): F[i:j]*=1-cae*np.linspace(0,1,j-i)**3
    if susurro: F=F*0; ap=np.ones_like(ap)
    return pw.synthesize(np.ascontiguousarray(F),sp.copy(order='C'),ap.copy(order='C'),r,frame_period=5*lento)
def f(v,a,b,o=2): return s.sosfilt(s.butter(o,[a,b],'band',fs=r,output='sos'),v)
rms=lambda v: np.sqrt(np.mean(v**2))
def eco(v,seg,corte,sem,rev=False):
    N=int(seg*r); g=np.random.default_rng(sem).normal(size=N)*np.exp(-6*np.arange(N)/N); g=f(g,180,corte); g/=np.sqrt((g**2).sum()); return s.fftconvolve(v[::-1],g)[::-1] if rev else s.fftconvolve(v,g)
def arma(n,lento,cae,sombra,susu,rev,col,fondo,tono=1.36):
    m=capa(y,tono,1.13,lento,.14,cae=cae); m=f(m,140,6500); m/=rms(m); L=len(m)
    g=capa(y,tono*.5,.90,lento,.05,cae=cae); g=f(g,70,900); g/=rms(g); z=capa(y,1,1.10,lento,1,True); z=f(z,900,7000); z/=rms(z)
    N=L+int(5.2*r); i=int(2.4*r); o=np.zeros(N); voz=np.zeros(N); 
    def pon(v,d,k): a=i+int(d*r); a0=max(a,0); e=min(a+len(v),N); o[a0:e]+=k*v[a0-a:e-a]
    pon(m,0,1); voz[i:i+L]=m; pon(g,.045,sombra); pon(z,.09,susu)
    R=eco(m+.6*z,1.9,2200,3,True); pon(R/rms(R),-1.9,rev); C=eco(m+.7*g,3.6,1700,4); pon(C/rms(C),0,col)
    t=np.arange(N)/r; lz=np.interp(t,np.arange(0,N/r+2),np.random.default_rng(9).uniform(.4,1,len(np.arange(0,N/r+2))))
    b=np.random.default_rng(5).normal(size=N); h=f(b,300,3500,1); q=f(b,40,160); o+=fondo*lz*(.6*h/rms(h)+1.5*q/rms(q))
    k=abs(voz)>.15*abs(voz).max(); print(n,'voz sobre lo demas dB',round(20*np.log10(rms(voz[k])/rms((o-voz)[k])),1))
    o=np.tanh(.28*o); a=int(1.0*r); o[:a]*=np.linspace(0,1,a); a=int(1.6*r); o[-a:]*=np.linspace(1,0,a); o=o/abs(o).max()*.72
    w.write(O+n+'.wav',r,(o*32767).astype(np.int16)); print(round(N/r,1),'s')
def radio(ent,sal,est,sat):
    _,v=w.read(O+ent+'.wav'); v=v/32768.; N0=len(v); v=np.pad(v,(int(1.3*r),int(.8*r))); N=len(v); t=np.arange(N)/r; q=np.random.default_rng(251)
    b=f(v,330,3300,3); b+=.55*f(v,900,1500,1); b/=abs(b).max(); b=np.tanh(sat*b)/np.tanh(sat)      # bocina chica de carton
    env=s.sosfiltfilt(s.butter(1,2.5,fs=r,output='sos'),abs(b)); env=np.clip(env/np.percentile(env,92),0,1)
    h=q.normal(size=N); h=f(h,400,3600,1); h/=rms(h); ref=rms(b[env>.5])
    aire=np.where(t<1.3,1.6,1.0)*(1-.80*env)                                                      # la estatica se aparta cuando ella habla
    cr=np.zeros(N)
    for i in q.integers(0,N-300,int(N/r*5)): cr[i:i+50]+=q.normal(size=50)*np.exp(-np.arange(50)/8)*q.uniform(.2,1)**3
    fr=1900-1300*np.clip((t-.2)/1.2,0,1)**.6; sil=np.sin(2*np.pi*np.cumsum(fr)/r)*np.exp(-((t-.75)/.35)**2)   # se sintoniza sola
    vol=1-.18*(.5+.5*np.sin(2*np.pi*.37*t+.8)); rui=ref*(est*aire*h+1.2*f(cr,500,3500,1)+.10*sil+.05*np.sin(2*np.pi*120*t)); o=b*vol+rui
    k=env>.5; print(sal,round(N/r,1),'s voz sobre estatica dB',round(20*np.log10(rms((b*vol)[k])/rms(rui[k])),1))
    a=int(.15*r); o[:a]*=np.linspace(0,1,a); a=int(.7*r); o[-a:]*=np.linspace(1,0,a); o=o/abs(o).max()*.75; w.write(O+sal+'.wav',r,(o*32767).astype(np.int16))

def ogg(o,n,ref):
    o=o/abs(o).max(); k=min(.92,ref/rms(o)); o=o*k; w.write('/tmp/v.wav',r,(o*32767).astype(np.int16))
    subprocess.run(['ffmpeg','-v','error','-y','-i','/tmp/v.wav','-c:a','libvorbis','-q:a','4','-map_metadata','-1',f'{R}/sonidos/{n}.ogg'],check=True); print(n,round(len(o)/r,2),'rms',round(rms(o),3))
arma('mama_oscura',1.28,.20,.48,.22,.30,.34,.05,1.28)
radio('mama_oscura','radio_mama',.30,2.4)
_,v=w.read(O+'radio_mama.wav'); v=v[:int(12.30*r)]/32768.; v[-90:]*=np.linspace(1,0,90)   # se corta a media palabra
ogg(v,'radio_mama',.16)
# quejidos: la misma voz estirada, lejos, detras de las paredes. Ya no se entiende que dice.
def queja(n,a,b,lento,tono,aire,sus,rev,corte,sem):
    p=y[int(a*r):int(b*r)].copy(); k=int(.03*r); p[:k]*=np.linspace(0,1,k); p[-k:]*=np.linspace(1,0,k); p=np.ascontiguousarray(p); g=globals(); viejo=g['y']
    m=capa(p,tono,1.12,lento,aire,cae=.30); m=f(m,150,corte); m/=rms(m); z=capa(p,1,1.08,lento,1,True); z=f(z,700,4000); z/=rms(z); q=m+sus*z[:len(m)]
    if rev: q=q[::-1]
    N=len(q)+int(3.2*r); o=np.zeros(N); i=int(.5*r); o[i:i+len(q)]=q*.8; e=eco(q,2.6,corte*.8,sem); e/=rms(e); e=e[:N-i]; o[i:i+len(e)]+=.62*e; pre=eco(q,.5,1500,sem+1,True); pre/=rms(pre); o[:min(N,len(pre))]+=.22*pre[:N]
    k=int(.3*r); o[:k]*=np.linspace(0,1,k); k=int(1.2*r); o[-k:]*=np.linspace(1,0,k); ogg(o,n,.13)
queja('quejido1',6.05,7.10,2.5,1.15,.25,.35,False,1500,61)
queja('quejido2',.08,1.15,2.3,1.30,.30,.30,True,1700,62)
queja('quejido3',3.05,5.05,1.9,.92,.20,.25,True,1200,63)
queja('quejido4',4.05,5.05,2.8,1.05,.55,.55,False,1300,64)
