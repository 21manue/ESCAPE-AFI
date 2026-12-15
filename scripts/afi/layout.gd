extends RefCounted
# AFI Brasov, real scale. Topology from the whitebox sketch (AFI_Brasov_whitebox_v03),
# sizes from the shop modules: one module is 12 m wide and 9 m deep; a 0.8 m pier separates
# neighbouring shops, so a slot is 12.8 m (24.8 m for a double, 36.8 m for a triple).
#
# Plan metres: px runs west -> east, py south -> north. Godot: X = px-CX, Z = CY-py.
# Ground floor at y=-6.4, upper floor at y=0 (the game's convention), roof underside at ROOF.
#
# Every shop is a SLOT. When a slot names an asset folder in res://shops that exists, the real
# shop is placed there; otherwise a placeholder room with the parody name stands in. A new shop
# replaces its placeholder by adding its folder and the asset name in SHOPS below.
const CX=67.0
const CY=38.0
const H=6.4
const G0=-6.4
const G1=0.0
const SLAB=-.43          # underside of the upper slab (shops are 6.0-6.1 tall)
const ROOF=11.0          # underside of the roof over the upper floor: a tall second storey
const ROOF_T=.5
const MODULE=12.0
const PIER=.8
const DEPTH=9.0
# One extra 12.8 m bay east of the entrance escalator (E1) gives room at its top: everything
# from px 24 eastward sits 12.8 m further east than in the first layout.
const LEN=146.8          # building px 0..146.8, py 0..76 (Zaza reaches 85 at the back)
const WIDTH=76.0
const SOUTH_FRONT=9.0
const NORTH_FRONT=67.0
const BAND=[29.0,47.0]   # central band with the shop blocks and escalators
# Walkways 20 m wide between the shop fronts and the blocks.
const CORRIDORS=[[9.0,29.0],[47.0,67.0]]
# Openings in the upper floor (view down to the ground floor), plan rects [x0,y0,x1,y1].
const VOIDS=[[6.0,15.0,58.8,23.0],[66.8,15.0,108.8,23.0],[8.0,53.0,58.8,61.0],[66.8,53.0,102.8,61.0]]
# Escalators: pairs of flights (one up, one down). bottom = plan point where the flight leaves
# the ground floor, dir = plan direction of travel upward. 30 degrees: run 11.08 m for 6.4 m.
const RUN=11.08
const ESCALATORS=[
	{"id":"E1","bottom":Vector2(10.5,38.0),"dir":Vector2(1,0)},
	{"id":"E2","bottom":Vector2(69.8,30.5),"dir":Vector2(0,1)}]
# Glass dome over the central crossing: plan centre and radius.
const DOME=Vector3(62.8,38.0,17.0)
const DOME_RISE=7.5
# Entrances: [floor, wall, from, to] (wall W/E/N/S at the building edge, from..to along it).
const DOORS=[[0,"W",31.0,45.0],[0,"E",54.0,66.0],[0,"N",139.4,145.8],[1,"E",28.0,48.0]]
# Outdoor upper terrace (TERASA) east of the food court and the TUCANO terrace north.
const TERRACE=[146.8,12.0,160.8,64.0]
const TUCANO_TERRACE=[113.6,76.0,138.4,86.0]

