extends RefCounted
# Build-time exterior: roof terrace, plazas, streets, park, distant city and mountains.
# Coordinates are plan coordinates (see mall.gd): the mall runs along +x, ground level is y=-H.
const H=6.4
const ROAD="4b4f58"
var m
var g
var rng=RandomNumberGenerator.new()
var paved=[]
var paths={}

func build(builder):
	m=builder
	rng.seed=4242
	terrace()
	facades()
	ground()
	plaza()
	park()
	streets()
	greenery()
	skyline()
	var node=m.group("Trasee",0,0,0)
	for k in paths:node.set_meta(k,paths[k])
	m.flush()

func mat(p,a,b,j,s=1.0,r=.7):
	return m.floor_material(p,a,b,j,s,r)
func quad(x1,x2,z1,z2,y,material,lift=.006,keep=true):
	if keep:paved.append(Rect2(x1,z1,x2-x1,z2-z1))
	return m.overlay([Vector3(x1,y,z1),Vector3(x2,y,z1),Vector3(x2,y,z2),Vector3(x1,y,z2)],material,lift)
func free_spot(p:Vector2,margin=1.2):
	if p.x>-34 and p.x<99 and p.y>-44 and p.y<38:return false
	for r in paved:
		if r.grow(margin).has_point(p):return false
	return true
func tree(id,p,sz=1.0,ang=0.0):
	m.kit(id,p,ang,sz,false)
	m.w.solid(g,p+Vector3.UP*1.1*sz,Vector3(.36,2.2,.36)*sz)
	m.blob(p,2.6*sz,2.6*sz)

