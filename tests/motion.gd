extends RefCounted
# Frame times while walking through the mall and turning the camera, not from fixed views.
# Reports average FPS, 1% low and the worst frame per route segment and overall.
const ROUTE=[
	["Sus-Vest",Vector3(-22,.05,0),Vector3(8,.05,0)],
	["Sus-Atrium",Vector3(8,.05,0),Vector3(40,.05,-1)],
	["Sus-Est",Vector3(40,.05,-1),Vector3(80,.05,0)],
	["Terasa",Vector3(-26,.05,0),Vector3(-42,.05,6)],
	["Parter-Vest",Vector3(-2,-6.35,-8),Vector3(30,-6.35,-8.5)],
	["Parter-Est",Vector3(30,-6.35,-8.5),Vector3(70,-6.35,-9)],
	["Hyper",Vector3(-12,-6.35,-22),Vector3(4,-6.35,-30)],
]
func run(g):
	var tree=g.get_tree()
	var args=OS.get_cmdline_user_args()
	g.settings.quality=2 if args.has("--high") else (0 if args.has("--low") else 1)
	g.settings.vsync=0
	g.settings.size=2
	g.settings.full=0
	g.apply(true)
	for i in 12:await RenderingServer.frame_post_draw
	g.action("start")
	for i in 90:await RenderingServer.frame_post_draw
	var mall=g.world.get_node("Mall")
	var all=[]
	var speed=4.2
	var still=args.has("--still")
	var turn=not args.has("--noturn") and not still
	var move=not args.has("--nomove") and not still
	print("MOTION mode move=",move," turn=",turn)
	var active=0
	var procs=0
	for n in g.world.find_children("*","",true,false):
		if n.is_physics_processing():active+=1
		if n.is_processing():procs+=1
	print("MOTION physics callbacks ",active," process callbacks ",procs," bodies active ",Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)," pairs ",Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)," islands ",Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT))
	if args.has("--nocrowd"):
		for n in g.world.find_children("*","",true,false):
			if n.get_script() and n.get_script().resource_path.ends_with("crowd.gd"):n.set_physics_process(false);n.set_process(false)
			if n.get_script() and n.get_script().resource_path.ends_with("person.gd"):n.set_physics_process(false);n.set_process(false);n.visible=false
	if args.has("--hidecrowd") or args.has("--stopcrowd"):
		for n in g.world.find_children("*","",true,false):
			if n.get_script() and n.get_script().resource_path.ends_with("person.gd"):
				if args.has("--hidecrowd"):n.visible=false;n.shade.visible=false
				else:n.set_physics_process(false)
		if args.has("--stopcrowd"):g.crowd.set_physics_process(false)
	if args.has("--noprops"):
		for n in g.world.find_children("*","",true,false):
			if n.get_script() and n.get_script().resource_path.ends_with("prop.gd"):n.set_physics_process(false)
	for seg in ROUTE:
		var a=mall.to_global(seg[1])
		var b=mall.to_global(seg[2])
		var heading=atan2(a.x-b.x,a.z-b.z)
		g.player.position=a
		g.player.velocity=Vector3.ZERO
		for i in 20:await RenderingServer.frame_post_draw
		var samples=[]
		var proc=0.0
		var phys=0.0
		var calls=0.0
		var prims=0.0
		var t=Time.get_ticks_usec()
		var start=t
		var clock=0.0
		var length=a.distance_to(b)
		while true:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			var dt=(now-t)*1e-6
			samples.append((now-t)*.001)
			t=now
			clock+=dt
			var f=clampf(clock*speed/length,0,1)
			proc+=Performance.get_monitor(Performance.TIME_PROCESS)
			phys+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
			calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			prims+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			if move:g.player.position=a.lerp(b,f)
			g.player.velocity=Vector3.ZERO
			# A full turn in the first two seconds, then quick looks left and right.
			var look=TAU*clampf(clock/2.0,0,1)+sin(clock*2.3)*1.25
			if turn:
				g.orbit.yaw=heading+look
				g.orbit.pitch=sin(clock*1.1)*.25
			else:g.orbit.yaw=heading
			if f>=1.0:break
		var count=samples.size()
		all+=samples
		samples.sort()
		print("MOTION ",seg[0]," FPS %.1f  1%% low %.1f  worst %.1f ms  frames %d  cpu %.1f ms  phys %.1f ms  calls %d  prim %dk" % [1e6*count/(t-start),1000.0/samples[int(count*.99)],samples[-1],count,1000*proc/count,1000*phys/count,calls/count,prims/count/1000])
	all.sort()
	var total=0.0
	for s in all:total+=s
	print("MOTION TOTAL FPS %.1f  1%% low %.1f  0.1%% low %.1f  worst %.1f ms" % [1000.0*all.size()/total,1000.0/all[int(all.size()*.99)],1000.0/all[int(all.size()*.999)],all[-1]])
	g.switch("pause")
	tree.quit()
