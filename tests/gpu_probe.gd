extends SceneTree
# GPU cost per rendering feature at a few views: builds the mall, then times the frame on the
# GPU with each feature switched off in turn.
# godot --path . --resolution 1920x1080 -s res://tests/gpu_probe.gd
const L=preload("res://scripts/afi/layout.gd")
const VIEWS={
	"entrance":[Vector3(3,38,1.75),Vector3(40,38,1.2),0],
	"south_l2":[Vector3(8,12,1.7),Vector3(60,12,1.7),1],
	"south_l1":[Vector3(4,19,2.2),Vector3(60,22,1.0),0],
}
var world
var cam:=Camera3D.new()
func _initialize():run.call_deferred()
func gpu_ms(vp:RID)->float:
	for i in 8:await RenderingServer.frame_post_draw
	var s:=0.0
	for i in 20:
		await RenderingServer.frame_post_draw
		s+=RenderingServer.viewport_get_measured_render_time_gpu(vp)
	return s/20.0
func run():
	world=load("res://scripts/market.gd").new()
	root.add_child(world)
	root.add_child(cam)
	cam.current=true
	cam.fov=70
	cam.far=600
	var vp:=root.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var env:Environment=world.env
	env.glow_enabled=true
	env.ssao_enabled=true
	var omnis=world.find_children("*","OmniLight3D",true,false)
	var spots=world.find_children("*","SpotLight3D",true,false)
	var sun:DirectionalLight3D=world.sun
	sun.shadow_caster_mask=0xFFFFF&~16
	for l in world.find_children("*","OmniLight3D",true,false):l.distance_fade_begin=minf(l.distance_fade_begin,15.0)
	print("omni ",omnis.size()," spot ",spots.size())
	var alpha:=0
	for mi in world.find_children("*","MeshInstance3D",true,false):
		var m=mi.mesh
		if m==null:continue
		for i in m.get_surface_count():
			var mat=mi.get_active_material(i)
			if mat is BaseMaterial3D and mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:alpha+=1
	print("transparent surfaces ",alpha)
	for k in VIEWS:
		var v=VIEWS[k]
		var y:=L.level_y(v[2])
		cam.global_position=L.g(v[0].x,v[0].y,y+v[0].z)
		cam.look_at(L.g(v[1].x,v[1].y,y+v[1].z),Vector3.UP)
		var base=await gpu_ms(vp)
		env.ssao_enabled=false
		var no_ssao=await gpu_ms(vp)
		env.ssao_enabled=true
		env.glow_enabled=false
		var no_glow=await gpu_ms(vp)
		env.glow_enabled=true
		sun.shadow_enabled=false
		var no_sun=await gpu_ms(vp)
		sun.shadow_enabled=true
		for l in omnis+spots:l.visible=false
		var no_lamps=await gpu_ms(vp)
		for l in omnis+spots:l.visible=true
		env.fog_enabled=false
		var no_fog=await gpu_ms(vp)
		env.fog_enabled=true
		print("%s gpu %.1f ms | -ssao %.1f | -glow %.1f | -sun shadow %.1f | -lamps %.1f | -fog %.1f" % [k,base,no_ssao,no_glow,no_sun,no_lamps,no_fog])
	quit()
