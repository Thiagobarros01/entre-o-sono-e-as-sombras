"""Atuação em pivôs locais. Amostra as curvas Bézier do Blender para sobrepor à locomoção."""
import bpy as B, json, os
from math import sin, cos, pi

def tailor(mom,box,ell,strand,lathe,pivot):
 obj=B.data.objects
 b,h=obj['Body'],obj['Head']
 if mom:
  skirt=obj['Skirt']
  # Segunda camada de tecido, nervuras e gola rasgada.
  lathe('Sobressaia',[(-2.33,.587,.736),(-2.25,.58,.724),(-1.14,.414,.52),(-.46,.319,.413),(.04,.257,.327)],'blue',skirt,fold=.095)
  for i in range(19):
   a=2*pi*i/19
   strand('Cordao',[(.244*cos(a),.046,.331*sin(a),1),(.293*cos(a),-.314,.379*sin(a),.86),(.408*cos(a),-1.12,.526*sin(a),.7),(.604*cos(a),-2.34,.751*sin(a),.22)],.011,'ash',skirt)
  for i in range(11):
   a=pi*2*i/11
   ell('GolaPlissada',.15+.193*cos(a),1.27,.31*sin(a),.13,.27,.112,'linen',b,.73*cos(a))
  for s in (-1,1):
   for j in range(4):
    strand('Cicatriz',[(.16,.46-j*.073,s*.19,.36),(.236,.387-j*.069,s*.202,1),(.286,.264-j*.064,s*.152,.21)],.008,'rust',h)
   for j in range(4):
    strand('Tranca',[(-.245,.476,s*.164,1),(-.296,.219,s*.203,.86),(-.28,-.31,s*(.16+j*.031),.57),(-.42+j*.041,-.94+j*.052,s*.21,.06)],.04,'hair',h)
   label='R' if s>0 else 'L'
   upper=obj['Arm'+label]
   lathe('MangaRenda',[(-.56,.101,.102),(-.44,.118,.117),(-.34,.11,.106),(-.12,.154,.151),(.018,.123,.107)],'dress',upper,fold=.09)
   for j in range(3):
    lathe('PunhoCostura',[(-.51+j*.048,.112,.121),(-.49+j*.048,.118,.122)],'ash',upper,fold=.04)
  # Articulação adicional no início das falanges.
  for label in ['L','R']:
   hand=obj['Hand'+label]
   for j,digit in enumerate(sorted(hand.children,key=lambda n:n.name)):
    if not digit.name.startswith('Falange'):continue
    i=j-2
    joint=pivot('Knuckle'+label+str(i+3),hand,i*.027,0,0)
    digit.parent=joint
    digit.location.x-=i*.027
 else:
  # Perfil mais afilado, bochechas, pálpebras e mechas assimétricas.
  face=obj['Rosto']
  for v in face.data.vertices:
   f=max(0,-v.co.z)
   v.co.y*=1-.29*f
   v.co.x=v.co.x*(1-.105*f)+.13*f
  for s in (-1,1):
   ell('Bochecha',.153,.112,s*.094,.043,.053,.042,'skin',h)
   ell('Brilho',.188,.17,s*.099,.009,.009,.008,'linen',h)
   strand('Sobrancelha',[(.187,.185,s*.068,.6),(.176,.197,s*.092,1),(.157,.2,s*.117,.16)],.008,'hair',h)
   strand('Costeleta',[(.08,.289,s*.158,1),(.121,.207,s*.162,.83),(.085,.103,s*.16,.08)],.039,'hair',h)
   strand('CosturaCasaco',[(.108,.27,s*.066,.87),(.108,.119,s*.064,1),(.132,-.068,s*.061,.63)],.005,'paint',b)
   label='R' if s>0 else 'L'
   arm=obj['Elbow'+label]
   for j in range(4):
    ell('Dedo',.017*(j-1.5),-.249,s*.016,.017,.053,.024,'skin',arm,.16)
   ell('Polegar',.041,-.211,0,.029,.052,.031,'skin',arm,-.63)
   foot=obj['Foot'+label]
   lathe('Botina',[(-.028,.068,.058),(.013,.069,.059),(.051,.059,.061),(.067,.062,.062)],'oak',foot)
   box('Fivela',.012,.037,s*.057,.046,.02,.011,'gold',foot)
  strand('Boca',[(.188,.081,-.029,.3),(.194,.086,0,.71),(.188,.081,.029,.3)],.004,'oak',h)
  lathe('Barra',[(-.079,.14,.182),(-.063,.139,.181)],'blue',b,fold=.034)
  lathe('GolaMalha',[(.271,.127,.155),(.316,.13,.167),(.351,.112,.146)],'rose',b,fold=.047)

