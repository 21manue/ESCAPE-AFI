extends Node3D
const Controls=preload("res://scripts/controls.gd")
const SIZES=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]
var orbit=preload("res://scripts/orbit.gd").new()
var audio=preload("res://scripts/audio.gd").new()
var ui=preload("res://scripts/interface.gd").new()
var settings={"Master":75,"Music":55,"Effects":82,"Ambience":75,"Character":77,"sens":88,"quality":1,"size":0,"full":0,"vsync":1,"fps":0}
var world
var player
var doll
var flop
var hands
var mission
var shadow
var menu_cam=Camera3D.new()
var state="home"
var previous="home"
var celebration=0.0
var menu_time=0.0
var time_in_game=0.0
var cfg=ConfigFile.new()
var validation=false
var tester
var bag=preload("res://scripts/bag.gd").new()
var items
var actions
var buddy
var block_use=true
var shoulder=0.0
var crowd

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	Controls.install()
	if cfg.load("user://prefs.cfg")==OK:
		for key in settings:settings[key]=cfg.get_value("prefs",key,settings[key])
	add_child(audio)
	add_child(orbit)
	add_child(menu_cam)
	ui.action=action
	ui.settings=settings
	add_child(ui)
	ui.base.add_child(bag)
	bag.prepare(ui)
	menu_cam.attributes=CameraAttributesPractical.new()
	menu_cam.attributes.dof_blur_far_enabled=true
	menu_cam.attributes.dof_blur_far_distance=2.71
	menu_cam.attributes.dof_blur_far_transition=4.5
	menu_cam.attributes.dof_blur_amount=.155
	menu_cam.fov=57
	build()
	apply(true)
	switch("home")
	if OS.get_cmdline_user_args().has("--verify"):
		validation=true
		tester=load("res://tests/playthrough.gd").new()
		tester.run(self)

func build():
	if world:
		remove_child(world)
		world.queue_free()
	world=get_node_or_null("FoodCourt")
	if not world:
		world=preload("res://scenes/Mall.scn").instantiate()
		add_child(world)
	world.process_mode=Node.PROCESS_MODE_PAUSABLE
	preload("res://scripts/workshop.gd").install(world)
	crowd=preload("res://scripts/crowd.gd").new()
	crowd.name="Crowd"
	world.add_child(crowd)
	crowd.setup(world,self)
	buddy=preload("res://scripts/mochi.gd").new()
	buddy.position=Vector3(1.48,.78,5.51)
	world.add_child(buddy)
	world.props.append(buddy)
	items=preload("res://scripts/items.gd").new()
	bag.bind(items)
	actions=preload("res://scripts/actions.gd").new()
	actions.setup(self,items)
	player=preload("res://scripts/player.gd").new()
	world.add_child(player)
	doll=preload("res://scripts/puppet.gd").new()
	player.add_child(doll)
	shadow=world.shade(1.38,.98)
	flop=null
	celebration=0
	time_in_game=0
	ui.timer=0
	ui.hint.text=""
	hands=preload("res://scripts/hands.gd").new()
	mission=preload("res://scripts/mission.gd").new()
	hands.fx.connect(audio.fx)
	player.fx.connect(audio.fx)
	player.fx.connect(func(id):
		if id=="air":preload("res://scripts/effects.gd").pop(world,player.position,"air"))
	hands.tossed.connect(func():
		doll.toss_load=clampf(hands.weight/16.0,0,1)
		doll.toss_pitch=orbit.pitch
		doll.toss_two=hands.two
		doll.toss=.28+.16*doll.toss_load)
	for ob in world.props:ob.noise.connect(audio.at)
	mission.delivered.connect(deliver)
	ui.progress(world,mission)
	shoulder=0
	orbit.pull=0
	orbit.yaw=0
	orbit.pitch=-.245
	orbit.zoom=4.2
	orbit.follow(player.position+Vector3.UP*1.08,.016,true)
	apply(false)
	if audio.get_child_count()<=2 or not audio.has_node("Kitchen"):
		audio.at("mall",Vector3(6,2,-11))
		audio.get_child(-1).name="Kitchen"

