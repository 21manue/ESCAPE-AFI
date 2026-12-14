extends "res://scripts/prop.gd"
var puppet
# Chibi avatar for the puppet ("" = Pufi). Set before the node enters the tree.
var avatar=""
var clock=0.0
var rag
var rest=0.0
var physical:CollisionShape3D
var upright:CollisionShape3D
var walk=Vector3.ZERO
var hp=100.0
var turn_time=0.0
var next=0
var path=[Vector3(2.62,0,5.14),Vector3(.48,0,3.54),Vector3(1.81,0,.33),Vector3(3.21,0,2.1)]
var tag
func _ready():
	key="Mochi"
	title="Mochi"
	mass=6.9
	grips=2
	dims=Vector3(.84,1.44,.68)
	home=transform
	shade=get_parent().shade(1.33,1)
	super._ready()
	can_sleep=false
	physics_material_override.friction=.19
	physical=CollisionShape3D.new()
	physical.shape=SphereShape3D.new()
	physical.shape.radius=.353
	add_child(physical)
	upright=CollisionShape3D.new()
	upright.shape=CapsuleShape3D.new()
	upright.shape.radius=.325
	upright.shape.height=1.51
	add_child(upright)
	lock_rotation=true
	puppet=preload("res://scripts/puppet.gd").new()
	puppet.avatar=avatar
	puppet.friend=true
	add_child(puppet)
	puppet.position.y=-.751
	tag=get_parent().label(self,Vector3.UP*1.257,"MOCHI",.156,"ffe594",17)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	body_entered.connect(bump)
func bump(other):
	if not rag and other is RigidBody3D and other.linear_velocity.length()*minf(4,other.mass)>6.3:
		collapse.call_deferred()
func react(amount,dir):
	hp-=amount
	noise.emit("ouch",position)
	collapse()
	apply_central_impulse(dir*mass*3.1)
func collapse():
	rest=0
	if rag:return
	lock_rotation=false
	upright.disabled=true
	rag=preload("res://scripts/flop.gd").new()
	get_parent().add_child(rag)
	rag.core=self
	rag.pose_basis=puppet.global_basis.orthonormalized()
	global_basis=rag.pose_basis
	var rig=puppet.rig
	for name_id in ["Head","ArmL","ArmR","LegL","LegR"]:
		var id=rig.find_bone(name_id)
		var a=to_global(rig.get_bone_global_rest(id).origin-Vector3.UP*.751)
		var head=name_id=="Head"
		var pos=a+global_basis*Vector3.UP*(.24 if head else -.284)
		var limb=rag.piece(pos,.346 if head else .139,1.15 if head else .39)
		limb.add_collision_exception_with(self)
		limb.linear_velocity=linear_velocity
		limb.angular_velocity=Vector3(randf_range(-4,4),0,randf_range(-3,3))
		rag.bones[id]=limb
		var joint=PinJoint3D.new()
		rag.add_child(joint)
		joint.global_position=a
		joint.node_a=joint.get_path_to(self)
		joint.node_b=joint.get_path_to(limb)
	puppet.top_level=true
	tag.hide()
	puppet.expression(true)

func throw_limbs(v):
	if rag:
		for part in rag.bones.values():
			part.apply_central_impulse((v-part.linear_velocity)*part.mass)
func recover():
	var query=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=7
	query.shape=upright.shape
	query.exclude=[get_rid()]
	for i in 14:
		var candidate=position+Vector3.RIGHT.rotated(Vector3.UP,i*2.4)*sqrt(i)*.359
		var ray=PhysicsRayQueryParameters3D.create(candidate+Vector3.UP*.25,candidate+Vector3.DOWN*1.4,3,[get_rid()])
		var floor_hit=get_world_3d().direct_space_state.intersect_ray(ray)
		if not floor_hit:continue
		candidate.y=floor_hit.position.y+.77
		query.transform=Transform3D(Basis.IDENTITY,candidate)
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():continue
		rag.queue_free()
		rag=null
		home=Transform3D(Basis.IDENTITY,candidate)
		reset_item()
		lock_rotation=true
		upright.disabled=false
		puppet.top_level=false
		puppet.transform=Transform3D(Basis.IDENTITY,Vector3.DOWN*.751)
		puppet.rise=.72
		puppet.expression(false)
		hp=100
		tag.show()
		noise.emit("hop",position)
		return

func _physics_process(dt):
	super._physics_process(dt)
	clock+=dt
	if rag:
		rag.sync(dt,puppet)
		if carried or linear_velocity.length()>1.32:rest=0
		else:rest+=dt
		if rest>1.36:recover()
		return
	var diff=(path[next]-position).slide(Vector3.UP)
	turn_time+=dt
	if diff.length()<.39 or turn_time>5.3:
		next=(next+1)%path.size()
		turn_time=0
	var wish=diff.normalized()*.93 if turn_time>.94 else Vector3.ZERO
	walk=walk.lerp(wish,1-exp(-6*dt))
	apply_central_force(((walk-linear_velocity.slide(Vector3.UP))*mass*9).limit_length(84))
	puppet.patrol(dt,linear_velocity.slide(Vector3.UP))

