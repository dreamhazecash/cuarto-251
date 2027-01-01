# La mano de mama y la de Luka, agarradas. Sale de manos.py (mano con huesos, licencia MIT): calcula como se envuelven
# sin encimarse, les pone piel (nudillos, unas, tendones, poros) y guarda arte/modelos/manitas.glb con dos poses: agarradas y sueltas.
import os,sys; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'manos.py')).read().split("if __name__=='__main__'")[0])
from PIL import Image
from scipy.optimize import minimize
R_ARTE=R
from scipy.spatial.transform import Rotation as Ro
EM,EL=.98,.71; ESP=np.array([-1.,1,1]); FN=('index','middle','ring','pinky')
RD={'index':(.0100,.0086,.0078),'middle':(.0102,.0088,.0079),'ring':(.0098,.0083,.0075),'pinky':(.0088,.0074,.0068)}
def pose(a):  # 4 dedos x (mcp,pip,dip) + abre x4 + pulgar 4
    h={}
    for i,f in enumerate(FN): h.update(dedo(f,a[3*i:3*i+3],a[12+i]))
    h.update(pulgar(a[16:20])); return h
def caps(h):  # a,b,ra,rb,quien
    C=[]
    for i,f in enumerate(FN):
        j=F[f]; q=[h[k][1] for k in j]; m0=P0[0]*.45+P0[j[0]]*.55
        C.append((m0+np.array([.004,0,0]),q[1]+np.array([.002,0,0]),.0125,.0108,'palma'))
        for k in range(3): C.append((q[k+1],q[k+2],RD[f][k],RD[f][min(2,k+1)]*(1. if k<2 else .92),f+str(k)))
    q=[h[k][1] for k in TH]; C.append((q[0],q[1],.0155,.0125,'pulgarB')); C.append((q[1],q[2],.0115,.0100,'pulgar0')); C.append((q[2],q[3],.0100,.0085,'pulgar1'))
    C.append((P0[0],P0[F['pinky'][1]]*.6+P0[0]*.4+np.array([-.002,0,.004]),.014,.0125,'canto')); return C
def arr(C,esc,R=None,t=None,esp=False):
    A=np.array([c[0] for c in C])*esc; B=np.array([c[1] for c in C])*esc
    if esp: A=A*ESP; B=B*ESP
    if R is not None: A=A@R.T+t; B=B@R.T+t
    return A,B,np.array([c[2] for c in C])*esc,np.array([c[3] for c in C])*esc
K=np.linspace(0,1,5)
def sep(p,q):  # p: caps A muestreadas contra caps B -> distancia (nA,5) al mas cercano de B
    A,B,ra,rb=p; C,D,rc,rd=q; P=A[:,None]+(B-A)[:,None]*K[None,:,None]; r=ra[:,None]+(rb-ra)[:,None]*K
    d=D-C; l=(d*d).sum(1)+1e-12; s=np.clip(((P[:,:,None]-C)*d).sum(-1)/l,0,1); e=np.linalg.norm(P[:,:,None]-C-s[...,None]*d,axis=-1)-(rc+(rd-rc)*s); return e-r[:,:,None]
pm0=np.array([.75,1.05,.55, .80,1.05,.55, .85,1.05,.55, .90,1.0,.5, 0,0,0,0, .35,-.05,.35,.35])
pl0=np.array([.55,.85,.50, .60,.90,.50, .65,.90,.5, .70,.90,.5, 0,0,0,0, .30,-.05,.30,.30])
R0=Ro.from_euler('x',78,degrees=True)
def arma(x):
    hm,hl=pose(pm0+x[:20]),pose(pl0+x[20:40]); R=(Ro.from_rotvec(x[40:43])*R0).as_matrix(); return hm,hl,R,x[43:46]*.1
