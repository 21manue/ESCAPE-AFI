extends Node3D
var rig:Skeleton3D
var parts={}
var tools={}
var sockets={}
var friend=false
var time=0.0
var gait=0.0
var phase=0.0
var joy=0.0
var toss=0.0
var toss_load=0.0
var toss_pitch=0.0
var toss_two=false
var rise=0.0
var lead=0.0
var last_face=PI
var pose_time=0.0
var arm_targets=[Vector3(-.44,.55,0),Vector3(.44,.55,0)]
var gear=""
var move_name=""
var move_side=0
var progress=0.0
var pitch=0.0
var carry
var menu=false
var base_mat=StandardMaterial3D.new()

func _ready():
	var model=preload("res://assets/PufiPlus.glb").instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	base_mat.vertex_color_use_as_albedo=true
	base_mat.roughness=.575
	for part in rig.get_children():
		parts[str(part.name)]=part
		part.material_override=base_mat
	var library=preload("res://assets/Workshop.glb").instantiate()
	for obj in library.get_children():
		if str(obj.name) in ["Brush","Splash","Juice","MochiHat"]:
			var v=MeshInstance3D.new()
			v.mesh=obj.mesh
			v.material_override=base_mat
			v.hide()
			tools[str(obj.name)]=v
			add_child(v)
	library.free()
	for id in ["HandL","HandR","Hat","Pack"]:
		var attach=BoneAttachment3D.new()
		attach.name=id+"Socket"
		rig.add_child(attach)
		attach.bone_name=id
		sockets[id]=attach
	expression(false)
	if friend:
		for id in ["Hoodie","SleeveL","SleeveR","ShoesL","ShoesR"]:
			recolor(id,Color("66aaff"),true)
		for id in ["HeadBase","MittenL","MittenR"]:recolor(id,Color("ffd19b"),false)
		parts.DuckCap.hide()
		parts.FrogPack.hide()
		tools.MochiHat.reparent(sockets.Hat,false)
		tools.MochiHat.position.y=.077
		tools.MochiHat.show()

func recolor(id,tint,swap):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/tint.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("change",swap)
	parts[id].material_override=mat

func expression(dizzy):
	parts.Face.visible=not dizzy
	parts.Dizzy.visible=dizzy

func outfit(key):
	gear=key if key in tools else ""
	for id in ["Splash","Juice","Brush"]:tools[id].visible=id==gear

func turn(bone,angles):
	rig.set_bone_pose_rotation(rig.find_bone(bone),Quaternion.from_euler(angles))

func patrol(dt,v):
	var face=rotation.y
	if v.length()>.12:face=lerp_angle(face,atan2(v.x,v.z),1-exp(-6*dt))
	pose(dt,face,v.length()*2.2,0,0,0,0,0)

func animate(dt,p,grip,home):
	carry=grip
	menu=home
	var vel=p.velocity
	var v=Vector2(vel.x,vel.z).length() if not home else 0
	var air=0.0 if p.is_on_floor() or home else clampf(vel.y*.175,-1,1)
	pose(dt,p.face,v,air,p.crouch,p.landed,p.stumble,p.flip)

