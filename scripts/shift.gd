extends RefCounted
const TASKS={
	"smoke":["Fumează în mall (F)",1],"tv":["Fură un televizor",1],"poster":["Vandalizează afișe (F)",2],
	"collect":["Ia marfă cu E",3],"eat":["Consumă gustări",2],"throw":["Aruncă obiecte cu Q",3],
	"wear":["Echipează o haină",1],"escape":["Scapă de patrulă",1],"metro":["Urcă pe scara rulantă",1],
	"shop":["Intră în magazine diferite",4],"lift":["Ridică un personaj",1],"street":["Ieși pe terasa Tucano",1],
	"knock":["Scoate un paznic din joc",1],"rare":["Găsește ceva epic",1],"roof":["Ieși pe terasă",1],
	"carusel":["Ia produse din Carusel",3],"combo":["Fă salturi duble",5],"toy":["Ia o baghetă sau un ciocan",1],
	"tech":["Ridică electronice",2],"undetected":["Secunde ascuns noaptea",25],"bus":["Ia o haină de afară",1]}
const AFI=preload("res://scripts/afi/layout.gd")
const JOBS=[["collect","eat","throw"],["smoke","tv","poster"],["wear","shop","lift"],["street","metro","bus"],["carusel","rare","escape"],["toy","tech","knock"],["combo","roof","undetected"]]
var g
var day=1
var night=false
var remaining=135.0
var length=135.0
var crime=0.0
var invuln=0.0
var spent=false
var delay=0.0
var score=0
var tasks=[]
var counts={}
var stock=[]
var visited={}
var best=0
var last
var tick=0.0
var stage=0.0
var last_light=-1.0
var hidden=0.0
var underground=false
var items
var pursuit=0
var next_sweep=0.0
var flash=0.0
var signs=[]
func setup(game):
	g=game
	items=g.items
	best=g.cfg.get_value("records","nights",0)
	var mall=g.world.get_node("Mall")
	# Poster and no-smoking panels on the west end caps of the central blocks, both floors.
	for spot in [[37.2,-6.4],[38.8,0.0]]:
		for k in 3:
			var py=38.0+(k-1)*4.18
			var panel=Node3D.new()
			mall.add_child(panel)
			panel.rotation.y=-PI*.5
			panel.position=AFI.g(spot[0]-.1,py,spot[1]+1.66)
			var smoke=k==1
			panel.name=("Fum" if smoke else "Afis")+"_"+str(panel.get_index())
			panel.add_to_group("smoke_spot" if smoke else "vandal_poster")
			var c="154971" if smoke else ("bd245a" if k==0 else "5c46bf")
			g.world.box(panel,Vector3.ZERO,Vector3(1.43,1.74,.17),"ffd787",.075)
			g.world.box(panel,Vector3(0,0,.088),Vector3(1.32,1.62,.038),c,.018)
			g.world.label(panel,Vector3(0,.54,.12),"AFI   /   BRAȘOV",.102,"ffdf99")
			g.world.label(panel,Vector3(0,.14,.12),"FĂRĂ\nFUM" if smoke else ("−50%" if k==0 else "2 + 1"),.224 if smoke else .31)
			g.world.label(panel,Vector3(0,-.52,.12),"F   •   Fumează" if smoke else "F   •   Mâzgălește",.117).visibility_range_end=6
			var ink=g.world.label(panel,Vector3(0,.04,.14),"HA!\nHA!",.39,"e4ff39",15)
			ink.rotation.z=.32
			ink.hide()
			signs.append([panel,ink])
	# Outdoor goods on the upper terrace: benches and tables with a garment or a snack on each.
	for row in [["Frog",150.8,18.0,"ParkBench"],["Boost",150.8,58.0,"ParkBench"],["Dash",156.8,30.0,"ParkBench"],["Pudding",153.8,24.0,"OutTable"],["Kit",153.8,52.0,"OutTable"],["Bunny",156.8,46.0,"ParkBench"],["Fizz",153.8,38.0,"OutTable"]]:
		if not g.world.models.has(row[3]) or not g.world.models.has(row[0]):continue
		var at=AFI.g(row[1],row[2],0.0)
		g.world.fixed(row[3],at,PI*.5,1.0,Vector3(1.0,.5,2.2) if row[3]=="ParkBench" else Vector3(1.2,.8,1.2))
		var y=.48 if row[3]=="ParkBench" else g.world.models[row[3]].get_aabb().size.y*g.world.collection.GROW.get(row[3],1.0)
		var ob=g.world.movable(row[0],at+Vector3(0,y,0),.58,.81,PI*.5,items.INFO[row[0]][0])
		ob.freeze=true
		ob.displayed=true
		ob.shade.hide()
	for o in g.world.props:
		if o.key=="TV":o.add_to_group("stealable_tv")
		if o.key in items.INFO:o.title=items.INFO[o.key][0]
		if o.displayed:stock.append(o)
	items.changed.connect(refresh)
	items.ate.connect(reward.bind("eat"))
	g.player.fx.connect(func(id):
		if id=="air":reward("combo"))
	g.hands.tossed.connect(func():reward("throw"))
	refresh()
	set_tasks()
	lighting(0.0)
	g.ui.banner.hide()
	g.ui.overlay.game=g
	g.ui.overlay.queue_redraw()
