extends SceneTree
var game
var plan
var errors=0
func _initialize():run.call_deferred()
func wait_for(n):
	for i in n:await physics_frame
func check(ok,msg):
	if not ok:errors+=1
	print("PASS " if ok else "FAIL ",msg)
func snapshot(cam,id,x,y,z,look,fov=72):
	cam.global_position=plan.to_global(Vector3(x,y,z))
	cam.look_at(plan.to_global(look))
	cam.fov=fov
	await wait_for(12)
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png(OS.get_environment("AFI_TEST_DIR")+"/"+id+".png")
func place(p):
	game.player.position=plan.to_global(p)+Vector3.UP*.04
	game.player.velocity=Vector3.ZERO
	game.player.cooldown=25
	await wait_for(9)
func walk(start,goal,max_ticks=330):
	await place(start)
	var end=plan.to_global(goal)
	var dir=end-game.player.position
	game.orbit.yaw=atan2(-dir.x,-dir.z)
	Input.action_press("up")
	for i in max_ticks:
		if (end-game.player.position).slide(Vector3.UP).length()<.24:break
		await physics_frame
	Input.action_release("up")
	await wait_for(12)
	var at=plan.to_local(game.player.position)
	check(at.distance_to(goal)<.79,"route "+str(start)+" -> "+str(goal)+" got "+str(at))
