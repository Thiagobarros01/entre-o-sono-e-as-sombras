import bpy as B, math as M, random, os
from math import sin,cos,pi
random.seed(43)
R=random.uniform
O=B.ops
root=os.path.abspath('assets/models')
def reset():
 O.wm.read_factory_settings(use_empty=True);B.context.preferences.filepaths.save_version=0
def save(name):
 O.object.select_all(action='DESELECT')
 O.wm.save_as_mainfile(filepath=os.path.abspath('assets/models/blender/'+name+'.blend'))
 O.export_scene.gltf(filepath=root+'/'+name+'.glb',export_yup=True,export_apply=True,export_cameras=False)
def pos(x,y,z):return (x,-z,y)
def pivot(name,p=None,x=0,y=0,z=0):
 a=B.data.objects.new(name,None);B.context.collection.objects.link(a);a.parent=p;a.location=pos(x,y,z);return a
colors=dict(ash='393533',hair='211b20',skin='b38a72',linen='c7b797',rust='803c2e',wool='38545b',coal='151419',gold='b68648',wood='614135',oak='36262a',paint='818571',dress='302d36',bone='a89883',rose='984637',glass='91cadb',wall='466060',iron='282830',lamp='ffce82',plush='ae9270',blue='344253')
def finish(a,n,x,y,z,c,p,angle=0):
 a.name=n;a.parent=p;a.location=pos(x,y,z);a.rotation_euler.y=-angle
 m=B.data.materials.get(c)
 if not m:
  m=B.data.materials.new(c);m.diffuse_color=(*[(int(colors[c][i:i+2],16)/255)**2.2 for i in (0,2,4)],1);m.roughness=.82
  m.use_nodes=True
  node=next(q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED')
  node.inputs['Base Color'].default_value=m.diffuse_color
  node.inputs['Roughness'].default_value=.82
 a.data.materials.append(m);return a
def box(n,x,y,z,w,h,d,c,p=None,b=.025,t=0):
 O.mesh.primitive_cube_add(size=1);a=B.context.object;a.dimensions=(w,d,h);O.object.transform_apply(location=False,rotation=False,scale=True)
 if b:
  m=a.modifiers.new('Borda','BEVEL');m.width=min(b,w*.4,h*.4,d*.4);m.segments=3
 return finish(a,n,x,y,z,c,p,t)
def ell(n,x,y,z,w,h,d,c,p=None,t=0):
 O.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,radius=1);a=B.context.object;a.scale=(w/2,d/2,h/2)
 for f in a.data.polygons:f.use_smooth=True
 return finish(a,n,x,y,z,c,p,t)
def lathe(n,rings,c,p=None,x=0,y=0,z=0,fold=0):
 v=[];f=[];N=40
 for j,row in enumerate(rings):
  h,w,d,*offset=row
  for i in range(N):
   t=2*pi*i/N;q=1+fold*sin(10*t+.6*j)
   v.append((w*q*cos(t)+(offset or [0])[0],d*q*sin(t),h))
   if j:
    k=(j-1)*N+i;l=(j-1)*N+(i+1)%N;f.append((k,l,l+N,k+N))
 f.extend([tuple(reversed(range(N))),tuple(range(len(v)-N,len(v)))])
 m=B.data.meshes.new(n);m.from_pydata(v,[],f);a=B.data.objects.new(n,m);B.context.collection.objects.link(a)
 for face in m.polygons:face.use_smooth=True
 return finish(a,n,x,y,z,c,p)
def strand(n,points,r,c,parent=None):
 # Tubos de raio variável para fios, cabelo e ramos.
 curve=B.data.curves.new(n,'CURVE');curve.dimensions='3D'
 curve.resolution_u=3;curve.bevel_depth=r;curve.bevel_resolution=1
 spline=curve.splines.new('BEZIER');spline.bezier_points.add(len(points)-1)
 for b,(x,y,z,w) in zip(spline.bezier_points,points):
  b.co=pos(x,y,z);b.radius=w;b.handle_left_type=b.handle_right_type='AUTO'
 a=B.data.objects.new(n,curve);B.context.collection.objects.link(a)
 O.object.select_all(action='DESELECT');a.select_set(True);B.context.view_layer.objects.active=a
 O.object.convert(target='MESH')
 return finish(B.context.object,n,0,0,0,c,parent)
