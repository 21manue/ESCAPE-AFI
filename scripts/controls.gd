extends RefCounted

static func install():
	for action in {"left":KEY_A,"right":KEY_D,"up":KEY_W,"down":KEY_S,"hop":KEY_SPACE,"sprint":KEY_SHIFT,"duck":KEY_C,"ctrl":KEY_CTRL,"take":KEY_E,"toss":KEY_Q,"flop":KEY_R,"pause":KEY_ESCAPE,"stats":KEY_F3,"rescue":KEY_T}.keys():
		var ev := InputEventKey.new()
		ev.physical_keycode = {"left":KEY_A,"right":KEY_D,"up":KEY_W,"down":KEY_S,"hop":KEY_SPACE,"sprint":KEY_SHIFT,"duck":KEY_C,"ctrl":KEY_CTRL,"take":KEY_E,"toss":KEY_Q,"flop":KEY_R,"pause":KEY_ESCAPE,"stats":KEY_F3,"rescue":KEY_T}[action]
		InputMap.add_action(action)
		InputMap.action_add_event(action,ev)
	for key in ["hand_l","hand_r"]:
		var ev := InputEventMouseButton.new()
		ev.button_index = 1 if key=="hand_l" else 2
		InputMap.add_action(key)
		InputMap.action_add_event(key,ev)

static func read(yaw:float) -> Dictionary:
	var axis := Input.get_vector("left","right","up","down")
	return {"dir":Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw),
		"jump":Input.is_action_just_pressed("hop"), "run":Input.is_action_pressed("sprint"),
		"low":Input.is_action_pressed("duck") or Input.is_action_pressed("ctrl"),
		"flop":Input.is_action_just_pressed("flop"),"take":Input.is_action_just_pressed("take"),
		"throw":Input.is_action_just_pressed("toss"), "hands":[Input.is_action_pressed("hand_l"),Input.is_action_pressed("hand_r")]}
