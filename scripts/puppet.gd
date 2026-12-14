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
# Which body to wear: "" is the original Pufi, otherwise a chibi avatar from assets/chibi/.
var avatar=""
# Proportions read from the skeleton so every avatar animates with the same code.
var body_y=.52
var shoulder=Vector3(.319,.408,0)
var arm_len=.4
var arm_rest={"L":[Quaternion.IDENTITY,Vector3.DOWN],"R":[Quaternion.IDENTITY,Vector3.DOWN]}
const PUFI_PARTS=["Dizzy","DuckCap","Face","FrogPack","Hair","HeadBase","Hoodie","MittenL","MittenR","PantsL","PantsR","ShoesL","ShoesR","SleeveL","SleeveR","Waist"]

func _ready():
	var path="res://assets/chibi/%s.glb"%avatar
	if avatar=="" or not ResourceLoader.exists(path):
		avatar=""
		path="res://assets/PufiPlus.glb"
	var model=load(path).instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	base_mat.vertex_color_use_as_albedo=true
	base_mat.roughness=.575
	for part in rig.get_children():
		if not part is MeshInstance3D:continue
		parts[str(part.name)]=part
		if avatar=="":part.material_override=base_mat
	# A chibi avatar is one textured skin: the Pufi part slots it lacks stay as empty stand-ins.
	for id in PUFI_PARTS:
		if not parts.has(id):
			var stub=MeshInstance3D.new()
			stub.name=id
			stub.visible=false
			rig.add_child(stub)
			parts[id]=stub
	if avatar!="":skin_material()
	body_y=rig.get_bone_rest(0).origin.y
	var arm=rig.get_bone_rest(rig.find_bone("ArmR"))
	shoulder=Vector3(absf(arm.origin.x),arm.origin.y,arm.origin.z)
	arm_len=maxf(rig.get_bone_rest(rig.find_bone("HandR")).origin.length(),.1)
	# A chibi's arm is modelled hanging along its own direction, with its own twist.
	for id in ["L","R"]:
		var q=rig.get_bone_rest(rig.find_bone("Arm"+id)).basis.get_rotation_quaternion()
		arm_rest[id]=[q,(q*Vector3.DOWN).normalized()]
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
	# The broom from the reference sheet replaces the kit brush, fitted to the same length.
	var broom="res://assets/tripo/HandBroomT"
	# Off: the Tripo broom from the icon came out dark and oversized; the kit broom reads better.
	if false and ResourceLoader.exists(broom+".glb") and tools.has("Brush"):
		var src=load(broom+".glb").instantiate()
		var mesh=src.find_children("*","MeshInstance3D",true,false)[0].mesh
		src.free()
		var v=tools.Brush
		var want=v.mesh.get_aabb()
		var have=mesh.get_aabb()
		# Stand the broom along the kit brush's longest axis (handle first).
		var axis=0 if want.size.x>=want.size.y and want.size.x>=want.size.z else (1 if want.size.y>=want.size.z else 2)
		var long=0 if have.size.x>=have.size.y and have.size.x>=have.size.z else (1 if have.size.y>=have.size.z else 2)
		var turn=Basis.IDENTITY
		if axis!=long:
			var from=Vector3.ZERO;from[long]=1
			var to=Vector3.ZERO;to[axis]=1
			turn=Basis(Quaternion(from,to))
		var size=(turn*have.size).abs()
		var k=want.size[axis]/maxf(size[axis],.001)
		var basis=turn.scaled(Vector3.ONE*k)
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=load(broom+".png")
		mat.roughness=.75
		# The tool node stays the pivot the animation moves; the broom hangs under it.
		var child=MeshInstance3D.new()
		child.mesh=mesh
		child.material_override=mat
		child.transform=Transform3D(basis,want.get_center()-basis*have.get_center())
		v.mesh=null
		v.add_child(child)
	for id in ["HandL","HandR","Hat","Pack","Body"]:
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

