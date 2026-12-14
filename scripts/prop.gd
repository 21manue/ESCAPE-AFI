extends RigidBody3D
@export var key:String
@export var title:String
@export var quest:bool
@export var home:Transform3D
@export var dims:Vector3
@export var marker:Label3D
@export var shade:MeshInstance3D
@export_range(0,2) var grips=0
@export var difficulty=1.0
@export var max_force=530.0
@export var drag_threshold=30.0
@export var sound_material=""
@export var displayed=false
var carried=false
var shelved=false
var served=false
var timer=0.0
var roll=0.0
var respawn=false
var last_v=Vector3.ZERO
const Glass=preload("res://scripts/glass.gd")
signal noise(kind:String,p:Vector3)
func _ready():
	if displayed:freeze=true;set_physics_process(false)
	collision_layer=2
	collision_mask=7
	contact_monitor=true
	max_contacts_reported=3
	continuous_cd=dims.y<.24
	linear_damp=.24 if key=="Cart" else .62
	angular_damp=1.5
	physics_material_override=PhysicsMaterial.new()
	physics_material_override.friction=.074 if key=="Cart" else .5
	physics_material_override.bounce=.042
	if mass>9:physics_material_override.friction=.72
	body_entered.connect(hit)
	timer=.65
var idle=0
func wake():
	idle=0
	if not (displayed and freeze):set_physics_process(true)
func hit(other):
	wake()
	# A heavy throw goes straight through a shop window.
	if other is StaticBody3D and other.is_in_group("pane") and not carried:
		var v=last_v if last_v.length_squared()>linear_velocity.length_squared() else linear_velocity
		if Glass.strong(mass,v.length()):
			Glass.shatter(other,global_position,v)
			linear_velocity=v*.62
			noise.emit("shatter",global_position)
			return
	if timer>0 or served or linear_velocity.length()<1.25:return
	timer=.25
	var kind="plastic"
	if key.begins_with("Chair"): kind="chair"
	elif key in ["Pizza","Box","Bag"]: kind="cardboard"
	elif key in ["Cart","Mop"]: kind="metal"
	elif key=="Tray": kind="tray"
	if mass>=7:kind="thump"
	if sound_material!="":kind=sound_material
	noise.emit(kind,position)
func _physics_process(dt):
	if shelved or (displayed and freeze):return
	timer-=dt
	roll-=dt
	last_v=linear_velocity
	# Assigning continuous_cd wakes the body in Jolt, so only touch it when it changes.
	if not carried and not sleeping:
		var cd=dims.y<.24 or linear_velocity.length_squared()>24
		if cd!=continuous_cd:continuous_cd=cd
	if key=="Cart" and linear_velocity.length()>1.1 and roll<0:
		noise.emit("wheels",position)
		roll=.34
	if shelved:return
	if position.y < -13 or absf(position.x)>150 or position.z>120 or position.z< -250:reset_item()
	if marker:
		marker.global_position=global_position+Vector3.UP*(dims.y*.5+.414+.061*sin(Time.get_ticks_msec()*.003))
		marker.visible=not carried and not served
	# A prop at rest needs no script work. Contacts, grabs and hits call wake().
	if not carried and not respawn and not marker and can_sleep and linear_velocity.length_squared()<.0004 and angular_velocity.length_squared()<.0025:
		idle+=1
		if idle>30 and shade.position.x==position.x and shade.position.z==position.z:
			set_physics_process(false)
			return
	else:idle=0
	if sleeping and not respawn and shade.position.x==position.x and shade.position.z==position.z:return
	var base_y=get_parent().surface_y(position)
	shade.position=Vector3(position.x,base_y+.016,position.z)
	shade.rotation.y=rotation.y
	shade.visible=Engine.get_meta("blobs",true) and not served and position.y-base_y<1.6
func reset_item():
	if served:return
	sleeping=false
	respawn=true
	global_transform=home
	linear_velocity=Vector3.ZERO
	angular_velocity=Vector3.ZERO
func _integrate_forces(state):
	if respawn:
		state.transform=home
		state.linear_velocity=Vector3.ZERO
		state.angular_velocity=Vector3.ZERO
		respawn=false
	state.angular_velocity=state.angular_velocity.limit_length(12)
	state.linear_velocity=state.linear_velocity.limit_length(19)
