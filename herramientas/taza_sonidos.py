# La taza (tapa y asiento) y la llave del agua. El agua sale de agua_sonidos.py. Los golpes y la llave salen de grabaciones propias.
import os,sys; D2=os.path.dirname(os.path.abspath(__file__)); Q=open(os.path.join(D2,'puertas_sonidos.py')).read().split('# --- manijas')[0]
__file__=os.path.join(D2,'puertas_sonidos.py'); exec(Q)
import subprocess
def lee(n): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f'{D2}/../arte/sonidos/{n}.ogg','-ac','1','-ar',str(F),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float)
rng=np.random.default_rng(271)
def golpes(x,cuantos):  # separa los toquidos
    e=np.convolve(x**2,np.ones(500)/500,'same'); L=[]
    for _ in range(cuantos): i=int(e.argmax()); L.append(i); e[max(0,i-5000):i+5000]=0
    return sorted(L)
t=lee('toca2'); G=golpes(t,5)
def toc(k,tono,cae,lp):
    i=G[k%len(G)]; x=t[max(0,i-500):i+int(.22*F)]; x=sg.resample_poly(x,int(1000/tono),1000); q=np.arange(len(x))/F; a=abs(x[:int(.03*F)]).argmax()/F
    x=x*np.where(q<a,1,np.exp(-(q-a)/cae)); return norm(fil(fil(x,'lowpass',lp),'highpass',240))
y=np.zeros(int(.42*F)); pon(y,toc(1,1.55,.030,3200)*.9,.004); pon(y,toc(3,1.9,.018,3600)*.30,.088); guarda('taza_baja',sala(y,.35,3200,.16),.75)   # cae y rebota
y=np.zeros(int(.34*F)); pon(y,toc(2,1.35,.028,1700)*.8,.004); pon(y,toc(0,1.6,.020,1700)*.22,.10); guarda('taza_sube',sala(y,.35,2200,.16),.5)        # se recarga en el deposito
m=lee('manija1'); e=np.convolve(m**2,np.ones(900)/900,'same'); i=int(e.argmax()); x=m[max(0,i-int(.10*F)):i+int(.28*F)]; x=sg.resample_poly(x,100,128); n=len(x); x=fil(fil(x,'lowpass',2600),'highpass',320)*np.interp(np.linspace(0,1,n),[0,.12,.7,1],[0,1,.7,0]); guarda('llave_agua',x,.42)