# The avatar's own texture through assets/avatar.gdshader, so garments can be re-dyed.
var skin_mat:ShaderMaterial
func skin_material():
	var mesh=parts.get("Avatar")
	if mesh==null:return
	var src=mesh.get_active_material(0)
	skin_mat=ShaderMaterial.new()
	skin_mat.shader=preload("res://assets/avatar.gdshader")
	if src is BaseMaterial3D:skin_mat.set_shader_parameter("albedo_tex",src.albedo_texture)
	var mask="res://assets/chibi/%s_mask.png"%avatar
	if ResourceLoader.exists(mask):skin_mat.set_shader_parameter("mask_tex",load(mask))
	mesh.material_override=skin_mat
func dye(slot,c):
	if skin_mat:skin_mat.set_shader_parameter(slot,Color(c,.92) if c!=null else Color(1,1,1,0))
func recolor(id,tint,swap):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/tint.gdshader")
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("change",swap)
	parts[id].material_override=mat

func expression(dizzy):
	parts.Face.visible=not dizzy
	parts.Dizzy.visible=dizzy

var hats={}
var layers={}
func attach(models,id,socket):
	var mesh=MeshInstance3D.new()
	mesh.mesh=models[id]
	mesh.material_override=base_mat
	if kit_paint:kit_paint.dress(mesh,models[id])
	sockets[socket].add_child(mesh)
	return mesh
# The world's collection, when given, swaps held and worn kits for their Tripo models.
var kit_paint
func install(models,data,col=null):
	kit_paint=col
	for id in ["CoatOn","CloudOn","RocketBag"]:
		layers[id]=attach(models,id,"Pack" if id=="RocketBag" else "Body")
		layers[id].hide()
	for id in data.INFO:
		if not id in models or id in tools:continue
		if id in data.WEAR and data.WEAR[id][0]!=0:continue
		var v=MeshInstance3D.new()
		v.mesh=models[id]
		v.material_override=base_mat
		if col:col.dress(v,models[id])
		v.hide()
		if id in data.WEAR:
			sockets.Hat.add_child(v)
			hats[id]=v
		else:
			add_child(v)
			tools[id]=v
			if id in data.FOOD:
				var a=v.mesh.get_aabb()
				var center=Node3D.new()
				add_child(center)
				v.reparent(center,false)
				v.scale=Vector3.ONE*.388/a.size[a.size.max_axis_index()]
				v.position=-(v.basis*a.get_center())+Vector3.UP*.104
				v.show()
				center.hide()
				tools[id]=center
func dress(data):
	if avatar!="":
		# Chibi: tops and trousers re-dye the avatar; Pufi-shaped coat layers stay off.
		for id in layers:layers[id].visible=id=="RocketBag" and data.wardrobe[2]=="Boost"
		for id in hats:hats[id].visible=data.wardrobe[0]==id
		dye("top_tint",Color(data.WEAR[data.wardrobe[1]][3]) if data.wardrobe[1]!="" else null)
		dye("bottom_tint",Color(data.WEAR[data.wardrobe[3]][3]) if data.wardrobe[3]!="" else null)
		return
	layers.CoatOn.visible=data.wardrobe[1]=="Coat"
	layers.CloudOn.visible=data.wardrobe[1]=="CloudTop"
	layers.RocketBag.visible=data.wardrobe[2]=="Boost"
	parts.FrogPack.visible=not layers.RocketBag.visible
	parts.DuckCap.visible=data.wardrobe[0]==""
	for id in hats:hats[id].visible=data.wardrobe[0]==id
	for i in [1,2,3]:
		var key=data.wardrobe[i]
		for id in [[],["Hoodie","SleeveL","SleeveR"],["FrogPack"],["PantsL","PantsR"]][i]:
			if key=="":parts[id].material_override=base_mat
			else:recolor(id,Color(data.WEAR[key][3]),false)
func outfit(key):
	gear=key if key in tools else ""
	for id in tools:
		if id!="MochiHat":tools[id].visible=id==gear

