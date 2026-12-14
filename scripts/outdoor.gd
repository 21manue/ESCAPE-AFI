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
	green_roof()
	terrace()
	facades()
	ground()
	plaza()
	park()
	streets()
	street_life()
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

# ---------------------------------------------------------------- green roof
# The hypermarket roof on the north side: planted, with skylights, not open to visitors.
func green_roof():
	g=m.group("Acoperis_Verde",0,0,0)
	m.reach=120.0
	m.kit_shadow=false
	var x1=-18.0
	var x2=14.0
	var z1=-41.2
	var z2=-27.4
	m.slab([Vector2(x1,z1),Vector2(x2,z1),Vector2(x2,z2),Vector2(x1,z2)],0,false,mat(4,"86c95e","62ad4c","000000",1.0,.9))
	m.part(Vector3(-2,-.2,z1-.06),Vector3(32.3,.46,.2),"f2ece1")
	m.part(Vector3(-2,-.36,z1-.16),Vector3(32.3,.1,.1),"147587")
	m.rail(Vector3(x1,0,z1+.12),Vector3(x2,0,z1+.12))
	m.rail(Vector3(x1+.12,0,z1+.12),Vector3(x1+.12,0,-28.1))
	m.rail(Vector3(x2-.12,0,z1+.12),Vector3(x2-.12,0,-27.6))
	# Gravel border, skylight strips over the hypermarket and roof plant rooms.
	quad(x1+.3,x2-.3,z1+.3,z1+1.4,0,mat(5,"d9d2c4","cfc6b4","a59b88",.6,.9),.016,false)
	for i in 4:
		var x=x1+5.0+i*7.2
		m.part(Vector3(x,.35,-34.3),Vector3(3.6,.7,7.4),"e4d9c6")
		m.part(Vector3(x,.72,-34.3),Vector3(3.2,.08,7.0),"9fd8ea","Glass")
	for p in [Vector3(-15.4,0,-30.0),Vector3(10.8,0,-30.2)]:
		m.part(p+Vector3.UP*.8,Vector3(2.6,1.6,1.8),"cfd3d8")
		m.part(p+Vector3(0,1.64,0),Vector3(2.7,.08,1.9),"9aa1aa")
		m.w.solid(g,p+Vector3.UP*.8,Vector3(2.6,1.6,1.8))
	for i in 8:
		var x=x1+1.6+i*4.1
		m.kit("Planter" if i%2==0 else "FlowerBed",Vector3(x,0,z1+2.2),0.0,1.0,false)

# ---------------------------------------------------------------- Tâmpa terrace
# Like the real AFI Brașov green terrace: at the back of the building, opposite the
# entrance, across the full width of the west end and facing the mountains.
func fx(key,alt,p,ang=0.0,sz=1.0,solid=true):
	if m.w.models.has(key):
		m.kit(key,p,ang,sz,solid)
		return true
	if alt!="":m.kit(alt,p,ang,sz,solid)
	return false