# SHOPS. floor 0/1; face = direction the shopfront looks (N, S, W); x0 = plan start of the slot
# along the frontage (px for N/S fronts, py for W fronts); front = plan coordinate of the front
# line; mods = modules wide. asset = folder in res://shops ("" = placeholder for now).
# title = in-game parody name, brand = the real tenant from the sketch.
# kind feeds the crowd (food shops get staff and diners).
const SHOPS=[
	# Ground floor, south row (fronts look north)
	{"title":"STARBOX","brand":"Starbucks","floor":0,"face":"N","x0":0.0,"front":9.0,"mods":1,"asset":"","kind":"cafe","color":"1e6b52"},
	{"title":"ZAZA HOME","brand":"Zara Home","floor":0,"face":"N","x0":12.8,"front":9.0,"mods":1,"asset":"","kind":"home","color":"d9cbb0"},
	{"title":"PANDORKA","brand":"Pandora","floor":0,"face":"N","x0":25.6,"front":9.0,"mods":1,"asset":"","kind":"jewelry","color":"1c1c1c"},
	{"title":"MANGLO","brand":"Mango","floor":0,"face":"N","x0":38.4,"front":9.0,"mods":1,"asset":"Manglo","kind":"femme"},
	{"title":"OFFISH SHOES","brand":"Office Shoes","floor":0,"face":"N","x0":51.2,"front":9.0,"mods":1,"asset":"","kind":"sneakers","color":"2b2b2b"},
	{"title":"DEE-EM","brand":"dm","floor":0,"face":"N","x0":64.0,"front":9.0,"mods":2,"asset":"","kind":"beauty","color":"e8423f"},
	{"title":"ADIDADS","brand":"Adidas","floor":0,"face":"N","x0":88.8,"front":9.0,"mods":2,"asset":"","kind":"sport","color":"1d1d22"},
	# Ground floor, north row (fronts look south). ZAZA is two storeys, 24 x 18 m.
	{"title":"ZAZA","brand":"Zara","floor":0,"face":"S","x0":0.0,"front":67.0,"mods":2,"depth":18.0,"storeys":2,"asset":"Zaza","kind":"femme"},
	{"title":"RE-SERVED","brand":"Reserved","floor":0,"face":"S","x0":24.8,"front":67.0,"mods":1,"asset":"","kind":"femme","color":"2b2b2b"},
	{"title":"STRADIVARIOUS","brand":"Stradivarius","floor":0,"face":"S","x0":37.6,"front":67.0,"mods":1,"asset":"","kind":"femme","color":"6b3a2e"},
	{"title":"PUSH & BEAR","brand":"Pull & Bear","floor":0,"face":"S","x0":50.4,"front":67.0,"mods":1,"asset":"","kind":"street","color":"3a4a5a"},
	{"title":"BURSHKA","brand":"Bershka","floor":0,"face":"S","x0":63.2,"front":67.0,"mods":1,"asset":"","kind":"street","color":"141414"},
	{"title":"NUBI","brand":"gelato (in place of Jewels)","floor":0,"face":"S","x0":76.0,"front":67.0,"mods":1,"asset":"Nubi","kind":"dessert"},
	{"title":"PHARMA-SEE","brand":"Farmacie","floor":0,"face":"S","x0":88.8,"front":67.0,"mods":2,"asset":"","kind":"beauty","color":"2f9e5b"},
	{"title":"TOUCAN'T","brand":"Tucano Coffee","floor":0,"face":"S","x0":113.6,"front":67.0,"mods":2,"asset":"","kind":"cafe","color":"f2c230"},
	# Ground floor blocks in the central band
	# Under the upper block west of SEFORIA: two more back-to-back shops (placeholders).
	{"title":"SINSAY-NAY","brand":"Sinsay","floor":0,"face":"S","x0":37.6,"front":29.0,"mods":1,"asset":"","kind":"femme","color":"1b1b1b"},
	{"title":"SAMSONG","brand":"Samsung","floor":0,"face":"N","x0":37.6,"front":47.0,"mods":1,"asset":"","kind":"tech","color":"1428a0"},
	{"title":"SEFORIA","brand":"Sephora","floor":0,"face":"S","x0":50.4,"front":29.0,"mods":1,"asset":"Seforia","kind":"beauty"},
	{"title":"U.S. POLLO","brand":"U.S. Polo Assn.","floor":0,"face":"N","x0":50.4,"front":47.0,"mods":1,"asset":"","kind":"premium","color":"1f3a68"},
	{"title":"NIKEY","brand":"Nike","floor":0,"face":"S","x0":76.0,"front":29.0,"mods":1,"asset":"","kind":"sneakers","color":"111111"},
	{"title":"TOMMY HILLTIGER","brand":"Tommy Hilfiger","floor":0,"face":"N","x0":76.0,"front":47.0,"mods":1,"asset":"","kind":"premium","color":"1b2f5e"},
	# The hypermarket closes the east end of the ground floor (front looks west).
	# On the east end cap of the NIKEY / TOMMY block, looking east toward CARUSEL.
	{"title":"BLOOMIN' LATE","brand":"Florarie","floor":0,"face":"E","x0":29.0,"front":95.8,"span":9.0,"width":9.0,"depth":7.0,"mods":1,"asset":"","kind":"home","color":"3f8f4a"},
	{"title":"XPRSS","brand":"Carrefour Express","floor":0,"face":"E","x0":38.0,"front":95.8,"span":9.0,"width":9.0,"depth":7.0,"mods":1,"asset":"","kind":"grocery","color":"0e5aa7"},
	# Slim flower stand in the walkway in front of them.
	{"title":"PETAL PUSHER","brand":"Florarie (insula)","floor":0,"face":"W","island":true,"at":Vector2(106.0,38.0),"size":Vector2(6.0,3.0),"mods":1,"asset":"","kind":"home","color":"e05a8a"},
	# Coffee island north of the E2 escalator, in the walk between the two ground blocks.
	{"title":"GOAT COFFEE","brand":"Goat (cafenea)","floor":0,"face":"N","island":true,"at":Vector2(69.8,46.6),"size":Vector2(7.0,4.0),"mods":1,"asset":"","kind":"cafe","color":"3b2a20"},
	{"title":"CARUSEL","brand":"Carrefour","floor":0,"face":"W","x0":0.0,"front":116.8,"span":47.0,"depth":30.0,"asset":"","kind":"hyper","color":"1f4fa3"},
	# Upper floor, south row
	{"title":"HALF NICE","brand":"Half Price","floor":1,"face":"N","x0":0.0,"front":9.0,"mods":3,"asset":"","kind":"femme","color":"d6262e"},
	{"title":"LC WHY-KIKI","brand":"LC Waikiki","floor":1,"face":"N","x0":36.8,"front":9.0,"mods":1,"asset":"","kind":"femme","color":"1f5aa6"},
	{"title":"DEICHMAN'T","brand":"Deichmann","floor":1,"face":"N","x0":49.6,"front":9.0,"mods":1,"asset":"","kind":"sneakers","color":"b0172b"},
	{"title":"SPORT VIZION","brand":"Sport Vision","floor":1,"face":"N","x0":62.4,"front":9.0,"mods":2,"asset":"","kind":"sport","color":"0d3b7a"},
	# The south row runs on to the east wall over the hypermarket (placeholders until real shops exist).
	{"title":"NEW YAWNER","brand":"New Yorker","floor":1,"face":"N","x0":87.2,"front":9.0,"mods":2,"asset":"","kind":"street","color":"1a1a1a"},
	{"title":"H&EM","brand":"H&M","floor":1,"face":"N","x0":112.8,"front":9.0,"mods":1,"asset":"","kind":"femme","color":"e50010"},
	# One big entertainment hall at the east end (in place of PEPCOOL and CCZZZ).
	{"title":"TRICKSHOT","brand":"Trickshot","floor":1,"face":"N","x0":125.6,"front":9.0,"mods":2,"width":20.4,"asset":"","kind":"fun","color":"6a1fb5"},
	# Upper floor, north row (ZAZA's upper storey occupies 0..24.8)
	{"title":"MEDIA GALACTIC","brand":"Media Galaxy","floor":1,"face":"S","x0":24.8,"front":67.0,"mods":1,"asset":"","kind":"tech","color":"e30613"},
	{"title":"INTRASPORT","brand":"Intersport","floor":1,"face":"S","x0":37.6,"front":67.0,"mods":1,"asset":"","kind":"sport","color":"1d4f9c"},
	{"title":"CARTOPIA","brand":"Carturesti","floor":1,"face":"S","x0":50.4,"front":67.0,"mods":1,"asset":"Cartopia","kind":"books"},
	{"title":"BURGER DUKE","brand":"Burger King","floor":1,"face":"S","x0":63.2,"front":67.0,"mods":1,"asset":"BurgerDuke","kind":"burger"},
	{"title":"BELL LINK","brand":"Taco Bell","floor":1,"face":"S","x0":76.0,"front":67.0,"mods":1,"asset":"BellLink","kind":"taco"},
	{"title":"POPOI","brand":"Popeyes","floor":1,"face":"S","x0":88.8,"front":67.0,"mods":1,"asset":"Popoi","kind":"fries"},
	# Right of POPOI: SERGIANA (same 12 m module, placeholder for now), then Tucano's upper floor
	# fills the rest of the row up to the east wall.
	{"title":"SIR GIANA","brand":"Sergiana","floor":1,"face":"S","x0":101.6,"front":67.0,"mods":1,"width":15.2,"asset":"","kind":"grill","color":"7a2e1f"},
	{"title":"TOUCAN'T LOUNGE","brand":"Tucano Coffee (etaj)","floor":1,"face":"S","x0":117.6,"front":67.0,"mods":3,"width":28.4,"asset":"","kind":"cafe","color":"f2c230"},
	# Upper floor block over the central band
	{"title":"RANDOM N","brand":"Random M","floor":1,"face":"S","x0":39.2,"front":29.0,"mods":1,"asset":"","kind":"femme","color":"8a3b8f"},
	{"title":"HAIR FORCE","brand":"Frizerie","floor":1,"face":"S","x0":52.0,"front":29.0,"mods":1,"asset":"","kind":"beauty","color":"2a2a2a"},
	{"title":"SWAROVSKIP","brand":"Swarovski","floor":1,"face":"N","x0":39.2,"front":47.0,"mods":1,"asset":"","kind":"jewelry","color":"0e1a2b"},
	{"title":"FUZZ","brand":"Buzz","floor":1,"face":"N","x0":52.0,"front":47.0,"mods":1,"asset":"","kind":"sneakers","color":"e94e1b"},
	# Food islands on the upper floor, free-standing, visible from every side (12 x 9 modules).
	# Placed after the user's sketch: KRUNBURGER's logo faces POPOI; MCDONUT'S and KENTUCKY FRIZZ
	# turned with their 12 m fronts east-west, looking south.
	{"title":"KRUNBURGER","brand":"Kronburger","floor":1,"face":"N","island":true,"at":Vector2(122.0,30.0),"mods":1,"asset":"Krunburger","kind":"burger"},
	{"title":"MCDONUT'S","brand":"McDonald's","floor":1,"face":"S","island":true,"at":Vector2(102.0,46.6),"mods":1,"asset":"McDonuts","kind":"burger","color":"d62300"},
	{"title":"KENTUCKY FRIZZ","brand":"KFC","floor":1,"face":"N","island":true,"at":Vector2(82.0,34.4),"mods":1,"asset":"KentuckyFrizz","kind":"grill","color":"c8102e"},
	# Gelato kiosk in the open food court north of KRUNBURGER (placeholder for now).
	{"title":"BRAIN FREEZE","brand":"Gelaterie","floor":1,"face":"S","island":true,"at":Vector2(122.0,51.0),"mods":1,"asset":"","kind":"dessert","color":"f28cb8"},
]