Cn=[c[4] for c in caps(pose(pm0))]; tocaM=[Cn.index(f+str(k)) for f in FN for k in(1,2)]+[Cn.index('pulgar1')]; 
def res(x):
    hm,hl,R,t=arma(x); m=arr(caps(hm),EM); l=arr(caps(hl),EL,R,t,True); d=sep(m,l); e=[np.minimum(d,0).ravel()*420]
    a=d[tocaM].min((1,2)) if 0 else d[tocaM][:,2:].min(-1).mean(-1); e.append(np.maximum(a,0)*110)           # los dedos de ella se posan en la mano de el
    b=sep(l,m)[tocaM][:,2:].min(-1).mean(-1); e.append(np.maximum(b,0)*110)
    pa=d[[i for i,c in enumerate(Cn) if c=='palma']][:,[i for i,c in enumerate(Cn) if c=='palma']] if 0 else None
    e+=[x[:12]*.35,x[12:16]*1.6,x[16:20]*.7,x[20:32]*.35,x[32:36]*1.6,x[36:40]*.7,x[40:43]*.8]
    for s in(0,20):  # la punta dobla la mitad que el medio
        q=(pm0 if s==0 else pl0)[:12]+x[s:s+12]; e.append(np.array([q[3*i+2]-.55*q[3*i+1] for i in range(4)])*.6); e.append(np.minimum(q,0)*3)
    # no se cruzan los dedos entre si
    for C,es in((m,EM),(l,EL)):
        for i in range(3):
            a,b=[Cn.index(f+'1') for f in FN[i:i+2]]; 
            for u in(a,a+1):
                v=u-a+b; g=np.linalg.norm((C[0][u]+C[1][u]-C[0][v]-C[1][v])*.5)-.0165*es; e.append([min(g,0)*400])
    # el pulgar no se mete en su propio indice
        u=Cn.index('pulgar1'); 
        for k in(0,1,2):
            v=Cn.index('index%d'%k); P=C[0][u]+(C[1][u]-C[0][u])*K[:,None]; Q=C[0][v]+(C[1][v]-C[0][v])*K[:,None]; g=np.linalg.norm(P[:,None]-Q[None],axis=-1).min()-.0175*es; e.append([min(g,0)*400])
    # la palma de el, pegada a la palma de ella
    c=(np.array([-.0225,-.012,.010])*EL)@R.T+t; e.append((c-np.array([.0215,-.020,.008])*EM)*np.array([90,25,25]))
    return np.concatenate([np.ravel(q) for q in e])
