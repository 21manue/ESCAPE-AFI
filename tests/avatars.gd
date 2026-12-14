extends SceneTree
# Poses the chibi avatars next to Pufi with the game's procedural animation and saves a sheet.
# godot --path . -s res://tests/avatars.gd -- <out.png>   (needs a GPU, not --headless)
var out="user://avatars.png"
var dolls=[]
var frames=0
var run=false
var shot=40

func _init():
	var args=OS.get_cmdline_user_args()
	if args.size()>0:out=args[0]
	var root3=Node3D.new()
	get_root().add_child(root3)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("5c508c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffeaf2")
	env.ambient_light_energy=.6
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	var we=WorldEnvironment.new()
	we.environment=env
	root3.add_child(we)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-40,-30,0)
	sun.shadow_enabled=true
	root3.add_child(sun)
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.mesh.size=Vector2(20,8)
	root3.add_child(floor_mesh)
	var close=args.has("close") or args.has("run")
	run=args.has("run")
	for a in args:
		if a.begins_with("shot="):shot=int(a.substr(5))
	var ids=["",]
	for id in ["ChibiOrange","ChibiCat","ChibiSkull","ChibiBucket"]:
		if ResourceLoader.exists("res://assets/chibi/%s.glb"%id):ids.append(id)
	# Row 1 standing, row 2 walking, row 3 throwing/waving.
	if close:ids=["ChibiOrange","ChibiCat","ChibiSkull"]
	for row in 3:
		for i in ids.size():
			var p=preload("res://scripts/puppet.gd").new()
			p.avatar=ids[i]
			root3.add_child(p)
			p.position=Vector3((i-(ids.size()-1)*.5)*1.25,0,-row*2.2)
			dolls.append([p,row])

	var cam=Camera3D.new()
	root3.add_child(cam)
	cam.look_at_from_position(Vector3(0,2.0,4.6),Vector3(0,.75,-1.6))
	if close:
		for e in dolls:e[0].position=Vector3(((dolls.find(e)%3)-1)*.95+(e[1]-1)*3.1,0,0)
		cam.look_at_from_position(Vector3(0,1.1,5.6),Vector3(0,.75,0))
		if run:
			for e in dolls:e[0].visible=e[1]==1
			cam.look_at_from_position(Vector3(-2.2,1.3,-1.6),Vector3(0,.7,0))
			if args.has("side"):
				for e in dolls:e[0].visible=e[1]==1 and e[0].avatar=="ChibiOrange"
				var o=dolls[3][0].position
				cam.look_at_from_position(o+Vector3(1.0,1.0,-1.1),o+Vector3(0,.65,0))
	cam.fov=50

func ids_count():
	var n=0
	for e in dolls:if e[1]==0:n+=1
	return n
func _process(dt):
	frames+=1
	if frames==2:
		# The cleaner's broom (row 1, first doll) shows the hand tool fit.
		dolls[ids_count()][0].outfit("Brush")
		for e in dolls:
			if e[1]==2:
				e[0].dye("top_tint",Color("3878bc"))
				e[0].dye("bottom_tint",Color("ffb51b"))
	for e in dolls:
		var p=e[0]
		if e[1]==0:p.pose(1/60.0,0.35,0,0,0,0,0,0)
		elif e[1]==1:p.pose(1/60.0,0.35,8.5 if run else 6.0,0,0,0,0,0)
		else:
			p.menu=true
			p.joy=1.0
			p.pose(1/60.0,0.35,0,0,0,0,0,0)
	if frames==shot:
		get_root().get_texture().get_image().save_png(out)
		quit()
	return false