# ---------------------------------------------------------------- roof terrace
func terrace():
	g=m.group("Terasa_Verde",0,0,0)
	m.reach=120.0
	m.kit_shadow=true
	var x1=-18.0
	var x2=14.0
	var z1=-41.2
	var z2=-27.4
	m.slab([Vector2(x1,z1),Vector2(x2,z1),Vector2(x2,z2),Vector2(x1,z2)],0,false,mat(5,"ece4d4","ddd2be","b3a790",1.1,.75))
	# Fascia over the hypermarket facade and a glass balustrade on the open sides.
	m.part(Vector3(-2,-.2,z1-.06),Vector3(32.3,.46,.2),"f2ece1")
	m.part(Vector3(-2,-.36,z1-.16),Vector3(32.3,.1,.1),"147587")
	m.rail(Vector3(x1,0,z1+.12),Vector3(x2,0,z1+.12))
	m.rail(Vector3(x1+.12,0,z1+.12),Vector3(x1+.12,0,-28.1))
	m.rail(Vector3(x2-.12,0,z1+.12),Vector3(x2-.12,0,-27.6))
	# Zones: wooden boardwalk from the lobby door, a cafe on pavers, a garden lawn.
	quad(-4.6,.6,z1+.3,z2-.02,0,mat(6,"cf9a62","b98552","6f4630",1.0,.7),.012,false)
	quad(1.2,13.6,z1+.4,-28.2,0,mat(1,"efd9bb","e3c8a2","c19f78",.9,.7),.012,false)
	quad(-17.6,-5.0,z1+.4,-28.3,0,mat(4,"86c95e","62ad4c","000000",1.0,.9),.014,false)
	quad(-4.6,.6,z1-1.0,z1+.3,0,mat(6,"cf9a62","b98552","6f4630",1.0,.7),.012,false)
	# Planter line along the railing.
	for i in 9:
		var x=x1+1.4+i*3.6
		if x>-5.2 and x<1.4:continue
		m.kit("Planter",Vector3(x,0,z1+.95),0.0,1.0)
	for x in [-15.5,-12.0,-8.6]:
		m.kit("FlowerBed",Vector3(x,0,-31.2),0.0,1.0)
	# Raised round tree planters with seating ledges.
	for p in [Vector3(-14.5,0,-36.0),Vector3(-7.8,0,-35.0),Vector3(10.6,0,-30.0),Vector3(3.5,0,-38.6)]:
		m.part(p+Vector3.UP*.26,Vector3(2.6,.52,2.6),"e4d9c6","Columns")
		m.part(p+Vector3.UP*.53,Vector3(2.3,.04,2.3),"6b4a2e","Columns")
		m.part(p+Vector3.UP*.5,Vector3(2.75,.08,2.75),"cf9a62","Columns")
		m.w.solid(g,p+Vector3.UP*.26,Vector3(2.4,.52,2.4))
		m.kit(["TreeRound","TreeBlossom","TreeAutumn","TreeRound"][int(absf(p.x))%4],p+Vector3.UP*.53,rng.randf()*6,1.05,false)
		m.w.solid(g,p+Vector3.UP*1.6,Vector3(.4,2.2,.4))
	# Garden: loungers and benches facing the mountains.
	for i in 3:
		m.w.movable("Lounger",g.to_global(Vector3(-16.2+i*1.5,0,-38.4)),8,1,g.global_rotation.y+PI,"Șezlong")
	for x in [-11.4,-9.6]:
		m.kit("ParkBench",Vector3(x,0,-38.9),PI,1.0)
	for i in 2:
		m.w.movable("Pillow",g.to_global(Vector3(-11+i*1.2,.05,-33.2)),.8,1.6,0,"Puf")
	m.w.movable("ToyBall",g.to_global(Vector3(-8.8,.05,-31.6)),.5,1.6,0,"Minge")
	# Cafe tables with parasols.
	for i in 3:
		for j in 2:
			var p=Vector3(3.6+i*3.6,0,-30.6-j*4.6)
			m.kit("Parasol" if (i+j)%2==0 else "ParasolRed",p,0.0,1.0,false)
			m.w.solid(g,p+Vector3.UP*1.2,Vector3(.12,2.4,.12))
			m.w.movable("OutTable",g.to_global(p+Vector3(.0,0,0)),6,1,g.global_rotation.y,"Masă")
			for s in [-1,1]:
				m.w.movable("OutChair",g.to_global(p+Vector3(s*.78,0,0)),3.4,1,g.global_rotation.y-s*PI*.5,"Scaun")
	m.kit("CoffeeBar",Vector3(8.0,0,-28.15),0.0,.8)
	for x in [-16.8,-4.9,1.0,13.2]:
		m.kit("StreetLamp",Vector3(x,0,-28.4),-PI*.5,.75)
	# A framed sign at the viewpoint.
	for s in [-1,1]:m.part(Vector3(-2+s*2.2,1.4,-40.3),Vector3(.14,2.8,.14),"2b2b31")
	m.part(Vector3(-2,2.62,-40.3),Vector3(4.6,.62,.16),"3d9a5c")
	m.lettering(Vector3(-2,2.62,-40.2),"TERASA  VERDE",.42,"fff6ce",0.0,80)
	m.lettering(Vector3(-2,2.62,-40.4),"TERASA  VERDE",.42,"fff6ce",PI,80)
	m.lamp(Vector3(6,3.2,-33),2.2,9.0,"ffe2bd")
	paths["terrace"]=[Vector3(-2,0,-29.5),Vector3(-2,0,-38.5),Vector3(-9,0,-34.5),Vector3(-2,0,-33.5),Vector3(7.4,0,-33.0),Vector3(-2,0,-29.5)]