# mapas de la piel: relieve (normales), color y brillo, calculados sobre la mano en reposo
def mapa(n=1024):
    px=np.zeros((n,n,3)); nx=np.zeros((n,n,3)); ok=np.zeros((n,n),bool); uv=UV*n-.5
    for a in T:
        q=uv[a]; lo=np.maximum(np.floor(q.min(0)).astype(int)-1,0); hi=np.minimum(np.ceil(q.max(0)).astype(int)+2,n)
        if (hi<=lo).any(): continue
        X,Y=np.meshgrid(np.arange(lo[0],hi[0]),np.arange(lo[1],hi[1])); d=(q[1,1]-q[2,1])*(q[0,0]-q[2,0])+(q[2,0]-q[1,0])*(q[0,1]-q[2,1])
        if abs(d)<1e-9: continue
        l0=((q[1,1]-q[2,1])*(X-q[2,0])+(q[2,0]-q[1,0])*(Y-q[2,1]))/d; l1=((q[2,1]-q[0,1])*(X-q[2,0])+(q[0,0]-q[2,0])*(Y-q[2,1]))/d; l2=1-l0-l1
        m=(l0>-.02)&(l1>-.02)&(l2>-.02); m&=~ok[Y,X]|((l0>0)&(l1>0)&(l2>0)); y,x_=Y[m],X[m]; L=np.stack([l0[m],l1[m],l2[m]],1); px[y,x_]=L@V[a]; nx[y,x_]=L@N[a]; ok[y,x_]=True
    return px,nx/(np.linalg.norm(nx,axis=-1,keepdims=True)+1e-9),ok
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
rng=np.random.default_rng(7); RU=[rng.standard_normal((48,48,48)) for _ in range(3)]
def ruido(p,esc,k=0): q=(p/esc)%48; return map_coordinates(RU[k],q.reshape(-1,3).T,order=1,mode='wrap').reshape(p.shape[:-1])
def piel_mapas(nina,n=1024):  # nina: piel mas lisa, de nino
    p,nn,ok=mapa(n); h=np.zeros((n,n)); une=np.zeros((n,n)); vena=np.zeros((n,n)); surco=np.zeros((n,n)); lomo=np.clip(nn[...,0]*1.6+.1,0,1); pal=np.clip(-nn[...,0]*1.6-.1,0,1)
    k=.45 if nina else 1.
    dedos=[(F[f],(1,2,3)) for f in FN]+[(TH,(1,2))]
    for js,co in dedos:
        for c in co:
            o=P0[js[c]]; d=P0[js[c+1]]-P0[js[c-1]]; d/=np.linalg.norm(d); q=p-o; u=q@d; lat=np.linalg.norm(q-u[...,None]*d,axis=-1); cerca=np.exp(-(lat/.0125)**4)
            cu=lat*9.+ruido(p,.0035)*.00045; am=(.55 if c==1 and len(js)==5 else 1.)
            for w,a in((-.0058,.5),(-.0036,.8),(-.0017,1.),(.0002,1.),(.0020,.9),(.0041,.6),(.0062,.35)):   # las arrugas de arriba
                l=u-w*(1.25 if c!=3 else .8)+ruido(p+w*9,.0030,1)*.00034; e=np.exp(-(l/.00042)**2)*a*am*cerca*lomo*np.clip(1-lat/.0115,0,1)**.5; h-=e*.00022*k; surco=np.maximum(surco,e*.55*k)
            for w,a in((-.0010,1.),(.0011,.7)) if c>1 or len(js)==4 else ((0.012,1.),):                      # los pliegues de la palma
                l=u-w+ruido(p,.006,2)*.0004; e=np.exp(-(l/.00055)**2)*a*cerca*pal; h-=e*.00032*(k+.3); surco=np.maximum(surco,e*.7)
        # la una
        b=P0[js[-1]]; a=P0[js[-2]]; d=(b-a)/np.linalg.norm(b-a); q=p-b; u=q@d; frente=np.array([1.,0,0]) if len(js)==5 else np.cross(d,np.cross(-NT/np.linalg.norm(NT),d)); frente=frente-(frente@d)*d; frente/=np.linalg.norm(frente); s=np.cross(d,frente); x_=q@s; z=q@frente
        an=.0056 if len(js)==5 else .0068
        if js is F['pinky']: an=.0046
        y0=(u+.0015)/.0066; r=(np.abs(x_)/an)**2.6+np.abs(np.clip(y0,-9,9))**2.8; dentro=np.clip((1.06-r)/.16,0,1)*(z>0); borde=np.exp(-((r-1.10)/.16)**2)*(z>0)
        h+=dentro*.00010-borde*.00030+dentro*.00012*(1-(np.abs(x_)/an)**2); une=np.maximum(une,dentro); surco=np.maximum(surco,borde*.75)
        lun=np.clip(1-((x_/(an*.62))**2+((u+.0072)/.0024)**2),0,1); une=np.maximum(une,0); vena-=lun*dentro*.9   # la media luna
    # tendones y venas del dorso
    m=P0[0]
    for f in FN:
        a=P0[F[f][1]]; d=a-m; L=np.linalg.norm(d); d/=L; q=p-m; u=(q@d)/L; lat=np.linalg.norm(q-(q@d)[...,None]*d-np.array([1,0,0])*(q[...,0:1]-(q@d)[...,None]*d[0]),axis=-1)
        h+=.00075*k*np.exp(-(lat/.0021)**2)*np.clip((u-.22)*3,0,1)*np.clip((1.02-u)*6,0,1)*lomo
    for pts in ([(.045,.045,.016),(.045,.020,.018),(.045,.000,.024),(.045,-.020,.021)],[(.045,.050,-.002),(.045,.022,-.004),(.045,.004,-.010),(.045,-.018,-.006)],[(.045,.020,.018),(.045,.008,.006),(.045,-.010,.000)]):
        pts=np.array(pts); D=np.full((n,n),9.); w=p+np.stack([0*h,ruido(p,.011,1)*.0009,ruido(p,.013,2)*.0011],-1)
        for a,b in zip(pts,pts[1:]):
            e=(b-a)[1:]; t_=np.clip(((w[...,1:]-a[1:])@e)/(e@e),0,1); D=np.minimum(D,np.linalg.norm(w[...,1:]-a[1:]-t_[...,None]*e,axis=-1))
        e=np.exp(-(D/.0013)**2)*lomo*(nn[...,0]>.35); h+=e*.00030*k; vena=np.maximum(vena,e*k)
    # poros y grano fino
    g=ruido(p,.00085,0)*.6+ruido(p,.0016,1)*.5+ruido(p,.0005,2)*.35; h+=g*.000030*(1-une)*(.7 if nina else 1.)
    h[~ok]=0; i=distance_transform_edt(~ok,return_distances=False,return_indices=True); h=h[tuple(i)]; P=p[tuple(i)]
    du=np.linalg.norm(np.roll(P,-1,1)-np.roll(P,1,1),axis=-1)/2; dv=np.linalg.norm(np.roll(P,-1,0)-np.roll(P,1,0),axis=-1)/2; tam=np.median(du[ok]); du=np.clip(du,tam*.4,tam*2.5); dv=np.clip(dv,tam*.4,tam*2.5)
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2/du; gy=(np.roll(h,-1,0)-np.roll(h,1,0))/2/dv; sal=distance_transform_edt(ok)<1.5; gx[sal]=0; gy[sal]=0
    Nn=np.stack([-gx,gy,np.ones_like(h)],-1); Nn/=np.linalg.norm(Nn,axis=-1,keepdims=True)
    mancha=gaussian_filter(rng.standard_normal((n,n)),n/90)*n/90*3.5; une,surco,vena=[q[tuple(i)] for q in(une,surco,vena)]
    c=np.ones((n,n,3))*(1+.022*mancha[...,None]*np.array([.3,1,1])); c*=1-surco[...,None]*np.array([.20,.34,.36]); c*=1-np.clip(vena,0,1)[...,None]*np.array([.16,.06,.00])
    c=c*(1-une[...,None])+une[...,None]*np.array([1.06,.95,.92]); c+=np.clip(-vena,0,1)[...,None]*np.array([.05,.10,.10]); ro=.62+.05*mancha-.34*une+.10*surco
    return Nn,np.clip(c*.92,0,1),np.clip(ro,.15,1),P