func refresh():
	g.player.speed=4.3*(1+items.stat("speed"))
	g.player.sprint=7.4*(1+items.stat("speed"))
	g.hands.strength=1.0+items.stat("throw")
	g.doll.dress(items)
	g.bag.preview.dress(items)
func interact():
	var p=g.player.global_position+Vector3.UP
	for pair in signs:
		var panel=pair[0]
		var local=panel.to_local(p)
		if local.z<0 or absf(local.x)>1.24 or local.length()>2.86:continue
		if panel.is_in_group("smoke_spot"):
			var puff=CPUParticles3D.new()
			g.world.add_child(puff)
			puff.position=p+Vector3.UP*.43
			puff.one_shot=true
			puff.amount=14
			puff.lifetime=1.6
			puff.gravity=Vector3(.32,.65,.0)
			puff.direction=Vector3.UP
			puff.initial_velocity_min=.4
			puff.initial_velocity_max=.83
			puff.mesh=SphereMesh.new()
			puff.mesh.radial_segments=10
			puff.mesh.rings=5
			puff.scale_amount_min=.1
			puff.scale_amount_max=.32
			var mat=StandardMaterial3D.new()
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color=Color(.82,.85,1,.41)
			puff.material_override=mat
			puff.finished.connect(puff.queue_free)
			puff.emitting=true
			reward("smoke")
		else:
			if pair[1].visible:return
			pair[1].show()
			g.burst(panel.global_position,8)
			reward("poster")
		offence(4.)
		return
	g.ui.toast("Afișele și zona fără fum sunt la capătul atriului")
func set_tasks():
	for pair in signs:pair[1].hide()
	tasks=JOBS[(day-1)%JOBS.size()].duplicate()
	if day>JOBS.size():
		var ids=TASKS.keys()
		ids.shuffle()
		tasks=ids.slice(0,3)
	visited.clear()
	counts.clear()
	hidden=0
	for id in tasks:counts[id]=0
	g.ui.list_tasks(self)
func reward(id):
	if id=="knock":score+=50
	if not id in tasks or counts[id]>=TASKS[id][1]:return
	counts[id]+=1
	if counts[id]==TASKS[id][1]:
		score+=100
		g.ui.toast("Bravo!   +100 puncte   •   +15 viață")
		items.hp=mini(items.max_hp(),items.hp+15)
		items.changed.emit()
		g.audio.fx("done")
		g.burst(g.player.position+Vector3.UP,16)
	g.ui.list_tasks(self)
func offence(seconds):
	crime=maxf(crime,seconds)
func take():
	var o=g.hands.held if g.hands.held else g.hands.nearest
	if not o or o.shelved or g.flop:return
	if o.get("person") and not g.hands.held and not o.rag:
		g.crowd.talk(o.person,g.player.global_position)
		return
	if not o.key in items.INFO:
		g.ui.toast("Ține clic dreapta ca să ridici obiectul")
		return
	g.actions.cancel()
	if not items.add(o.key):g.ui.toast("Rucsacul e plin");return
	g.hands.forget(o)
	g.hands.nearest=null
	o.shelved=true
	o.freeze=true
	o.hide()
	o.shade.hide()
	o.collision_layer=0
	o.collision_mask=0
	g.audio.fx("bag")
	offence(3.2)
	var desc=items.INFO[o.key][0]
	if o.key in items.WEAR:
		var w=items.WEAR[o.key]
		desc+="   •   "+w[4]+"   "+w[6]
		reward("wear")
		if w[4]!="Rar":reward("rare")
		if AFI.outside(o.home.origin):reward("bus")
	else:desc+="   •   Clic stânga pentru utilizare"
	g.ui.toast(desc)
	if o.key in ["Bonker","Baton"]:reward("toy")
	if AFI.inside_shop(o.home.origin,"CARUSEL"):reward("carusel")
	reward("collect")
func hurt(amount):
	if invuln>0 or g.state!="play":return
	invuln=.88
	flash=.37
	items.hp=maxi(0,items.hp-int(amount))
	items.changed.emit()
	g.audio.fx("ouch")
	g.player.stumble=.19
	if items.hp==0:
		g.ui.result="Nopți trecute   %d     •     Record   %d     •     Scor   %d"%[day-1,best,score]
		g.switch("dead")