# ---------------------------------------------------------------- end facades
# The end rooms expose tall side walls on the street. Clad them like the rest of the building
# with glazing bands, fins, a floor band and store signage for each level.
func endcap(x,za,zb,out,signs):
	var len=zb-za
	var zc=(za+zb)*.5
	var ox=x+out*.16
	var top=6.7
	m.part(Vector3(ox,(top-H)*.5,zc),Vector3(.12,top+H,len),"f2ece1")
	for y in [-H+2.7,2.75]:
		m.part(Vector3(ox+out*.05,y,zc),Vector3(.06,2.5,len-.6),"8fc9df")
		var n=maxi(2,int(len/1.6))
		for k in n+1:m.part(Vector3(ox+out*.09,y,za+.3+k*(len-.6)/n),Vector3(.06,2.5,.08),"e4d9c6")
	var f=maxi(2,int(len/3.0))
	for k in f+1:m.part(Vector3(ox+out*.18,(top-H)*.5,za+k*len/f),Vector3(.3,top+H,.22),"e4d9c6")
	m.part(Vector3(ox+out*.1,-.2,zc),Vector3(.2,.44,len+.2),"147587")
	m.part(Vector3(ox+out*.12,.06,zc),Vector3(.2,.1,len+.2),"ffb72e")
	m.part(Vector3(ox+out*.06,top-.2,zc),Vector3(.3,.5,len+.3),"f2ece1")
	m.part(Vector3(ox+out*.12,-H+.3,zc),Vector3(.24,.6,len+.1),"b9b3a8")
	for i in signs.size():
		var s=signs[i]
		var y=[-H+4.9,5.25][i]
		var w=minf(len-1.2,s[0].length()*.62+1.2)
		m.part(Vector3(ox+out*.32,y,zc),Vector3(.2,1.0,w),s[1])
		m.lettering(Vector3(ox+out*.44,y,zc),s[0],.52,"fff6ce",out*PI*.5,120)
func facades():
	g=m.group("Fatade_Capete",0,0,0)
	endcap(96,-29.4,-12.0,1,[["PAS REPEDE","1d1d22"],["LUNA PARK","3878bc"]])
	endcap(96,9.5,20.5,1,[["CULOARE","08b8ad"],["VITRINA MARE","ff6861"]])
	endcap(-31,-22.5,-10.0,-1,[["PUDRA","e8798c"],["STELUȚA","1e5a46"]])
	endcap(-31,10.0,29.8,-1,[["ZARVA","2b2b31"],["PIZZA PANIC","e84a3a"]])
	# Hypermarket sign over the north promenade.
	m.part(Vector3(-2,-2.6,-41.5),Vector3(14,1.6,.24),"2b4fa3")
	m.part(Vector3(-2,-3.45,-41.55),Vector3(14,.12,.26),"e84a3a")
	m.lettering(Vector3(-2,-2.6,-41.66),"CARUSEL   HIPERMARKET",.75,"fff6ce",PI,140)
	m.part(Vector3(7,2.8,33.62),Vector3(15,2.0,.3),"147587")
	m.part(Vector3(7,1.72,33.66),Vector3(15,.14,.32),"ffb72e")
	m.lettering(Vector3(7,2.8,33.8),"MALL   MAYHEM",1.2,"fff6ce",0.0,160)

# ---------------------------------------------------------------- ground, paving, roads
func ground():
	g=m.group("Teren",0,-H,0)
	m.reach=0.0
	m.kit_shadow=false
	quad(-700,800,-700,700,0,mat(4,"8acb60","6fb352","000000",2.4,.92),-.012,false)
	var body=m.w.solid(g,Vector3(62,-.5,0),Vector3(330,1,210))
	# Invisible boundary walls hidden by hedges, see greenery().
	for b in [[Vector3(-92,2,0),Vector3(1,8,210)],[Vector3(218,2,0),Vector3(1,8,210)],[Vector3(62,2,-100),Vector3(330,8,1)],[Vector3(62,2,100),Vector3(330,8,1)]]:
		m.w.solid(g,b[0],b[1])
	var stone=mat(5,"e6dfd1","d6ccb9","aca28f",1.2,.75)
	var pale=mat(5,"efe9dc","e2d9c7","b9ae9b",1.0,.75)
	# Promenade around the mall.
	quad(-60,148,-48,-41.6,0,stone)
	quad(-60,148,37.5,46,0,stone)
	quad(-62,-31.2,-41.6,37.5,0,pale)
	quad(96.2,148,-41.6,37.5,0,pale)
	# Lawns between the setback facades and the promenade, with planting strips.
	for p in [[-31,-18,-41.6,-28],[14,96,-41.6,-34]]:
		quad(p[0],p[1],p[2],p[3],0,mat(4,"8acb60","6fb352","000000",1.2,.92),.003,false)

