extends Node3D

const IVORY="fff0cd"
const INK="243354"
const SEA="147587"
const MINT="23c8b3"
const GOLD="ffb72e"
const RED="f34e48"
const OAK="e69850"
const PINK="ff8780"
var models={}
var toy=ShaderMaterial.new()
var collection=preload("res://scripts/collection.gd").new()
var materials={}
var shapes={}
var props=[]
var targets=[]
var lights=[]
var sun:DirectionalLight3D
var env:Environment
var font=SystemFont.new()
var puddle=Vector3(4,0,3.8)
var pad=Vector3(-6.7,0,-10.52)
var delivery
var shadow_mat=StandardMaterial3D.new()

func _ready():
	font.font_names=["Arial Black","Segoe UI Black","Arial"]
	font.font_weight=900
	var library=preload("res://assets/Market.glb").instantiate()
	toy.shader=preload("res://assets/sorbet.gdshader")
	toy.set_shader_parameter("grain",preload("res://assets/glaze/vinyl_nr.png"))
	for obj in library.get_children():
		models[obj.name]=obj.mesh
	library.free()
	# Shared retail, food, furniture, outdoor and city kit (tools/retail.py).
	var kit=preload("res://assets/Retail.glb").instantiate()
	for obj in kit.get_children():
		if obj is MeshInstance3D:models[obj.name]=obj.mesh
	kit.free()
	for scene in [preload("res://assets/Velvet.glb"),preload("res://assets/Night.glb"),preload("res://assets/Workshop.glb")]:
		var lib=scene.instantiate()
		for o in lib.get_children():
			if o is MeshInstance3D:models[o.name]=o.mesh
		lib.free()
	collection.setup(models)
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color(0.13,0.06,0.14,.47),Color(0.14,0.1,0.18,0)])
	var tex=GradientTexture2D.new()
	tex.gradient=grad
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(1,.5)
	shadow_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.albedo_texture=tex
	if has_node("Sun"):
		sun=$Sun
		env=$Lighting.environment
		delivery=$Delivery
		pad=delivery.position
		puddle=$Puddle.position.slide(Vector3.UP)
		for ob in get_children():
			if ob is RigidBody3D:
				props.append(ob)
				ob.home=ob.transform
				if ob.quest:
					targets.append(ob)
					ob.marker.no_depth_test=false
					ob.marker.visibility_range_end=26
		return
	lighting()
	shops()
	furnish()
	preload("res://scripts/mall.gd").new().build(self)

# Ground floor is below the original food court. Probe the actual slab or ramp.
func surface_y(p:Vector3):
	var q=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.13,p-Vector3.UP*18,1)
	var hit=get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if hit else -6.4
func lighting():
	sun=DirectionalLight3D.new()
	sun.name="Sun"
	env=Environment.new()
	var we=WorldEnvironment.new()
	we.name="Lighting"
	we.environment=env
	add_child(we)
	env.background_mode=Environment.BG_SKY
	var sky_mat=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("4f8fd8")
	sky_mat.sky_horizon_color=Color("cfe5f3")
	sky_mat.ground_horizon_color=Color("d8e8ef")
	sky_mat.ground_bottom_color=Color("6f8f62")
	sky_mat.sky_curve=.11
	sky_mat.sun_angle_max=18
	env.sky=Sky.new()
	env.sky.sky_material=sky_mat
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_light_color=Color("cfe0ee")
	env.fog_density=.55
	env.fog_depth_begin=140
	env.fog_depth_end=1100
	env.fog_depth_curve=1.3
	env.fog_sky_affect=0.0
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffeaf2")
	env.ambient_light_energy=0.42
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.adjustment_enabled=true
	env.adjustment_saturation=1.32
	env.adjustment_contrast=1.105
	env.glow_hdr_threshold=1.08
	env.ssr_max_steps=20
	env.ssr_depth_tolerance=.22
	env.sdfgi_cascades=4
	env.sdfgi_read_sky_light=false
	env.sdfgi_min_cell_size=.41
	env.sdfgi_energy=.65
	env.volumetric_fog_density=.0
	env.volumetric_fog_length=52.0
	env.tonemap_exposure=.93
	env.tonemap_white=6.5
	env.ssao_enabled=true
	env.ssao_radius=1.06
	env.ssao_intensity=2.2
	env.ssao_power=1.6
	sun.rotation_degrees=Vector3(-62,-32,0)
	sun.light_color=Color("fff0d6")
	sun.light_energy=1.08
	sun.shadow_enabled=true
	sun.light_angular_distance=1.1
	sun.directional_shadow_max_distance=36
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_opacity=.97
	sun.shadow_blur=1.38
	sun.shadow_normal_bias=.68
	add_child(sun)
	for x in [-8,0,8]:
		for z in [-9,0,9]: lamp(Vector3(x,4.6,z),"ffe8c8",3.6,8.5)

