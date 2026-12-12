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
	img.save_png(folder+id+".png")
func tap(key):
	Input.action_press(key)
	await wait_frames(2)
	Input.action_release(key)
	await wait_frames(2)
func event(key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	Input.parse_input_event(e)
	await wait_frames(2)
	e.pressed=false
	Input.parse_input_event(e)
	await wait_frames(2)
func run(game):
	g=game
	tree=g.get_tree()
	draw=DisplayServer.get_name()!="headless"
	folder=OS.get_environment("AFI_TEST_DIR")+"/"
	if folder=="/":folder="user://"
	await wait_frames(23)
	await capture("PlusMeniu")
	g.ui.buttons.start.pressed.emit()
	await wait_frames(63)
	check(g.state=="play" and g.player.is_on_floor(),"Ground and controls, objects "+str(g.world.props.size()))
	await capture("PlusSala")
	await event(KEY_TAB)
	await wait_frames(18)
	check(g.state=="bag" and (not draw or Input.mouse_mode==Input.MOUSE_MODE_VISIBLE),"Tab and cursor")
	await capture("PlusBag")
	g.bag.slots[9]._drop_data(Vector2.ZERO,{"source":3})
	g.bag.quick[1]._drop_data(Vector2.ZERO,{"source":9})
	check(g.items.pack[9].qty==2 and is_same(g.items.bar[1],g.items.pack[9]),"Move and assign")
	g.bag.slots[0]._drop_data(Vector2.ZERO,{"source":9})
	check(g.items.bar[1].qty==6 and not g.items.pack[9],"Stack")
	g.bag.close_button.pressed.emit()
	await wait_frames(12)
	check(g.state=="play" and (not draw or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED),"X")
	await event(KEY_2)
	await tap("use_item")
	await wait_frames(51)
	check(g.items.hp==100 and g.items.bar[1].qty==5,"Juice")
	await event(KEY_4)
	await wait_frames(24)
	await capture("PlusApa")
	var hand=g.doll.rig.find_bone("HandL")
	check(g.doll.tools.Splash.visible and g.doll.tools.Splash.position.distance_to(g.doll.rig.get_bone_global_pose(hand).origin)<.035,"Hand socket")
	await tap("use_item")
	await wait_frames(1)
	print("ammo ",g.items.tank," drops ",g.actions.drops.size())
	check(g.items.tank<12 and g.actions.drops.size()>0,"Water")
	await wait_frames(12)
	await tap("refill")
	await wait_frames(60)
	check(g.items.tank==12,"Refill")
	await event(KEY_3)
	await wait_frames(27)
	await capture("PlusMatura")
	check(g.doll.tools.Brush.visible and g.doll.tools.Brush.position.distance_to(g.doll.rig.get_bone_global_pose(hand).origin)<.035,"Brush socket")
	await tap("use_item")
	check(g.doll.move_name=="sweep","Broom swing")
	await wait_frames(42)
	await event(KEY_1)
	await tap("use_item")
	check(g.doll.move_name=="punch","Punch")
	await wait_frames(22)
	Input.action_press("sprint")
	Input.action_press("up")
	await wait_frames(19)
	await capture("PlusSprint")
	Input.action_release("sprint")
	Input.action_release("up")
	await tap("hop")
	await wait_frames(13)
	await tap("hop")
	check(g.player.flip>0 and not g.player.air_jump,"Double jump")
	await wait_frames(6)
	await capture("PlusSalt")
	await wait_frames(52)
	g.action("restart")
	await wait_frames(24)
	var chair=g.world.props.filter(func(x):return x.key.begins_with("Chair"))[0]
	chair.position=Vector3(0,.58,7.19)
	chair.linear_velocity=Vector3.ZERO
	await wait_frames(19)
	Input.action_press("grab")
	await wait_frames(19)
	check(g.hands.held==chair and g.hands.two,"Right grab chair")
	g.orbit.pitch=.88
	await wait_frames(47)
	check(chair.position.y>2.12,"Raised chair "+str(chair.position))
	await capture("PlusScaun")
	await tap("use_item")
	check(g.doll.move_name=="","Busy hands")
	var old=chair.basis
	Input.action_press("rotate_item")
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(12,132)
	g.hands.motion(e,g.orbit)
	Input.action_release("rotate_item")
	await wait_frames(32)
	check(chair.basis.y.dot(old.y)<.64 and g.orbit.pitch==.88,"Free rotation")
	await tap("toss")
	check(chair.linear_velocity.y>1.5 and not g.hands.held,"Throw up "+str(chair.linear_velocity))
	Input.action_release("grab")
	g.orbit.pitch=-.22
	await wait_frames(28)
	g.player.position=g.buddy.position.slide(Vector3.UP)+Vector3(-1.38,.06,.02)
	g.orbit.yaw=-PI*.5
	await wait_frames(9)
	Input.action_press("grab")
	await wait_frames(23)
	print("NPC ",g.buddy.position," player ",g.player.position," carrying ",g.hands.held.title if g.hands.held else "none"," nearest ",g.hands.nearest.title if g.hands.nearest else "none"," flop ",g.flop)
	check(g.hands.held==g.buddy and g.buddy.rag!=null,"Carry NPC")
	g.orbit.pitch=.435
	await wait_frames(31)
	await capture("PlusMochi")
	await tap("toss")
	Input.action_release("grab")
	check(g.buddy.linear_velocity.y>0,"NPC launch "+str(g.buddy.linear_velocity))
	g.orbit.pitch=-.26
	await wait_frames(214)
	check(not g.buddy.rag,"NPC recovery "+str(g.buddy.position))
	g.action("restart")
	await wait_frames(27)
	var boxes=g.world.props.filter(func(x):return x.key=="Box")
	var a=boxes[0]
	var b=boxes[3]
	a.position=Vector3(0,.38,6.45)
	b.position=Vector3(0,1.3,6.45)
	await wait_frames(66)
	check(b.position.y>1 and not b.freeze,"Stack")
	a.apply_central_impulse(Vector3.RIGHT*14)
	await wait_frames(63)
	check(b.position.y<.85,"Collapse")
	var tray=g.world.props.filter(func(x):return x.key=="Tray")[-1]
	tray.position=Vector3(0,.133,7.41)
	await wait_frames(26)
	Input.action_press("grab")
	await wait_frames(18)
	check(g.hands.held==tray and not g.hands.two,"Light grip")
	chair=g.world.props[0]
	var fast=g.hands.launch_speed(tray)
	check(fast>g.hands.launch_speed(chair),"Weight difference")
	await event(KEY_TAB)
	check(not g.hands.held and not tray.carried,"Tab drops item")
	Input.action_release("grab")
	await event(KEY_TAB)
	await wait_frames(16)
	tray.position=Vector3(0,.16,7.41)
	tray.linear_velocity=Vector3.ZERO
	await wait_frames(6)
	Input.action_press("grab")
	await wait_frames(28)
	g.orbit.pitch=-.98
	check(g.hands.held==tray,"Regrip")
	Input.action_press("toss")
	await wait_frames(2)
	print("Down launch ",tray.linear_velocity)
	check(tray.linear_velocity.y<0 and not g.hands.held,"Throw down")
	Input.action_release("toss")
	Input.action_release("grab")
	g.action("restart")
	await wait_frames(32)
	chair=g.world.props.filter(func(x):return x.key.begins_with("Chair"))[0]
	chair.position=Vector3(0,.58,7.19)
	await wait_frames(16)
	Input.action_press("grab")
	g.orbit.pitch=.15
	await wait_frames(35)
	var y=chair.position.y
	Input.action_release("grab")
	await wait_frames(38)
	check(y>1.3 and not g.hands.held and not chair.carried and chair.position.y<y-.27,"Release under gravity "+str(y)+" -> "+str(chair.position.y))
	var start_position=chair.position
	Input.action_press("up")
	Input.action_press("sprint")
	await wait_frames(33)
	Input.action_release("up")
	Input.action_release("sprint")
	check(chair.position.distance_to(start_position)>.2,"Shove chair by running")
	g.action("restart")
	await wait_frames(40)
	if draw and OS.get_cmdline_user_args().has("--bench"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		DisplayServer.window_set_size(Vector2i(1920,1080))
		await wait_frames(70)
		var frames=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		for i in 420:
			g.orbit.yaw=i*TAU/420
			await RenderingServer.frame_post_draw
			var cur=Time.get_ticks_usec()
			frames.append(float(cur-last)/1000)
			last=cur
		frames.sort()
		print("BENCH ",tree.root.get_texture().get_size()," ms median ",frames[210]," p95 ",frames[399]," FPS mean ",420000000.0/(last-initial)," GPU ",RenderingServer.get_video_adapter_name())
	print("TEST END failures=",failures)
	g.switch("pause")
	for audio in g.audio.get_children():audio.stop()
	# Fixed-step headless simulation can exit before the mixer releases WAV streams.
	if not draw:OS.delay_msec(300)
	await wait_frames(18)
	tree.quit(failures)

