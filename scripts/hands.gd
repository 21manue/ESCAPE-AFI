extends RefCounted
var held
var nearby=[]
var sampled_at=Vector3.INF
var refresh=0.0
var nearest
var two=false
var weight=0.0
var actor
var reach=0.0
var extra=0.0
var target:Vector3
var spin:Basis
var strength=1.0
var last_yaw=0.0
var locked=false
var lift=0.0
# Swing: how fast the hand point travels (smoothed). Letting go mid-swing flings the object.
var swing=Vector3.ZERO
var last_target=Vector3.INF
const SWING_MIN=2.2
const SWING_GAIN=1.7
signal fx(id:String)
signal tossed

func motion(e,orbit):
	if held and e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
		extra=clampf(extra+(.24 if e.button_index==4 else -.24),-.18,2.38)
	elif held and e is InputEventMouseMotion and Input.is_action_pressed("rotate_item"):
		var right=Vector3.RIGHT.rotated(Vector3.UP,orbit.yaw)
		spin=(Basis(Vector3.UP,-e.relative.x*.012)*Basis(right,-e.relative.y*.012)*spin).orthonormalized()
	else:orbit.motion(e)

func update(dt,cmd,p,yaw,pitch,props):
	actor=p
	var forward=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var right=forward.cross(Vector3.UP)
	var look=forward*cos(pitch)+Vector3.UP*sin(pitch)
	var origin=p.position+Vector3.UP*(.95-p.crouch*.31)
	nearest=null
	if not cmd.grip:
		locked=false
		if held and swing.length()>SWING_MIN:fling(held,look,right)
		else:drop_all()
	if not held:
		refresh-=dt
		if refresh<=0 or cmd.start or sampled_at.distance_squared_to(origin)>1.0:
			sampled_at=origin
			nearby.clear()
			refresh=.098
			for ob in props:
				if origin.distance_squared_to(ob.position)<42:nearby.append(ob)
		var score=99.0
		for ob in nearby:
			if ob.served or ob.carried or ob.shelved or origin.distance_squared_to(ob.position)>24:continue
			var point=ob.to_global(ob.to_local(origin).clamp(-ob.dims*.5,ob.dims*.5))
			var delta=point-origin
			var dist=delta.length()
			var alignment=look.dot(delta.normalized())
			if dist>2.14 or (alignment<.12 and dist>.91):continue
			var center=look.dot(origin.direction_to(ob.position))
			var rank=dist*.86-1.12*alignment-1.19*center-.21*float(ob.quest)
			if center>.98 and ob.has_method("collapse"):rank-=.9
			if rank<score:
				var ray=PhysicsRayQueryParameters3D.create(origin,point,3,[ob.get_rid()])
				if p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
					score=rank
					nearest=ob
		if cmd.grip and cmd.start and not locked and nearest:take(nearest,yaw)
	if not held:return
	var o=held
	if cmd.throw:
		var spd=launch_speed(o)
		tossed.emit()
		drop_all(true)
		# Cancel drift so a sudden camera flick still launches along the sight line.
		o.apply_central_impulse((look*spd-o.linear_velocity)*o.mass)
		if o.has_method("throw_limbs"):o.throw_limbs(look*spd)
		o.apply_torque_impulse((right+.26*Vector3.UP)*minf(.85,o.mass*.09))
		fx.emit("throw")
		return
	spin=(Basis(Vector3.UP,yaw-last_yaw)*spin).orthonormalized()
	last_yaw=yaw
	reach=lerpf(reach,extra,1-exp(-11*dt))
	var extent=spin.transposed()*forward
	var pad=extent.abs().dot(o.dims*.5)
	var half=(spin.transposed()*Vector3.UP).abs().dot(o.dims*.5)
	var high=clampf(4.0-.084*weight-.18*o.dims.length(),.46,3.8)*strength
	var base=.51+pad
	var y=origin.y+(.19 if two else .015)+sin(pitch)*((high+.42*reach) if pitch>0 else 1.49)
	var ceiling=p.position.y+minf(4.95,1.19+high+.38*reach)
	var ground=p.get_parent().surface_y(p.position)
	y=clampf(y,ground+half+.028,maxf(ground+half+.028,ceiling))
	if weight>=o.drag_threshold*strength:y=ground+half+.012
	lift=clampf((y-origin.y)*.65,0,1)
	var distance=base+reach*maxf(.42,cos(pitch))-.31*lift
	target=Vector3(origin.x,y,origin.z)+forward*distance-right*(0 if two else .42)
	# Track the hand's own travel (mouse sweep), not the player's walking speed.
	if last_target!=Vector3.INF and dt>0:
		var hand_v=(target-last_target)/dt-p.velocity
		swing=swing.lerp(hand_v,1-exp(-dt/.06))
	last_target=target
	var delta=target-o.position
	if delta.length()>4.6 or o.position.distance_to(p.position)>6.9:
		drop_all()
		return
	var gain=clampf(22.0-weight*.515,8.0,22.0)
	var wanted=(delta*gain+p.velocity*.54).limit_length(clampf(13-weight*.34,4,13))
	var force=((wanted-o.linear_velocity)*gain*1.52+Vector3.UP*9.8)*o.mass
	o.apply_central_force(force.limit_length(minf(o.max_force*strength,weight*138)))
	var q=(spin*o.global_basis.inverse()).get_rotation_quaternion()
	if q.w<0:q=-q
	var desired=(Vector3(q.x,q.y,q.z)*17).limit_length(6.7)
	var inertia=o.get_inverse_inertia_tensor()
	if absf(inertia.determinant())>.00000001:
		var torque=inertia.inverse()*((desired-o.angular_velocity)*17)
		o.apply_torque(torque.limit_length(44+weight*8))