func lamp(p,c,en,r,cast=false):
	var l=OmniLight3D.new()
	# Lights marked "cast" get real shadows on Medium and High quality (see main.apply).
	l.set_meta("cast",cast)
	l.shadow_normal_bias=1.2
	l.shadow_bias=.06
	l.position=p
	l.light_energy=en*.885
	l.light_color=Color(c)
	l.omni_range=r
	l.omni_attenuation=1.35
	l.light_specular=.358
	l.distance_fade_enabled=true
	l.distance_fade_begin=18
	l.distance_fade_length=7
	lights.append(l)
	add_child(l)

# A cone light: shop spots that throw a real pool of light on the floor or a wall.
func spot(p,dir,c,en,r,ang,cast=false):
	var l=SpotLight3D.new()
	l.set_meta("cast",cast)
	l.shadow_normal_bias=1.0
	l.shadow_bias=.04
	l.position=p
	l.light_energy=en
	l.light_color=Color(c)
	l.spot_range=r
	l.spot_angle=ang
	l.spot_attenuation=.85
	l.spot_angle_attenuation=.62
	l.light_specular=.3
	l.distance_fade_enabled=true
	l.distance_fade_begin=14
	l.distance_fade_length=8
	add_child(l)
	var aim=dir.normalized()
	var up=Vector3.FORWARD if absf(aim.y)>.95 else Vector3.UP
	l.look_at(p+aim,up)
	lights.append(l)

func material(c,lit=false):
	var key=c+str(lit)
	if not materials.has(key):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c)
		m.roughness=.43
		m.albedo_texture=preload("res://assets/glaze/vinyl.png")
		m.uv1_triplanar=true
		m.uv1_world_triplanar=true
		if lit:
			m.emission_enabled=true
			m.emission=Color(c)
			m.emission_energy_multiplier=1.35
		materials[key]=m
	return materials[key]

func mesh(parent,m,pos,rot=0.0,sz=1.0):
	var v=MeshInstance3D.new()
	v.mesh=m
	parent.add_child(v)
	v.position=pos
	v.rotation.y=rot
	v.scale=Vector3.ONE*sz
	collection.skin(v,m)
	return v

func solid(parent,p,dims):
	var b=StaticBody3D.new()
	parent.add_child(b)
	b.position=p
	collider(b,dims)
	return b

func collider(b,dims):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=dims
	b.add_child(col)
	return col

func rounded(d,r):
	var key=str(d)+str(r)
	if shapes.has(key): return shapes[key]
	var raw=BoxMesh.new()
	raw.size=d
	if r<=0:
		shapes[key]=raw
		return raw
	raw.subdivide_depth=5
	raw.subdivide_width=5
	raw.subdivide_height=5
	var arr=raw.get_mesh_arrays()
	var pts=arr[Mesh.ARRAY_VERTEX]
	var norms=arr[Mesh.ARRAY_NORMAL]
	var inner=d/2.0-Vector3.ONE*minf(r,minf(d.x,minf(d.z,d.y))*.48)
	for i in pts.size():
		var a=pts[i]
		for k in 3:
			var band=roundi(absf(a[k])*6./d[k])
			if band==2:a[k]=signf(a[k])*inner[k]
			elif band==1:a[k]=signf(a[k])*inner[k]*.5
		var q=a.clamp(-inner,inner)
		var diff=a-q
		if diff.length_squared()>.0000001:
			norms[i]=diff.normalized()
			pts[i]=q+norms[i]*(d.x*.5-inner.x)
	arr[Mesh.ARRAY_VERTEX]=pts
	arr[Mesh.ARRAY_NORMAL]=norms
	var final=ArrayMesh.new()
	final.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	shapes[key]=final
	return final

func box(parent,p,d,c,r=.055,collision=false,lit=false):
	var v=mesh(parent,rounded(d,r),p)
	v.material_override=material(c,lit)
	if collision: solid(parent,p,d)
	if lit: v.cast_shadow=0
	return v

func disc(p,w,d,c,y=.011):
	var m=CylinderMesh.new()
	m.height=.01
	m.top_radius=w/2.0
	m.bottom_radius=w/2.0
	var obj=mesh(self,m,p+Vector3.UP*y)
	obj.scale.z=d/w
	obj.material_override=material(c)
	obj.cast_shadow=0
	return obj

