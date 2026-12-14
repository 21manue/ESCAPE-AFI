"""Retail, food, furniture, toy, tech, outdoor and city kit for the AFI mall expansion.
Run: blender --background --factory-startup --python tools/retail.py
Every mesh shares the vertex colour 'Sorbet' material used by Market.glb and Workshop.glb.
Coordinates are written in Godot space (+Y up, +Z is the front of each object, origin on the floor)."""
import bpy,bmesh,math,random
from mathutils import Vector,Matrix,noise
from math import sin,cos,pi
from pathlib import Path
out=Path(__file__).resolve().parents[1]
A=out/'assets'
random.seed(21)
bpy.ops.wm.read_factory_settings(use_empty=True)
pal=dict(zip('milk cream oak toast bun orange red berry coral gold sun teal sea mint dark ink steel glass leaf lime pine meat skin blush violet blue'.split(),
'fffaf1 ffe9bf e9a66c b36339 f59c39 ff672a c93241 932441 ff6861 ffb51b ffe450 08b8ad 106378 7ff2cd 28334d 251c31 9eafbc 78d8ea 3cad60 a7db40 106453 79322a b96341 ff9076 8961bd 3878bc'.split()))
pal.update(dict(snow='f3f4f2',paper='fbf4e6',char='3b3e48',graphite='5a5e68',lgray='d3d6da',mgray='9aa1ab',wood='dba36b',lwood='ecc895',dwood='94603b',walnut='6f4630',
olive='7f8b4c',sage='a9c49f',forest='1e5a46',green='3d9a5c',grass='83c35c',purple='6c3fa3',lilac='c6a6ea',pink='ff9cc4',hot='ff5c9e',yellow='ffd23f',brown='7a4a2a',
beige='eadcc4',sand='e8cfa0',stone='bdb6aa',rock='8e8b8a',snowcap='f4f8fc',pine2='2e6a4d',leaf2='5cab49',leaf3='8bcb58',blossom='ffb3cf',brick='c96d4b',terra='d97a4f',
navy='2b3a67',sky='92d4ff',tomato='e84a3a',banana='ffe066',appleg='9ccc3c',carrot='ff8a1c',potato='c8955a',melon='3d963f',bread='dd9a4e',crust='b26a2d',
screen='1f2837',chrome='e1e6ea',coffee='5a3825',cheese='ffcf4a',tortilla='efcf8c',lettuce='92d24f',noodle='f5d98c',chili='d6332e',denim='4a6fa5',black='2b2b31',
mustard='e0a92e',melonl='8fd66a',rose='e8798c',plum='7a3b69',jade='2fa88a',ice='dff3ff',water='5cc9e6',asphalt='4b4f58',roof='c4553a',cream2='f6e7c8'))
def srgb(h):
 return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in [0,2,4])+(1,)
mat=bpy.data.materials.new('Sorbet')
mat.use_nodes=True
nt=mat.node_tree
shader=nt.nodes.get('Principled BSDF')
shader.inputs['Roughness'].default_value=.69
col=nt.nodes.new('ShaderNodeVertexColor')
col.layer_name='Palette'
nt.links.new(col.outputs[0],shader.inputs[0])
def vec(x,y,z):return Vector((x,-z,y))
bm=None;buckets=[];names=[]
def start():
 global bm,buckets
 bm=bmesh.new();buckets=[]