func terrace():
	g=m.group("Terasa_Tampa",0,0,0)
	m.reach=110.0
	m.kit_shadow=true
	var x1=-45.6
	var x2=-31.2
	var z1=-22.0
	var z2=29.0
	var deck=mat(6,"cf9a62","b98552","6f4630",1.0,.7)
	m.slab([Vector2(x1,z1),Vector2(x2,z1),Vector2(x2,z2),Vector2(x1,z2)],0,false,mat(5,"ece4d4","ddd2be","b3a790",1.1,.75))
	# Edge band in the mall colours and supports down to the arcade below.
	m.part(Vector3(x1-.08,-.22,(z1+z2)*.5),Vector3(.2,.5,z2-z1+.3),"f2ece1")
	m.part(Vector3(x1-.17,-.36,(z1+z2)*.5),Vector3(.06,.1,z2-z1+.3),"147587")
	m.part(Vector3(x1-.16,-.08,(z1+z2)*.5),Vector3(.06,.06,z2-z1+.3),"ffb72e")
	for z in [z1,z2]:
		m.part(Vector3((x1+x2)*.5,-.22,z+(.08 if z==z2 else -.08)),Vector3(x2-x1,.5,.2),"f2ece1")
	for x in [x1+.5,-38.4]:
		for i in 8:
			var z=z1+.5+i*(z2-z1-1.0)/7
			# The Carusel hall under the terrace carries the deck on its walls.
			if x>-40 and z<21.8:continue
			if m.ready("T_MallColumn"):m.clad("T_MallColumn",Vector3(x,-H,z),Vector3(.8,H-.2,.8))
			else:
				m.part(Vector3(x,-H*.5-.2,z),Vector3(.55,H-.4,.55),"e4d9c6","Columns")
				m.part(Vector3(x,-H+.25,z),Vector3(.75,.5,.75),"b9b3a8","Columns")
			m.w.solid(g,Vector3(x,-H*.5-.2,z),Vector3(.55,H-.4,.55))
	# Railing on the three open sides.
	var glass=m.w.models.has("T_GlassRailing")
	for side in [[Vector3(x1+.15,0,z1+.15),Vector3(x1+.15,0,z2-.15),PI*.5],[Vector3(x1+.15,0,z1+.15),Vector3(x2,0,z1+.15),0.0],[Vector3(x1+.15,0,z2-.15),Vector3(x2,0,z2-.15),PI]]:
		var a=side[0]
		var b=side[1]
		if glass:
			var n=int(ceil(a.distance_to(b)/2.5))
			for i in n:m.kit("T_GlassRailing",a.lerp(b,(i+.5)/n),side[2],1.0,true)
			m.w.solid(g,(a+b)*.5+Vector3.UP*.6,Vector3(absf(b.x-a.x)+.12,1.2,absf(b.z-a.z)+.12))
		else:m.rail(a,b)
	# Boardwalk from the door to the viewpoint, wood decks for the lounge and cafe.
	quad(x1+.4,x2-.05,-2.4,2.4,0,deck,.012,false)
	quad(x1+.4,x2-.05,4.4,z2-.4,0,mat(1,"efd9bb","e3c8a2","c19f78",.9,.7),.012,false)
	quad(x1+.4,x2-.05,z1+.4,-4.4,0,mat(4,"86c95e","62ad4c","000000",1.0,.9),.014,false)
	for z in [-3.4,3.4]:quad(x1+.4,x2-.05,z-.95,z+.95,0,mat(5,"d9d2c4","cfc6b4","a59b88",.6,.9),.013,false)
	# Lanterns along the boardwalk and bollards on the railing line.
	for i in 4:
		var x=x2-2.6-i*3.4
		for s in [-1,1]:fx("T_FloorLantern","",Vector3(x,0,s*2.85),0.0,1.0,false)
	for z in range(int(z1)+2,int(z2)-1,4):
		if absf(z)<3:continue
		fx("T_Bollard","",Vector3(x1+.7,0,z),0.0,1.0,false)
	# North: garden lounge under pergolas, olive trees and loungers facing the mountains.
	for z in [-8.6,-16.2]:
		var p=Vector3(-37.4,0,z)
		if fx("T_Pergola","",p,0.0,1.0,false):
			for t in [-1,1]:
				for u in [-1,1]:m.w.solid(g,p+Vector3(t*1.8,1.6,u*1.8),Vector3(.25,3.2,.25))
		fx("T_OutdoorSofa","Sofa",p+Vector3(.95,0,0),-PI*.5,.95)
		m.kit("CoffeeTable",p+Vector3(-.4,0,0),PI*.5,1.0)
		for s in [-1,1]:m.w.movable("Pillow",g.to_global(p+Vector3(-.5,.42,s*.3)),.8,1.4,0,"Puf")
	for z in [-10.4,-14.6,-20.6]:
		fx("T_OliveTree","PlantTall",Vector3(-33.0,0,z),0.0,1.0)
	for i in 5:
		var z=-6.2-i*3.0
		fx("T_DeckChair","Lounger",Vector3(-43.6,0,z),-PI*.5,1.0)
	for x in [-35.0,-41.2]:fx("T_PlanterBench","FlowerBed",Vector3(x,0,z1+1.3),0.0,1.0)
	for i in 2:m.w.movable("ToyBall",g.to_global(Vector3(-40.4+i*1.1,.05,-11.6)),.5,1.6,0,"Minge")
	# South: bar kiosk against the facade and cafe tables under string lights.
	fx("T_OutdoorBar","CoffeeBar",Vector3(-33.0,0,17.0),-PI*.5,1.0)
	for i in 3:
		for j in 4:
			var p=Vector3(-36.2-i*3.2,0,6.8+j*5.2)
			if (i+j)%2==0:
				m.kit("Parasol" if j%2==0 else "ParasolRed",p+Vector3(0,0,-.76),0.0,1.0,false)
				m.w.solid(g,p+Vector3(0,1.2,-.76),Vector3(.12,2.4,.12))
			m.w.movable("OutTable",g.to_global(p),6,1,g.global_rotation.y,"Masă")
			for s in [-1,1]:
				m.w.movable("OutChair",g.to_global(p+Vector3(s*.78,0,0)),3.4,1,g.global_rotation.y-s*PI*.5,"Scaun")
	for z in [5.0,26.6]:
		for x in [-34.6,-44.0]:
			m.part(Vector3(x,1.6,z),Vector3(.12,3.2,.12),"2b2b31","Columns")
			m.w.solid(g,Vector3(x,1.6,z),Vector3(.12,3.2,.12))
	for x in [-34.6,-44.0]:
		for k in 5:
			fx("T_StringLights","",Vector3(x,2.42,5.0+(k+.5)*21.6/5),PI*.5,1.0,false)
	for k in 2:fx("T_StringLights","",Vector3(-34.6-(k+.5)*9.4/2,2.42,5.0),0.0,1.1,false)
	fx("T_Balloons","",Vector3(-33.4,0,4.6),0.0,1.0,false)
	fx("T_IceCreamCart","",Vector3(-33.3,0,25.4),-PI*.5,1.0)
	# Planter benches either side of the door.
	for z in [-6.8,6.8]:fx("T_PlanterBench","Bench",Vector3(-32.3,0,z),-PI*.5,1.0)
	# Viewpoint sign at the end of the boardwalk, toward Tâmpa.
	for s in [-1,1]:m.part(Vector3(x1+1.2,1.4,s*2.2),Vector3(.14,2.8,.14),"2b2b31")
	m.part(Vector3(x1+1.2,2.62,0),Vector3(.16,.62,4.6),"3d9a5c")
	m.lettering(Vector3(x1+1.1,2.62,0),"TERASA  TÂMPA",.42,"fff6ce",-PI*.5,80)
	m.lettering(Vector3(x1+1.3,2.62,0),"TERASA  TÂMPA",.42,"fff6ce",PI*.5,80)
	for p in [Vector3(-37,3.3,-12),Vector3(-39,3.2,16),Vector3(-36,3.2,0)]:m.lamp(p,2.3,10.0,"ffd9a8")
	paths["terrace"]=[Vector3(-33,0,0),Vector3(-41,0,0),Vector3(-42,0,-9.5),Vector3(-38.5,0,-13),Vector3(-41,0,11),Vector3(-38,0,21),Vector3(-33,0,1)]

