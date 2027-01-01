# Tina, lavabo e inodoro. Usa las funciones de modelos.py
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'modelos.py')).read().split('def oso(')[0])
def rb(p,c,h,r): q=np.abs(p-np.array(c))-np.array(h)+r; return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def tina(p):
    d=np.maximum(rb(p,(0,.27,0),(.38,.27,.80),.05),-rb(p,(0,.60,0),(.300,.46,.715),.13)); return d
def lavabo(p):
    d=smin(rb(p,(0,.80,0),(.29,.085,.225),.05),cap(p,(0,.05,-.05),(0,.74,-.05),.095,.070),.06); d=smin(d,rb(p,(0,.03,-.05),(.14,.03,.12),.025),.05)
    d=smin(d,rb(p,(0,.90,-.18),(.29,.05,.04),.03),.02); return np.maximum(d,-eli(p,(0,.90,.045),(.205,.125,.140)))
from scipy.interpolate import PchipInterpolator as Pch
Y=[-.05,0,.05,.15,.25,.33,.395,.45]
AX,AZ,ZC=[Pch(Y,q) for q in ([.125,.125,.110,.090,.125,.172,.188,.190],[.215,.215,.195,.160,.185,.232,.250,.252],[.0,.0,.0,.005,.05,.085,.095,.095])]
def ovalo(p,ax,az,zc): return (np.hypot(p[...,0]/ax,(p[...,2]-zc)/az)-1)*np.minimum(ax,az)
def inodoro(p):
    y=np.clip(p[...,1],-.05,.45); d=np.maximum(ovalo(p,AX(y),AZ(y),ZC(y)),p[...,1]-.395)
    d=smin(d,rb(p,(0,.345,-.15),(.115,.045,.12),.03),.04)                      # la repisa del tanque
    d=np.maximum(d,-eli(p,(0,.42,.105),(.140,.225,.195)))
    t=rb(p,(0,.585,-.235),(.215,.180,.085),.035); t=np.maximum(t,-rb(p,(0,.66,-.235),(.192,.190,.063),.03)); return np.minimum(d,t)   # hueco: adentro cabe la llave
def tapa_tanque(p): return rb(p,(0,0,0),(.235,.022,.102),.018)
# el asiento y la tapa van aparte, cada uno con su bisagra en el cero: y=.430, z=-.105 de la taza
def asiento(p):
    q=p+np.array([0,.430,-.105]); aro=np.maximum(np.maximum(ovalo(q,.196,.262,.095),-ovalo(q,.118,.172,.110)),np.abs(q[...,1]-.409)-.011)
    for x in(-.10,.10):
        for z in(.02,.23): aro=np.minimum(aro,rb(q,(x*(1. if z<.1 else .93),.399,z),(.013,.006,.024),.005))       # los topes de hule de abajo
    return np.maximum(aro-.004,-(q[...,2]+.120))
def tapa_taza(p):
    q=p+np.array([0,.430,-.105]); r=np.hypot(q[...,0]/.193,(q[...,2]-.097)/.255); a=np.clip(1-r*r,0,1)
    return np.maximum(np.maximum((r-1)*.193,np.abs(q[...,1]-(.436+.013*a**.7))-.0065)-.0035,-(q[...,2]+.116))
esculpe('tina',tina,(-.42,-.03,-.85),(.42,.58,.85),.0085,1800)
esculpe('lavabo',lavabo,(-.32,-.02,-.26),(.32,.98,.26),.0075,1800)
esculpe('inodoro',inodoro,(-.27,-.02,-.36),(.27,.86,.38),.0075,3600,cuida=True)
esculpe('tapa_tanque',tapa_tanque,(-.25,-.04,-.12),(.25,.04,.12),.005,500,cuida=True)
esculpe('asiento',asiento,(-.22,-.05,-.04),(.22,.02,.50),.0025,2600,cuida=True); normales(f'{R}/modelos/asiento.obj')
esculpe('tapa_taza',tapa_taza,(-.22,-.02,-.04),(.22,.05,.50),.0025,2200,cuida=True); normales(f'{R}/modelos/tapa_taza.obj')
