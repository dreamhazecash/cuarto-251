# Esculpe el oso; guarda original fino y version ligera en OBJ.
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
def normales(ruta,filo=42.):  # rehace las normales con las caras; para piezas delgadas, donde las otras salen torcidas
    L=open(ruta).read().split('\n'); v=np.array([l.split()[1:4] for l in L if l[:2]=='v '],float); u=[l for l in L if l[:3]=='vt ']
    t=np.array([[q.split('/')[0] for q in l.split()[1:4]] for l in L if l[:2]=='f '],int)-1
    c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]); un=c/(np.linalg.norm(c,axis=1,keepdims=True)+1e-15); de=[[] for _ in v]
    for i,a in enumerate(t):
        for k in a: de[k].append(i)
    co=np.cos(np.radians(filo)); N=[]; F=[]
    for i,a in enumerate(t):
        f=[]
        for k in a:
            j=[q for q in de[k] if un[q]@un[i]>co] or [i]; m=c[j].sum(0); N.append(m/(np.linalg.norm(m)+1e-15)); f.append('%d/%d/%d'%(k+1,k+1,len(N)))
        F.append('f '+' '.join(f))
    open(ruta,'w').write('\n'.join(['v %.5f %.5f %.5f'%tuple(a) for a in v]+u+['vn %.3f %.3f %.3f'%tuple(a) for a in N]+F)+'\n')
def oso(p):
    d=smin(eli(p,(0,.10,0),(.075,.095,.065)),eli(p,(0,.235,.005),(.068,.060,.060)),.02)
    d=smin(d,eli(p,(0,.220,.058),(.030,.024,.024)),.012)
    for s_ in(-1,1):
        d=smin(d,eli(p,(s_*.056,.290,0),(.026,.026,.014)),.008); d=smin(d,cap(p,(s_*.06,.155,.01),(s_*.115,.075,.045),.026,.024),.014)
        d=smin(d,cap(p,(s_*.045,.035,.03),(s_*.075,.030,.125),.032,.034),.014)
    return d+.0016*np.sin(p[...,0]*300)*np.sin(p[...,1]*280)*np.sin(p[...,2]*310)
esculpe('oso',oso,(-.17,-.03,-.10),(.17,.35,.19),.0035,2400,4)
def nino(p):  # sentado, abrazandose las rodillas, con la cara escondida
    x,y,z=p[...,0],p[...,1],p[...,2]
    t=smin(eli(p,(0,.095,-.055),(.120,.095,.105)),cap(p,(0,.14,-.085),(0,.29,-.105),.100,.104),.05)
    t=smin(t,cap(p,(0,.29,-.105),(0,.425,-.035),.102,.082),.05)
    t=smin(t,cap(p,(-.105,.405,-.040),(.105,.405,-.040),.042),.035)                       # los hombros
    for k in range(6): t=smin(t,eli(p,(0,.17+k*.046,-.188-.016*np.sin(k*.62)+.0105*max(0,k-3)**1.7),(.011,.013,.012)),.012)  # se le marca la espalda
    d=smin(t,cap(p,(0,.425,-.02),(.008,.47,.06),.042),.035)
    for s_ in(-1,1):
        r=(s_*.055,.388,.172)
        d=smin(d,cap(p,(s_*.068,.105,-.02),r,.064,.050),.026); d=smin(d,cap(p,r,(s_*.060,.060,.232),.046,.029),.012)
        d=smin(d,cap(p,(s_*.062,.030,.215),(s_*.078,.020,.335),.028,.020),.012)
    for h,c,m,q in(((-.132,.400,-.030),(-.172,.235,.120),(.022,.198,.262),1),((.132,.400,-.030),(.172,.248,.120),(-.030,.236,.268),-1)):
        d=smin(d,cap(p,h,c,.040,.028),.022); d=smin(d,cap(p,c,m,.025,.017),.012)
        for k in range(4): d=smin(d,cap(p,m,(m[0]+q*(.078-.006*abs(k-1)),m[1]+.022-.016*k,m[2]-.014-.004*k),.0085,.0055),.006)  # dedos largos
    a=.24; X=(x-.014)*np.cos(a)-(y-.478)*np.sin(a); Y=(x-.014)*np.sin(a)+(y-.478)*np.cos(a); z=z-.030
    c=eli(np.stack([X,Y,z-.082],-1),(0,0,0),(.088,.098,.104))
    pelo=eli(np.stack([X,Y-.014,z-.070],-1),(0,0,0),(.100,.097,.110))+.0070*np.sin(X*120+3*np.sin(Y*40))*np.sin(z*75+2)+.0035*np.sin(X*330+z*90)
    c=smin(c,np.maximum(pelo,-(Y+.050+.25*(z-.07))),.012)
    z=z+.030
    return smin(d,c,.014)+.0022*np.sin(y*95+4*np.sin(x*22))*np.clip((.36-y)*6,0,1)*np.clip((.02-z)*12,0,1)  # arrugas de la ropa
esculpe('nino',nino,(-.24,-.01,-.28),(.24,.68,.40),.0055,5200)
# (las manos se hacen en manos.py)
