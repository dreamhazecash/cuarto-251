# La puerta del 251: esta adentro de la casa, rechina poquito. Es la grabacion natural, sin cortarla ni deformarla.
# Uso: python3 cuarto_251_sonidos.py [a|b]   a: mas grave.  b: mucho mas grave. Toda pareja, como cinta mas lenta
import os,sys; D2=os.path.dirname(os.path.abspath(__file__)); Q=open(os.path.join(D2,'puertas_sonidos.py')).read().split('# --- manijas')[0]
__file__=os.path.join(D2,'puertas_sonidos.py'); exec(Q)
cual=sys.argv[1] if len(sys.argv)>1 else 'a'
r=fil(fil(lee_('rechinido'),'highpass',110),'lowpass',2200,1); r/=abs(r).max()  # nomas un poco menos filoso
t=lambda a,b,i,j: orilla(r[int(a*F):int(b*F)],i,j)
k,tapa=(.80,1500) if cual=='a' else (.64,1200)
baja=lambda x: fil(nv(x,k),'lowpass',tapa,1)
guarda('rechina_251',baja(t(1.02,2.94,.35,.30)),.28)
guarda('rechina_cierra_251',baja(t(1.75,2.70,.18,.22)),.22)