def actor(mom):
 reset();a=pivot('Body',None,0,3.15 if mom else .49)
 if mom:
  skirt=pivot('Skirt',a)
  lathe('Luto',[(-3,.62,.76),(-2.84,.65,.8),(-2,.49,.61),(-.55,.29,.38),(.12,.218,.27)],'dress',skirt,fold=.10)
  lathe('Corpete',[(-.135,.262,.321),(0,.24,.32),(.36,.16,.2,-.07),(.92,.245,.37,.04),(1.14,.19,.44,.11),(1.24,.12,.19,.13)],'dress',a,fold=.09)
  for i in range(3):lathe('Bainha',[(-2.94+i*.09,.665,.812),(-2.91+i*.09,.659,.81)],'ash',skirt,fold=.09)
  for j in range(14):
   t=j*2*pi/14
   strand('Farrapo',[(.43*cos(t),-1.65,.57*sin(t),.3),(.63*cos(t),-2.6,.79*sin(t),1),(.71*cos(t),R(-3.16,-2.94),.86*sin(t),.05)],.04,'hair',skirt)
  for j in range(3):
   lathe('Renda',[(1.12+j*.046,.25,.41,.09),(1.16+j*.046,.23,.38,.09)],'ash',a,fold=.14)
  ell('Gola',.14,1.2,0,.45,.14,.76,'bone',a)
  ell('Pescoco',.23,1.46,0,.18,.81,.19,'bone',a,-.36)
  h=pivot('Head',a,.34,1.71)
  ell('Vazio',.08,.2,0,.56,.85,.51,'bone',h,.22)
  ell('Coque',-.27,.39,0,.36,.38,.38,'hair',h)
  ell('Veu',-.089,.33,0,.49,.79,.565,'hair',h,.22)
  for j in range(30):
   side=(-1)**j;u=R(.12,.27)*side
   strand('Fio',[(-.12,.56,u*.59,.45),(-.22,.1,u,1),(-.17+R(-.12,.12),-.31,u*1.06,.74),(R(-.32,.05),R(-1.13,-.5),u*1.31,.03)],R(.008,.023),'hair',h)
  for i in range(9):ell('Mecha',R(-.24,.01),-.04,R(.18,.26)*(-1)**i,.034,R(.7,1.37),.025,'hair',h,R(-.18,.12))
  for i in range(9):ell('Botao',.297-i*.017,.98-i*.095,0,.044,.044,.044,'gold',a)
  for s in (-1,1):
   strand('Costura',[(.22,.043,s*.14,.3),(.12,.391,s*.109,1),(.15,.92,s*.254,1),(.21,1.14,s*.33,.5)],.008,'rust',a)
   for i in range(7):
    angle=.57+i*.19
    ell('Ponto',.08+.284*sin(angle),.2+.422*cos(angle),s*.045,.021,.012,.097,'ash',h,-angle)
 else:
  lathe('Casaco',[(-.085,.132,.175),(-.06,.136,.18),(.15,.103,.14),(.28,.104,.16),(.32,.08,.09)],'wool',a,fold=.025)
  ell('Gola',0,.317,0,.26,.103,.33,'rust',a)
  scarf=pivot('Scarf',a,-.093,.31)
  strand('Lenco',[(0,0,0,1),(-.057,-.09,0,.92),(-.086,-.213,.041,.77),(-.134,-.299,.056,.38)],.049,'rose',scarf)
  for s in (-1,1):
   ell('Bolso',.043,.041,s*.151,.117,.105,.036,'blue',a,-.11)
   ell('Rebite',.056,.056,s*.17,.019,.019,.014,'gold',a)
  for i in range(3):ell('Botao',.115,.211-i*.084,0,.023,.03,.03,'gold',a)
  h=pivot('Head',a,.02,.33)
  ell('Rosto',.025,.173,0,.36,.394,.368,'skin',h)
  ell('Nariz',.198,.134,0,.055,.048,.052,'skin',h)
  ell('Cabelo',-.027,.244,0,.421,.367,.434,'hair',h)
  for i in range(19):
   t=i*2*pi/19
   ell('Franja',.183*cos(t),.2+.09*cos(t)+R(-.022,.022),.188*sin(t),.091,R(.122,.202),.08,'hair',h,-.32)
  ell('Tufo',-.116,.413,0,.163,.056,.099,'hair',h,-.45)
  for s in [-1,1]:
   ell('Olho',.174,.163,s*.091,.027,.045,.024,'coal',h)
   ell('Orelha',0,.14,s*.183,.064,.089,.038,'skin',h)
 for s,label in [(-1,'L'),(1,'R')]:
  l=pivot('Leg'+label,a,0,0,s*(.16 if mom else .079));d=1.51 if mom else .217
  ell('Calca',0,-d*.5,0,.14,d*1.32,.132,'coal' if mom else 'blue',l)
  k=pivot('Knee'+label,l,0,-d)
  ell('Meia',0,-d*.5,0,.098,d*1.14,.094,'ash' if mom else 'linen',k)
  foot=pivot('Foot'+label,k,0,-d)
  ell('Sapato',.04,-.017,0,.34 if mom else .19,.112 if mom else .083,.112,'oak',foot)
  if not mom:
   ell('Sola',.039,-.045,0,.194,.025,.112,'coal',foot)
   for j in range(3):box('Cadarco',.048+j*.02,.018-j*.003,0,.009,.011,.085,'linen',foot)
  u=pivot('Arm'+label,a,.099 if mom else 0,1.12 if mom else .26,s*(.398 if mom else .157));d=1.35 if mom else .192
  ell('Manga',0,-d*.43,0,.178 if mom else .109,d*1.23,.18 if mom else .104,'dress' if mom else 'wool',u)
  e=pivot('Elbow'+label,u,0,-d)
  ell('Antebraco',0,-d*.48,0,.111 if mom else .092,d*1.13,.103 if mom else .09,'bone' if mom else 'wool',e)
  ell('Punho',0,-d*.87,0,.132 if mom else .098,.086 if mom else .054,.13 if mom else .095,'rust' if not mom else 'ash',e)
  ell('Palma',0,-d*1.09,0,.157 if mom else .083,.34 if mom else .099,.088,'bone' if mom else 'skin',e)
  if mom:
   hand=pivot('Hand'+label,e,0,-1.55)
   for i in range(5):
    u=(i-2)*.039;length=.55-.059*abs(i-2)
    strand('Falange',[(u*.68,0,0,1),(u*1.19,-length*.36,.017,.81),(u*1.9+.036,-length*.78,.02,.61),(u*1.9+.119,-length,.04,.06)],.021,'bone',hand)
   lathe('Punho',[(-1.32,.095,.098),(-1.14,.074,.082)],'dress',e,fold=.1)
 import sys
 sys.path.insert(0,os.path.abspath('scripts/tools'))
 from acting import tailor,animate
 tailor(mom,box,ell,strand,lathe,pivot)
 save('Mother' if mom else 'Child')
 animate(mom)
