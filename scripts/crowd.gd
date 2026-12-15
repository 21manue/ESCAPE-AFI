extends Node3D
# Ambient population. NPCs are kinematic: they follow hand-placed routes over the baked mall,
# so they cannot get stuck, and they nudge loose props as they pass. Animation and visibility
# are reduced with camera distance. Roles: shopper, staff, sitter, cleaner, visitor.
const H=6.4
const SHIRTS=["ff6861","ffb51b","08b8ad","8961bd","3878bc","3cad60","ff9cc4","f6e7c8","2b3a67","e84a3a","a7db40","ff8a1c","5cc9e6","b46a7a"]
const PANTS=["2b3a67","4a6fa5","3b3e48","7a4a2a","e9dcc4","1d1d22","7f8b4c","6c3fa3"]
const HAIR=["3b2a20","6f4630","ffd23f","c96d4b","1d1d22","ff9cc4","e9dcc4","8961bd"]
const SKIN=["ffd19b","f2b98a","d99a6c","a86f48","7a4a2a","ffe0bd"]
# Dressed chibi avatars installed in assets/chibi (tools/chibi_rig.py).
var CHIBI=[]
func _init():
	for id in ["ChibiSkull","ChibiBucket","ChibiCat","ChibiOrange"]:
		if ResourceLoader.exists("res://assets/chibi/%s.glb"%id):CHIBI.append(id)
var world
var game
var plan
var rng=RandomNumberGenerator.new()
var npcs=[]
var frame=0
var mats={}
var loops={}
var stores=[]
var guards=[]
var gps=preload("res://scripts/paths.gd").new()

func setup(w,g):
	world=w
	game=g
	plan=world.get_node("Mall")
	rng.seed=777
	routes()
	populate()

# ---------------------------------------------------------------- routes
# Loops along the walkways of both floors of the AFI mall (scripts/afi/layout.gd, plan metres);
# between two points walkers follow the baked navigation mesh.
const AFI=preload("res://scripts/afi/layout.gd")
func ring(pts,y,step=8.0):
	var out=[]
	for i in pts.size():
		var a=pts[i]
		var b=pts[(i+1)%pts.size()]
		var n=maxi(1,int(a.distance_to(b)/step))
		for k in n:
			var p=a.lerp(b,float(k)/n)
			out.append(AFI.g(p.x,p.y,y))
	return out