func plaza():
	g=m.group("Piateta_Intrare",0,-H,0)
	m.reach=140.0
	m.kit_shadow=true
	# Feature paving: a large circle of warm stone around the fountain.
	quad(108,132,-12,12,0,mat(1,"e9d4b4","dcc39d","b59a74",1.6,.7),.012,false)
	m.kit("Fountain",Vector3(120,0,0),0.0,1.25)
	var spray=CPUParticles3D.new()
	g.add_child(spray)
	spray.position=Vector3(120,2.6,0)
	spray.amount=120
	spray.lifetime=1.3
	spray.direction=Vector3.UP
	spray.spread=16
	spray.initial_velocity_min=3.2
	spray.initial_velocity_max=4.2
	spray.gravity=Vector3.DOWN*8
	spray.mesh=SphereMesh.new()
	spray.mesh.radius=.035
	spray.mesh.height=.07
	spray.mesh.radial_segments=6
	spray.mesh.rings=3
	var water=StandardMaterial3D.new()
	water.albedo_color=Color("bfefff")
	water.roughness=.1
	spray.mesh.material=water
	spray.visibility_range_end=90
	for i in 8:
		var a=i*TAU/8+PI/8
		var p=Vector3(120+cos(a)*7.4,0,sin(a)*7.4)
		m.kit("ParkBench",p,-a-PI*.5,1.0)
	for s in [-1,1]:
		for x in [102.5,111.5,128.5,137.5]:
			m.kit("FlowerBed",Vector3(x,0,s*16.5),0.0,1.0)
		for x in [106,118,130,142]:
			tree("TreeRound" if x%4==2 else "TreeBlossom",Vector3(x,0,s*21.5),1.1,x)
		m.kit("BikeRack",Vector3(104,0,s*27),0.0,1.0)
		m.kit("Bin",Vector3(108.8,0,s*13.2),0.0,1.0)
		for i in 3:m.kit(["FlagTeal","FlagSun","FlagRed"][i],Vector3(99+i*1.6,0,s*13.6),PI*.5,1.0,false)
	for z in range(-30,31,3):
		if absf(z)<6:continue
		m.kit("Bollard",Vector3(147.4,0,z),0.0,1.0)
	for p in [Vector3(100,0,-9),Vector3(100,0,9),Vector3(140,0,-9),Vector3(140,0,9)]:
		m.kit("StreetLamp",p,PI if p.x>120 else 0.0,1.0)
	for s in [-1,1]:m.part(Vector3(112+s*3.6,1.7,-30.6),Vector3(.2,3.4,.2),"2b2b31")
	m.part(Vector3(112,3.0,-30.6),Vector3(7.8,.9,.2),"147587")
	m.part(Vector3(112,2.5,-30.6),Vector3(7.8,.08,.24),"ffb72e")
	m.lettering(Vector3(112,3.0,-30.48),"PIAȚETA   MALL   MAYHEM",.5,"fff6ce",0.0,80)
	paths["plaza"]=[Vector3(100,-H,4),Vector3(112,-H,10),Vector3(128,-H,10),Vector3(140,-H,0),Vector3(128,-H,-10),Vector3(112,-H,-10),Vector3(100,-H,-4),Vector3(104,-H,22),Vector3(130,-H,26),Vector3(140,-H,8)]

