# Manos: parte de una mano con huesos (WebXR generic-hand, licencia MIT) y calcula como agarra cada cosa.
import numpy as np, os, pygltflib
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
g=pygltflib.GLTF2().load(R+'/originales/manos_base/right.glb'); B=g.binary_blob()
def lee(i):
    a=g.accessors[i]; v=g.bufferViews[a.bufferView]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a.type]
    t={5121:np.uint8,5123:np.uint16,5125:np.uint32,5126:np.float32}[a.componentType]; ini=(v.byteOffset or 0)+(a.byteOffset or 0)
    if v.byteStride and v.byteStride!=k*np.dtype(t).itemsize:
        return np.stack([np.frombuffer(B,t,k,ini+j*v.byteStride) for j in range(a.count)])
    return np.frombuffer(B,t,a.count*k,ini).reshape(-1,k)
pr=g.meshes[0].primitives[0]; V=lee(pr.attributes.POSITION).astype(float); N=lee(pr.attributes.NORMAL).astype(float)
UV=lee(pr.attributes.TEXCOORD_0); J=lee(pr.attributes.JOINTS_0).astype(int); W=lee(pr.attributes.WEIGHTS_0).astype(float); W/=W.sum(1,keepdims=True)
T=lee(pr.indices).reshape(-1,3).astype(int)
sk=g.skins[0]; nom=[g.nodes[j].name for j in sk.joints]; P0=np.array([np.linalg.inv(m)[:3,3] for m in lee(sk.inverseBindMatrices).reshape(-1,4,4).transpose(0,2,1).astype(float)])
ix={n:i for i,n in enumerate(nom)}; PALMA=np.array([-1.,0,0])
F={f:[ix[f'{f}-finger-{p}'] for p in('metacarpal','phalanx-proximal','phalanx-intermediate','phalanx-distal','tip')] for f in('index','middle','ring','pinky')}
TH=[ix['thumb-'+p] for p in('metacarpal','phalanx-proximal','phalanx-distal','tip')]
def rot(a,t):
    a=a/np.linalg.norm(a); K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]); return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def cadena(js,rots):
    """rots[k] gira en la articulacion js[k]; regresa R,p globales por hueso"""
    Rg=np.eye(3); p=P0[js[0]].copy(); out={}
    for k,j in enumerate(js):
        if k: p=p+Rg@(P0[j]-P0[js[k-1]])
        if k<len(rots) and rots[k] is not None: Rg=Rg@rots[k]
        out[j]=(Rg,p.copy())
    return out
def eje(js,k,n):
    d=P0[js[k+1]]-P0[js[k]]; return np.cross(d,n)
def dedo(f,a,abre=0.):  # a = mcp,pip,dip
    js=F[f]; return cadena(js,[None,rot(PALMA,abre)@rot(eje(js,1,PALMA),a[0]),rot(eje(js,2,PALMA),a[1]),rot(eje(js,3,PALMA),a[2])])
NT=np.array([-.25,-.15,1.]); 
def pulgar(a):
    return cadena(TH,[rot(np.array([0,1.,0]),a[0])@rot(np.array([1.,0,0]),a[1]),rot(eje(TH,1,NT),a[2]),rot(eje(TH,2,NT),a[3])])
def piel(h):
    M=[(np.eye(3),P0[i]) for i in range(len(P0))]
    for i,x in h.items(): M[i]=x
    v=np.zeros_like(V); n=np.zeros_like(N)
    for k in range(4):
        for j in np.unique(J[:,k]):
            q=J[:,k]==j; Rg,p=M[j]; w=W[q,k][:,None]; v[q]+=w*((V[q]-P0[j])@Rg.T+p); n[q]+=w*(N[q]@Rg.T)
    return v,n/np.linalg.norm(n,axis=1,keepdims=True)
def puntos(h,js,m=4): 
    q=[h[j][1] for j in js]; return np.concatenate([a+(b-a)*np.linspace(0,1,m)[:,None] for a,b in zip(q,q[1:])]+[q[-1][None]])
