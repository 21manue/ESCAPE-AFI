extends Node3D
var rig:Skeleton3D
var time:=0.0
var phase:=0.0
var gait:=0.0
var grab=Vector2.ZERO
var toss:=0.0
var joy:=0.0
var rise:=0.0
var selected=false

func _ready():
	var model=preload("res://assets/Pufi.glb").instantiate()
	add_child(model)
	var toy=StandardMaterial3D.new()
	toy.vertex_color_use_as_albedo=true
	toy.vertex_color_is_srgb=false
	toy.roughness=.58
	model.find_children("*","MeshInstance3D",true,false)[0].material_override=toy
	rig=model.find_children("*","Skeleton3D",true,false)[0]

func turn(bone:String,angles:Vector3):
	rig.set_bone_pose_rotation(rig.find_bone(bone),Quaternion.from_euler(angles))
func animate(dt:float,p,arms:Vector2,menu:bool):
	time+=dt
	rotation.y=p.face
	var v=Vector2(p.velocity.x,p.velocity.z).length() if not menu else 0.0
	var airborne=not p.is_on_floor() and not menu
	var jump=clampf(p.velocity.y*.17,-1,1) if airborne else 0.0
	gait=lerpf(gait,minf(v/5.0,1.2),1-exp(-13*dt))
	phase+=dt*(5+v*1.35)
	grab=grab.lerp(arms,1-exp(-17*dt))
	toss=maxf(toss-dt,0)
	joy=maxf(joy-dt,0)
	rise=maxf(rise-dt,0)
	var beat=sin(phase)*gait
	var cheer=absf(sin(time*8)) if joy>0 else 0.0
	var bob=absf(beat)*.077+.012*sin(3.8*time)+cheer*.31
	var wobble=sin(time*28)*minf(.31,p.stumble)
	var low=p.crouch
	var land=p.landed
	var h=.52+bob-.229*low-.38*land
	rig.set_bone_pose_position(0,Vector3(beat*.037,h,0))
	turn("Body",Vector3(.158*gait+.48*low+.8*land+.13*jump+rise*1.4,.16*beat,-.098*beat+wobble+.04*sin(time*2.7)))
	turn("Head",Vector3(-.077*gait-.22*low+.04*sin(phase*2),-.13*beat+.161*sin(time*1.69),-.05*sin(time*3)))
	turn("Pack",Vector3(.12*beat,0,.061*beat))
	turn("Hat",Vector3(.04*sin(time*5)+land*.36,0,wobble*.51))
	for i in 2:
		var s=2*i-1
		var side="L" if i==0 else "R"
		var wave=1.0 if menu and i==1 else 0.0
		var arm=lerpf(s*beat*.86-.36*absf(jump),-1.6,grab[i])
		var out=.065+absf(beat)*.24+maxf(-jump,0)*1.12+wave*(2.18+.25*sin(time*10))+minf(1,joy*3)*(1.96+.48*sin(time*13))
		if toss>0:arm=-1.52-1.15*sin(toss*10)
		turn("Arm"+side,Vector3(arm,0,s*(out+.114*grab[i]+wobble)))
		var leg=rig.find_bone("Leg"+side)
		rig.set_bone_pose_scale(leg,Vector3(1,1-.28*low-.9*land,1))
		turn("Leg"+side,Vector3(-.79*beat*s-.99*low-.32*jump+s*.38*absf(jump)-land*1.6,0,s*(.064+.34*low+.32*cheer)))