func launch_speed(o):
	var hands_multiplier=1.14 if two else 1.0
	return clampf(17.5*strength*hands_multiplier/(1.0+o.mass*.127+o.dims.length()*.147)/o.difficulty,1.25,17.4)
# Release during a swing: the object leaves along the sweep, as fast as the sweep (scaled by
# how hard this object can be thrown at all), carrying the player's own speed too.
func fling(o,look,right):
	var cap=launch_speed(o)*1.45
	var speed=minf(swing.length()*SWING_GAIN,cap)
	var dir=(swing.normalized()+look*.35).normalized()
	var v=dir*speed+actor.velocity*.6+Vector3.UP*speed*.06
	tossed.emit()
	drop_all(true)
	o.apply_central_impulse((v-o.linear_velocity)*o.mass)
	if o.has_method("throw_limbs"):o.throw_limbs(v)
	o.apply_torque_impulse(swing.cross(Vector3.UP).normalized()*-minf(1.2,o.mass*.12))
	fx.emit("throw")
func take(ob,yaw):
	held=ob
	swing=Vector3.ZERO
	last_target=Vector3.INF
	last_yaw=yaw
	spin=ob.global_basis
	target=ob.position
	weight=ob.mass
	two=ob.grips==2 or (ob.grips==0 and (weight>=3 or ob.dims.length()>1.38))
	extra=0
	reach=0
	ob.add_collision_exception_with(actor)
	if ob.displayed:ob.freeze=false;ob.displayed=false;ob.set_physics_process(true)
	ob.carried=true
	ob.sleeping=false
	if ob.has_method("wake"):ob.wake()
	ob.continuous_cd=true
	if ob.has_method("collapse"):
		ob.collapse()
		spin=ob.global_basis
	fx.emit("take")
func drop_all(quiet=false):
	if not held:return
	held.remove_collision_exception_with(actor)
	held.carried=false
	held=null
	weight=0
	two=false
	lift=0
	locked=true
	if not quiet:fx.emit("drop")
func forget(ob):
	if held==ob:drop_all(true)
