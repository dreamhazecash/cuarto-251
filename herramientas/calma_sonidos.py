# Puertas que no abren (grabacion propia), voces provisionales del inicio, la cortina y el nino que corre.
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
exec('def golpe_madera'+T.split('def golpe_madera')[1].split('\n')[0])
exec('def habla'+T.split('def habla')[1].split("\nguarda('mama_hola'")[0])
import scipy.io.wavfile as wv
rng=np.random.default_rng(311)
# --- la manija y los jalones: menos retumbo y un poco de pasillo
r,k=wv.read(D_+'/../arte/originales/voces/puerta_cerrada.wav'); assert r==F
k=fil(fil(k/32768.,'highpass',95),'highpass',95); k=k+.9*fil(k,'highpass',900)
def orilla(x,a=.006,b=.10): x=x.copy(); i,j=int(a*F),int(b*F); x[:i]*=np.linspace(0,1,i); x[-j:]*=np.linspace(1,0,j); return x
def jalon(n,a,b,p,seg=1.1): q=orilla(k[int(a*F):int(b*F)]); q=np.tanh(q/abs(q).max()*1.6); guarda(n,sala(q,seg,3000,.28),p)
jalon('cerrada1',.90,2.62,.62)   # la manija, suave
jalon('cerrada2',4.68,5.35,.68)
jalon('cerrada3',6.02,6.95,.74)
jalon('cerrada4',7.38,8.10,.80)
jalon('cerrada_sacude',2.92,4.02,.86,1.4)
jalon('cerrada_fuerte',8.18,9.18,.95,1.6)
q=orilla(k[int(1.18*F):int(1.34*F)],.002,.06); guarda('pestillo',sala(q/abs(q).max(),1.2,3200,.35),.45)
# --- voces
guarda('mama_correle',habla('¡Córrele! ¡No te separes de mí!',.90,.12,(1.0,3400,.14)),.85)
m_=mundo(voz('¿Mami?'),lambda x,f:f*1.62,None,1.22,.18); guarda('luka_mami',sala(m_,1.5,3000,.34),.55)
v=voz('Mamá.'); m_=mundo(v,lambda x,f:np.where(f>0,np.median(f[f>0])*1.52*(1.02-.10*x),0) if (f>0).any() else f,[(0,0.),(1,len(v)/F*.86)],1.22,.24); guarda('luka_mama',sala(m_,.8,2800,.16),.5)
# --- respiracion desesperada y el aire que suelta despues
def aire(d,mete): n=int(d*F); z=np.linspace(0,1,n); return fil(rn(n),'bandpass',[1200,4200] if mete else [600,2300])*np.sin(np.pi*z**.8)**1.4*(1. if mete else .85)
y=np.zeros(int(4.0*F)); s_=0.
while s_<3.5: d=rng.uniform(.27,.34); pon(y,aire(d,True)*rng.uniform(.8,1),s_); s_+=d+.03; d=rng.uniform(.26,.36); pon(y,aire(d,False),s_); s_+=d+.05
guarda('respira_rapido',y,.55)
y=np.zeros(int(2.6*F)); pon(y,aire(.7,True)*.8,0); n=int(1.6*F); z=np.linspace(0,1,n); pon(y,fil(rn(n),'bandpass',[480,1900])*np.interp(z,[0,.08,.5,1],[0,1,.45,0])*(1+.35*np.sin(2*np.pi*7*z*1.6)*np.exp(-z*2)),.80); guarda('suspiro',y,.5)
# --- la cortina, argolla por argolla
y=np.zeros(int(5.0*F)); s_=.10
while s_<4.4:
    for i in range(rng.integers(2,6)):
        m=int(.09*F); z=np.arange(m)/F; f=rng.uniform(2400,4300); pon(y,(np.sin(2*np.pi*f*z)+.6*np.sin(2*np.pi*f*1.47*z)+.5*rn(m)*np.exp(-z*200))*np.exp(-z*rng.uniform(45,90))*rng.uniform(.15,.6),s_); s_+=rng.uniform(.03,.09)
    s_+=rng.uniform(.18,.42)
n=len(y); y+=fil(rn(n),'bandpass',[900,3200])*.05*np.abs(fil(rn(n),'lowpass',5))*30*np.interp(np.arange(n)/F,[0,.2,4.2,4.8],[0,1,1,0]); guarda('cortina',sala(y,.9,4200,.28),.5)
# --- pies descalzos corriendo (provisional)
def pie(a): m=int(.13*F); z=np.arange(m)/F; return a*(np.sin(2*np.pi*rng.uniform(88,112)*z)*np.exp(-z*48)+.55*fil(rn(m),'bandpass',[250,1500])*np.exp(-z*75)*np.minimum(1,z/.0015))
y=np.zeros(int(1.9*F)); [pon(y,pie(.75+.25*(i%2)+rng.uniform(-.1,.1)),.03+i*.158+rng.uniform(-.010,.010)) for i in range(9)]; guarda('corre_nino',sala(y,1.3,2200,.34),.8)
