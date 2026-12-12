extends SceneTree
func _initialize():
	for p in ["Workshop","PufiPlus"]:
		var o=load("res://assets/"+p+".glb").instantiate()
		root.add_child(o)
		o.print_tree_pretty()
		for s in o.find_children("*","Skeleton3D",true,false):
			for i in s.get_bone_count(): print(s.get_bone_name(i)," ",s.get_bone_rest(i))
		for s in o.find_children("*","MeshInstance3D",true,false):
			if s.name=="Burger": print(s.mesh.get_aabb(),s.mesh.surface_get_arrays(0)[3][0])
		o.free()
	quit()