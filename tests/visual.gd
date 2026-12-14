extends RefCounted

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
	var movie=args.has("--movie")
	for i in (30 if movie else 65):await RenderingServer.frame_post_draw
	var cam=Camera3D.new()
	var mall=g.world.get_node("Mall")
	var lib=g.world.collection.library
	var found={}
	var by_shape={}
	for i in lib.size():by_shape[lib[i].get_aabb()]=i
	for node in g.world.find_children("*","MeshInstance3D",true,false)+g.world.find_children("*","MultiMeshInstance3D",true,false):
		var shape=node.mesh if node is MeshInstance3D else node.multimesh.mesh
		if shape==null:continue
		var idx=by_shape.get(shape.get_aabb(),-1)
		if idx>=0:found[idx]=true
	print("Studio in world ",found.size()," missing ",range(lib.size()).filter(func(i):return not found.has(i)))
	g.world.add_child(cam)
	var count=3 if movie else 22 if args.has("--quick") else 97
	var folder=OS.get_environment("AFI_TEST_DIR")+"/"
	if folder=="/":folder="user://"
	print("TAA ",tree.root.use_taa)
	print("DISPLAY ",tree.root.get_texture().get_size()," scale ",tree.root.scaling_3d_scale," ",RenderingServer.get_video_adapter_name())
	for view in [
		["Start"],["Coridor",52.1,-4.27,-8.5,23,-5.24,-10.6],["Court",-12,2.25,4,-25,1.9,-1],["Atrium",12,2.55,-4.4,28,2.15,0],["Galerie",17,1.93,-10.65,29,2.38,-16],["Vitrina",30.5,1.83,-16,30.5,2.1,-24],["Moda",27,1.62,18.55,29.3,1.97,24.8],["Carusel",-5,-4.48,-20,1,-5,-25],["Parter",17,-4.48,-6.4,29,-1.7,-2],["Terasa",-32.2,1.89,-1.5,-44,1.6,8],["TerasaSus",-64,13,-34,-38,0,4],["UsaTerasa",-20,1.8,1.2,-40,1.4,0],["TerasaBar",-44,1.9,-2,-34,1.2,16],["Exterior",128,-3.6,25,99,-1,0],["Rece",-4,-4.95,-38,-4,-5.24,-41],["Lumina",67,-4.82,-7.2,68,-4.76,-2.36],["Sic",59,-4.78,-7.4,60,-4.66,-3.15],["Haine",52.33,1.84,-19.05,48.9,1.19,-21.85],["Carti",42,-4.75,-17.85,38,-5,-22.1],["Nord",62,-4.65,-9.6,72,-2.26,-9.9],["Noapte",13.1,2.25,-3.6,27.2,2.6,-.6],
		["RulanteJos",26,-4.7,15,26,-3.2,0],["RulanteSus",26,1.75,-13,26,-.6,3],["BlocA",9,2.6,-13,30,.2,0],["RulanteB",82.5,-4.7,11,82.5,-3,-3],
		["Intrare",94,-4.6,-1,70,-2.6,-1],["Esplanada",-28.5,-4.6,8,2,-4.8,-3],["PortalCarusel",-12,-4.5,9,-31,-3.8,0],["CaruselNou",-33,-4.4,-14,-42,-5.4,8],
		["ZarvaJos",84,-4.6,4.5,84,-4.2,17],["ZarvaSus",84,1.7,5,84,-.4,16]]:
		if args.has("--fashion") and view[0] not in ["Haine","Moda","Carti"]:continue
		var fresh=["RulanteJos","RulanteSus","BlocA","RulanteB","Intrare","Esplanada","PortalCarusel","CaruselNou","ZarvaJos","ZarvaSus","Court","Atrium"]
		if args.has("--layout") and view[0] not in fresh:continue
		if args.has("--sample") and view[0] not in ["Start","Coridor","Atrium","Carusel","Parter"]:continue
		if view[0]=="Haine":
			g.player.position=mall.to_global(Vector3(50.2,.05,-20.82))
			g.player.velocity=Vector3.ZERO
			g.player.face=-PI*.5
		if view[0]=="Noapte":
			g.shift.transition()
			g.shift.relight(1.)
		if view.size()>1:
			g.ui.visible=false
			cam.fov=65
			cam.current=true
			cam.global_position=mall.to_global(Vector3(view[1],view[2],view[3]))
			cam.look_at(mall.to_global(Vector3(view[4],view[5],view[6])))
		for i in (14 if movie else 20):await RenderingServer.frame_post_draw
		var samples=[]
		var start=Time.get_ticks_usec()
		var t=start
		for i in count:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			samples.append((now-t)*.001)
			t=now
		samples.sort()
		print(view[0]," FPS %.1f median %.2f ms p95 %.2f ms" % [1e6*count/(t-start),samples[count/2],samples[int(count*.95)]]," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		tree.root.get_texture().get_image().save_png(folder+("Before" if args.has("--before") else "Glass")+view[0]+".png")
	g.switch("pause")
	cam.queue_free()
	for sound in g.audio.get_children():sound.stop()
	await tree.create_timer(.24).timeout
	tree.quit()
