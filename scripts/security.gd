extends RefCounted
static func prepare(c,n,i):
	var t=i%3
	var k=[.94,1.08,1.23][t]
	n.actor.security=true
	n.actor.title=["Patrula • Sprint","Patrula • Șeful","Patrula • Tanc"][t]
	n.actor.size_factor=k
	n.actor.mass=k*8
	n.actor.life=[48,72,100][t]
	n.actor.hp=n.actor.life
	n.puppet.scale=Vector3.ONE*k
	n.puppet.parts.FrogPack.hide()
	n.speed=[5.65,5.02,4.52][t]
	n.damage=[12,17,23][t]
	n.alert=0.0
	n.lost=0.0
	n.last=n.home
	n.cool=0.0
	n.retry=0.0
	n.route=c.loops.terrace if i==6 else c.loops.plaza if i==8 else c.loops[-6.4 if n.home.y< -3 else 0.0]
	n.step=1 if i%2 else -1
	n.i=0
	for j in n.route.size():
		if n.home.distance_to(n.route[j])<n.home.distance_to(n.route[n.i]):n.i=j
	n.face=0.0
	n.queue=[]
static func tick(c,n,dt):
	var g=c.game
	var p=n.body.position
	var dest=g.player.position
	var diff=dest-p
	var d=diff.length()
	var face=Vector3(sin(n.face),0,cos(n.face))
	n.cool-=dt
	n.retry-=dt
	var chase=n.alert>=1
	var seen=false
	var shift=g.shift
	var radius=(17 if shift.night else 13)+mini(4,shift.day-1)
	if g.player.crouch>.6:radius*=.57
	if (shift.night or shift.crime>0 or chase) and d<radius and (chase or d<2.8 or face.dot(diff.normalized())>.31):
		var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.35,dest+Vector3.UP*(1.15-g.player.crouch*.48),1)
		seen=c.world.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	if seen:
		n.last=dest
		n.lost=5.8
		n.alert=minf(1,n.alert+dt*(1.35 if d<5 else .73))
		n.face=lerp_angle(n.face,atan2(diff.x,diff.z),1-exp(-10*dt))
		if not chase and n.alert>=1:
			g.audio.fx("dry")
			n.retry=0
			chase=true
	elif chase:
		n.lost-=dt
		if n.lost<=0:
			n.alert=.45
			chase=false
			n.retry=0
			shift.reward("escape")
	else:n.alert=maxf(0,n.alert-dt*.59)
	if chase and seen and d<1.53:
		if n.cool<=0:
			n.cool=1.36
			n.puppet.move_name="punch"
			shift.hurt(n.damage+mini(12,shift.day-1))
		n.puppet.progress=clampf((1.36-n.cool)*2.65,0,1)
		return Vector3.ZERO
	n.puppet.move_name=""
	if seen and not chase:return Vector3.ZERO
	n.search=maxf(0,n.get("search",0.0)-dt)
	var target=n.last if chase else (n.checkpoint if n.search>0 else n.route[n.i])
	if p.distance_to(target)<.86:
		if not chase:n.search=0;n.i=posmod(n.i+n.step,n.route.size())
		n.retry=0
		return Vector3.ZERO
	if not c.gps.done:return Vector3.ZERO
	if n.retry<=0:
		n.queue=c.gps.path(p,target)
		n.retry=.46 if chase else 5.2
		if not chase and n.queue.size()<2:
			n.i=posmod(n.i+n.step,n.route.size())
			n.retry=.18
	while n.queue.size()>0 and p.distance_to(n.queue[0])<.19:n.queue.pop_front()
	if n.queue.is_empty():
		if not chase or not seen or absf(diff.y)>.48:return Vector3.ZERO
		n.queue=[Vector3(dest.x,p.y,dest.z)]
	var dir=p.direction_to(n.queue[0])
	var speed=(n.speed+minf(1,(shift.day-1)*.14)) if chase else 1.53
	n.body.position=p.move_toward(n.queue[0],speed*dt)
	n.face=lerp_angle(n.face,atan2(dir.x,dir.z),1-exp(-10*dt))
	return dir*speed
