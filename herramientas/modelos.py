# Esculpe el oso y la mama; guarda original fino y version ligera en OBJ.
import numpy as np, os, fast_simplification as fs
from skimage.measure import marching_cubes
from scipy.ndimage import map_coordinates
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def cap(p,a,b,r0,r1=None):
    r1=r0 if r1 is None else r1; a,b=np.array(a,float),np.array(b,float); ba=b-a
    h=np.clip(((p-a)@ba)/(ba@ba),0,1); return np.linalg.norm(p-a-h[...,None]*ba,axis=-1)-(r0+(r1-r0)*h)
def eli(p,c,r): r=np.array(r); q=(p-np.array(c))/r; l=np.linalg.norm(q,axis=-1); return (l-1)*r.min()
def esculpe(nom,f,lo,hi,paso,ligero,uv=1.,cuida=False):  # cuida: aligera despacio y en metros, para que no se aplaste
    lo,hi=np.array(lo,float),np.array(hi,float); n=((hi-lo)/paso).astype(int)+1
    g=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*paso for i in range(3)],indexing='ij'),-1).astype('float32')
    d=np.concatenate([f(x) for x in np.array_split(g,8)],0)
    v,t,_,_=marching_cubes(d,0); 
    G=np.gradient(d)
    def salva(ruta,v,t):
        nor=np.stack([map_coordinates(q,v.T,order=1) for q in G],1); nor/=np.linalg.norm(nor,axis=1,keepdims=True)+1e-9
        w=lo+v*paso
        fn=np.cross(w[t[:,1]]-w[t[:,0]],w[t[:,2]]-w[t[:,0]])
        if (fn*nor[t[:,0]]).sum()<0: t=t[:,::-1]
        u=np.stack([np.arctan2(w[:,0]-w[:,0].mean(),w[:,2]-w[:,2].mean())/6.2832*2,-w[:,1]],1)*uv
        with open(ruta,'w') as o:
            for a in w: o.write('v %.5f %.5f %.5f\n'%tuple(a))
            for a in u: o.write('vt %.4f %.4f\n'%tuple(a))
            for a in nor: o.write('vn %.3f %.3f %.3f\n'%tuple(a))
            for a in t+1: o.write('f %d/%d/%d %d/%d/%d %d/%d/%d\n'%(a[0],a[0],a[0],a[1],a[1],a[1],a[2],a[2],a[2]))
        print(nom,len(t))
    salva(f'{R}/originales/modelos/{nom}.obj',v,t)
    k,agg=(paso,3) if cuida else (1.,7); v2,t2=fs.simplify((v*k).astype('float32'),t.astype('int32'),target_count=ligero,agg=agg); v2=v2/k; salva(f'{R}/modelos/{nom}.obj',v2,t2)
def oso(p):
    d=smin(eli(p,(0,.10,0),(.075,.095,.065)),eli(p,(0,.235,.005),(.068,.060,.060)),.02)
    d=smin(d,eli(p,(0,.220,.058),(.030,.024,.024)),.012)
    for s_ in(-1,1):
        d=smin(d,eli(p,(s_*.056,.290,0),(.026,.026,.014)),.008); d=smin(d,cap(p,(s_*.06,.155,.01),(s_*.115,.075,.045),.026,.024),.014)
        d=smin(d,cap(p,(s_*.045,.035,.03),(s_*.075,.030,.125),.032,.034),.014)
    return d+.0016*np.sin(p[...,0]*300)*np.sin(p[...,1]*280)*np.sin(p[...,2]*310)
esculpe('oso',oso,(-.17,-.03,-.10),(.17,.35,.19),.0035,2400,4)
# (las manos se hacen en manos.py)
# ---- intro: la mama, solo para verse como sombra. Camina hacia -Z.
def sec(p,tabla):  # cuerpo por rebanadas: y, medio ancho, medio fondo, centro z
    T=np.array(tabla,float); y=p[...,1]; w=np.interp(y,T[:,0],T[:,1]); f=np.interp(y,T[:,0],T[:,2]); c=np.interp(y,T[:,0],T[:,3])
    q=np.hypot(p[...,0]/w,(p[...,2]-c)/f); return np.maximum((q-1)*np.minimum(w,f)*.8,np.maximum(T[0,0]-y,y-T[-1,0]))
def m_cuerpo(p):
    an=np.arctan2(p[...,0],p[...,2]); baja=np.clip((1.0-p[...,1])/.5,0,1)
    d=sec(p,[(.50,.235,.185,.02),(.62,.215,.17,.015),(.80,.188,.15,.01),(.93,.168,.128,.01),(1.03,.135,.105,.005),(1.10,.128,.100,0),(1.20,.150,.108,-.005),(1.29,.170,.098,0),(1.345,.150,.080,.005),(1.385,.085,.062,.005),(1.41,.05,.05,0)])
    d=d-.012*np.sin(an*7+p[...,1]*3)*baja
    for s in(-1,1): d=smin(d,cap(p,(s*.10,1.345,.005),(s*.172,1.305,.005),.040,.047),.03)
    d=smin(d,cap(p,(0,1.33,.012),(0,1.47,-.012),.047,.043),.03)
    d=smin(d,eli(p,(0,1.545,-.018),(.074,.108,.094)),.02)
    pelo=eli(p,(0,1.565,.004),(.092,.102,.104)); pelo=smin(pelo,cap(p,(0,1.53,.045),(0,1.36,.066),.086,.082),.04)
    for s in(-1,1): pelo=smin(pelo,cap(p,(s*.058,1.52,.012),(s*.082,1.32,.040),.046,.034),.03)
    pelo=smin(pelo,cap(p,(.01,1.36,.080),(.02,1.24,.092),.070,.036),.03); pelo=pelo-.004*np.sin(an*13+p[...,1]*30)
    return smin(d,pelo,.008)
def m_pierna(p):  # cuelga de la cadera
    d=smin(cap(p,(0,0,0),(0,-.42,.0),.070,.050),cap(p,(0,-.42,0),(0,-.80,.022),.050,.032),.03)
    d=smin(d,cap(p,(0,-.835,.030),(0,-.862,-.120),.030,.026),.02); d=smin(d,cap(p,(0,-.80,.03),(0,-.865,.040),.030,.028),.015); return np.maximum(d,-.888-p[...,1])
def m_brazo(p):
    d=smin(cap(p,(0,0,0),(-.03,-.27,.02),.047,.042),cap(p,(-.03,-.27,.02),(-.035,-.51,-.035),.043,.039),.02)
    return smin(d,smin(eli(p,(-.033,-.59,-.05),(.016,.050,.036)),cap(p,(-.033,-.62,-.05),(-.026,-.685,-.045),.017,.010),.012),.012)
esculpe('mama_cuerpo',m_cuerpo,(-.29,.47,-.24),(.29,1.70,.26),.007,3200,2)
esculpe('mama_pierna',m_pierna,(-.09,-.92,-.17),(.09,.09,.10),.005,700)
esculpe('mama_brazo',m_brazo,(-.10,-.72,-.12),(.07,.07,.09),.005,800)