func park():
	g=m.group("Parc",0,-H,0)
	m.reach=170.0
	m.kit_shadow=true
	var path=mat(5,"e8dccb","d9cbb4","b1a28a",1.0,.75)
	quad(166,212,-44,-40,0,path)
	quad(166,212,40,44,0,path)
	quad(166,170,-44,44,0,path)
	quad(208,212,-44,44,0,path)
	quad(170,208,-2,2,0,path)
	quad(187,191,-40,40,0,path)
	quad(181,197,-8,8,0,mat(1,"e9d4b4","dcc39d","b59a74",1.4,.7),.012)
	m.kit("Fountain",Vector3(189,0,0),0.0,1.0)
	for i in 6:
		for s in [-1,1]:
			m.kit("ParkBench",Vector3(174+i*6.6,0,s*45.6),PI if s>0 else 0.0,1.0)
	for i in 5:
		for s in [-1,1]:
			m.kit("StreetLamp",Vector3(173+i*8.6,0,s*38.6),PI*.5*s,1.0)
			m.kit("FlowerBed",Vector3(179+i*5,0,s*12.5),0.0,1.0)
	for p in [Vector3(198,0,-22),Vector3(178,0,22)]:
		m.kit("Rug",p,0.0,2.0,false)
		m.w.movable("ToyBall",g.to_global(p+Vector3(.6,.05,0)),.5,1.8,0,"Minge")
	for i in 4:
		m.kit("OutTable",Vector3(200+(i%2)*3,0,18+(i/2)*3.2),0.0,1.0)
		for s in [-1,1]:m.kit("OutChair",Vector3(200+(i%2)*3+s*.78,0,18+(i/2)*3.2),-s*PI*.5,1.0)
	paths["park"]=[Vector3(168,-H,-42),Vector3(189,-H,-42),Vector3(210,-H,-42),Vector3(210,-H,0),Vector3(210,-H,42),Vector3(189,-H,42),Vector3(168,-H,42),Vector3(168,-H,0),Vector3(185,-H,0),Vector3(189,-H,-20),Vector3(189,-H,20)]

func streets():
	g=m.group("Strazi",0,-H,0)
	m.reach=260.0
	m.kit_shadow=true
	var asphalt=mat(7,"4b4f58","555a63","3b3e48",1.0,.9)
	quad(150,163,-100,100,0,asphalt,.009)
	quad(-92,150,48,60,0,asphalt,.009)
	quad(-92,150,-62,-50,0,asphalt,.009)
	var walk=mat(5,"d9d5cc","cbc5b8","a39d90",.9,.8)
	quad(148,150,-100,100,0,walk,.01)
	quad(163,166,-100,100,0,walk,.011)
	quad(-92,148,46,48,0,walk,.01)
	quad(-92,148,-50,-48,0,walk,.01)
	for z in range(-96,97,6):
		m.part(Vector3(156.5,.016,z),Vector3(.18,.01,3.0),"fff2c0")
	for x in range(-88,148,6):
		m.part(Vector3(x,.016,54),Vector3(3.0,.01,.18),"fff2c0")
		m.part(Vector3(x,.016,-56),Vector3(3.0,.01,.18),"fff2c0")
	for i in 8:
		m.part(Vector3(151.0+i*1.6,.017,0),Vector3(.8,.01,6),"f7f7f2")
		m.part(Vector3(118,.017,49+i*1.45),Vector3(6,.01,.7),"f7f7f2")
	var cars=["CarRed","CarBlue","CarYellow","CarWhite","CarGreen"]
	for i in 12:
		var z=-90+i*15+rng.randf()*3
		if absf(z)<12:continue
		m.kit(cars[i%5],Vector3(151.6 if i%2 else 161.2,0,z),0.0 if i%2 else PI,1.0)
	for i in 10:
		var x=-80+i*21+rng.randf()*4
		if absf(x-118)<10:continue
		m.kit(cars[(i+2)%5],Vector3(x,0,49.5),PI*.5,1.0)
		m.kit(cars[(i+3)%5],Vector3(x+8,0,-51.5),-PI*.5,1.0)
	m.kit("BusStop",Vector3(70,0,46.4),PI,1.0)
	m.kit("BusStop",Vector3(164.8,0,-24),-PI*.5,1.0)
	for x in range(-80,150,14):
		m.kit("StreetLamp",Vector3(x,0,46.6),-PI*.5,1.0)
		m.kit("StreetLamp",Vector3(x,0,-48.6),PI*.5,1.0)
		if x%28==0:
			m.kit("Bin",Vector3(x+2,0,45.4),0.0,1.0)
			m.kit("ParkBench",Vector3(x+5,0,44.6),PI,1.0)
			m.kit("ParkBench",Vector3(x+5,0,-46.6),0.0,1.0)
	for z in range(-90,91,15):m.kit("StreetLamp",Vector3(148.6,0,z),0.0,1.0)
	paths["south"]=[Vector3(-50,-H,42),Vector3(0,-H,42),Vector3(60,-H,42),Vector3(120,-H,42),Vector3(145,-H,30)]
	paths["north"]=[Vector3(-50,-H,-45),Vector3(0,-H,-45),Vector3(60,-H,-45),Vector3(120,-H,-45),Vector3(145,-H,-30)]
	paths["west"]=[Vector3(-40,-H,-30),Vector3(-50,-H,0),Vector3(-40,-H,30),Vector3(-36,-H,0)]

