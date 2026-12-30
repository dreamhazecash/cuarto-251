# Tina, lavabo, inodoro y la figura sentada. Usa las funciones de modelos.py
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
def sentada(p):
    an=np.arctan2(p[...,0],p[...,2]-.1)
    d=smin(cap(p,(0,.55,.12),(0,.82,.17),.135,.115),cap(p,(0,.82,.17),(0,1.02,.15),.115,.105),.05)
    for s in(-1,1):
        d=smin(d,cap(p,(s*.05,1.04,.14),(s*.165,1.00,.14),.05,.05),.03)
        d=smin(d,smin(cap(p,(s*.175,.99,.14),(s*.245,.73,.12),.047,.041),cap(p,(s*.245,.73,.12),(s*.245,.70,-.14),.040,.030),.02),.015)
        d=smin(d,smin(cap(p,(s*.245,.70,-.14),(s*.24,.695,-.21),.028,.022),cap(p,(s*.24,.69,-.21),(s*.24,.63,-.25),.014,.009),.012),.01)
        d=smin(d,cap(p,(s*.085,.53,.10),(s*.095,.52,-.30),.095,.075),.05); d=smin(d,cap(p,(s*.095,.51,-.31),(s*.085,.10,-.27),.052,.034),.03)
        d=smin(d,cap(p,(s*.085,.055,-.25),(s*.09,.035,-.38),.032,.027),.02)
    fa=np.maximum(cap(p,(0,.42,-.24),(0,.24,-.26),.155,.165),.18-p[...,1]); d=smin(d,fa-.010*np.sin(an*9),.05)
    d=smin(d,cap(p,(0,1.05,.13),(0,1.17,.07),.045,.042),.03); d=smin(d,eli(p,(0,1.235,.015),(.075,.098,.105)),.02)
    pe=eli(p,(0,1.255,.040),(.092,.100,.104)); pe=smin(pe,cap(p,(0,1.20,.09),(0,.92,.215),.080,.075),.04)
    for s in(-1,1): pe=smin(pe,cap(p,(s*.065,1.22,-.02),(s*.095,.90,-.02),.038,.020),.03)
    return smin(d,pe-.004*np.sin(an*17+p[...,1]*9),.008)
esculpe('tina',tina,(-.42,-.03,-.85),(.42,.58,.85),.0085,1800)
esculpe('lavabo',lavabo,(-.32,-.02,-.26),(.32,.98,.26),.0075,1800)
esculpe('inodoro',inodoro,(-.27,-.02,-.36),(.27,.86,.38),.0075,1800)
esculpe('sentada',sentada,(-.32,-.01,-.45),(.32,1.39,.36),.0075,3200)