if __name__=='__main__':
 actor(False)
 actor(True)
 if '--actors' not in __import__('sys').argv:
  reset()
  for s in [-1,1]:
   ell('Orelha',s*.087,.492,0,.089,.33,.079,'plush',None,-s*.36)
   ell('Forro',s*.087,.492,.034,.048,.244,.024,'rust',None,-s*.36)
   ell('Pata',s*.094,.056,.057,.13,.108,.19,'plush')
   ell('Braco',s*.128,.167,0,.075,.217,.093,'plush',None,s*.33)
  ell('Tronco',0,.166,0,.244,.29,.19,'plush')
  ell('Fita',0,.265,0,.234,.051,.197,'rose')
  ell('Cabeca',0,.349,.025,.295,.232,.235,'plush',None,-.16)
  for s in [-1,1]:
   ell('Botao',s*.058,.344-s*.01,.135,.03,.035,.012,'coal')
   box('Costura',s*.017,.298,.139,.043,.006,.006,'oak',t=-s*.52)
  ell('Nariz',0,.317,.146,.03,.025,.022,'rust')
  save('Rabbit')
  reset()
  for s in [-1,1]:
   for z in [-.63,.63]:
    lathe('Coluna',[(0,.088,.088),(.13,.075,.075),(.19,.046,.046),(.29,.079,.079),(.99,.053,.053),(1.05,.085,.085),(1.13,.042,.042)],'wood',x=s*1.6,z=z)
    ell('Pinha',s*1.6,1.16,z,.141,.18,.141,'gold')
   for j in range(7):box('Grade',s*1.6,.736,(j-3)*.176,.054,.53,.05,'wood')
   box('Travessa',s*1.6,1,0,.087,.089,1.28,'wood')
  box('Estrado',0,.361,0,3.24,.151,1.34,'oak')
  box('Colchao',0,.519,0,3.11,.24,1.32,'linen',b=.116)
  ell('Travesseiro',-1.02,.688,0,.944,.279,1.14,'linen',t=-.13)
  for i in range(28):
   x=i*.078-.63
   box('Edredom',x,.622,.094,.137,.23+R(-.032,.032),1.42,'blue',b=.065)
   box('Queda',x,.445,.746,.134,.51+.114*sin(i*.42),.117,'blue',b=.055)
  box('Debrum',-.61,.709,.09,.16,.097,1.42,'paint')
  save('Bed')
  reset()
  box('Fundo',0,1.57,0,2.12,3.07,.88,'oak')
  for i in [-1,1]:
   x=i*.512
   box('Folha',x,1.62,.461,.99,2.81,.104,'wood',t=i*.009)
   for y,h in [(1,.98),(2.255,1.29)]:
    box('Friso',x,y,.524,.781,h,.057,'oak')
    box('Relevo',x,y,.563,.693,h-.104,.049,'wood')
   ell('Puxador',i*.125,1.34,.589,.099,.166,.126,'gold')
   for j in range(5):box('Veneziana',x,2.38+j*.083,.599,.48,.038,.033,'oak')
  for y,w in [(.122,2.29),(3.09,2.26),(3.22,2.39)]:box('Cornija',0,y,0,w,.143,1.15,'wood')
  ell('Coroa',0,3.287,0,1.53,.34,.69,'oak')
  save('Wardrobe')
  reset()
  for i in range(5):box('Tabua',0,.1+i*.145,0,1.24,.14,1.02,'wood')
  for s in [-1,1]:
   box('Cinta',s*.468,.417,0,.109,.791,1.067,'iron')
   for i in range(5):ell('Rebite',s*.47,.107+i*.15,.544,.031,.031,.017,'gold')
  box('Tampa',0,.779,0,1.304,.089,1.08,'rust')
  box('Fecho',0,.633,.538,.118,.181,.04,'gold')
  save('Chest')
  reset()
  for s in [-1,1]:
   box('Batente',s*1.55,2.78,0,.25,5.56,.341,'oak')
   box('Filete',s*1.54,2.78,.2,.089,5.55,.095,'wood')
  box('Verga',0,5.56,0,3.56,.28,.49,'wood')
  box('Folha',0,2.7,0,2.91,5.4,.15,'oak')
  for x in [-.67,.67]:
   for y in [1.35,4]:
    box('Moldura',x,y,.09,1.18,2.31,.13,'wood')
    box('Almofada',x,y,.16,1.04,2.131,.096,'oak')
  ell('Espelho',1.22,2.36,.235,.215,.54,.092,'gold')
  ell('Macaneta',1.22,2.4,.391,.24,.236,.246,'gold')
  save('Door')
  reset()
  box('Chuva',0,3.34,0,3.33,4.11,.08,'glass')
  for i in range(5):box('Caixilho',i*.84-1.68,3.34,.106,.089 if i%2 else .147,4.23,.182,'oak')
  for i in range(4):box('Travessa',0,1.269+i*1.38,.112,3.55,.098,.162,'oak')
  box('Peitoril',0,1.194,.19,3.89,.163,.54,'wood')
  box('Vara',0,5.717,.319,4.8,.066,.066,'gold')
  for s in [-1,1]:
   for i in range(8):
    x=s*(1.16+i*.129)
    lathe('Cortina',[(R(.3,.49),.139,.142),(.912,.113,.158),(2,.077,.091,s*.213),(3.7,.113,.142,s*.144),(5.73,.135,.127)],'blue',x=x,z=.42+.074*cos(i*3),fold=.044)
  save('Window')
  reset()
  for r,z,c in [(.71,0,'oak'),(.64,.054,'gold'),(.581,.103,'linen')]:ell('Mostrador',0,0,z,r*2,r*2,.131,c)
  for i in range(12):
   a=i*pi/6;box('Hora',.49*sin(a),.49*cos(a),.18,.032,.099,.02,'coal',t=-a)
  for a,h in [(1.31,.323),(-.38,.451)]:box('Ponteiro',-h*sin(a)/2,h*cos(a)/2,.204,.031,h,.022,'coal',t=a)
  save('Clock')
  reset()
  box('Chassi',0,.194,0,.844,.124,.365,'rust')
  box('Cabine',-.214,.393,0,.271,.35,.307,'wool')
  box('Teto',-.214,.578,0,.346,.062,.371,'wood')
  ell('Caldeira',.127,.317,0,.49,.274,.282,'gold')
  for s in [-1,1]:
   for x in [-.26,0,.26]:ell('Roda',x,.117,.18*s,.221,.221,.056,'oak')
  save('Train')
  reset()
  for i in range(10):
   box('Lambril',-2.7+i*.6,.69,.07,.59,1.38,.136,'oak')
   box('Painel',-2.7+i*.6,.69,.141,.469,1.116,.042,'wood')
  for y in [.09,1.32,1.44,6.51]:box('Rodape',0,y,.18,6,.106,.198,'oak')
  box('Papel',0,3.55,-.101,6,7.1,.2,'wall',b=0)
  for i in range(8):box('Assoalho',0,-.081,-.26+i*.594,5.999,.16,.588,'wood' if i%3 else 'ash',b=.009)
  save('Panel')
  reset()
  lathe('Cupula',[(0,.43,.43),(.052,.44,.44),(.067,.389,.389),(.38,.186,.186),(.424,.201,.201)],'lamp',fold=.048)
  lathe('Haste',[(.41,.064,.064),(.519,.079,.079),(.575,.031,.031),(3.8,.018,.018)],'iron')
  ell('Bulbo',0,0,0,.179,.272,.179,'lamp')
  save('Shade')
  reset()
  for i in range(23):
   x=i*.55;y=-.265*(i+1)
   box('Degrau',x,y-.162,0,.56,.311,4.6,'ash')
   box('Nariz',x,y-.041,0,.616,.079,4.69,'wood')
   if i%2==0:
    for z in [-1.76,1.76]:
     lathe('Balaustre',[(0,.093,.093),(.16,.074,.074),(.59,.042,.042),(.76,.094,.094),(.84,.054,.054),(1.19,.068,.068)],'oak',x=x,y=y,z=z)
  for z in [-1.76,1.76]:box('Corrimao',6,-1.92,z,13.88,.134,.176,'wood',t=-.449)
  save('Stairs')
  reset()
  for s in [-1,1]:
   z=s*1.98
   for y,r,h in [(0,.24,.34),(.34,.18,.17),(.51,.136,4.41),(4.92,.224,.18),(5.1,.277,.22)]:
    box('Pilar',0,y+h/2,z,r*2,h,r*2,'oak')
  box('Viga',0,5.48,0,.64,.41,4.51,'wood')
  save('Arch')
  reset()
  for i in range(4):
   for s in [-1,1]:
    box('Pe',s*.93,1.36,(-1)**i*.49,.14,2.72,.14,'oak')
  for y in [.11,1.31,2.61]:
   box('Tampo',0,y,0,2.14,.152,1.12,'wood')
  for j in range(2):
   for i in range(11):
    h=R(.58,.99)
    box('Livro',-.81+.16*i,.21+j*1.21+h/2,0,.145,h,R(.48,.84),random.choice(['blue','oak','rust','wool','ash']),t=.053)
  save('Library')
  reset()
  lathe('Vaso',[(0,.144,.144),(.44,.28,.28),(.49,.31,.31),(.56,.31,.31)],'rust')
  ell('Terra',0,.536,0,.559,.107,.559,'ash')
  for i in range(16):
   a=R(-1.27,1.27)
   ell('Folha',-.36*sin(a),.55+.36*cos(a),R(-.193,.193),R(.08,.149),R(.74,1.18),.063,'wool',None,a)
  save('Fern')
  reset()
  for i in [-1,1]:
   box('Perna',i*1.38,1.62,0,.19,1.82,1.21,'oak')
  box('Tampo',0,2.55,0,3,.22,1.36,'wood')
  for i in range(2):
   box('Gaveta',0,1.075+i*.71,0,2.65,.71,1.18,'wood')
   for s in [-1,1]:ell('Puxador',s*.78,1.09+i*.71,.62,.15,.13,.19,'gold')
  save('Desk')
