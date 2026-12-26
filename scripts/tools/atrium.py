"""Modelos da ala das três chaves. Executar na raiz do projeto."""
import os,sys
sys.path.insert(0,os.path.abspath('scripts/tools'))
from build import *
def ring(x,y,z,r,d,c,p=None):
 O.mesh.primitive_torus_add(major_radius=r, minor_radius=d,major_segments=48,minor_segments=8)
 a=finish(B.context.object,'Aro',x,y,z,c,p)
 a.rotation_euler.x=pi/2
def post(x,y,z,h,c):
 lathe('Coluna',[(0,.18,.18),(.12,.2,.2),(.21,.13,.13),(h-.24,.085,.085),(h-.22,.161,.161),(h,.161,.161)],c,x=x,y=y,z=z,fold=.045)
reset()
for s in [-1,1]:
 post(s*1.39,0,0,3.12,'oak')
 for i in range(5):box('Painel',s*.63,.34+i*.595,0,1.17,.56,.162,'wood')
ell('Rosacea',0,3.02,0,2.81,2.79,.174,'oak')
for r,c in [(1.51,'wood'),(1.37,'gold'),(1.23,'iron')]:
 strand('Arco',[(r*cos(i*pi/20),3.05+r*sin(i*pi/20),.08,1) for i in range(21)],.062,c)
for i in range(7):box('Grade',0,3.02,.123,2.35,.032,.063,'gold',t=pi*i/7)
for i in range(2):ring(0,3.05,.19,.88+i*.099,.037,'gold')
ell('Cobre',0,3.05,.23,1.65,1.65,.089,'iron')
for y in [.19,1.69,2.71]:
 box('Barra',0,y,.113,2.65,.105,.076,'iron')
 for i in range(11):ell('Cravo',i*.245-1.22,y,.162,.037,.037,.045,'gold')
ring(0,1.02,.29,.186,.029,'gold')
ell('Batedor',0,1.2,.22,.19,.2,.191,'lamp')
save('Portal')
for j,name in enumerate(('Sun','Moon','Star')):
 reset()
 if j==0:
  ring(0,0,0,.232,.037,'lamp')
  ell('Sol',0,0,0,.31,.31,.097,'gold')
  for i in range(12):
   t=i*pi/6
   ell('Raio',.38*sin(t),.38*cos(t),0,.059,.204,.048,'lamp',t=-t)
 elif j==1:
  strand('Lua',[(.23,.41,0,.01),(-.137,.336,0,.66),(-.31,.01,0,1),(-.15,-.29,0,.77),(.279,-.38,0,.01)],.161,'lamp')
  ell('Gota',.18,.044,0,.108,.108,.085,'gold')
 else:
  for i in range(4):ell('Estrela',0,0,0,.098,1.09 if i%2==0 else .66,.059,'lamp',t=i*pi/4)
  ell('Nucleo',0,0,.036,.241,.241,.102,'gold')
 save(name)
reset()
post(0,0,0,.88,'iron')
ell('Prato',0,.701,.14,.451,.451,.144,'gold')
ell('Botao',0,.701,.224,.301,.301,.119,'rose')
for i in range(2):
 ring(0,1.61,0,.591+i*.059,.036,'gold')
ell('Esmalte',0,1.61,-.076,1.143,1.143,.1,'iron')
save('Stand')
reset()
for i in range(2):ring(0,0,0,.756+i*.092,.051,'wood' if i==0 else 'gold')
ell('Mostrador',0,0,-.09,1.49,1.49,.111,'linen')
for i in range(12):
 t=i*pi/6
 box('Hora',.621*sin(t),.621*cos(t),0,.05,.16 if i%3==0 else .065,.028,'coal',t=-t)
p=pivot('Dial')
box('Seta',0,.246,.068,.082,.6,.049,'rust',p)
for s in [-1,1]:box('Ponta',s*.083,.448,.071,.043,.258,.04,'rust',p,t=s*.77)
ell('Pino',0,0,.087,.19,.19,.127,'gold')
save('Dial')
reset()
ring(0,.29,0,.18,.032,'gold')
ring(0,.29,0,.11,.018,'lamp')
box('Corpo',0,-.069,0,.067,.44,.069,'gold')
for i in range(3):box('Segredo',.058,-.273+i*.066,0,.105+.03*(i%2),.039,.046,'gold')
save('Key')
reset()
for s in [-1,1]:post(1.8*s,0,0,4.43,'iron')
box('Verga',0,4.59,0,4.31,.24,.31,'wood')
for i in range(3):box('Friso',0,.134+i*.14,0,1.36-i*.22,.133,.76,'wood')
post(0,.4,0,2.94,'wood')
p=pivot('Beam',None,0,3.21,.15)
box('Travessao',0,0,0,3.11,.121,.113,'gold',p)
ell('Centro',0,0,.05,.32,.32,.184,'rust',p)
box('Agulha',0,.369,0,.051,.842,.059,'gold',p)
ell('Alvo',0,4.19,0,.171,.171,.111,'lamp')
for s,label in [(-1,'Left'),(1,'Right')]:
 pan=pivot(label,p,s*1.36,0,0)
 for u in [-1,1]:
  strand('Tirante',[(0,0,0,1),(.54*u,-1.21,0,1)],.014,'gold',pan)
 lathe('Prato',[(-1.39,.16,.16),(-1.36,.31,.31),(-1.22,.59,.59),(-1.19,.59,.59)],'gold',pan)
save('Scale')
reset()
lathe('Peso',[(0,.101,.101),(.043,.133,.133),(.237,.107,.107),(.282,.07,.07)],'rust')
ring(0,.328,0,.053,.018,'gold')
save('Weight')
reset()
for s in [-1,1]:post(s*2.78,0,0,5.7,'iron')
for i in range(8):
 x=i*.75-2.625
 box('Vidro',x,2.86,0,.731,5.55,.043,'glass')
 box('Caixilho',x-.375,2.86,.041,.056,5.69,.067,'iron')
for y in [.24,1.73,3.12,4.51,5.66]:box('Trave',0,y,.063,6,.074,.106,'iron')
for s in [-1,1]:
 strand('Nervura',[(s*2.83,2.39,.16,1),(s*2.24,4.01,.16,1),(0,5.46,.16,1)],.054,'iron')
save('Conservatory')
reset()
for j in range(9):
 x=R(-2.21,2.21);h=R(1.74,4.91)
 strand('Raiz',[(x,0,0,1),(x+R(-.32,.32),h*.42,0,.78),(x+.17,h,.03,.11)],.036,'oak')
 for i in range(6):
  s=(-1)**i
  ell('Folha',x+s*.159,h*(i+1)/7,.09,.125,.531,.069,'wool',t=-s*.83)
save('Briar')
