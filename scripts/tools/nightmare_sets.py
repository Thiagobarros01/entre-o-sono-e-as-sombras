"""Peças arquitetônicas originais do dormitório onírico."""
import os,sys,math
sys.path.insert(0,os.path.abspath('scripts/tools'))
from build import *

reset()
for side in (-1,1):
 post=pivot('Nervo'+str(side))
 strand('Osso',[(side*1.55,0,0,1),(side*1.35,1.1,0,.7),(side*.81,3.05,-.25,.48),(0,4.2,-.45,.05)],.16,'bone',post)
 for i in range(7):
  h=.43+i*.43
  strand('Costela',[(side*(1.5-i*.1),h,0,1),(side*(1.21-i*.12),h+.21,.22,.72),(side*(.8-i*.08),h+.26,.11,.02)],.06,'ash',post)
ell('Nodo',0,4.17,-.45,.64,.47,.54,'rust')
save('RibArch')

reset()
for side in (-1,1):
 box('Pilar',side*1.8,1.8,0,.19,3.6,.24,'oak')
 for i in range(6):
  strand('Veia',[(side*1.8,.2,0,1),(side*(1.74+.08*math.sin(i)),1.1+i*.39,.12,.56),(side*1.58,3.8,-.07,.03)],.023,'rust')
for h in [.24,2.2,3.6]:box('Trave',0,h,0,3.75,.16,.3,'wood')
for i in range(15):box('Ripa',-1.65+i*.235,1.36,0,.069,2.05,.11,'iron')
ell('Almofada',0,.47,-.13,2.78,.28,1.22,'linen')
for side in (-1,1):
 for i in range(4):
  strand('Fio',[(side*(.62+i*.27),3.5,-.12,1),(side*(.7+i*.27),2.1,.13,.4),(side*(.65+i*.27),1.05,.18,.02)],.013,'ash')
save('CribTower')

reset()
strand('Pulso',[(0,0,0,1),(.22,1.12,0,.86),(.57,2.02,.08,.57),(.72,2.86,.16,.25)],.28,'bone')
ell('Palma',.72,2.88,.15,.72,.39,.46,'ash')
for i in range(5):
 strand('Dedo',[(.55+i*.08,2.9,.15,1),(.45+i*.12,3.5,.13,.65),(.4+i*.17,4.03+.17*math.sin(i),.1,.06)],.06,'bone')
save('RootHand')