# Free floor areas reserved for future island kiosks and displays: [floor, x0, y0, x1, y1].
const ISLANDS=[[0,20.0,12.0,30.0,17.0],[0,92.8,51.0,104.8,57.0],[0,116.8,52.0,130.8,62.0],[1,136.0,40.0,144.0,50.0]]

static func g(px:float,py:float,y:float=0.0)->Vector3:
	return Vector3(px-CX,y,CY-py)
static func level_y(f:int)->float:
	return G0 if f==0 else G1

# Slot footprint in plan: [x0,y0,x1,y1] of the module area (without the piers).
static func width(s:Dictionary)->float:
	return s.get("width",s.get("mods",1)*MODULE)
static func footprint(s:Dictionary)->Array:
	if s.get("island",false):
		var at:Vector2=s.at
		# 12 m along the front, 9 m deep (or "size"): a west-facing island runs its front along py.
		var sz:Vector2=s.get("size",Vector2(12.0,9.0))
		if s.face=="W":return [at.x-sz.y*.5,at.y-sz.x*.5,at.x+sz.y*.5,at.y+sz.x*.5]
		return [at.x-sz.x*.5,at.y-sz.y*.5,at.x+sz.x*.5,at.y+sz.y*.5]
	var d:float=s.get("depth",DEPTH)
	if s.face=="W":
		return [s.front,s.x0,s.front+d,s.x0+s.span]
	if s.face=="E":
		return [s.front-d,s.x0,s.front,s.x0+s.span]
	var w:float=width(s)
	var a:float=s.x0+PIER*.5
	if s.face=="N":return [a,s.front-d,a+w,s.front]
	return [a,s.front,a+w,s.front+d]

