## Free-fly preview camera.
## Right mouse = look, WASD = move, Q/E = down/up, Shift = faster, 1-4 = preset views.
## Command line: `-- --view=N` starts at preset N (used for automated screenshots).
extends Camera3D

@export var speed := 6.0
@export var look_sensitivity := 0.003

const VIEWS := [
	[Vector3(-17.0, 3.6, 3.8), Vector3(10.0, 4.2, -1.0)],   # 1: atrium, mood-photo angle
	[Vector3(-12.0, 8.6, 13.5), Vector3(8.0, 3.0, 0.0)],    # 2: from the level-1 gallery
	[Vector3(62.0, 3.4, 16.0), Vector3(30.0, 5.0, -2.0)],   # 3: terrace, looking at the glass facade
	[Vector3(30.5, 2.4, 3.2), Vector3(0.0, 3.5, -1.0)],     # 4: food court, looking back
]

var _yaw := 0.0
var _pitch := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--view="):
			set_view(int(a.substr(7)) - 1)
		elif a == "--bench":
			_bench()
	_sync_angles()


func _bench() -> void:
	# prints average FPS after warm-up, then quits (used to check performance)
	await get_tree().create_timer(4.0).timeout
	var f0 := Engine.get_frames_drawn()
	await get_tree().create_timer(5.0).timeout
	print("BENCH avg fps: %.1f  draw calls: %d" % [(Engine.get_frames_drawn() - f0) / 5.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	get_tree().quit()


func set_view(i: int) -> void:
	if i < 0 or i >= VIEWS.size():
		return
	look_at_from_position(VIEWS[i][0], VIEWS[i][1], Vector3.UP)
	_sync_angles()


func _sync_angles() -> void:
	_yaw = rotation.y
	_pitch = rotation.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * look_sensitivity
		_pitch = clampf(_pitch - event.relative.y * look_sensitivity, -1.5, 1.5)
		rotation = Vector3(_pitch, _yaw, 0.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			set_view(event.keycode - KEY_1)


func _process(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir -= basis.z
	if Input.is_key_pressed(KEY_S): dir += basis.z
	if Input.is_key_pressed(KEY_A): dir -= basis.x
	if Input.is_key_pressed(KEY_D): dir += basis.x
	if Input.is_key_pressed(KEY_E): dir += Vector3.UP
	if Input.is_key_pressed(KEY_Q): dir -= Vector3.UP
	if dir != Vector3.ZERO:
		var s := speed * (3.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
		global_position += dir.normalized() * s * delta
