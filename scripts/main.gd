extends Node3D
const Controls=preload("res://scripts/controls.gd")
const SIZES=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]
var orbit=preload("res://scripts/orbit.gd").new()
var audio=preload("res://scripts/audio.gd").new()
var ui=preload("res://scripts/interface.gd").new()
var settings={"Master":75,"Music":55,"Effects":82,"Ambience":75,"Character":77,"sens":88,"quality":1,"hero":0,"size":2,"full":0,"vsync":1,"fps":0}
var world
var player
var doll
# The two playable chibi heroes: boy and girl (assets/chibi, tools/chibi_rig.py).
const HEROES=["ChibiOrange","ChibiCat"]
var flop
var hands
var shift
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
var guide=preload("res://scripts/directory.gd").new()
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
	guide.g=self
	ui.base.add_child(guide)
	guide.hide()
	menu_cam.attributes=CameraAttributesPractical.new()
	menu_cam.attributes.dof_blur_far_enabled=true
	menu_cam.attributes.dof_blur_far_distance=2.71
	menu_cam.attributes.dof_blur_far_transition=4.5
	menu_cam.attributes.dof_blur_amount=.155
	menu_cam.fov=57
	build()
	apply(true)
	switch("home")
	if OS.get_cmdline_user_args().has("--visual"):
		validation=true
		tester=load("res://tests/visual.gd").new()
		tester.run(self)
	elif OS.get_cmdline_user_args().has("--audit"):
		validation=true
		tester=load("res://tests/audit.gd").new()
		tester.run(self)
	elif OS.get_cmdline_user_args().has("--motion"):
		validation=true
		tester=load("res://tests/motion.gd").new()
		tester.run(self)
	elif OS.get_cmdline_user_args().has("--tour"):
		validation=true
		tester=load("res://tests/tour.gd").new()
		tester.run(self)
	elif OS.get_cmdline_user_args().has("--probe"):
		validation=true
		tester=load("res://tests/probe.gd").new()
		tester.run(self)
	elif OS.get_cmdline_user_args().has("--verify"):
		validation=true
		tester=load("res://tests/playthrough.gd").new()
		tester.run(self)

func build():
	if world:
		bag.preview.dress(preload("res://scripts/items.gd").new())
		remove_child(world)
		world.queue_free()
	# The AFI mall is generated at start from scripts/afi (layout, shell, shops, placeholders).
	world=preload("res://scripts/market.gd").new()
	world.name="FoodCourt"
	add_child(world)
	world.process_mode=Node.PROCESS_MODE_PAUSABLE
	preload("res://scripts/workshop.gd").install(world)
	world.collection.finish(world)
	crowd=preload("res://scripts/crowd.gd").new()
	crowd.name="Crowd"
	world.add_child(crowd)
	crowd.setup(world,self)
	buddy=preload("res://scripts/mochi.gd").new()
	buddy.position=player_start()+Vector3(1.6,.75,1.2)
	world.add_child(buddy)
	world.props.append(buddy)
	items=preload("res://scripts/items.gd").new()
	if bag.preview.hats.is_empty():bag.preview.install(world.models,items,world.collection)
	bag.bind(items)
	actions=preload("res://scripts/actions.gd").new()
	actions.setup(self,items)
	player=preload("res://scripts/player.gd").new()
	world.add_child(player)
	doll=preload("res://scripts/puppet.gd").new()
	doll.avatar=HEROES[int(settings.hero)%HEROES.size()]
	player.add_child(doll)
	var rim=OmniLight3D.new()
	rim.name="Glow"
	rim.position=Vector3(0,2.38,.11)
	rim.omni_range=4.18
	rim.light_color=Color("ffe7c0")
	rim.light_energy=.24
	player.add_child(rim)
	doll.install(world.models,items,world.collection)
	shadow=world.shade(1.38,.98)
	flop=null
	celebration=0
	time_in_game=0
	ui.timer=0
	ui.hint.text=""
	hands=preload("res://scripts/hands.gd").new()
	shift=preload("res://scripts/shift.gd").new()
	shift.setup(self)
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
	ui.best=shift.best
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

func player_start():
	return preload("res://scripts/player.gd").START

