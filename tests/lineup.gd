extends SceneTree
# Renders every kit model next to the Tripo model that replaces it, inside the kit's box.
# godot --path . -s res://tests/lineup.gd -- <out.png> [front|side]   (needs a GPU, not --headless)
var frames=0
var out="user://lineup.png"

func _init():
	var args=OS.get_cmdline_user_args()
	if args.size()>0:out=args[0]
	var side=args.has("side")
	var models={}
	for f in ["res://assets/Retail.glb","res://assets/Market.glb","res://assets/Workshop.glb","res://assets/Night.glb"]:
		var s=load(f).instantiate()
		for m in s.find_children("*","MeshInstance3D",true,false):models[m.name]=m.mesh
		s.free()
	var col=preload("res://scripts/collection.gd").new()
	col.setup(models)
	var root3=Node3D.new()
	get_root().add_child(root3)
	var old_mat=ShaderMaterial.new()
	old_mat.shader=preload("res://assets/sorbet.gdshader")
	old_mat.set_shader_parameter("grain",preload("res://assets/glaze/vinyl_nr.png"))
	# only=StemA,StemB limits the sheet; one kit key per Tripo model.
	var only=[]
	for a in args:
		if a.begins_with("only="):only=a.substr(5).split(",")
	var keys=[]
	var stems={}
	var all=col.tripo.keys()
	all.sort()
	for key in all:
		for stem in col.tripo[key]:
			if stems.has(stem) or not col.tripo_index.has(stem) or (not only.is_empty() and not stem in Array(only)):continue
			stems[stem]=true
			keys.append([key,stem])
	var x=0.0
	var row_w=0.0
	var z=0.0
	var max_w=14.0
	var box_mat=StandardMaterial3D.new()
	box_mat.albedo_color=Color(1,.2,.4)
	box_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for entry in keys:
		var key=entry[0]
		var stem=entry[1]
		if not models.has(key):continue
		var a=models[key].get_aabb()
		var w=a.size.x
		if x+w*2+.6>max_w:
			x=0.0
			z-=row_w+1.4
			row_w=0.0
		row_w=maxf(row_w,maxf(a.size.y,a.size.z))
		var old=MeshInstance3D.new()
		old.mesh=models[key]
		if key.begins_with("T_"):old.visible=false
		old.material_override=old_mat
		old.position=Vector3(x-a.position.x,0,z)
		root3.add_child(old)
		var pair=col.snug(models[key],col.tripo_index[stem],col.TRIPO_TURN.get(stem,-1),stem in col.LOOSE,col.STRETCH.get(stem,1.0),col.LONG.get(stem,1.0),stem in col.FILL)
		var nw=MeshInstance3D.new()
		nw.mesh=pair[0]
		var mat=old_mat.duplicate()
		mat.set_shader_parameter("original",load(col.sources[col.library.find(pair[0])]+".png"))
		mat.set_shader_parameter("tripo",true)
		nw.material_override=mat
		nw.transform=Transform3D(Basis.IDENTITY,Vector3(x+w+.3-a.position.x,0,z))*pair[1]
		root3.add_child(nw)
		# Kit box outline around the new model.
		var im=ImmediateMesh.new()
		im.surface_begin(Mesh.PRIMITIVE_LINES,box_mat)
		var o=Vector3(x+w+.3-a.position.x,0,z)+a.position
		var c=[o,o+Vector3(a.size.x,0,0),o+Vector3(a.size.x,0,a.size.z),o+Vector3(0,0,a.size.z)]
		for i in 4:
			for dy in [0.0,a.size.y]:
				im.surface_add_vertex(c[i]+Vector3.UP*dy);im.surface_add_vertex(c[(i+1)%4]+Vector3.UP*dy)
			im.surface_add_vertex(c[i]);im.surface_add_vertex(c[i]+Vector3.UP*a.size.y)
		im.surface_end()
		var box=MeshInstance3D.new()
		box.mesh=im
		root3.add_child(box)
		var label=Label3D.new()
		label.text=key+" > "+stem
		label.pixel_size=.004
		label.position=Vector3(x+w*.5,-.25,z+.6)
		label.rotation.x=-.5
		root3.add_child(label)
		x+=w*2+1.0
	var sun=DirectionalLight3D.new()
	sun.rotation=Vector3(-.8,.5,0)
	root3.add_child(sun)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color(.16,.16,.22)
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color(.75,.75,.8)
	env.environment.tonemap_mode=Environment.TONE_MAPPER_ACES
	root3.add_child(env)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var depth=-z+row_w+2
	cam.size=maxf(max_w*.6,depth*1.1+2)
	if side:
		cam.position=Vector3(max_w*.5+40,3,z*.5)
		cam.rotation=Vector3(-.05,PI*.5,0)
	else:
		cam.position=Vector3(max_w*.5,12,24+z*.5)
		cam.rotation=Vector3(-.42,0,0)
	root3.add_child(cam)
	cam.current=true
	get_root().size=Vector2i(2400,1600)
	process_frame.connect(func():
		frames+=1
		if frames==20:
			get_root().get_texture().get_image().save_png(out)
			quit())
