extends SceneTree
# Regression test for civilians resuming a stale leg over the atrium at dawn.
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://scenes/Main.tscn").instantiate()
	root.add_child(g)
	g.validation=true
	g.action("start")
	var missing={}
	var samples=0
	var seen={}
	for i in 1020:
		await physics_frame
		if i in [180,290,592,700]:g.shift.transition()
		if i<90 or i%10 or g.shift.night:continue
		for n in g.crowd.npcs:
			if n.role in ["sitter","staff"] or n.actor.rag or n.actor.shelved:continue
			var p=n.actor.global_position-Vector3.UP*.755
			var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.26,p-Vector3.UP*.24,1)
			var hit=g.world.get_world_3d().direct_space_state.intersect_ray(ray)
			seen[n.id]=true
			samples+=1
			if (not hit or hit.normal.y<.68) and not missing.has(n.id):
				missing[n.id]=p
				print("FAIL ",n.id," ",n.role," at ",p," tick ",i)
	print("FOOTING actors=",seen.size()," samples=",samples," day=",g.shift.day," failures=",missing.size())
	quit(0 if missing.is_empty() and seen.size()>=45 and g.shift.day==3 else 1)
