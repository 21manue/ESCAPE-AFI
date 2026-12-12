extends RefCounted
var held=[null,null]
var toggle=[false,false]
var prev=[false,false]
var nearest
var pose:=Vector2.ZERO
var weight:=0.0
var actor
signal fx(id:String)
signal tossed
func parts():
	return held.filter(func(x):return x!=null)

func update(dt,cmd,player,angle,pitch,props):
	actor=player
	var origin=player.position+Vector3.UP*(.88-player.crouch*.31)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,angle)
	var side=forward.cross(Vector3.UP)
	nearest=null
	var score=99.0
	for ob in props:
		if ob.served or ob.carried:continue
		var delta=ob.position-origin
		var distance=delta.length()
		var alignment=forward.dot(delta.normalized())
		if distance>1.92+minf(.62,ob.dims.x*.42) or alignment<-.38:continue
		var rank=distance-.87*alignment-.62*float(ob.quest)
		if rank<score:
			var ray=PhysicsRayQueryParameters3D.create(origin,ob.position,1)
			if player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				score=rank
				nearest=ob
	for i in 2:
		if not cmd.hands[i] and not toggle[i]:release(i)
		if cmd.hands[i] and not prev[i] and not held[i] and nearest:
			take(i,nearest,false)
			nearest=null
		prev[i]=cmd.hands[i]
	if cmd.take:
		if parts().size()>0:drop_all()
		elif nearest:
			take(0,nearest,true)
			nearest=null
	if cmd.throw and parts().size()>0:
		tossed.emit()
		fx.emit("throw")
		for i in 2:
			if not held[i]:continue
			var ob=held[i]
			release(i,true)
			ob.linear_velocity=forward*clampf(12.0-ob.mass*.85,3.8,11.8)+Vector3.UP*clampf(4.0-pitch*4-ob.mass*.19,1,7)
			ob.angular_velocity=side*minf(6,7.0/ob.mass)
	weight=0
	pose=Vector2.ZERO
	for i in 2:
		var ob=held[i]
		if not ob:continue
		weight+=ob.mass
		pose[1-i]=1.0
		var large=ob.dims.x>.94 or ob.mass>5
		if large:pose=Vector2.ONE
		var offset=.45*(2*i-1) if not large or parts().size()>1 else 0.0
		var goal=origin+forward*(.65+ob.dims.z*.42)+side*offset
		goal.y+=clampf(-pitch*.63,-.23,.56)+maxf(0,ob.dims.y-.61)*.36
		if ob.mass>=8:goal.y=ob.dims.y*.5+.014
		var diff=goal-ob.position
		if diff.length()>3.25:release(i);continue
		var response=clampf(17.0-.76*ob.mass,5,16)
		ob.linear_velocity=(diff*response+player.velocity*.64).limit_length(11)
		var rot=(Basis(Vector3.UP,angle)*ob.global_basis.inverse()).get_rotation_quaternion()
		if rot.w<0:rot=-rot
		ob.angular_velocity=(Vector3(rot.x,rot.y,rot.z)*11).limit_length(6)

func take(i,ob,latched):
	ob.add_collision_exception_with(actor)
	ob.carried=true
	ob.sleeping=false
	ob.gravity_scale=0.0
	toggle[i]=latched
	held[i]=ob
	fx.emit("take")
func release(i,quiet=false):
	var ob=held[i]
	if ob:
		ob.remove_collision_exception_with(actor)
		ob.carried=false
		ob.gravity_scale=1
		ob.linear_velocity=ob.linear_velocity.limit_length(5)
		held[i]=null
		toggle[i]=false
		if not quiet:fx.emit("drop")
func drop_all():
	for i in 2:release(i)
func forget(ob):
	for i in 2:
		if held[i]==ob:release(i,true)
