extends RefCounted
var g
var tree
var draw
var failures=0
var folder
func wait_frames(n):
	for i in n:await tree.physics_frame
func check(ok,msg):
	print("PASS " if ok else "FAIL ",msg)
	if not ok:failures+=1
func capture(id):
	if not draw:return
	await RenderingServer.frame_post_draw
	var img=tree.root.get_texture().get_image()
	print(id," ",img.get_size())
	img.save_png(folder+id+".png")
func tap(key):
	Input.action_press(key)
	await wait_frames(2)
	Input.action_release(key)
	await wait_frames(2)
func click(id):
	g.ui.buttons[id].pressed.emit()
	await wait_frames(13)
func run(game):
	g=game
	tree=g.get_tree()
	draw=DisplayServer.get_name()!="headless"
	folder=OS.get_environment("AFI_TEST_DIR")+"/"
	if folder=="/":folder="user://"
	await wait_frames(20)
	await capture("Meniu")
	await click("options")
	await capture("Setari")
	await click("quality")
	await click("quality")
	await click("quality")
	await click("back")
	await click("start")
	await wait_frames(33)
	await capture("Sala")
	check(g.state=="play" and g.player.is_on_floor(),"Start / ground")
	check(g.world.props.size()>=20,"Props "+str(g.world.props.size()))
	for o in g.world.props:check(o.position.y>-.025 and o.position.is_finite(),o.title)
	await tap("hop")
	await wait_frames(10)
	check(g.player.position.y>.38,"Jump")
	await wait_frames(48)
	Input.action_press("duck")
	await wait_frames(16)
	check(g.player.crouch>.85,"Crouch")
	Input.action_release("duck")
	await wait_frames(15)
	await tap("flop")
	await wait_frames(38)
	check(g.flop!=null and g.flop.core.position.is_finite(),"Ragdoll")
	await capture("Cazatura")
	await tap("flop")
	check(g.flop==null and g.player.collision_layer==4,"Recovery")
	g.player.position=Vector3(-1.6,.04,7.53)
	g.player.velocity=Vector3.ZERO
	await wait_frames(17)
	Input.action_press("hand_l")
	await wait_frames(18)
	check(g.hands.held[0]!=null,"Left hand")
	await tap("toss")
	Input.action_release("hand_l")
	check(g.hands.parts().is_empty(),"Throw")
	g.action("restart")
	await wait_frames(32)
	for i in 3:
		var obj=g.world.targets[i]
		var dest=g.world.pad
		var forward=(dest-obj.position).slide(Vector3.UP).normalized()
		if i==1:forward=Vector3.RIGHT
		if i==2:forward=Vector3.LEFT
		g.player.position=obj.position*Vector3(1,0,1)-forward*1.52+Vector3.UP*.04
		g.player.velocity=Vector3.ZERO
		g.orbit.yaw=atan2(-forward.x,-forward.z)
		await wait_frames(24)
		await tap("take")
		await wait_frames(22)
		check(obj.carried,"Picked up "+obj.title)
		if i==0:await capture("Burger")
		Input.action_press("up")
		for j in 169:
			if obj.served:break
			var dir=(dest-g.player.position).slide(Vector3.UP).normalized()
			g.orbit.yaw=lerp_angle(g.orbit.yaw,atan2(-dir.x,-dir.z),.14)
			await wait_frames(1)
		Input.action_release("up")
		check(obj.served,"Delivery "+obj.title+" player "+str(g.player.position)+" prop "+str(obj.position))
		if not obj.served:
			g.hands.drop_all()
			obj.position=dest+Vector3.UP*1.65
			await wait_frames(8)
	await wait_frames(34)
	await capture("Dans")
	await wait_frames(144)
	check(g.state=="win" and g.mission.total==3,"Victory")
	await capture("Victorie")
	if g.state=="win":await click("resume")
	check(g.state=="play","Explore")
	g.switch("pause")
	await wait_frames(18)
	await capture("Pauza")
	await click("restart")
	check(g.mission.total==0 and g.state=="play","Restart")
	g.player.position=Vector3(0,.01,14.01)
	await wait_frames(24)
	check(g.orbit.cam.global_position.z<14.95,"Camera wall "+str(g.orbit.cam.global_position))
	g.player.position=Vector3(4,.03,5)
	Input.action_press("up")
	await wait_frames(22)
	Input.action_release("up")
	check(g.flop!=null,"Slip")
	await wait_frames(132)
	check(g.flop==null,"Auto recovery")
	g.action("restart")
	if draw and OS.get_cmdline_user_args().has("--bench"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		DisplayServer.window_set_size(Vector2i(1920,1080))
		await wait_frames(90)
		var frames=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		for i in 480:
			g.orbit.yaw=i*TAU/480
			await RenderingServer.frame_post_draw
			var cur=Time.get_ticks_usec()
			frames.append(float(cur-last)/1000)
			last=cur
		frames.sort()
		print("BENCH ",tree.root.get_texture().get_size()," ms median ",frames[240]," p95 ",frames[456]," FPS mean ",480000000.0/(last-initial)," GPU ",RenderingServer.get_video_adapter_name())
	print("TEST END failures=",failures)
	for b in g.audio.get_children():b.stop()
	await wait_frames(15)
	tree.quit(failures)
