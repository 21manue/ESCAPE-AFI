extends "res://tests/gallery.gd"

func run():
	if DisplayServer.get_name()=="headless":
		print("Requires a renderer to read saved MultiMesh transforms")
		quit(2)
		return
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.validation=true
	game.action("start")
	plan=game.world.get_node("Mall")
	await wait_for(70)
	var displays=0
	var tested=0
	for shop in plan.get_children():
		if not shop.has_meta("store"):continue
		for node in shop.get_children():
			if node.name not in ["Kit_Studio10","Kit_Studio11","Kit_Studio13"]:continue
			var mm=node.multimesh
			var size=mm.mesh.get_aabb()
			for i in mm.instance_count:
				var xf=mm.get_instance_transform(i)
				var bounds=xf*size
				displays+=1
				if absf(bounds.position.y)>.01 or bounds.size.y<2.05 or bounds.size.y>2.36:
					check(false,"height "+shop.name+" "+str(bounds))
				var q=PhysicsShapeQueryParameters3D.new()
				q.collision_mask=1
				q.shape=CapsuleShape3D.new()
				q.shape.height=1.55
				q.shape.radius=.34
				var found=false
				for fraction in [.5,.26,.74]:
					var center=xf*Vector3(lerpf(size.position.x,size.end.x,fraction),size.get_center().y,size.end.z)
					center+=xf.basis.z.normalized()*.58
					center.y=.804
					q.transform=Transform3D(Basis.IDENTITY,shop.to_global(center))
					if root.world_3d.direct_space_state.intersect_shape(q,1).is_empty():
						found=true
						break
				if found:tested+=1
				else:check(false,"access "+shop.name+" "+str(i))
	check(displays>0 and displays==tested,"accessible clothing displays "+str(tested)+"/"+str(displays))
	await walk(Vector3(50.26,0,-19.5),Vector3(50.26,0,-24.4))
	print("WARDROBE END failures=",errors)
	game.switch("pause")
	for audio in game.audio.get_children():audio.stop()
	quit(errors)