func run():
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.validation=true
	game.action("start")
	plan=game.world.get_node("Mall")
	await wait_for(30)
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_size(Vector2i(1600,900))
		await wait_for(21)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("AFI_TEST_DIR")+"/StartMall.png")
		game.ui.visible=false
		var cam=Camera3D.new()
		game.add_child(cam)
		cam.current=true
		await snapshot(cam,"Atriu",12.35,3.91,-8.49,Vector3(27,-1,1),78)
		await snapshot(cam,"Terasa",-32.4,2.0,-1.2,Vector3(-60,1.2,6),80)
		await snapshot(cam,"TerasaSus",-62,12,-30,Vector3(-38,0,4),70)
		await snapshot(cam,"Intrare",128,-4.0,10,Vector3(96,-3.5,0),75)
		await snapshot(cam,"Exterior",160,30,70,Vector3(40,-6,0),70)
		await snapshot(cam,"Hyper",-2,-3.6,-18.4,Vector3(-2,-5.8,-36),82)
		await snapshot(cam,"Mobila",61,-4.2,-14.5,Vector3(61,-5.8,-29),82)
		await snapshot(cam,"Pera",30.5,1.9,-15.5,Vector3(30.5,.4,-30),80)
		await snapshot(cam,"Burger",-12.5,1.9,-15.5,Vector3(-12.5,.4,-27),80)
		await snapshot(cam,"Jucarii",19.5,-4.5,-15.5,Vector3(19.5,-5.8,-27),80)
		await snapshot(cam,"Zarva",-24,-4.4,14,Vector3(-26,-5.6,29),80)
		await snapshot(cam,"Parter",34,-4.55,-4,Vector3(19,-1,1))
		await snapshot(cam,"HolIntrare",80,-4.2,0,Vector3(96,-4.5,0),80)
		await snapshot(cam,"Voltex",30.5,-4.5,-15.5,Vector3(30.5,-5.8,-30),80)
		await snapshot(cam,"Taco",8.5,1.9,-15.5,Vector3(8.5,.4,-27),80)
		await snapshot(cam,"Cafea",-22,1.9,-12.5,Vector3(-26,.4,-22),80)
		await snapshot(cam,"PushBear",7,-4.5,15.5,Vector3(7,-5.8,32),80)
		await snapshot(cam,"Pixel",42,1.9,-15.5,Vector3(42,.4,-28),80)
		await snapshot(cam,"Sneakers",90,-4.5,-12.5,Vector3(90,-5.8,-28),80)
		await snapshot(cam,"Gradina",-6,2.2,-30,Vector3(-16,.2,-39),78)
		await snapshot(cam,"Fatada",-55,-3.5,-60,Vector3(10,-2,-20),70)
		if OS.get_cmdline_user_args().has("--bench"):
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			DisplayServer.window_set_size(Vector2i(1920,1080))
			await wait_for(30)
			var times=[]
			print("objects ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			var stamp=Time.get_ticks_usec()
			for i in 300:
				cam.position=plan.to_global(Vector3(11+i*.09,2,-11.6))
				cam.look_at(plan.to_global(Vector3(25,-1,0)))
				await RenderingServer.frame_post_draw
				var nt=Time.get_ticks_usec()
				times.append((nt-stamp)*.001)
				stamp=nt
			times.sort()
			print("1080p FPS ",300000.0/times.reduce(func(a,b):return a+b)," p95 ",times[285])
		# Orthographic floor sections from the live building. No separate map assets.
		root.use_occlusion_culling=false
		for v in game.world.find_children("*","GeometryInstance3D",true,false):
			v.visibility_range_end=0
			if v is Label3D:v.hide()
		for o in game.world.props:
			if o.marker:o.marker.hide()
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.size=77.0
		for level in [0,-6.4]:
			cam.global_position=plan.to_global(Vector3(32.5,level+4,0))
			cam.look_at(cam.global_position+Vector3.DOWN,-plan.global_basis.z)
			cam.near=.85
			await wait_for(6)
			await RenderingServer.frame_post_draw
			var id="PlanEtaj" if level==0 else "PlanParter"
			root.get_texture().get_image().save_png(OS.get_environment("AFI_TEST_DIR")+"/"+id+".png")
	else:
		# Isolate fixed geometry from moving customers and daily events.
		game.crowd.set_physics_process(false)
		for n in game.crowd.npcs:n.actor.vanish(true)
		game.shift.remaining=800.0
		var shops=0
		for store in plan.get_children():
			if not store.has_meta("store"):continue
			shops+=1
			var start=store.get_meta("entrance")
			var end=store.get_meta("interior")
			
			var q=PhysicsShapeQueryParameters3D.new()
			q.collision_mask=1
			q.shape=CapsuleShape3D.new()
			q.shape.height=1.55
			q.shape.radius=.34
			var clear=true
			for i in 19:
				var p=store.to_global(start.lerp(end,i/18.0))
				q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.804)
				if not root.world_3d.direct_space_state.intersect_shape(q,1).is_empty() or absf(game.world.surface_y(p)-p.y)>.055:
					print(store.name," blocked ",i," ",p)
					clear=false
					break
			if not clear:errors+=1
		check(shops>=50 and errors==0,"unobstructed entrances "+str(shops))
		await walk(Vector3(40.9,0,5.8),Vector3(25.5,-6.4,5.8))
		await walk(Vector3(25.5,-6.4,5.8),Vector3(40.9,0,5.8))
		await walk(Vector3(11.6,0,-1.31),Vector3(26.65,-6.4,-1.31))
		await walk(Vector3(26.6,-6.4,1.31),Vector3(11.6,0,1.31))
		await walk(Vector3(86,-6.4,0),Vector3(115,-6.4,0),540)
		await walk(Vector3(115,-6.4,0),Vector3(86,-6.4,0),540)
		await walk(Vector3(115,-6.4,-23),Vector3(149,-6.4,-23),620)
		await walk(Vector3(149,-6.4,-23),Vector3(115,-6.4,-23),620)
		await walk(Vector3(-2,0,-12),Vector3(-2,0,-34),700)
		await walk(Vector3(-2,0,-34),Vector3(-2,0,-12),700)
		for h in [-6.4,0]:
			await walk(Vector3(42,h,-10.51),Vector3(86,h,-9.41),820)
			await walk(Vector3(85,h,8.48),Vector3(45,h,10.6),820)
			await walk(Vector3(30,h,-13.6),Vector3(30,h,-21.2))
		await walk(Vector3(54,-6.4,-9),Vector3(54,-6.4,9))
		await place(Vector3(22,-4.75,1.31))
		await wait_for(200)
		var pos=plan.to_local(game.player.position)
		check(pos.x<20,"belt carries stationary passenger "+str(pos))
	print("GALLERY END failures=",errors)
	game.switch("pause")
	for audio in game.audio.get_children():audio.stop()
	OS.delay_msec(300)
	quit(errors)
