"""Resonâncias mecânicas curtas dos três brinquedos."""
import math,random,struct,wave
random.seed(23)
for i,hz in enumerate([317,489,736]):
 with wave.open('assets/audio/chime%d.wav'%i,'wb') as f:
  f.setparams((1,2,32000,0,'NONE',''))
  b=bytearray()
  for j in range(35200):
   t=j/32000
   a=sum(math.cos(t*math.tau*hz*r)*math.exp(-t*(4+r))/r for r in (1,2.73,4.18,6.63))
   a+=random.uniform(-1,1)*math.exp(-t*103)
   b+=struct.pack('<h',int(10900*a*min(t*750,1)))
  f.writeframes(b)

def impact(name, seconds, resonances, pulses):
 data=bytearray()
 for j in range(int(32000*seconds)):
  t=j/32000
  sample=0.
  for start,gain in pulses:
   age=t-start
   if age<0:continue
   wavelet=sum(math.sin(age*math.tau*hz)*math.exp(-age*decay)*weight for hz,decay,weight in resonances)
   sample+=gain*(wavelet+random.uniform(-.41,.41)*math.exp(-age*251))*min(1,age*1430)
  data+=struct.pack('<h',int(28200*math.tanh(sample)))
 with wave.open('assets/audio/'+name+'.wav','wb') as f:
  f.setparams((1,2,32000,0,'NONE',''))
  f.writeframes(data)
impact('tick',.41,[(1250,86,.7),(2290,58,.4),(491,64,.56)],[(0,1),(.044,.51)])
impact('knock',1.4,[(127,18,.67),(204,24,.62),(67,9,.41)],[(0,.8),(.23,.57),(.726,1)])
impact('pulse',.72,[(51,23,.97),(83,29,.48),(39,13,.49)],[(0,1),(.185,.61)])
