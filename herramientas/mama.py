# La mama, solo para verse como sombra. Camina hacia -Z. Uso: python3 mama.py cuerpo piernas
import os,sys; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'modelos.py')).read().split('def oso(')[0])
def sec(p,tabla,k=.8):  # cuerpo por rebanadas: y, medio ancho, medio fondo, centro z
    T=np.array(tabla,float); y=p[...,1]; w,f,c=[np.interp(y,T[:,0],T[:,i]) for i in (1,2,3)]
    q=np.hypot(p[...,0]/w,(p[...,2]-c)/f); return np.maximum((q-1)*np.minimum(w,f)*k,np.maximum(T[0,0]-y,y-T[-1,0]))
def suave(tabla,n=60):
    from scipy.interpolate import PchipInterpolator as P
    T=np.array(tabla,float); y=np.linspace(T[0,0],T[-1,0],n); return np.c_[y,P(T[:,0],T[:,1:])(y)]
def an(p): return np.arctan2(p[...,0],p[...,2])
def cuello_cabeza(p,d):
    d=smin(d,cap(p,(0,1.36,.006),(0,1.485,-.008),.046,.039),.035)
    d=smin(d,eli(p,(0,1.575,-.020),(.066,.098,.086)),.015); return smin(d,cap(p,(0,1.525,-.060),(0,1.500,-.075),.036,.022),.03)
def hombros(p,d,x=.150,y=1.332,r=.040):
    for s in(-1,1): d=smin(d,cap(p,(s*.045,1.372,.004),(s*(x-.004),y-.006,.006),.050,r-.013),.055)
    return d
def a_cuerpo(p):  # abrigo largo con cinturon y cuello levantado
    y=p[...,1]; baja=np.clip((1.02-y)/.62,0,1); w=an(p)
    d=sec(p,suave([(.40,.228,.205,.030),(.55,.208,.184,.024),(.72,.188,.160,.016),(.88,.172,.140,.010),(.98,.142,.114,.006),(1.055,.114,.094,.002),(1.13,.126,.100,0),(1.22,.146,.106,0),(1.30,.150,.096,.004),(1.36,.112,.074,.006),(1.41,.050,.05,.004)]))
    d=d-baja*(.016*np.sin(w*6+y*2.5+.6)+.009*np.sin(w*11-y*4))+.014*baja**3*np.sin(w*2+1)
    d=hombros(p,d); c=sec(p,[(1.028,.126,.106,.002),(1.082,.126,.106,.002)]); d=np.minimum(d,c-.004)
    for a,b in (((.018,1.05,.108),(.055,.80,.190)),((.010,1.05,.108),(-.020,.855,.168))): d=np.minimum(d,cap(p,a,b,.014,.019))
    k=np.hypot(p[...,0]/1.05,p[...,2]-.002); r=np.interp(y,[1.36,1.49],[.072,.100]); k=np.maximum(np.abs(k-r)-.008,np.maximum(1.37-y,y-(1.478+.018*np.cos(w)))); k=np.maximum(k,-(p[...,2]+.045+abs(p[...,0])*.2)); d=smin(d,k,.010)
    return cuello_cabeza(p,d)
def mechon(p,d,P,r):
    P=np.array(P); m=np.all((p>P.min(0)-.05)&(p<P.max(0)+.05),-1); q=p[m]; e=np.full(len(q),9.,'float32')
    for i in range(len(P)-1): e=np.minimum(e,cap(q,P[i],P[i+1],r[i],r[i+1]))
    d[m]=smin(d[m],e,.007); return d
def melena(sem,n,largo,abre,ola,base):
    g=np.random.default_rng(sem); M=[]
    for i in range(n):
        th=np.deg2rad(g.uniform(-142,142)); atras=max(0,np.cos(th)); L=g.uniform(*largo)*(.62+.38*atras if abs(th)>1.9 else 1); f,f2=g.uniform(0,6.3,2); a=g.uniform(.6,1.4)*ola; P=[];r=[]; g0=g.uniform(.011,.019)
        for t in np.linspace(0,1,9):
            y=1.625-t*L; rx=np.interp(y,[1.0,1.20,1.33,1.43,1.52,1.60,1.66],[.120,.122,.120,.098,.088,.080,.045])*(1+abre*t*g.uniform(.7,1.2)); rz=np.interp(y,[1.0,1.20,1.33,1.43,1.52,1.60,1.66],[.128,.122,.108,.082,.088,.084,.04])
            P.append((rx*np.sin(th+.10*a*np.sin(6*t+f))+a*.016*np.sin(7.5*t+f)*t, y, rz*np.cos(th)*1.0-.004+a*.012*np.sin(8*t+f2)*t)); r.append(g0*(1-t)**.55+.0035)
        M.append((P,r))
    def f(p):
        d=eli(p,(0,1.588,.000),(.082,.097,.096)); 
        if base: d=smin(d,cap(p,(0,1.53,.040),(0,1.53-base,.058),.066,.040),.04)
        for P,r in M: d=mechon(p,d,P,r)
        return d
    return f
def muslo(p): return cap(p,(0,.02,0),(0,-.43,0),.078,.050)
def pantorrilla(p):  # desde la rodilla, con bota de tacon bajo
    d=smin(cap(p,(0,0,0),(0,-.14,.010),.050,.052),cap(p,(0,-.14,.010),(0,-.385,.012),.052,.037),.03); d=np.minimum(d,np.maximum(np.hypot(p[...,0],p[...,2]-.010)-.058,np.abs(p[...,1]+.120)-.014))
    d=smin(d,cap(p,(0,-.405,.008),(0,-.440,-.085),.036,.028),.03); d=smin(d,cap(p,(0,-.436,-.07),(0,-.447,-.145),.030,.019),.02); d=np.maximum(d,-.466-p[...,1])
    return np.minimum(d,np.maximum(np.hypot(p[...,0]/.024,(p[...,2]-.030)/.022)*.022-.022,np.maximum(-.468-p[...,1],p[...,1]+.40)))
J={'cuerpo':lambda:(esculpe('mama_cuerpo',a_cuerpo,(-.33,.38,-.27),(.33,1.70,.33),.0065,4200,2,cuida=True),esculpe('mama_pelo',melena(7,52,(.26,.50),.34,1.5,.12),(-.22,1.10,-.17),(.22,1.72,.22),.0045,5200,2,cuida=True)),
 'piernas':lambda:(esculpe('mama_muslo',muslo,(-.09,-.50,-.09),(.09,.11,.09),.005,300,2,cuida=True),esculpe('mama_bota',pantorrilla,(-.07,-.48,-.18),(.07,.06,.08),.004,1100,2,cuida=True))}
for k in sys.argv[1:]: J[k]()