# ---------------------------------------------------------------- end facades
# The end rooms expose tall side walls on the street. Clad them like the rest of the building
# with glazing bands, fins, a floor band and store signage for each level.
func endcap(x,za,zb,out,signs,upper_only=false):
	if upper_only:
		# The ground storey of this end is inside the Carusel hall: clad only the upper floor.
		var zc=(za+zb)*.5
		var len=zb-za
		var ox=x+out*.16
		m.part(Vector3(ox,3.15,zc),Vector3(.12,7.1,len),"f2ece1")
		m.part(Vector3(ox+out*.05,2.75,zc),Vector3(.06,2.5,len-.6),"8fc9df")
		m.part(Vector3(ox+out*.06,6.5,zc),Vector3(.3,.5,len+.3),"f2ece1")
		var s=signs[1]
		m.part(Vector3(ox+out*.32,5.25,zc),Vector3(.2,1.0,minf(len-1.2,s[0].length()*.62+1.2)),s[1])
		m.lettering(Vector3(ox+out*.44,5.25,zc),s[0],.52,"fff6ce",out*PI*.5,120)
		return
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
	endcap(96,-29.4,-12.0,1,[["ADIDAȘI","1d1d22"],["LUNA PARK","3878bc"]])
	endcap(96,9.5,20.5,1,[["ZARVA","2b2b31"],["ZARVA","2b2b31"]])
	endcap(-31,-22.5,-10.0,-1,[["SE FARDĂ","1d1d22"],["STELUȚA","1e5a46"]],true)
	endcap(-31,10.0,29.8,-1,[["MANGĂ","1d1d22"],["PIZZA BUNIȚĂ","e84a3a"]],true)
	# Electronics megastore sign over the north promenade.
	m.part(Vector3(-2,-2.6,-41.5),Vector3(14,1.6,.24),"e2001a")
	m.part(Vector3(-2,-3.45,-41.55),Vector3(14,.12,.26),"ffd23f")
	m.lettering(Vector3(-2,-2.6,-41.66),"ALTCEVA   ELECTRO",.75,"fff6ce",PI,140)
	m.part(Vector3(7,2.8,33.62),Vector3(15,2.0,.3),"147587")
	m.part(Vector3(7,1.72,33.66),Vector3(15,.14,.32),"ffb72e")
	m.lettering(Vector3(7,2.8,33.8),"MALL   MAYHEM",1.2,"fff6ce",0.0,160)