func routes():
	loops[-H]=ring([Vector2(4,19),Vector2(110.8,19),Vector2(110.8,57),Vector2(4,57)],-H)
	loops[0.0]=ring([Vector2(3,12),Vector2(112.8,12),Vector2(112.8,64),Vector2(3,64)],0.0)
	loops["plaza"]=ring([Vector2(-6,12),Vector2(-16,24),Vector2(-16,52),Vector2(-6,64)],-H,6.0)
	loops["terrace"]=ring([Vector2(149.8,16),Vector2(157.8,16),Vector2(157.8,60),Vector2(149.8,60)],0.0,6.0)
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
		for p in s.get_meta("seats"):info.seats.append([s.to_global(p[0]),s.global_rotation.y+p[1],p[2] if p.size()>2 else 0.0])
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
	var body=Node3D.new()
	add_child(body)
	body.position=pos
	var actor=preload("res://scripts/person.gd").new()
	actor.position=pos+Vector3.UP*.755
	actor.game=game
	# Shoppers and visitors wear the dressed chibi avatars; staff keep uniforms on Pufi.
	if CHIBI.size()>0 and (role in ["staff","guard"] or (role in ["shopper","visitor","sitter"] and rng.randf()<.75)):
		actor.avatar=CHIBI[rng.randi()%CHIBI.size()]
	world.add_child(actor)
	world.props.append(actor)
	actor.title={"staff":"Casier","shopper":"Client","sitter":"Musafir","visitor":"Trecător","cleaner":"Îngrijitor","guard":"Paznic"}[role]
	var p=actor.puppet
	if p.avatar!="":
		# Dressed chibis: staff and guards wear their uniform colour, shoppers a random outfit half the time.
		if role in ["staff","guard"]:
			p.dye("top_tint",Color(uniform if uniform!="" else "183669"))
			p.dye("bottom_tint",Color("1d1d22" if role=="guard" else PANTS[rng.randi()%PANTS.size()]))
		elif rng.randf()<.5:
			p.dye("top_tint",Color(SHIRTS[rng.randi()%SHIRTS.size()]))
			if rng.randf()<.5:p.dye("bottom_tint",Color(PANTS[rng.randi()%PANTS.size()]))
		return finish(actor,body,p,role,pos,face)
	var shirt=uniform if uniform!="" else SHIRTS[rng.randi()%SHIRTS.size()]
	for id in ["Hoodie","SleeveL","SleeveR"]:paint(p,id,shirt)
	var jeans=PANTS[rng.randi()%PANTS.size()]
	for id in ["PantsL","PantsR"]:paint(p,id,jeans)
	for id in ["ShoesL","ShoesR"]:paint(p,id,["f3f4f2","1d1d22","e84a3a","3878bc"][rng.randi()%4])
	var skin=SKIN[rng.randi()%SKIN.size()]
	for id in ["HeadBase","MittenL","MittenR"]:paint(p,id,skin)
	paint(p,"Hair",HAIR[rng.randi()%HAIR.size()])
	if p.parts.has("DuckCap"):p.parts.DuckCap.hide()
	if p.parts.has("FrogPack"):
		if rng.randf()<.2:paint(p,"FrogPack",SHIRTS[rng.randi()%SHIRTS.size()])
		else:p.parts.FrogPack.hide()
	var hat=rng.randf()
	if role=="guard":
		accessory(p,"Patrol",Vector3.ZERO)
		p.attach(world.models,"GuardVest","Body")
	elif role=="staff" or role=="cleaner" or hat<.22:
		if role in ["staff","cleaner"]:
			p.attach(world.models,"Apron","Body").material_override=material("uniform",shirt,false)
			p.parts.FrogPack.hide()
		var cap=MeshInstance3D.new()
		cap.mesh=world.models["Patrol"]
		cap.material_override=material("Cap",uniform if uniform!="" else SHIRTS[rng.randi()%SHIRTS.size()],false)
		p.sockets.Hat.add_child(cap)
		cap.position=Vector3(0,.004,0)
		cap.scale=Vector3.ONE*.998
	elif hat<.36:
		p.tools.MochiHat.reparent(p.sockets.Hat,false)
		p.tools.MochiHat.position.y=.077
		p.tools.MochiHat.material_override=material("Hat",SHIRTS[rng.randi()%SHIRTS.size()],false)
		p.tools.MochiHat.show()
	else:
		accessory(p,"Buns" if rng.randf()<.5 else "Curls",Vector3(0,.014,-.051))
	if rng.randf()<.33:accessory(p,"Specs",Vector3.ZERO)
	if role in ["shopper","visitor"] and rng.randf()<.55:
		var bag=MeshInstance3D.new()
		bag.mesh=world.models[["ShopBag","ShopBagBlack","ShopBagPink","FoodBag"][rng.randi()%4]]
		bag.material_override=world.toy
		p.sockets.HandR.add_child(bag)
		bag.position=Vector3(0,-.5,0)
		bag.scale=Vector3.ONE*.8
	if role=="cleaner":p.outfit("Brush")
	return finish(actor,body,p,role,pos,face)