func apply(window):
	for id in ["Master"]+audio.buses:audio.volume(id,settings[id]*.01)
	orbit.sensitivity=settings.sens*.01
	ui.stats.visible=bool(settings.fps)
	var high=int(settings.quality)
	world.env.ssao_enabled=high>0
	world.sun.light_angular_distance=1.1 if high>0 else 0
	world.sun.directional_shadow_max_distance=36 if high>0 else 19
	get_viewport().msaa_3d=[0,1,2][high]
	get_viewport().scaling_3d_scale=.79 if high==0 else 1.0
	if not window or DisplayServer.get_name()=="headless":return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED)
	var mode=DisplayServer.WINDOW_MODE_FULLSCREEN if settings.full else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode()!=mode:DisplayServer.window_set_mode(mode)
	var sz=SIZES[int(settings.size)]
	if settings.full:
		get_viewport().scaling_3d_scale=clampf(float(sz.y)/DisplayServer.screen_get_size().y,.5,1.0)*(.8 if high==0 else 1.)
	elif DisplayServer.window_get_size()!=sz:
		DisplayServer.window_set_size(sz)
		var rect=DisplayServer.screen_get_usable_rect()
		DisplayServer.window_set_position(rect.position+((rect.size-sz)/2).max(Vector2i.ZERO))

func save():
	for key in settings:cfg.set_value("prefs",key,settings[key])
	cfg.save("user://prefs.cfg")

func switch(next):
	if next!="play":
		hands.drop_all()
		actions.cancel()
	block_use=true
	state=next
	get_tree().paused=state!="play"
	var title=state=="home" or (state=="options" and previous=="home")
	if title:
		player.face=-.35
		player.position=Vector3(1.63,.002,7.88)
		menu_cam.current=true
		for ob in world.targets:ob.marker.hide()
	else:orbit.cam.current=true
	if state=="play":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	else:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	ui.display(state)
	bag.mode(state)

func action(id):
	if id=="apply":apply(true);return
	audio.fx("click")
	match id:
		"start":
			player.position=player.START
			player.face=PI
			orbit.follow(player.position+Vector3.UP*1.08,.016,true)
			switch("play")
		"resume","closebag":switch("play")
		"restart":build();switch("play")
		"home":build();switch("home")
		"options":previous=state;switch("options")
		"back":save();switch(previous)
		"exit":finish()

func _input(e):
	if e.is_action_pressed("bag") and state in ["play","bag"] and not flop and celebration<=0:
		audio.fx("bag")
		switch("bag" if state=="play" else "play")
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("pause"):
		match state:
			"play":audio.fx("pause");switch("pause")
			"pause","win","bag":action("resume")
			"options":action("back")
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("stats"):
		settings.fps=1-int(settings.fps)
		ui.stats.visible=bool(settings.fps)
	elif state=="play":
		hands.motion(e,orbit)
		for i in 4:
			if e.is_action_pressed("slot"+str(i+1)):actions.select(i)
		if e.is_action_pressed("rescue"):
			hands.drop_all()
			for obj in world.targets:obj.reset_item()
			ui.toast("Comenzile nelivrate s-au întors la loc!")

func finish():
	for b in audio.get_children():b.stop()
	await get_tree().create_timer(.1).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play" and not validation and is_node_ready():
		switch("pause")

func deliver(ob):
	ui.progress(world,mission)
	ui.toast(ob.title+" livrat!")
	audio.fx("done")
	burst(ob.position,31)
	if mission.complete:
		celebration=2.55
		doll.joy=2.55
		audio.fx("victory")
		hands.drop_all()
		burst(player.position+Vector3.UP,85)
		ui.toast("Comanda e gata!")