func shade(w,d):
	var plane=PlaneMesh.new()
	plane.size=Vector2(w,d)
	var v=mesh(self,plane,Vector3.ZERO)
	v.material_override=shadow_mat
	v.visibility_range_end=23
	v.cast_shadow=0
	return v

func label(parent,p,txt,h,c="ffffff",outline=0):
	var t=Label3D.new()
	t.text=txt
	t.font=font
	t.font_size=84
	t.pixel_size=h/84.0
	t.outline_size=outline
	t.outline_modulate=Color(INK)
	t.modulate=Color(c)
	t.position=p
	t.double_sided=false
	t.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(t)
	return t

func fixed(id,p,rot=0.0,sz=1.0,dim=Vector3.ZERO,parent=self):
	var v=mesh(parent,models[id],p,rot,sz)
	v.material_override=toy
	var b=null
	var shadow=null
	if dim!=Vector3.ZERO:
		b=solid(parent,p+Vector3.UP*dim.y*.5,dim)
		b.rotation.y=rot
		shadow=shade(dim.x*1.72,dim.z*1.72)
		shadow.global_position=parent.to_global(p)+Vector3.UP*.012
		shadow.rotation.y=b.global_rotation.y
	enlist(id,v,[b,shadow])
	return v

# Free-standing decor (plants, vending machines, benches) is checked once the layout is
# complete: a plant that would sit inside another piece of furniture is removed.
const DECOR=["Plant","PlantTall","Vend","Bin","Bench","Sofa"]
var decor=[]
func enlist(id,v,extra=[]):
	if id not in DECOR or not v.is_inside_tree():return
	var box=v.global_transform*v.get_aabb()
	decor.append({"id":id,"node":v,"extra":extra,"pos":box.get_center(),"low":box.position.y,
		"radius":maxf(box.size.x,box.size.z)*.5,"gone":false})
func declutter():
	var removed=0
	for a in decor:
		if a.gone or a.id not in ["Plant","PlantTall"] or not is_instance_valid(a.node):continue
		for b in decor:
			if b==a or b.gone or absf(a.low-b.low)>1.2:continue
			var flat=Vector2(a.pos.x-b.pos.x,a.pos.z-b.pos.z).length()
			if flat<(a.radius+b.radius)*.88:
				a.gone=true
				removed+=1
				a.node.queue_free()
				for e in a.extra:
					if e and is_instance_valid(e):e.queue_free()
				break
	decor.clear()
	return removed

func movable(id,p,mass,sz=1.0,rot=0.0,title="",mission=false):
	var ob=preload("res://scripts/prop.gd").new()
	sz*=collection.GROW.get(id,1.0)
	var a=models[id].get_aabb()
	# Hand-sized wares read as specks next to the chunky cast: everything small is a size up.
	var big=maxf(a.size.x,maxf(a.size.y,a.size.z))*sz
	if big<.9:sz*=lerpf(1.3,1.1,clampf((big-.3)/.6,0.,1.))
	var dims=a.size*sz
	if id=="Cola":dims.y=.92*sz
	if id=="Burger":dims.x=sz;dims.z=sz
	if id=="Tray":dims.y=.105
	if id=="Mop":dims.y=1.24
	ob.mass=mass
	ob.key=id
	ob.title=title if title!="" else {"Cart":"Cărucior","Box":"Colet","Tray":"Tavă","Cola":"Suc","Burger":"Burger","Pizza":"Cutie de pizza","Bag":"Pungă","Mop":"Cărucior de curățenie","Desk1":"Masă","Fries":"Cartofi","Latte":"Cafea","Wet":"Atenție, aluneci!"}.get(id,"Scaun")
	ob.quest=mission
	ob.dims=dims
	ob.home=Transform3D(Basis(Vector3.UP,rot),p+Vector3.UP*(dims.y*.5+.025))
	ob.transform=ob.home
	collider(ob,dims)
	mesh(ob,models[id],Vector3.DOWN*(dims.y*.5+a.position.y*sz),0,sz).material_override=toy
	ob.shade=shade(dims.x*1.65,dims.z*1.65)
	add_child(ob)
	props.append(ob)
	if mission:
		targets.append(ob)
		var hint=label(ob,Vector3.ZERO,"◆  "+title.to_upper(),.215,"fff073",24)
		hint.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		hint.no_depth_test=true
		hint.fixed_size=false
		hint.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		ob.marker=hint
	return ob

func group_at(p,angle):
	var node=Node3D.new()
	add_child(node)
	node.position=p
	node.rotation.y=angle
	return node

