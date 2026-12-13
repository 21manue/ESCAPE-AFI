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
	own(stage,stage)
	var packed=PackedScene.new()
	var result=packed.pack(stage)
	if result==OK:result=ResourceSaver.save(packed,"res://scenes/Mall.scn",ResourceSaver.FLAG_COMPRESS)
	print("FoodCourt scene save=",result," objects=",stage.get_child_count())
	quit(result)
