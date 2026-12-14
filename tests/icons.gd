extends SceneTree
func _initialize():run.call_deferred()
func run():
	var vp=SubViewport.new()
	vp.size=Vector2i(192,192)
	vp.transparent_bg=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	vp.msaa_3d=Viewport.MSAA_4X
	root.add_child(vp)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(cam)
	cam.position=Vector3(2,2.5,5)
	cam.look_at(Vector3.ZERO)
	for i in 3:
		var light=DirectionalLight3D.new()
		light.rotation_degrees=[Vector3(-37,30,0),Vector3(-42,160,0),Vector3(10,-36,0)][i]
		light.light_energy=[1.49,1.3,.65][i]
		vp.add_child(light)
	var v=MeshInstance3D.new()
	vp.add_child(v)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	v.material_override=mat
	var data=preload("res://scripts/items.gd").new()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/icons"))
	for scene in ["Market","Retail","Night"]:
		var lib=load("res://assets/"+scene+".glb").instantiate()
		for o in lib.get_children():
			var id=str(o.name)
			if not id in data.INFO:continue
			v.mesh=o.mesh
			var a=o.mesh.get_aabb()
			v.rotation.z=.62 if id in ["Bonker","Baton"] else 0
			v.position=-(v.basis*a.get_center())
			cam.size=a.size[a.size.max_axis_index()]*1.3
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("res://assets/icons/"+id+".png")
		lib.free()
	quit()