func shops():
	delivery=group_at(pad,0)
	delivery.name="Delivery"
	box(delivery,Vector3(0,.56,0),Vector3(4.1,1.12,1.43),SEA,.16,true)
	box(delivery,Vector3(0,1.14,0),Vector3(4.27,.189,1.6),GOLD,.087,true)
	box(delivery,Vector3(0,1.236,0),Vector3(4.02,.04,1.37),MINT,.018,false,true)
	for s in [-1,1]:
		label(delivery,Vector3(0,.587,s*.739),"★   RIDICARE   ★",.361).rotation.y=PI if s==-1 else 0
		box(delivery,Vector3(0,.019,s*1.41),Vector3(4.73,.029,1.14),MINT,.014)
		for x in [-1.75,-.9,0,.9,1.75]:
			for a in [-1,1]:box(delivery,Vector3(x+a*.099,.036,s*1.41),Vector3(.307,.013,.081),IVORY,0,false,true).rotation.y=-a*s*.58
		box(delivery,Vector3(1.55*s,4.96,0),Vector3(.042,2.5,.042),INK)
	box(delivery,Vector3(0,3.49,0),Vector3(4.56,.914,.269),SEA,.132)
	for s in [-1,1]:label(delivery,Vector3(0,3.49,s*.156),"★   POFTĂ BUNĂ   ★",.408,"fff27a").rotation.y=PI if s==-1 else 0
	lamp(pad+Vector3(0,2.8,1.89),"8bfff6",1.7,4.3)

func furnish():
	for s in [-1,1]:
		for z in [-6.4,0,6.6]:
			var p=Vector3(6.7*s,0,z)
			var k=int(z==0)
			fixed("Desk"+str(k),p,0,1,Vector3(1.47,.949,1.44 if k==0 else 1.05))
			for j in [-1,1]:
				movable("Chair"+str((int(abs(z))+j+2+int(s))%3),p+Vector3(0,0,j*1.36),3.7,1,PI*.5*(1+j)+s*.17)
			fixed("Plate",p+Vector3(-.34,.953,0))
			fixed("Slice" if s==1 else "Burger",p+Vector3(-.34,1.029,-.124),0,.41)
			movable("Cola" if s==1 else "Latte",p+Vector3(.344,.961,.249),.32,.44)
			movable("Tray",p+Vector3(.211,.956,-.25),.8,.812)
		fixed("Sofa",Vector3(5.4*s,0,13.43),PI,1,Vector3(2.84,1.24,1))
		fixed("Bench",Vector3(12.81*s,0,8.05),-s*PI/2,1,Vector3(2.84,1.24,1))
		for z in [-11,11]:
			fixed("Vend",Vector3(13.45*s,0,z),-s*PI/2,1,Vector3(1.4,2.46,1.21))
			fixed("Bin",Vector3(12.94*s,0,z+1.23),0,1,Vector3(.75,1,.75))
		for p in [Vector3(8*s,0,13.55),Vector3(12.98*s,0,6),Vector3(12.98*s,0,-6.8),Vector3(9.46*s,0,8.86)]:fixed("Plant",p,0,1.3,Vector3(.91,2,.91))
	puddle=Vector3(10,0,9.95)
	disc(puddle,1.55,1.04,"61d9e7").name="Puddle"
	movable("Mop",puddle+Vector3(.85,0,0),9.2,1,.42)
	movable("Wet",puddle+Vector3(-.72,0,0),.8)
	for z in [16.4,20.8,25.2,28.8]:
		for x in [-9.1,-4.88,0,4.88,9.1]:
			if absf(x)>8 and z>25:continue
			if x==0 and z<21:continue
			var pos=Vector3(x,0,z)
			movable("Desk1" if x!=0 else "Desk0",pos,14.7,1,0,"Masă")
			for t in [-1,1]:
				movable("Chair"+str((int(z)+t)%3),pos+Vector3(t*1.42,0,0),3.7,1,-t*PI*.5,"Scaun")
			if int(z+x)%2==0:
				movable("Plate",pos+Vector3(-.39,.95,.05),.41,1,0,"Farfurie")
				movable("Taco" if z>22 else "Croissant",pos+Vector3(-.39,1.046,.05),.41,.84,0,"Gustare")
				movable("CoffeeCup",pos+Vector3(.39,.96,-.13),.35,1,0,"Cafea")
	for i in 3:
		movable(["Burger","Pizza","Cola"][i],pad+Vector3((i-1)*1.23,1.26,0),1.0,.86,0,["Burger","Pizza","Suc"][i])
