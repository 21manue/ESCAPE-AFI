extends SceneTree
# Generates the editable scene once. Do not run over manual changes.
func _initialize():run.call_deferred()
func own(n,stage):
	for obj in n.get_children():
		var label=obj.get_class() if str(obj.name).begins_with("@") else str(obj.name)
		if obj is RigidBody3D:label=("Order_" if obj.quest else "Prop_")+obj.key
		if obj is MeshInstance3D and not obj.mesh.resource_name.is_empty():label=obj.mesh.resource_name
		if obj is Label3D:label="Sign"
		if str(obj.name).begins_with("@") or obj is RigidBody3D:
			obj.name=label+"_"+str(obj.get_index())
		obj.owner=stage
		own(obj,stage)
func run():
	if DisplayServer.get_name()=="headless":
		push_error("Build the MultiMesh buffers with a graphics driver. Use --minimized.")
		quit(1)
		return
	var stage=load("res://scripts/market.gd").new()
	stage.name="FoodCourt"
	root.add_child(stage)
	stage.process_mode=Node.PROCESS_MODE_PAUSABLE
	# Bake the optional navigation surface from the same occupancy tests used by the crowd.
	# Snapshot before advancing the physics clock so props stay on their original pivots.
	own(stage,stage)
	var packed=PackedScene.new()
	var result=packed.pack(stage)
	if result==OK:result=ResourceSaver.save(packed,"res://scenes/Mall.scn",ResourceSaver.FLAG_COMPRESS)
	print("FoodCourt scene save=",result," objects=",stage.get_child_count())
	if result==OK:
		await physics_frame
		await physics_frame
		var grid=preload("res://scripts/paths.gd").new()
		while not grid.done:grid.bake(stage)
		result=save_navigation(grid)
	quit(result)
func save_navigation(grid):
	var surface=NavigationMesh.new()
	surface.agent_height=1.55
	surface.agent_radius=.34
	var graph=grid.graph
	var vertices=PackedVector3Array()
	var index={}
	var ids=graph.get_point_ids()
	for k in ids:
		# The first step also has a duplicate floor sample at the metro portals.
		# Keep the point from the stairs strip and join it to the next floor row once.
		var pos=graph.get_point_position(k)
		var x=roundi(pos.x)
		var z=roundi(pos.z)
		if k==grid.id(x,z,0):
			if z in [-116,-148] and x>=-25 and x<=-21:continue
			if z==-27 and x in [5,6]:continue
		index[k]=vertices.size()
		vertices.append(graph.get_point_position(k))
	surface.vertices=vertices
	for i in ids:
		var j=i+1
		var l=i+112
		var k=l+1
		if not (index.has(i) and index.has(j) and index.has(k) and index.has(l)):continue
		if graph.are_points_connected(i,j) and graph.are_points_connected(j,k) and graph.are_points_connected(k,l) and graph.are_points_connected(l,i):
			surface.add_polygon(PackedInt32Array([index[i],index[j],index[k],index[l]]))
	# Connect adjacent strips across level boundaries with the same landing edges as the A* graph.
	for row in [[-27,1,-26,0,5,6],[-116,2,-115,0,-25,-21],[-149,0,-148,2,-25,-21]]:
		for x in range(row[4],row[5]):
			var i=grid.id(x,row[0],row[1])
			var j=grid.id(x,row[2],row[3])
			if index.has(i) and index.has(j) and index.has(i+1) and index.has(j+1) and graph.are_points_connected(i,j) and graph.are_points_connected(i+1,j+1):
				surface.add_polygon(PackedInt32Array([index[i],index[i+1],index[j+1],index[j]]))
	print("Navigation polygons ",surface.get_polygon_count())
	return ResourceSaver.save(surface,"res://scenes/Pasaje.res",ResourceSaver.FLAG_COMPRESS)
