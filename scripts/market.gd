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
var toy=StandardMaterial3D.new()
var materials={}
var shapes={}
var props=[]
var targets=[]
var lights=[]
var sun:DirectionalLight3D
var env:Environment
var font=SystemFont.new()
var puddle=Vector3(4,0,3.8)
var pad=Vector3(0,0,-5.7)
var delivery
var shadow_mat=StandardMaterial3D.new()

func _ready():
	font.font_names=["Arial Black","Segoe UI Black","Arial"]
	font.font_weight=900
	var library=preload("res://assets/Market.glb").instantiate()
	toy.vertex_color_use_as_albedo=true
	toy.vertex_color_is_srgb=false
	toy.roughness=.66
	for obj in library.get_children():
		models[obj.name]=obj.mesh

	library.free()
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
				if ob.quest:targets.append(ob)
		return
	lighting()
	architecture()
	shops()
	furnish()

func lighting():
	sun=DirectionalLight3D.new()
	sun.name="Sun"
	env=Environment.new()
	var we=WorldEnvironment.new()
	we.name="Lighting"
	we.environment=env
	add_child(we)
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("6574a9")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffeaf2")
	env.ambient_light_energy=0.52
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.02
	env.tonemap_white=4
	env.ssao_enabled=true
	env.ssao_radius=0.63
	env.ssao_intensity=2.3
	env.ssao_power=1.6
	sun.rotation_degrees=Vector3(-62,-32,0)
	sun.light_color=Color("fff0d6")
	sun.light_energy=1.08
	sun.shadow_enabled=true
	sun.light_angular_distance=1.1
	sun.directional_shadow_max_distance=36
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_opacity=.78
	add_child(sun)
	for x in [-8,0,8]:
		for z in [-9,0,9]: lamp(Vector3(x,4.6,z),"ffe8c8",3.6,8.5)

func lamp(p,c,en,r):
	var l=OmniLight3D.new()
	l.position=p
	l.light_energy=en
	l.light_color=Color(c)
	l.omni_range=r
	l.omni_attenuation=1.35
	l.light_specular=.22
	lights.append(l)
	add_child(l)

func material(c,lit=false):
	var key=c+str(lit)
	if not materials.has(key):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c)
		m.roughness=.69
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
	raw.subdivide_depth=3
	raw.subdivide_width=3
	raw.subdivide_height=3
	var arr=raw.get_mesh_arrays()
	var pts=arr[Mesh.ARRAY_VERTEX]
	var norms=arr[Mesh.ARRAY_NORMAL]
	var inner=d/2.0-Vector3.ONE*minf(r,minf(d.x,minf(d.z,d.y))*.48)
	for i in pts.size():
		var a=pts[i]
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
	if dim!=Vector3.ZERO:
		var b=solid(parent,p+Vector3.UP*dim.y*.5,dim)
		b.rotation.y=rot
		var shadow=shade(dim.x*1.72,dim.z*1.72)
		shadow.global_position=parent.to_global(p)+Vector3.UP*.012
		shadow.rotation.y=b.global_rotation.y
	return v

func movable(id,p,mass,sz=1.0,rot=0.0,title="",mission=false):
	var ob=preload("res://scripts/prop.gd").new()
	var a=models[id].get_aabb()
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

