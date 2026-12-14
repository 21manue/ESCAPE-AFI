"""Architectural profiles in metres. Blender 5.3, +Y up in GLB."""
from pathlib import Path
src=Path(__file__).with_name('retail.py').read_text(encoding='utf8')
exec(src[:src.index('def gondola(')] if 'def gondola(' in src else src[:src.index('def pick(')])
def finish(ob,r):
 bpy.context.view_layer.objects.active=ob
 for p in ob.data.polygons:p.use_smooth=True
 mod=ob.modifiers.new('Soft moulding','BEVEL');mod.width=r;mod.segments=3;mod.limit_method='ANGLE';mod.angle_limit=.55
 bpy.ops.object.modifier_apply(modifier=mod.name)
 mod=ob.modifiers.new('Face weighted','WEIGHTED_NORMAL');mod.weight=65;mod.keep_sharp=True
 bpy.ops.object.modifier_apply(modifier=mod.name)
start();B("milk",0,0,0,1,1,1,0);finish(end('Moulding'),.1)
start();C("milk",0,0,0,1,1,n=32);finish(end('Enamel'),.053)
bpy.ops.mesh.primitive_torus_add(major_segments=64,minor_segments=8,major_radius=1.,minor_radius=.044)
ob=bpy.context.object;ob.name='Orbit';bpy.ops.object.shade_smooth()
# Integrated hanging garden, scalloped foliage with trailing pairs of folded leaves
start()
for i in range(32):
 a=i*pi/16
 for j in range(5):
  ang=a+random.uniform(-.1,.1)
  r=1.79+.092*j
  S(random.choice(['forest','lime','leaf','leaf3','leaf2']),r*cos(ang),.17+random.random()*.32,r*sin(ang),.29,.21,.65,b=pi*.5-ang,a=random.uniform(-.67,.67),n=8)
 if i%3==0:
  for j in range(random.randint(4,13)):
   r=2.21+.047*cos(j*.8)
   ang=a+.033*(-1)**j+.036*cos(j*.6)
   S(random.choice(['leaf2','lime','leaf3','green']),r*cos(ang),.21-j*.153,r*sin(ang),.224,.359,.135,b=pi*.5-ang,t=.7*(-1)**j,n=8)
end('Ivy')
start()
for j in range(3):
 for i in range(9-j):
  a=i*2*pi/(9-j)+.32*j
  r=.32-.087*j
  S(['forest','leaf','lime'][j],r*sin(a),.92+.19*j,r*cos(a),.285,.176,1.04,b=a,a=.39+.38*j,n=10)
C('cream2',0,.368,0,.62,.711,.85,n=32);C('ink',0,.725,0,.793,.045,n=32)
C('gold',0,.652,0,.857,.052,n=32);C('navy',0,.069,0,.675,.12,n=32)
end('Botanic')
# Cascading foliage, aligned to a 2.2 m planter, forward is +Z.
random.seed(134)
start()
for i in range(13):
 x=(i-6)*.16
 for j in range(3):
  S(random.choice(['forest','lime','leaf','leaf3','leaf2']),x,.15+random.random()*.182,j*.19-.19,.28,.4,.21,t=random.uniform(-1.16,1.16),a=.57*(j-1),n=8)
 if i%3==0:
  for j in range(random.randint(3,8)):
   S(['forest','leaf','lime'][j%3],x+.061*(-1)**j,.11-j*.129,.286+.022*sin(j),.177,.266,.112,t=.68*(-1)**j,n=8)
end('Cascade')
bpy.ops.wm.save_as_mainfile(filepath=str(out/'tools'/'Velvet.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(A/'Velvet.glb'),export_format='GLB',export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