func greenery():
	# Trees and shrubs on the lawns, kept off the paving and roads.
	g=m.group("Arbori",0,-H,0)
	m.reach=320.0
	m.kit_shadow=true
	var ids=["TreeRound","TreeRound","TreeTall","TreePine","TreeAutumn","TreeBlossom"]
	var placed=0
	var tries=0
	while placed<170 and tries<4000:
		tries+=1
		var p=Vector2(rng.randf_range(-90,216),rng.randf_range(-98,98))
		if not free_spot(p,2.2):continue
		if p.x>150 and p.x<166:continue
		if p.y>46 and p.y<62 or p.y<-48 and p.y>-64:continue
		tree(ids[rng.randi()%ids.size()],Vector3(p.x,0,p.y),rng.randf_range(.9,1.35),rng.randf()*TAU)
		placed+=1
	# West esplanade avenue.
	for z in [-24,-12,12,24]:
		for x in [-56,-44]:tree("TreeRound",Vector3(x,0,z),1.1,x+z)
	for x in [-58,-50,-42]:
		m.kit("ParkBench",Vector3(x,0,-4),0.0,1.0)
		m.kit("ParkBench",Vector3(x,0,4),PI,1.0)
	g=m.group("Tufisuri",0,-H,0)
	m.reach=110.0
	m.kit_shadow=false
	placed=0
	tries=0
	while placed<240 and tries<5000:
		tries+=1
		var p=Vector2(rng.randf_range(-90,216),rng.randf_range(-98,98))
		if not free_spot(p,.8):continue
		if p.x>148 and p.x<166:continue
		if p.y>46 and p.y<62 or p.y<-48 and p.y>-64:continue
		m.kit("FlowerBush" if rng.randf()<.3 else "Bush",Vector3(p.x,0,p.y),rng.randf()*TAU,rng.randf_range(.8,1.4),false)
		placed+=1
	# Facade planting along the mall.
	for x in range(-28,96,5):
		for s in [-1,1]:
			var z=-36.0 if s<0 else 36.5
			if s<0 and x>-19 and x<15:z=-42.4
			if s<0 and x<-18:z=-30.0
			m.kit("Bush",Vector3(x,0,z),x*.7,1.0,false)
	# Boundary hedges.
	for x in range(-90,218,3):
		for z in [-99.0,99.0]:m.kit("Hedge",Vector3(x,0,z),0.0,1.0,false)
	for z in range(-99,100,3):
		for x in [-91.0,217.0]:m.kit("Hedge",Vector3(x,0,z),PI*.5,1.0,false)
	g=m.group("Iarba",0,-H,0)
	m.reach=46.0
	placed=0
	tries=0
	while placed<700 and tries<6000:
		tries+=1
		var p=Vector2(rng.randf_range(-90,216),rng.randf_range(-98,98))
		if not free_spot(p,.3):continue
		m.kit("GrassTuft",Vector3(p.x,0,p.y),rng.randf()*TAU,rng.randf_range(.8,1.5),false)
		placed+=1

