"""Blender, Godot metre scale, vertex colours in the shared retail palette."""
from pathlib import Path
src=(Path(__file__).parent/'retail.py').read_text(encoding="utf8")
exec(src[:src.index('def gondola(')])
# Real open shelves, with space for pickable stock on the middle rows.
def rack():
 B('navy',0,.055,0,2.4,.11,1.04)
 B('paper',0,1.03,0,2.36,2.02,.054)
 for s in [-1,1]:
  B('steel',s*1.178,.974,0,.052,1.92,1.06)
  for y in [.12,.51,.9,1.29,1.68]:
   B('snow',0,y,s*.269,2.36,.041,.5,.009)
   B('mustard',0,y-.021,s*.53,2.36,.062,.025,.009)
   for i in range(-2,3):B('milk',i*.43,y-.019,s*.548,.165,.044,.013,.003)
 B('blue',0,2.012,0,2.42,.19,.139,.043)
 B('sun',0,2.015,0,2.43,.033,.15)
mesh('RackOpen',rack)
def face(x,y,z,f=1):
 for s in [-1,1]:
  S('ink',x+s*.065*f,y,z,.048*f,.074*f,.034*f,n=14)
  S('snow',x+s*.065*f-.007*f,y+.017*f,z+.016*f,.015*f,.022*f,.008*f)
  S('rose',x+s*.106*f,y-.041*f,z-.014*f,.045*f,.019*f,.038*f)
 S('berry',x,y-.035*f,z,.043*f,.024*f,.029*f)
def pudding():
 C('coffee',0,.096,0,.29,.17,.333,n=24)
 C('lilac',0,.12,0,.318,.13,.348,n=24)
 C('milk',0,.202,0,.36,.065,.335,n=24)
 S('cream',0,.247,0,.31,.155,.31,n=20)
 for i in range(7):
  a=i*2*pi/7; S('cream',.103*cos(a),.267,.103*sin(a),.118,.096,.118)
 S('tomato',0,.333,0,.116,.104,.116)
 S('lime',.045,.39,0,.104,.038,.057,t=-.6)
 face(0,.141,.174,.86)
mesh('Pudding',pudding)
def drink():
 C('sea',0,.165,0,.202,.298,.222,n=22)
 for y in [.025,.311]:C('chrome',0,y,0,.21,.03,.214,n=24)
 C('lime',0,.169,0,.224,.128,n=22)
 C('ink',0,.328,.04,.055,.009)
 B('gold',0,.334,-.019,.05,.01,.095)
 face(0,.186,.115,.59)
mesh('Fizz',drink)
def pouch():
 B('tomato',0,.152,0,.37,.295,.176,.059)
 B('red',0,.14,.075,.3,.242,.067,.028)
 for w,h in [(.169,.057),(.057,.166)]:B('milk',0,.15,.116,w,h,.027,.01)
 B('ink',0,.306,0,.192,.075,.057)
 B('silver' if False else 'steel',0,.29,0,.133,.05,.059)
mesh('Kit',pouch)
def cerealbox():
 B('violet',0,.172,0,.257,.337,.119,.012)
 B('hot',0,.276,0,.261,.079,.123)
 for j in range(2):B('milk',0,.267+j*.023,.064,.187-j*.065,.012,.008)
 S('sun',0,.138,.059,.21,.204,.031,n=20);face(0,.147,.079,.68)
mesh('Crunch',cerealbox)
def bagu():
 C('toast',0,0,0,.077,.45,.087)
 S('bread',0,.487,0,.233,1.18,.225,n=20)
 for i in range(5):S('cream',0,.225+i*.158,.098,.159,.044,.043,t=.39)
 face(0,.935,.083,.75)
 B('berry',0,.086,0,.251,.069,.252,.03)
mesh('Baton',bagu)
def hammer():
 C('navy',0,.258,0,.106,1.03,.095)
 for j in range(7):C('sky',0,-.17+j*.053,0,.115,.021)
 C('sun',0,.718,0,.184,.174)
 C('hot',0,.968,0,.403,.67,a=pi/2,n=24)
 for s in [-1,1]:
  for j in range(4):C('lilac' if j%2 else 'berry',0,.968,s*(.168+.05*j),.49,.045,a=pi/2,n=22)
  S('hot',0,.968,.373*s,.452,.452,.183,n=22)
  S('milk',s*.14,.981,0,.19,.195,.19)
  S('ink',s*.193,1,.057,.086,.099,.098)
mesh('Bonker',hammer)
def cap(c,b,kind):
 S(c,0,.2,0,.867,.465,.806,n=28)
 C(b,0,.135,0,.869,.119,.851,n=32)
 S(b,0,.093,.304,.681,.081,.532,n=30)
 S('gold',0,.238,.398,.157,.167,.055)
 for s in [-1,1]:S('gold',s*.419,.133,0,.047,.061,.061)
 if kind==1:
  for s in [-1,1]:
   S(c,s*.217,.526,0,.185,.58,.181,t=s*.2)
   S('pink',s*.223,.542,.052,.098,.46,.106,t=s*.2)
 if kind==2:
  for s in [-1,1]:S('milk',s*.184,.404,.17,.193,.196,.183);S('ink',s*.184,.427,.25,.085,.097,.046)
mesh('Patrol',cap,'navy','ink',0)
mesh('Bunny',cap,'lilac','violet',1)
mesh('Frog',cap,'jade','forest',2)
def curl(k):
 for j in range(11):
  a=2*pi*j/11
  S('walnut',.306*cos(a),.167+.033*sin(5*a),.26*sin(a),.273,.274,.261,n=14)
 if k:
  for s in [-1,1]:S('walnut',s*.362,.279,-.128,.301,.31,.304)
