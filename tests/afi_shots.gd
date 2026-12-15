extends SceneTree
# Builds the AFI mall alone and saves screenshots of key views.
# godot --path . -s res://tests/afi_shots.gd -- --out=DIR [--only=name,name]
const L=preload("res://scripts/afi/layout.gd")
const VIEWS={
	"entrance":[Vector3(3,38,1.75),Vector3(40,38,1.2),0],
	"e1_top":[Vector3(16,38,1.7),Vector3(40,38,1.8),1],
	"south_l1":[Vector3(4,19,2.2),Vector3(60,22,1.0),0],
	"zaza":[Vector3(14,52,1.8),Vector3(12,67,3.0),0],
	"esc2":[Vector3(69.8,22,1.8),Vector3(69.8,38,4.5),0],
	"l2_north":[Vector3(61,57,1.8),Vector3(77,67,2.8),1],
	"dome":[Vector3(62.8,25,1.6),Vector3(62.8,36,16.0),1],
	"islands":[Vector3(70,44,2.2),Vector3(102,42,1.5),1],
	"krun":[Vector3(122,20,2.2),Vector3(122,33,1.5),1],
	"mcd":[Vector3(94,58,2.6),Vector3(102,46.6,1.6),1],
	"mcd_back":[Vector3(111,36,2.6),Vector3(102,46.6,1.6),1],
	"kfc":[Vector3(74,46,2.6),Vector3(82,34.4,1.6),1],
	"kfc_back":[Vector3(91,24,2.6),Vector3(82,34.4,1.6),1],
	"popoi":[Vector3(100,50,1.7),Vector3(95,70,2.5),1],
	"gelato":[Vector3(132,62,2.0),Vector3(118,40,1.2),1],
	"krun_back":[Vector3(124,60,2.0),Vector3(122,30,1.5),1],
	"sergiana":[Vector3(112,52,1.8),Vector3(125,67,2.5),1],
	"under_e1":[Vector3(14,24,1.7),Vector3(44,32,1.5),0],
	"under_e1_n":[Vector3(14,52,1.7),Vector3(44,44,1.5),0],
	"trick":[Vector3(128,22,1.8),Vector3(136,8,2.5),1],
	"flower":[Vector3(96,46,1.8),Vector3(106,38,1.0),0],
	"q_a":[Vector3(69.8,52,2.6),Vector3(69.8,30,4.0),0],
	"q_b":[Vector3(3,38,2.6),Vector3(30,38,5.0),0],
	"q_c":[Vector3(105,38,2.6),Vector3(80,38,2.0),0],
	"seforia":[Vector3(56.8,24,1.7),Vector3(56.8,33,1.5),0],
	"tucano_l1":[Vector3(110,52,1.8),Vector3(118,70,2.0),0],
	"hyper":[Vector3(103,22,2.0),Vector3(117,22,1.5),0],
	"plan_l2":[Vector3(73,38,10.6),Vector3(73,38.01,0.0),1],
	"plan_l1":[Vector3(73,38,-1.0),Vector3(73,38.01,0.0),0],
}
var world
var cam:=Camera3D.new()
func _initialize():run.call_deferred()
func arg(k:String,d:String)->String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+k+"="):return a.substr(k.length()+3)
	return d
func run():
	var t0:=Time.get_ticks_msec()
	world=load("res://scripts/market.gd").new()
	root.add_child(world)
	print("build ms ",Time.get_ticks_msec()-t0)
	root.add_child(cam)
	cam.current=true
	cam.fov=70
	cam.far=600
	var out:=arg("out","user://afi")
	DirAccess.make_dir_recursive_absolute(out)
	var only:=arg("only","").split(",",false)
	for i in 30:await process_frame
	for k in VIEWS:
		if not only.is_empty() and not k in only:continue
		var v=VIEWS[k]
		var y:=L.level_y(v[2])
		var ortho:bool=k.begins_with("plan")
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL if ortho else Camera3D.PROJECTION_PERSPECTIVE
		cam.size=160.0
		cam.near=.05
		cam.global_position=L.g(v[0].x,v[0].y,y+v[0].z)
		cam.look_at(L.g(v[1].x,v[1].y,y+v[1].z),Vector3.UP)
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(out+"/"+k+".png")
		print(k," FPS ",Engine.get_frames_per_second()," draw ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," prims ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
