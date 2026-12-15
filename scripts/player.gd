extends CharacterBody3D
# Inside the main west entrance of the AFI mall, ground floor (scripts/afi/layout.gd: px 6, py 38).
const START=Vector3(-61,-6.35,0)
@export var speed:=4.3
@export var sprint:=7.4
var face:=PI
var crouch:=0.0
var air_jump=true
var flip=0.0
var focus=0.0
var grace:=0.0
var queue_jump:=0.0
var cooldown:=0.0
var landed:=0.0
var step:=0.0
var stumble:=0.0
var shape:=CollisionShape3D.new()
var capsule:=CapsuleShape3D.new()
signal fx(id:String)
func _ready():
	collision_layer=4
	collision_mask=3
	capsule.radius=0.33
	capsule.height=1.54
	shape.shape=capsule
	shape.position.y=0.77
	add_child(shape)
	floor_snap_length=0.21
	position=START

func advance(dt:float,cmd:Dictionary,weight:float,yaw:float):
	flip=maxf(0,flip-dt)
	focus=maxf(0,focus-dt)
	cooldown=maxf(0,cooldown-dt)
	stumble=maxf(0,stumble-dt)
	landed=maxf(0,landed-dt)
	var low:bool=cmd.low
	if crouch>0 and not low:
		var ray=PhysicsRayQueryParameters3D.create(position+Vector3.UP*0.85,position+Vector3.UP*1.58,3)
		low=not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	crouch=move_toward(crouch,float(low),dt*6.0)
	capsule.height=1.54-0.5*crouch
	shape.position.y=capsule.height/2.0
	var dir:Vector3=cmd.dir
	var goal=dir*(2.2 if low else (sprint if cmd.run else speed))*clampf(1.0-weight*0.04,0.43,1.0)
	if dir.length()>0.05 or weight>0 or focus>0:
		face=lerp_angle(face,yaw+PI if weight>0 or focus>0 else atan2(dir.x,dir.z),1-exp(-16*dt))
	var grounded=is_on_floor()
	if grounded:air_jump=true
	grace=0.105 if grounded else maxf(0,grace-dt)
	queue_jump=0.13 if cmd.jump else maxf(queue_jump-dt,0)
	var v=Vector3(velocity.x,0,velocity.z).move_toward(goal,(32 if grounded else 12)*dt)
	velocity=Vector3(v.x,velocity.y-21*dt,v.z)
	if grace>0 and queue_jump>0 and not low:
		velocity.y=6.9
		queue_jump=0
		grace=0
		fx.emit("hop")
	elif cmd.jump and air_jump and not low and not grounded:
		velocity.y=7.65
		queue_jump=0
		air_jump=false
		flip=.51
		fx.emit("air")
	var down=velocity.y
	if grounded and v.length()>0.2 and down<=0:
		var probe=v.normalized()*0.13
		var raised=global_transform.translated(Vector3.UP*0.17)
		if test_move(global_transform,probe) and not test_move(global_transform,Vector3.UP*0.17) and not test_move(raised,probe):
			position.y+=0.17
	move_and_slide()
	for i in get_slide_collision_count():
		var hit=get_slide_collision(i)
		var b=hit.get_collider()
		if b is RigidBody3D and hit.get_normal().y>=.6:
			b.apply_impulse(Vector3.DOWN*(.13+minf(5,maxf(0,-down-1))*.42),hit.get_position()-b.position)
			if b.mass<1.6 and v.length()>1.3:b.apply_central_impulse(v*.125)
		elif b is RigidBody3D:
			var n=-hit.get_normal().slide(Vector3.UP).normalized()
			var closing=clampf((v-b.linear_velocity).dot(n),0,8)
			var shove=(n+Vector3.UP*(.19 if b.mass<2 else .025))*closing*minf(1.95,b.mass*.63)
			b.apply_impulse(shove,(hit.get_position()-b.position)*.56)
			if b.has_method("collapse") and closing>4.5:b.collapse()
			if v.length()>5.7 and b.mass>4: stumble=0.45
	if is_on_floor():
		if down < -3.2:
			flip=0
			landed=0.22
			fx.emit("land")
		step+=v.length()*dt
		if step>1.55:
			step=0
			fx.emit("run" if v.length()>5 else "step")
	if position.y < -13 or abs(position.x)>150 or position.z>120 or position.z< -250:
		position=START
		velocity=Vector3.ZERO