# Godot transform of the module origin: the glTF origin of a shop is its front-left floor corner
# seen from the corridor, depth toward local -Z.
static func origin(s:Dictionary)->Transform3D:
	var y:float=level_y(s.floor)
	var fp:=footprint(s)
	match s.face:
		"S":return Transform3D(Basis.IDENTITY,g(fp[0],fp[1],y))
		"N":return Transform3D(Basis(Vector3.UP,PI),g(fp[2],fp[3],y))
		"E":return Transform3D(Basis(Vector3.UP,PI*.5),g(fp[2],fp[1],y))
		_:return Transform3D(Basis(Vector3.UP,-PI*.5),g(fp[0],fp[3],y))

# Rectangle subtraction: rects minus holes, as non-overlapping rects (no doubled surfaces).
static func subtract(rects:Array,holes:Array)->Array:
	var out:=rects.duplicate()
	for h in holes:
		var next:=[]
		for r in out:
			if h[0]>=r[2] or h[2]<=r[0] or h[1]>=r[3] or h[3]<=r[1]:
				next.append(r)
				continue
			if h[1]>r[1]:next.append([r[0],r[1],r[2],h[1]])
			if h[3]<r[3]:next.append([r[0],h[3],r[2],r[3]])
			var y0:float=maxf(r[1],h[1])
			var y1:float=minf(r[3],h[3])
			if h[0]>r[0]:next.append([r[0],y0,h[0],y1])
			if h[2]<r[2]:next.append([h[2],y0,r[2],y1])
		out=next
	var clean:=[]
	for r in out:
		if r[2]-r[0]>.01 and r[3]-r[1]>.01:clean.append(r)
	return clean

static func escalator_hole(e:Dictionary)->Array:
	var b:Vector2=e.bottom
	var d:Vector2=e.dir
	var side:=Vector2(-d.y,d.x)
	var a:=b-d*1.0+side*2.8
	var c:=b+d*RUN-side*2.8
	return [minf(a.x,c.x),minf(a.y,c.y),maxf(a.x,c.x),maxf(a.y,c.y)]

# Plan coordinates of a world point.
static func plan(p:Vector3)->Vector2:
	return Vector2(p.x+CX,CY-p.z)
# True outside the building walls (pavement, plaza, grass, terraces excluded).
static func outside(p:Vector3)->bool:
	var q:=plan(p)
	return q.x< -.5 or q.x>LEN+.5 or q.y< -.5 or q.y>WIDTH+.5 and not (q.x<24.8 and q.y<85.0)
static func in_rect(p:Vector3,r:Array)->bool:
	var q:=plan(p)
	return q.x>r[0] and q.x<r[2] and q.y>r[1] and q.y<r[3]
static func inside_shop(p:Vector3,title:String)->bool:
	for s in SHOPS:
		if s.title==title:
			return in_rect(p,footprint(s)) and absf(p.y-level_y(s.floor)-2.0)<3.5
	return false