def agarra(r,phi,esc,sobra=0.):
    """r=radio real del objeto; phi=que tan cruzado va en la palma. Todo en medidas de la mano sin escalar"""
    r=r/esc; ax=np.array([0,-np.sin(phi),-np.cos(phi)])
    def dist(p,c): q=p-c; return np.linalg.norm(q-(q@ax)[...,None]*ax,axis=-1)
    fr={'index':.0085,'middle':.0088,'ring':.0083,'pinky':.0074}
    def c_(x): return np.array([.0225-r-x[0],-.024+x[1],.012])
    def res(x):
        c=c_(x); e=[x[0]*30,x[1]*18]
        for i,f in enumerate(F):
            a=x[2+3*i:5+3*i]; h=dedo(f,a); d=dist(puntos(h,F[f][2:]),c)-(r+fr[f]+sobra); e+=list(np.where(d<0,3.,1.)*d*100)
            d=dist(puntos(h,F[f][1:3]),c)-(r+fr[f]); e+=list(np.minimum(d,0)*300); e+=[(a[2]-.6*a[1])*.12,(a[0]-.9)*.05]
        a=x[14:18]; h=pulgar(a); d=dist(puntos(h,TH[1:]),c)-(r+.0098); e+=list(np.where(d<0,3.,1.)*d*70)
        q=h[TH[3]][1]-c; e+=[(q@ax-.034)*14]+list((a-np.array([.25,.0,.3,.35]))*.07)
        # el pulgar descansa del lado contrario a la palma
        q=q-(q@ax)*ax; e+=[ (q@PALMA/(np.linalg.norm(q)+1e-6)-.80)*.25]
        dm=np.linalg.norm(puntos(h,TH[1:])[:,None]-puntos(dedo('index',x[2:5]),F['index'][1:])[None],axis=-1).min()-.018; e+=[min(dm,0)*250]
        return np.array(e)
    x0=np.array([0,0]+[.9,1.2,.7]*4+[.25,0,.3,.35]); lo=np.array([-.004,-.02]+[-.1,0,0]*4+[-.5,-.6,-.3,-.2]); hi=np.array([.010,.02]+[1.55,1.85,1.2]*4+[1.2,.6,1.,1.3])
    s=least_squares(res,x0,bounds=(lo,hi)); x=s.x; h={}
    for i,f in enumerate(F): h.update(dedo(f,x[2+3*i:5+3*i]))
    h.update(pulgar(x[14:18])); print('  ajuste',round(s.cost,4),np.round(np.degrees(x[2:]),0).astype(int))
    return h,c_(x),ax
def marco(ax,perp):
    """ax del objeto -> -Z ; antebrazo -> direccion perp en XY"""
    f=np.array([0,1.,0]); f=f-(f@ax)*ax; f/=np.linalg.norm(f); A=np.stack([ax,f,np.cross(ax,f)],1)
    b=np.array([0,0,-1.]); p=np.array([perp[0],perp[1],0.]); p/=np.linalg.norm(p); return np.stack([b,p,np.cross(b,p)],1)@A.T
def color(v,n,h):
    # sombra entre los dedos y tono rojizo en yemas y nudillos
    k=cKDTree(v); s=np.ones(len(v)); d=n*.0
    rng=np.random.default_rng(1); D=rng.normal(size=(40,3)); D/=np.linalg.norm(D,axis=1,keepdims=True)
    tap=np.zeros(len(v))
    for q in D:
        o=n+q*.95; o/=np.linalg.norm(o,axis=1,keepdims=True)
        for l in(.006,.012,.020):
            dd,i=k.query(v+o*l); tap+=((dd<.0045)&(((v[i]-v-o*l)*n[i]).sum(1)>0))/3.
    ao=np.clip(1-1.5*tap/len(D),.30,1)
    for _ in range(3): ao=np.array([ao[k_].mean() for k_ in k.query_ball_point(v,.004)])
    rojo=np.zeros(len(v))
    for j,r,f in [(x[4],.013,1.) for x in F.values()]+[(TH[3],.014,1.)]+[(x[2],.011,.55) for x in F.values()]+[(x[1],.012,.45) for x in F.values()]:
        rojo=np.maximum(rojo,f*np.exp(-(np.linalg.norm(v-h[j][1],axis=1)/r)**2))
    c=np.stack([np.ones(len(v)),1-.20*rojo,1-.24*rojo],1); return c*np.stack([ao**.8,ao,ao**1.08],1)