def animate(mom):
 scene=B.context.scene
 scene.render.fps=30;scene.frame_start=1
 # tempo, torso, nuca, ombro, cotovelo, punho, quadril, flexão
 clips={
 'beckon':[(0,0,0,0,0,0,0,0),(12,-.08,.32,.16,.06,-.22,0,0),(37,-.31,.18,1.21,.39,-.72,-.05,0),(52,-.34,-.17,1.31,.52,.56,-.08,.87),(63,-.32,-.2,1.28,.42,-.48,-.07,.08),(77,-.36,-.13,1.32,.51,.75,-.08,.94),(98,-.15,.26,.59,.43,-.36,-.04,.14),(124,0,0,0,0,0,0,0)],
 'fold':[(0,0,0,0,0,0,0,0),(21,-.14,-.21,.27,.29,-.2,0,.2),(43,-1.08,.19,1.49,.22,.36,-.21,.41),(59,-1.24,.44,1.36,.14,.69,-.33,.7),(86,-1.14,.57,1.28,.38,-.49,-.24,.45),(121,0,0,0,0,0,0,0)]
 } if mom else {
 'recoil':[(0,0,0,0,0,0,0,0),(4,-.19,-.16,.12,.32,0,-.052,.43),(9,.21,.16,.64,1.1,0,-.071,.61),(18,.14,.23,.83,1.29,0,-.09,.71),(35,-.09,.31,.28,.86,0,-.04,.37),(50,0,0,0,0,0,0,0)],
 'collect':[(0,0,0,0,0,0,0,0),(8,-.21,-.33,.31,.49,0,-.027,.32),(21,-.83,.26,1.31,.17,0,-.118,.73),(30,-.77,.14,1.52,.21,0,-.124,.78),(44,-.21,-.34,.76,1.12,0,-.031,.34),(62,0,0,0,0,0,0,0)]
 }
 nodes={};ranges={};start=1
 for name,keys in clips.items():
  scene.timeline_markers.new(name,frame=start)
  for t,b,h,a,e,w,y,k in keys:
   vals={'Body':b,'Head':h}
   for s,side in [(-1,'L'),(1,'R')]:
    vals['Arm'+side]=a if side=='R' or name=='recoil' else a*.56-b*.34
    vals['Elbow'+side]=e*(1+s*.09)
    vals['Leg'+side]=-b+k*(.0 if mom else 1.)
    vals['Knee'+side]=-2*k if not mom else 0.
    if mom:
     vals['Skirt']=-b
     vals['Hand'+side]=w
     for n in B.data.objects['Hand'+side].children:vals[n.name]=k
    else:vals['Scarf']=b*.37
   for node,v in vals.items():
    o=B.data.objects[node];nodes[node]=o
    o.rotation_euler.y=-v
    o.keyframe_insert(data_path='rotation_euler',index=1,frame=start+t)
   o=nodes['Body'];o.location.z=(3.15 if mom else .49)+y
   o.keyframe_insert(data_path='location',index=2,frame=start+t)
  ranges[name]=(start,start+keys[-1][0]);start+=keys[-1][0]+10
 scene.frame_end=start-10
 out={'nodes':list(nodes),'clips':{},'fps':30}
 for name,(a,b) in ranges.items():
  data=[]
  for f in range(a,b+1):
   scene.frame_set(f)
   data.append([round(-n.rotation_euler.y,5) for n in nodes.values()]+[round(nodes['Body'].location.z,5)])
  out['clips'][name]=data
 scene.frame_set(1)
 name='Mother' if mom else 'Child'
 with open('assets/animations/'+name+'.json','w') as f:json.dump(out,f,separators=(',',':'))
 B.ops.wm.save_as_mainfile(filepath=os.path.abspath('assets/models/blender/'+name+'.blend'))
