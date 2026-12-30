# Hace todos los sonidos. Voces base: SVOX Pico (Apache 2.0), deformadas con WORLD. Son provisionales.
import numpy as np, os, subprocess, tempfile, pyworld as pw
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, resample_poly, fftconvolve
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte'); F=44100
rng=np.random.default_rng(6)
def fil(x,t,f,o=2): return sosfilt(butter(o,f,t,fs=F,output='sos'),x)
def rn(n): return rng.standard_normal(int(n))
def cafe(n): 
    a=np.fft.rfft(rn(n)); f=np.arange(len(a)); f[0]=1; a=a/f; a[:4]=0; a=np.fft.irfft(a,int(n)); return a/abs(a).max()
def norm(x,p=.9): return x/(abs(x).max()+1e-9)*p
def sala(x,seg=2.2,lp=3500,mez=.5,pre=.02,cola=True):
    n=int(seg*F); t=np.arange(n)/F
    def ir():
        i=rn(n)*np.exp(-6.9*t/seg); i=fil(i,'lowpass',lp); i=fil(i,'highpass',120); return i/np.sqrt((i**2).sum())
    y=fftconvolve(x,np.concatenate([np.zeros(int(pre*F)),ir()])); x=np.concatenate([x,np.zeros(len(y)-len(x))])
    return x*(1-mez)+y*mez*np.sqrt((x**2).mean()/((y**2).mean()+1e-12))*1.4