func finish(actor,body,p,role,pos,face):
	if p.avatar!="" and role in ["shopper","visitor"] and rng.randf()<.55:
		var bag=MeshInstance3D.new()
		bag.mesh=world.models[["ShopBag","ShopBagBlack","ShopBagPink","FoodBag"][rng.randi()%4]]
		bag.material_override=world.toy
		p.sockets.HandR.add_child(bag)
		bag.position=Vector3(0,-p.arm_len*1.25,0)
		bag.scale=Vector3.ONE*.8
	# Bone attachments update with every pose. Drop the ones this shopper does not use.
	for id in p.sockets.keys():
		if p.sockets[id].get_child_count()==0:
			p.sockets[id].free()
			p.sockets.erase(id)
	var k=rng.randf_range(.9,1.08)
	actor.size_factor=k
	p.scale=Vector3.ONE*k
	var shade=actor.shade
	var n={"actor":actor,"body":body,"puppet":p,"role":role,"state":"walk","timer":0.0,"face":face,"speed":rng.randf_range(.9,1.35),
		"route":[],"i":0,"step":1,"queue":[],"id":npcs.size(),"low":0.0,"home":pos,"home_face":face,"shade":shade}
	p.rotation.y=face
	actor.person=n
	actor.mass=6.9*k
	actor.place(pos)
	npcs.append(n)
	return n
func accessory(p,id,at):
	var v=MeshInstance3D.new()
	v.mesh=world.models[id]
	v.material_override=world.toy
	p.sockets.Hat.add_child(v)
	v.position=at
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
		var n=spawn("cleaner",loops[y][3].lerp(loops[y][4],.5),0.0,"08b8ad")
		n.route=loops[y]
		n.i=4
		n.speed=.75
	# Outdoor visitors.
	for k in [["plaza",5],["park",3],["terrace",3],["south",1],["north",1],["west",2]]:
		if not loops.has(k[0]):continue
		var r=loops[k[0]]
		for i in k[1]:
			var at=i*r.size()/k[1]
			var n=spawn("visitor",r[at],0.0)
			n.route=r
			n.i=(at+1)%r.size()
			n.speed=rng.randf_range(.8,1.1)
	# Staff behind counters and sitters in restaurants.
	var staffed=0
	var seated=0
	for s in stores:
		var food=s.kind in ["burger","grill","taco","wok","pizza","salad","fries","cafe","dessert","bakery"]
		var take=4 if s.kind=="hyper" else 1
		var major=s.kind in ["tech","electronics","furniture","premium","toys","sport"]
		if s.staff.is_empty():take=0
		for j in mini(take,s.staff.size()):
			var st=s.staff[j]
			spawn("staff",st[0],st[1],s.node.get_meta("staff_color","") if s.node.has_meta("staff_color") else uniform_for(s))
			staffed+=1
		if food and s.seats.size()>0 and seated<9:
			for j in mini(1 if seated>4 else 2,s.seats.size()):
				var st=s.seats[j]
				var n=spawn("sitter",st[0],st[1])
				n.state="sit"
				n.puppet.position.y+=st[2]
				seated+=1
	for q in [Vector3(20,19,-H),Vector3(72.8,57,-H),Vector3(111.0,46,-H),Vector3(130.8,62,-H),Vector3(20,12,0),Vector3(72.8,64,0),Vector3(122.8,20,0),Vector3(112,56,0),Vector3(-10,38,-H)]:
		var n=spawn("guard",AFI.g(q.x,q.y,q.z),0.0,"183669")
		preload("res://scripts/security.gd").prepare(self,n,guards.size())
		guards.append(n)
	print("Crowd: ",npcs.size()," NPCs, staff ",staffed,", seated ",seated)
func uniform_for(s):
	return "147587"

