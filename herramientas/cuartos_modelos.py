# Tina, lavabo e inodoro. Usa las funciones de modelos.py
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'modelos.py')).read().split('def oso(')[0])
def rb(p,c,h,r): q=np.abs(p-np.array(c))-np.array(h)+r; return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def tina(p):
    d=np.maximum(rb(p,(0,.27,0),(.38,.27,.80),.05),-rb(p,(0,.60,0),(.300,.46,.715),.13)); return d
def lavabo(p):
    d=smin(rb(p,(0,.80,0),(.29,.085,.225),.05),cap(p,(0,.05,-.05),(0,.74,-.05),.095,.070),.06); d=smin(d,rb(p,(0,.03,-.05),(.14,.03,.12),.025),.05)
    d=smin(d,rb(p,(0,.90,-.18),(.29,.05,.04),.03),.02); return np.maximum(d,-eli(p,(0,.90,.045),(.205,.125,.140)))
def inodoro(p):
    d=rb(p,(0,.60,-.22),(.225,.18,.095),.035); d=np.minimum(d,rb(p,(0,.80,-.22),(.24,.022,.11),.018))
    b=np.maximum(eli(p,(0,.37,.10),(.185,.22,.25)),p[...,1]-.39); b=smin(b,cap(p,(0,.05,.02),(0,.25,.03),.12,.10),.06); b=smin(b,rb(p,(0,.03,.02),(.13,.03,.22),.025),.05)
    t=np.maximum(np.abs(p[...,1]-.415)-.013,np.hypot(p[...,0]/.190,(p[...,2]-.10)/.250)*.19-.19); return np.minimum(d,np.minimum(b,t))
esculpe('tina',tina,(-.42,-.03,-.85),(.42,.58,.85),.0085,1800)
esculpe('lavabo',lavabo,(-.32,-.02,-.26),(.32,.98,.26),.0075,1800)
esculpe('inodoro',inodoro,(-.27,-.02,-.36),(.27,.86,.38),.0075,1800)
