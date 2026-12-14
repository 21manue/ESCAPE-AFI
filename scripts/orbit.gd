extends Node3D
var cam := Camera3D.new()
var sensitivity := 1.0
var yaw := 0.0
var pitch := -0.26
var zoom := 4.1
var dist := 4.1
var pull=0.0
# Scrolling in past the closest third person distance switches to first person.
var first=false
var probe := SphereShape3D.new()
func _ready():
	top_level=true
	cam.fov=62
	cam.near=0.045
	add_child(cam)
	probe.radius=0.2
func motion(e):
	if e is InputEventMouseMotion:
		yaw-=e.relative.x*0.003*sensitivity
		pitch=clampf(pitch-e.relative.y*0.0028*sensitivity,-1.32,1.32)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==4:
			if zoom<=2.16:first=true
			zoom=maxf(2.15,zoom-0.42)
		if e.button_index==5:
			if first:first=false
			else:zoom=minf(6.7,zoom+0.42)
func follow(point:Vector3,dt:float,snap:=false):
	rotation=Vector3(pitch,yaw,0)
	global_position=point if snap else global_position.lerp(point,1-exp(-27*dt))
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=probe
	q.transform=Transform3D(Basis.IDENTITY,global_position)
	var distance=0.0 if first else zoom+pull
	q.motion=basis.z*distance
	q.collision_mask=1
	var safe:=maxf(0.05,get_world_3d().direct_space_state.cast_motion(q)[0]*distance-0.04)
	dist=safe if snap else minf(safe,lerpf(dist,safe,1-exp(-9*dt)))
	cam.position=Vector3(0,0,dist)
