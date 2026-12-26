import numpy as np, wave
rng=np.random.default_rng(2612)
rate=32000
def sound(name,length,func):
 t=np.arange(int(rate*length))/rate
 def noise(hz):
  return np.interp(t,np.arange(int(length*hz)+2)/hz,rng.normal(size=int(length*hz)+2))
 def tone(hz):
  return np.sin(np.cumsum(hz+0*t)*np.pi*2/rate)
 a=func(t,noise,tone)
 a*=np.minimum(1,np.minimum(t,length-t)*110)
 with wave.open("assets/audio/"+name+".wav","wb") as w:
  w.setparams((1,2,rate,0,'NONE',''))
  w.writeframes((a/np.max(abs(a))*30000).astype('<i2').tobytes())
sound('storm',16,lambda t,n,s:(.082*n(19000)+.097*n(2200)+.15*n(410)+.36*n(84))*(.68+.16*n(.65))+.13*s(183+4*n(.38))*(.55+.4*s(.17))+.056*n(14000)*np.maximum(n(48),0)**3)
sound('thunder',5.6,lambda t,n,s:(n(96)+.48*n(241)+.12*n(1280))*np.exp(-t*.78)*(.84+.45*n(5)))
sound('step',.38,lambda t,n,s:(n(321)+.22*n(4800)+.43*s(142-90*t))*np.exp(-t*21)+.16*n(3200)*np.exp(-abs(t-.126)*39))
sound('heavy',1.8,lambda t,n,s:(n(118)+.33*n(828)+s(62+27*np.exp(-t*11)))*np.exp(-t*5)+.31*n(167)*np.exp(-abs(t-.21)*9))
sound('voice',3.1,lambda t,n,s:(s(74+13*n(4))+s(109+8*n(8))+.49*s(361+42*n(2))+.8*n(647)+.33*n(3221))*np.sin(t*np.pi/3.1)**2*(.77+.23*s(12)))
sound('creak',1.52,lambda t,n,s:(s(254+65*n(6))+.36*s(567+62*n(11))+.65*n(771))*np.exp(-t*2.3)*(.78+.33*s(22)))
sound('metal',1.4,lambda t,n,s:(s(861)+.61*s(1193)+.4*s(3021)+n(4200)*np.exp(-t*24))*np.exp(-t*4.3))
sound('breath',2,lambda t,n,s:(n(930)+.4*n(3300))*(np.exp(-((t-.39)*4)**2)+.65*np.exp(-((t-1.38)*3.3)**2)))
sound('drag',.63,lambda t,n,s:(n(340)+.34*n(1544)+.36*s(97+n(25)*18))*(.7+.3*s(9)))