func relight(v):
	var e=g.world.env
	var sun=g.world.sun
	var sky=e.sky.sky_material
	g.player.get_node("Glow").light_energy=.24+v*1.05
	var sunset=1.0-absf(v*2-1)
	sky.sky_top_color=Color("2774cb").lerp(Color("141938"),v)
	sky.sky_horizon_color=Color("95d4ff").lerp(Color("28316b"),v).lerp(Color("ff9f70"),sunset*.85)
	sky.ground_horizon_color=sky.sky_horizon_color
	e.ambient_light_color=Color("fff1e6").lerp(Color("b4bcff"),v)
	var a=float(Engine.get_meta("ambient",.42))
	e.ambient_light_energy=lerpf(a,a*.68,v)
	e.fog_light_color=sky.sky_horizon_color
	sun.light_energy=lerpf(1.31,.26,v)
	sun.light_color=Color("ffdfb4").lerp(Color("819cff"),v).lerp(Color("ffbb84"),sunset*.61)
	sun.rotation_degrees=Vector3(-62+v*34,-32+v*46,0)
	e.glow_enabled=g.settings.quality>0
	e.glow_intensity=.44+.135*v
	e.glow_bloom=.013+.024*v
func lighting(v):
	if absf(v-last_light)<.009:return
	relight(v)
	last_light=v
func transition():
	night=not night
	if night:
		length=95+mini(85,8*(day-1))
		next_sweep=5.0
		g.ui.timer=0
		g.ui.announce("NOAPTEA  "+str(day))
		g.audio.fx("pause")
	else:
		score+=250
		best=maxi(day,best)
		g.cfg.set_value("records","nights",best)
		g.save()
		g.ui.announce("AI SUPRAVIEȚUIT!")
		g.audio.fx("victory")
		g.burst(g.player.position+Vector3.UP,52)
		day+=1
		length=135.0
		crime=0
		for n in g.crowd.guards:
			n.alert=0.0
			n.lost=0.0
			n.retry=0.0
			n.search=0
			n.actor.hp=n.actor.life
		for o in stock:
			if not o.shelved:continue
			o.shelved=false
			o.freeze=true
			o.transform=o.home
			o.linear_velocity=Vector3.ZERO
			o.angular_velocity=Vector3.ZERO
			o.collision_layer=2
			o.collision_mask=7
			o.displayed=true
			o.set_physics_process(false)
			o.show()
		set_tasks()
	remaining=length
	stage=3.1
func stamina(dt,cmd):
	if spent and items.energy>items.cap()*.26:spent=false
	if spent:cmd.run=false
	if cmd.run and cmd.dir.length_squared()>.1 and not cmd.low:
		delay=.89
		items.energy=maxf(0,items.energy-17.5*dt)
		if items.energy<=0:spent=true
	else:
		delay-=dt
		if delay<=0:items.energy=minf(items.cap(),items.energy+dt*21)
func step(dt,cmd):
	remaining-=dt
	if remaining<=0:transition()
	stage=maxf(0,stage-dt)
	g.ui.banner.visible=stage>0
	g.ui.banner.modulate.a=clampf(stage*2,0,1)
	invuln-=dt
	flash=maxf(0,flash-dt)
	crime=maxf(0,crime-dt)
	stamina(dt,cmd)
	var p=g.player.position
	var ob=g.hands.held
	if ob and ob!=last:
		if ob.key=="Mochi":
			reward("lift")
			offence(4)
		elif ob.key=="TV":
			reward("tv")
			reward("tech")
			offence(4)
		elif ob.key in ["Controller","Headphones","Phone","Tablet"]:reward("tech")
		if stock.has(ob):offence(3)
	last=ob
	if g.buddy.shelved!=night and not g.buddy.rag:
		g.buddy.shelved=night
		g.buddy.freeze=night
		g.buddy.visible=not night
		g.buddy.shade.visible=not night
		g.buddy.collision_layer=0 if night else 2
		g.buddy.set_physics_process(not night)
	g.ui.overlay.queue_redraw()
	tick-=dt
	if tick>0:return
	tick=.1
	lighting(smoothstep(0,12,remaining) if night else 1.0-smoothstep(0,14,remaining))
	pursuit=0
	var nearest=null
	var danger=false
	for n in g.crowd.guards:
		if n.actor.shelved or n.actor.rag:continue
		if n.alert>0:danger=true
		if n.alert>=1:pursuit+=1
		elif not nearest or p.distance_to(n.body.position)<p.distance_to(nearest.body.position):nearest=n
	if night:
		next_sweep-=.1
		if not danger:
			hidden+=.1
			if hidden>=1:
				hidden-=1
				reward("undetected")
		if not pursuit and nearest and next_sweep<=0:
			next_sweep=maxf(10,21-day)
			nearest.checkpoint=p+Vector3(randf_range(-4,4),0,randf_range(-4,4))
			nearest.search=15.0
			nearest.retry=0.0
	if AFI.in_rect(p,AFI.TUCANO_TERRACE) and p.y< -5:reward("street")
	if AFI.in_rect(p,AFI.TERRACE) and p.y>-.6:reward("roof")
	for e in AFI.ESCALATORS:
		if AFI.in_rect(p,AFI.escalator_hole(e)) and p.y>-5.8 and p.y< -.6:underground=true
	if underground and p.y>-.3:
		underground=false
		reward("metro")
	if "shop" in tasks:
		for s in g.crowd.stores:
			if not visited.has(s.node) and p.distance_to(s.entrance)<2:
				visited[s.node]=true
				reward("shop")
	g.ui.clock(self)
