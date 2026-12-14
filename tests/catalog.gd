extends SceneTree
func _initialize():run.call_deferred()
func run():
	var scene=Node3D.new()
	root.add_child(scene)
	var cam=Camera3D.new()
	scene.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=8.67
	cam.position=Vector3(0,0,9)
	var sun=DirectionalLight3D.new()
	scene.add_child(sun)
	sun.rotation_degrees=Vector3(-39,-28,0)
	var w=WorldEnvironment.new()
	w.environment=Environment.new()
	w.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	w.environment.ambient_light_color=Color.WHITE
	w.environment.ambient_light_energy=.7
	scene.add_child(w)
	var mat=ShaderMaterial.new()
	mat.shader=load("res://assets/sorbet.gdshader")
	mat.set_shader_parameter("grain",load("res://assets/glaze/vinyl_nr.png"))
	var i=0
	for file in DirAccess.get_files_at("res://assets/stock"):
		if not file.ends_with(".glb"):continue
		var b=load("res://assets/stock/"+file).instantiate()
		var path="res://assets/stock/"+file.get_basename()
		if ResourceLoader.exists("res://assets/stock/detail/"+file):
			b.free()
			path="res://assets/stock/detail/"+file.get_basename()
			b=load(path+".glb").instantiate()
		var o=b.get_child(0)
		b.remove_child(o)
		b.free()
		scene.add_child(o)
		o.material_override=mat.duplicate()
		if ResourceLoader.exists(path+".jpg"):
			o.material_override.set_shader_parameter("original",load(path+".jpg"))
			o.material_override.set_shader_parameter("tripo",true)
		var a=o.mesh.get_aabb()
		o.position=Vector3((i%8-3.5)*1.48,(3-i/8)*1.22-a.size.y*.5+.09,0)
		o.rotation.x=.18
		var l=Label3D.new()
		l.font_size=24
		l.pixel_size=.005
		l.text=file.left(-4)
		l.position=Vector3(o.position.x,(3-i/8)*1.22-.53,.7)
		scene.add_child(l)
		print(i," ",file," ",a.size)
		i+=1
	for j in 9:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("AFI_TEST_DIR")+"/Stock.png")
	quit()
