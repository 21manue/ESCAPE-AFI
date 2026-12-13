extends Node3D
# Ambient population. NPCs are kinematic: they follow hand-placed routes over the baked mall,
# so they cannot get stuck, and they nudge loose props as they pass. Animation and visibility
# are reduced with camera distance. Roles: shopper, staff, sitter, cleaner, visitor.
const H=6.4
const SHIRTS=["ff6861","ffb51b","08b8ad","8961bd","3878bc","3cad60","ff9cc4","f6e7c8","2b3a67","e84a3a","a7db40","ff8a1c","5cc9e6","b46a7a"]
const PANTS=["2b3a67","4a6fa5","3b3e48","7a4a2a","e9dcc4","1d1d22","7f8b4c","6c3fa3"]
const HAIR=["3b2a20","6f4630","ffd23f","c96d4b","1d1d22","ff9cc4","e9dcc4","8961bd"]
const SKIN=["ffd19b","f2b98a","d99a6c","a86f48","7a4a2a","ffe0bd"]
var world
var game
var plan
var rng=RandomNumberGenerator.new()
var npcs=[]
var frame=0
var mats={}
var loops={}
var stores=[]

func setup(w,g):
	world=w
	game=g
	plan=world.get_node("Mall")
	rng.seed=777
	routes()
	populate()

# ---------------------------------------------------------------- routes
func edge(x,s):
	if x< -18:return s*(10.0+7*(x+31)/13.0)
	return -17.0+maxf(0,x-48)*5.0/48 if s<0 else 17.0-maxf(0,x-34)*7.5/62
func routes():
	var xs=[-27,-20,-12,-4,4,12,20,28,36,44,52,60,68,76,84,91]
	for y in [-H,0.0]:
		var loop=[]
		for x in xs:loop.append(plan.to_global(Vector3(x,y,edge(x,-1)+2.5)))
		var back=[]
		for x in xs:back.push_front(plan.to_global(Vector3(x,y,edge(x,1)-2.5)))
		loops[y]=loop+back
	var paths=plan.get_node_or_null("Trasee")
	if paths:
		for k in paths.get_meta_list():
			var pts=[]
			for p in paths.get_meta(k):pts.append(plan.to_global(p))
			loops[k]=pts
	for s in plan.get_children():
		if not s.has_meta("browse") or s.get_meta("kind","")=="gate":continue
		var info={"node":s,"entrance":s.to_global(s.get_meta("entrance")),"browse":[],"staff":[],"seats":[]}
		for p in s.get_meta("browse"):info.browse.append(s.to_global(p))
		for p in s.get_meta("staff"):info.staff.append([s.to_global(p[0]),s.global_rotation.y+p[1]])
		for p in s.get_meta("seats"):info.seats.append([s.to_global(p[0]),s.global_rotation.y+p[1]])
		info.floor=-H if info.entrance.y<-3 else 0.0
		var best=0
		var loop=loops[info.floor]
		for i in loop.size():
			if loop[i].distance_to(info.entrance)<loop[best].distance_to(info.entrance):best=i
		info.index=best
		info.kind=s.get_meta("kind","")
		stores.append(info)

# ---------------------------------------------------------------- spawning
func material(id,c,swap):
	var key=id+c+str(swap)
	if not mats.has(key):
		var m=ShaderMaterial.new()
		m.shader=preload("res://assets/tint.gdshader")
		m.set_shader_parameter("tint",Color(c))
		m.set_shader_parameter("change",swap)
		mats[key]=m
	return mats[key]
func paint(p,id,c,swap=false):
	if p.parts.has(id):p.parts[id].material_override=material(id,c,swap)
