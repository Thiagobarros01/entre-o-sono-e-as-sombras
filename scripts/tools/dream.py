import sys,os
sys.path.insert(0,os.path.abspath('scripts/tools'))
from build import *
reset()
body=pivot('Thorax',None,0,1.95,0)
ell('Costas',0,0,0,1.6,.68,1.04,'bone',body)
for i in range(13):
 t=i/12
 ell('Vertebra',-.7+t*1.4,.32-.12*sin(t*pi),0,.15,.16,.22,'ash',body)
for s in [-1,1]:
 for i in range(6):
  strand('Costela',[(.43-i*.16,.21,s*.1,1),(.49-i*.16,.02,s*.48,.8),(.43-i*.16,-.23,s*.32,.25)],.043,'bone',body)
 neck=pivot('Cabeca'+str(s),body,s*.76,-.07,0)
 ell('Mascara',s*.16,-.1,0,.48,.65,.4,'linen',neck)
 for j in range(7):
  strand('Prega',[(s*.2,-.35+j*.073,-.19,.3),(s*.36,-.35+j*.073,0,1),(s*.2,-.35+j*.073,.19,.3)],.009,'ash',neck)
 for side in [-1,1]:
  arm=pivot('Limb'+str(s)+str(side),body,s*.59,-.03,side*.38)
  strand('Braco',[(0,0,0,1),(s*.43,-.55,side*.23,.7),(s*.61,-1.17,side*.46,.4)],.083,'bone',arm)
  for f in range(5):
   strand('Dedo',[(s*.61,-1.17,side*.46,.7),(s*(.73+.035*f),-1.6,side*(.42+.07*f),.5),(s*(.94+.04*f),-1.92,side*(.51+.08*f),.03)],.027,'bone',arm)
  for frame in range(1,122,10):
   arm.rotation_euler.y=.25*sin(frame*.052+s+side)
   arm.keyframe_insert(data_path='rotation_euler',frame=frame)
for frame in range(1,122,10):
 body.location.z=1.95+.08*sin(frame*.052)
 body.keyframe_insert(data_path='location',frame=frame)
B.context.scene.frame_end=121
B.context.scene.render.fps=30
B.context.scene.frame_set(1)
save('Vigilia')