# ---------------------------------------------------------------- behaviour
func _physics_process(dt):
	frame+=1
	if not game.shift:return
	gps.bake(world)
	var cam=get_viewport().get_camera_3d()
	var eye=cam.global_position if cam else Vector3.ZERO
	var player=game.player.global_position if game and game.player else Vector3(0,-100,0)
	# Frustum planes, so shoppers outside the view (to the sides as well as behind) skip their pose.
	var planes=cam.get_frustum() if cam else []
	for n in npcs:
		var b=n.body
		var actor=n.actor
		# Distant shoppers think, walk and animate at a lower rate with a larger step.
		# Guards and anything near the camera or the player stay at the full rate.
		var here=b.global_position
		var near=here.distance_squared_to(eye)
		var lazy=1 if actor.security or actor.rag or near<196 or here.distance_squared_to(player)<144 else (2 if near<900 else (3 if near<2500 else 6))
		if lazy>1 and (frame+n.id)%lazy!=0:continue
		var step=dt*lazy
		var previous=b.position
		if game.shift.night and actor.rag and not actor.security and not actor.carried:actor.departure()
		if actor.rag or actor.absent>0:continue
		var v=Vector3.ZERO
		if actor.security:
			v=preload("res://scripts/security.gd").tick(self,n,dt)
		else:
			if game.shift.night:
				if not actor.shelved:
					n.depart=n.get("depart",0.0)+step
					if n.depart>.38+(n.id%8)*.126:actor.vanish(true)
					else:
						n.puppet.position.y=-.751
						n.puppet.scale=Vector3.ONE*actor.size_factor*clampf(1.0-n.depart/(.38+(n.id%8)*.126),.03,1)
			else:
				if actor.shelved or n.get("depart",0)>0:
					n.depart=0.0
					actor.vanish(false)
					b.position=n.home
					previous=n.home
					reset_leg(n)
					n.puppet.scale=Vector3.ONE*actor.size_factor
				v=think(n,step,player)
		if actor.shelved:continue
		if b.position!=previous and not support(b):
			b.position=previous
			v=Vector3.ZERO
			if actor.security:n.retry=0.
			else:
				n.queue.clear()
				n.path=[]
				n.goal=Vector3.INF
				if not n.route.is_empty():n.i=posmod(n.i+n.step,n.route.size())
		if actor.position!=b.position+Vector3.UP*.755:actor.place(b.position)
		var dist=sqrt(near)
		var shown=dist<72
		if actor.visible!=shown:actor.visible=shown
		var blob=dist<19 and Engine.get_meta("blobs",true)
		if actor.shade.visible!=blob:actor.shade.visible=blob
		if not shown:continue
		# Keep walking silhouettes in long sight lines. Stationary staff do
		# not need a full skeleton update every frame outside the shop.
		var skip=1 if dist<9 else (2 if dist<20 else (3 if dist<32 else (5 if dist<48 else 8)))
		if dist>12 and (n.role=="staff" or n.state=="sit"):skip=12
		skip=lazy*ceili(float(skip)/lazy)
		if dist>3.5 and not planes.is_empty():
			var centre=b.global_position+Vector3.UP*.75
			var inside=true
			for pl in planes:
				if pl.distance_to(centre)>1.1:inside=false;break
			if not inside:continue
		if (frame+n.id)%skip!=0:continue
		var t=dt*skip
		if n.state=="sit":
			n.puppet.pose(t,n.face,0,0,0,0,0,0)
			n.puppet.seat()
		elif v.length()>.05:n.puppet.patrol(t,v)
		else:n.puppet.pose(t,n.face,0,0,n.low,0,0,0)
func reset_leg(n):
	n.queue.clear()
	n.path=[]
	n.goal=Vector3.INF
	n.timer=0.
	if n.role=="sitter":n.state="sit"
	elif n.role!="staff":n.state="walk"
	if n.route.is_empty():return
	n.i=0
	for j in n.route.size():
		if n.body.position.distance_squared_to(n.route[j])<n.body.position.distance_squared_to(n.route[n.i]):n.i=j
func support(b):
	var p=b.position
	var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.29,p-Vector3.UP*.36,1)
	var hit=world.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit or hit.normal.y<.68:return false
	b.position.y=hit.position.y
	return true