func spawn(role,pos,face,uniform=""):
	var body=AnimatableBody3D.new()
	body.sync_to_physics=false
	# Layer 4 is shared with Pufi: loose props bump into walkers, the player is never blocked.
	body.collision_layer=4 if role in ["shopper","visitor","cleaner"] else 0
	body.collision_mask=0
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.3
	col.shape.height=1.45
	col.position.y=.74
	body.add_child(col)
	add_child(body)
	body.global_position=pos
	var p=preload("res://scripts/puppet.gd").new()
	body.add_child(p)
	var shirt=uniform if uniform!="" else SHIRTS[rng.randi()%SHIRTS.size()]
	for id in ["Hoodie","SleeveL","SleeveR"]:paint(p,id,shirt)
	paint(p,"Pants",PANTS[rng.randi()%PANTS.size()])
	for id in ["ShoesL","ShoesR"]:paint(p,id,["f3f4f2","1d1d22","e84a3a","3878bc"][rng.randi()%4])
	var skin=SKIN[rng.randi()%SKIN.size()]
	for id in ["HeadBase","MittenL","MittenR"]:paint(p,id,skin)
	paint(p,"Hair",HAIR[rng.randi()%HAIR.size()])
	if p.parts.has("DuckCap"):p.parts.DuckCap.hide()
	if p.parts.has("FrogPack"):
		if rng.randf()<.2:paint(p,"FrogPack",SHIRTS[rng.randi()%SHIRTS.size()])
		else:p.parts.FrogPack.hide()
	var hat=rng.randf()
	if role=="staff" or role=="cleaner" or hat<.22:
		var cap=MeshInstance3D.new()
		cap.mesh=world.models["Cap"]
		cap.material_override=material("Cap",uniform if uniform!="" else SHIRTS[rng.randi()%SHIRTS.size()],false)
		p.sockets.Hat.add_child(cap)
		cap.position=Vector3(0,.02,0)
		cap.scale=Vector3.ONE*1.25
	elif hat<.36:
		p.tools.MochiHat.reparent(p.sockets.Hat,false)
		p.tools.MochiHat.position.y=.077
		p.tools.MochiHat.material_override=material("Hat",SHIRTS[rng.randi()%SHIRTS.size()],false)
		p.tools.MochiHat.show()
	if role in ["shopper","visitor"] and rng.randf()<.55:
		var bag=MeshInstance3D.new()
		bag.mesh=world.models[["ShopBag","ShopBagBlack","ShopBagPink","FoodBag"][rng.randi()%4]]
		bag.material_override=world.toy
		p.sockets.HandR.add_child(bag)
		bag.position=Vector3(0,-.5,0)
		bag.scale=Vector3.ONE*.8
	if role=="cleaner":p.outfit("Brush")
	var k=rng.randf_range(.9,1.08)
	p.scale=Vector3(k,k*rng.randf_range(.94,1.1),k)
	var shade=world.shade(1.0,.8)
	shade.reparent(body,false)
	shade.position=Vector3(0,.02,0)
	var n={"body":body,"puppet":p,"role":role,"state":"walk","timer":0.0,"face":face,"speed":rng.randf_range(.9,1.35),
		"route":[],"i":0,"step":1,"queue":[],"id":npcs.size(),"low":0.0,"home":pos,"home_face":face,"shade":shade}
	p.rotation.y=face
	npcs.append(n)
	return n
func populate():
	# Shoppers on both gallery floors.
	for y in [-H,0.0]:
		var loop=loops[y]
		for i in 10:
			var at=(i*loop.size())/10+rng.randi()%2
			var n=spawn("shopper",loop[at%loop.size()],0.0)
			n.route=loop
			n.i=(at+1)%loop.size()
	for y in [-H,0.0]:
		var n=spawn("cleaner",loops[y][3],0.0,"08b8ad")
		n.route=loops[y]
		n.i=4
		n.speed=.75
	# Outdoor visitors.
	for k in [["plaza",4],["park",3],["terrace",3],["south",1],["north",1],["west",2]]:
		if not loops.has(k[0]):continue
		var r=loops[k[0]]
		for i in k[1]:
			var n=spawn("visitor",r[(i*2)%r.size()],0.0)
			n.route=r
			n.i=(i*2+1)%r.size()
			n.speed=rng.randf_range(.8,1.1)
	# Staff behind counters and sitters in restaurants.
	var staffed=0
	var seated=0
	for s in stores:
		var food=s.kind in ["burger","grill","taco","wok","pizza","salad","fries","cafe","dessert","bakery"]
		var take=4 if s.kind=="hyper" else 1
		var major=s.kind in ["tech","electronics","furniture","premium","toys","sport"]
		if not food and s.kind!="hyper" and rng.randf()>(.6 if major else .25):take=0
		for j in mini(take,s.staff.size()):
			var st=s.staff[j]
			spawn("staff",st[0],st[1],s.node.get_meta("staff_color","") if s.node.has_meta("staff_color") else uniform_for(s))
			staffed+=1
		if food and s.seats.size()>0 and seated<9:
			for j in mini(1 if seated>4 else 2,s.seats.size()):
				var st=s.seats[rng.randi()%s.seats.size()]
				var n=spawn("sitter",st[0],st[1])
				n.state="sit"
				seated+=1
	print("Crowd: ",npcs.size()," NPCs, staff ",staffed,", seated ",seated)