# ---------------------------------------------------------------- ground, paving, roads
func rolling_lawn(a,material):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols=ceili((a[1]-a[0])/14.)
	var rows=ceili((a[3]-a[2])/14.)
	for j in rows+1:
		var z=lerpf(a[2],a[3],float(j)/rows)
		for i in cols+1:
			var x=lerpf(a[0],a[1],float(i)/cols)
			var amt=smoothstep(0.,100.,maxf(absf(z)-120.,absf(x-62.)-177.))
			var ht=amt*(10.1+4.*sin(.024*x)+6.*cos(.056*z+.014*x))
			surface.set_uv(Vector2(x,z))
			surface.add_vertex(Vector3(x,ht-.041,z))
			if i*j>0:
				var k=i+j*(cols+1)
				for idx in [k-cols-2,k-cols-1,k,k-cols-2,k,k-1]:surface.add_index(idx)
	surface.generate_normals()
	var node=m.w.mesh(g,surface.commit(),Vector3.ZERO)
	node.material_override=material
	node.cast_shadow=0
func ground():
	g=m.group("Teren",0,-H,0)
	m.reach=0.0
	m.kit_shadow=false
	var lawn=mat(4,"8acb60","6fb352","000000",2.4,.92)
	for a in [[-700,800,-700,-26],[-700,800,-20,700],[-700,116,-26,-20],[148,800,-26,-20]]:
		rolling_lawn(a,lawn)
		var x1=maxf(-100,a[0])
		var x2=minf(224,a[1])
		var z1=maxf(-105,a[2])
		var z2=minf(105,a[3])
		m.w.solid(g,Vector3((x1+x2)*.5,-.51,(z1+z2)*.5),Vector3(x2-x1,1.02,z2-z1))
	m.w.solid(g,Vector3(132,-.22,-23),Vector3(16,.44,6))
	# Invisible boundary walls hidden by hedges, see greenery().
	for b in [[Vector3(-92,2,0),Vector3(1,8,210)],[Vector3(218,2,0),Vector3(1,8,210)],[Vector3(62,2,-100),Vector3(330,8,1)],[Vector3(62,2,100),Vector3(330,8,1)]]:
		m.w.solid(g,b[0],b[1])
	var stone=mat(5,"e6dfd1","d6ccb9","aca28f",1.2,.75)
	var pale=mat(5,"efe9dc","e2d9c7","b9ae9b",1.0,.75)
	# Promenade around the mall.
	quad(-60,124,-48,-41.6,0,stone)
	quad(-60,124,37.5,46,0,stone)
	quad(-62,-31.2,-41.6,37.5,0,pale)
	paved.append(Rect2(-47,-23,16,53))
	for a in [[96.2,124,-41.6,-26],[96.2,124,-20,37.5],[96.2,116,-26,-20],[141,166,-41.6,-26],[141,166,-20,37.5],[148,166,-26,-20]]:
		quad(a[0],a[1],a[2],a[3],0,pale)
	paved.append(Rect2(95,-43,71,82))
	# Lawns between the setback facades and the promenade, with planting strips.
	for p in [[-31,-18,-41.6,-28],[14,96,-41.6,-34]]:
		quad(p[0],p[1],p[2],p[3],0,mat(4,"8acb60","6fb352","000000",1.2,.92),.003,false)