mesh('Buns',curl,1);mesh('Curls',curl,0)
def glasses():
 for s in [-1,1]:
  for j in range(16):
   a=j*pi/8
   S('ink',s*.135+.112*cos(a),-.021+.106*sin(a),.364,.051,.05,.042,n=7)
 B('ink',0,-.006,.364,.062,.024,.021)
mesh('Specs',glasses)
def pack():
 B('sea',0,.228,0,.471,.429,.227,.072)
 B('sun',0,.206,.114,.425,.232,.088,.044)
 face(0,.215,.163)
 for s in [-1,1]:B('navy',s*.144,.419,0,.09,.207,.123,.032)
mesh('Boost',pack)
def cloth(c):
 B(c,0,.112,0,.432,.207,.34,.06)
 for s in [-1,1]:B('milk',0,.112+s*.045,0,.439,.017,.336,.009)
 B('gold',0,.11,.173,.088,.072,.019)
mesh('Coat',cloth,'tomato');mesh('Pants',cloth,'navy')
mesh('CloudTop',cloth,'sky');mesh('Dash',cloth,'violet')
def bus():
 B('graphite',0,.574,0,2.48,.65,10.45,.21)
 B('jade',0,1.58,0,2.49,2.26,10.55,.29)
 B('paper',0,2.615,0,2.496,.43,10.53,.168)
 B('lgray',0,2.884,-.6,1.81,.222,5.75,.104)
 for s in [-1,1]:
  B('screen',0,1.938,5.192*s,2.236,1.49,.204,.103)
  B('steel',0,.39,s*5.214,2.2,.17,.144,.068)
  for k in [-1,1]:
   B('cream',k*.843,.762,s*5.241,.346,.129,.114,.041)
   C('black',1.215*s,.528,k*3.18,1.043,.28,a=0,t=pi/2,n=24)
   C('steel',1.365*s,.528,k*3.18,.563,.061,t=pi/2,n=24)
   C('graphite',1.408*s,.528,k*3.18,.321,.046,t=pi/2,n=20)
  for j in range(8):
   z=(j-3.5)*1.25
   B('screen',s*1.23,1.908,z,.067,1.231,1.203,.048)
   B('navy',s*1.27,1.943,z,.027,.989,1.129,.012)
   B('ice',s*1.285,2.187,z,.022,.061,1.067)
  for j in [-1.77,4.18]:
   B('black',s*1.275,1.455,j,.077,2.181,1.34,.039)
   for k in [-1,1]:B('navy',s*1.32,1.599,j+k*.312,.029,1.59,.563,.014)
  B('yellow',s*1.246,1.184,0,.023,.085,9.82)
mesh('Bus',bus)
def marketstand():
 B('walnut',0,.112,0,2.25,.211,.704,.058)
 for t in [-1,1]:B('oak',t*1.046,.821,0,.108,1.473,.598,.037)
 for y in [.26,.82,1.38]:
  B('cream',0,y,0,2.192,.076,.609,.026)
  B('gold',0,y-.029,.311,2.167,.058,.032)
  for j in [-1,0,1]:B('paper',j*.651,y-.028,.333,.214,.051,.013)
mesh('Stock',marketstand)
def jacket(mode):
 c=['navy','tomato','blue','sea'][mode]
 edging=['lime','cream','snow','mustard'][mode]
 S(c,0,.248,0,.763,.712,.642,n=28)
 S(c,0,.068,0,.68,.197,.57,n=26)
 B('ink',0,.22,.316,.025,.413,.023,.009)
 B('chrome',0,.33,.337,.036,.067,.017,.007)
 for side in [-1,1]:
  B(edging,side*.174,.294,.27,.078,.419,.072,.022,t=-.11*side)
  B(edging,side*.174,.294,-.27,.078,.419,.072,.022,t=-.11*side)
  B(c,side*.16,.135,.29,.198,.148,.077,.029)
  B('ink',side*.16,.157,.334,.14,.017,.012)
  B(edging,side*.131,.148,.344,.024,.044,.014)
  B(edging,0,.213,side*.325,.613,.052,.044,.019)
 if mode==0:
  S('gold',.144,.322,.325,.123,.14,.047)
  S('navy',.144,.328,.347,.068,.075,.018)
  B('navy',0,.304,-.325,.432,.161,.036,.017)
  for i in range(-2,3):B('cream',i*.066,.302,-.351,.036,.076,.019,.005)
 elif mode==2:
  for i in [-1,0,1]:S('snow',i*.054,.308,.342,.085,.092+(i==0)*.05,.057)
 elif mode==3:
  B('gold',.109,.34,.335,.16,.069,.023,.01)
for j,id in enumerate(['GuardVest','CoatOn','CloudOn','Apron']):mesh(id,jacket,j)
def backpack():
 B('violet',0,-.045,-.103,.496,.534,.28,.099)
 B('lilac',0,-.058,-.217,.39,.45,.135,.061)
 B('navy',0,-.064,-.288,.237,.219,.037,.018)
 for j in range(3):B('lime',(j-1)*.056,-.069,-.312,.029,.064+j*.032,.02)
 for side in [-1,1]:
  C('steel',side*.235,-.036,-.151,.146,.414,.14)
  C('gold',side*.235,-.241,-.151,.162,.09,.147)
  S('tomato',side*.235,.18,-.151,.146,.148,.146)
mesh('RocketBag',backpack)
bpy.ops.export_scene.gltf(filepath=str(A/'Night.glb'),export_format='GLB',export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
for j,ob in enumerate(bpy.context.scene.objects):ob.location=Vector((j%5*4,j//5*7,0))
bpy.ops.wm.save_as_mainfile(filepath=str(out/'tools'/'Night.blend'))