func uniform_for(s):
	var th=preload("res://scripts/stores.gd").THEMES
	for k in th:
		if th[k][0]==s.node.get_meta("store",""):
			var c=Color(th[k][2])
			return th[k][2] if c.get_luminance()<.8 else th[k][3]
	return "147587"

# ---------------------------------------------------------------- behaviour
func _physics_process(dt):
	frame+=1
	var cam=get_viewport().get_camera_3d()
	var eye=cam.global_position if cam else Vector3.ZERO
	var player=game.player.global_position if game and game.player else Vector3(0,-100,0)
	for n in npcs:
		var b=n.body
		var dist=b.global_position.distance_to(eye)
		var shown=dist<62 and absf(b.global_position.y-eye.y)<(14 if dist>24 else 40)
		if b.visible!=shown:b.visible=shown
		var v=think(n,dt,player)
		if not shown:continue
		var skip=1 if dist<20 else (2 if dist<36 else 4)
		if (frame+n.id)%skip!=0:continue
		var t=dt*skip
		if n.state=="sit":n.puppet.pose(t,n.face,0,0,1,0,0,0)
		elif v.length()>.05:n.puppet.patrol(t,v)
		else:n.puppet.pose(t,n.face,0,0,n.low,0,0,0)
func think(n,dt,player):
	var b=n.body
	n.timer-=dt
	match n.state:
		"sit":
			return Vector3.ZERO
		"staff":
			return Vector3.ZERO
	if n.role=="staff":
		# Occasional glance around, otherwise face the customers.
		if n.timer<=0:
			n.timer=rng.randf_range(2.5,6)
			n.face=n.home_face+rng.randf_range(-.6,.6)
		n.puppet.rotation.y=lerp_angle(n.puppet.rotation.y,n.face,1-exp(-3*dt))
		return Vector3.ZERO
	if n.state in ["pause","browse"]:
		var away=b.global_position-player
		away.y=0
		if away.length()<.95 and absf(player.y-b.global_position.y)<1.2:
			b.global_position+=away.normalized()*1.4*dt
		if n.timer<=0:
			n.state="walk"
		else:
			if rng.randf()<dt*.4:n.face+=rng.randf_range(-1.2,1.2)
			return Vector3.ZERO
	var target=n.queue[0] if not n.queue.is_empty() else n.route[n.i]
	var diff=(target-b.global_position)
	diff.y=0
	if diff.length()<.35:
		if not n.queue.is_empty():
			n.queue.pop_front()
			if n.queue.size()==1:
				n.state="browse"
				n.timer=rng.randf_range(3,7)
			return Vector3.ZERO
		n.i=(n.i+n.step)%n.route.size()
		if n.role=="shopper":
			var r=rng.randf()
			if r<.28:
				var options=[]
				for s in stores:
					if s.index==n.i and not s.browse.is_empty() and absf(s.entrance.y-b.global_position.y)<1:options.append(s)
				if not options.is_empty():
					var s=options[rng.randi()%options.size()]
					var spot=s.browse[rng.randi()%s.browse.size()]+Vector3(rng.randf_range(-.6,.6),0,rng.randf_range(-.6,.6))
					n.queue=[s.entrance,spot,s.entrance]
			elif r<.4:
				n.state="pause"
				n.timer=rng.randf_range(1.5,4)
			elif r<.44:
				n.step=-n.step
				n.i=(n.i+2*n.step+n.route.size())%n.route.size()
		elif rng.randf()<.25:
			n.state="pause"
			n.timer=rng.randf_range(2,5)
		return Vector3.ZERO
	var dir=diff.normalized()
	# Steer around the player instead of walking into them.
	var to_player=player-b.global_position
	to_player.y=0
	if to_player.length()<1.4 and absf(player.y-b.global_position.y)<1.2 and to_player.normalized().dot(dir)>.2:
		var side=Vector3(-dir.z,0,dir.x)
		if side.dot(to_player)>0:side=-side
		dir=(dir*.4+side).normalized()
	var vel=dir*n.speed
	b.global_position+=vel*dt
	b.global_position.y=lerpf(b.global_position.y,target.y,1-exp(-8*dt))
	n.face=atan2(dir.x,dir.z)
	return vel