x0=np.zeros(46); R=R0.as_matrix(); x0[43:46]=(np.array([.0185,-.020,.008])*EM-(np.array([-.0225,-.012,.010])*EL)@R.T)*10
x=least_squares(res,x0,max_nfev=60).x; hm,hl,R,t=arma(x)
vm,nm=piel(hm); vm=vm*EM; km=cKDTree(vm); th=W[:,0]>=0; Wt=np.zeros(len(V))
for k in range(4): Wt+=np.where(np.isin(J[:,k],[ix['thumb-phalanx-proximal'],ix['thumb-phalanx-distal'],ix['thumb-tip'],ix['thumb-metacarpal']]),W[:,k],0)
pulg=Wt>.5; ind=np.zeros(len(V),bool)
for k in range(4): ind|=(np.isin(J[:,k],F['index'][1:])&(W[:,k]>.6))
base=pl0+x[20:40]
def co(a,ver=False):
    h=dict(hl); h.update(pulgar(a)); v,n=piel(h); w=(v*EL*ESP)@R.T+t; p=w[pulg]; d,i=km.query(p); s=((p-vm[i])*nm[i]).sum(1); mete=np.maximum(-s,0)*(d<.02)
    q=v[pulg]; k=cKDTree(v[ind]); d2,i2=k.query(q); s2=((q-v[ind][i2])*n[ind][i2]).sum(1); mete2=np.maximum(-s2,0)*(d2<.012); tip=h[TH[3]][1]
    cerca=np.linalg.norm(tip-h[F['index'][2]][1])
    if ver: return mete.max(),mete2.max(),cerca
    return (mete*1000).sum()*.05+(mete.max()*1000)**2*.3+(mete2*1000).sum()*.05+((np.array(a)-[.1,-.2,.3,.3])**2).sum()*1.5+max(0,cerca-.03)*120
