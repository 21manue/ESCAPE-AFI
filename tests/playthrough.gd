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
	await wait_frames(24)
	await capture("NightsTitle")
	g.action("start")
	await wait_frames(69)
	check(g.player.is_on_floor(),"Grounded")
	check(g.world.props.size()>900,"Props "+str(g.world.props.size())+" stock "+str(g.shift.stock.size()))
	var ids={}
	for o in g.shift.stock:ids[o.key]=ids.get(o.key,0)+1
	print(ids)
	var gps=g.crowd.gps
	var nav=g.get_world_3d().navigation_map
	var end=Vector3(-10,-6.4,2)
	var baked=NavigationServer3D.map_get_path(nav,Vector3(0,0,8),end,true)
	check(baked.size()>1 and baked[-1].distance_to(end)<2.1,"Navmesh landing to ground floor")
	for pair in [[Vector3(0,0,8),Vector3(-10,-6.4,2)],[Vector3(-10,-6.4,2),Vector3(10,-6.4,-121)],[Vector3(-23,-6.4,-114),Vector3(-23,-9.6,-140)],[Vector3(0,0,8),Vector3(10,0,-74)]]:
		var route=gps.path(pair[0],pair[1])
		check(route.size()>1 and route.back().distance_to(pair[1])<2.1,"Route "+str(pair)+" end "+str(route.back() if route else null))
	await capture("NightsSpawn")
	print("Scene draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	await event(KEY_M)
	await capture("UpperMap")
	await event(KEY_1)
	check(g.state=="map" and not g.guide.upper,"Map")
	await capture("LowerMap")
	await event(KEY_M)
	await view("Commons",Vector3(4,3.8,11),Vector3(-4,1,23))
	await view("Atrium",Vector3(-5,2.6,-12.1),Vector3(8,-1.7,-32))
	await view("Street",Vector3(24,-3.7,-124),Vector3(0,-1,-110))
	await view("Bus",Vector3(-1,-4,-117),Vector3(11,-5,-127))
	await view("Tunnel",Vector3(-23,-4.7,-114),Vector3(-23,-7.3,-127))
	var sample
	for n in g.crowd.npcs:
		if n.role=="staff":
			print("Employee ",n.home," yaw ",n.home_face)
			var cam=n.home+Vector3.UP*1.6+Vector3(sin(n.home_face),0,cos(n.home_face))*3.1+Vector3(cos(n.home_face),0,-sin(n.home_face))*1.36
			await view("Faces",cam,n.home+Vector3.UP)
			break
	for o in g.shift.stock:
		if o.key=="MilkCarton" and o.position.y< -4 and o.position.x< -16:
			sample=o
			break
	if sample:
		print("Carusel ",sample.position," forward ",sample.basis.z)
		await view("Market",sample.position+sample.basis.z*1.52+Vector3.UP*1.25,sample.position+Vector3.UP*.43)
	g.ui.play.show()
	g.bag.hot.show()
	g.orbit.cam.current=true
	for i in ["Bunny","CloudTop","Boost","Dash","Bonker","Baton","Kit","Pudding","Frog","Crunch","Fizz","Coat","Pants"]:
		g.items.add(i)
	check(g.items.max_hp()==140 and g.hands.strength>1.3 and g.items.stat("power")>0,"Clothes stack")
	g.items.wear("Bunny")
	g.items.wear("CloudTop")
	g.items.wear("Dash")
	g.items.select(2)
	await event(KEY_TAB)
	await wait_frames(14)
	await capture("NightsBag")
	g.action("closebag")
	await wait_frames(8)
	var st=g.items.energy
	Input.action_press("sprint")
	Input.action_press("up")
	await wait_frames(28)
	Input.action_release("sprint")
	Input.action_release("up")
	check(g.items.energy<st,"Sprint")
	await tap("hop")
	await wait_frames(9)
	await tap("hop")
	check(not g.player.air_jump,"Jump")
	await wait_frames(65)
	check(g.items.energy>=st,"Regen")
	var shopper=g.crowd.npcs[0]
	shopper.body.position=g.player.position+Vector3.FORWARD*1.5
	shopper.timer=5.0
	shopper.state="pause"
	await wait_frames(3)
	g.orbit.pitch=.03
	await tap_grip()
	check(g.hands.held==shopper.actor and shopper.actor.rag!=null,"Grab civilian")
	g.orbit.pitch=.78
	await tap("toss")
	Input.action_release("grab")
	check(shopper.actor.linear_velocity.y>1.5,"Upward toss")
	await wait_frames(285)
	print("post throw ",shopper.actor.position,shopper.actor.linear_velocity,shopper.actor.rest, shopper.actor.carried)
	check(shopper.actor.rag==null,"Recover")
	g.player.position=Vector3(0,0,8)
	g.player.velocity=Vector3.ZERO
	g.orbit.pitch=-.22
	var initial=g.player.position
	g.player.position=sample.position+sample.basis.z*.98
	g.player.position.y=-6.38
	g.player.velocity=Vector3.ZERO
	g.orbit.yaw=atan2(sample.basis.z.x,sample.basis.z.z)
	g.orbit.pitch=-.13
	await wait_frames(8)
	var obj=g.hands.nearest
	check(obj and obj.displayed,"Aim at Carusel shelf")
	if not obj:obj=sample
	await event(KEY_E)
	g.player.position=initial
	g.player.velocity=Vector3.ZERO
	g.orbit.pitch=-.22
	g.orbit.yaw=0
	check(obj.shelved,"Shelf collection")
	g.items.add("Pudding")
	await wait_frames(3)
	await tap("use_item")
	await wait_frames(45)
	check(g.items.nutrition>0,"Food")
	var witness=g.crowd.guards[0]
	witness.body.position=g.player.position+Vector3.FORWARD*5
	witness.face=0.0
	witness.alert=0.0
	g.shift.crime=0
	await wait_frames(16)
	check(witness.alert==0,"Peace by day")
	witness.face=0.0
	g.shift.offence(3)
	await wait_frames(20)
	check(witness.alert>0,"Witnessed incident by day")
	witness.body.position=witness.home
	witness.alert=0.0
	witness.retry=0.0
	g.shift.crime=0
	g.shift.remaining=.01
	await wait_frames(19)
	await capture("Night")
	await wait_frames(108)
	var all_gone=true
	for n in g.crowd.npcs:
		if not n.actor.security and not n.actor.shelved:all_gone=false;print("late ",n.id, n.actor.position, n.actor.rest,n.actor.linear_velocity)
	check(all_gone,"Closing")
	await view("NightStreet",Vector3(24,-3.7,-124),Vector3(0,-1,-110))
	g.ui.play.show()
	g.bag.hot.show()
	g.orbit.cam.current=true
	g.shift.stage=0
	var guard=g.crowd.guards[0]
	guard.body.position=g.player.position+Vector3.FORWARD*4.2+Vector3.RIGHT*1.35
	guard.face=0.0
	guard.alert=0.0
	g.shift.crime=0
	await wait_frames(30)
	print("Alert ",guard.alert)
	await capture("Alert")
	await view("Guard",guard.body.position+Vector3(1,1.66,2.7),guard.body.position+Vector3.UP)
	g.ui.play.show()
	g.bag.hot.show()
	await wait_frames(120)
	check(guard.alert>=1 and g.items.hp<100,"Guard chase and damage")
	guard.actor.react(150,Vector3.FORWARD)
	await wait_frames(170)
	check(guard.actor.shelved,"Guard KO")
	g.shift.remaining=.01
	await wait_frames(4)
	check(g.shift.day==2 and not obj.shelved and not shopper.actor.shelved,"Dawn restock")
	g.shift.invuln=0
	g.shift.hurt(999)
	await wait_frames(18)
	check(g.state=="dead","Defeat")
	await capture("Death")
	g.action("restart")
	await wait_frames(8)
	check(g.state=="play" and g.items.hp==100 and g.shift.day==1 and g.shift.best>=1,"Restart and record")
	g.shift.day=2
	g.shift.set_tasks()
	g.shift.invuln=6.
	for pair in g.shift.signs.slice(0,3):
		g.player.position=pair[0].to_global(Vector3(0,-1.62,1.8))
		await event(KEY_F)
		await event(KEY_F)
	check(g.shift.counts["poster"]==2 and g.shift.counts["smoke"]==1,"Wall interactions and simultaneous mission limits")
	var tv=tree.get_first_node_in_group("stealable_tv")
	if tv:
		g.player.position=tv.position+Vector3(-1.28,0,0)
		g.player.position.y=-6.32
		g.orbit.yaw=-PI*.5
		g.orbit.pitch=-.34
		await wait_frames(5)
		await tap_grip()
		check(g.hands.held==tv and g.shift.counts["tv"]==1,"TV theft through grab")
		Input.action_release("grab")
	else:check(false,"Missing TV")
	print("FINISHED failures=",failures)
	g.switch("pause")
	for b in g.audio.get_children():b.stop()
	await tree.create_timer(.22).timeout
	tree.quit(failures)
func tap_grip():
	Input.action_press("grab")
	await wait_frames(12)
func view(id,p,aim):
	if not draw:return
	var cam=Camera3D.new()
	g.world.add_child(cam)
	cam.fov=67
	cam.position=p
	cam.look_at(aim)
	cam.current=true
	g.ui.play.hide()
	g.bag.hot.hide()
	await wait_frames(3 if id=="Guard" else 11)
	await capture(id)
	g.orbit.cam.current=true
	cam.queue_free()