func burst(at,n):
	var emitter=CPUParticles3D.new()
	emitter.amount=n
	emitter.one_shot=true
	emitter.lifetime=1.86
	emitter.explosiveness=.98
	emitter.direction=Vector3.UP
	emitter.spread=68
	emitter.gravity=Vector3.DOWN*7
	emitter.initial_velocity_min=2
	emitter.initial_velocity_max=6.4
	emitter.angular_velocity_min=-350
	emitter.angular_velocity_max=350
	emitter.mesh=BoxMesh.new()
	emitter.mesh.size=Vector3(.095,.137,.035)
	var m=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	emitter.mesh.material=m
	emitter.color_initial_ramp=Gradient.new()
	emitter.color_initial_ramp.colors=PackedColorArray([Color("fe4558"),Color("ffdd34"),Color("06ffd1"),Color("f67aea")])
	emitter.color_initial_ramp.offsets=PackedFloat32Array([0,.33,.67,1])
	world.add_child(emitter)
	emitter.position=at
	emitter.finished.connect(emitter.queue_free)
	emitter.emitting=true

func fall():
	actions.cancel()
	doll.outfit("")
	doll.expression(true)
	items.hp=maxi(1,items.hp-14)
	items.changed.emit()
	hands.drop_all()
	flop=preload("res://scripts/flop.gd").new()
	world.add_child(flop)
	flop.start(player,doll)
	audio.fx("fall")
	ui.toast(["Pauză de podea!","Gravitația câștigă.","Sunt bine! Cred."][randi()%3])

func _physics_process(dt):
	if state!="play":return
	var cmd=Controls.read(orbit.yaw)
	time_in_game+=dt
	if celebration>0:
		celebration-=dt
		player.face=lerp_angle(player.face,orbit.yaw,1-exp(-11*dt))
		player.velocity=Vector3.ZERO
		if celebration<=0:switch("win")
	elif flop:
		flop.sync(dt,doll)
		if flop.elapsed>1.82:
			flop.stand(player,doll)
			doll.expression(false)
			flop=null
			audio.fx("ouch")
	else:
		if block_use:
			cmd.attack=false
			cmd.start=false
			if not Input.is_action_pressed("use_item") and not cmd.grip:block_use=false
		hands.update(dt,cmd,player,orbit.yaw,orbit.pitch,world.props)
		actions.tick(dt,cmd)
		player.advance(dt,cmd,hands.weight,orbit.yaw)
		if hands.weight>4 and cmd.run:player.stumble=.105
		mission.check(world,hands)
		if player.cooldown<=0 and player.is_on_floor() and player.velocity.length()>2.2 and celebration<=0:
			if player.position.distance_to(world.puddle)<.96:
				audio.fx("slip")
				fall()
			elif player.stumble>.42 and player.velocity.length()>5.5:fall()
	ui.update(dt,hands,flop!=null,mission.complete)

func _process(dt):
	if ui.stats.visible:ui.stats.text=str(Engine.get_frames_per_second())+" FPS"
	if menu_cam.current:
		doll.visible=true
		menu_time+=dt
		menu_cam.position=player.position+Vector3(-.879+.059*sin(menu_time*.7),1.095,2.035)
		menu_cam.rotation=Vector3(-.117,0,0)
		doll.animate(dt,player,null,true)
	elif state=="play":
		var pivot=player.position+Vector3.UP*(1.076-.285*player.crouch)
		if flop:pivot=flop.core.position+Vector3.UP*.481
		else:
			doll.animate(dt,player,hands,false)
			var offset=.76 if items.active()=="Splash" or hands.two or orbit.pitch>.29 else 0.0
			shoulder=lerpf(shoulder,offset,1-exp(-10*dt))
			orbit.pull=lerpf(orbit.pull,.79 if hands.two else 0.0,1-exp(-7*dt))
			var shift=Vector3.RIGHT.rotated(Vector3.UP,orbit.yaw)*shoulder+Vector3.UP*maxf(0,orbit.pitch)*(1.77 if hands.held else .82)
			var test=PhysicsRayQueryParameters3D.create(pivot,pivot+shift,1)
			if shift.length()>.02 and world.get_world_3d().direct_space_state.intersect_ray(test).is_empty():pivot+=shift
		orbit.follow(pivot,dt)
		doll.visible=orbit.dist>.59
	var feet=player.position if not flop else flop.core.position
	shadow.position=Vector3(feet.x,world.surface_y(feet)+.024,feet.z)