# Talking: E on a shopper. They stop, turn to the player and answer in a speech bubble.
const LINES={
	"staff":["Bună! Cu ce vă pot ajuta?","Avem reduceri la tot ce nu e pe raft.","Proba e în spate, oglinda minte frumos.","Plata doar cu zâmbetul. Glumesc, cu cardul.","Nu alergați printre rafturi, vă rog!","Mai avem o mărime. Ultima. Ca de obicei."],
	"guard":["Circulați, vă rog.","Te urmăresc, să știi.","Geamurile nu se sparg singure.","Am văzut tot pe camere.","Fără cumpărături zburătoare!"],
	"cleaner":["Atenție, e ud pe jos!","Cine a vărsat iar suc lângă fântână?","Calcă pe unde am șters, te rog.","Mătura asta are mai mulți ani decât tine."],
	"sitter":["Cafeaua de aici e excelentă.","Stau doar cinci minute. De două ore.","Ai încercat clătitele de la etaj?","Lasă-mă, îmi încarc bateriile."],
	"shopper":["Caut scările rulante de o oră.","Ai văzut reducerile de la etaj?","Prietena mea e tot la probe.","Am venit după șosete, plec cu un televizor.","Ce frumos e luminat atriumul!","Știi unde e food court-ul?"],
	"visitor":["Ai văzut Pufi pe undeva?","Ce de lume azi!","Mă plimb doar, nu cumpăr nimic. Promit.","Afară e frig, aici e vară.","Terasa de sus are cea mai bună priveliște."]}
func talk(n,player):
	var b=n.body
	var to=player-b.global_position
	n.talk=4.2
	if absf(to.x)+absf(to.z)>.01:n.face=atan2(to.x,to.z)
	var lines=LINES.get(n.role,LINES.visitor)
	var bubble:Label3D=n.get("bubble")
	if bubble==null or not is_instance_valid(bubble):
		bubble=Label3D.new()
		bubble.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		bubble.font_size=46
		bubble.pixel_size=.0042
		bubble.outline_size=14
		bubble.modulate=Color("fffaf0")
		bubble.outline_modulate=Color("2b2b31")
		bubble.no_depth_test=true
		bubble.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		bubble.width=520
		n.actor.add_child(bubble)
		n.bubble=bubble
	bubble.position=Vector3.UP*(1.35*n.actor.size_factor)
	var pick=lines[rng.randi()%lines.size()]
	if pick==n.get("said",""):pick=lines[(lines.find(pick)+1)%lines.size()]
	n.said=pick
	bubble.text=pick
	bubble.show()
func think(n,dt,player):
	var b=n.body
	n.timer-=dt
	if n.get("talk",0.0)>0:
		n.talk-=dt
		if n.talk<=0 and n.get("bubble"):n.bubble.hide()
		n.puppet.rotation.y=lerp_angle(n.puppet.rotation.y,n.face,1-exp(-6*dt))
		return Vector3.ZERO
	match n.state:
		"sit":
			return Vector3.ZERO
		"staff":
			return Vector3.ZERO
	if n.role=="staff":
		# Occasional glance around, otherwise face the customers.
		if n.timer<=0:
			n.timer=rng.randf_range(2.5,6)
			n.face=n.home_face+rng.randf_range(-.18,.18)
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
	if n.route.is_empty():return Vector3.ZERO
	var target=n.queue[0] if not n.queue.is_empty() else n.route[n.i]
	if n.role in ["shopper","cleaner"] and gps.done:
		if target!=n.get("goal",Vector3.INF):
			n.goal=target
			n.path=Array(NavigationServer3D.map_get_path(get_world_3d().navigation_map,b.position,target,true))
		while not n.path.is_empty() and b.position.distance_to(n.path[0])<.37:n.path.pop_front()
		if n.path.is_empty():target=b.position
		else:target=n.path[0]
	var diff=(target-b.global_position)
	diff.y=0
	if diff.length()<.35:
		if not n.queue.is_empty():
			n.queue.pop_front()
			if n.queue.size()==1:
				n.state="browse"
				n.timer=rng.randf_range(3,7)
			return Vector3.ZERO
		n.i=posmod(n.i+n.step,n.route.size())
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
				n.i=posmod(n.i+n.step,n.route.size())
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
