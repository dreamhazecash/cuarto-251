# Sonidos de los cuartos nuevos. Usa las funciones de sonidos.py. Provisionales.
import os; T=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
exec('def cruje'+T.split('def cruje')[1].split('for s in(4.2')[0]); exec('def golpe_madera'+T.split('def golpe_madera')[1].split('\n')[0])
rng=np.random.default_rng(60)
def cl(f,d,a=1.): m=int(.12*F); z=np.arange(m)/F; return a*(fil(rn(m),'bandpass',[f*.6,f*1.6])*np.exp(-z*d)+.4*np.sin(2*np.pi*f*z)*np.exp(-z*d*.8))
y=np.zeros(int(1.1*F)); pon(y,cl(1500,60,.6),0); pon(y,cl(900,45),.09); pon(y,golpe_madera(150,32,.3)*.35,.12); guarda('manija',sala(y,.7,3000,.25),.55)
y=np.zeros(int(1.0*F)); [pon(y,cl(1100,50,a)+np.pad(golpe_madera(170,40,.1),(0,int(.12*F)-int(.1*F)))[:int(.12*F)]*.5,q) for q,a in((0,.8),(.11,1),(.30,.7),(.40,.9))]; guarda('cerrada',sala(y,.9,2800,.3),.7)
y=golpe_madera(95,20,.6); pon(y,cl(1300,60,.5),.05); guarda('cierra',sala(y,1.2,2200,.35),.7)
y=np.zeros(int(.75*F)); k=int(.5*F); pon(y,fil(rn(k),'bandpass',[180,1100])*np.sin(np.pi*np.linspace(0,1,k))**.6*.5,0); pon(y,norm(cruje(.45,240,420,90))*.25,.02); pon(y,golpe_madera(130,40,.2)*.7,.48); guarda('cajon',sala(y,.6,2600,.2),.6)
k=int(.7*F); guarda('papel_suena',fil(rn(k)*np.abs(fil(rn(k),'lowpass',22))*8,'highpass',1700)*np.interp(np.linspace(0,1,k),[0,.1,.6,1],[0,1,.6,0]),.4)
def agua(n):
    x=fil(rn(n),'bandpass',[700,8500])*.35*(1+.2*cafe(n))+.25*fil(rn(n),'bandpass',[180,700])
    for q in rng.integers(0,int(n)-900,int(n/F*120)): m=rng.integers(120,500); x[q:q+m]+=np.sin(2*np.pi*rng.uniform(700,2600)*np.arange(m)/F)*np.exp(-np.arange(m)/(m*.2))*rng.uniform(.1,.35)
    return x
guarda('regadera',bucle(sala(agua(6*F),.9,4500,.3)[:int(6*F)]),.55)
n=int(1.6*F); z=np.arange(n)/F; y=np.sin(2*np.pi*np.cumsum(np.interp(z,[0,.3,.9,1.6],[70,120,95,60]))/F)*np.interp(z,[0,.1,.9,1.4],[0,.6,.5,0])*(1+.6*np.sign(np.sin(2*np.pi*17*z)))+.3*fil(rn(n),'bandpass',[300,1500])*np.interp(z,[0,.9,1.5,1.6],[0,.2,1,.6]); guarda('tuberia',sala(y,1.,1800,.35),.6)
y=np.zeros(int(3.2*F)); pon(y,golpe_madera(120,26,.5)*.8,0); pon(y,fil(rn(.5*F),'highpass',2500)*env(.5*F,.0005,.07)*1.3,.03)
for i in range(130):
    s_=.03+rng.exponential(.28); f=rng.uniform(2200,9500); m=int(rng.uniform(.04,.22)*F); q=np.arange(m)/F
    pon(y,(np.sin(2*np.pi*f*q)+.6*np.sin(2*np.pi*f*1.51*q))*np.exp(-q*rng.uniform(25,90))*rng.uniform(.08,.45)*np.exp(-s_*1.1),min(s_,2.8))
guarda('vidrio',sala(np.tanh(y*1.4),1.1,7000,.3),.95)
ah=voz('a, a, a.'); seg=ah[:int(.32*F)]; y=np.zeros(int(11*F))
for s_,d,a,b_,v in((.2,2.6,300,205,.8),(3.5,2.1,335,190,1.),(6.3,3.6,285,150,.9)):
    q=mundo(seg,lambda x,f:np.interp(x,[0,.15,.5,1],[a*.9,a,a*.93,b_])*temblor(len(x),.03,5),[(.12,0.),(.45,d*.5),(.8,d*.5)],1.05,.42); q=norm(q)*np.interp(np.linspace(0,1,len(q)),[0,.12,.5,1],[0,1,.7,0]); pon(y,q*v,s_)
guarda('lamento',sala(fil(fil(y,'lowpass',2300),'highpass',170),3.2,1900,.72,.05),.7)
n=int(4.4*F); y=np.zeros(n)
for q,f,a in((.15,300,1.),(1.25,410,.8),(2.35,295,1.),(3.45,405,.8)): pon(y,norm(cruje(.55,f,f*1.35,75))*a*.7,q); pon(y,golpe_madera(75,24,.3)*.35*a,q+.30)
guarda('mecedora',sala(y,.9,2600,.3)[:n],.65); y=np.zeros(int(1.4*F)); pon(y,norm(cruje(.8,290,400,70)),0); guarda('mecedora_una',sala(y,1.6,1800,.5),.6)
