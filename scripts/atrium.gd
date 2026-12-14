extends RefCounted
var m
var w
var neon=StandardMaterial3D.new()
var hoop=ShaderMaterial.new()
var slats
var satin
var oak
var plaster
var pulse
var water
var dark=StandardMaterial3D.new()
var tread=StandardMaterial3D.new()
var steel=StandardMaterial3D.new()
func surface(id,form,span,polish=0.):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/enamel.gdshader")
	mat.set_shader_parameter("coat",load("res://assets/glaze/"+id+".png"))
	mat.set_shader_parameter("grain",load("res://assets/glaze/"+id+"_nr.png"))
	mat.set_shader_parameter("profile",form)
	mat.set_shader_parameter("span",span)
	mat.set_shader_parameter("polish",polish)
	return mat
func prepare(builder):
	m=builder
	w=m.w
	m.cube=w.models["Moulding"]
	m.pillar=w.models["Enamel"]
	m.white=surface("vinyl",1,1.8)
	plaster=surface("plaster",1,2.4)
	satin=surface("vinyl",0,1.8)
	oak=surface("oak",1,2.1)
	slats=surface("slats",0,2.9)
	m.tile.set_shader_parameter("aggregate",preload("res://assets/glaze/terrazzo.png"))
	m.tile.set_shader_parameter("relief",preload("res://assets/glaze/terrazzo_nr.png"))
	m.glass=StandardMaterial3D.new()
	m.glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.glass.albedo_color=Color(.55,.852,.98,.176)
	m.glass.roughness=.08
	m.glass.metallic_specular=.8
	m.glass.metallic=.12
	m.glow=ShaderMaterial.new()
	m.glow.shader=preload("res://assets/halo.gdshader")
	hoop.shader=m.glow.shader
	hoop.set_shader_parameter("painted",false)
	hoop.set_shader_parameter("gain",2.54)
	pulse=ShaderMaterial.new()
	pulse.shader=preload("res://assets/pulse.gdshader")
	water=ShaderMaterial.new()
	water.shader=preload("res://assets/ripple.gdshader")
	water.set_shader_parameter("water",preload("res://assets/glaze/plaster_nr.png"))
	# Escalators: grooved aluminium treads and brushed steel skirts, projected in world space.
	for row in [[tread,"tread",1.25,.55,.36],[steel,"brushed",.45,.5,.3]]:
		var mat=row[0]
		mat.albedo_texture=load("res://assets/glaze/"+row[1]+".png")
		mat.uv1_triplanar=true
		mat.uv1_world_triplanar=true
		mat.uv1_scale=Vector3.ONE*row[2]
		mat.vertex_color_use_as_albedo=true
		mat.metallic=row[3]
		mat.roughness=row[4]
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	tread.normal_enabled=true
	tread.normal_texture=load("res://assets/glaze/tread_n.png")
	tread.normal_scale=.8
	neon.albedo_color=Color("fff3da")
	neon.roughness=.26
	neon.emission_enabled=true
	neon.emission=Color("ffebd4")
	neon.emission_energy_multiplier=1.22
	dark.albedo_color=Color("292340")
	dark.roughness=.27
var inks={}
# Shop names in the shop's own colour, softly lit, standing on the wall.
func ink(c):
	if not inks.has(c):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(c)
		mat.roughness=.35
		mat.emission_enabled=true
		mat.emission=Color(c)
		mat.emission_energy_multiplier=.55
		inks[c]=mat
	return inks[c]
func letters(pos,title,width,height,yaw=0.,black=false,color=""):
	var mesh=TextMesh.new()
	mesh.font=w.font
	mesh.font_size=100
	mesh.pixel_size=.01
	mesh.depth=.092
	mesh.text=title
	var a=mesh.get_aabb()
	var scale=minf(width/maxf(.05,a.size.x),height/maxf(.05,a.size.y))
	var v=w.mesh(m.g,mesh,pos,yaw,scale)
	v.position-=v.basis*a.get_center()
	v.material_override=ink(color) if color!="" else (dark if black else neon)
	v.cast_shadow=0
	v.layers=3
	v.visibility_range_end=0
	return v
func ring(p,r):
	var v=w.mesh(m.g,w.models.Orbit,p,0.,r)
	v.material_override=hoop
	v.layers=3
	v.cast_shadow=0
	v.visibility_range_end=95.
func pipe(a,b,d,c):
	var dir=a.direction_to(b)
	var x=dir.cross(Vector3.BACK if absf(dir.z)<.98 else Vector3.RIGHT).normalized()
	m.part((a+b)*.5,Vector3(d,a.distance_to(b)+.03,d),c,"Columns",Basis(x,dir,x.cross(dir)))
func arch(x,f):
	return Vector3(x,8.35+4.4*(1.-f*f),f*8.94)
