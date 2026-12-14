extends SceneTree
# Prints the bounding box of every kit model.
func _init():
	for f in ["res://assets/Retail.glb","res://assets/Market.glb","res://assets/Workshop.glb","res://assets/Night.glb"]:
		var s=load(f).instantiate()
		for m in s.find_children("*","MeshInstance3D",true,false):
			var a=m.mesh.get_aabb()
			print(f.get_file().get_basename(),"_",m.name," %.2f %.2f %.2f" % [a.size.x,a.size.y,a.size.z])
		s.free()
	quit()
