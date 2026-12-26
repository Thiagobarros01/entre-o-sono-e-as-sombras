"""Módulos do capítulo I. Executar pelo Blender na raiz."""
import sys, os
sys.path.insert(0,os.path.abspath("scripts/tools"))
from build import *
reset()
# Silhuetas atrás das vidraças
def branch(x,y,a,r,n):
 length=R(.65,1.07)*(.54+.18*n)
 u=x+length*sin(a);v=y+length*cos(a)
 strand('Galho',[(x,y,0,1),((x+u)/2+R(-.13,.13),(y+v)/2,0,.77),(u,v,0,.51 if n else .04)],r,'coal')
 if n:
  branch(u,v,a+R(-.25,.26),r*.64,n-1)
  branch(u,v,a+R(.38,1)*(-1)**n,r*.48,n-1)
branch(-1.51,-.43,.27,.126,5)
branch(1.87,.34,-.8,.086,4)
save('Blackthorn')
reset()
# Retrato perdido
for i,c in enumerate(['oak','gold','oak','linen','ash']):
 ell('Moldura',0,0,i*.025,1.42-i*.087,1.88-i*.109,.115,c)
ell('Ombros',0,-.391,.159,.784,.497,.044,'coal')
ell('Busto',.016,-.149,.164,.171,.442,.042,'coal')
ell('Perfil',0,.17,.171,.449,.676,.042,'coal',t=.14)
ell('Coque',-.244,.323,.171,.274,.283,.033,'coal')
for j in range(8):
 box('Risco',R(-.082,.08),.185+R(-.094,.094),.2,R(.45,.72),R(.009,.029),.012,'linen',t=R(-.59,.35))
save('Portrait')
reset()
# Móbile de latão com lua, estrelas e coelho de pano
box('Cordao',0,-.39,0,.012,.78,.012,'coal')
box('Haste',0,-.79,0,1.83,.031,.025,'gold',t=.08)
for j in range(5):
 x=(j-2)*.415;h=[.91,.52,1.21,.88,.54][j];y=-.79+.08*x
 box('Fio',x,y-h*.5,0,.009,h,.009,'ash')
 if j==2:
  ell('Coelho',x,y-h-.04,0,.219,.227,.097,'plush')
  for s in [-1,1]:ell('Orelha',x+.058*s,y-h+.09,0,.068,.211,.071,'plush',t=-.31*s)
 elif j==0:
  strand('Lua',[(x+.085,y-h,0,.02),(x-.121,y-h-.126,0,1),(x-.08,y-h-.244,0,.8),(x+.152,y-h-.278,0,.02)],.078,'gold')
 else:
  for i in range(4):ell('Raio',x,y-h,0,.044,.268,.033,'gold',t=i*pi/4)
save('Mobile')
reset()
# Relógio de caixa alta
box('Caixa',0,1.98,0,1.08,3.96,.739,'oak')
for x in [-.509,.509]:
 lathe('Torneado',[(.35,.098,.098),(.58,.123,.123),(.69,.065,.065),(2.75,.074,.074),(2.93,.116,.116)],'wood',x=x,z=.399,fold=.04)
for y,w in [(.17,1.34),(.42,1.28),(2.88,1.33),(4.26,1.51),(4.38,1.63)]:
 box('Cornija',0,y,0,w,.14,1.01,'wood')
box('Nicho',0,1.66,.386,.76,2.14,.045,'coal')
for s in [-1,1]:
 box('Corrente',.21*s,2.07,.431,.018,1.56,.02,'gold')
 lathe('Peso',[(0,.041,.041),(.026,.068,.068),(.352,.068,.068),(.4,.041,.041)],'gold',x=.21*s,y=1.3+.164*s,z=.431)
p=pivot('Pendulum',None,0,2.77,.51)
box('Haste',0,-.804,0,.028,1.61,.026,'gold',p)
ell('Disco',0,-1.66,0,.318,.318,.077,'gold',p)
ell('Miolo',0,-1.66,.039,.233,.233,.048,'wood',p)
ell('Coroa',0,4.425,0,1.184,.681,.78,'oak')
save('Longcase')
reset()
# Lustre fúnebre
lathe('Eixo',[(-.1,.01,.01),(.12,.21,.21),(.38,.081,.081),(.55,.115,.115),(.7,.028,.028),(3.9,.019,.019)],'iron')
for i in range(8):
 x=cos(i*pi/4);z=sin(i*pi/4)
 strand('Braco',[(0,.17,0,1),(.55*x,-.16,.55*z,.68),(.89*x,-.058,.89*z,.54),(.86*x,.19,.86*z,.7)],.053,'gold')
 strand('Conta',[(0,.64,0,.86),(.381*x,.138,.381*z,1),(.86*x,.116,.86*z,.78)],.012,'gold')
 lathe('Cera',[(.16,.102,.102),(.201,.105,.105),(.22,.041,.041),(.49,.038,.038)],'linen',x=x*.86,z=z*.86)
 ell('Chama',x*.86,.544,z*.86,.061,.144,.069,'lamp')
 ell('Gota',x*.73,-.248,z*.73,.082,.221,.08,'gold')
save('Chandelier')
reset()
for j in range(12):
 a=R(-.46,.46);x=R(-1.6,1.6);z=R(-.53,.53)
 p=pivot('Papel',None,x,.01+j*.001,z);p.rotation_euler.z=R(-1,1)
 box('Folha',0,0,0,.34,.002,.44,'linen',p)
 for i in range(5):
  box('Traco',R(-.031,.031),.003,R(-.104,.104),R(.09,.21),.002,.009,'rust' if j%3 else 'coal',p).rotation_euler.z=R(-.31,.31)
save('Letters')
reset()
for i in range(4):
 strand('Fio',[(x, .015+.005*i, .82+sin(x*1.44+i*.09)*.21+R(-.04,.04),.84) for x in range(-3,4)],.009,'rose')
ell('Novelo',1.68,.121,1,.289,.262,.259,'rust')
for i in range(12):
 ell('Linha',1.68,.121,1,.31,.049,.275,'rose',t=i*.25)
save('Thread')
reset()
# Sombra articulada que toca o vidro do corredor.
lathe('Antebraco',[(-2.1,.22,.06),(-1.08,.171,.03),(-.47,.126,.04),(-.28,.122,.04),(-.16,.183,.05),(.07,.245,.043),(.214,.222,.026)],'coal')
for i in range(5):
 x=(i-2)*.096
 y=.16 if i else -.062
 finger=pivot('Digit'+str(i),None,x,y)
 h=[.66,.94,1.16,1.08,.77][i]
 u=[-.473,-.235,.043,.238,.437][i]
 strand('Unha',[(0,0,0,1),(.29*u,h*.37,0,.77),(.64*u,h*.69,0,.66),(.89*u,h*.86,0,.44),(u,h,0,.04)],.061,'coal',finger)
save('Imprint')
