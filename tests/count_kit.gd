extends SceneTree
# Counts placed instances per mesh in the generated map.
func _init():
	var scene=load("res://scenes/Mall.scn").instantiate()
	var counts={}
	var lib={}
	for f in ["res://assets/Retail.glb","res://assets/Market.glb","res://assets/Workshop.glb","res://assets/Velvet.glb"]:
		var s=load(f).instantiate()
		for m in s.find_children("*","MeshInstance3D",true,false):lib[m.mesh]=m.name
		s.free()
	for n in scene.find_children("*","",true,false):
		var mesh=null
		var k=1
		if n is MeshInstance3D:mesh=n.mesh
		elif n is MultiMeshInstance3D and n.multimesh:
			mesh=n.multimesh.mesh;k=n.multimesh.instance_count
		if mesh==null:continue
		var name=lib.get(mesh,mesh.resource_name if mesh.resource_name!="" else mesh.resource_path.get_file())
		if name=="":continue
		counts[name]=counts.get(name,0)+k
	var keys=counts.keys()
	keys.sort_custom(func(a,b):return counts[a]>counts[b])
	for key in keys:print(key," ",counts[key])
	scene.free()
	quit()