R_=[]
for a0 in ((.8,-.3,.1,.1),(.5,.6,.2,.2)):
    s=minimize(co,a0,method='Nelder-Mead',options=dict(maxiter=130,xatol=.01,fatol=.02)); R_.append((s.fun,s.x))
b=min(R_,key=lambda q:q[0])[1]; print('pulgar de el: se mete %.1f mm'%(co(b,True)[0]*1000)); x[36:40]=b-pl0[16:20]; hm,hl,R,t=arma(x)

# ---- guardar
MU=np.array([[0,0,1.],[0,1,0],[-1,0,0]])   # palma hacia atras, pulgar hacia adentro, dedos para abajo
MM=pose(np.array([.28,.42,.22,.30,.46,.25,.36,.50,.27,.42,.52,.28,.03,0,-.02,-.05,.25,-.15,.25,.25])); ML=pose(np.array([.34,.50,.26,.38,.55,.28,.44,.60,.3,.50,.6,.3,.05,0,-.03,-.07,.25,-.2,.2,.2]))
def lleva(h,esc,esp):
    v,n=piel(h); v=v*esc
    if esp: v=v*ESP; n=n*ESP; v=v@R.T+t; n=n@R.T
    return v@MU.T,n@MU.T
FINA=False; IO=np.zeros(0,int)  # sin partir se ve igual en el celular y pesa la cuarta parte
def parte(v,n,f):  # cada triangulo en 4, redondeando con las normales
    e=np.sort(np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]),1); u,i=np.unique(e,axis=0,return_inverse=True); i=i.ravel(); k=len(f); a,b=u[:,0],u[:,1]
    def med(v,n):
        m=(v[a]+v[b])/2; q=.5*((m-((m-v[a])*n[a]).sum(1)[:,None]*n[a])+(m-((m-v[b])*n[b]).sum(1)[:,None]*n[b])); m=m*.25+q*.75; w=n[a]+n[b]; return np.r_[v,m],np.r_[n,w/np.linalg.norm(w,axis=1,keepdims=True)]
    p,q,r=[len(v)+i[j*k:(j+1)*k] for j in range(3)]; return med,np.r_[np.c_[f[:,0],p,r],np.c_[p,f[:,1],q],np.c_[r,q,f[:,2]],np.c_[p,q,r]],a,b
a1,n1=lleva(hm,EM,0); a2,n2=lleva(MM,EM,0); b1,m1=lleva(hl,EL,1); b2,m2=lleva(ML,EL,1)
def sombra(v,n,w,m):  # donde la otra mano esta pegada no entra la luz
    k=cKDTree(w); s=np.zeros(len(v))
    for l in(.003,.007,.012,.018): g,i=k.query(v+n*l); s+=np.clip(1-g/(l*.9+.003),0,1)*(((w[i]-v)*n).sum(1)>-.002)
    s=np.clip(1-.42*s,.42,1); K_=cKDTree(v); return np.array([s[q].mean() for q in K_.query_ball_point(v,.0035)])
