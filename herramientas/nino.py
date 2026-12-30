# El nino que corre: solo se ve como sombra. Mide 1.18 m y corre hacia -Z.
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'modelos.py')).read().split("esculpe('oso'")[0]); T=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'modelos.py')).read(); exec('def sec'+T.split('def sec')[1].split('\ndef m_cuerpo')[0])
def cuerpo(p):   # origen en la cadera, y = 0
    an=np.arctan2(p[...,0],p[...,2])
    d=sec(p,[(-.10,.118,.096,0),(0,.112,.088,0),(.10,.100,.078,0),(.20,.108,.078,0),(.29,.112,.070,0),(.335,.085,.055,0),(.36,.04,.04,0)])-.005*np.sin(an*6+p[...,1]*14)
    for s in(-1,1): d=smin(d,cap(p,(s*.06,.325,0),(s*.112,.305,0),.034,.036),.02)
    d=smin(d,cap(p,(0,.33,0),(0,.42,-.012),.033,.031),.02); d=smin(d,eli(p,(0,.515,-.020),(.078,.100,.090)),.015)
    pelo=eli(p,(0,.545,-.004),(.092,.088,.102)); pelo=pelo-.007*np.sin(p[...,0]*95+p[...,1]*40)*np.sin(p[...,2]*90+p[...,1]*55)
    return smin(d,pelo,.008)
def muslo(p): return smin(cap(p,(0,.02,0),(0,-.25,0),.060,.043),cap(p,(0,.02,0),(0,-.16,0),.068,.066),.015)
def pierna(p): d=smin(cap(p,(0,0,0),(0,-.24,.012),.041,.026),cap(p,(0,-.265,.02),(0,-.275,-.085),.026,.019),.02); return d
def brazo(p): d=smin(cap(p,(0,0,0),(0,-.165,.02),.036,.029),cap(p,(0,-.165,.02),(0,-.155,-.13),.028,.021),.015); return smin(d,eli(p,(0,-.150,-.170),(.017,.026,.034)),.01)
esculpe('nino_cuerpo',cuerpo,(-.18,-.13,-.16),(.18,.68,.16),.005,2000,2)
esculpe('nino_muslo',muslo,(-.09,-.32,-.09),(.09,.11,.09),.005,400)
esculpe('nino_pierna',pierna,(-.06,-.32,-.13),(.06,.06,.07),.004,450)
esculpe('nino_brazo',brazo,(-.05,-.22,-.22),(.05,.05,.07),.004,450)