# Seated on a chair: upright body, thighs level and pointing forward over the seat.
func seat():
	for i in 2:
		var leg="Leg"+("L" if i==0 else "R")
		turn(leg,Vector3(-1.42,0,(2*i-1)*.09))
		rig.set_bone_pose_scale(rig.find_bone(leg),Vector3.ONE)
	rig.set_bone_pose_position(0,rig.get_bone_pose_position(0)+Vector3(0,.05,-.06))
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
	var h=body_y+breath+(.078+.043*running)*foot*foot+.32*cheer-.215*low-.48*land-.065*heavy
	var attack=sin(PI*progress) if move_name!="" else 0.0
	var twist=0.0
	if move_name=="sweep":twist=.71*sin(progress*TAU)*attack
	if move_name=="punch":twist=(1-2*move_side)*.39*attack
	var roll=TAU*smoothstep(0,.51,.51-flip) if flip>0 and not (carry and carry.held) else 0.0
	var follow_through=sin(PI*toss/(.28+.16*toss_load))
	var body_rot=Vector3(follow_through*(.13+.34*toss_load)*cos(toss_pitch)+.117*gait+.188*running+.44*low+.89*land+.086*air+rise*1.54-.19*heavy-.22*lift,.13*foot+twist,-.077*foot+wobble+.034*sin(time*3.1)+lead)
	if avatar!="":body_rot*=Vector3(.42,.6,.55)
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
		if avatar=="":rig.set_bone_pose_scale(rig.find_bone(leg),Vector3(1,1-.28*low-.95*land-.095*heavy,1))
		var kick=-.85*beat-.24*beat*running-.87*low-.3*air+s*.47*absf(air)-land*1.65
		# Chibi legs are short and stiff: a smaller stride keeps the hoodie closed.
		if avatar!="":kick*=.46
		if flip>0:kick-=.91*sin(roll*.5)
		turn(leg,Vector3(kick,0,s*(.064+.34*low+.32*cheer)))
		var shoulder_at=base+body*Vector3(s*shoulder.x,shoulder.y,shoulder.z)
		var swing=beat*(.88+.33*running)-.41*absf(air)
		if avatar!="":swing*=.5
		var wave=1.0 if menu and i==1 else 0.0
		var spread=.27+absf(beat)*.24+maxf(-air,0)*1.12+wave*(2.18+.25*sin(time*10))+minf(1,joy*3)*(1.96+.48*sin(time*13))
		var hang=Vector3(0,-arm_len*1.045,0)
		if avatar!="":
			hang=arm_rest[id][1]*arm_len*1.0
			spread-=.27
		var goal=shoulder_at+body*Basis.from_euler(Vector3(swing,0,s*(spread+wobble)))*hang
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
			elif gear in ["Brush","Baton","Bonker"]:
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
			var sample=to_global(shoulder_at+Vector3(s*.09,0,0))
			var local=ob.to_local(sample).clamp(-ob.dims*.5,ob.dims*.5)
			goal=to_local(ob.to_global(local))
			if ob.key=="Mochi":goal=to_local(ob.to_global(Vector3(s*.212,0,.19)))
		var response=36 if carry and carry.held else (27 if move_name!="" else 21)
		arm_targets[i]=arm_targets[i].lerp(goal,1-exp(-dt*response))
		var diff=body.inverse()*(arm_targets[i]-shoulder_at)
		var length=clampf(diff.length(),arm_len*.66,5.4)
		var ratio=length/arm_len
		# Chibi arms are solid toy limbs: they swing, they do not stretch.
		if avatar!="":ratio=1.0
		var idx=rig.find_bone("Arm"+id)
		var aim=diff.normalized() if diff.length()>.01 else Vector3.DOWN
		# A chibi's hoodie sleeve is part of the arm: past ~75 degrees the shoulder opens up.
		if avatar!="":
			var rest_dir=arm_rest[id][1]
			var raise=rest_dir.angle_to(aim)
			if raise>1.25 and raise<3.1:aim=rest_dir.slerp(aim,1.25/raise)
		var rot=Quaternion(Vector3.DOWN,aim)
		if avatar!="":rot=Quaternion(arm_rest[id][1],aim)*arm_rest[id][0]
		rig.set_bone_pose_rotation(idx,rot)
		rig.set_bone_pose_scale(idx,Vector3(1,ratio,1))
		rig.set_bone_pose_scale(rig.find_bone("Hand"+id),Vector3(1,1/ratio,1))
		if i==0 and gear!="":
			tools[gear].position=rig.get_bone_global_pose(rig.find_bone("HandL")).origin
			tools[gear].basis=turn_over*Basis.from_euler(angle)