func canopy():
	for j in 18:
		var t=(j-9.)/9.
		var a=arch(32.5,t)
		var b=arch(32.5,t+1./9.)
		var rise=Vector3.UP*.2
		m.line(a+rise,b+rise,.041,127.16,"9acfff",false,"Glass")
		if j%2==0:
			m.part(a+Vector3.UP*.15,Vector3(127.2,.091,.088),"445576","Roof")
	for i in 47:
		var x=-31.+i*(127./46.)
		var primary=i%2==0
		for j in 18:
			var a=arch(x,(j-9.)/9.)
			var b=arch(x,(j-8.)/9.)
			var shift=Vector3.UP*(.0 if primary else .134)
			m.line(a+shift,b+shift,.31 if primary else .085,.26 if primary else .071,"fff4e6" if primary else "45577d",false,"Ribs")
			if i in [0,46]:
				var h=(a.y+b.y)*.5-8.25
				m.part(Vector3(x,8.25+h*.5,(a.z+b.z)*.5),Vector3(.054,h,1.),"c7eaff","Glass")
		if not primary:continue
		for s in [-1,1]:
			var z=lerpf(9.,absf(m.edge(x,s)),.54)*s
			for y in [-.42,6.14]:
				for dx in [-1.22,1.22]:
					m.part(Vector3(x+dx,y,z),Vector3(.42,.083,.42),"ffedd1","Bulbs")
			m.part(Vector3(x,7.44,s*8.72),Vector3(.35,2.2,.43),"fff2dc","Roof")
			m.part(Vector3(x,8.4,s*8.76),Vector3(.66,.32,.62),"edab62","Roof")
	for x in [-22,-10,2,14,38,53,67,81,92]:
		ring(Vector3(x,7.14,0),1.69)
		for j in 3:
			var f=j*TAU/3.
			var p=Vector3(x+1.69*cos(f),7.15,1.69*sin(f))
			pipe(p,p+Vector3.UP*5.5,.024,"374365")
func landmark():
	m.group("Gradina_suspendata",26,0,-1.28)
	for row in [[2.34,6.76,3.55,"355ad1","Display"],[5.82,.73,4.52,"ffdeb3","Columns"],[5.45,.14,4.61,"db853b","Columns"],[6.22,.13,4.59,"ffd279","Columns"],[-1.11,.22,3.71,"292343","Columns"],[-1.26,.11,3.64,"ffd098","Bulbs"]]:
		m.part(Vector3.UP*row[0],Vector3(row[2],row[1],row[2]),row[3],row[4])
	ring(Vector3.UP*5.32,2.06)
	ring(Vector3.UP*8.26,2.84)
	ring(Vector3.UP*8.26,.9)
	for j in 4:
		var ang=j*PI*.5
		var b=Basis(Vector3.UP,ang)
		pipe(b*Vector3(0,6.3,1.6),b*Vector3(0,12.76,1.6),.055,"3d4968")
		letters(b*Vector3(0,2.61,1.815),"AFI",2.4,1.15,ang)
		letters(b*Vector3(0,1.72,1.82),"BRAȘOV",2.19,.385,ang)
		var ridge=[Vector2(-1.18,3.51),Vector2(-.61,4.04),Vector2(-.39,3.84),Vector2(.14,4.46),Vector2(.87,3.73),Vector2(1.16,3.51),Vector2(-1.18,3.51)]
		for i in ridge.size()-1:
			m.line(b*Vector3(ridge[i].x,ridge[i].y,1.804),b*Vector3(ridge[i+1].x,ridge[i+1].y,1.804),.064,.065,"f6fbff",false,"Light")
	m.kit("Ivy",Vector3.UP*6.28,0,1.,false)
	m.lamp(Vector3(0,-1.7,0),4.4,6.88,"b899ff")
	var fog=FogVolume.new()
	fog.size=Vector3(27,14,16)
	fog.position.y=4
	fog.material=FogMaterial.new()
	fog.material.density=.007
	fog.material.albedo=Color("ffe1af")
	m.g.add_child(fog)
func probes():
	for x in [-12,26,68]:
		var probe=ReflectionProbe.new()
		m.plan.add_child(probe)
		probe.name="Reflexii_"+str(x)
		probe.position=Vector3(x,2,0)
		probe.size=Vector3(42,19,39)
		probe.box_projection=true
		probe.cull_mask=2
		probe.max_distance=38
		probe.intensity=.57
		probe.enable_shadows=false
func basin():
	m.group("Oglinda_apei",-20.6,0,0.)
	# Aligned with the free middle strip between dining rows.
	var len_x=5.22
	m.wall(Vector3(0,.154,0),Vector3(len_x,.31,1.66),"274477")
	for s in [-1,1]:
		m.part(Vector3(0,.33,.79*s),Vector3(len_x,.128,.17),"ffe5c5","Wood")
		m.part(Vector3(0,.237,.839*s),Vector3(len_x-.06,.042,.034),"ffdc95","Light")
		m.part(Vector3(s*2.53,.33,0),Vector3(.164,.13,1.5),"ffddb8")
		m.kit("Botanic",Vector3(s*2.92,0,0),0.,.75)
	var v=w.mesh(m.g,PlaneMesh.new(),Vector3.UP*.319)
	v.mesh.size=Vector2(4.96,1.46)
	v.material_override=water
	v.cast_shadow=0

