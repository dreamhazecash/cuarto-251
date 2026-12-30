# Texturas del bano, la oficina y la nota. Usa las funciones de texturas.py
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'texturas.py')).read().split('# --- papel tapiz')[0])
fino=ruido(.6); man=ruido(1.7); gote=ruido(1.5,3.,.35)
def losa(n,g):
    fx,fy=(x*n)%1,(y*n)%1; b=np.minimum(np.minimum(fx,1-fx),np.minimum(fy,1-fy)); return s(b,g*.5,g),b,np.floor(x*n).astype(int),np.floor(y*n).astype(int)
# azulejo verde menta de los 60: 4 piezas = 0.6 m
t,b,ix,iy=losa(4,.022); to=rng.uniform(.90,1.06,(4,4))[iy,ix]
c=np.ones((N,N,3))*[.36,.46,.38]*(to*(1+.02*fino))[...,None]
c=mez(c,[.09,.075,.05],1-t); c=mez(c,[.20,.15,.07],s(gote,.6,2.2)*.75); c=mez(c,[.10,.11,.06],s(man+.6*(1-s(b,0,.12)),1.0,2.3)*.8)
q=abs(ruido(1.6)+.02); gr=(1-s(q,0,.012))*(to<.96); c=mez(c,[.05,.045,.035],gr*.9)
guarda('azulejo',c,gaussian_filter(s(b,.0,.06)*.9-gr*.4,1.,mode='wrap'),2.2)
# mosaico blanco y negro del piso: 0.8 m
t,b,ix,iy=losa(8,.05); ne=((ix+iy)%2)[...,None]; to=rng.uniform(.82,1.08,(8,8))[iy,ix]
c=(np.array([.43,.40,.33])*(1-ne)+np.array([.045,.045,.045])*ne)*to[...,None]*(1+.05*fino)[...,None]
c=mez(c,[.05,.04,.03],1-t); c=mez(c,[.13,.10,.055],s(man,.1,2.)*.7); c=mez(c,[.07,.05,.03],s(ruido(1.9),.8,2.2)*.7)
guarda('mosaico',c,gaussian_filter(t*.6,1.,mode='wrap'),1.6)
# esmalte viejo (se tine de rosa en el juego)
c=np.ones((N,N,3))*[.70,.67,.60]*(1+.02*fino)[...,None]; c=mez(c,[.42,.25,.10],s(gote,.9,2.5)*.8); c=mez(c,[.33,.28,.18],s(man,.7,2.3)*.6)
de=s(ruido(1.6),2.05,2.15); c=mez(c,[.07,.05,.04],de); guarda('esmalte',c,-gaussian_filter(de,1.5,mode='wrap'),1.5)
# espejo picado
c=np.ones((N,N,3))*[.115,.125,.125]*(1+.18*s(ruido(2.4),-1,1.5))[...,None]; e=np.minimum(np.minimum(x,1-x),np.minimum(y,1-y))
c=mez(c,[.045,.035,.025],s(ruido(1.4)*.05+.085-e,0,.05)); c=mez(c,[.05,.04,.03],s(ruido(1.3),1.9,2.3)); c=mez(c,[.24,.24,.22],s(gote,1.2,2.6)*.3)
guarda('espejo',c)
# hoja de la nota
c=np.ones((N,N,3))*[.74,.66,.48]*(1+.035*fino)[...,None]; c=mez(c,[.45,.32,.17],s(man,.5,2.3)*.6); c=mez(c,[.35,.23,.11],s(.07+.03*ruido(1.6)-e,0,.07)*.7)
for k in(.5,): c*=(1-.16*np.exp(-((y-k)/.004)**2)-.10*np.exp(-((x-k)/.004)**2)+.05*np.exp(-((y-k-.008)/.006)**2))[...,None]
ren=(np.abs(((y*18)%1)-.5)<.012)&(y>.1); c=mez(c,[.38,.42,.48],ren*.35)
guarda('hoja',c)
