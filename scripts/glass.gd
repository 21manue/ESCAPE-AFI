extends RefCounted
# Breakable shop windows. Every pane is one instance of a group's "Glass" MultiMesh plus a
# StaticBody3D in the "pane" group whose metadata points back to that instance.
const HEAVY=2.5
const SPEED=3.6
const PUNCH=13.0

static func strong(mass:float,speed:float)->bool:
	return mass>=HEAVY and speed>=SPEED and mass*speed>=PUNCH

static func shatter(body:Node3D,at:Vector3,push:Vector3)->void:
	if not is_instance_valid(body) or not body.has_meta("pane") or body.is_queued_for_deletion():return
	var inst:=body.get_node_or_null(body.get_meta("mm")) as MultiMeshInstance3D
	var idx:int=body.get_meta("pane")
	var tree:=body.get_tree()
	body.remove_from_group("pane")
	body.queue_free()
	if inst==null or idx>=inst.multimesh.instance_count:return
	var local:=inst.multimesh.get_instance_transform(idx)
	var pane:=inst.global_transform*local
	var size:=local.basis.get_scale()
	inst.multimesh.set_instance_transform(idx,Transform3D(Basis.from_scale(Vector3.ZERO),local.origin))
	var root:=tree.current_scene
	var mat:Material=inst.material_override
	var axis_x:=pane.basis.x.normalized()
	var axis_y:=pane.basis.y.normalized()
	var normal:=pane.basis.z.normalized()
	if push.dot(normal)<0:normal=-normal
	# A dozen real shards fall and settle, then fade away; a cheap particle burst adds glitter.
	var count:=clampi(int(size.x*size.y*1.4),8,16)
	var mesh:=BoxMesh.new()
	mesh.size=Vector3(1,1,.025)
	for i in count:
		var shard:=RigidBody3D.new()
		shard.collision_layer=0
		shard.collision_mask=1
		shard.mass=.3
		shard.continuous_cd=true
		var s:=Vector3(randf_range(.12,.36),randf_range(.18,.5),1)
		var col:=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(s.x,s.y,.03)
		shard.add_child(col)
		var look:=MeshInstance3D.new()
		look.mesh=mesh
		look.scale=s
		look.material_override=mat
		look.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shard.add_child(look)
		root.add_child(shard)
		var off:=axis_x*randf_range(-.45,.45)*size.x+axis_y*randf_range(-.45,.45)*size.y
		var near:=at.lerp(pane.origin+off,.65)
		near-=normal*normal.dot(near-pane.origin)
		shard.global_transform=Transform3D(pane.basis.orthonormalized().rotated(normal,randf()*TAU),near)
		shard.linear_velocity=normal*randf_range(1.2,3.6)+push*.18+Vector3(randf_range(-1,1),randf_range(-.2,1.4),randf_range(-1,1))
		shard.angular_velocity=Vector3(randf_range(-9,9),randf_range(-9,9),randf_range(-9,9))
		var life:=tree.create_timer(randf_range(4.5,6.5))
		life.timeout.connect(func():if is_instance_valid(shard):shard.queue_free())
	var burst:=CPUParticles3D.new()
	burst.one_shot=true
	burst.emitting=false
	burst.amount=70
	burst.lifetime=1.3
	burst.explosiveness=.95
	var bit:=QuadMesh.new()
	bit.size=Vector2(.05,.05)
	var shine:=StandardMaterial3D.new()
	shine.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	shine.albedo_color=Color(.85,.96,1.0)
	bit.material=shine
	burst.mesh=bit
	burst.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	burst.emission_box_extents=Vector3(size.x*.4,size.y*.4,.05)
	burst.direction=Vector3(0,0,1)
	burst.spread=55
	burst.initial_velocity_min=1.5
	burst.initial_velocity_max=4.5
	burst.gravity=Vector3(0,-9.8,0)
	root.add_child(burst)
	burst.global_transform=Transform3D(Basis.looking_at(-normal,Vector3.UP) if absf(normal.y)<.9 else Basis.IDENTITY,pane.origin)
	burst.emitting=true
	tree.create_timer(2.0).timeout.connect(func():if is_instance_valid(burst):burst.queue_free())
