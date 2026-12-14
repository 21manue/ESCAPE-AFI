extends "res://scripts/mochi.gd"
var person
var security=false
var game
var size_factor=1.0
var life=100.0
var active=true
var absent=0.0
func _ready():
	super._ready()
	tag.hide()
	puppet.tools.MochiHat.hide()
	puppet.friend=false
	if puppet.avatar=="":
		for id in puppet.parts:puppet.parts[id].material_override=puppet.base_mat
	freeze_mode=RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze=true
	physical.disabled=true
	collision_mask=0
	lock_rotation=true
	home=transform
func place(v):
	position=v+Vector3.UP*.755
	shade.position=v+Vector3.UP*.021
func vanish(flag):
	if flag==shelved:return
	shelved=flag
	collision_layer=0 if flag else 2
	visible=not flag
	shade.visible=visible
func departure():
	rag.queue_free()
	rag=null
	carried=false
	freeze=true
	linear_velocity=Vector3.ZERO
	angular_velocity=Vector3.ZERO
	physical.disabled=true
	upright.disabled=false
	lock_rotation=true
	collision_mask=0
	basis=Basis.IDENTITY
	puppet.top_level=false
	puppet.transform=Transform3D(Basis.IDENTITY,Vector3.DOWN*.751)
	puppet.expression(false)
	rest=0
	vanish(true)
func collapse():
	if shelved or rag:return
	if game and game.state=="play":game.shift.offence(3.9)
	freeze=false
	collision_mask=7
	physical.disabled=false
	puppet.scale=Vector3.ONE
	super.collapse()
func react(amount,dir):
	if shelved:return
	hp-=amount
	collapse()
	apply_central_impulse(dir*mass*3.1)
	noise.emit("ouch",position)
	if security:
		person.alert=1.0
		person.lost=6
		person.last=game.player.position
func recover():
	var remaining=hp
	super.recover()
	if rag:return
	linear_velocity=Vector3.ZERO
	angular_velocity=Vector3.ZERO
	tag.hide()
	respawn=false
	freeze=true
	collision_mask=0
	physical.disabled=true
	puppet.scale=Vector3.ONE*size_factor
	person.body.position=position-Vector3.UP*.755
	person.face=person.home_face
	if absf(person.body.position.y-person.home.y)>2 or person.role in ["sitter","staff"]:
		person.body.position=person.home
	if not security:game.crowd.reset_leg(person)
	if security:
		hp=remaining
		if hp<=0:
			absent=34.0
			person.body.position=person.home
			person.alert=0.0
			game.shift.reward("knock")
			vanish(true)
	else:hp=life
func _physics_process(dt):
	if rag:
		super._physics_process(dt)
		if rag and not carried and rest>.94:recover()
	elif absent>0:
		absent-=dt
		if absent<=0:
			hp=life
			vanish(false)
			place(person.home)