func apply(window):
	for id in ["Master"]+audio.buses:audio.volume(id,settings[id]*.01)
	orbit.sensitivity=settings.sens*.01
	ui.stats.visible=bool(settings.fps)
	world.env.glow_enabled=settings.quality>0
	var high=int(settings.quality)
	world.collection.quality=high
	world.env.ssao_enabled=high>0
	# Real per-object shadows from nearby lamps on Medium/High; blob shadows only on Low.
	Engine.set_meta("blobs",high==0)
	Engine.set_meta("ambient",[.52,.36,.3][high])
	world.env.ambient_light_energy=Engine.get_meta("ambient")
	if shadow:shadow.visible=high==0
	if not world.has_meta("lamps"):
		world.set_meta("lamps",world.find_children("*","OmniLight3D",true,false)+world.find_children("*","SpotLight3D",true,false))
		world.set_meta("kits",world.find_children("Kit_*","MultiMeshInstance3D",true,false))
	shadow_slots=[0,3,6][high]
	render_scale=1.0
	for l in world.get_meta("lamps"):
		if not is_instance_valid(l):continue
		l.shadow_enabled=false
		l.distance_fade_shadow=[0.,9.,14.][high]
		l.distance_fade_begin=minf(l.distance_fade_begin,[11.,15.,18.][high])
	for k in world.get_meta("kits"):
		if is_instance_valid(k) and str(k.name).begins_with("Kit_Blob"):k.visible=high==0
	world.sun.shadow_caster_mask=0xFFFFF&~16
	world.sun.light_angular_distance=0
	world.env.ssr_enabled=high==2
	world.env.sdfgi_enabled=high==2
	world.env.volumetric_fog_enabled=high==2
	# No antialiasing and no reduced render buffer: TAA, FXAA and FSR all blurred the picture.
	get_viewport().use_taa=false
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED
	view_distance(high+1)
	world.sun.directional_shadow_max_distance=[19.,26.,34.][high]
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	# Keep the interface at native resolution. Balanced uses probe reflections
	# and a smaller render buffer with a temporal resolve on thin geometry.
	var ratio=1.0
	get_viewport().scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR if ratio<1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	get_viewport().scaling_3d_scale=ratio
	if not window or DisplayServer.get_name()=="headless":return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED)
	var mode=DisplayServer.WINDOW_MODE_FULLSCREEN if settings.full else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode()!=mode:DisplayServer.window_set_mode(mode)
	var sz=SIZES[int(settings.size)]
	if settings.full:
		get_viewport().scaling_3d_scale=clampf(float(sz.y)/DisplayServer.screen_get_size().y,.5,1.0)*ratio
	elif DisplayServer.window_get_size()!=sz:
		DisplayServer.window_set_size(sz)
		var rect=DisplayServer.screen_get_usable_rect()
		DisplayServer.window_set_position(rect.position+((rect.size-sz)/2).max(Vector2i.ZERO))

# View distance: how far full-detail meshes, the detailed texture copies and small props reach.
# The automatic mesh LOD of the Tripo models smears their UVs, so farther views lower the
# LOD threshold, push the near/far texture swap out and scale every visibility range.
func view_distance(level):
	level=clampi(level,0,3)
	get_viewport().mesh_lod_threshold=[1.0,.8,.5,.25][level]
	if "anisotropic_filtering_level" in get_viewport():
		get_viewport().anisotropic_filtering_level=[1,2,3,4][level]
	world.collection.reach=[7.8,14.0,24.0,48.0][level]
	world.collection.quality=world.collection.quality
	if not world.has_meta("ranged"):
		var list=[]
		for node in world.find_children("*","GeometryInstance3D",true,false):
			if node.visibility_range_end>0.0 and node.get_parent().name!="Detaliu" and node.name!="Detaliu":
				list.append([node,node.visibility_range_end])
		world.set_meta("ranged",list)
	var scale=[1.0,1.3,1.75,2.6][level]
	for row in world.get_meta("ranged"):
		if is_instance_valid(row[0]):row[0].visibility_range_end=row[1]*scale

func save():
	if validation:return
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
		player.position=Vector3(-10.0,.002,6.0)
		menu_cam.current=true
		for ob in world.targets:ob.marker.hide()
	else:orbit.cam.current=true
	if state=="play":
		Engine.max_fps=0
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	else:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	ui.display(state)
	bag.mode(state)
	guide.visible=state=="map"
	if guide.visible:
		guide.upper=player.position.y> -3
		guide.queue_redraw()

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
		"hero":
			settings.hero=1-int(settings.hero)
			save()
			var old=doll
			doll=preload("res://scripts/puppet.gd").new()
			doll.avatar=HEROES[int(settings.hero)]
			player.add_child(doll)
			doll.install(world.models,items,world.collection)
			old.queue_free()
			switch("home")
		"back":save();switch(previous)
		"exit":finish()

func _input(e):
	if e.is_action_pressed("map") and state in ["map","play"] and not flop:
		switch("play" if state=="map" else "map")
		return
	if state=="map":
		if e.is_action_pressed("pause"):switch("play")
		elif e.is_action_pressed("slot1") or e.is_action_pressed("slot2"):
			guide.upper=e.is_action_pressed("slot2")
			guide.queue_redraw()
		return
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
		if e.is_action_pressed("take"):shift.take()
		if e.is_action_pressed("mischief") and not flop:shift.interact()
		if e.is_action_pressed("skip_day") and not shift.night:
			shift.remaining=minf(4.0,shift.remaining)
			ui.toast("Se închide mallul!")

func finish():
	for b in audio.get_children():b.stop()
	await get_tree().create_timer(.1).timeout
	get_tree().quit()