func architecture():
	var floor_tile=box(self,Vector3(0,-.2,0),Vector3(30,.4,30),IVORY,0,true)
	var tile=ShaderMaterial.new()
	tile.shader=preload("res://assets/tiles.gdshader")
	floor_tile.material_override=tile
	box(self,Vector3(0,6.42,0),Vector3(30,.35,30),IVORY,0,true).cast_shadow=0
	for i in range(-4,5):
		box(self,Vector3(i*3,6.23,0),Vector3(.07,.08,30),"d6b894",0).cast_shadow=0
		box(self,Vector3(0,6.23,i*3),Vector3(30,.08,.07),"d6b894",0).cast_shadow=0
		for j in [-3,-1,1,3]:
			box(self,Vector3(i*3,6.19,j*3),Vector3(1.95,.055,.38),"ffedc8",.02,false,true)
	for i in range(4):
		var g=group_at(Vector3.ZERO,i*PI*.5)
		box(g,Vector3(0,3,-15.19),Vector3(30,6.5,.4),IVORY,0,true)
		box(g,Vector3(0,.35,-14.9),Vector3(30,.7,.21),SEA)
		box(g,Vector3(0,5.92,-14.79),Vector3(30,.55,.44),OAK)
		for j in range(-4,5):
			var x=j*3.22
			box(g,Vector3(x,3,-14.88),Vector3(3.21,4.87,.18),INK)
			box(g,Vector3(x,3.04,-14.754),Vector3(3.04,4.63,.085),"466499")
			for k in range(4):
				var high=.85+fposmod((k*3+j*5)*.732,1.35)
				box(g,Vector3(x-1.11+k*.728,.74+.5*high,-14.68),Vector3(.689,high,.09),"303c6a",.025)
				for m in range(2):
					box(g,Vector3(x-1.11+k*.728,.58+high-.31*m,-14.61),Vector3(.38,.115,.045),GOLD if (k+j+m)%3==0 else "6891bf",0)
			box(g,Vector3(x+.73,3.82,-14.667),Vector3(.29,2.44,.038),"6989ba",0).rotation.z=-.42
			box(g,Vector3(x+.31,3.82,-14.667),Vector3(.084,2.44,.038),"6989ba",0).rotation.z=-.42
			box(g,Vector3(x,3,-14.598),Vector3(3.2,.085,.081),INK,0)
		box(g,Vector3(0,1.04,-14.39),Vector3(29.8,.082,.11),OAK,.039)
		for x in range(-14,15,2):box(g,Vector3(x,.54,-14.39),Vector3(.061,1.08,.061),INK)
	for x in [-9.55,9.55]:
		for z in [-9,7.8]:
			for spec in [[.36,.72,1.21,SEA],[.765,.14,1.27,GOLD],[3.3,5.05,.994,IVORY],[5.75,.59,1.35,OAK],[6.095,.22,1.65,MINT]]:
				var cyl=CylinderMesh.new()
				cyl.height=spec[1]
				cyl.top_radius=spec[2]*.5
				cyl.bottom_radius=spec[2]*.5
				mesh(self,cyl,Vector3(x,spec[0],z)).material_override=material(spec[3])
			solid(self,Vector3(x,3,z),Vector3(1.03,6,1.03))
	for x in [-7.8,0,7.8]:
		for z in [-7,1,9]:
			if x==0 and z!=9:continue
			fixed("Lamp",Vector3(x,4.19,z))
			box(self,Vector3(x,4.16,z),Vector3(.54,.045,.54),IVORY,.02,false,true)
	var exit=group_at(Vector3(0,0,14.24),PI)
	box(exit,Vector3(0,2,0),Vector3(6,4,.4),SEA,.1,true)
	for x in [-1.22,1.22]:
		box(exit,Vector3(x,1.72,.23),Vector3(2.36,3.44,.16),"6aaac4")
		box(exit,Vector3(x,1.31,.351),Vector3(2.31,.196,.1),IVORY)
		box(exit,Vector3(x,2.77,.356),Vector3(2.31,.094,.1),IVORY)
	box(exit,Vector3(0,4,.25),Vector3(6.6,.94,.52),INK)
	label(exit,Vector3(0,4,.542),"IEȘIRE   /   BRAȘOV   ↑",.4)
	label(exit,Vector3(0,2,.52),"ÎNCHIS  •  22:00",.325,"ffdc66",12)
	for x in [-10,10]:
		var board=group_at(Vector3(x,0,14.13),PI)
		box(board,Vector3(0,2.87,0),Vector3(3.85,4.43,.22),RED if x<0 else SEA,.1,true)
		label(board,Vector3(0,4.5,.15),"OFERTA NOPȚII" if x<0 else "CAFÉ  NONSTOP",.292)
		fixed("Burger" if x<0 else "Latte",Vector3(0,2,.142),0,2,Vector3.ZERO,board)
		label(board,Vector3(0,1.32,.161),"1 + 1 = SOMN" if x<0 else "ÎNCHIS DE LA 8",.302,"ffe277")

func shop(p,angle,title,c,accent,dish,menu):
	var g=group_at(p,angle)
	box(g,Vector3(0,2.86,-1.69),Vector3(9.3,5.72,.26),c,.1,true)
	box(g,Vector3(0,2,-1.5),Vector3(8.8,3.8,.15),accent)
	for side in [-1,1]:
		box(g,Vector3(4.44*side,2.3,-.08),Vector3(.57,4.6,3.39),c,.12,true)
		box(g,Vector3(4.44*side,2.3,1.65),Vector3(.185,4.6,.12),accent,.05,false,true)
		fixed("Counter",Vector3(side*2,0,1),0,1,Vector3(4,1.28,1.25),g)
		fixed("Till",Vector3(side*2.7,1.281,1),0,1,Vector3.ZERO,g)
		fixed("Shelf",Vector3(side*2.4,0,-1.17),0,.87,Vector3.ZERO,g)
		for j in range(3): fixed(dish,Vector3(side*(.75+j*.58),1.284,1.1),0,.42,Vector3.ZERO,g)
	box(g,Vector3(0,4.865,.14),Vector3(9.69,1.55,3.82),c,.176,true)
	box(g,Vector3(0,5.674,.14),Vector3(9.75,.124,3.89),accent,.055)
	for j in range(17):
		var v=box(g,Vector3((j-8)*.546,4.04,2),Vector3(.547,.28,.675),accent if j%2==0 else IVORY,.084)
		v.rotation.x=.25
	label(g,Vector3(.53,4.91,2.09),title,.64,"fff6ce",9)
	fixed(dish,Vector3(-3.59,4.321,2.245),0,1.33 if dish!="Latte" else 1.18,Vector3.ZERO,g)
	for j in range(3):
		var x=(j-1)*2.65
		box(g,Vector3(x,2.917,-.95),Vector3(2.53,1.353,.181),INK,.075)
		label(g,Vector3(x,3.26,-.826),menu[j],.188,"ffe890")
		label(g,Vector3(x+.51,2.72,-.818),str(12+j*4)+" lei",.212)
		fixed([dish,"Fries","Cola"][j],Vector3(x-.49,2.377,-.753),0,.647,Vector3.ZERO,g)
	lamp(g.to_global(Vector3(0,3.65,2.31)),"ffdfaf",4.9,6.5)
	for side in [-1,1]: fixed("Plant",Vector3(side*4.44,0,2.26),0,1,Vector3(.74,1.61,.74),g)