func plaza():
	preload("res://scripts/boulevard.gd").new().build(self)

func park():
	g=m.group("Parc",0,-H,0)
	m.reach=170.0
	m.kit_shadow=true
	var path=mat(5,"e8dccb","d9cbb4","b1a28a",1.0,.75)
	quad(166,212,-44,-40,0,path)
	quad(166,212,40,44,0,path)
	quad(166,170,-40,40,0,path)
	quad(208,212,-40,40,0,path)
	quad(170,181,-2,2,0,path)
	quad(197,208,-2,2,0,path)
	quad(187,191,-40,-8,0,path)
	quad(187,191,8,40,0,path)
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
	quad(126,139,-100,100,0,asphalt,.009)
	quad(-92,126,48,60,0,asphalt,.009)
	quad(-92,126,-62,-50,0,asphalt,.009)
	var walk=mat(5,"d9d5cc","cbc5b8","a39d90",.9,.8)
	quad(124,126,-100,100,0,walk,.01)
	quad(139,140,-100,100,0,walk,.011)
	quad(140,142,-100,-26,0,walk,.011)
	quad(140,142,-20,100,0,walk,.011)
	quad(-92,124,46,48,0,walk,.01)
	quad(-92,124,-50,-48,0,walk,.01)
	for z in range(-96,97,6):
		m.part(Vector3(132.5,.032,z),Vector3(.18,.01,3.0),"fff2c0")
	for x in range(-88,124,6):
		m.part(Vector3(x,.016,54),Vector3(3.0,.01,.18),"fff2c0")
		m.part(Vector3(x,.016,-56),Vector3(3.0,.01,.18),"fff2c0")
	for i in 8:
		m.part(Vector3(127+i*1.6,.017,0),Vector3(.8,.01,6),"f7f7f2")
		m.part(Vector3(118,.017,49+i*1.45),Vector3(6,.01,.7),"f7f7f2")
	var cars=["CarRed","CarBlue","CarYellow","CarWhite","CarGreen"]
	if m.w.models.has("T_CarHatch") and m.w.models.has("T_CarSuv"):cars=["T_CarHatch","T_CarSuv","T_CarHatch","T_CarHatch","T_CarSuv"]
	for i in 12:
		var z=-90+i*15+rng.randf()*3
		if absf(z)<32:continue
		m.kit(cars[i%5],Vector3(127.6 if i%2 else 137.2,0,z),0.0 if i%2 else PI,1.0)
	for i in 10:
		var x=-80+i*21+rng.randf()*4
		if absf(x-118)<10:continue
		m.kit(cars[(i+2)%5],Vector3(x,0,49.5),PI*.5,1.0)
		m.kit(cars[(i+3)%5],Vector3(x+8,0,-51.5),-PI*.5,1.0)
	m.kit("BusStop",Vector3(70,0,46.4),PI,1.0)
	m.kit("BusStop",Vector3(140.8,0,-32),-PI*.5,1.0)
	for x in range(-80,126,14):
		m.kit("StreetLamp",Vector3(x,0,46.6),-PI*.5,1.0)
		m.kit("StreetLamp",Vector3(x,0,-48.6),PI*.5,1.0)
		if x%28==0:
			m.kit("Bin",Vector3(x+2,0,45.4),0.0,1.0)
			m.kit("ParkBench",Vector3(x+5,0,44.6),PI,1.0)
			m.kit("ParkBench",Vector3(x+5,0,-46.6),0.0,1.0)
	for z in range(-90,91,15):m.kit("StreetLamp",Vector3(124.6,0,z),0.0,1.0)
	paths["south"]=[Vector3(-50,-H,42),Vector3(0,-H,42),Vector3(60,-H,42),Vector3(120,-H,42),Vector3(121,-H,30)]
	paths["north"]=[Vector3(-50,-H,-45),Vector3(0,-H,-45),Vector3(60,-H,-45),Vector3(120,-H,-45),Vector3(121,-H,-30)]
	paths["west"]=[Vector3(-40,-H,-30),Vector3(-50,-H,0),Vector3(-40,-H,30),Vector3(-50,-H,12)]

