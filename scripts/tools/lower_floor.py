"""Andar inferior de A casa. Execute no Blender a partir da raiz."""
import sys, os
sys.path.insert(0,os.path.abspath("scripts/tools"))
from build import *
def hoop(x,y,z,r,d,c,p=None):
 O.mesh.primitive_torus_add(major_radius=r, minor_radius=d,major_segments=48,minor_segments=8)
 o=finish(B.context.object,'Aro',x,y,z,c,p)
 o.rotation_euler.x=pi/2
 return o
reset()
lathe('Caldeira',[(0,.79,.72),(.17,.88,.82),(.27,.81,.75),(3.16,.81,.75),(3.32,.79,.7),(3.54,.55,.51),(3.65,.25,.25),(5.7,.18,.18)],'iron')
for y in [.33,1.53,3.06]:
 lathe('Cinta',[(y,.84,.78),(y+.11,.84,.78)],'rust')
 for i in range(-3,4):ell('Rebite',.832*sin(i*.41),y+.056,.78*cos(i*.41),.081,.081,.08,'gold')
for s in [-1,1]:
 strand('Serpentina',[(s*.48,3.14,0,1),(s*1.13,3.34,0,1),(s*1.31,2.9,0,1),(s*1.31,1.1,0,1),(s*1.51,.72,0,1),(s*1.96,.72,0,1)],.111,'rust')
 for y in [1.41,2.53]:
  lathe('Luva',[(y,.145,.145),(y+.16,.145,.145)],'gold',x=1.31*s)
ell('Visor',0,2.31,.743,1.144,1.144,.16,'linen')
hoop(0,2.31,.805,.59,.061,'gold')
for i in range(16):
 a=i*pi/8
 box('Escala',.46*sin(a),2.31+.46*cos(a),.831,.031,.12,.014,'coal',t=-a)
for i in range(-2,3):
 a=i*.081
 box('Alvo',.551*sin(a),2.31+.551*cos(a),.887,.051,.132,.02,'lamp',t=-a)
p=pivot('Needle',None,0,2.31,.88)
box('Ponteiro',0,.227,0,.071,.523,.041,'rust',p)
ell('Eixo',0,0,0,.15,.15,.05,'coal',p)
p=pivot('Wheel',None,0,.87,.96)
hoop(0,0,0,.419,.054,'rose',p)
for i in range(3):box('Raio',0,0,0,.056,.841,.065,'rust',p,t=i*pi/3)
ell('Trava',0,0,0,.237,.237,.188,'gold',p)
ell('Manopla',0,.393,.104,.109,.117,.24,'linen',p)
save('Boiler')
reset()
for y in [.25,1.22,3.56,4.21]:
 box('Travessa',0,y,0,.179,.144,3.7,'iron')
for i in range(-6,7):
 lathe('Barra',[(0,.031,.031),(.14,.086,.086),(.21,.047,.047),(3.8,.047,.047),(4.18,.096,.096),(4.43,.01,.01)],'iron',z=i*.288)
for i in range(6):
 box('Filete',0,.32+i*.68,1.72,.213,.179,.23,'gold')
save('Portcullis')
reset()
for s in [-1,1]:
 lathe('Pedestal',[(0,.193,.193),(.18,.116,.116),(.38,.066,.066),(3.72,.065,.065),(3.84,.117,.117),(4,.01,.01)],'wood',x=s*1.35)
for i,c in enumerate(['oak','gold','wood','iron']):
 ell('Moldura',0,2.11,.08*i,2.91-.127*i,4.16-.168*i,.219,c)
ell('Silver',0,2.11,.346,2.42,3.534,.056,'blue')
for j in range(12):
 t=j*pi/6
 ell('Perola',1.316*sin(t),2.11+1.91*cos(t),.186,.082,.082,.072,'gold')
save('LookingGlass')
reset()
lathe('Base',[(0,.53,.53),(.09,.54,.54),(.17,.44,.44),(.21,.419,.419),(.63,.419,.419),(.71,.52,.52),(.83,.52,.52)],'wood',fold=.035)
for y in [.15,.71]:
 lathe('Filete',[(y,.52,.52),(y+.046,.52,.52)],'gold')
ell('Botao',0,.452,.454,.267,.267,.122,'rose')
for s in [-1,1]:
 lathe('Coluna',[(.79,.055,.055),(2.28,.055,.055)],'gold',x=s*.5)
lathe('Tenda',[(2.24,.69,.69),(2.38,.71,.71),(2.81,.071,.071)],'rust',fold=.096)
ell('Pinha',0,2.84,0,.129,.184,.13,'gold')
hoop(0,1.51,-.17,.535,.034,'gold')
save('Carousel')
reset()
# Espantalho coberto, tecido com dobras irregulares.
lathe('Lencol',[(.055,.69,.49),(.23,.6,.45),(1.13,.469,.334),(1.86,.388,.28),(2.03,.29,.27), (2.13,.23,.237,.064),(2.41,.208,.227,.07),(2.53,.157,.159,.05),(2.6,.031,.042)],'linen',fold=.124)
for s in [-1,1]:
 strand('Costura',[(.066,2.601,0,1),(.208,2.484,s*.17,1),(.198,2.14,s*.197,1),(.231,1.67,s*.269,1),(.398,.067,s*.47,.48)],.012,'rust')
save('Shroud')
reset()
for j in range(7):
 x=(j-3)*.455
 h=R(1.27,2.89)
 box('Tubo',x,h*.5+.43,0,.316,h,.371,'gold',b=.143)
 ell('Boca',x,h+.38,.136,.205,.276,.136,'coal')
 box('Anel',x,h+.54,0,.35,.084,.384,'iron')
box('Caixa',0,.34,0,3.54,.68,.69,'oak')
for i in range(11):box('Tecla',-1.454+i*.29,.62,.39,.27,.06,.3,'linen',t=.026)
save('Organ')
reset()
box('Viga',0,3.64,0,5.9,.117,.143,'iron')
for i in range(3):
 x=i*1.78-1.78
 strand('Laço',[(x-.59,3.62,0,1),(x,3.17,0,1),(x+.59,3.62,0,1)],.038,'gold')
 lathe('Sino',[(1.97,.484,.484),(2.08,.479,.479),(2.27,.32,.32),(2.82,.26,.26),(2.96,.14,.14),(3.21,.065,.065)],'gold',x=x)
 ell('Badalo',x,1.966,0,.217,.257,.217,'iron')
 strand('Corda',[(x,1.973,0,1),(x,.96,.047,1),(x,.75,.138,1)],.029,'rose')
 hoop(x,.613,.149,.14,.029,'gold')
save('Belfry')
