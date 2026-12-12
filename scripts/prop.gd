extends RigidBody3D
@export var key:String
@export var title:String
@export var quest:bool
@export var home:Transform3D
@export var dims:Vector3
@export var marker:Label3D
@export var shade:MeshInstance3D
var carried=false
var served=false
var timer=0.0
var roll=0.0
var respawn=false
signal noise(kind:String,p:Vector3)
func _ready():
	collision_layer=2
	collision_mask=7
	contact_monitor=true
	max_contacts_reported=3
	continuous_cd=true
	linear_damp=.24 if key=="Cart" else .62
	angular_damp=1.5
	physics_material_override=PhysicsMaterial.new()
	physics_material_override.friction=.074 if key=="Cart" else .5
	physics_material_override.bounce=.105
	if key in ["Cart","Mop"]:
		axis_lock_angular_x=true
		axis_lock_angular_z=true
	body_entered.connect(hit)
	timer=.65
func hit(_other):
	if timer>0 or served or linear_velocity.length()<1.25:return
	timer=.25
	var kind="plastic"
	if key.begins_with("Chair"): kind="chair"
	elif key in ["Pizza","Box","Bag"]: kind="cardboard"
	elif key in ["Cart","Mop"]: kind="metal"
	elif key=="Tray": kind="tray"
	noise.emit(kind,position)
func _physics_process(dt):
	timer-=dt
	roll-=dt
	if key=="Cart" and linear_velocity.length()>1.1 and roll<0:
		noise.emit("wheels",position)
		roll=.34
	if position.y < -1.5 or maxf(absf(position.x),absf(position.z))>15.4:reset_item()
	if marker:
		marker.global_position=global_position+Vector3.UP*(dims.y*.5+.414+.061*sin(Time.get_ticks_msec()*.003))
		marker.visible=not carried and not served
	shade.position=Vector3(position.x,.016,position.z)
	shade.rotation.y=rotation.y
	shade.visible=not served and position.y<1.6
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
