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
		world=preload("res://scenes/FoodCourt.scn").instantiate()
		add_child(world)
	world.process_mode=Node.PROCESS_MODE_PAUSABLE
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
	hands.tossed.connect(func():doll.toss=.302)
	for ob in world.props:ob.noise.connect(audio.at)
	mission.delivered.connect(deliver)
	ui.progress(world,mission)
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

func action(id):
	if id=="apply":apply(true);return
	audio.fx("click")
	match id:
		"start":
			player.position=player.START
			player.face=PI
			orbit.follow(player.position+Vector3.UP*1.08,.016,true)
			switch("play")
		"resume":switch("play")
		"restart":build();switch("play")
		"home":build();switch("home")
		"options":previous=state;switch("options")
		"back":save();switch(previous)
		"exit":finish()

func _input(e):
	if e.is_action_pressed("pause"):
		match state:
			"play":audio.fx("pause");switch("pause")
			"pause","win":action("resume")
			"options":action("back")
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("stats"):
		settings.fps=1-int(settings.fps)
		ui.stats.visible=bool(settings.fps)
	elif state=="play":
		orbit.motion(e)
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
		if (cmd.flop and flop.elapsed>.24) or flop.elapsed>2.25:
			flop.stand(player,doll)
			flop=null
			audio.fx("ouch")
	elif cmd.flop:fall()
	else:
		hands.update(dt,cmd,player,orbit.yaw,orbit.pitch,world.props)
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
		doll.animate(dt,player,Vector2.ZERO,true)
	elif state=="play":
		var pivot=player.position+Vector3.UP*(1.076-.285*player.crouch)
		if flop:pivot=flop.core.position+Vector3.UP*.481
		else:doll.animate(dt,player,hands.pose,false)
		orbit.follow(pivot,dt)
		doll.visible=orbit.dist>.59
	shadow.position=(player.position if not flop else flop.core.position)*Vector3(1,0,1)+Vector3.UP*.024
