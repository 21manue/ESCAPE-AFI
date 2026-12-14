extends RefCounted
# Photographs the inside of every shop (one per kind unless --all) for visual review.
# godot --path . --resolution 1920x1080 -- --tour [--all] [--high]   (AFI_TEST_DIR = output folder)
func run(g):
	var tree=g.get_tree()
	var args=OS.get_cmdline_user_args()
	g.settings.quality=2 if args.has("--high") else 1
	g.settings.vsync=0
	g.settings.size=2
	g.settings.full=0
	g.apply(true)
	for i in 12:await RenderingServer.frame_post_draw
	g.action("start")
	for i in 40:await RenderingServer.frame_post_draw
	g.ui.visible=false
	var cam=Camera3D.new()
	cam.fov=70
	g.world.add_child(cam)
	cam.current=true
	var folder=OS.get_environment("AFI_TEST_DIR")+"/"
	if folder=="/":folder="user://"
	var seen={}
	for s in g.world.find_children("*","",true,false):
		if not s.has_meta("store") or not s.has_meta("kind"):continue
		var kind=s.get_meta("kind")
		if seen.has(kind) and not args.has("--all"):continue
		seen[kind]=true
		var d=float(s.get_meta("depth"))
		cam.global_position=s.to_global(Vector3(0,1.75,.4))
		cam.look_at(s.to_global(Vector3(0,.9,-d*.85)))
		for i in 8:await RenderingServer.frame_post_draw
		var name=("%s_%s" % [kind,s.get_meta("store")]).replace(" ","_")
		tree.root.get_texture().get_image().save_png(folder+"Tour_"+name+".png")
		print("TOUR ",name)
	tree.quit()