func planter(pos,angle,scale):
	# Tripo wall planters hang on the wall with their back flush to it; the rail planter is the fallback.
	var id=m.first(["T_WallPlanter","T_PlanterRail"])
	if id!="":
		var drop=.75 if id=="T_WallPlanter" else .42
		m.kit(id,pos-Vector3.UP*drop*scale,angle,scale,false)
		return
	var b=Basis(Vector3.UP,angle)
	m.part(pos-Vector3.UP*.15*scale,Vector3(2.24,.32,.54)*scale,"a35c4c","Wood",b)
	m.part(pos-Vector3.UP*.056*scale,Vector3(2.3,.085,.57)*scale,"ffb65c","Structure",b)
	m.kit("Cascade",pos,angle,scale,false)
func gallery_garden():
	m.group("Jardiniere")
	for side in [-1,1]:
		var rot=PI if side>0 else 0.
		# Rail planters sit on top of the balcony rails; nothing hangs in mid air.
		if not m.ready("T_PlanterRail"):
			for x in [-24,-13,1,13,35,55,77]:
				planter(Vector3(x,6.11,side*8.89),rot,1.23)
func rail_planter(pos,top,angle,scale):
	if m.ready("T_PlanterRail"):m.kit("T_PlanterRail",top,angle,scale*.8,false)
	else:planter(pos,angle,scale)
func boutique(shop):
	var clothing=shop.kind in ["femme","premium","street","color"]
	var living=shop.kind in ["beauty","home","furniture","jewelry","books","cafe","bakery"]
	var far_d=shop.d
	var golden="ffc174" if living else "ffd1cd"
	if clothing or living:
		for side in [-1,1]:
			var x=side*(shop.e-.52)
			var angle=-side*PI*.5-atan2(shop.drift,far_d)
			var b=Basis(Vector3.UP,angle)
			if m.first(["T_WallPlanter","T_PlanterRail"])!="":
				# High on the side walls: a row of wall planters, alternating with the round ones.
				for j in 3:
					var q=shop.at(x,(.24+.24*j)*far_d,4.1)
					if j==1 and m.ready("T_WallPlanterRound"):m.kit("T_WallPlanterRound",q-Vector3.UP*1.3,angle,1.3,false)
					else:planter(q,angle,.8)
				continue
			for j in 3:
				var p=shop.at(x,(.24+.24*j)*far_d,3.8)
				m.part(p,Vector3(2.33,.185,.51),golden,"Wood",b)
				m.part(p+b*Vector3(0,-.106,.151),Vector3(2.16,.037,.113),"ffe399","Light",b)
				if j!=1:planter(p+Vector3.UP*.31,angle,.74)
				else:
					for k in [-1,1]:
						m.part(p+b*Vector3(k*.967,-.64,0),Vector3(.126,1.26,.17),golden,"Wood",b)
					var origin=p+b*Vector3(0,-.69,.06)
					m.part(origin,Vector3(1.69,1.04,.15),"9b5686" if clothing else "54334a","Structure",b)
					if clothing:
						var rail=[Vector2(-.61,-.19),Vector2(.61,-.19),Vector2(0,.1),Vector2(-.61,-.19)]
						for i in 3:
							var a=rail[i]
							var c=rail[i+1]
							m.line(origin+b*Vector3(a.x,a.y,.113),origin+b*Vector3(c.x,c.y,.113),.044,.045,"ffe5aa",false,"Light")
						for i in 10:
							var a=i*.49
							var c=a+.49
							m.line(origin+b*Vector3(.102*sin(a),.25-.124*cos(a),.113),origin+b*Vector3(.102*sin(c),.25-.124*cos(c),.113),.044,.045,"ffebc5",false,"Light")
					else:letters(origin+b*Vector3(0,0,.112),"NOU",1.24,.42,angle)
		for side in [-1,1]:
			planter(shop.at(side*shop.hw*.67,far_d-.62,4.35),0,.87)
	if shop.kind in ["electronics","tech","phone","arcade","sport"]:
		for side in [-1,1]:
			for i in 3:
				var z=far_d*(.17+.28*i)
				var x=side*(shop.e-.274)
				var span=far_d*.114
				m.line(shop.at(x,z-span,3.27),shop.at(x,z,3.68),.086,.1,shop.acc,false,"Light")
				m.line(shop.at(x,z,3.68),shop.at(x,z+span,3.27),.086,.1,shop.acc,false,"Light")
