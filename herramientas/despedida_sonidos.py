# Los ultimos alientos y el "te amo". Provisional, de computadora, hasta grabar la voz de verdad
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
import scipy.signal as sg
r0=rng
def rn(n): return r0.standard_normal(int(n))
rng=np.random.default_rng(3)
def reson(x,fs,bs,am):
    y=np.zeros(len(x))
    for f,b,a in zip(fs,bs,am): r_=np.exp(-np.pi*b/F); y+=a*sg.lfilter([1-r_],[1,-2*r_*np.cos(2*np.pi*f/F),r_*r_],x)
    return y
def aliento(d,mete,tiembla=.0):
    n=int(d*F); z=np.linspace(0,1,n); x=rn(n)
    y=reson(x,[1250,2500,3700,5200],[320,420,600,900],[.8,1.,.55,.25]) if mete else reson(x,[620,1500,2650,3900],[260,300,450,700],[1.,.75,.35,.15])
    e=np.interp(z,[0,.25,.75,1],[0,.55,1,0]) if mete else np.interp(z,[0,.10,.35,1],[0,1,.55,0])**1.2
    te=1+tiembla*np.sin(2*np.pi*np.cumsum(9+3*np.interp(z,np.linspace(0,1,9),rng.uniform(-1,1,9)))/F)
    gr=.85+.15*np.interp(z,np.linspace(0,1,int(d*14)+2),rng.uniform(-1,1,int(d*14)+2)); y=y*e*np.clip(te,0,2)*gr; return y/abs(y).max()
def teamo(voz_,sem):
    # se arma encima de una voz de computadora, pero casi sin cuerdas: asi no suena a robot
    v=voz('Te amo.'); v=np.ascontiguousarray(np.pad(v,(int(.03*F),int(.05*F)))); f,t=pw.harvest(v,F,f0_floor=70,f0_ceil=450); sp=pw.cheaptrick(v,f,t,F); K=sp.shape[1]; k=np.arange(K); sp=np.array([np.interp(k/1.04,k,q) for q in sp])
    a0=max(0,np.flatnonzero(f>0)[0]-1); M=len(f)-a0; lar=3.6; m=int(M*lar); u=a0+np.interp(np.linspace(0,1,m),[0,.30,.62,1],[0,.24,.60,1])*(M-1); i=u.astype(int); sp=sp[i]; vo=np.ones(m,bool); vo[:3]=False; vo[int(.90*m):]=False; z=np.linspace(0,1,m); q=np.random.default_rng(sem)
    f0=np.where(vo,np.interp(z,[0,.25,.55,1],[196,205,182,150])*(1+.016*np.convolve(q.normal(size=m),np.ones(9)/3,'same')+.012*np.sin(2*np.pi*5.2*np.arange(m)*.005)),0)
    ap=np.clip(np.linspace(0,1,K)[None,:]**.45*np.interp(z,[0,.4,1],[.95,1.05,1.6])[:,None]+.05,.02,1); ap=np.repeat(ap,1,0)
    con=pw.synthesize(f0.copy(order='C'),sp.copy(order='C'),ap.copy(order='C'),F); sin_=pw.synthesize(np.zeros(m),sp.copy(order='C'),np.ones_like(sp),F)
    n=min(len(con),len(sin_)); sin_=fil(sin_[:n],'highpass',350); con=fil(con[:n],'highpass',110); w=np.interp(np.linspace(0,1,n),[0,.35,.70,.88,1],[.8,1,.7,.15,0])
    y=voz_*w*con/np.sqrt((con**2).mean())+(1.15-.95*voz_)*sin_/np.sqrt((sin_**2).mean()); y*=np.interp(np.linspace(0,1,n),[0,.035,.45,.8,1],[.15,1,.85,.45,0]); y=fil(y,'lowpass',6500); y/=abs(y).max(); b=int(.045*F); te=fil(rn(b),'bandpass',[2600,7000])*np.exp(-np.arange(b)/F*110); e_=np.array([np.sqrt((y[j:j+441]**2).mean()) for j in range(0,len(y)-441,441)]); on=int(np.flatnonzero(e_>.30*e_.max())[0]*441); on=max(0,on-int(.03*F)); y=y[on:].copy(); h=int(.03*F); y[:h]*=np.linspace(0,1,h); y=np.concatenate([np.zeros(int(.022*F)),y]); y[:b]+=te/abs(te).max()*.20; return y
def despedida(n,voz_,sem):
    # ocho segundos: un respiro que le cuesta, el "te amo" y el aire que se acaba
    global rng; rng=np.random.default_rng(sem); y=np.zeros(int(10*F)); s_=.12; pon(y,aliento(.75,True,.35)*.34,s_); s_+=.80; pon(y,aliento(1.0,False,.18)*.40,s_); s_+=1.0+.55
    pon(y,aliento(.55,True,.55)*.36,s_); s_+=.60; t=teamo(voz_,sem); pon(y,t*.80,s_); a=s_; s_+=len(t)/F+.85
    pon(y,aliento(2.35,False,.06)*.32,s_); s_+=2.35; y=y[:int((s_+.15)*F)]
    y=fil(fil(y,'highpass',90),'lowpass',7500); y=sala(y,.45,2600,.10,.008)[:len(y)]; c=int(.12*F); y[-c:]*=np.linspace(1,0,c); guarda(n,y,.85)
despedida('te_amo',.95,34)