# ---------------------------------------------------------------- distant world
func far(id,p,sc,ang=0.0):
	if not m.kits.has(id):m.kits[id]=[]
	m.kits[id].append(Transform3D(Basis(Vector3.UP,ang).scaled(sc),p))
func skyline():
	g=m.group("Oras_Munti",0,-H,0)
	m.reach=0.0
	m.kit_shadow=false
	# Old town toward the terrace view: pastel houses with orange roofs and a church.
	var houses=["HouseA","HouseB","HouseC","HouseD"]
	for i in 70:
		var x=rng.randf_range(-160,180)
		var z=rng.randf_range(-230,-125)
		far(houses[i%4],Vector3(x,0,z),Vector3.ONE*rng.randf_range(.9,1.3),rng.randf()*.3+(PI*.5 if i%3==0 else 0.0))
	far("Church",Vector3(30,0,-200),Vector3.ONE*1.1,PI*.5)
	# Modern blocks and towers on the other sides.
	var blocks=["BlockA","BlockB","BlockC","BlockA","Tower"]
	for i in 90:
		var a=rng.randf_range(-.15,PI+.15)
		var r=rng.randf_range(150,270)
		var p=Vector3(40+cos(a)*r*1.3,0,sin(a)*r)
		if p.z<120 and p.x<240 and p.x>-130:p.z+=120
		far(blocks[i%5] if r>170 else blocks[i%4],p,Vector3.ONE*rng.randf_range(.9,1.4),rng.randf()*TAU)
	for i in 20:
		var z=rng.randf_range(-140,140)
		far(blocks[i%4],Vector3(rng.randf_range(250,330),0,z),Vector3.ONE*1.2,rng.randf()*TAU)
		far(blocks[(i+1)%4],Vector3(rng.randf_range(-230,-150),0,z),Vector3.ONE*1.2,rng.randf()*TAU)
	# Mountains: a forested landmark peak behind the old town and snowy ranges around.
	far("MountainA",Vector3(-10,-2,-540),Vector3(320,240,210))
	far("MountainB",Vector3(-330,-4,-560),Vector3(340,260,260),.6)
	far("MountainC",Vector3(300,-4,-620),Vector3(420,300,300),-.4)
	far("MountainB",Vector3(700,-4,-120),Vector3(320,240,420),1.7)
	far("MountainA",Vector3(620,-4,420),Vector3(380,220,300),2.3)
	far("MountainC",Vector3(100,-4,640),Vector3(460,250,300),3.0)
	far("MountainB",Vector3(-560,-4,260),Vector3(340,230,360),4.1)
	far("MountainA",Vector3(-600,-4,-200),Vector3(300,240,300),5.0)
	for p in [Vector3(-300,-1,-380),Vector3(320,-1,-400),Vector3(420,-1,200),Vector3(-330,-1,120),Vector3(150,-1,380)]:
		far("Hill",p,Vector3(140,60,120),p.x)
	for i in 12:
		var a=i*TAU/12+rng.randf()
		var r=rng.randf_range(260,520)
		far("Cloud",Vector3(40+cos(a)*r,rng.randf_range(80,130),sin(a)*r),Vector3.ONE*rng.randf_range(7,13),rng.randf()*TAU)
	m.lettering(Vector3(-25,92,-440),"BRAȘOV",14.0,"ffffff",0.0,0)
