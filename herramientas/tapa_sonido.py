# La tapa del deposito de la taza: se arrastra y golpea al dejarla. Sale de dos grabaciones propias, sin deformarlas.
import os,sys; D2=os.path.dirname(os.path.abspath(__file__)); Q=open(os.path.join(D2,'puertas_sonidos.py')).read().split('# --- manijas')[0]
__file__=os.path.join(D2,'puertas_sonidos.py'); exec(Q)
rd=lambda n: (lambda r,x: sg.resample_poly((x if x.ndim==1 else x.mean(1))/32768.,F//np.gcd(r,F),r//np.gcd(r,F)))(*wv.read(D_+'/../arte/originales/sonidos/'+n+'.wav'))
a=fil(rd('arrastra'),'highpass',260,1); e=np.sqrt(np.convolve(a*a,np.ones(int(.8*F))/(.8*F),'valid')); i=int(e.argmax()); a=orilla(a[i:i+int(.80*F)],.10,.12); a/=abs(a).max()
g=fil(rd('cierra2'),'highpass',330,1); j=int(abs(g).argmax()); g=orilla(g[max(0,j-int(.006*F)):j+int(.16*F)],.003,.11); g/=abs(g).max()
y=np.zeros(int(1.35*F)); pon(y,a*.62,.05); pon(y,g*.50,.30*0+.02); pon(y,g,.98); guarda('tapa',y,.62)
