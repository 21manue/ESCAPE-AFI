extends Node3D
# A short-lived six-body skeleton drives the same visible bones as the walk cycle.
var core:RigidBody3D
var bones={}
var elapsed=0.0
var pose_basis:Basis
func piece(at:Vector3,r:float,m:float) -> RigidBody3D:
	var b=RigidBody3D.new()
	b.mass=m
	b.continuous_cd=true
	b.angular_damp=1.6
	b.collision_layer=8
	b.collision_mask=3
	add_child(b)
	b.global_transform=Transform3D(pose_basis,at)
	var col=CollisionShape3D.new()
	col.shape=SphereShape3D.new()
	col.shape.radius=r
	b.add_child(col)
	return b

func start(p,doll):
	p.collision_layer=0
	p.collision_mask=0
	pose_basis=Basis(Vector3.UP,p.face)
	var pos=p.position+Vector3.UP*.1
	core=piece(pos+Vector3.UP*.751,.352,4.8)
	var offset={"Head":Vector3(0,.248,0),"ArmL":Vector3(-.111,-.291,0),"ArmR":Vector3(.111,-.291,0),"LegL":Vector3(0,-.256,0),"LegR":Vector3(0,-.256,0)}
	var rig=doll.rig
	for name_id in offset:
		var id=rig.find_bone(name_id)
		var anchor=pos+pose_basis*rig.get_bone_global_rest(id).origin
		var is_head=name_id=="Head"
		var limb=piece(anchor+pose_basis*offset[name_id],.373 if is_head else .152,2 if is_head else .72)
		bones[id]=limb
		var pin=PinJoint3D.new()
		add_child(pin)
		pin.global_position=anchor
		pin.node_a=pin.get_path_to(core)
		pin.node_b=pin.get_path_to(limb)
		limb.linear_velocity=p.velocity*.78
	core.linear_velocity=p.velocity*.88+pose_basis*Vector3(.55,2.4,2.3)
	core.angular_velocity=pose_basis*Vector3(7,1,-2)
	doll.top_level=true
func sync(dt,doll):
	elapsed+=dt
	var rig=doll.rig
	doll.global_transform=core.global_transform.translated_local(Vector3.DOWN*.751)
	rig.reset_bone_poses()
	for id in bones:
		var rot=(core.basis.inverse()*bones[id].basis).get_rotation_quaternion()
		if rot.w<0:rot=-rot
		var limit=0.58 if rig.get_bone_name(id)=="Head" else 1.65
		rig.set_bone_pose_rotation(id,Quaternion.IDENTITY.slerp(rot,minf(1,limit/maxf(.001,rot.get_angle()))))

func stand(p,doll):
	var place=core.global_position
	var found=false
	var query=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=3
	query.shape=CapsuleShape3D.new()
	query.shape.height=1.56
	query.shape.radius=.34
	for i in 21:
		var candidate=place+Vector3.RIGHT.rotated(Vector3.UP,2.4*i)*sqrt(i)*.42
		candidate.y=p.get_parent().surface_y(candidate)+.049
		query.transform=Transform3D(Basis.IDENTITY,candidate+Vector3.UP*.788)
		if candidate.y> -11 and get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			p.position=candidate
			found=true
			break
	if not found:p.position=p.START
	p.velocity=Vector3.ZERO
	p.collision_layer=4
	p.collision_mask=3
	p.cooldown=2.3
	p.crouch=0
	doll.top_level=false
	doll.transform=Transform3D(Basis(Vector3.UP,p.face),Vector3.ZERO)
	doll.rise=.56
	queue_free()