func shops():
	shop(Vector3(-5.27,0,-13.1),0,"BURGER BOMBA","c73237",GOLD,"Burger",["Bomba mică","Cartofi XXL","Suc la găleată"])
	shop(Vector3(5.27,0,-13.1),0,"PIZZA PANIC","14786a",RED,"Pizza",["Margherita","Extra cartofi","Limonadă"])
	shop(Vector3(-13.1,0,0),PI/2,"CAFEA CU NERVI","67385f",PINK,"Latte",["Espresso","Mic dejun","Fără cofeină"])
	shop(Vector3(13.1,0,0),-PI/2,"CARTOF SUPREM","b34523",GOLD,"Fries",["Cu usturoi","Cu brânză","Socată"])
	delivery=group_at(pad,0)
	delivery.name="Delivery"
	box(delivery,Vector3(0,.56,0),Vector3(4.1,1.12,1.43),SEA,.16,true)
	box(delivery,Vector3(0,1.14,0),Vector3(4.27,.189,1.6),GOLD,.087,true)
	box(delivery,Vector3(0,1.236,0),Vector3(4.02,.04,1.37),MINT,.018,false,true)
	for s in [-1,1]:
		label(delivery,Vector3(0,.587,s*.739),"★   LIVRARE   ★",.361).rotation.y=PI if s==-1 else 0
		box(delivery,Vector3(0,.019,s*1.41),Vector3(4.73,.029,1.14),MINT,.014)
		for x in [-1.75,-.9,0,.9,1.75]:
			for a in [-1,1]:box(delivery,Vector3(x+a*.099,.036,s*1.41),Vector3(.307,.013,.081),IVORY,0,false,true).rotation.y=-a*s*.58
		box(delivery,Vector3(1.55*s,4.96,0),Vector3(.042,2.5,.042),INK)
	box(delivery,Vector3(0,3.49,0),Vector3(4.56,.914,.269),SEA,.132)
	for s in [-1,1]:label(delivery,Vector3(0,3.49,s*.156),"↓   ADU AICI   ↓",.408,"fff27a").rotation.y=PI if s==-1 else 0
	lamp(pad+Vector3(0,2.8,1.89),"8bfff6",1.7,4.3)

func furnish():
	for s in [-1,1]:
		for z in [-6.4,0,6.6]:
			var p=Vector3(6.7*s,0,z)
			var k=int(z==0)
			fixed("Desk"+str(k),p,0,1,Vector3(1.47,.949,1.44 if k==0 else 1.05))
			for j in [-1,1]:
				movable("Chair"+str((int(abs(z))+j+2+int(s))%3),p+Vector3(0,0,j*1.151),3.7,1,PI*.5*(1+j)+s*.17)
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
	movable("Desk1",Vector3(5.6,0,10.43),19,1,-.38)
	movable("Bag",Vector3(4.3,0,11.56),1)
	movable("Bag",Vector3(-6.19,0,10.44),1.2,1.4,.32)
	movable("Cart",Vector3(-3.52,0,5.91),8.4,1,-.48)
	movable("Cart",Vector3(8.76,0,-3.18),8.4,1,-1.7)
	movable("Bag",Vector3(8.76,.564,-3.18),.8,1,.23)
	movable("Mop",Vector3(5.33,0,3.54),9.2,1,.79)
	movable("Wet",Vector3(3.35,0,4.46),1.8,1,-.521)
	disc(puddle,2.31,1.63,"61d9e7").name="Puddle"
	disc(puddle+Vector3(.59,0,-.52),1.26,.934,"61d9e7",.012)
	for i in range(3):disc(puddle+Vector3(-.55+i*.201,0,.22-i*.133),.26,.071,"d4ffff",.021)
	for i in range(3):
		for j in range(3-i):movable("Box",Vector3(-4.171+.874*j+i*.442,.748*i,-3.42),1.6)
	movable("Box",Vector3(-2.87,0,10.94),11,1.96,.28,"Colet uriaș")
	movable("Pizza",Vector3(-5.4,0,8.9),1,1,.43)
	movable("Fries",Vector3(2.43,0,6.53),.31,1.19,.175)
	movable("Tray",Vector3(-1.6,0,6.41),.8,1.12,-.38)
	movable("Burger",Vector3(-1.45,0,3.98),5.5,1.48,0,"Burger gigant",true)
	movable("Pizza",Vector3(-8.52,0,-2.36),2.1,1.48,.29,"Pizza",true)
	movable("Cola",Vector3(7.43,0,-3.61),1.25,1.61,0,"Suc XXL",true)