def part(k,c,x,y,z,w,h,d,r=0,a=0,b=0,t=0,n=12,smooth=True):
 tmp=bmesh.new()
 if k=='B':
  bmesh.ops.create_cube(tmp,size=1)
  bmesh.ops.scale(tmp,vec=(w,d,h),verts=list(tmp.verts))
  if r:bmesh.ops.bevel(tmp,geom=list(tmp.edges)+list(tmp.verts),offset=min(r,min(w,h,d)*.49),segments=1 if r<=.016 else (3 if r>.049 else 2),affect='EDGES',profile=.5)
 elif k=='S':
  bmesh.ops.create_uvsphere(tmp,u_segments=n,v_segments=max(4,n//2),radius=.5)
  bmesh.ops.scale(tmp,vec=(w,d,h),verts=list(tmp.verts))
 else:
  bmesh.ops.create_cone(tmp,cap_ends=True,cap_tris=False,segments=n,radius1=w/2,radius2=d/2,depth=h)
 rot=Matrix.Rotation(b,3,'Z')@Matrix.Rotation(t,3,'Y')@Matrix.Rotation(a,3,'X')
 vs={v:bm.verts.new(rot@v.co+vec(x,y,z)) for v in tmp.verts}
 for f in tmp.faces:
  face=bm.faces.new([vs[v] for v in f.verts])
  face.smooth=smooth and (k=='S' or (k=='C' and len(f.verts)==4) or (k=='B' and r>0 and max(abs(i) for i in f.normal)<.999))
 buckets.append((list(vs.values()),c))
 tmp.free()
def B(c,x,y,z,w,h,d,r=.02,**kw):part('B',c,x,y,z,w,h,d,r,**kw)
def S(c,x,y,z,w,h,d,**kw):part('S',c,x,y,z,w,h,d,**kw)
def C(c,x,y,z,w,h,d=None,**kw):part('C',c,x,y,z,w,h,d if d is not None else w,**kw)
def end(name):
 bm.verts.index_update();bm.normal_update()
 me=bpy.data.meshes.new(name)
 bm.to_mesh(me)
 ob=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(ob)
 me.materials.append(mat)
 colors=me.color_attributes.new(name='Palette',type='FLOAT_COLOR',domain='POINT')
 for vs,c in buckets:
  for v in vs:
   colors.data[v.index].color=c(v.co) if callable(c) else srgb(pal.get(c,c))
 uv=me.uv_layers.new()
 for f in me.polygons:
  axis=max(range(3),key=lambda j:abs(f.normal[j]))
  for k in f.loop_indices:
   p=me.vertices[me.loops[k].vertex_index].co
   uv.data[k].uv=[p[j] for j in range(3) if j!=axis]
 bm.free()
 names.append(name)
 return ob
def mesh(name,fn,*args):
 start();fn(*args);end(name)
R=random.random
def pick(s):return random.choice(s)

# ---------------------------------------------------------------- grocery products
BRIGHT=['red','sun','sea','violet','orange','lime','blue','coral','teal','berry','gold','green','navy','hot']
def cereal(x,y,z,f):
 c=pick(BRIGHT);B(c,x,y+.16,z-f*.12,.19,.32,.3,.008)
 B(pick(['paper','cream','sun','milk']),x,y+.18,z+f*.031,.13,.12,.006,0);B('ink' if c not in['navy','berry'] else 'milk',x,y+.285,z+f*.031,.15,.03,.006,0)
 S(pick(['bun','gold','berry']),x+.02,y+.1,z+f*.032,.07,.05,.012,n=6)
 return .205
def bottle(x,y,z,f,c=None,h=.3):
 c=c or pick(['sky','orange','lime','red','water','sun','mint'])
 C(c,x,y+h*.42,z,.085,h*.84,.06,n=6);C(pick(['milk','red','sea','dark']),x,y+h*.9,z,.04,.05,n=6)
 B(c,x,y+h*.36,z-f*.12,.08,h*.72,.16,0)
 B('paper',x,y+h*.36,z+f*.044,.07,.08,.006,0)
 return .1
def can(x,y,z,f):
 c=pick(BRIGHT+['steel'])
 for j in [0,1]:C(c,x,y+.055+j*.112,z,.075,.108,n=6)
 B(c,x,y+.11,z-f*.1,.07,.22,.14,0)
 B('paper',x,y+.07,z+f*.038,.05,.04,.004,0)
 return .085
def pasta(x,y,z,f):
 c=pick(['sea','blue','red','navy','green'])
 B('paper',x,y+.11,z-f*.08,.13,.22,.2,.016);B(c,x,y+.17,z+f*.022,.13,.07,.01,0);B('sun',x,y+.07,z+f*.022,.08,.06,.006,0)
 return .14
def crisps(x,y,z,f):
 c=pick(['red','sun','sea','lime','violet','orange','blue'])
 B(c,x,y+.14,z-f*.08,.19,.27,.18,.016,a=.05*f);B('milk' if c!='sun' else 'red',x,y+.16,z+f*.012,.1,.08,.004,0)
 return .2
def bag(x,y,z,f):
 c=pick(['paper','cream','milk'])
 B(c,x,y+.13,z-f*.09,.16,.26,.22,.016);B(pick(['red','sea','sun','blue','green','coffee']),x,y+.16,z+f*.021,.16,.08,.006,0)
 return .17
def coffee(x,y,z,f):
 c=pick(['dark','coffee','berry','ink','red'])
 B(c,x,y+.1,z-f*.08,.1,.2,.2,.012);B('gold',x,y+.13,z+f*.021,.07,.05,.004,0)
 return .11
def choco(x,y,z,f):
 for j in range(5):B(pick(['violet','red','sea','coffee','blue','gold']),x,y+.018+j*.032,z-f*.07,.17,.03,.2,.005)
 return .18
def bisc(x,y,z,f):
 c=pick(['blue','red','sun','coral','mint'])
 B(c,x,y+.06,z-f*.08,.2,.12,.2,.016);B('bread',x,y+.06,z+f*.022,.12,.06,.006,0)
 return .21
def detergent(x,y,z,f):
 c=pick(['sky','orange','lime','hot','violet','sea'])
 B(c,x,y+.15,z-f*.05,.13,.3,.12,.016);C('milk',x-.02,y+.33,z-f*.05,.045,.05,n=8);B('milk',x,y+.15,z+f*.012,.08,.11,.006,0)
 B(c,x+.04,y+.27,z-f*.05,.03,.09,.08,.012)
 return .15
def tissue(x,y,z,f):
 B('milk',x,y+.13,z-f*.08,.3,.26,.2,.016);B(pick(['sky','pink','lime']),x,y+.15,z+f*.022,.18,.08,.004,0)
 return .31
def sponge(x,y,z,f):
 for j in range(3):B(pick(['sun','lime','coral']),x,y+.025+j*.05,z-f*.05,.11,.045,.14,.01)
 return .12
def milk(x,y,z,f):
 c=pick(['sky','blue','red','green'])
 for k in [0,1]:
  zz=z-f*k*.1
  B('milk',x,y+.1,zz,.085,.2,.085,.006);B('milk',x,y+.215,zz,.085,.04,.04,.005,a=pi/4)
 B(c,x,y+.09,z+f*.044,.086,.07,.004,0)
 return .095
def yogurt(x,y,z,f):
 for k in [0,1]:
  for j in [-1,1]:
   C('milk',x+j*.04,y+.04,z-f*k*.08,.07,.08,.06,n=8);C(pick(['pink','sun','blue','lime','violet']),x+j*.04,y+.083,z-f*k*.08,.075,.008,n=8)
 return .17
def cheese(x,y,z,f):
 B('cheese',x,y+.045,z-f*.06,.16,.09,.14,.016);B('red',x,y+.045,z+f*.011,.08,.04,.004,0)
 return .17
def frozen(x,y,z,f):
 c=pick(['sky','blue','red','navy','lime','violet'])
 B(c,x,y+.025,z,.22,.05,.3,.008);B('milk',x,y+.051,z,.13,.004,.14,0)
 return .23
FILL={'Cereal':[cereal,cereal,bisc,cereal],'Drinks':[bottle,bottle,bottle,can],'Pantry':[can,pasta,bag,coffee,can,pasta],
'Snacks':[crisps,choco,crisps,bisc],'House':[detergent,tissue,sponge,detergent],'Dairy':[milk,yogurt,cheese,milk,bottle]}
def fill(kind,x0,x1,y,z,f):
 x=x0
 while True:
  fn=pick(FILL[kind])
  test=fn.__name__
  w={'cereal':.205,'bottle':.1,'can':.085,'pasta':.14,'crisps':.2,'bag':.17,'coffee':.11,'choco':.18,'bisc':.21,'detergent':.15,'tissue':.31,'sponge':.12,'milk':.095,'yogurt':.17,'cheese':.17}[test]
  if x+w>x1:break
  fn(x+w*.5,y,z,f);x+=w+.012
def gondola(kind):
 B('lgray',0,.06,0,2.4,.12,1.06,.02);B('snow',0,1.0,0,2.34,1.9,.06,.01)
 for s in [-1,1]:B('mgray',s*1.19,.99,0,.05,1.98,1.06,.01)
 B('navy',0,2.04,0,2.42,.2,.14,.04);B('tomato',0,2.04,0,2.44,.05,.16,.01)
 for f in [-1,1]:
  for i,y in enumerate([.12,.5,.88,1.26,1.64]):
   B('snow',0,y,f*.27,2.32,.03,.46,.006)
   B(pick(['sun','sun','tomato','milk']),0,y-.035,f*.505,2.32,.05,.014,0)
   fill(kind,-1.14,1.14,y+.016,f*.42,f)
def fridge():
 B('snow',0,1.1,0,2.5,2.2,.86,.03);B('ice',0,1.08,.07,2.36,1.84,.7,.01)
 B('forest',0,2.12,.43,2.5,.18,.06,.02);B('sky',0,1.99,.44,2.36,.04,.03,0)
 for i in range(5):B('chrome',-1.2+i*.6,1.08,.43,.05,1.9,.05,.01)
 B('chrome',0,.13,.43,2.5,.1,.05,.01)
 for y in [.24,.62,1.0,1.38]:
  B('lgray',0,y,.07,2.34,.025,.66,0)
  fill('Dairy',-1.15,1.15,y+.012,.36,1)
def freezer():
 B('snow',0,.42,0,2.4,.84,1.0,.06);B('sea',0,.1,0,2.42,.16,1.02,.03);B('chrome',0,.86,0,2.44,.05,1.04,.02)
 B('ice',0,.8,0,2.2,.02,.82,0)
 for i in range(8):
  for j in range(3):
   c=pick(['sky','blue','red','navy','lime','violet','milk'])
   B(c,-.95+i*.27,.835+R()*.03,-.27+j*.27,.22,.05,.22,.008,b=R()*.3)
# produce
def fruit(kind,x,y,z):
 if kind=='apple':S(pick(['red','tomato','appleg']),x,y,z,.085,.08,.085,n=6);B('brown',x,y+.045,z,.008,.02,.008,0)
 elif kind=='orange':S('orange',x,y,z,.09,.088,.09,n=6)
 elif kind=='pear':S('appleg',x,y,z,.08,.075,.08,n=6);S('appleg',x,y+.05,z,.05,.06,.05,n=6)
 elif kind=='banana':
  for i in range(4):S('banana',x-.03+i*.02,y+.01,z,.04,.04,.2,a=.3,b=-.3+i*.2,n=6)
 elif kind=='tomato':S('tomato',x,y,z,.085,.07,.085,n=6);B('leaf',x,y+.035,z,.03,.01,.03,0)
 elif kind=='pepper':S(pick(['red','sun','leaf','orange']),x,y,z,.085,.1,.085,n=6);B('leaf',x,y+.055,z,.015,.03,.015,0)
 elif kind=='cucumber':S('melon',x,y,z,.06,.06,.26,b=R()*.6,n=6)
 elif kind=='potato':S('potato',x,y,z,.1,.07,.08,b=R()*3,n=6)
 elif kind=='carrot':C('carrot',x,y,z,.05,.22,.012,t=pi/2,b=R()*.4,n=6);S('leaf',x-.12,y,z,.05,.04,.04,n=6)
 elif kind=='lettuce':S('lettuce',x,y,z,.16,.13,.16,n=6);S('leaf3',x,y+.03,z,.12,.1,.12,n=6)
 elif kind=='melon':S('melon',x,y,z,.3,.26,.32,n=10);S('melonl',x,y+.005,z,.31,.2,.25,n=10)
def crate(kind,x,y,z,a=-.25,w=.62,d=.46):
 B('wood',x,y+.09,z,w,.18,d,.02,a=a)
 B('dwood',x,y+.13,z,w+.01,.03,d+.01,0,a=a)
 n=6 if kind!='melon' else 2;m=4 if kind!='melon' else 1
 if kind in['lettuce']:n,m=3,2
 for i in range(n):
  for j in range(m):
   u=-w*.4+(i+.5)*(w*.8)/n;v=-d*.38+(j+.5)*(d*.76)/m
   fruit(kind,x+u+(R()-.5)*.02,y+.2+v*-sin(a)*1+.02,z+v*cos(a))
def produce(kinds):
 B('wood',0,.32,0,2.5,.64,1.3,.04);B('dwood',0,.04,0,2.4,.08,1.2,.02)
 B('lwood',0,.62,0,2.52,.04,1.32,.02)
 for i,k in enumerate(kinds[:4]):crate(k,-.94+(i%4)*.62,.64,.32,.28)
 for i,k in enumerate(kinds[4:8]):crate(k,-.94+(i%4)*.62,.64,-.32,-.28)
 B('lwood',0,1.25,0,.06,1.3,.06,.01)
 B('paper',0,1.75,0,1.1,.36,.05,.03);B('leaf',0,1.75,.03,.9,.12,.01,0);B('leaf',0,1.75,-.03,.9,.12,.01,0)
def melonbin():
 B('wood',0,.3,0,1.2,.6,1.0,.03);B('dwood',0,.6,0,1.22,.05,1.02,.01)
 for i in range(3):
  for j in range(2):fruit('melon',-.35+i*.35,.72,-.22+j*.44)
 fruit('melon',-.17,.95,0);fruit('melon',.18,.95,0)
 B('paper',.55,1.1,.5,.4,.3,.03,.02,b=.3);B('tomato',.55,1.1,.52,.3,.1,.01,0,b=.3)
# bakery
def loaf(x,y,z,yaw=0):
 S('bread',x,y+.06,z,.13,.11,.26,b=yaw,n=8)
 for i in range(3):B('crust',x+sin(yaw)*(-.06+i*.06),y+.115,z+cos(yaw)*(-.06+i*.06),.08,.008,.015,0,b=yaw+.5)
def croissant(x,y,z,yaw=0):
 for i in range(3):S('bun',x+cos(yaw)*(i-1)*.05,y+.03+(.01 if i==1 else 0),z+sin(yaw)*(i-1)*.05-(0 if i==1 else .02),.07+(.02 if i==1 else 0),.06,.07,n=6)
def baguette(x,y,z,a=0,b=0):S('bread',x,y,z,.065,.065,.6,a=a,b=b,n=6)
def bakerycase():
 B('lwood',0,.45,0,2.4,.9,.9,.04);B('snow',0,.92,0,2.44,.06,.94,.02);B('dwood',0,.06,0,2.3,.12,.82,.02)
 for i in range(10):B('dwood',-1.08+i*.24,.48,.455,.08,.7,.02,0)
 for y in [.98,1.33]:
  B('chrome',0,y,-.05,2.3,.02,.6,0)
  for i in range(7):
   x=-1+i*.33
   if (i+int(y*10))%3==0:loaf(x,y,-.05,pi/2)
   elif (i+int(y*10))%3==1:
    for k in range(3):croissant(x-.07+k*.07,y,-.15+k*.1,R())
   else:
    for k in range(4):C(pick(['berry','sun','coffee','pink']),x-.06+(k%2)*.12,y+.03,-.12+(k//2)*.16,.09,.05,n=8);
 B('chrome',0,1.7,-.25,2.44,.04,.3,.01)
 for s in [-1,1]:B('chrome',s*1.2,1.32,-.1,.03,.72,.6,0)
def breadrack():
 B('dwood',0,1.1,-.2,2.4,2.2,.06,.02)
 for s in [-1,1]:B('wood',s*1.18,1.1,0,.06,2.2,.5,.02)
 for i,y in enumerate([.35,.85,1.35,1.85]):
  B('wood',0,y,.02,2.3,.04,.46,.01)
  for j in range(4):
   x=-.86+j*.57
   B('sand',x,y+.08,.04,.5,.14,.36,.04)
   if (i+j)%2:
    for k in range(5):baguette(x-.12+k*.06,y+.22,.04,a=1.2)
   else:
    loaf(x-.1,y+.1,.04,pi/2);loaf(x+.12,y+.1,.04,pi/2)
def checkout():
 B('snow',0,.45,0,3.2,.9,.8,.04);B('navy',0,.2,.41,3.2,.24,.02,0);B('tomato',0,.36,.41,3.2,.04,.02,0)
 B('char',-.4,.92,0,2.2,.06,.55,.02)
 for s in [-1,1]:B('steel',-.4+s*1.1,.94,0,.08,.08,.56,.03,a=0)
 B('mgray',.95,.95,0,.7,.08,.7,.02)
 B('lgray',1.3,.6,-.55,.6,1.2,.4,.03)
 B('dark',.95,1.0,-.25,.12,.08,.1,0);B('dark',.95,1.25,-.25,.04,.5,.04,0);B('screen',.95,1.5,-.2,.38,.26,.04,.02,a=-.3)
 B('sky',.95,1.5,-.18,.33,.21,.01,0,a=-.3)
 for i in range(3):
  for j in range(4):B(pick(['red','sun','violet','sea','coral']),-1.55,.5+i*.28,-.35+j*.12,.08,.2,.1,.01)
 B('lgray',-1.55,.45,-.2,.12,.9,.6,.01)
 for i in range(5):B(pick(BRIGHT),-.9+i*.38,1.0,0,.24,.1+R()*.1,.18,.02)
def shopbasket():
 B('red',0,.14,0,.5,.26,.34,.03)
 B('berry',0,.27,0,.52,.03,.36,.01)
 for i in range(5):B('berry',-.2+i*.1,.14,.172,.04,.18,.006,0)
 for s in [-1,1]:B('dark',s*.12,.38,0,.02,.22,.02,0)
 B('dark',0,.49,0,.26,.025,.025,.01)

# ---------------------------------------------------------------- restaurants and cafe
def booth(c,c2):
 B('dark',0,.12,0,1.6,.24,.62,.04)
 B(c,0,.38,.03,1.6,.18,.6,.07);B(c,0,.88,-.27,1.6,.9,.18,.08)
 B(c2,0,1.36,-.27,1.64,.08,.22,.03)
 for i in range(4):B(c2,-.6+i*.4,.88,-.17,.02,.7,.02,0)
def table_sq(top='lwood',leg='dark'):
 C(leg,0,.03,0,.5,.06,n=16);C(leg,0,.4,0,.07,.74,n=8);B(top,0,.77,0,.8,.05,.8,.02)
def table_round(top='walnut',leg='black'):
 C(leg,0,.03,0,.44,.06,n=16);C(leg,0,.38,0,.06,.72,n=8);C(top,0,.75,0,.7,.04,n=20)
def stool(c='dark',seat='wood'):
 C(c,0,.02,0,.38,.04,n=12);C(c,0,.36,0,.05,.66,n=8);C(c,0,.28,0,.3,.02,n=12);C(seat,0,.72,0,.36,.06,n=16)
def chair(seat,frame):
 for s in [-1,1]:
  for z in [-.18,.18]:B(frame,s*.19,.22,z,.035,.44,.035,0)
 B(seat,0,.47,0,.44,.06,.44,.02);B(seat,0,.78,-.2,.44,.5,.05,.02,a=-.08)
 B(frame,0,.62,-.21,.4,.03,.03,0)
def kiosk():
 B('snow',0,.9,0,.6,1.8,.3,.06);B('dark',0,1.25,.16,.5,.85,.02,.01);B('sky',0,1.25,.172,.44,.76,.005,0)
 B('sun',0,1.25,.176,.4,.12,.004,0);B('red',0,1.03,.176,.18,.1,.004,0)
 B('dark',0,.1,0,.5,.2,.4,.04);B('dark',.16,.75,.16,.12,.06,.06,.01)
def friesbox(x,y,z):
 B('red',x,y+.07,z,.1,.14,.06,.01)
 for i in range(5):B(pick(['sun','gold']),x-.03+i*.015,y+.16,z,.014,.08,.014,0)
def kitchen_burger():
 B('chrome',0,.45,0,4.0,.9,.8,.02);B('steel',0,.92,0,4.02,.05,.82,.01)
 B('char',-1.3,1.0,0,1.0,.06,.6,.01)
 for i in range(6):C('meat',-1.6+(i%3)*.3,1.05,-.15+(i//3)*.3,.18,.035,n=10)
 for s in [-1,1]:B('steel',.2+s*.28,.98,0,.45,.1,.6,.01)
 for s in [-1,1]:
  B('sun',.2+s*.28,1.05,0,.4,.05,.5,0)
  for i in range(4):B('gold',.1+s*.28+i*.06,1.12,-.1,.02,.1,.02,0)
 for i in range(3):C('bun',1.0+i*.25,1.0,0,.18,.06,n=10);S('bun',1.0+i*.25,1.04,0,.18,.08,.18,n=8)
 B('dark',1.6,1.2,0,.6,.5,.55,.03);B('sky',1.6,1.25,.28,.5,.3,.01,0);B('red',1.6,1.45,.28,.5,.06,.01,0)
 for i in range(4):C('milk',1.42+i*.12,.98,.3,.06,.08,.05,n=8)
 B('chrome',0,2.25,-.1,4.0,.3,.7,.04);B('sun',0,2.1,.25,4.0,.04,.02,0)
 B('chrome',0,1.55,-.36,4.0,.04,.3,0)
 for i in range(6):friesbox(-1.7+i*.25,1.57,-.36)
def kitchen_wok():
 B('steel',0,.45,0,4.0,.9,.8,.02);B('char',0,.92,0,4.02,.05,.82,.01)
 for i in range(3):
  x=-1.3+i*1.0
  C('dark',x,.97,0,.42,.06,n=16);C('black',x,1.02,0,.55,.12,.3,n=16);S('noodle',x,1.06,0,.3,.06,.3,n=8)
  B('walnut',x+.35,1.05,0,.3,.03,.04,.01,b=.4)
  for k in range(3):S(pick(['red','leaf','carrot']),x-.05+k*.05,1.09,.02*k,.04,.02,.04,n=6)
 for i in range(5):
  C('red',1.55,.98+i*.05,-.2,.22,.05,.18,n=12)
 B('steel',0,2.35,-.05,4.0,.5,.75,.05);B('tomato',0,2.12,.33,4.0,.05,.02,0)
 for i in range(8):
  x=-1.75+i*.5
  C('milk',x,1.6,-.33,.14,.16,.11,n=8);B('red',x,1.6,-.26,.08,.06,.004,0)
 B('dwood',0,1.5,-.35,4.0,.04,.25,.01)
def kitchen_taco():
 B('snow',0,.45,0,4.0,.9,.8,.02);B('char',0,.92,0,4.02,.05,.82,.01)
 cs=['lettuce','tomato','cheese','meat','chili','sun','purple','leaf','brown','milk']
 for i in range(10):
  x=-1.6+(i%5)*.3;z=-.1+(i//5)*.22
  B('chrome',x,.95,z,.26,.06,.2,0);B(cs[i],x,.985,z,.22,.02,.16,0)
 B('chrome',-1.0,1.35,.05,1.6,.03,.6,0)
 for s in [-1,1]:B('chrome',-1.0+s*.8,1.15,.05,.03,.4,.03,0)
 for i in range(4):C('tortilla',.6,.98+i*.015,-.1,.3,.013,n=14)
 B('steel',1.4,1.15,0,.8,.4,.6,.03);B('purple',1.4,1.15,.31,.7,.25,.01,0)
 B('char',0,2.3,-.05,4.0,.4,.7,.05);B('purple',0,2.1,.31,4.0,.06,.02,0)
def coffeebar():
 B('forest',0,.48,0,3.6,.96,.8,.03);B('walnut',0,.99,0,3.64,.06,.84,.02)
 for i in range(12):B('dwood',-1.65+i*.3,.5,.41,.14,.8,.02,0)
 for s in [-1,1]:
  x=.2+s*.55
  B('chrome',x,1.25,-.1,.55,.45,.45,.04);B('black',x,1.3,.13,.45,.16,.02,0);B('forest',x,1.45,.13,.45,.05,.02,0)
  for k in [-1,1]:C('black',x+k*.12,1.08,.12,.05,.06,n=8);C('milk',x+k*.12,1.04,.15,.07,.06,n=8)
 C('black',1.3,1.15,-.15,.18,.3,n=10);C('coffee',1.3,1.33,-.15,.2,.12,.12,n=10)
 B('chrome',-1.25,1.25,0,1.0,.48,.6,.03);B('ice',-1.25,1.27,.25,.92,.38,.04,0)
 for i in range(4):
  for j in [0,1]:C(pick(['pink','coffee','cream','berry']),-1.6+i*.24,1.08+j*.2,0,.16,.08,n=10)
 for i in range(6):C('milk',.95+i*.07,1.03,.3,.06,.1,.05,n=8)
 B('walnut',0,2.0,-.37,3.6,.04,.22,.01)
 for i in range(10):C(pick(['milk','forest','cream','coffee']),-1.6+i*.35,2.07,-.37,.1,.12,.08,n=8)
def saladbar():
 B('sage',0,.45,0,3.4,.9,.85,.04);B('lwood',0,.92,0,3.44,.05,.88,.02)
 cs=['lettuce','tomato','carrot','cheese','leaf','sun','chili','appleg','purple','milk','orange','leaf3']
 for i in range(12):
  x=-1.4+(i%6)*.56;z=-.15+(i//6)*.3
  C('snow',x,.97,z,.42,.08,.36,n=14);S(cs[i],x,1.0,z,.36,.08,.36,n=8)
 B('chrome',0,1.35,.05,3.4,.03,.7,0)
 for s in [-1,1]:B('chrome',s*1.68,1.15,.05,.03,.4,.03,0)
 B('leaf',0,2.2,-.3,3.4,.5,.3,.12)
 for i in range(9):S(pick(['leaf','leaf2','leaf3']),-1.6+i*.4,2.5,-.3,.4,.25,.35,n=8)
def menuboard(c):
 B('dark',0,0,0,3.0,1.0,.08,.03)
 for i in range(3):
  x=-1+i
  B('paper',x,0,.045,.92,.9,.01,0);B(c,x,.33,.05,.92,.2,.01,0)
  for j in range(3):B(pick(['sun','red','leaf','orange','bread']),x-.25,.05-j*.2,.05,.25,.13,.01,.02);B('dark',x+.18,.05-j*.2,.05,.4,.04,.01,0)
def softdrinks():
 B('chrome',0,.65,0,.9,1.3,.6,.03);B('red',0,1.05,.31,.86,.5,.01,0)
 for i in range(4):B('steel',-.3+i*.2,.8,.32,.06,.12,.08,0)
 B('char',0,.45,.3,.86,.04,.22,0)
 for i in range(5):C('milk',-.3+i*.15,.5,.28,.07,.1,.05,n=8)
def taco():
 for i in range(3):C('tortilla',0,.04,-.04+i*.04,.12,.03,t=pi/2,n=10,smooth=True);S('lettuce',0,.07,-.04+i*.04,.11,.03,.025,n=6)
def burrito():S('tortilla',0,.05,0,.1,.1,.24,n=10);C('milk',0,.05,.06,.105,.1,t=0,a=pi/2,n=10);S('purple',0,.05,-.02,.106,.04,.12,n=8)
def noodlebox():C('milk',0,.08,0,.14,.16,.11,n=8);B('red',0,.1,.06,.08,.06,.004,0);S('noodle',0,.165,0,.12,.03,.1,n=6);B('walnut',.02,.22,0,.008,.18,.008,0,b=.2);B('walnut',.035,.22,0,.008,.18,.008,0,b=.3)
def bowl():C('snow',0,.04,0,.24,.08,.18,n=14);S('lettuce',0,.08,0,.2,.06,.2,n=8);S('tomato',.04,.1,.02,.05,.04,.05,n=6);S('cheese',-.04,.1,-.02,.05,.03,.05,n=6)
def cup(c='milk',b='forest'):C(c,0,.08,0,.09,.16,.07,n=10);C(b,0,.08,0,.092,.06,n=10);C('cream',0,.165,0,.095,.015,n=10)
def cake():C('snow',0,.01,0,.32,.02,n=16);C('pink',0,.07,0,.26,.1,n=16);C('milk',0,.13,0,.26,.02,n=16);S('red',0,.15,0,.05,.04,.05,n=6)
def armchair(c,c2):
 B(c2,0,.08,0,.86,.16,.82,.04)
 B(c,0,.32,.05,.82,.24,.74,.09);B(c,0,.7,-.3,.82,.7,.2,.09,a=.1)
 for s in [-1,1]:B(c,s*.38,.5,.02,.16,.42,.8,.07)
 for s in [-1,1]:
  for z in [-.33,.33]:C('dwood',s*.36,.03,z,.05,.07,n=6)
def sofa(c,c2,wid=2.0):
 B(c2,0,.1,0,wid,.2,.88,.04)
 B(c,0,.36,.06,wid-.3,.24,.76,.1);B(c,0,.74,-.32,wid-.1,.62,.24,.1,a=.12)
 for s in [-1,1]:B(c,s*(wid*.5-.1),.48,.02,.2,.5,.86,.08)
 for i in range(int(wid//.8)):B(c,-wid*.5+.55+i*.75,.62,-.12,.6,.38,.14,.07,a=.2)
def cafeshelf():
 B('walnut',0,1.1,0,2.0,2.2,.06,.02)
 for s in [-1,1]:B('black',s*.98,1.1,.15,.03,2.2,.3,0)
 for y in [.5,1.0,1.5,2.0]:
  B('walnut',0,y,.15,1.96,.04,.3,.01)
  for i in range(5):
   x=-.75+i*.37
   k=(i+int(y*2))%3
   if k==0:C(pick(['milk','forest','cream']),x,y+.09,.15,.12,.16,.09,n=8)
   elif k==1:B(pick(['coffee','dark','forest','gold']),x,y+.11,.15,.14,.2,.1,.012)
   else:C('terra',x,y+.07,.15,.14,.12,n=8);S(pick(['leaf','leaf2']),x,y+.2,.15,.2,.18,.18,n=6)

# ---------------------------------------------------------------- clothing and shoes
def shirt(c,x,y,z,yaw=0,long=False):
 B('chrome',x,y+.02,z,.36,.015,.015,0,b=yaw)
 B(c,x,y-.32,z,.34,.6 if not long else .9,.05,.03,b=yaw)
 for s in [-1,1]:B(c,x+cos(yaw)*s*.19,y-.2,z-sin(yaw)*s*.19,.08,.36 if not long else .5,.05,.02,b=yaw,t=-s*.15)
def rack(frame,colors,longc=False):
 for s in [-1,1]:
  B(frame,s*.8,.75,0,.035,1.5,.035,0)
  B(frame,s*.8,.03,0,.07,.06,.5,.02)
 B(frame,0,1.5,0,1.64,.035,.035,0)
 for i in range(9):
  c=colors[i%len(colors)]
  shirt(c,-.68+i*.17,1.48,0,pi/2,longc and i%3==0)
def foldtable(top,legs,colors):
 B(top,0,.75,0,1.6,.06,.9,.02)
 for s in [-1,1]:B(legs,s*.72,.37,0,.06,.74,.8,.01)
 for i in range(3):
  for j in range(2):
   for k in range(5):B(colors[(i+j+k)%len(colors)],-.5+i*.5,.8+k*.04,-.2+j*.4,.36,.04,.3,.015)
def mannequin(c1=None,c2=None,c3=None):
 C('dark',0,.02,0,.36,.04,n=16);C('chrome',0,.5,0,.03,.95,n=6)
 S('snow',0,1.75,0,.2,.25,.21,n=10);C('snow',0,1.58,0,.08,.12,n=8)
 B(c1 or 'snow',0,1.25,0,.42,.55,.22,.09)
 for s in [-1,1]:B(c1 or 'snow',s*.25,1.2,0,.1,.55,.1,.05,t=s*.08)
 B(c2 or 'snow',0,.92,0,.4,.2,.22,.06)
 for s in [-1,1]:B(c2 or 'snow',s*.1,.55,0,.15,.6,.16,.05)
 if c3:B(c3,0,1.18,.0,.46,.72,.26,.1)
def mirror(frame='black'):
 B(frame,0,1.0,0,.7,1.9,.06,.03);B('ice',0,1.0,.035,.6,1.8,.01,0);B(frame,0,.03,-.15,.5,.06,.4,.02)
def fittingroom(c):
 B('snow',0,1.15,-.6,2.6,2.3,.08,.02)
 for i in range(3):B('snow',-1.25+i*1.25,1.15,0,.08,2.3,1.3,.02)
 B('snow',0,2.32,0,2.66,.06,1.36,.02)
 for s in [-1,1]:
  for i in range(7):B(c,s*.62-.36+i*.12,1.12,.64,.1,2.0,.04,.02,b=.3*(-1)**i)
  B('chrome',s*.62,2.18,.64,1.2,.03,.03,0)
def shoe(c,x,y,z,yaw=0,sole='milk'):
 B(sole,x,y+.02,z,.1,.04,.27,.02,b=yaw);S(c,x,y+.07,z-cos(yaw)*.03,.1,.1,.22,b=yaw,n=8);S(c,x,y+.1,z-cos(yaw)*.08,.09,.1,.1,b=yaw,n=8)
def shoewall(colors,sole):
 B('snow',0,1.2,-.15,2.4,2.4,.06,.02)
 for s in [-1,1]:B('lgray',s*1.18,1.2,0,.04,2.4,.36,0)
 for j,y in enumerate([.4,.75,1.1,1.45,1.8]):
  B('chrome',0,y,.02,2.3,.02,.3,0)
  for i in range(6):shoe(colors[(i+j)%len(colors)],-.95+i*.38,y+.01,.04,0,sole)
def shoetable(colors):
 B('lwood',0,.4,0,1.6,.8,.8,.04)
 for i in range(4):shoe(colors[i%len(colors)],-.6+i*.4,.8,.1,0.3*(-1)**i)
 for i in range(3):B(pick(['orange','char','sky','tomato']),-.5+i*.5,.86,-.25,.34,.12,.22,.01)
def cashdesk(top,body,acc):
 B(body,0,.5,0,2.0,1.0,.7,.06);B(top,0,1.02,0,2.06,.05,.74,.02);B(acc,0,.5,.36,2.0,.12,.01,0)
 B('dark',.5,1.08,0,.3,.05,.25,0);B('dark',.5,1.25,-.05,.04,.3,.04,0);B('screen',.5,1.4,0,.32,.22,.03,.01,a=-.2)
 for i in range(3):B('paper',-.55,1.06+i*.04,0,.3,.035,.38,.01)
def shopbag(c='paper',band='red'):
 B(c,0,.2,0,.34,.4,.16,.015);B(band,0,.22,0,.345,.12,.165,0)
 for s in [-1,1]:C('dark',s*.07,.44,0,.012,.12,t=pi/2*0,n=6)
 B('dark',0,.5,0,.16,.012,.012,0)
def hoodie(c):B(c,0,.06,0,.5,.12,.4,.05);B(c,0,.14,-.15,.24,.06,.12,.03);B('milk',0,.13,.12,.06,.02,.02,0)
def cap(c):S(c,0,.07,0,.24,.16,.26,n=10);B(c,0,.03,.16,.2,.02,.14,.01)
def jeans():B('denim',0,.04,0,.36,.08,.44,.02);B('navy',0,.085,.12,.3,.01,.12,0)

# ---------------------------------------------------------------- technology
def phone(x,y,z,c='black',flat=True,scr='sky',yaw=0):
 if flat:B(c,x,y+.006,z,.075,.012,.15,.01,b=yaw);B(scr,x,y+.013,z,.064,.002,.13,0,b=yaw)
 else:B('chrome',x,y+.02,z-.02,.04,.04,.04,0);B(c,x,y+.1,z,.075,.15,.012,.01,a=-.25);B(scr,x,y+.1,z+.008,.064,.13,.002,0,a=-.25)
def laptop(x,y,z,c='chrome',scr='screen',yaw=0):
 k=cos(yaw)
 B(c,x,y+.01,z,.34,.02,.24,.01,b=yaw);B('mgray',x,y+.022,z+.02*k,.28,.004,.1,0,b=yaw)
 B(c,x,y+.12,z-.12*k,.34,.22,.012,.01,a=-.2,b=yaw);B(scr,x,y+.12,z-.113*k,.3,.18,.003,0,a=-.2,b=yaw)
def tablet(x,y,z,scr='sky'):B('char',x,y+.12,z,.24,.17,.012,.012,a=-.3);B(scr,x,y+.12,z+.007,.21,.14,.002,0,a=-.3);B('chrome',x,y+.03,z-.03,.06,.06,.06,0)
def techtable():
 B('lwood',0,.84,0,3.2,.07,1.1,.03)
 for s in [-1,1]:B('lwood',s*1.4,.42,0,.08,.84,.9,.02)
 B('lwood',0,.42,0,2.8,.06,.06,0)
 scr=['sky','violet','coral','teal','sun','pink']
 for i in range(5):phone(-1.3+i*.18,.875,.4,pick(['black','chrome','pink','lilac','char']),False,scr[i%6])
 for i in range(3):tablet(-.2+i*.3,.875,.35,scr[(i+2)%6])
 for i in range(2):laptop(.85+i*.45,.875,.25,'chrome',scr[i+3])
 for i in range(5):phone(-1.3+i*.18,.875,-.4,'char',False,scr[(i+3)%6])
 for i in range(2):laptop(-.15+i*.6,.875,-.2,'mgray',scr[i],pi)
def techwall():
 B('snow',0,1.4,-.1,3.0,2.8,.08,.02)
 for j,y in enumerate([.6,1.0,1.4,1.8,2.2]):
  for i in range(8):
   x=-1.3+i*.37
   B('chrome',x,y+.12,-.04,.01,.01,.08,0)
   k=(i+j)%4
   if k==0:B(pick(['pink','sky','lilac','mint','sun','char']),x,y,-.01,.12,.2,.03,.01)
   elif k==1:B('snow',x,y,-.01,.14,.14,.05,.02);C('milk',x,y,.02,.06,.02,a=pi/2,n=8)
   elif k==2:C(pick(['char','milk','coral']),x,y+.05,-.01,.16,.03,a=pi/2,n=10);B('char',x,y-.06,-.01,.02,.1,.02,0)
   else:B('milk',x,y,-.01,.1,.16,.04,.01);B('sky',x,y,.012,.06,.08,.002,0)
def desktop_pc():
 B('chrome',0,.02,0,.22,.02,.18,.01);B('chrome',0,.15,-.05,.05,.26,.04,.01);B('chrome',0,.36,0,.62,.4,.03,.015)
 B('screen',0,.38,.017,.58,.32,.002,0);B('sky',-.1,.42,.019,.22,.14,.001,0);B('coral',.12,.33,.019,.18,.1,.001,0)
def watch(c='char'):B(c,0,.02,0,.05,.012,.2,.004);B('char',0,.03,0,.05,.012,.06,.012);B('sky',0,.037,0,.04,.002,.048,0)
def headphones(c='char'):
 for s in [-1,1]:C(c,s*.09,.08,0,.08,.04,t=pi/2,n=10);C('milk',s*.07,.08,0,.06,.01,t=pi/2,n=10)
 for i in range(7):a=-pi/2+i*pi/6;B(c,sin(a)*.1,.08+cos(a)*.12,0,.035,.03,.035,0,t=a)
def tvset(w=1.2,scr='sky',scr2='violet'):
 h=w*.58
 B('black',0,h*.5+.12,0,w,h,.05,.015);B(scr,0,h*.5+.12,.027,w-.04,h-.04,.002,0)
 B(scr2,-w*.15,h*.45+.12,.029,w*.4,h*.4,.001,0);B('sun',w*.2,h*.6+.12,.029,w*.15,w*.15,.001,0)
 B('char',0,.06,0,w*.4,.02,.2,.01);B('char',0,.1,-.01,.05,.1,.04,0)
def tvwall():
 B('char',0,1.5,-.12,4.0,3.0,.08,.02);B('yellow',0,2.9,-.07,4.0,.12,.02,0)
 B('graphite',0,.35,0,4.0,.7,.5,.03)
 for i,(x,y,w) in enumerate([(-1.35,1.2,1.0),(0,1.3,1.3),(1.35,1.2,1.0),(-1.35,2.15,.8),(.0,2.25,.9),(1.35,2.15,.8)]):
  h=w*.58;scr=['sky','violet','teal','coral','lime','blue'][i]
  B('black',x,y,-.07,w,h,.04,.012);B(scr,x,y,-.048,w-.04,h-.04,.002,0);B(pick(['sun','milk','pink']),x+w*.2,y+h*.15,-.046,w*.25,h*.25,.001,0)
 for i in range(4):B(pick(['yellow','milk','char']),-1.4+i*.95,.82,.1,.5,.25,.3,.02)
def monitortable():
 B('char',0,.76,0,2.4,.05,.9,.02)
 for s in [-1,1]:B('black',s*1.1,.38,0,.06,.76,.8,.01)
 for i in range(3):
  x=-.8+i*.8
  B('black',x,.8,0,.2,.02,.16,.01);B('black',x,.95,-.03,.04,.3,.03,0);B('black',x,1.12,0,.6,.36,.03,.01);B(['teal','violet','coral'][i],x,1.12,.017,.56,.32,.002,0)
  B('char',x,.795,.27,.42,.02,.14,.005);B('chrome',x+.3,.795,.28,.06,.02,.09,.008)
 B('black',1.0,.98,-.25,.22,.42,.45,.02);B('teal',.89,.98,-.25,.004,.3,.3,0)
def pccase():B('black',0,.22,0,.22,.44,.45,.02);B('teal',.111,.22,0,.002,.34,.36,0);C('violet',.112,.3,.08,.1,.002,t=pi/2,n=10)
def keyboard():B('char',0,.012,0,.44,.024,.14,.006);B('graphite',0,.026,0,.42,.004,.12,0)
def gamingchair():
 C('black',0,.05,0,.7,.04,n=5);C('chrome',0,.25,0,.06,.4,n=8)
 B('black',0,.48,0,.56,.12,.54,.05);B('red',0,.49,.0,.3,.13,.5,.03)
 B('black',0,.95,-.24,.56,.85,.12,.06,a=-.1);B('red',0,1.0,-.18,.26,.7,.02,0,a=-.1)
 for s in [-1,1]:B('black',s*.3,.65,0,.06,.25,.36,.02)
def console():B('milk',0,.05,0,.38,.1,.3,.03);B('char',0,.05,.15,.36,.02,.004,0);B('sky',.12,.06,.152,.04,.008,.002,0)
def controller():S('char',0,.03,0,.16,.05,.1,n=8);S('char',-.06,.02,.03,.06,.05,.07,n=6);S('char',.06,.02,.03,.06,.05,.07,n=6)
def speaker():
 B('black',0,.55,0,.32,1.1,.32,.04)
 for y in [.3,.6,.85]:C('graphite',0,y,.165,.2 if y<.6 else .12,.02,a=pi/2,n=12);C('char',0,y,.17,.08,.02,a=pi/2,n=8)
def washer():
 B('snow',0,.43,0,.6,.86,.6,.04);B('lgray',0,.8,.3,.6,.12,.02,0);C('chrome',0,.42,.3,.4,.03,a=pi/2,n=20);C('sky',0,.42,.31,.32,.02,a=pi/2,n=20)
 C('dark',.2,.8,.31,.06,.02,a=pi/2,n=8)
def fridgeapp():
 B('chrome',0,.9,0,.7,1.8,.66,.05);B('lgray',0,1.25,.33,.68,.01,.01,0);B('char',.3,1.4,.34,.02,.3,.03,0);B('char',.3,.8,.34,.02,.3,.03,0)
def microwave(x,y,z):B('snow',x,y+.15,z,.48,.3,.36,.02);B('screen',x-.06,y+.15,z+.181,.3,.22,.004,0);B('char',x+.17,y+.15,z+.18,.08,.22,.004,0)
def kettle(x,y,z,c):C(c,x,y+.12,z,.16,.24,.12,n=10);B('char',x-.08,y+.16,z,.02,.14,.04,0)
def applianceshelf():
 B('graphite',0,1.0,-.2,2.4,2.0,.05,.01)
 for s in [-1,1]:B('char',s*1.18,1.0,0,.04,2.0,.45,0)
 for i,y in enumerate([.1,.6,1.1,1.6]):
  B('lgray',0,y,0,2.34,.03,.42,0)
  for j in range(4):
   x=-.85+j*.57
   if i%2==0:microwave(x,y+.015,0)
   else:kettle(x-.1,y+.015,0,pick(['red','sky','milk','char','mint']));B(pick(['yellow','snow','red']),x+.12,y+.12,0,.2,.2,.3,.02)
def boxstack():
 for i in range(3):
  for j in range(2-i%2):
   B(pick(['yellow','snow','char','sand']),-.25+j*.5+(.25 if i%2 else 0),.25+i*.5,0,.48,.48,.6,.02)
 B('lwood',0,0,0,1.1,.02,.8,0)
def phonetable(top='snow'):
 C('char',0,.4,0,.12,.8,n=10);C(top,0,.82,0,1.0,.06,n=24)
 for i in range(5):a=i*2*pi/5;phone(cos(a)*.34,.85,sin(a)*.34,pick(['black','chrome','pink']),False,pick(['sky','coral','violet','teal']))
def casewall():
 B('snow',0,1.2,-.1,2.4,2.4,.06,.02)
 for j in range(7):
  for i in range(10):
   B(pick(['pink','sky','lilac','mint','sun','char','coral','teal','orange','milk']),-1.0+i*.22,.5+j*.27,-.05,.11,.2,.025,.012)
def adtotem():
 B('dark',0,1.1,0,.9,2.2,.3,.06);B('chrome',0,.05,0,1.0,.1,.4,.03)

# ---------------------------------------------------------------- furniture showroom
def beddouble(c='sage',c2='beige'):
 B('walnut',0,.2,0,1.7,.3,2.2,.05);B('walnut',0,.7,-1.06,1.76,1.2,.12,.05)
 B('snow',0,.43,.03,1.62,.2,2.1,.07);B(c,0,.56,.35,1.66,.08,1.45,.04);B(c,0,.48,1.04,1.66,.2,.08,.03)
 for s in [-1,1]:B(c2,s*.4,.62,-.75,.62,.16,.4,.07)
 B('mustard',0,.62,-.42,.5,.14,.28,.06)
def nightstand():B('walnut',0,.27,0,.5,.54,.42,.03);B('lwood',0,.37,.212,.42,.12,.01,0);B('gold',0,.37,.22,.08,.02,.02,0)
def wardrobe():
 B('snow',0,1.05,0,1.6,2.1,.6,.03);B('lwood',0,1.05,.302,1.56,2.04,.01,0);B('snow',0,1.05,.305,.02,2.04,.01,0)
 for s in [-1,1]:B('gold',s*.08,1.05,.32,.02,.3,.02,0)
def floorlamp():C('dark',0,.02,0,.3,.04,n=12);C('gold',0,.8,0,.025,1.56,n=6);C('cream',0,1.6,0,.42,.32,.3,n=16)
def tablelamp():C('terra',0,.12,0,.18,.24,.12,n=10);C('cream',0,.33,0,.3,.2,.2,n=12)
def rug(c='terra',c2='sand'):B(c,0,.008,0,2.4,.016,1.7,.05);B(c2,0,.017,0,2.0,.002,1.3,.03);B(c,0,.019,0,1.4,.002,.7,.02)
def sofa3(c,c2='walnut'):sofa(c,c2,2.3)
def coffeetable():B('lwood',0,.38,0,1.1,.05,.6,.03);[B('walnut',s*.48,.18,z*.24,.05,.36,.05,0) for s in [-1,1] for z in [-1,1]];B('lwood',0,.12,0,1.0,.03,.5,0)
def diningtable():
 B('lwood',0,.75,0,1.8,.06,.95,.03)
 for s in [-1,1]:
  for z in [-1,1]:B('walnut',s*.8,.37,z*.38,.07,.74,.07,.01)
 C('snow',0,.82,0,.18,.08,.12,n=10);S('leaf',0,.92,0,.2,.14,.2,n=6)
def bookcase():
 B('snow',0,1.0,-.148,1.2,2.0,.064,.02)
 for side in (-1,1):B('snow',side*.578,1.0,.02,.044,2.0,.32,.01)
 for y in [.05,.5,.95,1.4,1.85]:B('lgray',0,y,.02,1.14,.03,.32,0)
 for y in [.07,.52,.97,1.42]:
  x=-.5
  while x<.45:
   w=.04+R()*.03
   if R()<.15:x+=.08;continue
   B(pick(['red','sea','sun','coral','navy','sage','mustard','plum']),x,y+.15+R()*.03,.02,w,.28+R()*.06,.24,.004);x+=w+.005
def sideboard():
 B('walnut',0,.4,0,1.8,.6,.45,.03);[B('walnut',s*.8,.05,0,.05,.1,.4,0) for s in [-1,1]]
 for i in range(3):B('lwood',-.6+i*.6,.42,.226,.56,.5,.01,0)
 C('terra',-.5,.85,0,.2,.3,.12,n=10);S('leaf2',-.5,1.05,0,.3,.25,.3,n=6);B('sand',.4,.75,0,.4,.1,.3,.02)
def officedesk():
 B('snow',0,.74,0,1.4,.05,.7,.02);[B('char',s*.65,.37,0,.05,.72,.6,0) for s in [-1,1]]
 laptop(-.2,.765,.05,'chrome','sky');tablelamp_small(.5,.765,-.15)
def tablelamp_small(x,y,z):C('char',x,y+.01,z,.12,.02,n=8);C('char',x,y+.2,z,.015,.4,n=6);C('mustard',x,y+.42,z+.05,.14,.1,.08,n=10,a=.4)
def officechair():
 C('black',0,.04,0,.6,.04,n=5);C('chrome',0,.24,0,.05,.36,n=8);B('graphite',0,.48,0,.5,.1,.48,.04);B('graphite',0,.88,-.22,.48,.6,.06,.04,a=-.08)
def planttall():
 C('sand',0,.22,0,.42,.44,.36,n=12);C('dwood',0,.42,0,.36,.02,n=12);C('brown',0,.9,0,.04,1.0,n=6)
 for i in range(16):
  a=i*2.4;h=.8+i*.06
  S(pick(['leaf','leaf2','pine']),cos(a)*.2,h,sin(a)*.2,.26,.06,.2,b=a,a=.4,n=6)
def mirrorround():C('gold',0,1.3,0,.9,.04,a=pi/2,n=24);C('ice',0,1.3,.022,.8,.01,a=pi/2,n=24)
def storagebox(c='sand'):B(c,0,.14,0,.42,.28,.32,.03);B('brown',0,.27,0,.44,.03,.34,.01)
def pillow(c='mustard'):B(c,0,.18,0,.42,.36,.14,.07)
def vase():C('terra',0,.15,0,.16,.3,.1,n=10);[C('green',(i-1)*.03,.45,0,.012,.35,n=4) for i in range(3)];S('blossom',0,.62,0,.12,.08,.12,n=6)

# ---------------------------------------------------------------- toys
def teddy(c='bun'):
 S(c,0,.22,0,.32,.36,.26,n=10);S(c,0,.5,0,.26,.24,.22,n=10)
 for s in [-1,1]:S(c,s*.1,.62,0,.09,.09,.06,n=6);S(c,s*.17,.24,.05,.1,.2,.1,n=6);S(c,s*.09,.06,.1,.12,.1,.16,n=6)
 S('cream',0,.47,.1,.1,.07,.06,n=6);S('dark',0,.49,.13,.03,.025,.02,n=6);S('dark',-.05,.54,.1,.025,.03,.02,n=6);S('dark',.05,.54,.1,.025,.03,.02,n=6)
def toycar(c='red'):
 B(c,0,.07,0,.18,.07,.32,.03);B(c,0,.13,-.02,.15,.06,.16,.03);B('sky',0,.13,.06,.13,.04,.004,0)
 for s in [-1,1]:
  for z in [-.1,.1]:C('dark',s*.09,.035,z,.07,.03,t=pi/2,n=10)
def robot():
 B('chrome',0,.3,0,.26,.3,.2,.04);B('chrome',0,.55,0,.2,.16,.17,.04);B('sky',0,.56,.087,.14,.06,.004,0)
 C('red',0,.66,0,.02,.08,n=6);S('red',0,.7,0,.04,.04,.04,n=6)
 for s in [-1,1]:B('sea',s*.17,.32,0,.06,.24,.06,.02);B('sea',s*.07,.08,0,.08,.16,.1,.02)
def toyball(c='red'):S(c,0,.12,0,.24,.24,.24,n=12);S('sun',0,.12,0,.245,.06,.245,n=12)
def blocks():
 for i in range(10):B(pick(['red','sun','sea','lime','coral','violet']),(i%4)*.11-.16,.05+(i//4)*.1,(i%3)*.04,.1,.1,.1,.012)
def boardgames():
 for i in range(4):B(pick(['red','sea','sun','violet','lime']),R()*.04,.035+i*.07,R()*.04,.44,.065,.3,.01,b=R()*.2)
def toytrain():
 B('lwood',0,.42,0,1.8,.84,1.1,.05);C('lime',0,.85,0,1.6,.02,n=24)
 for i in range(16):a=i*2*pi/16;B('dwood',cos(a)*.6,.87,sin(a)*.6*.7,.04,.01,.16,0,b=-a)
 for i,c in enumerate(['red','sea','sun']):
  a=.9+i*.42;x=cos(a)*.6;z=sin(a)*.6*.7
  B(c,x,.95,z,.16,.12,.12,.02,b=-a);C('dark',x,.99+(.06 if i==0 else 0),z,.05,.08 if i==0 else .01,n=8)
 S('leaf',-.2,.95,0,.3,.2,.3,n=8);B('milk',.25,.93,-.05,.18,.14,.18,.01);B('red',.25,1.02,-.05,.2,.05,.2,.01)
def toyshelf():
 B('sun',0,1.1,0,2.4,2.2,.06,.02)
 for s in [-1,1]:B('sea',s*1.18,1.1,.2,.05,2.2,.45,.02)
 for j,y in enumerate([.1,.6,1.1,1.6]):
  B(['coral','mint','sky','lilac'][j],0,y,.2,2.32,.04,.42,.01)
  for i in range(5):
   x=-.92+i*.46;k=(i+j)%4
   if k==0:B(pick(['red','sea','violet','orange']),x,y+.2,.2,.36,.36,.25,.03);B('sky',x,y+.22,.33,.24,.2,.004,0)
   elif k==1:
    S(pick(['bun','pink','milk','lilac']),x,y+.13,.2,.22,.24,.18,n=8);S(pick(['bun','pink','milk']),x,y+.32,.2,.17,.16,.15,n=8)
   elif k==2:
    for q in range(3):B(pick(['red','sun','sea','lime']),x-.1+q*.1,y+.06,.2,.09,.09,.09,.01)
   else:B(pick(['sun','hot','teal']),x,y+.14,.2,.34,.24,.2,.02);C('red',x,y+.14,.31,.12,.03,a=pi/2,n=8)
def plushbin():
 C('sky',0,.3,0,.9,.6,.85,n=16);C('milk',0,.6,0,.92,.04,n=16)
 for i in range(9):a=i*2.4;r=.08+i*.035;S(pick(['bun','pink','lilac','milk','sun','mint']),cos(a)*r,.62+R()*.1,sin(a)*r,.2,.18,.18,n=6)
def waterpistol(c='teal'):B(c,0,.08,0,.06,.08,.26,.03);B(c,0,.03,-.08,.05,.1,.06,.02,a=-.3);C('sun',0,.14,-.02,.08,.06,n=8);C('orange',0,.08,.14,.025,.04,a=pi/2,n=6)

# ---------------------------------------------------------------- sport
def football():S('milk',0,.11,0,.22,.22,.22,n=10);[S('dark',cos(a)*.1,.11+sin(a)*.05,sin(a)*.08,.05,.05,.05,n=5) for a in [0,1.3,2.6,3.9,5.2]]
def basketball():S('orange',0,.12,0,.24,.24,.24,n=10);S('dark',0,.12,0,.245,.01,.245,n=10);S('dark',0,.12,0,.01,.245,.245,n=10)
def ballcage():
 B('char',0,.03,0,1.0,.06,.6,.01)
 for s in [-1,1]:
  for z in [-1,1]:B('char',s*.48,.55,z*.28,.03,1.1,.03,0)
 for i in range(9):B('char',-.48+i*.12,.55,.28,.01,1.1,.01,0)
 for i in range(14):(S if True else None)(pick(['orange','milk','sun','tomato']),-.35+(i%5)*.17,.18+(i//5)*.22,-.1+(i%2)*.2,.22,.22,.22,n=8)
def sportsbag(c='navy'):B(c,0,.15,0,.55,.28,.28,.12);B('milk',0,.15,.14,.4,.03,.004,0);B('dark',0,.33,0,.3,.03,.03,0)
def matrack():
 B('char',0,.6,0,.9,1.2,.05,.02)
 for i in range(6):C(pick(['violet','teal','coral','lime','sky']),-.38+i*.15,.85,.12,.13,.6,t=0,n=10)
def dumbbells():
 B('char',0,.45,0,1.2,.9,.4,.02)
 for j in [.35,.75]:
  for i in range(5):
   x=-.45+i*.22
   C('char',x,j+.08,.05,.03,.18,t=pi/2,n=6);C(pick(['coral','sky','lime']),x-.09,j+.08,.05,.08,.04,t=pi/2,n=8);C(pick(['coral','sky','lime']),x+.09,j+.08,.05,.08,.04,t=pi/2,n=8)

# ---------------------------------------------------------------- other shops
def bookshelf():
 B('dwood',0,1.1,-.168,2.0,2.2,.064,.02)
 for side in (-1,1):B('dwood',side*.973,1.1,.014,.054,2.2,.36,.012)
 for y in [.08,.55,1.02,1.49,1.96]:B('wood',0,y,.03,1.94,.04,.34,0)
 for y in [.1,.57,1.04,1.51]:
  x=-.9
  while x<.88:
   w=.03+R()*.04
   B(pick(['red','sea','sun','coral','navy','sage','mustard','plum','teal','milk']),x,y+.16+R()*.03,.03,w,.3+R()*.06,.26,.004);x+=w+.004
def booktable():
 B('wood',0,.4,0,1.6,.8,.9,.04)
 for i in range(4):
  for j in range(2):
   for k in range(4):B(pick(['red','sea','sun','coral','navy','plum','teal']),-.55+i*.37,.82+k*.035,-.2+j*.4,.24,.033,.34,.004,b=R()*.1)
def cosmeticshelf():
 B('snow',0,1.1,-.12,2.0,2.2,.06,.02)
 for s in [-1,1]:B('rose',s*.98,1.1,0,.04,2.2,.3,.01)
 for y in [.5,.9,1.3,1.7]:
  B('ice',0,y,0,1.94,.02,.28,0)
  for i in range(9):
   x=-.85+i*.21;k=(i+int(y*10))%3
   if k==0:C(pick(['pink','gold','milk','rose','plum']),x,y+.09,0,.07,.16,n=8);C('gold',x,y+.19,0,.04,.04,n=8)
   elif k==1:B(pick(['milk','pink','lilac']),x,y+.07,0,.09,.13,.05,.02)
   else:C(pick(['red','plum','rose']),x,y+.05,0,.03,.09,n=6);C('gold',x+.05,y+.05,0,.03,.09,n=6)
def beautytable():
 B('snow',0,.45,0,1.4,.9,.7,.04);B('rose',0,.92,0,1.44,.04,.74,.01)
 for s in [-1,1]:C('gold',s*.45,1.15,0,.3,.02,a=pi/2,n=16);C('ice',s*.45,1.15,.01,.26,.01,a=pi/2,n=16)
 for i in range(8):C(pick(['pink','gold','milk','plum','red']),-.55+i*.15,1.0,.2,.06,.12,n=8)
def jewelcase():
 B('ink',0,.45,0,1.6,.9,.6,.04);B('gold',0,.92,0,1.62,.04,.62,.01);B('beige',0,1.0,0,1.5,.12,.5,.02)
 for i in range(6):
  x=-.6+i*.24
  C('beige',x,1.1,0,.08,.08,n=8);C('gold',x,1.17,0,.1,.02,a=pi/2,n=12);S(pick(['sky','rose','mint','milk']),x,1.21,.01,.03,.03,.03,n=6)
 for s in [-1,1]:B('gold',s*.79,1.2,0,.02,.5,.6,0)
 B('gold',0,1.45,0,1.6,.02,.6,0)
def giftshelf():
 B('lwood',0,1.0,-.1,2.0,2.0,.05,.01)
 for s in [-1,1]:B('wood',s*.98,1.0,0,.04,2.0,.3,0)
 for y in [.4,.85,1.3,1.75]:
  B('wood',0,y,0,1.94,.03,.28,0)
  for i in range(7):
   x=-.8+i*.27;k=(i+int(y*5))%4
   if k==0:C(pick(['milk','coral','sky','sun']),x,y+.06,0,.09,.1,n=8);B(pick(['milk','coral','sky']),x+.06,y+.07,0,.02,.06,.03,0)
   elif k==1:C(pick(['cream','lilac','rose']),x,y+.08,0,.09,.14,n=8);C('dark',x,y+.16,0,.005,.03,n=4)
   elif k==2:B(pick(['red','sea','sun','violet']),x,y+.08,0,.16,.14,.14,.01);B('gold',x,y+.08,0,.165,.03,.145,0)
   else:S(pick(['bun','pink','milk']),x,y+.08,0,.12,.14,.1,n=6)
def arcade(c='violet',c2='hot'):
 B(c,0,.9,0,.75,1.8,.8,.05);B('dark',0,1.4,.25,.62,.5,.35,.03,a=-.3);B(pick(['sky','teal','lime']),0,1.42,.42,.5,.38,.004,0,a=-.3)
 B('dark',0,1.0,.38,.7,.08,.24,.02,a=.25);[C(['red','sun','sky','lime'][i],-.15+i*.1,1.04,.42,.05,.03,n=8) for i in range(4)]
 B(c2,0,1.9,.15,.75,.25,.5,.04);B('sun',0,1.9,.41,.6,.12,.004,0);B(c2,0,.4,.41,.6,.25,.01,0)
def clawmachine():
 B('hot',0,.4,0,.9,.8,.9,.04);B('ice',0,1.25,0,.86,.9,.86,.02);B('hot',0,1.8,0,.92,.22,.92,.04)
 for i in range(10):S(pick(['bun','pink','lilac','mint','sun']),-.25+(i%4)*.17,.88+(i//4)*.12,-.2+(i%3)*.17,.17,.17,.15,n=6)
 C('chrome',.1,1.55,.1,.015,.3,n=4);B('chrome',.1,1.38,.1,.1,.05,.1,0)
def airhockey():B('sky',0,.42,0,1.2,.84,2.0,.04);B('snow',0,.86,0,1.1,.03,1.9,0);B('hot',0,.86,0,1.1,.035,.02,0);C('red',0,.885,.5,.1,.03,n=10);C('sun',0,.885,-.5,.1,.03,n=10)
def dessertcase():
 B('mint',0,.45,0,2.2,.9,.8,.05);B('snow',0,.92,0,2.24,.05,.84,.02)
 for i in range(8):
  x=-.9+(i%4)*.6;z=-.15+(i//4)*.3
  B('chrome',x,.96,z,.5,.06,.26,0);S(['pink','coffee','mint','sun','berry','cream','lilac','orange'][i],x,.98,z,.46,.08,.22,n=8)
 B('ice',0,1.2,.1,2.1,.4,.04,0)
 for i in range(5):C('bun',-.8+i*.4,1.45,-.3,.08,.12,.03,n=6,a=pi);S(pick(['pink','mint','sun']),-.8+i*.4,1.54,-.3,.09,.08,.09,n=6)

# ---------------------------------------------------------------- outdoor kit
def canopy(c,x,y,z,s):
 for i in range(7):
  a=i*2.4;r=s*.28*(i>0)
  S(c,x+cos(a)*r,y+(.12 if i==0 else -.05*s)+R()*.1*s,z+sin(a)*r,s*.78,s*.62,s*.74,n=10)
def treeround(cs=('leaf','leaf2','leaf3'),h=2.6):
 C('walnut',0,h*.4,0,.22,h*.8,.12,n=8)
 for b in [-.6,.9,2.2]:C('walnut',cos(b)*.25,h*.62,sin(b)*.25,.07,.6,.04,n=5,a=sin(b)*.6,t=cos(b)*-.6)
 canopy(cs[0],0,h*.92,0,1.6);canopy(cs[1],.4,h*.82,.3,1.1);canopy(cs[2],-.35,h*1.08,-.2,1.0)
def treepine():
 C('walnut',0,.4,0,.2,.8,.14,n=8)
 for i,(y,r,h) in enumerate([(1.1,1.6,1.3),(1.9,1.25,1.2),(2.65,.9,1.0),(3.3,.5,.8)]):C(['pine2','pine','pine2','pine'][i],0,y,0,r*2,h,.05,n=10)
def treetall():
 C('walnut',0,.6,0,.16,1.2,.1,n=8)
 S('leaf2',0,2.4,0,1.3,2.8,1.3,n=10);S('leaf',0.15,2.9,.1,1.0,1.8,1.0,n=10);S('leaf3',-.1,1.8,-.1,1.1,1.4,1.1,n=10)
def bush(c='leaf'):
 for i in range(5):a=i*1.3;S([c,'leaf2','leaf3'][i%3],cos(a)*.25*(i>0),.35+(.1 if i==0 else 0),sin(a)*.25*(i>0),.7,.6,.7,n=8)
def flowerbush():
 bush('leaf2')
 for i in range(14):a=i*2.4;r=.15+.025*i;S(pick(['blossom','sun','coral','lilac','milk']),cos(a)*r,.55+R()*.15,sin(a)*r,.1,.08,.1,n=6)
def flowerbed():
 B('stone',0,.2,0,2.4,.4,1.2,.05);B('brown',0,.38,0,2.2,.04,1.0,0)
 for i in range(28):
  x=-.95+(i%7)*.32+(R()-.5)*.06;z=-.38+(i//7)*.25
  C('leaf',x,.5,z,.03,.2,n=4);S(pick(['blossom','sun','coral','lilac','milk','red']),x,.62,z,.14,.1,.14,n=6);S('leaf3',x+.05,.45,z,.12,.08,.12,n=6)
def planter():
 B('wood',0,.3,0,1.8,.6,.9,.04)
 for i in range(6):B('dwood',-.75+i*.3,.3,.452,.02,.56,.01,0)
 B('brown',0,.58,0,1.7,.04,.8,0)
 for i in range(4):S(pick(['leaf','leaf2','leaf3']),-.6+i*.4,.8,(R()-.5)*.3,.6,.55,.6,n=8)
 for i in range(10):C('sage',-.8+i*.18,.8,.3,.03,.4,.005,n=4,a=.3,b=i)
def grasstuft():
 for i in range(7):a=i*.9;C(['leaf2','leaf3','grass'][i%3],cos(a)*.06,.15,sin(a)*.06,.05,.3,.004,n=4,a=cos(a)*.35,t=sin(a)*.35)
def parasol(c='milk',c2='teal'):
 C('dark',0,.05,0,.5,.1,n=12);C('chrome',0,1.2,0,.05,2.3,n=6)
 C(c,0,2.25,0,2.6,.45,.05,n=12);C(c2,0,2.04,0,2.62,.04,n=12);S(c2,0,2.5,0,.1,.1,.1,n=6)
def outtable():C('char',0,.36,0,.06,.72,n=8);C('char',0,.02,0,.46,.04,n=12);C('lwood',0,.73,0,.8,.04,n=20)
def outchair():chair('lwood','char')
def lounger():
 for s in [-1,1]:B('char',s*.3,.15,0,.04,.3,1.8,.01)
 B('lwood',0,.32,.25,.66,.05,1.2,.02);B('lwood',0,.5,-.6,.66,.05,.8,.02,a=.55);B('milk',0,.36,.25,.6,.06,1.1,.03);B('milk',0,.55,-.6,.6,.06,.7,.03,a=.55)
def parkbench():
 for s in [-1,1]:B('char',s*.75,.22,0,.06,.44,.5,.02);B('char',s*.75,.6,-.22,.06,.5,.06,.01)
 for i in range(3):B('wood',0,.45,-.15+i*.15,1.7,.05,.12,.02)
 for i in range(2):B('wood',0,.62+i*.15,-.25,1.7,.1,.04,.02,a=.15)
def streetlamp():
 C('char',0,.15,0,.3,.3,.24,n=10);C('char',0,2.2,0,.12,4.1,.08,n=8);B('char',.35,4.2,0,.8,.06,.08,.02)
 C('char',.68,4.12,0,.3,.12,.12,n=10);C('sun',.68,4.04,0,.24,.04,n=10)
def bikerack():
 B('char',0,.02,0,2.0,.04,.2,0)
 for i in range(5):
  x=-.8+i*.4
  for j in range(7):a=j*pi/6;B('chrome',x,.05+sin(a)*.4,cos(a)*.25,.035,.06,.035,0)
def bollard():C('char',0,.4,0,.18,.8,n=10);C('sun',0,.7,0,.19,.06,n=10)
def fountain():
 C('stone',0,.25,0,6.0,.5,n=32);C('water',0,.42,0,5.5,.08,n=32);C('stone',0,.5,0,1.4,1.0,1.1,n=20)
 C('stone',0,1.05,0,2.0,.15,n=24);C('water',0,1.12,0,1.8,.04,n=24);C('stone',0,1.5,0,.4,.8,.3,n=12);S('water',0,2.0,0,.5,.5,.5,n=10)
def car(c):
 B(c,0,.45,0,1.7,.55,3.8,.2);B(c,0,.9,-.2,1.5,.5,2.1,.25);B('sky',0,.92,-.2,1.52,.38,2.0,.12)
 B(c,0,1.02,-.2,1.46,.3,1.6,.18);B('milk',0,.5,1.9,1.3,.12,.02,0);B('red',0,.55,-1.9,1.4,.08,.02,0)
 for s in [-1,1]:
  for z in [-1.2,1.2]:C('dark',s*.8,.33,z,.66,.22,t=pi/2,n=14);C('chrome',s*.9,.33,z,.36,.03,t=pi/2,n=10)
def busstop():
 B('char',0,1.2,-.6,3.0,2.4,.05,.01);B('ice',0,1.3,-.58,2.8,2.0,.02,0);B('char',0,2.45,0,3.2,.1,1.4,.03)
 for s in [-1,1]:B('char',s*1.5,1.2,0,.08,2.4,.08,0)
 B('wood',0,.45,-.35,2.4,.06,.4,.02);B('sun',1.3,1.5,-.55,.4,1.2,.05,.02)
def flagpole(c):C('chrome',0,3.5,0,.08,7,n=6);B(c,.6,6.3,0,1.2,.8,.02,0)
def hedge():B('leaf',0,.5,0,3.0,1.0,.8,.35)
def cloud():
 for i in range(6):S('milk',i*.8-2,.3+sin(i)*.3,cos(i*2)*.4,1.6,1.1,1.3,n=10)

# ---------------------------------------------------------------- distant city and mountains
def windows(w,h,d,floors,cols,c,frame='milk',y0=0.0):
 for f in range(floors):
  y=y0+(f+.6)*h/floors
  for i in range(cols):
   x=-w*.5+(i+.5)*w/cols
   B(c,x,y,d*.5+.02,w/cols*.5,h/floors*.45,.06,0)
   B(c,x,y,-d*.5-.02,w/cols*.5,h/floors*.45,.06,0)
 for f in range(floors):
  y=y0+(f+.6)*h/floors
  for i in range(max(2,int(d/(w/cols)))):
   z=-d*.5+(i+.5)*d/max(2,int(d/(w/cols)))
   B(c,w*.5+.02,y,z,.06,h/floors*.45,w/cols*.5,0);B(c,-w*.5-.02,y,z,.06,h/floors*.45,w/cols*.5,0)
def block(c='cream2',w=14,h=18,d=12,roofc='graphite',floors=6):
 B(c,0,h*.5,0,w,h,d,.3);B(roofc,0,h+.2,0,w+.3,.4,d+.3,.1);windows(w,h,d,floors,6,'sky')
 B('graphite',0,.6,0,w+.1,1.2,d+.1,.05)
def oldhouse(c='sun',roofc='roof'):
 B(c,0,4,0,10,8,8,.15);windows(10,7,8,3,4,'sky',y0=.5)
 for s in [-1,1]:B(roofc,s*2.6,9.6,0,6.2,.4,8.6,.08,t=s*.65)
 B(roofc,0,11.2,0,.6,.5,8.6,.1);B(c,0,9.2,4.1,9,2.6,.3,.05)
 B('brown',0,1.3,4.02,1.6,2.6,.05,0)
def tower(c='lgray'):
 B(c,0,22,0,12,44,12,.4);windows(12,44,12,14,5,'glass')
 B('chrome',0,44.6,0,10,1.2,10,.2);C('chrome',0,47,0,.3,4,n=6)
def church():
 B('stone',0,7,0,14,14,30,.2);B('graphite',0,16,0,15,4.5,31,.3,a=0)
 for s in [-1,1]:B('graphite',s*3.7,15.5,0,7.5,.4,31,.05,t=s*.85)
 B('stone',0,14,-17,7,28,7,.2);C('graphite',0,32,-17,7,8,.2,n=8)
 for i in range(5):B('ink',7.05,7,-12+i*6,.1,7,1.6,0);B('ink',-7.05,7,-12+i*6,.1,7,1.6,0)
def mountain(seed,sharp=1.0,snow=.72):
 n=34
 g=bmesh.ops.create_grid(bm,x_segments=n,y_segments=n,size=1.0)
 verts=g['verts']
 for v in verts:
  x,yb=v.co.x,v.co.y
  r=math.sqrt(x*x+yb*yb)
  base=max(0.0,1-r)**1.4
  ridge=max(0.0,1-abs(yb*1.6+.15*sin(x*3+seed)))*max(0.0,1-abs(x))
  nz=noise.noise(Vector((x*3+seed,yb*3,seed*.37)))*.18+noise.noise(Vector((x*7,yb*7+seed,1.3)))*.06
  h=max(0.0,(base*.75+ridge*.45*sharp+nz*base))
  v.co.z=h
 bmesh.ops.triangulate(bm,faces=list(bm.faces))
 for f in bm.faces:f.smooth=False
 def color(p):
  z=p.z
  if z>snow*.95+noise.noise(Vector((p.x*9,p.y*9,seed)))*.06:return srgb('f4f8fc')
  if z>.42:return srgb('9a9aa6' if (p.x*13+p.y*7)%1>.5 else '8c8b97')
  if z>.18:return srgb('3c7a5a' if (p.x*11)%1>.4 else '2e6a4d')
  return srgb('6aa85a')
 buckets.append((list(bm.verts),color))
def hill(seed):
 n=20
 g=bmesh.ops.create_grid(bm,x_segments=n,y_segments=n,size=1.0)
 for v in g['verts']:
  r=math.sqrt(v.co.x**2+v.co.y**2)
  v.co.z=max(0.0,1-r)**1.2*(.35+noise.noise(Vector((v.co.x*3+seed,v.co.y*3,0)))*.08)
 for f in bm.faces:f.smooth=True
 buckets.append((list(bm.verts),lambda p:srgb('5fa452' if p.z<.2 else '4b9147')))

# ---------------------------------------------------------------- build library
G={'Cereal':'Cereal','Drinks':'Drinks','Pantry':'Pantry','Snacks':'Snacks','House':'House'}
for k in G:mesh('Gondola'+k,gondola,k)
mesh('FridgeWall',fridge);mesh('Freezer',freezer)
mesh('ProduceFruit',produce,['apple','orange','pear','banana','apple','orange','banana','pear'])
mesh('ProduceVeg',produce,['tomato','pepper','cucumber','lettuce','potato','carrot','tomato','pepper'])
mesh('MelonBin',melonbin);mesh('BakeryCase',bakerycase);mesh('BreadRack',breadrack);mesh('Checkout',checkout);mesh('ShopBasket',shopbasket)
mesh('Watermelon',fruit,'melon',0,.13,0);mesh('Baguette',baguette,0,.04,0)
mesh('CerealBox',lambda:(B('red',0,.16,0,.19,.32,.07,.008),B('sun',0,.18,.036,.13,.12,.006,0)))
mesh('MilkCarton',lambda:(B('milk',0,.1,0,.085,.2,.085,.006),B('milk',0,.215,0,.085,.04,.04,.005,a=pi/4),B('sky',0,.09,.044,.086,.07,.004,0)))
mesh('Detergent',detergent,0,0,0,1);mesh('Bucket',lambda:(C('sky',0,.15,0,.3,.3,.24,n=14),C('sea',0,.3,0,.31,.02,n=14),B('dark',0,.36,0,.28,.015,.015,0)))
for name,c,c2 in [('BoothRed','red','sun'),('BoothOrange','orange','brown'),('BoothPurple','purple','lilac'),('BoothGreen','forest','walnut'),('BoothTeal','jade','noodle')]:mesh(name,booth,c,c2)
mesh('TableSquare',table_sq);mesh('TableDark',table_sq,'walnut','black');mesh('TableRound',table_round);mesh('TableWhite',table_round,'snow','graphite')
mesh('Stool',stool);mesh('StoolPurple',stool,'char','purple')
for name,s,f in [('ChairWood','lwood','dark'),('ChairRed','red','dark'),('ChairPurple','purple','char'),('ChairGreen','sage','walnut'),('ChairOrange','orange','brown'),('ChairBlack','char','black')]:mesh(name,chair,s,f)
mesh('Kiosk',kiosk);mesh('KitchenBurger',kitchen_burger);mesh('KitchenWok',kitchen_wok);mesh('KitchenTaco',kitchen_taco);mesh('CoffeeBar',coffeebar);mesh('SaladBar',saladbar)
for name,c in [('MenuRed','red'),('MenuOrange','orange'),('MenuPurple','purple'),('MenuGreen','forest'),('MenuJade','jade')]:mesh(name,menuboard,c)
mesh('SodaMachine',softdrinks);mesh('Taco',taco);mesh('Burrito',burrito);mesh('NoodleBox',noodlebox);mesh('SaladBowl',bowl);mesh('CoffeeCup',cup);mesh('Cake',cake)
mesh('Croissant',croissant,0,0,0);mesh('FoodBag',shopbag,'sand','red')
mesh('ArmchairGreen',armchair,'forest','walnut');mesh('ArmchairMustard',armchair,'mustard','walnut');mesh('ArmchairRose',armchair,'rose','lwood')
mesh('SofaCafe',sofa,'forest','walnut');mesh('SofaBeige',sofa3,'beige');mesh('SofaSage',sofa3,'sage');mesh('SofaBlue',sofa3,'navy','lwood')
mesh('CafeShelf',cafeshelf)
mesh('RackPremium',rack,'gold',['beige','black','milk','sand','walnut'],True)
mesh('RackStreet',rack,'black',['olive','char','orange','mgray','black','sand'])
mesh('RackColor',rack,'snow',['pink','lilac','sun','mint','sky','coral'])
mesh('RackSport',rack,'chrome',['navy','milk','tomato','teal','black'])
mesh('FoldPremium',foldtable,'lwood','walnut',['beige','milk','black','sand'])
mesh('FoldStreet',foldtable,'char','black',['olive','mgray','orange','black','denim'])
mesh('FoldColor',foldtable,'snow','pink',['pink','lilac','sun','mint','sky'])
mesh('Mannequin',mannequin);mesh('MannequinCoat',mannequin,'sand','black','beige');mesh('MannequinStreet',mannequin,'olive','denim')
mesh('MannequinColor',mannequin,'pink','lilac');mesh('MannequinSport',mannequin,'navy','black','tomato')
mesh('Mirror',mirror);mesh('MirrorGold',mirror,'gold');mesh('FittingRoom',fittingroom,'beige');mesh('FittingRoomPink',fittingroom,'pink')
mesh('ShoeWall',shoewall,['milk','char','tomato','sky','sun','teal'],'milk');mesh('ShoeWallPremium',shoewall,['milk','black','sand','char'],'milk')
mesh('ShoeTable',shoetable,['milk','tomato','sky','char'])
mesh('CashDeskWhite',cashdesk,'lwood','snow','gold');mesh('CashDeskBlack',cashdesk,'char','black','orange');mesh('CashDeskPink',cashdesk,'snow','pink','sun')
mesh('ShopBag',shopbag);mesh('ShopBagBlack',shopbag,'black','gold');mesh('ShopBagPink',shopbag,'pink','milk')
mesh('Hoodie',hoodie,'orange');mesh('Cap',cap,'red');mesh('Jeans',jeans);mesh('Sneaker',shoe,'tomato',0,0,0)
mesh('TechTable',techtable);mesh('TechWall',techwall);mesh('DesktopPC',desktop_pc)
mesh('Phone',phone,0,0,0,'black',True);mesh('Tablet',lambda:(B('char',0,.006,0,.24,.012,.17,.012),B('sky',0,.013,0,.21,.002,.14,0)))
mesh('Laptop',laptop,0,0,0);mesh('Watch',watch);mesh('Headphones',headphones)
mesh('TV',tvset);mesh('TVWall',tvwall);mesh('MonitorTable',monitortable);mesh('PCCase',pccase);mesh('Keyboard',keyboard)
mesh('GamingChair',gamingchair);mesh('Console',console);mesh('Controller',controller);mesh('Speaker',speaker)
mesh('Washer',washer);mesh('FridgeApp',fridgeapp);mesh('ApplianceShelf',applianceshelf);mesh('BoxStack',boxstack)
mesh('PhoneTable',phonetable);mesh('PhoneTableWood',phonetable,'lwood');mesh('CaseWall',casewall);mesh('AdTotem',adtotem)
mesh('BedDouble',beddouble);mesh('BedBlue',beddouble,'sky','milk');mesh('Nightstand',nightstand);mesh('Wardrobe',wardrobe)
mesh('FloorLamp',floorlamp);mesh('TableLamp',tablelamp);mesh('Rug',rug);mesh('RugBlue',rug,'navy','sky');mesh('RugSage',rug,'sage','cream')
mesh('CoffeeTable',coffeetable);mesh('DiningTable',diningtable);mesh('Bookcase',bookcase);mesh('Sideboard',sideboard)
mesh('OfficeDesk',officedesk);mesh('OfficeChair',officechair);mesh('PlantTall',planttall);mesh('MirrorRound',mirrorround)
mesh('StorageBox',storagebox);mesh('Pillow',pillow);mesh('Vase',vase)
mesh('Teddy',teddy);mesh('TeddyPink',teddy,'pink');mesh('ToyCar',toycar);mesh('ToyCarBlue',toycar,'blue');mesh('Robot',robot)
mesh('ToyBall',toyball);mesh('Blocks',blocks);mesh('BoardGames',boardgames);mesh('ToyTrain',toytrain);mesh('ToyShelf',toyshelf)
mesh('PlushBin',plushbin);mesh('ToyPistol',waterpistol)
mesh('Football',football);mesh('Basketball',basketball);mesh('BallCage',ballcage);mesh('SportsBag',sportsbag);mesh('MatRack',matrack);mesh('Dumbbells',dumbbells)
mesh('BookShelf',bookshelf);mesh('BookTable',booktable);mesh('CosmeticShelf',cosmeticshelf);mesh('BeautyTable',beautytable)
mesh('JewelCase',jewelcase);mesh('GiftShelf',giftshelf);mesh('Arcade',arcade);mesh('ArcadeBlue',arcade,'blue','sun');mesh('ClawMachine',clawmachine)
mesh('AirHockey',airhockey);mesh('DessertCase',dessertcase)
mesh('TreeRound',treeround);mesh('TreeAutumn',treeround,('mustard','orange','sun'));mesh('TreeBlossom',treeround,('blossom','pink','milk'),2.3)
mesh('TreePine',treepine);mesh('TreeTall',treetall);mesh('Bush',bush);mesh('FlowerBush',flowerbush);mesh('FlowerBed',flowerbed)
mesh('Planter',planter);mesh('GrassTuft',grasstuft);mesh('Parasol',parasol);mesh('ParasolRed',parasol,'milk','tomato')
mesh('OutTable',outtable);mesh('OutChair',outchair);mesh('Lounger',lounger);mesh('ParkBench',parkbench);mesh('StreetLamp',streetlamp)
mesh('BikeRack',bikerack);mesh('Bollard',bollard);mesh('Fountain',fountain);mesh('BusStop',busstop);mesh('Hedge',hedge);mesh('Cloud',cloud)
for name,c in [('CarRed','tomato'),('CarBlue','sky'),('CarYellow','sun'),('CarWhite','snow'),('CarGreen','jade')]:mesh(name,car,c)
for name,c in [('FlagTeal','teal'),('FlagRed','tomato'),('FlagSun','sun')]:mesh(name,flagpole,c)
mesh('BlockA',block);mesh('BlockB',block,'sky',12,24,12,'navy',8);mesh('BlockC',block,'blossom',16,14,12,'roof',4)
mesh('HouseA',oldhouse);mesh('HouseB',oldhouse,'coral');mesh('HouseC',oldhouse,'mint');mesh('HouseD',oldhouse,'cream2')
mesh('Tower',tower);mesh('Church',church)
for i,(s,k,sn) in enumerate([(1.3,1.2,.62),(4.1,.8,.7),(7.7,1.4,.58)]):mesh('Mountain'+'ABC'[i],mountain,s,k,sn)
mesh('Hill',hill,2.2)
bpy.ops.export_scene.gltf(filepath=str(A/'Retail.glb'),export_format='GLB',export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
tri=0
for ob in bpy.context.scene.objects:
 t=sum(len(p.vertices)-2 for p in ob.data.polygons);tri+=t
 if t>12000:print('HEAVY',ob.name,t)
print('RETAIL',len(names),'meshes',tri,'triangles')
bpy.ops.wm.save_as_mainfile(filepath=str(out/'tools'/'Retail.blend'))