def triang(v,n,f): c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); return f if (c*n[f[:,0]]).sum()>0 else f[:,::-1]
def malla(v,n,v2,n2,h,esc,w,m):
    c=color(piel(h)[0],piel(h)[1],h); c=c*(.35+.65*c.max(1,keepdims=True)/c)*sombra(v,n,w,m)[:,None]; f=triang(v,n,T); med,f2,a,b=parte(v,n,f) if FINA else ((lambda v,n:(v,n)),f,IO,IO); A=med(v,n); B=med(v2,n2)
    return dict(v=A[0],n=A[1],f=f2,uv=np.r_[UV,(UV[a]+UV[b])/2],c=np.r_[c,(c[a]+c[b])/2],v2=B[0],n2=B[1])
def tubo(p0,d0,d1,l,radio,dobla,anillos,s=36,arruga=.0027,aplasta=1.,ancho=None):
    """manga: radio(h) a lo largo; anillos = alturas 0..1; se mete hacia adentro en la boca"""
    d0,d1=d0/np.linalg.norm(d0),d1/np.linalg.norm(d1); hs=np.linspace(0,1,anillos); an=np.linspace(0,2*np.pi,s+1); ps=[];ds=[];p=np.array(p0,float)
    for h in hs: d=d0+(d1-d0)*min(1,h*dobla); d/=np.linalg.norm(d); ps.append(p.copy()); ds.append(d); p=p+d*l/(anillos-1)
    a=np.array(ancho,float) if ancho is not None else np.cross(d0,[0,0,1.]); V_=[];U=[]
    for i,dr,off in [(0,-.0045,.022),(0,-.0034,.001)]+[(i,0,0) for i in range(anillos)]:
        d=ds[i]; a=a-(a@d)*d; a/=np.linalg.norm(a); b=np.cross(d,a); h=hs[i]; r=radio(h*l)+dr
        z=h*l; w=arruga*(.8*np.sin(z*95+3.1*np.sin(an+.7)+1.7*np.sin(an*2+z*40))+.5*np.sin(z*210+4*np.cos(an+2)+2*np.sin(an*3))+.35*np.sin(an*3+z*60))*np.clip((z-.030)/.03,0,1)*(.55+.9*np.exp(-((z-.085)/.035)**2)) if dr==0 else 0
        rr=(r+w)*np.ones(s+1); V_+=list(ps[i]+d*off+np.cos(an)[:,None]*a*rr[:,None]+np.sin(an)[:,None]*b*(rr*aplasta)[:,None]); U+=[(x_/(2*np.pi),h*l*6) for x_ in an]
    V_=np.array(V_); f=[]; m=anillos+2
    for i in range(m-1):
        for k in range(s): q=i*(s+1)+k; f+=[(q,q+1,q+s+1),(q+1,q+s+2,q+s+1)]
    f=np.array(f); fn=np.cross(V_[f[:,1]]-V_[f[:,0]],V_[f[:,2]]-V_[f[:,0]]); n=np.zeros_like(V_)
    for k in range(3): np.add.at(n,f[:,k],fn)
    for i in range(m): z=n[i*(s+1)]+n[i*(s+1)+s]; n[i*(s+1)]=z; n[i*(s+1)+s]=z
    n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12; i=(m//2)*(s+1)+3
    if n[i]@(V_[i]-ps[m//2-2])<0: n=-n; f=f[:,::-1]
    return dict(v=V_,n=n,f=f,uv=np.array(U),c=np.ones_like(V_))
MUa=(P0[0]*EM)@MU.T; MUb=((P0[0]*EL*ESP)@R.T+t)@MU.T; fa=((P0[0]-P0[F['middle'][1]]))@MU.T; fb=(((P0[0]-P0[F['middle'][1]])*ESP)@R.T)@MU.T; aa=np.array([0,0,1.])@MU.T; ab=np.array([0,0,1.])@R.T@MU.T
fa/=np.linalg.norm(fa); fb/=np.linalg.norm(fb)
def r_luka(z): return .0228+.0030*min(1,max(0,(z-.026)/.010))+.0125*min(1,z/.24)+.010*min(1,max(0,z-.24)/.25)
def r_mama(z): return .0450-.0015*np.exp(-((z-.006)/.005)**2)-.0070*min(1,max(0,(z-.052)/.008))
P_=dict(mama=malla(a1,n1,a2,n2,hm,EM,b1,m1),luka=malla(b1,m1,b2,m2,hl,EL,a1,n1),
 manga_luka=tubo(MUb+fb*.007,fb,fb,.56,r_luka,1,44,s=24,ancho=ab,aplasta=.88), puno_mama=tubo(MUa+fa*.004,fa,fa,.062,r_mama,1,10,s=24,arruga=0,ancho=aa,aplasta=.94))
import pygltflib as gl
G=gl.GLTF2(); G.scene=0; G.scenes=[gl.Scene(nodes=[])]; bl=b''; G.asset=gl.Asset(version='2.0')
def mete(a,tipo,comp,tgt):
    global bl
    while len(bl)%4: bl+=b'\0'
    G.bufferViews.append(gl.BufferView(buffer=0,byteOffset=len(bl),byteLength=a.nbytes,target=tgt)); bl+=a.tobytes(); q=gl.Accessor(bufferView=len(G.bufferViews)-1,componentType=comp,count=len(a) if a.ndim>1 else a.size,type=tipo)
    if tipo=='VEC3': q.min=a.min(0).tolist(); q.max=a.max(0).tolist()
    G.accessors.append(q); return len(G.accessors)-1
for nom_,q in P_.items():
    f3=lambda z: mete(z.astype('<f4'),'VEC3',5126,34962)
    at=gl.Attributes(POSITION=f3(q['v']),NORMAL=f3(q['n']),TEXCOORD_0=mete(q['uv'].astype('<f4'),'VEC2',5126,34962),COLOR_0=f3(q['c'])); pr_=gl.Primitive(attributes=at,indices=mete(q['f'].astype('<u4').ravel(),'SCALAR',5125,34963)); ms=gl.Mesh(name=nom_,primitives=[pr_])
    if 'v2' in q: pr_.targets=[dict(POSITION=f3(q['v2']-q['v']),NORMAL=f3(q['n2']-q['n']))]; ms.weights=[0.]; ms.extras={'targetNames':['suelta']}
    G.meshes.append(ms); G.nodes.append(gl.Node(name=nom_,mesh=len(G.meshes)-1)); G.scenes[0].nodes.append(len(G.nodes)-1); print(nom_,len(q['f']),'triangulos')
G.buffers=[gl.Buffer(byteLength=len(bl))]; G.set_binary_blob(bl); G.save_binary(R_ARTE+'/modelos/manitas.glb')
for n_,(v,_),(w,nn) in(('ella en el',(a1,0),(b1,m1)),('el en ella',(b1,0),(a1,n1))): g,i=cKDTree(w).query(v); s=((v-w[i])*nn[i]).sum(1); q=(s<0)&(g<.012); print('encimado',n_,int(q.sum()),'%.1f mm'%((-s[q]).max()*1000 if q.any() else 0))
print('MUNECA_MAMA',MUa.round(4).tolist(),'MUNECA_LUKA',MUb.round(4).tolist(),'brazo mama',fa.round(3).tolist(),'brazo luka',fb.round(3).tolist())
if 'piel' in sys.argv:  # los mapas tardan; no cambian con la pose
    Nn,c,ro,_=piel_mapas(False); Image.fromarray(((Nn*.5+.5)*255).round().astype('uint8')).save(R_ARTE+'/texturas/piel_n.png'); Image.fromarray((c*255).astype('uint8')).save(R_ARTE+'/texturas/piel.png'); Image.fromarray((ro*255).astype('uint8')).save(R_ARTE+'/texturas/piel_r.png')