def guarda(n,x,p=.9,q=4):
    x=norm(x,p); k=min(220,len(x)//4)
    a=f'{R}/originales/sonidos/{n}.wav'; wavfile.write(a,F,(x*32767).astype('int16'))
    subprocess.run(['ffmpeg','-v','error','-y','-i',a,'-ac','1','-c:a','libvorbis','-q:a',str(q),f'{R}/sonidos/{n}.ogg'],check=True)
    print(f'{n:14s}{len(x)/F:6.2f}s rms {np.sqrt((x**2).mean()):.3f}')
def bucle(x,c=1.5):
    c=int(c*F); w=np.linspace(0,1,c); y=x[:-c].copy(); y[:c]=x[:c]*np.sqrt(w)+x[-c:]*np.sqrt(1-w); return y
def env(n,a,d): t=np.arange(int(n))/F; return np.minimum(t/a,1)*np.exp(-t/d)
def pon(b,x,s):
    i=int(s*F); m=min(len(x),len(b)-i); b[i:i+m]+=x[:m]
def voz(txt):
    f=tempfile.mktemp('.wav'); subprocess.run(['pico2wave','-l','es-ES','-w',f,txt],check=True); r,x=wavfile.read(f); os.remove(f)
    x=resample_poly(x/32768.,441,160); i=np.where(abs(x)>.01)[0]; return x[max(0,i[0]-400):i[-1]+800]
def mundo(x,f0=None,est=None,form=1.,asp=0.,brillo=0.):
    """f0: funcion(tiempo 0..1, f0 original); est: lista de (fraccion original, segundos)"""
    x=np.ascontiguousarray(x,dtype=float); f,t=pw.harvest(x,F); sp=pw.cheaptrick(x,f,t,F); ap=pw.d4c(x,f,t,F); n=len(f)
    if est:
        fr=[a for a,_ in est]; se=np.cumsum([b for _,b in est]); m=int(se[-1]/.005); idx=np.interp(np.arange(m)*.005,se,fr)*(n-1)
        i0=idx.astype(int); i1=np.minimum(i0+1,n-1); w=(idx-i0)[:,None]
        sp=np.exp(np.log(sp[i0])*(1-w)+np.log(sp[i1])*w); ap=ap[i0]*(1-w)+ap[i1]*w; f=np.where((f[i0]>0)&(f[i1]>0),f[i0]*(1-w[:,0])+f[i1]*w[:,0],0); n=m
    b=np.arange(sp.shape[1])
    if form!=1: sp=np.stack([np.interp(b/form,b,s) for s in sp]); ap=np.stack([np.interp(b/form,b,s) for s in ap])
    if brillo: sp=sp*(1+b/len(b)*22050/1000)[None]**brillo
    if f0: f=np.where(f>0,f0(np.linspace(0,1,n),f),0)
    ap=np.clip(ap+asp,0,1); return pw.synthesize(np.ascontiguousarray(f),np.ascontiguousarray(sp),np.ascontiguousarray(ap),F)
def temblor(n,c,hz): 
    k=np.interp(np.arange(n),np.arange(0,n+40,40*max(1,int(12/hz))),rng.standard_normal(len(np.arange(0,n+40,40*max(1,int(12/hz)))))); return 1+c*k
# ---- voces
lu=voz('Luka.'); L=len(lu)/F
f,t=pw.harvest(np.ascontiguousarray(lu),F); e=np.array([np.sqrt((lu[int(k*F):int(k*F)+220]**2).mean()) if int(k*F)+220<len(lu) else 0 for k in t])
m=slice(int(len(e)*.35),int(len(e)*.75)); corte=(m.start+int(np.argmin(e[m])))/len(e); print('duracion',round(L,2),'corte k',round(corte,2))
u,a=corte*.62,min(.97,corte+(1-corte)*.45)
def fg(x,f): 
    n=len(x); b=np.interp(x,[0,.10,.32,.46,.55,.80,1],[430,640,700,610,760,650,380]); vib=1+.022*np.sin(2*np.pi*6.3*np.cumsum(np.full(n,.005)))
    return b*vib*(1+.012*rng.standard_normal(n))
g=mundo(lu,fg,[(0,.0),(u*.7,.12),(u*1.05,.75),(corte,.20),(corte+(a-corte)*.45,.10),(a,.18),(min(a+.03,.99),1.15),(1,.35)],1.03,.10,.9)
g=norm(g); g=np.tanh(g*2.6)*.7; g*=1+.18*fil(rn(len(g)),'lowpass',70)/.05*.1
gr=sala(fil(g,'highpass',260),3.4,3800,.62,.05); guarda('grito',gr,.95,5)
guarda('grito_lejos',sala(fil(g,'lowpass',1300),4.,1500,.8,.09),.6)
ah=voz('a, a, a.'); seg=ah[:int(.32*F)]
def sollozo(d,f1,f2,as_): return mundo(seg,lambda x,f:np.interp(x,[0,.2,1],[f1*.86,f1,f2])*temblor(len(x),.035,6),[(.12,0.),(.45,d*.5),(.8,d*.5)],1.04,as_)
ll=np.zeros(int(9.5*F)); s=.2
for gru in range(3):
    asp=fil(rn(.55*F),'bandpass',[900,4200])*np.interp(np.linspace(0,1,int(.55*F)),[0,.6,.9,1],[0,1,.6,0]); pon(ll,asp*.10*np.repeat(1+.5*np.sign(np.sin(np.arange(len(asp))/F*60)),1),s); s+=.62
    for k in range(4-gru%2):
        d=.24+.05*rng.random()+(.25 if k==3-gru%2 else 0); q=sollozo(d,430-34*k-15*gru,300-20*k,.35); q=norm(q)*np.interp(np.linspace(0,1,len(q)),[0,.1,.5,1],[0,1,.6,0]); pon(ll,q*(.8-.12*k),s); s+=d+.09
    s+=.75
guarda('llanto',sala(fil(ll,'lowpass',3200),2.6,2600,.6,.03),.75)
ma=voz('¿Mamá?'); 
guarda('luka_mama',sala(mundo(ma,lambda x,f:f*1.62,None,1.22,.16),1.4,3000,.35),.6)
sus=mundo(lu,lambda x,f:f*0,[(0,0.),(corte,.55),(1,.75)],1.05,1.); sus=norm(sus*np.interp(np.linspace(0,1,len(sus)),[0,.1,.9,1],[.4,1,1,0]))
guarda('susurro',sala(fil(sus,'highpass',500),1.0,5000,.25),.7)
# ---- radio
def estat(n):
    x=fil(rn(n),'bandpass',[350,5200])*.35*(1+.5*cafe(n)); 
    for k in rng.integers(0,int(n)-600,int(n/F*9)): x[k:k+400]+=rn(400)*np.exp(-np.arange(400)/70)*rng.uniform(.5,1.6)
    return np.tanh(2.5*x+.1*np.sin(2*np.pi*120*np.arange(int(n))/F))
guarda('estatica',bucle(estat(7.5*F)),.6)
def rad(x): return np.tanh(3*norm(fil(fil(x,'highpass',480,3),'lowpass',2300,3)))
n=int(9*F); t=np.arange(n)/F; ps=.42*estat(n)*np.interp(t,[0,.4,1.5,3,6.4,8.2,8.97,9],[1.4,.8,.5,.45,.5,1.5,1.9,0])
het=np.sin(2*np.pi*np.cumsum(np.interp(t,[0,.8,1.6,5.8,7,9],[2600,900,380,340,900,210]))/F)*np.interp(t,[0,.3,1.6,5.5,7,9],[.25,.18,.03,.05,.22,.1]); ps+=het
x=voz('Mamá está aquí.'); pon(ps,rad(mundo(x,lambda q,f:f*.62*temblor(len(q),.03,3),None,.9,.3))[::-1]*.45,1.5)
x=voz('No voltees.'); pon(ps,rad(mundo(x,lambda q,f:f*.55*temblor(len(q),.05,3),[(0,0.),(1,len(x)/F*1.35)],.86,.45))*.75,3.7)
pon(ps,rad(mundo(lu,lambda q,f:f*.5,[(0,0.),(1,1.3)],.84,.5))*.9,6.2)
pon(ps,rad(ll[int(1*F):int(3.5*F)])*.25,4.8)
guarda('psicofonia',ps,.85,5)
# ---- casa
n=int(26*F); t=np.arange(n)/F
v=fil(cafe(n),'bandpass',[90,500])*(1+.8*np.sin(2*np.pi*t/9.7))*(1+.4*np.sin(2*np.pi*t/4.1+1)); am=norm(v)*.30
for f0,a0 in((41.,.26),(43.3,.20),(61.7,.10),(87.2,.05)): am+=a0*np.sin(2*np.pi*f0*t+2*np.sin(2*np.pi*t/13))*(1+.4*np.sin(2*np.pi*t/7.3+f0))
def cruje(d,f1,f2,den):
    n=int(d*F); y=np.zeros(n+4000); s=0.
    while s<d-.01:
        k=s/d; f=np.interp(k,[0,.5,1],[f1,f2,f1*.8]); l=700; q=np.arange(l)/F
        gn=np.sin(2*np.pi*f*q)*np.exp(-q*260)+.6*np.sin(2*np.pi*f*2.37*q)*np.exp(-q*380)+.25*np.sin(2*np.pi*f*4.1*q)*np.exp(-q*500); i=int(s*F); y[i:i+l]+=gn*np.sin(np.pi*k)**.5*rng.uniform(.5,1); s+=1/(den*np.interp(k,[0,.4,1],[.6,1.3,.7])*rng.uniform(.8,1.2))
    return y
for s in(4.2,11.5,17.8): pon(am,norm(sala(cruje(rng.uniform(.5,1.),rng.uniform(280,480),620,60),1.8,2200,.8))*.09,s)
# (sin sonido de fondo: la casa es muda)
guarda('rechinido',sala(cruje(1.9,420,980,115),1.8,4000,.45),.75)
guarda('puerta_ropero',np.concatenate([sala(cruje(.55,360,640,80),.7,3000,.3)[:int(.75*F)],fil(rn(.25*F),'lowpass',420)*env(.25*F,.001,.045)*4]),.7)
def paso(gr,cr):
    n=int(.5*F);q=np.arange(n)/F; y=np.sin(2*np.pi*(gr*q-14*q*q))*np.exp(-q*17)+.5*fil(rn(n),'lowpass',gr*7)*np.exp(-q*42)*3+.08*fil(rn(n),'highpass',1500)*np.exp(-q*110)
    if cr: pon(y,norm(cruje(.28,rng.uniform(220,400),520,70))*cr,.05)
    return y
for i in range(3):
    guarda(f'paso_luka{i+1}',fil(paso(rng.uniform(105,135),.05 if i else .22),'lowpass',2400),.45); guarda(f'paso_lejos{i+1}',sala(paso(rng.uniform(52,64),.35),1.6,1600,.4),.95)
def lat(d): n=int(d*F);q=np.arange(n)/F; return np.sin(2*np.pi*(58*q-40*q*q))*np.exp(-q*19)+.25*fil(rn(n),'lowpass',150)*np.exp(-q*30)
y=np.zeros(int(.8*F)); pon(y,lat(.3),.01); pon(y,lat(.3)*.7,.24); guarda('latido',np.tanh(y*2),.9)
n=int(3.2*F); q=np.arange(n)/F; e=np.maximum(0,np.sin(2*np.pi*q/1.6))**1.3
guarda('respira_luka',(fil(rn(n),'bandpass',[1100,3800])*e*(q%1.6<.8)+fil(rn(n),'bandpass',[700,2400])*np.maximum(0,-np.sin(2*np.pi*q/1.6))**1.6*.8),.5)
n=int(5*F); q=np.arange(n)/F; b=fil(rn(n),'bandpass',[180,900])*(.6+.4*np.sign(np.sin(2*np.pi*31*q+2*np.sin(q*9))))
guarda('respira_afuera',sala(b*np.interp(q,[0,1.5,2.1,2.6,4.3,5],[0,1,.1,.1,.8,0]),.8,1200,.35),.7)
guarda('clic',(fil(rn(.08*F),'highpass',1800)*env(.08*F,.0003,.004)+np.pad(fil(rn(.05*F),'highpass',2500)*env(.05*F,.0003,.003),(int(.03*F),0))[:int(.08*F)]),.4)
q=np.arange(int(.5*F))/F; me=sum(a*np.sin(2*np.pi*f*q)*np.exp(-q*d) for f,a,d in((1830,.5,22),(2970,.35,30),(4410,.2,40),(640,.4,35))); guarda('metal',me+.4*fil(rn(len(q)),'highpass',2000)*np.exp(-q*200),.5)
n=int(4.5*F); q=np.arange(n)/F
go=np.tanh(2.2*np.sin(2*np.pi*(36*q+14*(1-np.exp(-q*5))/5))*np.exp(-q*1.1))+.35*fil(rn(n),'lowpass',240)*np.exp(-q*3)
for f0 in(233,247.5,262,349,371): go+=.055*np.sin(2*np.pi*f0*q*(1-.012*q)+3*np.sin(2*np.pi*4.7*q)*.1)*np.minimum(q/.03,1)*np.exp(-q*.9)
guarda('golpe',go*np.interp(q,[0,3.5,4.5],[1,1,0]),.9)
# ---- intro
rng=np.random.default_rng(12)
def lluvia(n,b):
    x=fil(fil(rn(n),'highpass',500),'lowpass',7500)*.16*(1+.25*cafe(n))
    for k in rng.integers(0,int(n)-900,int(n/F*b)): m=rng.integers(150,700); x[k:k+m]+=np.sin(2*np.pi*rng.uniform(900,3800)*np.arange(m)/F)*np.exp(-np.arange(m)/(m*.18))*rng.uniform(.05,.28)
    return x+.10*norm(fil(cafe(n),'lowpass',260))
x=lluvia(9.5*F,55); guarda('lluvia',bucle(x),.55)
guarda('lluvia_dentro',bucle(fil(fil(lluvia(9.5*F,30),'lowpass',620),'lowpass',900)),.5)
n=int(4.6*F); q=np.arange(n)/F
rev=np.interp(q,[0,1.2,1.5,2.0,2.3,2.9,3.3,3.9],[27,26,17,24,12,17,7,3]); fa=2*np.pi*np.cumsum(rev)/F
mo=np.tanh(3*(np.sin(fa)+.6*np.sin(2*fa+.4)+.4*np.sin(3*fa+1)+.3*np.sin(5.03*fa)))*np.interp(q,[0,.3,1.3,3.3,3.9,4.6],[0,1,.9,.7,0,0])
mo=fil(mo,'lowpass',420)+.15*fil(rn(n),'bandpass',[200,1500])*(1+np.sin(fa))*np.interp(q,[0,.3,3,3.8],[0,1,.6,0])
for k in range(5): pon(mo,np.sin(2*np.pi*2300*np.arange(3000)/F)*np.exp(-np.arange(3000)/500)*.12,3.75+k*.13)
guarda('motor',mo,.7)
def carro(): 
    m=int(.6*F);z=np.arange(m)/F; return np.sin(2*np.pi*(88*z-60*z*z))*np.exp(-z*16)+.6*fil(rn(m),'lowpass',900)*np.exp(-z*32)*2+.12*fil(rn(m),'highpass',2200)*np.exp(-z*70)
y=np.zeros(int(1.9*F)); pon(y,carro(),0); pon(y,carro()*.75,.85); guarda('puertas_carro',sala(y,.5,2500,.2),.7)
n=int(6.5*F); q=np.arange(n)/F
tr=fil(cafe(n),'bandpass',[28,240])*np.exp(-q*.75)*(1+.8*np.sin(2*np.pi*np.cumsum(2.2+1.5*cafe(n))/F))+.5*norm(fil(rn(n),'bandpass',[80,900]))*np.exp(-q*4.5)*.6
guarda('trueno',np.tanh(norm(tr)*2.2)*np.minimum(q/.02,1)*np.interp(q,[0,5,6.5],[1,1,0]),.85)
def golpe_madera(a,b,l): m=int(l*F);z=np.arange(m)/F; return np.sin(2*np.pi*a*z)*np.exp(-z*b)+.7*np.sin(2*np.pi*a*2.7*z)*np.exp(-z*b*1.6)+.5*fil(rn(m),'lowpass',1600)*np.exp(-z*b*3)
y=golpe_madera(62,11,.9); pon(y,golpe_madera(140,30,.3)*.5,.07); guarda('portazo',sala(np.tanh(y*1.8),2.4,2600,.45),.95)
y=np.zeros(int(1.7*F)); [pon(y,golpe_madera(185,34,.3)*a,s_) for s_,a in((0,.8),(.42,1),(.84,.9))]; guarda('toquidos',sala(y,1.6,2200,.4),.75)
def habla(txt,rit=1.08,asp=.10,cuarto=None):
    v=voz(txt); v=mundo(v,lambda x,f:190+(f-np.median(f[f>0]))*.8 if (f>0).any() else f,[(0,0.),(1,len(v)/F*rit)],1.02,asp); v=fil(v,'highpass',130)
    return sala(v,*cuarto) if cuarto else np.concatenate([v,np.zeros(int(.2*F))])
guarda('mama_ven',habla('Ven, mi amor. Ahí hay luz.'),.7)
guarda('mama_mano',habla('No me sueltes la mano.',1.12,.18),.6)
guarda('mama_hola',habla('¿Hola? ¿Hay alguien?',1.1,.05,(1.8,3000,.35)),.75)
guarda('mama_quieto',habla('Quédate aquí, mi amor. No te muevas. No tardo.',1.14,.14,(1.2,3200,.18)),.75)
# el radio cuando Luka lo toca: la senal casi entra y se vuelve a ir
n=int(1.7*F); q=np.arange(n)/F; y=fil(rn(n),'bandpass',[500,3600])*np.interp(q,[0,.12,.3,1.1,1.25,1.7],[.5,.10,.03,.03,.5,.4])
y+=np.sin(2*np.pi*np.cumsum(np.interp(q,[0,.35,1.7],[1900,620,900]))/F)*np.interp(q,[0,.05,.4,.6],[0,.10,.05,0])
x=rad(mundo(voz('Luka.'),lambda a,f:f*.8,None,1.0,.25)); pon(y,x[:int(.62*len(x))]*.8,.42)
guarda('radio_luka',y,.7)
