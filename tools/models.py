"""Run in Blender 5.3 with --background --factory-startup --python tools/models.py"""
import bpy,bmesh,math,random
from mathutils import Vector,Matrix
from math import sin,cos,pi
from pathlib import Path
out=Path(__file__).resolve().parents[1]
A=out/'assets'
random.seed(8)
bpy.ops.wm.read_factory_settings(use_empty=True)
pal=dict(zip('milk cream oak toast bun orange red berry coral gold sun teal sea mint dark ink steel glass leaf lime pine meat skin blush violet blue'.split(),
'fffaf1 ffe9bf e9a66c b36339 f59c39 ff672a c93241 932441 ff6861 ffb51b ffe450 08b8ad 106378 7ff2cd 28334d 251c31 9eafbc 78d8ea 3cad60 a7db40 106453 79322a b96341 ff9076 8961bd 3878bc'.split()))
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
def start():
 global bm,buckets,group
 bm=bmesh.new();buckets=[];group=''
def part(k,c,x,y,z,w,h,d,r=0,a=0,b=0,t=0,n=16):
 tmp=bmesh.new()
 if k=='B':
  bmesh.ops.create_cube(tmp,size=1)
  bmesh.ops.scale(tmp,vec=(w,d,h),verts=list(tmp.verts))
  if r:bmesh.ops.bevel(tmp,geom=list(tmp.edges)+list(tmp.verts),offset=min(r,min(w,h,d)*.49),segments=3 if r>.049 else 2,affect='EDGES',profile=.5)
 elif k=='S':
  bmesh.ops.create_uvsphere(tmp,u_segments=n,v_segments=n//2,radius=.5)
  bmesh.ops.scale(tmp,vec=(w,d,h),verts=list(tmp.verts))
 else:
  bmesh.ops.create_cone(tmp,cap_ends=True,cap_tris=False,segments=n,radius1=w/2,radius2=d/2,depth=h)
 rot=Matrix.Rotation(b,3,'Z')@Matrix.Rotation(t,3,'-Y' if False else 'Y')@Matrix.Rotation(a,3,'X')
 vs={v:bm.verts.new(rot@v.co+vec(x,y,z)) for v in tmp.verts}
 for f in tmp.faces:
  face=bm.faces.new([vs[v] for v in f.verts])
  face.smooth= k=='S' or (k=='C' and len(f.verts)==4) or (k=='B' and r>0 and max(abs(i) for i in f.normal)<.999)
 buckets.append((list(vs.values()),srgb(pal.get(c,c)),group))
 tmp.free()
def B(c,x,y,z,w,h,d,r=.02,**kw):part('B',c,x,y,z,w,h,d,r,**kw)
def S(c,x,y,z,w,h,d,**kw):part('S',c,x,y,z,w,h,d,**kw)
def C(c,x,y,z,w,h,d=None,**kw):part('C',c,x,y,z,w,h,d or w,**kw)
def end(name):
 bm.verts.index_update();bm.normal_update()
 me=bpy.data.meshes.new(name)
 bm.to_mesh(me)
 ob=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(ob)
 me.materials.append(mat)
 colors=me.color_attributes.new(name='Palette',type='FLOAT_COLOR',domain='POINT')
 for vs,c,g in buckets:
  for v in vs:colors.data[v.index].color=c
  if g:
   vg=ob.vertex_groups.get(g) or ob.vertex_groups.new(name=g)
   vg.add([v.index for v in vs],1,'REPLACE')
 uv=me.uv_layers.new()
 for f in me.polygons:
  axis=max(range(3),key=lambda j:abs(f.normal[j]))
  for k in f.loop_indices:
   p=me.vertices[me.loops[k].vertex_index].co
   uv.data[k].uv=[p[j] for j in range(3) if j!=axis]
 bm.free()
 return ob
def glb(name):
 bpy.ops.export_scene.gltf(filepath=str(A/(name+'.glb')),export_format='GLB',export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
def burger():
 for c,y,w,h in [('bun',.12,.98,.245),('cream',.195,.94,.06),('meat',.27,1.02,.16),('red',.39,.96,.095),('leaf',.46,1,.09),('bun',.54,1,.13)]:
  C(c,0,y,0,w,h,n=28)
 S('bun',0,.59,0,1,.45,1,n=28)
 B('sun',0,.345,0,.91,.05,.91,.022,b=.32)
 for i in range(13):
  u=i*2*pi/13
  S('lime',.44*cos(u),.46+.025*sin(4*u),.44*sin(u),.24,.11,.21,n=10)
 for i in range(24):
  u=i*2.4;p=.41*((i+1)/24)**.5
  S('cream',p*cos(u),.596+.227*(1-(p/.5)**2)**.5,p*sin(u),.04,.023,.079,b=u*1.6,n=8)
start();burger();end('Burger')
for name,c in [('Cola','red'),('Latte','toast')]:
 start();C(c,0,.39,0,.45,.78,.62,n=24);C('milk',0,.79,0,.67,.085,n=24);C('milk' if c=='red' else 'dark',0,.85,0,.61,.07,.55)
 C('cream',0,.4,0,.54,.24,.591,n=24)
 if c=='red':
  C('teal',.075,1,0,.055,.38,t=.18);C('teal',.17,1.214,0,.055,.18,t=.94)
  for z in [-.29,.29]:S('gold',0,.41,z,.19,.19,.04)
 end(name)
start();B('cream',0,.082,0,1,.16,1);B('coral',0,.155,0,1.04,.07,1.04)
C('cream',0,.196,0,.76,.018,n=24)
C('gold',0,.207,0,.63,.015,n=24)
for x,z in [(-.14,-.1),(.1,-.15),(.16,.06),(-.08,.14)]:C('red',x,.221,z,.139,.014)
for i in range(-3,4):B('red',i*.134,.077,.501,.065,.09,.005,0)
end('Pizza')
start()
for i in range(8):B('gold',0,.055,i*.085,.12+i*.073,.09,.114,.036)
B('bun',0,.1,.61,.74,.15,.15,.065)
for x,z in [(-.13,.45),(.12,.45),(0,.2)]:C('red',x,.118,z,.14,.026)
end('Slice')
start()
B('red',0,.18,0,.41,.36,.25,.04);S('sun',0,.18,.124,.15,.15,.025)
for i in range(10):B('gold' if i%2 else 'sun',.074*(i%5-2),.42+random.random()*.09,.063*(2*(i//5)-1),.065,.36,.067,.013,t=.1*(i%5-2))
end('Fries')
start()
B('teal',0,.026,0,.78,.045,.51);B('cream',0,.051,0,.67,.01,.4,.004)
for s in [-1,1]:
 B('sea',.376*s,.06,0,.027,.067,.5);B('sea',0,.06,.24*s,.76,.064,.027)
end('Tray')
start();C('milk',0,.035,0,.38,.07,.49,n=24);C('cream',0,.073,0,.41,.01,n=24);end('Plate')
start()
B('oak',0,.36,0,.82,.72,.72,.035)
for x in [-.405,.405]:B('toast',x,.36,0,.019,.7,.13)
B('cream',0,.711,0,.815,.025,.135);B('cream',.135,.425,.36,.35,.245,.01)
for i in range(6):B('dark',.04+i*.035,.434,.369,.012+(i%2)*.012,.12,.005,0)
end('Box')
start()
B('coral',0,.29,0,.53,.58,.28);B('berry',0,.58,0,.49,.01,.25)
for z in [-.09,.09]:
 for x in [-.119,.119]:C('gold',x,.66,z,.034,.21)
 B('gold',0,.76,z,.27,.036,.035)
S('cream',0,.32,.141,.26,.26,.027);end('Bag')
for i,c in enumerate(['coral','teal','gold']):
 start()
 for s in [-1,1]:
  for z in [-.184,.184]:
   B('toast',s*.198,.242,z,.066,.5,.067,.024,t=-s*.12,a=-z*.58)
   B('dark',s*.225,.04,z*1.12,.073,.08,.079)
 B(c,0,.503,0,.582,.126,.548,.055)
 B(c,0,.752,-.22,.58,.549,.127,.062,a=.14)
 B('cream',0,.87,-.143,.224,.045,.033)
 end('Chair'+str(i))
for i in range(2):
 start()
 C('dark',0,.055,0,.7,.103,.58,n=24);C('steel',0,.46,0,.138,.82);C('dark',0,.75,0,.25,.17)
 if i:
  B('toast',0,.838,0,1.64,.13,1.04,.06);B('oak',0,.89,0,1.67,.1,1.07,.049)
 else:
  C('toast',0,.838,0,1.52,.12,n=36);C('cream',0,.9,0,1.54,.09,n=36)
 end('Desk'+str(i))
for name,c in [('Sofa','teal'),('Bench','oak')]:
 start()
 B('dark',0,.21,0,2.55,.29,.8,.075)
 B('sea' if name=='Sofa' else 'toast',0,.71,-.396,2.8,1.1,.24,.105)
 for i in [-1,0,1]:
  B(c,i*.87,.505,.06,.865,.276,.87,.104);B(c,i*.87,.96,-.308,.86,.744,.31,.14,a=.1)
 for s in [-1,1]:B(c,s*1.347,.642,.03,.19,.52,.946,.08)
 end(name)
start()
C('toast',0,.335,0,.58,.67,.82,n=20);C('cream',0,.373,0,.635,.47,.806,n=20)
C('oak',0,.639,0,.87,.116);C('meat',0,.7,0,.78,.03)
for i in range(14):
 u=i*2.4
 r=.1+.026*i
 S(['leaf','lime','pine','leaf'][i%4],r*sin(u),1.28-i*.022,r*cos(u),.325,1.34-i*.034,.191,b=u,a=-.14-i*.077,n=10)
end('Plant')
start();C('sea',0,.46,0,.65,.92,.72);C('teal',0,.93,0,.78,.16,.68);C('ink',0,1.014,0,.5,.01);C('cream',0,.67,0,.735,.077);end('Bin')
def wheels():
 for x in [-.34,.34]:
  for z in [-.477,.48]:
   C('dark',x,.12,z,.235,.093,t=pi/2);C('steel',x,.12,z,.103,.106,t=pi/2)
  B('steel',x,.255,0,.052,.061,1.12)
  B('steel',x,.655,-.48,.055,.981,.055,.025,a=.204)
 B('red',0,1.131,-.578,.86,.082,.084,.04)
start();wheels()
B('steel',0,.491,0,.803,.055,1.13)
for y in [.56,.778,1]:
 for s in [-1,1]:
  B('teal' if y==1 else 'steel',s*.391,y,0,.046,.054,1.134)
  B('teal' if y==1 else 'steel',0,y,s*.547,.812,.053,.041)
for s in [-1,1]:
 for i in range(8):B('steel',s*.39,.761,i*.148-.519,.026,.478,.026,.009)
 for i in range(5):B('steel',i*.16-.32,.761,s*.54,.026,.478,.026,.009)
end('Cart')
start();wheels();B('gold',0,.31,0,.87,.156,1.2,.045)
for s in [-1,1]:
 C('teal' if s==1 else 'coral',0,.641,s*.255,.43,.55,.51)
 C('sea',0,.921,s*.255,.456,.012)
C('toast',.2,1.205,0,.058,1.59,a=.25)
B('cream',.2,1.974,-.2,.5,.14,.17)
end('Mop')
start()
B('coral',0,1.23,0,1.4,2.46,.92,.115);B('berry',0,1.289,.46,1.21,2.17,.085,.037)
B('dark',-.126,1.46,.505,.844,1.53,.042)
for j in range(4):
 for i in range(4):
  x=-.441+i*.207;y=.917+j*.36
  C(['gold','red','teal','lime'][(i+j*j)%4],x,y,.587,.144,.24)
  C('milk',x,y+.127,.587,.145,.024)
  C('cream',x,y,.587,.148,.055)
 B('steel',-.12,y-.147,.564,.87,.047,.269)
B('ink',0,.412,.523,.792,.267,.065)
B('mint',.448,1.49,.532,.194,.239,.04)
for j in range(4):B('gold',.45,1.21-j*.129,.544,.144,.079,.065)
end('Vend')
start();B('dark',0,.034,0,.46,.068,.36);B('steel',0,.16,0,.08,.28,.08);B('dark',0,.334,0,.49,.36,.082,.039,a=-.23);B('mint',0,.334,.042,.41,.268,.018,.008,a=-.23);end('Till')
start()
for s in [-1,1]:B('toast',s*1.42,1.19,0,.14,2.38,.46)
for y in [.17,.86,1.55,2.24]:
 B('oak',0,y,0,3,.091,.55)
 for i in range(8):C(['cream','teal','red','sun'][i%4],i*.333-1.17,y+.263,0,.22,.441)
end('Shelf')
start()
B('cream',0,.583,0,3.8,1.16,1.12,.065)
for i in range(19):B('oak',i*.195-1.756,.558,.563,.138,1,.059)
B('toast',0,1.15,0,3.96,.14,1.22,.065)
B('milk',0,1.225,0,4,.104,1.26,.051)
end('Counter')
start()
C('dark',0,1.047,0,.034,1.827)
C('gold',0,.223,0,.865,.418,.26,n=24)
C('cream',0,.02,0,.79,.04,n=24)
end('Lamp')
start()
for s in [-1,1]:
 B('gold',0,.456,s*.17,.56,.882,.065,.025,a=s*.337)
 B('dark',0,.49,s*.2,.136,.304,.071,.025,a=s*.337)
B('orange',0,.882,0,.617,.115,.209,.04)
end('Wet')
glb('Market')
for ob in list(bpy.context.scene.objects):bpy.data.objects.remove(ob,do_unlink=True)

bones={'Body':(0,.52,0),'Head':(0,1.02,0),'Hat':(0,1.26,0),'Pack':(0,.8,-.25)}
start();group='Body'
S('dark',0,.493,0,.58,.319,.469)
S('orange',0,.763,0,.723,.682,.593,n=24)
S('red',0,.55,0,.658,.146,.535,n=20)
B('coral',0,.693,.257,.388,.166,.071,.034)
S('red',0,1.006,-.106,.812,.385,.699,n=24)
for s in [-1,1]:
 C('milk',s*.105,.933,.261,.027,.221,t=s*.13)
 S('gold',s*.091,.824,.262,.048,.067,.048)
group='Pack'
B('sea',0,.754,-.313,.498,.481,.229,.107)
B('teal',0,.771,-.368,.478,.421,.21,.103)
B('mint',0,.653,-.467,.39,.151,.078,.035)
for s in [-1,1]:
 S('teal',s*.138,.964,-.386,.174,.167,.164)
 S('milk',s*.138,.962,-.459,.114,.117,.06)
 S('ink',s*.138,.957,-.486,.06,.073,.024)
 S('blush',s*.156,.84,-.466,.088,.045,.02)
for i in range(-3,4):S('ink',i*.018,.813+.002*i*i,-.475,.029,.022,.018,n=8)
group='Head'
S('skin',0,1.228,.023,.752,.639,.68,n=28)
for s in [-1,1]:
 S('skin',s*.351,1.19,.052,.134,.18,.119)
 S('ink',s*.345,1.193,-.014,.146,.206,.224)
 S('ink',s*.138,1.233,.337,.081,.123,.052)
 S('milk',s*.138+.009,1.264,.359,.027,.032,.02)
 S('blush',s*.217,1.16,.286,.103,.057,.032,b=s*.59)
 S('ink',s*.143,1.324,.31,.101,.034,.049,t=s*.18)
S('ink',0,1.129,.348,.09,.067,.023);S('blush',0,1.115,.362,.063,.029,.012)
group='Hat'
S('gold',0,1.438,0,.811,.391,.747,n=28)
S('sun',0,1.385,0,.862,.177,.797,n=28)
S('orange',0,1.398,.388,.316,.087,.221,n=20)
for s in [-1,1]:
 S('ink',s*.143,1.481,.343,.066,.079,.047)
 S('sun',s*.397,1.434,-.01,.12,.143,.27,a=.35)
S('sun',0,1.635,-.024,.103,.164,.094,a=.53)
S('gold',.057,1.624,-.009,.095,.123,.09,t=.59)
for s,side in [(-1,'L'),(1,'R')]:
 group='Arm'+side;bones[group]=(s*.319,.928,0)
 S('orange',s*.386,.778,0,.245,.434,.269,t=s*.32)
 S('red',s*.442,.635,.019,.212,.126,.223,t=s*.3)
 S('skin',s*.46,.538,.032,.234,.25,.259)
 S('skin',s*.414,.565,.133,.107,.144,.123)
 group='Leg'+side;bones[group]=(s*.16,.497,0)
 S('dark',s*.164,.348,0,.261,.396,.291)
 B('milk',s*.172,.091,.052,.282,.145,.439,.065)
 B('teal',s*.172,.17,.041,.271,.173,.4,.081)
 B('cream',s*.172,.158,.18,.267,.119,.162,.055)
 for i in [0,1]:B('milk',s*.172,.255,.05+i*.051,.148,.019,.025,.009)
ob=end('Pufi')
rig=bpy.data.armatures.new('PufiRig');arm=bpy.data.objects.new('PufiRig',rig)
bpy.context.collection.objects.link(arm);bpy.context.view_layer.objects.active=arm
bpy.ops.object.mode_set(mode='EDIT')
for name,pos in bones.items():
 bone=rig.edit_bones.new(name);bone.head=vec(*pos);bone.tail=bone.head+Vector((0,0,.135))
 if name!='Body':bone.parent=rig.edit_bones['Head' if name=='Hat' else 'Body']
bpy.ops.object.mode_set(mode='OBJECT')
ob.parent=arm;ob.modifiers.new('Puppet','ARMATURE').object=arm
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  v=area.spaces.active;v.shading.color_type='VERTEX';v.shading.show_cavity=True
  v.region_3d.view_distance=3.24;v.region_3d.view_location=(0,0,.85)
  v.region_3d.view_rotation=(.793353,.608761,0,0)
arm.hide_set(True)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'tools/Pufi.blend'),compress=True)
arm.hide_set(False)
glb('Pufi')