def guarda(n,v,nn,u,t,c=None):
    with open(f'{R}/modelos/{n}.obj','w') as o:
        for i,a in enumerate(v): o.write('v %.5f %.5f %.5f'%tuple(a)+(' %.3f %.3f %.3f'%tuple(c[i]) if c is not None else '')+'\n')
        for a in u: o.write('vt %.4f %.4f\n'%tuple(a))
        for a in nn: o.write('vn %.3f %.3f %.3f\n'%tuple(a))
        for a in t+1: o.write('f %d/%d/%d %d/%d/%d %d/%d/%d\n'%(a[0],a[0],a[0],a[1],a[1],a[1],a[2],a[2],a[2]))
    print(n,len(t))
def manga(n,p0,d0,d1,l,r0,r1,esp,dobla=2.6):
    """manga que nace en la muneca, arranca hacia d0 y dobla hacia d1"""
    d0,d1=d0/np.linalg.norm(d0),d1/np.linalg.norm(d1); m,s=30,28; c=[]; p=p0.copy()
    hs=np.linspace(0,1,m); pts=[];D=[]
    for h in hs:
        d=d0+(d1-d0)*min(1,h*dobla); d/=np.linalg.norm(d); D.append(d); pts.append(p.copy()); p=p+d*l/(m-1)
    a=np.cross(D[0],[0,0,1.] if abs(D[0][2])<.95 else [1.,0,0]); a/=np.linalg.norm(a); v=[];u=[];t=[]
    an=np.linspace(0,2*np.pi,s+1)
    perf=[(0,-.0035,.010),(0,-.0030,0)]+[(i,0,0) for i in range(m)]
    for i,dr,off in perf:
        d=D[i]; a=a-(a@d)*d; a/=np.linalg.norm(a); b=np.cross(d,a); h=hs[i]
        r=r0+(r1-r0)*h**.8+dr
        w=(.0021*np.sin(h*34+1.7*np.sin(an*2)+np.sin(an*3+1))+.0013*np.sin(h*61+2*np.cos(an*2+2)))*min(1,h*7)+.0022*np.exp(-((h-.035)/.03)**2)
        rr=r+(w if dr==0 else 0)
        v+=list(pts[i]+d*off+np.cos(an)[:,None]*a*(rr*np.ones(s+1))[:,None]+np.sin(an)[:,None]*b*(rr*np.ones(s+1))[:,None]); u+=[(x/(2*np.pi)*1.5,h*l*5) for x in an]
    v=np.array(v); u=np.array(u); f=len(perf)
    for i in range(f-1):
        for k in range(s):
            q=i*(s+1)+k; t+=[(q,q+1,q+s+1),(q+1,q+s+2,q+s+1)]
    t=np.array(t)
    def norm(t):
        fn=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]); nn=np.zeros_like(v)
        for k in range(3): np.add.at(nn,t[:,k],fn)
        for i in range(f): x=nn[i*(s+1)]+nn[i*(s+1)+s]; nn[i*(s+1)]=x; nn[i*(s+1)+s]=x
        return nn/(np.linalg.norm(nn,axis=1,keepdims=True)+1e-9)
    nn=norm(t); i=12*(s+1)+3
    if nn[i]@(v[i]-pts[10])<0: t=t[:,::-1]; nn=norm(t)
    if esp: v=v*[-1,1,1]; nn=nn*[-1,1,1]; t=t[:,::-1]
    guarda(n,v,nn,u,t)
