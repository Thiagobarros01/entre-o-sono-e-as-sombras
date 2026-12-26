import numpy as n
from PIL import Image
rng=n.random.default_rng(728)
N=512
y,x=n.mgrid[:N,:N]/N
def noise(a,b):
 t=rng.normal(size=(a,b)).astype('f')
 return n.asarray(Image.fromarray(n.tile(t,(3,3))).resize((N*3,N*3),Image.Resampling.BICUBIC))[N:2*N,N:2*N]
def write(name,v):
 Image.fromarray(n.clip(v*255,0,255).astype('uint8')).save('assets/textures/'+name+'.png')
for name in 'wood wall rust fabric glass concrete soil toy wet'.split():
 fine=noise(N,N)
 cloud=noise(8,8)*.48+noise(27,27)*.25+noise(76,76)*.14
 v=cloud+.104*fine
 if name=='wood':
  grain=n.sin(y*340+noise(30,4)*4+cloud*2)
  v=.28*cloud+.21*grain+.39*noise(260,13)+.104*fine
 if name=='wall':
  u=n.cos(x*25.133);w=n.cos(y*18.85)
  v+=.61*(n.abs(u+w)<.22)+.4*(u*w>.56)-1.6*(noise(5,26)+cloud>1.44)
 if name=='rust':v-=1.41*(cloud+fine*.16>0.3)
 if name=='fabric':v=.36*cloud+.32*fine+.45*n.sin(x*804)*n.cos(y*804)
 if name=='glass':v=.16*cloud+.38*noise(6,225)+.22*(noise(55,145)>1.3)
 if name=='toy':v=.33*cloud-.9*(fine>1.88)
 if name=='soil':v+=.48*fine
 a=.74+v*.245
 write(name,a)
 gy,gx=n.gradient(v)
 q=n.stack([-gx,-gy,n.full_like(v,1.45)],-1)
 write(name+'_n',.5+.5*q/n.linalg.norm(q,axis=-1,keepdims=True))
 write(name+'_orm',n.stack([.94+v*.09,(.23 if name in ('wet','glass') else .76)+v*.16,n.full_like(v,.48 if name=='rust' else 0)],-1))
