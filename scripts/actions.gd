extends RefCounted
const Fx=preload("res://scripts/effects.gd")
var g
var data
var current=""
var elapsed=0.0
var duration=0.0
var trigger=0.0
var hit=false
var side=0
var drops=[]
var smoke=0.0
func setup(game,inventory):
	g=game
	data=inventory
func cancel():
	current=""
	g.doll.move_name=""
	g.doll.progress=0
func begin(id,d,instant):
	current=id
	var rate=1.0+data.stat("haste")
	duration=d/rate
	elapsed=0
	trigger=instant/rate
	hit=false
	g.player.focus=d+.18
	g.doll.move_name=id
	g.audio.fx(id if id!="punch" else "whiff")
func select(i):
	cancel()
	data.select(i)
	g.audio.fx("swap")
func tick(dt,cmd):
	water(dt)
	smoke-=dt
	if g.player.is_on_floor() and g.player.velocity.length()>5.04 and smoke<=0:
		smoke=.067
		Fx.pop(g.world,g.player.position+Vector3.UP*.074-g.player.velocity*.044,"run")
	var d=g.doll
	var key=data.active()
	var full=g.hands.two
	if full and current!="":cancel()
	d.outfit("" if full else key)
	d.pitch=g.orbit.pitch if g.hands.held or key=="Splash" or current!="" else 0
	g.bag.reticle.visible=key=="Splash" and not full
	if full:return
	if key=="Splash":g.player.focus=.16
	if current=="" and not cmd.throw:
		if cmd.refill and key=="Splash" and data.tank<data.capacity:
			begin("bubble",.91,.79)
		elif cmd.attack or (key=="Splash" and Input.is_action_pressed("use_item") and not g.block_use):
			match "Juice" if key in data.FOOD else key:
				"Fist":
					side=0 if g.hands.held else 1-side
					d.move_side=side
					begin("punch",.374,.141)
				"Baton":begin("sweep",.42,.17)
				"Bonker":begin("sweep",.86,.37)
				"Brush":begin("sweep",.641,.269)
				"Juice":
					if data.hp<data.max_hp() or (data.FOOD[key][2]>0 and (data.nutrition<80 or data.energy<data.cap())):begin("snack",.764,.432)
					else:g.ui.toast("Ai deja viața plină!")
				"Splash":
					if data.tank>0:begin("squirt",.21,.046)
					elif cmd.attack:g.audio.fx("dry");g.ui.toast("R   •   Umple rezervorul")
	if current=="":return
	elapsed+=dt
	d.progress=clampf(elapsed/duration,0,1)
	if elapsed>=trigger and not hit:
		hit=true
		match current:
			"punch","sweep":melee(current=="sweep")
			"snack":data.drink()
			"bubble":data.tank=data.capacity;data.changed.emit()
			"squirt":shoot()
	if elapsed>=duration:cancel()

func melee(broom):
	var origin=g.player.position+Vector3.UP*(.92-g.player.crouch*.29)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,g.orbit.yaw)
	var aim=forward*cos(g.orbit.pitch)+Vector3.UP*sin(g.orbit.pitch)
	var space=g.world.get_world_3d().direct_space_state
	for o in g.world.props:
		if o.carried or o.served or o.shelved or origin.distance_squared_to(o.position)>12:continue
		var pt=o.to_global(o.to_local(origin+aim*.7).clamp(-o.dims*.5,o.dims*.5))
		var delta=pt-origin
		if delta.length()>(2.06 if broom else 1.29) or delta.normalized().dot(aim)<(.29 if broom else .58):continue
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,pt,1)):continue
		impact(o,pt,(aim+Vector3.UP*.29).normalized(),{"Baton":9.7,"Bonker":18.0}.get(data.active(),12.0) if broom else 6.7)
		if not broom:break
func impact(body,pt,dir,power):
	var wet=power<3
	Fx.pop(g.world,pt,"water" if wet else "hit")
	g.audio.at("splash" if wet else "bonk",pt)
	if body is RigidBody3D:
		g.shift.offence(3.2)
		if body.has_method("react"):body.react(power*3*(1+data.stat("power")),dir)
		elif body.get("displayed"):
			body.set_physics_process(true)
			body.displayed=false
			body.freeze=false
		if body.has_method("wake"):body.wake()
		body.apply_impulse(dir*minf(body.mass*11,power),(pt-body.position)*.65)

func shoot():
	data.tank-=1
	data.changed.emit()
	var cam=g.orbit.cam
	var muzzle=g.doll.tools.Splash.to_global(Vector3(0,.171,.465))
	var skip=[g.player.get_rid()]
	if g.hands.held:skip.append(g.hands.held.get_rid())
	var space=g.world.get_world_3d().direct_space_state
	var end=cam.global_position-cam.global_basis.z*36
	var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position,end,3,skip))
	if ray:end=ray.position
	var block=space.intersect_ray(PhysicsRayQueryParameters3D.create(g.player.position+Vector3.UP,muzzle,3,skip))
	if block:
		impact(block.collider,block.position,-cam.global_basis.z,2)
		return
	var v=MeshInstance3D.new()
	v.mesh=SphereMesh.new()
	v.mesh.radius=.064
	v.mesh.height=.129
	v.material_override=g.world.material("35cffb",true)
	g.world.add_child(v)
	v.position=muzzle
	v.look_at(end)
	v.scale.z=3.45
	drops.append({"model":v,"velocity":(end-muzzle).normalized()*24,"life":1.55,"skip":skip})
func water(dt):
	for i in range(drops.size()-1,-1,-1):
		var drop=drops[i]
		var v=drop.model
		var to=v.position+drop.velocity*dt
		var ray=PhysicsRayQueryParameters3D.create(v.position,to,3,drop.skip)
		var result=g.world.get_world_3d().direct_space_state.intersect_ray(ray)
		drop.life-=dt
		if result or drop.life<=0:
			if result:impact(result.collider,result.position,drop.velocity.normalized(),2.13)
			v.queue_free()
			drops.remove_at(i)
		else:v.position=to
