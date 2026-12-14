extends RefCounted
# Performance probe: measures a few heavy views, then repeats them with one feature disabled at a time.
# godot --path . --disable-vsync --resolution 1920x1080 -- --probe

func measure(tree,n=60):
	for i in 12:await RenderingServer.frame_post_draw
	var samples=[]
	var t=Time.get_ticks_usec()
	for i in n:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		samples.append((now-t)*.001)
		t=now
	samples.sort()
	return "%.2f(p%.1f/f%.1f)" % [samples[n/2],Performance.get_monitor(Performance.TIME_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000]

func run(g):
	var tree=g.get_tree()
	g.settings.quality=1
	g.settings.vsync=0
	g.settings.size=2
	g.settings.full=0
	g.apply(true)
	for i in 12:await RenderingServer.frame_post_draw
	g.action("start")
	for i in 60:await RenderingServer.frame_post_draw
	var w=g.world
	var lights=w.find_children("*","Light3D",true,false)
	var shadowed=lights.filter(func(l):return l.shadow_enabled and l.visible)
	var probes=w.find_children("*","ReflectionProbe",true,false)
	var parts=w.find_children("*","GPUParticles3D",true,false)+w.find_children("*","CPUParticles3D",true,false)
	var skels=w.find_children("*","Skeleton3D",true,false)
	var meshes=w.find_children("*","MeshInstance3D",true,false)
	var mms=w.find_children("*","MultiMeshInstance3D",true,false)
	var casting=meshes.filter(func(m):return m.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	print("lights ",lights.size()," shadowed ",shadowed.size()," probes ",probes.size()," particles ",parts.size()," skeletons ",skels.size()," meshes ",meshes.size()," casting ",casting.size()," multimesh ",mms.size())
	for l in shadowed:print("  shadow light ",l.get_class()," ",l.get_path())
	for i in 30:await RenderingServer.frame_post_draw
	print("process ms ",Performance.get_monitor(Performance.TIME_PROCESS)*1000," physics ms ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000," nav ms ",Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)*1000," active bodies ",Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)," collision pairs ",Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)," islands ",Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT)," objects ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," physics fps ",Engine.physics_ticks_per_second)
	RenderingServer.viewport_set_measure_render_time(tree.root.get_viewport_rid(),true)
	for i in 30:await RenderingServer.frame_post_draw
	print("render cpu ms ",RenderingServer.viewport_get_measured_render_time_cpu(tree.root.get_viewport_rid())+RenderingServer.get_frame_setup_time_cpu()," gpu ms ",RenderingServer.viewport_get_measured_render_time_gpu(tree.root.get_viewport_rid()))
	var procs={}
	for n in w.find_children("*","",true,false):
		if n.is_processing() or n.is_physics_processing():
			var k=str(n.get_script().resource_path) if n.get_script() else n.get_class()
			procs[k]=procs.get(k,0)+1
	print("processing nodes ",procs)
	var cam=Camera3D.new()
	w.add_child(cam)
	var mall=w.get_node("Mall")
	g.ui.visible=false
	var views={"Start":null}
	var env=w.env
	var crowd=g.crowd if g.get("crowd") else null
	var people=w.find_children("*","",true,false).filter(func(n):return n.get_script()!=null and str(n.get_script().resource_path).ends_with("person.gd"))
	var props=w.find_children("*","",true,false).filter(func(n):return n.get_script()!=null and str(n.get_script().resource_path).ends_with("prop.gd"))
	for i in 120:await RenderingServer.frame_post_draw
	var live=props.filter(func(n):return n.is_physics_processing())
	var kinds={}
	for n in live:kinds["%s sleep=%s disp=%s frz=%s marker=%s can=%s" % [n.get_script().resource_path.get_file(),n.sleeping,n.displayed,n.freeze,n.marker!=null,n.can_sleep]]=kinds.get("%s sleep=%s disp=%s frz=%s marker=%s can=%s" % [n.get_script().resource_path.get_file(),n.sleeping,n.displayed,n.freeze,n.marker!=null,n.can_sleep],0)+1
	print("processing props ",live.size()," ",kinds)
	for n in live.slice(0,8):print("  ",n.key," v=",n.linear_velocity.length()," w=",n.angular_velocity.length()," mode=",n.freeze_mode," parent=",n.get_parent().name," pos=",n.global_position)
	var test=live[0]
	test.sleeping=true
	await tree.physics_frame
	await tree.physics_frame
	print("after forced sleep ",test.sleeping)
	print("crowd node ",crowd," people ",people.size()," props ",props.size())
	var toggles={
		"base":[func():pass,func():pass],
		"crowd_script":[func():crowd.set_physics_process(false),func():crowd.set_physics_process(true)],
		"people_script":[func():for n in people:n.set_physics_process(false),func():for n in people:n.set_physics_process(true)],
		"props_script":[func():for n in props:n.set_physics_process(false),func():for n in props:n.set_physics_process(true)],
		"skeletons":[func():for k in skels:k.process_mode=Node.PROCESS_MODE_DISABLED,func():for k in skels:k.process_mode=Node.PROCESS_MODE_INHERIT],
		"crowd_hidden":[func():for k in skels:k.get_parent().visible=false,func():for k in skels:k.get_parent().visible=true],
		"main_phys":[func():g.set_physics_process(false),func():g.set_physics_process(true)],
		"physics_off":[func():PhysicsServer3D.set_active(false),func():PhysicsServer3D.set_active(true)],
		"ui":[func():g.ui.visible=false,func():g.ui.visible=true],
	}
	for v in views:
		if views[v]==null:
			cam.current=false
			g.ui.visible=true
		else:
			g.ui.visible=false
			var p=views[v]
			cam.fov=65
			cam.current=true
			cam.global_position=mall.to_global(Vector3(p[0],p[1],p[2]))
			cam.look_at(mall.to_global(Vector3(p[3],p[4],p[5])))
		var line=v
		for t in toggles:
			toggles[t][0].call()
			var ms=await measure(tree)
			toggles[t][1].call()
			line+="  %s %s" % [t,ms]
		print(line)
	tree.quit()