def exporta(n,h,c,Rm,esc,esp,cara=1):
    v,nn=piel(h); col=color(v,nn,h); w=((v-c)@Rm.T)*esc; nn=nn@Rm.T; t=T
    fn=np.cross(w[t[:,1]]-w[t[:,0]],w[t[:,2]]-w[t[:,0]])
    if (fn*nn[t[:,0]]).sum()>0: t=t[:,::-1]      # Godot voltea el OBJ al importar; se deja en sentido estandar abajo
    t=t[:,::-1]
    if esp: w=w*[-1,1,1]; nn=nn*[-1,1,1]; t=t[:,::-1]
    guarda(n,w,nn,UV,t,col)
if __name__=='__main__':
    N_=.74  # escala de mano de un nino de 6
    muneca=lambda c,Rm,e,y=.050:((np.array([.036,y,.010])-c)@Rm.T)*e
    # las que agarran cosas: palma hacia el centro, pulgar arriba y muneca atras
    for n,m,r,phi,perp,brazo,esp in(
        ('mano_der','manga_der',.0150,.90,(.62,.78),(.12,-.86,.50),0),
        ('mano_izq','manga_izq',.0042,.90,(.62,.78),(.20,-.76,.60),1),
        ('mano_izq_toma','manga_toma',.0135,.55,(.80,-.60),(.30,-.75,.55),1)):
        h,c,ax=agarra(r,phi,N_); Rm=marco(ax,perp); exporta(n,h,c,Rm,N_,esp)
        if n=='mano_izq_toma':  # la misma mano, ya suelta
            h2={}
            for f,a in(('index',(.18,.38,.22)),('middle',(.26,.45,.26)),('ring',(.34,.52,.30)),('pinky',(.42,.56,.32))): h2.update(dedo(f,a,{'index':-.08,'pinky':.12}.get(f,0)))
            h2.update(pulgar((.10,0,.12,.15))); exporta('mano_izq_suelta',h2,c,Rm,N_,esp)
        manga(m,muneca(c,Rm,N_),Rm@np.array([0,1.,0]),np.array(brazo,float),.34,.0275,.048 if n=='mano_izq_toma' else .042,esp,2.6 if n=='mano_izq_toma' else 7.)
    # mano que se estira para tocar: dedos al frente, palma abajo, pulgar hacia el centro
    h2={}
    for f,a in(('index',(.05,.16,.10)),('middle',(.16,.30,.16)),('ring',(.24,.40,.22)),('pinky',(.28,.46,.26))): h2.update(dedo(f,a,{'index':-.05,'pinky':.12}.get(f,0)))
    h2.update(pulgar((-.05,0,.10,.12))); Rm=np.array([[0,0,1.],[1,0,0],[0,1,0]]); c=np.array([.012,-.024,.012])
    exporta('mano_izq_alcanza',h2,c,Rm,N_,1); manga('manga_alcanza',muneca(c,Rm,N_),np.array([0,0,1.]),np.array([.10,-.50,.86]),.34,.0275,.048,1)
    # mano de ella: relajada, dos dedos juntos en el eje para que el los agarre
    h={}
    for f,a,ab in(('index',(.16,.16,.10),.0),('middle',(.14,.18,.12),.05),('ring',(.62,.85,.45),.05),('pinky',(.78,.95,.5),.08)): h.update(dedo(f,a,ab))
    h.update(pulgar((.35,-.1,.35,.4)))
    a=(h[F['index'][2]][1]+h[F['middle'][2]][1])/2; b=(h[F['index'][4]][1]+h[F['middle'][4]][1])/2; ax=(a-b)/np.linalg.norm(a-b); c=a*.55+b*.45
    f=PALMA-(PALMA@ax)*ax; f/=np.linalg.norm(f); A=np.stack([ax,f,np.cross(ax,f)],1); z=np.array([0,0,-1.]); p=np.array([.35,-.94,0]); Bm=np.stack([z,p,np.cross(z,p)],1)
    Rm=Bm@A.T; exporta('mama_mano',h,c,Rm,1.02,0)
    print('muneca mama',np.round(((np.array([.039,.056,.009])-c)@Rm.T)*1.02,3))