func _notification(what):
	if not is_node_ready() or validation:return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if state=="play":switch("pause")
		Engine.max_fps=12
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
		Engine.max_fps=0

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
	shift.step(dt,cmd)
	if flop:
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
		if player.cooldown<=0 and player.is_on_floor() and player.velocity.length()>2.2 and celebration<=0:
			if player.position.distance_to(world.puddle)<.96:
				audio.fx("slip")
				fall()
			elif player.stumble>.42 and player.velocity.length()>5.5:fall()
	ui.update(dt,hands,flop!=null,items)

# Only the few shadow casting lamps nearest the camera really cast (omni shadows are the
# most expensive light feature); the set is re-picked a few times a second.
var shadow_slots=3
var shadow_clock=0.0
var lit=[]
func shadow_budget(dt):
	shadow_clock-=dt
	if shadow_clock>0 or not world.has_meta("lamps"):return
	shadow_clock=.35
	var eye=get_viewport().get_camera_3d().global_position
	var pool=[]
	for l in world.get_meta("lamps"):
		if is_instance_valid(l) and l.get_meta("cast",false) and l.is_visible_in_tree():
			var d=l.global_position.distance_squared_to(eye)
			if d<400:pool.append([d,l])
	pool.sort_custom(func(a,b):return a[0]<b[0])
	var want=[]
	for i in mini(shadow_slots,pool.size()):want.append(pool[i][1])
	for l in lit:if is_instance_valid(l) and not l in want:l.shadow_enabled=false
	for l in want:if not l.shadow_enabled:l.shadow_enabled=true
	lit=want
# Dynamic resolution: when the frame rate drops under the target the 3D buffer shrinks
# (FSR upscales it), and it grows back when there is headroom.
var render_scale=.87
var fps_clock=0.0
var fps_frames=0
var fps_target=58.0
func adapt(dt):
	fps_clock+=dt
	fps_frames+=1
	if fps_clock<1.0:return
	var fps=fps_frames/fps_clock
	fps_clock=0.0
	fps_frames=0
	# Dynamic resolution is off: a lower render scale made the game look blurry.
	if true:return
	var vp=get_viewport()
	var top=render_scale
	var cur=vp.scaling_3d_scale
	if fps<fps_target-4:cur=maxf(.55,cur-.06)
	elif fps>fps_target+14:cur=minf(top,cur+.03)
	if absf(cur-vp.scaling_3d_scale)>.001:
		vp.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR if cur<.999 else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale=cur
# Outline (inverted hull overlay) on the object the hands would pick up right now.
var outlined=null
var outline_mat:ShaderMaterial
func highlight(ob):
	if ob==outlined:return
	if is_instance_valid(outlined):
		for m in outlined.find_children("*","GeometryInstance3D",true,false):m.material_overlay=null
	outlined=ob
	if ob==null:return
	if outline_mat==null:
		outline_mat=ShaderMaterial.new()
		outline_mat.shader=load("res://assets/outline.gdshader")
	for m in ob.find_children("*","GeometryInstance3D",true,false):
		if m is MeshInstance3D or m is MultiMeshInstance3D:m.material_overlay=outline_mat
func _process(dt):
	if ui.stats.visible:ui.stats.text=str(Engine.get_frames_per_second())+" FPS"
	if menu_cam.current:
		doll.visible=true
		menu_time+=dt
		menu_cam.position=player.position+Vector3(-.879+.059*sin(menu_time*.7),1.095,2.035)
		menu_cam.rotation=Vector3(-.117,0,0)
		doll.animate(dt,player,null,true)
	elif state=="play":
		shadow_budget(dt)
		if settings.get("auto_res",true) and not validation:adapt(dt)
		var pivot=player.position+Vector3.UP*(1.076-.285*player.crouch)
		if flop:pivot=flop.core.position+Vector3.UP*.481
		elif orbit.first:
			doll.animate(dt,player,hands,false)
			pivot=player.position+Vector3.UP*(1.56-.42*player.crouch)+Vector3.FORWARD.rotated(Vector3.UP,orbit.yaw)*.12
			orbit.pull=0
		else:
			doll.animate(dt,player,hands,false)
			var offset=.76 if items.active()=="Splash" or hands.two or orbit.pitch>.29 else 0.0
			shoulder=lerpf(shoulder,offset,1-exp(-10*dt))
			orbit.pull=lerpf(orbit.pull,.79 if hands.two else 0.0,1-exp(-7*dt))
			var offset3=Vector3.RIGHT.rotated(Vector3.UP,orbit.yaw)*shoulder+Vector3.UP*maxf(0,orbit.pitch)*(1.77 if hands.held else .82)
			var test=PhysicsRayQueryParameters3D.create(pivot,pivot+offset3,1)
			if offset3.length()>.02 and world.get_world_3d().direct_space_state.intersect_ray(test).is_empty():pivot+=offset3
		orbit.follow(pivot,dt,orbit.first)
		doll.visible=orbit.dist>.59 and not orbit.first
		highlight(hands.nearest if not hands.held and not flop else null)
	var feet=player.position if not flop else flop.core.position
	shadow.position=Vector3(feet.x,world.surface_y(feet)+.024,feet.z)
