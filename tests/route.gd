extends SceneTree
# End-to-end test: walk a continuous route using only the movement/grab commands.
var game
var failures=0
func _initialize():run.call_deferred()
func wait_for(n):
	for i in n:await physics_frame
func check(ok,label):
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",label," at ",game.player.position)
func aim(p):
	var v=p-game.player.position
	game.orbit.yaw=atan2(-v.x,-v.z)
func walk(x,z,stop=.24):
	var point=Vector3(x,0,z)
	Input.action_press("up")
	for i in 245:
		aim(point)
		if game.player.position.distance_to(point)<stop:break
		await physics_frame
	Input.action_release("up")
	await wait_for(12)
func pickup(i):
	var obj=game.world.targets[i]
	aim(obj.position)
	await wait_for(4)
	Input.action_press("take")
	await wait_for(2)
	Input.action_release("take")
	await wait_for(20)
	check(obj.carried,obj.title)
func run():
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.validation=true
	game.action("start")
	await wait_for(20)
	await walk(-1.45,3.98,1.98)
	await pickup(0)
	await walk(0,-5.7,2.77)
	check(game.world.targets[0].served,"Burger")
	await walk(-1.3,-1.76)
	await walk(-5.4,-1.84)
	await walk(-8.52,-2.36,1.82)
	await pickup(1)
	await walk(-5.54,-5.36)
	await walk(0,-5.7,3.12)
	check(game.world.targets[1].served,"Pizza")
	await walk(-3.92,-7.81)
	await walk(3.83,-7.84)
	await walk(4.63,-3.68)
	await walk(7.43,-3.61,1.72)
	await pickup(2)
	await walk(0,-5.7,3.1)
	await wait_for(172)
	check(game.state=="win","Win")
	game.action("restart")
	await wait_for(25)
	var tray=game.world.props.filter(func(x):return x.key=="Tray")[-1]
	var fries=game.world.props.filter(func(x):return x.key=="Fries")[0]
	tray.position=game.player.position+Vector3(-.52,.11,-1)
	fries.position=game.player.position+Vector3(.53,.46,-1)
	await wait_for(26)
	for key in ["hand_l","hand_r"]:
		Input.action_press(key)
		await wait_for(20)
	check(game.hands.parts().size()==2,"Two hands")
	Input.action_release("hand_l")
	await wait_for(3)
	check(game.hands.parts().size()==1,"Left release")
	Input.action_release("hand_r")
	await wait_for(3)
	check(game.hands.parts().size()==0,"Right release")
	for ob in game.world.props:
		ob.position=game.player.position+Vector3(0,ob.dims.y*.5+.09,-1.36)
		ob.linear_velocity=Vector3.ZERO
		game.hands.take(0,ob,true)
		await wait_for(10)
		if not ob.carried or not ob.position.is_finite():check(false,ob.title)
		game.hands.release(0)
		ob.reset_item()
		if ob.carried:check(false,ob.title)
	game.switch("pause")
	await wait_for(36)
	for b in game.audio.get_children():b.stop()
	OS.delay_msec(300)
	await wait_for(16)
	print("Failures: ",failures)
	quit(failures)