# Promenade life: bike racks, flower and ice cream carts, planter benches, olive trees
# and bollard lights along the walks, plus an arcade under the Tâmpa terrace.
func street_life():
	g=m.group("Promenada",0,-H,0)
	m.reach=150.0
	m.kit_shadow=true
	for x in range(-52,122,12):
		var k=int((x+52)/12)
		var r=posmod(x-5,28)
		if r<3 or r>25:continue
		for side in [[-45.2,0.0],[41.8,PI]]:
			var z=side[0]
			if k%4==0:fx("T_BikeRack","",Vector3(x,0,z),side[1],1.0)
			elif k%4==1:fx("T_PlanterBench","FlowerBed",Vector3(x,0,z),side[1],1.0)
			elif k%4==2:fx("T_OliveTree","Planter",Vector3(x,0,z),0.0,1.0)
			else:fx("T_Bollard","",Vector3(x,0,z),0.0,1.0,false)
		fx("T_Bollard","",Vector3(x+6,0,-42.3),0.0,1.0,false)
		fx("T_Bollard","",Vector3(x+6,0,38.6),0.0,1.0,false)
	fx("T_FlowerCart","",Vector3(30,0,-44.6),0.0,1.0)
	fx("T_IceCreamCart","",Vector3(58,0,41.0),PI,1.0)
	fx("T_FlowerCart","",Vector3(96,0,41.4),PI,1.0)
	fx("T_IceCreamCart","",Vector3(-12,0,-44.8),0.0,1.0)
	fx("T_Balloons","",Vector3(-10.5,0,-45.2),0.0,1.0,false)
	# What is left of the arcade under the terrace, south of the Carusel hall.
	fx("T_PlanterBench","ParkBench",Vector3(-42.0,0,25.0),PI*.5,1.0)
	fx("T_BikeRack","",Vector3(-36.0,0,25.5),PI,1.0)
	fx("T_FlowerCart","",Vector3(-49.5,0,4.0),-PI*.5,1.0)
	m.lamp(Vector3(-38.0,5.3,25.0),1.6,8.0,"ffe2bd")
	for z in range(-20,29,6):fx("T_Bollard","",Vector3(-47.4,0,z),0.0,1.0,false)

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
	far("MountainA",Vector3(-10,-2,-540),Vector3(368,164,217))
	far("MountainB",Vector3(-330,-4,-560),Vector3(352,194,259),.6)
	far("MountainC",Vector3(300,-4,-620),Vector3(420,191,300),-.4)
	far("MountainB",Vector3(700,-4,-120),Vector3(320,240,420),1.7)
	far("MountainA",Vector3(620,-4,420),Vector3(380,220,300),2.3)
	far("MountainC",Vector3(100,-4,640),Vector3(460,250,300),3.0)
	far("MountainB",Vector3(-560,-4,260),Vector3(340,230,360),4.1)
	far("MountainA",Vector3(-600,-4,-200),Vector3(300,240,300),5.0)
	for p in [Vector3(-300,-1,-380),Vector3(320,-1,-400),Vector3(420,-1,200),Vector3(-330,-1,120),Vector3(150,-1,380)]:
		far("Hill",p,Vector3(140,60,120),p.x)
	# A broken forest ridge behind the old town, leaving the nearby paths clear.
	for i in 236:
		var x=rng.randf_range(-235,235)
		var z=rng.randf_range(-342,-231)
		var ridge=21.+7.*sin(x*.062)+6.*sin(x*.031+1.6)+(-231.-z)*.12
		var sz=rng.randf_range(.8,1.44)
		far("TreePine",Vector3(x,ridge-17.,z),Vector3(3.2,4.7,3.2)*sz,rng.randf()*TAU)
	for i in 12:
		var a=i*TAU/12+rng.randf()
		var r=rng.randf_range(260,520)
		far("Cloud",Vector3(40+cos(a)*r,rng.randf_range(80,130),sin(a)*r),Vector3.ONE*rng.randf_range(7,13),rng.randf()*TAU)
	m.lettering(Vector3(-25,67,-307),"BRAȘOV",10.0,"ffffff",0.0,0)
