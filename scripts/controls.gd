extends RefCounted

static func install():
	var keys={"left":KEY_A,"right":KEY_D,"up":KEY_W,"down":KEY_S,"hop":KEY_SPACE,"sprint":KEY_SHIFT,"ctrl":KEY_CTRL,"toss":KEY_Q,"refill":KEY_R,"pause":KEY_ESCAPE,"stats":KEY_F3,"map":KEY_M,"mischief":KEY_F,"take":KEY_E,"skip_day":KEY_N,"bag":KEY_TAB,"slot1":KEY_1,"slot2":KEY_2,"slot3":KEY_3,"slot4":KEY_4}
	for action in keys:
		var ev=InputEventKey.new()
		ev.physical_keycode=keys[action]
		InputMap.add_action(action)
		InputMap.action_add_event(action,ev)
	for key in ["use_item","grab","rotate_item"]:
		var ev=InputEventMouseButton.new()
		ev.button_index={"use_item":1,"grab":2,"rotate_item":3}[key]
		InputMap.add_action(key)
		InputMap.action_add_event(key,ev)

static func read(yaw:float) -> Dictionary:
	var axis=Input.get_vector("left","right","up","down")
	return {"dir":Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw),
		"jump":Input.is_action_just_pressed("hop"), "run":Input.is_action_pressed("sprint"),
		"low":Input.is_action_pressed("ctrl"),"throw":Input.is_action_just_pressed("toss"),
		"grip":Input.is_action_pressed("grab"),"start":Input.is_action_just_pressed("grab"),
		"attack":Input.is_action_just_pressed("use_item"),"refill":Input.is_action_just_pressed("refill")}
