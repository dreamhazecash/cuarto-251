# Puertas y silla. Todo sale de grabaciones propias (arte/originales/voces, no se suben a GitHub),
# a su velocidad y sin eco. Solo la entrada de la casa y el 251 van mas lentos y pesados.
import os; D_=os.path.dirname(os.path.abspath(__file__)); T=open(os.path.join(D_,'sonidos.py')).read(); exec(T.split('# ---- voces')[0])
import scipy.io.wavfile as wv, scipy.signal as sg
rng=np.random.default_rng(130)
def lee_(n): r,x=wv.read(D_+'/../arte/originales/voces/'+n+'.wav'); x=x/32768.; g=np.gcd(r,F); return sg.resample_poly(x,F//g,r//g)
def orilla(x,a=.01,b=.03): x=x.copy(); i,j=int(a*F),int(b*F); x[:i]*=np.linspace(0,1,i); x[-j:]*=np.linspace(1,0,j); return x
def corta(x,a,b,i=.01,j=.1): return orilla(x[int(a*F):int(b*F)],i,j)
nv=lambda x,k: np.interp(np.arange(0,len(x),k),np.arange(len(x)),x)
# los golpes de puerta son casi puro grave: sin esto no se oirian en la bocina de un celular
def cuerpo(x,g=2.6): return .75*fil(x,'highpass',45)+g*fil(x,'highpass',260,1)
# --- manijas: dos giros de verdad. Cortas para Luka; completas cuando la mueve alguien mas
m=fil(lee_('manija_giro'),'highpass',90)
g1=corta(m,2.93,3.72,.05,.20); g2=corta(m,5.78,6.60,.06,.20); g1/=abs(g1).max(); g2/=abs(g2).max()
guarda('manija1',g1,.60); guarda('manija2',g2,.60); q=corta(m,4.98,6.62,.05,.2); guarda('manija_lenta',np.tanh(q/abs(q).max()*2.2),.70)
# --- cerrar: el golpe grave y el clac de la chapa
c=lee_('puerta_cierra'); clac=corta(m,3.24,3.46,.004,.12); clac/=abs(clac).max()
for i,(a,b) in enumerate([(2.08,3.02),(7.20,8.02)]):
    q=cuerpo(corta(c,a,b,.02,.25)); q/=abs(q).max(); y=np.zeros(len(q)+int(.1*F)); pon(y,q,0); pon(y,clac*(.34,.26)[i],.13); guarda(f'cierra{i+1}',y,.80)
# --- azotarla: el tercero es el mas fuerte, el segundo el mas limpio
z=lee_('puerta_azota')
for n,a,b in(('azota_251',8.80,10.35),('azota_bano',4.86,6.20),('azota_final',1.12,2.55)):
    q=cuerpo(corta(z,a,b,.01,.4)); guarda(n,np.tanh(q/abs(q).max()*1.7),.97)
# --- rechinidos
r=fil(lee_('rechinido')[int(.26*F):int(2.92*F)],'highpass',110); r=orilla(r,.04,.12); r/=abs(r).max()
guarda('rechina_251',sala(orilla(nv(r,.76),.10,.35),1.2,2800,.22),.80)              # el 251, pesada
guarda('rechina_251b',sala(orilla(nv(r[int(.30*F):],.62),.15,.6),1.3,2500,.26),.80) # la misma, cerrandose despacio
guarda('rechina_mucho',orilla(r,.03,.10),.80)                                       # el radio: tal cual
guarda('rechina_menos',corta(r,.95,2.15,.10,.35),.62)                               # el bano
guarda('rechina_poco1',corta(r,1.55,2.10,.12,.25),.40); guarda('rechina_poco2',corta(r,.62,1.05,.10,.22),.40); guarda('rechina_poco3',corta(r,2.05,2.58,.12,.25),.40)
guarda('rechina_cierra',orilla(r[int(1.25*F):int(2.15*F)][::-1],.12,.12),.50)
# el ropero
k=fil(lee_('puerta_cerrada'),'highpass',95); k=corta(k,1.18,1.34,.002,.06); k/=abs(k).max()
y=np.zeros(int(1.25*F)); pon(y,k*.30,0); pon(y,corta(r,.45,1.55,.05,.35),.06); guarda('puerta_ropero',y,.60)
# una cama vieja: dos tronidos cortitos
y=np.zeros(int(1.3*F)); pon(y,corta(r,.98,1.30,.03,.12)*.9,.0); pon(y,corta(r,1.62,2.02,.04,.20)[::-1]*.6,.52); guarda('cama_truena',y,.55)
# --- la silla se cae, rebota y se queda quieta
s=lee_('silla_cae'); s=fil(corta(s,4.28,6.42,.01,.35),'highpass',45); s/=abs(s).max(); guarda('silla_cae',np.tanh(s*1.5),.95)