func pose(dt,face,v,air,low,land,stumble,flip):
	time+=dt
	lead=lerpf(lead,clampf(angle_difference(last_face,face)*.023/maxf(dt,.001),-.26,.26),1-exp(-10*dt))
	last_face=face
	rotation.y=face
	gait=lerpf(gait,minf(v/4.55,1.12),1-exp(-15*dt))
	phase+=dt*(4.2+v*1.77)
	toss=maxf(toss-dt,0)
	joy=maxf(joy-dt,0)
	rise=maxf(rise-dt,0)
	var running=smoothstep(4.5,7.35,v)
	var foot=sin(phase)*gait
	var cheer=absf(sin(time*8)) if joy>0 else 0.0
	var wobble=sin(time*28)*minf(.27,stumble)
	var heavy=clampf(carry.weight/17.0,0,1) if carry and carry.held else 0.0
	var lift=carry.lift if carry and carry.held else 0.0
	var breath=.014*sin(time*3.4)
	var h=.52+breath+(.078+.043*running)*foot*foot+.32*cheer-.215*low-.48*land-.065*heavy
	var attack=sin(PI*progress) if move_name!="" else 0.0
	var twist=0.0
	if move_name=="sweep":twist=.71*sin(progress*TAU)*attack
	if move_name=="punch":twist=(1-2*move_side)*.39*attack
	var roll=TAU*smoothstep(0,.51,.51-flip) if flip>0 and not (carry and carry.held) else 0.0
	var follow_through=sin(PI*toss/(.28+.16*toss_load))
	var body_rot=Vector3(follow_through*(.13+.34*toss_load)*cos(toss_pitch)+.117*gait+.188*running+.44*low+.89*land+.086*air+rise*1.54-.19*heavy-.22*lift,.13*foot+twist,-.077*foot+wobble+.034*sin(time*3.1)+lead)
	var body=Basis.from_euler(body_rot)
	var base=Vector3(.051*foot,h,0)
	var turn_over=Basis(Vector3.RIGHT,roll)
	rig.set_bone_pose_position(0,base+Vector3.UP*.314-turn_over*Vector3.UP*.314)
	rig.set_bone_pose_rotation(0,(turn_over*body).get_rotation_quaternion())
	turn("Head",Vector3(-.155*gait-.178*low+.043*sin(phase*2)-pitch*.57-.42*attack*float(move_name=="snack"),-.119*foot+.12*sin(time*1.71)-twist*.71,-.043*sin(time*3)-lead*.5))
	turn("Pack",Vector3(.15*foot,.046*foot,.056*foot))
	turn("Hat",Vector3(.039*sin(time*5)+land*.36+running*.09,0,wobble*.51))
	for i in 2:
		var s=2*i-1
		var id="L" if i==0 else "R"
		var beat=s*foot
		var leg="Leg"+id
		rig.set_bone_pose_scale(rig.find_bone(leg),Vector3(1,1-.28*low-.95*land-.095*heavy,1))
		var kick=-.85*beat-.24*beat*running-.87*low-.3*air+s*.47*absf(air)-land*1.65
		if flip>0:kick-=.91*sin(roll*.5)
		turn(leg,Vector3(kick,0,s*(.064+.34*low+.32*cheer)))
		var shoulder=base+body*Vector3(s*.319,.408,0)
		var swing=beat*(.88+.33*running)-.41*absf(air)
		var wave=1.0 if menu and i==1 else 0.0
		var spread=.27+absf(beat)*.24+maxf(-air,0)*1.12+wave*(2.18+.25*sin(time*10))+minf(1,joy*3)*(1.96+.48*sin(time*13))
		var goal=shoulder+body*Basis.from_euler(Vector3(swing,0,s*(spread+wobble)))*Vector3(0,-.418,0)
		var angle=Vector3.ZERO
		if i==0 and gear!="":
			goal=Vector3(-.431,.934-.21*low+.024*sin(time*5),.357)
			if gear=="Splash":
				goal+=Vector3(0,.108+.39*sin(pitch),.112*cos(pitch))
				angle.x=-pitch
				if move_name=="squirt":
					angle.x-=.19*attack
					goal.z-=.134*attack
				if move_name=="bubble":
					angle.z=1.65*attack
					goal.y-=.162*attack
			elif gear=="Brush":
				angle=Vector3(.286,.09,.16)
				if move_name=="sweep":
					var arc=smoothstep(.15,.71,progress)
					angle=Vector3(.28+1.49*attack,lerpf(-1.35,1.6,arc)*attack,.19)
					goal+=Vector3(.34*attack,-.113*attack,.197*attack)
			elif move_name=="snack":
				goal=goal.lerp(Vector3(-.083,1.143,.433),attack)
				angle.x=1.07*attack
		if i==move_side and move_name=="punch":
			var strike=smoothstep(.12,.38,progress)*(1-smoothstep(.42,.91,progress))
			goal=goal.lerp(Vector3(s*.233,1-.25*low+.24*sin(pitch),.23+strike*.74),minf(1,attack*2.7))
		if toss>0 and (toss_two or i==1):
			var extension=.64+.29*follow_through
			goal=goal.lerp(Vector3(s*.36,1.081+extension*sin(toss_pitch),extension*cos(toss_pitch)),minf(1,toss*7))
		if carry and carry.held and (i==1 or carry.two):
			var ob=carry.held
			var sample=to_global(shoulder+Vector3(s*.09,0,0))
			var local=ob.to_local(sample).clamp(-ob.dims*.5,ob.dims*.5)
			goal=to_local(ob.to_global(local))
			if ob.key=="Mochi":goal=to_local(ob.to_global(Vector3(s*.212,0,.19)))
		var response=36 if carry and carry.held else (27 if move_name!="" else 21)
		arm_targets[i]=arm_targets[i].lerp(goal,1-exp(-dt*response))
		var diff=body.inverse()*(arm_targets[i]-shoulder)
		var length=clampf(diff.length(),.265,5.4)
		var ratio=length/.4
		var idx=rig.find_bone("Arm"+id)
		var rot=Quaternion(Vector3.DOWN,diff.normalized()) if diff.length()>.01 else Quaternion.IDENTITY
		rig.set_bone_pose_rotation(idx,rot)
		rig.set_bone_pose_scale(idx,Vector3(1,ratio,1))
		rig.set_bone_pose_scale(rig.find_bone("Hand"+id),Vector3(1,1/ratio,1))
		if i==0 and gear!="":
			tools[gear].position=rig.get_bone_global_pose(rig.find_bone("HandL")).origin
			tools[gear].basis=turn_over*Basis.from_euler(angle)

