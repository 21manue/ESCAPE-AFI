extends RefCounted
# Build-time store interiors. Each room is a sheared box in the local frame of its group:
# the shop front runs along x at z=0 and the interior extends to z=-d. Side walls drift by `drift`.
# Names are original parody brands. Layout code reuses the Retail.glb kit through mall.gd kit().

# Parodies of the real AFI Brașov tenants (afibrasov.ro), in their brand colours.
const THEMES={
"0:0":["SE FARDĂ","beauty","1d1d22","f3f4f2"],
"0:1":["ALTCEVA","electronics","e2001a","ffd23f"],
"0:4":["NORIȘOR","toys","ff5c9e","ffd23f"],
"0:5":["INTRĂ-N SPORT","sport","1c3f94","e30613"],
"0:6":["CĂRȚULEȘTI","books","2f6b4f","f6e7c8"],
"0:7":["ZARVA HOME","furniture","7f9a76","f6e7c8"],
"0:9":["NAIBA","sport","1d1d22","ff672a"],
"0:10":["ADIDAȘI","sneakers","1d1d22","f3f4f2"],
"1:0":["MANGĂ","femme","1d1d22","eadcc4"],
"1:1":["MANDARIN","phone","ff7a1a","fff1e0"],
"1:2":["SCLIPICI","jewelry","251c31","ffb51b"],
"1:3":["PUSH & BEAR","street","3b3e48","a7b85a"],
"1:4":["VORBAFON","phone","d8262f","ffeaea"],
"1:5":["BERZE","color","ff7fb0","2b2b31"],
"1:6":["VAFE FAIMOASE","dessert","ff8780","fff0cd"],
"1:7":["STRADA VIVA","femme","b46a7a","f6e7c8"],
"1:8":["DIGIT","phone","1f6fd1","e9f3ff"],
"1:9":["ZARVA","premium","2b2b31","eadcc4"],
"2:0":["STELUȚA COFFEE","cafe","1e5a46","f6e7c8"],
"2:1":["MĂC DONALD","burger","d8262f","ffc72c"],
"2:2":["KURCAN FRIT","burger","c8102e","f3f4f2"],
"2:3":["TACO CLOPOȚEL","taco","6c3fa3","f3f4f2"],
"2:4":["TĂIȚEI PAC","wok","c93241","f5d98c"],
"2:5":["PERA","tech","f3f4f2","e4e7eb"],
"2:6":["GATA JOCUL","arcade","1d1d22","e30613"],
"2:7":["GHICI","premium","1d1d22","eadcc4"],
"2:8":["FAȚA DE NORD","sport","1d1d22","e84a3a"],
"2:9":["GELATERIA ROMÂNĂ","dessert","b48fe0","fff0cd"],
"2:10":["LUNA PARK","toys","3878bc","ffe450"],
"3:0":["PIZZA BUNIȚĂ","pizza","e84a3a","2e8b57"],
"3:1":["REGELE GRĂTAR","grill","7a4a2a","ff8a1c"],
"3:2":["PIPER & SARE","salad","3d9a5c","f6e7c8"],
"3:3":["CAFEAUA LUI TED","bakery","94603b","f6e7c8"],
"3:4":["CARTOFISTERIA","fries","ffb51b","c93241"],
"3:5":["MOJITO","color","1d1d22","f2c4c4"],
"3:6":["IV ROCHIE","beauty","2e6a4d","f6e7c8"],
"3:7":["4 FRAȚI","sport","1d1d22","e84a3a"],
"3:8":["CE-CE-CE","sneakers","e8762d","fff0cd"],
"3:9":["ZARVA","premium","2b2b31","eadcc4"],
"i:0:0":["CLICK","phone","1f2837","23c8b3"],
"i:0:1":["CREMERIA","dessert","ff9cc4","fff0cd"],
"i:0:2":["SĂPUN","beauty","3878bc","f3f4f2"],
"i:1:0":["GOGO","bakery","ff8a1c","fff0cd"],
"i:1:1":["ȘIC","jewelry","1d1d22","ffb51b"],
"i:1:2":["OCHI PLAZA","gifts","e0a92e","fff0cd"],
"i:2:0":["ZOOM","tech","f3f4f2","3b3e48"],
"i:2:1":["NORI","dessert","5cb8e6","fff0cd"],
"i:2:2":["ÎN MEDIU","books","e8798c","fff0cd"],
"i:3:0":["ȘACA BOL","salad","3d9a5c","fff0cd"],
"i:3:1":["JOC","arcade","6c3fa3","ffe450"],
"i:3:2":["VIN & CADOU","gifts","7a2140","fff0cd"],
"i:E0:0":["CALȚEDONIA","femme","1d1d22","f2c4c4"],
"i:E0:1":["SCHIȚE","sneakers","1f3a93","f3f4f2"],
"i:E1:0":["SVARO-VIȘ","jewelry","1d1d22","e4e7eb"],
"i:E1:1":["SMIC","toys","e30613","ffd23f"],
"i:A0:0":["ÎNTIMISSIMI","femme","2b2b31","f2c4c4"],
"i:A0:1":["LEVAI","street","c8102e","f3f4f2"],
"i:A1:0":["ECOU","sneakers","3b3e48","f3f4f2"],
"i:A1:1":["NESPRESAT","cafe","1d1d22","c9a86a"],
"i:B0:0":["SUB ARMURĂ","sport","1d1d22","f3f4f2"],
"i:B0:1":["TEI-LOR","jewelry","1e5a46","ffb51b"],
"i:B1:0":["OIȘO","femme","b46a7a","fff0cd"],
"i:B1:1":["SUȘI-TORI","wok","1d1d22","e84a3a"]}
const NAMES={"Burger":"Burger","Fries":"Cartofi","Cola":"Suc","Slice":"Felie de pizza","Pizza":"Cutie de pizza","FoodBag":"Pungă","Taco":"Taco",
"Burrito":"Burrito","NoodleBox":"Tăiței","SaladBowl":"Salată","CoffeeCup":"Cafea","Cake":"Tort","Croissant":"Croissant","ShopBag":"Pungă",
"ShopBagBlack":"Pungă","ShopBagPink":"Pungă","Phone":"Telefon","Cart":"Cărucior"}
const FOOD=["burger","grill","taco","wok","pizza","salad","fries","cafe","dessert","bakery"]
# pattern, colour a, colour b, joint colour, scale
const FLOORS={
"wood":[0,"dcae78","c99560","8a5a3a",1.0],"walnut":[0,"8f6143","775036","3b2a20",1.0],"white":[1,"f3f2ee","e9e8e3","cfcfca",1.3],
"gray":[1,"dfe2e6","d0d4d9","a3a9b1",1.5],"concrete":[3,"a3a5a8","939599","6d6f73",1.0],"pink":[2,"ffd6e6","fff3f7","e0b0c4",.9],
"bw":[2,"2b2b31","efefea","1d1d22",.9],"terra":[1,"e9b98c","dba06b","b5764a",.8],"dark":[1,"2c2c34","34343d","1d1d22",1.1],
"purple":[2,"2a1f45","3a2a5e","191229",1.0],"sky":[2,"ffe680","9ad7ff","e0b8f0",1.0],"court":[0,"e7c28f","d9b07a","b08250",1.4],
"mint":[2,"cdf3e7","f1fbf7","a8dccb",.9],"red":[2,"f3f4f2","e84a3a","c8c8c4",.7],"stone":[1,"e6dfd3","d8cfbf","b9ae9b",1.2],
"sage":[0,"d9c3a0","c7ad86","9a7f5f",1.0]}
const KFLOOR={"hyper":"gray","burger":"wood","grill":"terra","taco":"dark","wok":"concrete","pizza":"red","salad":"sage","fries":"terra",
"cafe":"walnut","dessert":"pink","bakery":"wood","premium":"stone","street":"concrete","color":"pink","femme":"wood","tech":"white",
"electronics":"gray","phone":"white","furniture":"wood","home":"sage","toys":"sky","sport":"court","sneakers":"bw","books":"walnut",
"beauty":"white","jewelry":"dark","gifts":"wood","arcade":"purple","gate":"stone"}
var m
var g
var t
var kind=""
var e=0.0
var d=0.0
var drift=0.0
var hw=0.0
var gap=0.0
var roof=0.0
var small=false
var col
var acc
var staff=[]
var browse=[]
var seats=[]

static func theme(row,idx,island):
	var key=("i:" if island else "")+str(row)+":"+str(idx)
	return THEMES.get(key,["MAGAZIN","gifts","147587","fff0cd"])

func furnish(builder,th,info):
	m=builder
	g=m.g
	t=th
	kind=th[1]
	col=th[2]
	acc=th[3]
	e=info.e
	d=info.d
	drift=info.drift
	gap=info.gap
	roof=info.roof
	small=info.island or info.width<9.0
	hw=e-.3
	staff=[]
	browse=[]
	seats=[]
	lay_floor()
	walls()
	m.reach=78.0 if kind in ["hyper","furniture"] else 68.0
	call("k_"+kind)
	if staff.is_empty():staff.append([at(0,d*.8),0.0])
	if browse.is_empty():browse=[at(-hw*.5,d*.45),at(hw*.5,d*.55)]
	g.set_meta("staff",staff)
	if kind!="gate":stock()
	g.set_meta("browse",browse)
	g.set_meta("seats",seats)
	g.set_meta("kind",kind)
	g.set_meta("interior",at(0,minf(d*.26,1.8) if small else minf(d*.3,2.6)))

# ---------------------------------------------------------------- helpers
# Local point x metres across, `depth` metres in from the shop front.
func at(x,depth,y=0.0):
	return Vector3(x+drift*depth/d,y,-depth)
func put(id,p,ang=0.0,sz=1.0,solid=true):
	if id=="Bookcase" and kind=="home":id="Studio49";sz*=2.02
	if id=="BeautyTable" and m.w.models.has("T_BeautyIsland"):id="T_BeautyIsland"
	elif id=="BeautyTable" and t[0]=="IV ROCHIE":id="Studio28";sz*=2.3
	elif id=="BeautyTable":id="Studio27";sz*=2.35
	if id=="FoldColor" and kind=="femme":id="Studio12";sz*=1.76
	return m.kit(id,p,ang,sz,solid)
func mv(id,p,mass,ang=0.0,title="",sz=1.0):
	if title=="":title=NAMES.get(id,"Obiect")
	var o=m.w.movable(id,g.to_global(p),mass,sz,g.global_rotation.y+ang,title)
	return o
func box(id):
	var k=m.w.collection.GROW.get(id,1.0)
	var a=m.w.models[id].get_aabb()
	return AABB(a.position*k,a.size*k)
func back_fill(ids,x0,x1,y=0.0,margin=.26,gp=.06):
	var x=x0
	var i=0
	while true:
		var id=ids[i%ids.size()]
		var a=box(id)
		if x+a.size.x>x1+.01:break
		var z=d-maxf(margin,.38)+a.position.z
		put(id,at(x+a.size.x*.5-(a.position.x+a.size.x*.5),z,y))
		x+=a.size.x+gp
		i+=1
	return x
func back_center(ids,y=0.0,margin=.26,gp=.06):
	var total=-gp
	for id in ids:total+=box(id).size.x+gp
	back_fill(ids,-total*.5,total*.5+.02,y,margin,gp)
func side_fill(ids,s,d0,d1,y=0.0,margin=.24,gp=.05):
	var ang=(PI*.5 if s<0 else -PI*.5)-atan2(drift,d)
	var z=d0
	var i=0
	while true:
		var id=ids[i%ids.size()]
		var a=box(id)
		if z+a.size.x>d1+.01:break
		var dep=z+a.size.x*.5
		var inset=maxf(.36,margin)+maxf(-a.position.z,{"RackStreet":.439,"RackColor":.39,"ShoeWallPremium":.43,"CosmeticShelf":.303}.get(id,0.))
		put(id,at(s*(e-inset),dep,y),ang)
		z+=a.size.x+gp
		i+=1
	return z
func grid(ids,cols,rows,x0,x1,d0,d1,ang=0.0,solid=true):
	var out=[]
	for j in rows:
		for i in cols:
			var x=lerpf(x0,x1,(i+.5)/cols)
			var dep=lerpf(d0,d1,(j+.5)/rows)
			var id=ids[(i+j*cols)%ids.size()]
			put(id,at(x,dep),ang,1.0,solid)
			out.append(at(x,dep))
	return out
func lay_floor():
	var f=FLOORS[KFLOOR.get(kind,"wood")]
	var inset=.19
	var pts=[Vector3(-e+inset,0,-.02),Vector3(e-inset,0,-.02),Vector3(e-inset+drift,0,-d+inset),Vector3(-e+inset+drift,0,-d+inset)]
	m.overlay(pts,m.floor_material(f[0],f[1],f[2],f[3],f[4]),.012)
func wpanel(s,y,h,c,d0=.4,d1=-1.0,th=.03):
	if d1<0:d1=d-.3
	var x=s*(e-.237)
	m.line(at(x,d0,y),at(x,d1,y),h,maxf(th,.032),c,false,"Plaster")
func walls():
	if kind=="gate":return
	var dark=kind in ["arcade","jewelry","taco","street","sneakers"]
	var base="674663" if kind=="jewelry" else ("413b55" if dark else col)
	if not small:m.design.boutique(self)
	# Interior walls: Tripo cladding chosen by the kind of shop, flush on the partitions.
	var skin=m.first(skin_for())
	for s in [-1,1]:
		wpanel(s,.06,.12,"2b2b31" if not dark else "1d1d22",.3)
		wpanel(s,.564,.564,base,.39,-1,.036)
		if skin!="":
			var x=s*(e-.19)
			m.panel_run(skin,at(x,.56),at(x,d-.25),.85,3.4,Vector3(-s,0,0).rotated(Vector3.UP,-atan2(drift,d)),2.7,.055)
		else:wpanel(s,2.55,3.4,"866278" if kind=="jewelry" else (acc if not dark else "463e57"),.3,-1,.015)
		wpanel(s,4.32,.104,col,.42,-1,.052)
	var bz=d-.304
	m.part(at(0,bz,.5),Vector3(2*e-.59,.78,.076),base,"Plaster")
	if skin!="":m.panel_run(skin,at(-e+.245,d-.215),at(e-.245,d-.215),.85,3.4,Vector3(0,0,1),2.7,.055)
	else:m.part(at(0,bz,2.4),Vector3(2*e-.59,2.994,.076),"936680" if kind=="jewelry" else (acc if not dark else "51475f"),"Plaster")
	var cap_color="6e425e" if kind=="jewelry" else col
	m.part(at(0,bz,(roof+3.89)*.5),Vector3(2*e-.46,roof-3.89,.041),cap_color,"Plaster")
	m.part(at(0,bz-.04,4.05),Vector3(2*e-.53,.092,.098),"ffca85" if small else "ffebd4","Wood")
	# Highlight the back wall above short fittings without covering the displays.
	if small:
		m.part(at(0,bz-.04,3.8),Vector3(2*e-.76,.085,.11),"ffca85","Light")
		m.lettering(at(0,bz-.087,3.14),t[0],.46,"ffedc5" if dark else "593645")
	if not small:
		m.lettering(at(0,bz-.04,4.55),t[0],minf(.5,(2*e)*.75/max(4,t[0].length())),"fff6ce" if col!="f3f4f2" else "2b2b31")
	var warm=kind in ["cafe","furniture","home","bakery","books","femme","premium","jewelry","grill","gifts"]
	var c="ffaf66" if warm else ("e8f2ff" if kind in ["tech","electronics","phone","hyper","sport"] else ("d587ff" if kind=="arcade" else "ffcdaa"))
	var n=1 if small else (2 if d<13.5 else 3)
	# Wide units get two rows of fixtures so the side walls are not left in shadow.
	var cols=1 if e<4.2 else 2
	var dim=kind in ["jewelry","arcade","taco","street","sneakers"] or dark
	for i in n:
		var z=d*(i+.6)/(n+.2)
		for k in cols:
			var lx=(k-(cols-1)*.5)*e*.95
			var en=(3.9 if not small else 3.7)*(.82 if cols>1 else 1.0)*(1.18 if dim else 1.0)
			# Soft omni fill plus a downlight cone: each fixture leaves its own pool on the floor.
			m.lamp(at(lx,z,3.88),en*.52,8.4 if not small else 7.9,c)
			m.spot(at(lx,z,roof-.8),Vector3.DOWN,en*1.9,roof+1.5,c,52.0,i==0 and k==0)
		m.part(at(0,z,roof-.29),Vector3(e*1.6,.096,.125),"343049")
		for j in 5:
			var x=(j-2)*e*.38
			if m.w.models.has("T_TrackSpot"):m.kit("T_TrackSpot",at(x,z,roof-.76),0.,1.,false)
			else:
				m.part(at(x,z,roof-.48),Vector3(.28,.335,.28),"33283d","Columns")
				m.part(at(x,z,roof-.66),Vector3(.225,.052,.225),"fff2d6","Bulbs")
	# Wall washers graze the back wall with warm scallops of light.
	var bw=1 if e<3.2 else (2 if e<6.0 else 3)
	for k in bw:
		var wx=(k-(bw-1)*.5)*e*1.9/bw
		m.spot(at(wx,d-1.25,roof-.55),Vector3(0,-1.7,-1).normalized(),4.6 if not dim else 5.4,6.5,c,34.0)
func skin_for():
	if kind in ["femme","premium","color","beauty","jewelry"]:return ["T_WallFabric","T_WallSlats"]
	if kind in FOOD or kind in ["cafe","bakery","dessert","salad"]:return ["T_WallCeramic","T_WallSlats"]
	if kind in ["home","furniture","books","gifts","toys"]:return ["T_WallSlats","T_WallTravertine"]
	if kind in ["hyper","gate"]:return []
	return ["T_WallTravertine","T_WallSlats"]
func pendants(points,id="Lamp"):
	for p in points:
		if id=="Lamp" and m.w.models.has("T_PendantGlobe"):put("T_PendantGlobe",Vector3(p.x,roof-1.25,p.z),0.0,1.0,false)
		else:put(id,Vector3(p.x,roof-1.96,p.z),0.0,1.0,false)
func table_set(p,table,chair,mov=true,ang=0.0,n=2):
	put(table,p,ang)
	var dir=Vector3(0,0,1).rotated(Vector3.UP,ang)
	var side=Vector3(1,0,0).rotated(Vector3.UP,ang)
	# Chairs sit just clear of the tabletop so the physics never pushes them away.
	var reach=maxf(.62,maxf(box(table).size.x,box(table).size.z)*.5+box(chair).size.z*.5-.06)
	var spots=[[dir*reach,PI],[-dir*reach,0.0]]
	if n==4:spots+=[[side*reach,-PI*.5],[-side*reach,PI*.5]]
	for s in spots:
		var q=p+s[0]
		# The first seats of a shop take seated guests: those chairs stay put.
		if mov and seats.size()>=2:mv(chair,q,3.6,ang+s[1],"Scaun")
		else:put(chair,q,ang+s[1])
		seats.append([q,ang+s[1],(m.w.collection.GROW.get(chair,1.0)-1.0)*m.w.collection.SEAT])
func booth_set(p,booth,table,ang=0.0):
	var dir=Vector3(0,0,1).rotated(Vector3.UP,ang)
	put(table,p,ang)
	# Each bench faces the table with its seat edge just under the tabletop.
	var tb=box(table)
	var bb=box(booth)
	var off=tb.size.z*.5-.08+bb.get_center().z+bb.size.z*.5
	put(booth,p-dir*off,ang)
	put(booth,p+dir*off,ang+PI)
	seats.append([p-dir*(off-.08),ang])
	seats.append([p+dir*(off-.08),ang+PI])
func food_on(p,items,y=.79):
	for i in items.size():
		var id=items[i]
		var q=p+Vector3((i-(items.size()-1)*.5)*.28,y,0)
		mv(id,q,.4,randf()*.4,"",1.0 if id not in ["Burger","Cola","Latte","Fries","Pizza","Slice"] else .42)
func hang_sign(p,txt,c,w=4.0,ang=0.0):
	var q=p
	if m.ready("T_HangingSign"):m.clad("T_HangingSign",q-Vector3.UP*.4,Vector3(w,.8,.12),ang)
	else:
		m.part(q,Vector3(w,.62,.12),c,"Structure",Basis(Vector3.UP,ang))
		m.part(q-Vector3(0,.34,0),Vector3(w,.05,.13),"ffd23f","Light",Basis(Vector3.UP,ang))
	for s in [-1,1]:
		m.part(q+Vector3(0,.9,0)+Vector3(s*w*.4,0,0).rotated(Vector3.UP,ang),Vector3(.03,1.2,.03),"2b2b31")
		var l=m.lettering(q+Vector3(0,.02,s*.07).rotated(Vector3.UP,ang),txt,.3,"fff6ce",ang+(0.0 if s>0 else PI),40)
func front_display(ids):
	# Two window displays either side of the entrance, inside the glass.
	var x=gap*.5+(e-gap*.5)*.5
	for s in [-1,1]:
		put(ids[(s+1)/2%ids.size()],at(s*x,1.1),0.0)

# ---------------------------------------------------------------- food
func restaurant(kitchen,menu,booth,table,chair,food,counter_food,menu_y=3.15):
	var kd=d-.66
	if not small:
		put(kitchen,at(0,kd))
		put(menu,at(0,d-.32,menu_y),0.0,1.0,false)
		put("SodaMachine",at(hw-.6,d-2.0),-PI*.5)
	else:
		put("CoffeeBar" if kind in ["dessert","bakery"] else kitchen,at(0,kd),0.0,.8)
	var cd=d-2.65 if not small else d-1.9
	put("Counter",at(0,cd),0.0,.85 if not small else .6)
	var till_x=minf(1.25,box("Counter").size.x*(.85 if not small else .6)*.5-.3)
	put("Till",at(till_x,cd,box("Counter").end.y*(.85 if not small else .6)),0.0,.85,false)
	for i in counter_food.size():put(counter_food[i],at(-1.2+i*.5,cd,1.1),0.0,.4,false)
	staff=[[at(-.8,cd+.9),0.0],[at(.9,cd+.9),0.0]]
	if not small:
		for s in [-1,1]:put("Kiosk",at(s*(hw-.4),1.6),-s*.35)
	var rows=int(clampf((cd-3.4)/2.3,0,3))
	var pts=[]
	for j in rows:
		var dep=2.9+j*2.3
		booth_set(at(-hw+1.0,dep),booth,table,PI*.5)
		pts.append(at(-hw+1.0,dep))
		if hw>4.5:
			var p=at(hw-1.3,dep)
			table_set(p,table,chair,true)
			food_on(p,food,box(table).end.y)
			pts.append(p)
	if hw>5.2:
		for j in maxi(0,rows-1):
			var p=at(.4,3.6+j*2.6)
			table_set(p,table,chair,true,0.0,4)
			food_on(p,food,box(table).end.y)
			pts.append(p)
	if rows==0 and not small:
		var p=at(-hw+1.4,2.6)
		table_set(p,table,chair,true,PI*.5)
		food_on(p,food,box(table).end.y)
	pendants(pts)
	browse=[at(0,cd-1.1),at(-.9,cd-1.2),at(.9,cd-1.0)]
func k_burger():restaurant("KitchenBurger","MenuRed","BoothRed","TableSquare","ChairRed",["Burger","Fries"],["Burger","Fries","Cola"])
func k_fries():restaurant("KitchenBurger","MenuOrange","BoothOrange","TableSquare","ChairOrange",["Fries","Cola"],["Fries","Fries","Cola"])
func k_grill():restaurant("KitchenBurger","MenuOrange","BoothOrange","TableDark","ChairWood",["Burger","FoodBag"],["Burger","Cola","Burger"])
func k_pizza():restaurant("KitchenBurger","MenuRed","BoothRed","TableSquare","ChairRed",["Slice","Cola"],["Pizza","Slice","Cola"])
func k_taco():restaurant("KitchenTaco","MenuPurple","BoothPurple","TableDark","ChairPurple",["Taco","Burrito"],["Taco","Burrito","Cola"])
func k_wok():restaurant("KitchenWok","MenuRed","BoothTeal","TableDark","ChairBlack",["NoodleBox","NoodleBox"],["NoodleBox","SaladBowl","NoodleBox"])
func k_salad():
	restaurant("SaladBar","MenuGreen","BoothGreen","TableSquare","ChairGreen",["SaladBowl","SaladBowl"],["SaladBowl","SaladBowl"])
	if not small:
		for s in [-1,1]:put("Planter",at(s*(hw-1.0),.9),0.0,.8)
func k_cafe():
	put("CoffeeBar",at(0,d-2.25))
	staff=[[at(0,d-1.2),0.0]]
	if not small:
		back_center(["CafeShelf","CafeShelf"],0.0,.2)
		put("Rug",at(-hw*.4,d*.42),0.0,1.2,false)
		for j in 2:
			var p=at(-hw*.45,2.6+j*2.6)
			put("TableRound",p)
			for s in [-1,1]:
				var q=p+Vector3(s*1.08,0,0)
				if seats.size()<2:put("ArmchairGreen",q,s*-PI*.5)
				else:mv("ArmchairGreen",q,14,s*-PI*.5,"Fotoliu")
				seats.append([q,-s*PI*.5,(m.w.collection.GROW.get("ArmchairGreen",1.0)-1.0)*m.w.collection.SEAT])
			mv("CoffeeCup",p+Vector3(.15,box("TableRound").end.y,0),.3)
			mv("Cake",p+Vector3(-.2,box("TableRound").end.y,.1),.5)
		put("SofaCafe",at(hw-.55,d*.55),-PI*.5)
		seats.append([at(hw-.75,d*.55),-PI*.5])
		put("TableRound",at(hw-1.7,d*.55))
		put("PlantTall",at(hw-.6,1.4))
		put("PlantTall",at(-hw+.5,d-1.2))
		put("FloorLamp",at(hw-.55,d*.55+1.4),0.0,1.0,false)
		pendants([at(-hw*.45,2.6),at(-hw*.45,5.2),at(0,d-2.8)])
	browse=[at(0,d-3.0),at(.8,d-3.2)]
func k_dessert():
	put("DessertCase",at(0,d-1.9))
	staff=[[at(0,d-1.1),0.0]]
	if not small:
		back_center(["CafeShelf"],0.0,.2)
		for j in 2:
			for s in [-1,1]:
				var p=at(s*hw*.5,2.4+j*2.2)
				table_set(p,"TableWhite","ChairOrange" if s<0 else "ChairWood",true,0.0)
				mv("Cake",p+Vector3(0,box("TableWhite").end.y,0),.5)
		pendants([at(-hw*.5,2.4),at(hw*.5,2.4),at(0,d-3)])
	else:
		put("Freezer",at(-hw+.75,d*.45),PI*.5,.8)
		put("PlantTall",at(hw-.5,1.0))
		mv("Cake",at(.5,d-1.9,1.6),.5)
	browse=[at(0,d-3.0)]
func k_bakery():
	put("BakeryCase",at(0,d-2.0))
	staff=[[at(0,d-1.2),0.0]]
	if not small:
		back_fill(["BreadRack"],-hw,hw)
		for s in [-1,1]:
			var p=at(s*hw*.5,3.0)
			table_set(p,"TableRound","ChairWood",true)
			mv("Croissant",p+Vector3(.1,box("TableRound").end.y,0),.2)
		mv("Baguette",at(-1,d-2.0,1.4),.4,PI*.5)
	else:
		mv("Croissant",at(0,d-2.0,1.45),.2)
		for sgn in [-1,1]:put("BreadRack",at(sgn*(hw-.45),d*.48),-sgn*PI*.5,.8)
		put("PlantTall",at(-hw+.5,1.0))
	browse=[at(0,d-3.2)]

# ---------------------------------------------------------------- fashion
# Use the actual display footprint. A 3.5 m wardrobe cannot fit into the
# 1.6 m slots laid out for the old freestanding garment rails.
func wardrobe(rack,side,start,stop):
	var id={"RackPremium":"Studio13","RackStreet":"Studio10","RackColor":"Studio11"}[rack]
	var bounds=box(id)
	var slope=atan2(drift,d)
	var available=(stop-start)/cos(slope)
	var height=2.32 if id=="Studio13" else 2.12
	var gap_between=.18
	var scale=minf(height/bounds.size.y,available/bounds.size.x)
	var width=bounds.size.x*scale
	var n=maxi(1,floori((available+gap_between)/(width+gap_between)))
	var offset=(available-n*width-(n-1)*gap_between)*.5
	var yaw=-side*PI*.5-slope
	var basis=Basis(Vector3.UP,yaw)
	# The back sits inside the moulding. Height and spacing follow the GLB,
	# so collision boxes and the two render LODs share the same transform.
	var inset=(.37+bounds.size.z*scale*.5)/cos(slope)
	for j in n:
		var dep=start+(offset+width*.5+j*(width+gap_between))*cos(slope)
		var center=at(side*(e-inset),dep,bounds.size.y*scale*.5)
		put(id,center-basis*bounds.get_center()*scale,yaw,scale)

func fashion(rack,fold,manne,cash,fitting,mirror,bag,extra=""):
	var top=d-2.2
	wardrobe(rack,-1,1.86,top)
	wardrobe(rack,1,1.86,top-(0.0 if small else 2.6))
	if not small:
		put(fitting,at(hw-1.4,d-.95))
		put(mirror,at(hw-3.65,d-.6))
		put(cash,at(-hw*.35,d-1.6))
		staff=[[at(-hw*.35,d-.9),0.0]]
		mv(bag,at(-hw*.35-.6,d-1.6,1.1),.3)
		var c=2 if hw>5.2 else 1
		var p=grid([fold],c,maxi(1,int((d-6)/3.2)),-hw*.55,hw*.55,3.4,d-3.8)
		var goods=STOCK[kind]
		for i in p.size():
			if kind=="femme":continue
			var base=p[i]+Vector3.UP*box(fold).end.y
			for j in 3:
				var prod=goods[(j+i)%3]
				var a=box(prod).size
				var step=box(fold).size.x*.305
				merchandise(prod,base+Vector3.RIGHT*(j-1)*step,0,minf(.98,step*.94/maxf(a.x,a.z)))
		browse=p
		for s in [-1,1]:put(manne,at(s*(gap*.5+.8),1.0),0.0,1.0)
		if extra!="":put(extra,at(-hw+1.0,d-1.0),PI*.25)
		if kind!="femme" and c==1:put("Bench",at(0,d*.5+1.5),0.0,.7)
	else:
		put(cash,at(0,d-1.0),0.0,.7)
		put(manne,at(0,1.0))
func k_premium():fashion("RackPremium","FoldPremium","MannequinCoat","CashDeskWhite","FittingRoom","MirrorGold","ShopBagBlack","PlantTall")
func k_street():
	fashion("RackStreet","FoldStreet","MannequinStreet","CashDeskBlack","FittingRoom","Mirror","ShopBag","BoxStack")
	for i in 3:m.line(at(-e+.3,.4+i*.0,roof-.6-i*.25),at(e-.3,.4,roof-.6-i*.25),.12,.12,"1d1d22")
	for s in [-1,1]:m.line(at(s*(hw-.2),.5,roof-.4),at(s*(hw-.2),d-.5,roof-.4),.16,.16,"2b2b31")
	m.line(at(-hw,d-.32,3.2),at(hw,d-.32,3.2),.06,.04,"a7ff5a",false,"Light")
func k_color():fashion("RackColor","FoldColor","MannequinColor","CashDeskPink","FittingRoomPink","MirrorGold","ShopBagPink","ArmchairRose")
func k_femme():fashion("RackPremium","FoldColor","MannequinColor","CashDeskWhite","FittingRoom","MirrorGold","ShopBagPink","ArmchairRose")
func k_sport():
	side_fill(["RackSport"],-1,1.6,d-2.0)
	side_fill(["ShoeWall"],1,1.6,d-.8)
	if not small:
		back_fill(["MatRack","Dumbbells","BallCage"],-hw,hw-2.6)
		put("CashDeskBlack",at(hw-2.0,d-1.6),0.0,.9)
		staff=[[at(hw-2.0,d-.9),0.0]]
		put("MannequinSport",at(-(gap*.5+.8),1.0))
		put("MannequinSport",at(gap*.5+.8,1.0))
		put("ShoeTable",at(0,d*.5))
		put("Bench",at(-hw*.45,d*.5),PI*.5,.8)
		for i in 2:
			mv("Football",at(-1+i*2,d*.35,.2),.45,0,"Minge")
			mv("Basketball",at(-.5+i*1.5,d*.62,.2),.6,0,"Minge de baschet")
		mv("SportsBag",at(hw-2.6,d-1.6,1.2),1.2,0.0,"Geantă")
		browse=[at(0,d*.5+1.0),at(-hw*.45,d*.5),at(hw*.4,d*.4)]
func k_sneakers():
	side_fill(["ShoeWall","ShoeWallPremium"],-1,1.6,d-.8)
	side_fill(["ShoeWallPremium","ShoeWall"],1,1.6,d-2.4)
	if not small:
		back_fill(["ShoeWallPremium"],-hw,hw-2.8)
		put("CashDeskBlack",at(hw-1.7,d-1.4),0.0,.85)
		staff=[[at(hw-1.7,d-.7),0.0]]
		var p=grid(["ShoeTable"],1,2,0,0,4.0,d-3.0)
		for s in [-1,1]:put("Bench",at(s*hw*.45,d*.5),PI*.5,.75)
		for i in 3:mv("Sneaker",at(-.5+i*.5,p[0].z*-1,.95) if false else p[0]+Vector3(-.5+i*.5,.95,0),.5,randf(),"Pantof sport")
		mv("ShopBagBlack",at(hw-2.2,d-1.4,1.1),.3)
		browse=p
	else:
		put("ShoeTable",at(0,d*.5))

# ---------------------------------------------------------------- technology
func k_tech():
	if small:
		put("Studio26",at(0,d-.96),0.,2.39)
		for s in [-1,1]:put("Studio17",at(s*(hw-.68),d*.48),-s*PI*.5,1.76)
		put("TechTable",at(0,d*.55),0.0,.75)
		staff=[[at(1.62,d-1.12),0.0]]
		return
	side_fill(["TechWall"],-1,1.4,d-1.2)
	side_fill(["TechWall"],1,1.4,d-1.2)
	var w=minf(2*e-2.4,7.0)
	m.screen(at(0,d-.3,2.9),Vector2(w,2.6),0.0,"6fc3ff","b28dff")
	put("Studio26",at(0,d-2.2),0.,2.46)
	for s in [-1,1]:put("Stool",at(s*.8,d-3.0))
	# Tripo display tables come with their laptops on: nothing loose is stacked on top of them.
	var table="T_LaptopTable" if m.ready("T_LaptopTable") else "TechTable"
	var p=grid([table],2 if hw>5 else 1,maxi(1,int((d-6)/3.0)),-hw*.45,hw*.45,2.8,d-4.4,PI*.5)
	if not m.w.collection.tripo.has("TechTable") and table=="TechTable":
		for i in p.size():mv(["Laptop","Tablet","Headphones","Watch"][i%4],p[i]+Vector3(.3,.92,0),.6,0,["Laptop","Tabletă","Căști","Ceas"][i%4])
	put("Studio17",at(gap*.5+1.05,1.32),0.,1.89)
	staff=[[at(0,d-1.4),0.0],[at(hw*.3,4.0),PI*.5]]
	browse=p
func k_phone():
	if small:
		back_center(["CaseWall"],0.0,.2)
		put("Studio17",at(0,d*.58),0.0,1.91)
		for s in [-1,1]:put("CaseWall",at(s*(hw-.38),d*.5),-s*PI*.5,.86)
		staff=[[at(0,d*.58+.94),0.]]
		return
	side_fill(["CaseWall"],-1,1.4,d-1.0)
	put("AdTotem",at(-(gap*.5+.6),1.0))
	m.screen(at(-(gap*.5+.6),1.0,1.25)+Vector3(0,0,.16),Vector2(.8,1.9),0.0,col,"ffffff")
	put("PhoneTable" if col!="1f6fd1" else "PhoneTableWood",at(-.3,d*.45))
	if hw>4.4:put("PhoneTable",at(hw*.45,d*.3))
	var p=at(hw-1.4,d-1.6)
	put("TableWhite",p)
	for s in [-1,1]:put("Stool",p+Vector3(s*.7,0,0))
	m.screen(at(0,d-.28,2.8),Vector2(minf(2*e-1.5,5.0),2.0),0.0,col,"fff2c0")
	staff=[[p+Vector3(.7,0,0),-PI*.5]]
	mv("Phone",at(-.3,d*.45,.9),.25,0,"Telefon")
	browse=[at(-.3,d*.45+1.0),at(-hw+1.2,d*.5)]
func k_electronics():
	back_fill(["TVWall"],-hw,hw)
	side_fill(["ApplianceShelf"],-1,1.6,d-1.2)
	var z=1.8
	for i in 4:
		if z>d-2.4:break
		if i%2==0:mv("Washer",at(hw-.55,z+.3),24,-PI*.5,"Mașină de spălat")
		else:mv("FridgeApp",at(hw-.55,z+.35),28,-PI*.5,"Frigider")
		z+=1.0
	put("MonitorTable",at(-hw*.2,d*.48),0.0)
	for s in [-1,1]:mv("GamingChair",at(-hw*.2+s*.8,d*.48+.95),9,PI,"Scaun gaming")
	mv("Box",at(gap*.5+.9,1.2),2.,.0,"Colet Voltex",.98)
	mv("TV",at(-gap*.5-1.0,1.2),9,0.0,"Televizor")
	mv("Speaker",at(hw*.3,d*.5),8,0.0,"Boxă")
	mv("PCCase",at(hw*.3+.7,d*.5),5,0.0,"Calculator")
	put("TableWhite",at(hw*.3,d*.75))
	mv("Console",at(hw*.3,d*.75,.8),1.2,0,"Consolă")
	mv("Controller",at(hw*.3+.3,d*.75,.8),.3,0,"Controller")
	mv("Keyboard",at(-hw*.2,d*.48+.2,.8),.6,0,"Tastatură")
	if hw>4.6:
		for s in [-1,1]:
			var tp=at(s*hw*.5,3.6)
			put("TechTable",tp,PI*.5,.85)
			if not m.w.collection.tripo.has("TechTable"):mv(["Laptop","Tablet"][(s+1)/2],tp+Vector3(0,.8,0),.6,0,["Laptop","Tabletă"][(s+1)/2])
		m.screen(at(0,d-.3,3.4),Vector2(minf(2*e-3.0,6.0),1.1),0.0,"ffd23f","2b2b31")
	put("Counter",at(-hw+2.6,d-2.2),0.0,.7)
	staff=[[at(-hw+2.6,d-1.4),0.0],[at(0,d*.3),0.0]]
	browse=[at(-hw*.2,d*.48+1.4),at(0,d-2.0),at(hw-1.6,d*.4)]

# ---------------------------------------------------------------- home and furniture
func vignette(p,ang,kind_id,wall_c):
	var dir=Vector3(0,0,1).rotated(Vector3.UP,ang)
	var side=Vector3(1,0,0).rotated(Vector3.UP,ang)
	# A low feature wall behind each room setting.
	m.part(p-dir*2.05+Vector3.UP*1.3,Vector3(5.2,2.6,.14),wall_c,"Structure",Basis(Vector3.UP,ang))
	m.part(p-dir*2.05+Vector3.UP*2.64,Vector3(5.3,.08,.18),"fff0cd","Structure",Basis(Vector3.UP,ang))
	m.w.solid(g,p-dir*2.05+Vector3.UP*1.3,Vector3(5.2,2.6,.14)).rotation.y=ang
	match kind_id:
		"living":
			put("Rug",p,ang,1.0,false)
			mv("SofaBeige",p-dir*1.35,32,ang,"Canapea")
			mv("ArmchairMustard",p+side*1.75,14,ang-PI*.5,"Fotoliu")
			mv("CoffeeTable",p,9,ang,"Măsuță")
			mv("FloorLamp",p-dir*1.3-side*1.95,3,ang,"Lampă")
			mv("Pillow",p-dir*1.2+Vector3.UP*.7,.5,ang,"Pernă")
			mv("PlantTall",p-dir*1.4+side*2.1,6,ang,"Plantă")
			mv("Vase",p+Vector3.UP*.45,1,ang,"Vază")
			seats.append([p-dir*1.2,ang])
		"bedroom":
			put("RugBlue",p+dir*.4,ang,1.0,false)
			mv("BedDouble",p-dir*.65,40,ang,"Pat dublu").difficulty=1.5
			for s in [-1,1]:
				mv("Nightstand",p-dir*1.6+side*s*1.2,7,ang,"Noptieră")
				mv("TableLamp",p-dir*1.6+side*s*1.2+Vector3.UP*.56,1.2,ang,"Veioză")
			mv("Wardrobe",p+side*2.2+dir*.6,30,ang-PI*.5,"Dulap")
		"dining":
			put("RugSage",p,ang,1.0,false)
			mv("DiningTable",p,18,ang,"Masă")
			for s in [-1,1]:
				for k in [-1,1]:
					mv("ChairWood",p+side*s*.5+dir*k*.72,4,ang+(PI if k>0 else 0.0),"Scaun")
					seats.append([p+side*s*.5+dir*k*.72,ang+(PI if k>0 else 0.0)])
			put("Sideboard",p-dir*1.7,ang)
		"office":
			mv("OfficeDesk",p-dir*.6,15,ang,"Birou")
			mv("OfficeChair",p+dir*.1,6,ang+PI,"Scaun de birou")
			put("Bookcase",p-dir*1.75+side*1.7,ang)
			mv("StorageBox",p+side*1.6,2,ang,"Cutie")
			mv("PlantTall",p-dir*1.4-side*2.0,6,ang,"Plantă")
	var sign=m.lettering(p-dir*1.96+Vector3.UP*2.35,{"living":"SUFRAGERIE","bedroom":"DORMITOR","dining":"BUCĂTĂRIE","office":"BIROU"}[kind_id],.3,"fff6ce",ang,30)
	browse.append(p+dir*1.6)
func k_furniture():
	var span=hw-1.0
	vignette(at(-span*.5,d-2.6),0.0,"bedroom","9ab9a8")
	vignette(at(span*.5,d-2.6),0.0,"living","e3b48a")
	vignette(at(-span*.5,d*.42),PI*.5,"dining","c9b8e0")
	vignette(at(span*.5,d*.42),-PI*.5,"office","a9c8e8")
	put("CashDeskWhite",at(-gap*.5-2.0,2.4),0.0,.9)
	staff=[[at(-gap*.5-2.0,3.1),0.0],[at(0,d*.6),0.0]]
	for s in [-1,1]:put("PlantTall",at(s*(gap*.5+.6),1.0))
func k_home():
	if small:
		for j in [-1,0,1]:
			put("Studio49",at(j*1.98,d-.819),0.,2.08)
		put("RugSage",at(-hw*.53,d*.52),0.,.66,false)
		put("SofaBeige",at(-hw+.65,d*.54),PI*.5,.83)
		put("CoffeeTable",at(-hw+1.84,d*.54),PI*.5,.94)
		put("FloorLamp",at(-hw+.64,1.22),0.,.88,false)
		put("Studio36",at(hw-.5,d*.57),-PI*.5,1.7)
		put("CashDeskWhite",at(hw*.5,d-2.27),0.,.75)
		staff=[[at(hw*.5,d-1.48),0.0]]
		return
	back_fill(["Sideboard","Bookcase","Sideboard"],-hw,hw-.2)
	side_fill(["Bookcase","Sideboard"],-1,1.6,d-1.4)
	put("RugSage",at(0,d*.5),0.0,1.2,false)
	mv("DiningTable",at(0,d*.5),18,0.0,"Masă")
	for i in 3:mv("Vase",at(-.6+i*.6,d*.5,.85),1,0.0,"Vază")
	mv("ArmchairRose",at(hw-1.0,d*.3),14,-PI*.5,"Fotoliu")
	mv("Pillow",at(hw-1.0,d*.3,.6),.5,-PI*.5,"Pernă")
	for i in 2:mv("StorageBox",at(hw-1.0,d*.55+i*.6),2,0.0,"Coș")
	put("PlantTall",at(hw-.6,d-1.0))
	put("CashDeskWhite",at(hw-2.0,d-1.4),0.0,.8)
	staff=[[at(hw-2.0,d-.7),0.0]]
	browse=[at(0,d*.5+1.3),at(hw-2,d*.35)]
func k_toys():
	side_fill(["ToyShelf"],-1,1.4,d-.6)
	side_fill(["ToyShelf"],1,1.4,d-2.6)
	if small:return
	back_fill(["ToyShelf"],-hw+1.6,hw-.4)
	put("Studio44",at(0,d*.5),0.,1.38)
	put("PlushBin",at(-hw*.4,d*.3))
	put("PlushBin",at(hw*.4,d*.72))
	put("CashDeskPink",at(hw-1.6,d-1.4),0.0,.8)
	staff=[[at(hw-1.6,d-.7),0.0]]
	put("TableWhite",at(hw*.4,d*.3))
	for j in 3:
		mv("Studio"+str(j+2),at(hw*.4+(j-1)*.41,d*.3,box("TableWhite").end.y),.46,.0,"Figurină de colecție",.476)
	var toys=[["Teddy",1.2,"Ursuleț"],["TeddyPink",1.2,"Ursuleț roz"],["ToyCar",.6,"Mașinuță"],["ToyCarBlue",.6,"Mașinuță"],["Robot",1.5,"Robot"],["ToyBall",.4,"Minge"],["ToyBall",.4,"Minge"],["Blocks",.8,"Cuburi"],["ToyPistol",.5,"Pistol cu apă"]]
	for i in toys.size():
		var a=i*2.4
		mv(toys[i][0],at(cos(a)*hw*.5,d*.5+sin(a)*1.8,.05),toys[i][1],a,toys[i][2])
	for i in 7:
		m.part(at(-hw+1.0+i*(2*hw-2)/6.0,d*.5,roof-.5),Vector3(.5,.5,.5),["ff5c9e","ffd23f","3878bc","3cad60","ff672a","8961bd","08b8ad"][i],"Columns")
	browse=[at(0,d*.5+1.1),at(-hw*.4,d*.3+1.0),at(hw*.4,d*.72+1.0)]
func k_books():
	side_fill(["BookShelf"],-1,1.4,d-.4)
	side_fill(["BookShelf"],1,1.4,d-2.4)
	if small:
		put("BookTable",at(0,d*.5),0.0,.8)
		return
	back_fill(["BookShelf"],-hw+2.2,hw)
	var p=grid(["BookTable"],2 if hw>5 else 1,maxi(1,int((d-5)/3.2)),-hw*.4,hw*.4,2.8,d-3.4)
	put("Rug",at(-hw+1.9,d-1.6),0.0,.7,false)
	mv("ArmchairMustard",at(-hw+1.9,d-1.6),14,PI*.25,"Fotoliu")
	seats.append([at(-hw+1.9,d-1.6),PI*.25])
	put("FloorLamp",at(-hw+.8,d-.8),0.0,1.0,false)
	put("Counter",at(hw-2.4,d-1.8),0.0,.6)
	staff=[[at(hw-2.4,d-1.0),0.0]]
	browse=p
func k_beauty():
	side_fill(["CosmeticShelf"],-1,1.4,d-.4)
	side_fill(["CosmeticShelf"],1,1.4,d-2.0)
	if small:
		put("BeautyTable",at(0,d*.55),0.0,.86)
		for s in [-1,1]:put("CosmeticShelf",at(s*.92,d-.67),0.,.89)
		staff=[[at(0,d-1),0.0]]
		return
	back_fill(["CosmeticShelf"],-hw+2.0,hw)
	var p=grid(["BeautyTable"],2 if hw>5 else 1,maxi(1,int((d-5)/3.4)),-hw*.42,hw*.42,3.0,d-3.2)
	put("CashDeskWhite",at(-hw+1.6,d-1.4),0.0,.8)
	put("MirrorGold",at(hw-.35,d-1.45),-PI*.5)
	staff=[[at(-hw+1.6,d-.7),0.0]]
	browse=p
func k_jewelry():
	if small:
		for j in [-1,0,1]:
			put("Studio23",at(j*1.54,d-.799),0.,1.98)
		for s in [-1,1]:
			put("Studio23",at(s*(hw-.58),2.29),-s*PI*.5,1.94)
			put("JewelCase",at(s*.87,d-2.45),0.,.98)
		staff=[[at(0,d-1.65),0.0]]
		return
	var w=minf(2*e-2,5.0)
	for i in 3:
		var x=-w*.5+.8+i*(w-1.6)*.5
		put("JewelCase",at(x,d-1.4))
	for s in [-1,1]:
		put("Studio23",at(s*(hw-.72),d*.5),PI*.5*-s,1.94)
		put("MirrorRound",at(s*(e-.32),d*.5,.6),-s*PI*.5,1.0,false)
	mv("ArmchairRose",at(-hw+1.4,2.6),14,PI*.5,"Fotoliu")
	mv("ArmchairRose",at(-hw+1.4,4.0),14,PI*.5,"Fotoliu")
	put("TableRound",at(-hw+2.4,3.3))
	staff=[[at(0,d-.7),0.0]]
	browse=[at(0,d-2.6),at(-hw+1.6,d*.5),at(hw-1.6,d*.5)]
func k_gifts():
	side_fill(["GiftShelf"],-1,1.4,d-.4)
	side_fill(["GiftShelf"],1,1.4,d-2.0)
	if small:
		back_center(["GiftShelf","GiftShelf"])
		put("TableWhite",at(0,d*.5))
		mv("Teddy",at(0,d*.5,.8),1.2,0,"Ursuleț")
		staff=[[at(0,d-1),0.0]]
		return
	back_fill(["GiftShelf"],-hw+2.0,hw)
	var p=grid(["DiningTable"],2 if hw>5 else 1,maxi(1,int((d-5)/3.2)),-hw*.4,hw*.4,2.8,d-3.0)
	var goods=["Teddy","Vase","BoardGames","ToyCar"]
	var names=["Ursuleț","Vază","Jocuri","Mașinuță"]
	for i in p.size():
		for k in 4:
			var o=Vector3((k%2-.5)*.62,.85,(k/2-.5)*.5)
			mv(goods[(i+k)%4],p[i]+o,1,k*.7,names[(i+k)%4])
	put("CashDeskWhite",at(-hw+1.6,d-1.4),0.0,.8)
	staff=[[at(-hw+1.6,d-.7),0.0]]
	browse=p
func k_arcade():
	side_fill(["Arcade","ArcadeBlue"],-1,1.4,d-.4,0.0,.24,.12)
	side_fill(["ArcadeBlue","Arcade"],1,1.4,d-2.2,0.0,.24,.12)
	if small:
		back_center(["ArcadeBlue","ClawMachine","Arcade"])
		return
	var prize=m.ready("T_PrizeCounter")
	back_fill(["ClawMachine"],-hw+1.4,hw-(3.8 if prize else 2.4),0.0,.3,.25)
	# Floor games in two lanes: air hockey tables on the left, dance machines on the right.
	var dance=m.ready("T_DanceMachine") and hw>4.4
	for j in maxi(1,int((d-6.2)/3.4)):
		put("AirHockey",at(-hw*.3 if dance else 0.0,4.4+j*3.4),PI*.5)
		if dance:put("T_DanceMachine",at(hw*.36,4.6+j*3.4),-PI*.5)
	if prize:
		put("T_PrizeCounter",at(hw-1.75,d-1.35),0.0)
		staff=[[at(hw-1.75,d-.55),0.0]]
	else:
		put("Counter",at(hw-2.2,d-1.6),0.0,.6)
		staff=[[at(hw-2.2,d-.9),0.0]]
	for s in [-1,1]:m.line(at(s*(e-.25),.4,3.3),at(s*(e-.25),d-.4,3.3),.07,.05,"23c8b3" if s<0 else "ff5c9e",false,"Light")
	browse=[at(-hw+1.5,d*.5),at(hw-1.5,d*.4),at(0,2.0)]
	mv("ToyBall",at(.6,2.4,.1),.4,0.0,"Minge")
func k_gate():
	# Glazed lobby to the roof terrace: planters, benches and a wide clear path.
	for s in [-1,1]:
		put("Planter",at(s*(hw-.6),2.0),s*PI*.5,.9)
		put("Planter",at(s*(hw-.6),d-2.4),s*PI*.5,.9)
		put("Bench",at(s*(hw-.65),d*.5),-s*PI*.5,.9)
		seats.append([at(s*(hw-.75),d*.5),-s*PI*.5])
		put("PlantTall",at(s*(hw-.5),.9))
	m.lettering(at(0,d-.2,4.5)+Vector3(0,0,.1),"TERASĂ  VERDE  ↑",.5,"fff6ce")
	browse=[at(0,d*.5),at(0,d-1.0)]
	staff=[]

# ---------------------------------------------------------------- hypermarket
func k_hyper():
	# Departments: checkout line at the front, produce on the left, bakery in the back left,
	# chilled wall across the back, grocery aisles in the middle and household on the right.
	var lanes=[]
	var x=-hw+1.2
	while x<hw-1.0:
		if absf(x)>3.4:lanes.append(x)
		x+=2.35
	for lx in lanes:
		put("Checkout",at(lx,2.6),PI*.5)
		staff.append([at(lx+.55,2.1),-PI*.5])
	for i in 4:mv("Cart",at(2.3,1.2+i*1.25),8.4,PI*.5,"Cărucior")
	for i in 4:mv("ShopBasket",at(-2.3,1.3,i*.27),.8,0.0,"Coș")
	# Produce island grid near the front left.
	var px0=-hw+1.6
	for j in 3:
		for i in 2:
			var id=["ProduceFruit","ProduceVeg"][(i+j)%2]
			put(id,at(px0+1.5+i*3.4,6.0+j*2.6),0.0)
	put("MelonBin",at(px0+.8,13.6))

	hang_sign(at(px0+3.2,8.6,4.6),"FRUCTE & LEGUME","3d9a5c",5.0)
	# Bakery corner.
	side_fill(["BreadRack"],-1,15.2,d-.4)
	put("BakeryCase",at(-hw+4.4,d-3.6),0.0)
	for i in 3:mv("Baguette",at(-hw+3.8+i*.4,d-3.6,1.45),.4,PI*.5,"Baghetă")
	hang_sign(at(-hw+4.2,d-5.4,4.6),"BRUTĂRIE","b26a2d",3.6)
	staff.append([at(-hw+4.4,d-2.8),0.0])
	# Chilled wall and freezer islands.
	var fridge=-hw+8.23
	while fridge<hw-.61:
		put("Studio1",at(fridge,d-.89),0.,2.16)
		fridge+=1.24
	for i in 4:put("Freezer",at(-hw+10.0+i*2.7,d-2.8),0.0)
	for i in 4:mv("MilkCarton",at(-hw+10.0+i*2.7,d-2.8,1.0),.5,0.0,"Lapte")
	hang_sign(at(hw*.3,d-2.0,4.7),"LACTATE & CONGELATE","3878bc",6.0)
	# Grocery aisles running front to back.
	var kinds=["GondolaCereal","GondolaDrinks","GondolaPantry","GondolaSnacks","GondolaCereal","GondolaPantry"]
	var ax=-.6
	var a_i=0
	while ax<hw-5.2:
		for k in 4:
			var spot=at(ax,5.6+k*2.47)
			if a_i==1 and k in [0,1]:
				for side in [-1,1]:
					put("Studio"+str(21+k),spot+Vector3.RIGHT*.304*side,side*PI*.5,1.71)
				continue
			put("RackOpen",spot,PI*.5,1.0,false)
			shelf(spot,PI*.5,true,["Crunch","Fizz","MilkCarton","Pudding","Kit","CerealBox"],k+a_i)
		browse.append(at(ax+1.5,9.0))
		ax+=3.4
		a_i+=1
	hang_sign(at(3.0,9.4,4.6),"BĂCĂNIE","e84a3a",4.0,PI*.5)
	# Household wall.
	side_fill(["GondolaHouse"],1,6.6,d-4.6,0.0,.26,.02)
	put("Studio42",at(hw-.94,5.1),-PI*.5,1.95)
	for j in 4:
		merchandise("Studio39",at(hw-.94,4.48+.404*j,box("Studio42").size.y*1.95),-PI*.5,.35)
	for j in 4:
		var p=at(-hw+1.47+j*2.7,5.4)
		var food=["Studio35","Studio51","Studio40","Studio43"][j]
		put("TableWhite",p,0.,.94)
		for i in 3:merchandise(food,p+Vector3(.428*(i-1),box("TableWhite").end.y*.94,0),0.,.359)

	for i in 2:mv("Bucket",at(hw-1.8,11.0+i*1.2),.8,0.0,"Găleată")
	mv("Mop",at(hw-2.2,14.0),9.2,PI*.5,"Mop")
	hang_sign(at(hw-1.8,9.0,4.6),"CASĂ & CURĂȚENIE","08b8ad",4.6,PI*.5)

	# Bright ceiling grid over the whole sales floor.
	for i in 5:
		for j in 4:
			var panel=at(-hw+2.6+i*(2*hw-5.2)/4.0,3.0+j*(d-5.0)/3.0,roof-.98)
			if m.w.models.has("T_LedPanel"):m.kit("T_LedPanel",panel,0.,1.2,false)
			else:m.part(panel+Vector3.UP*.86,Vector3(3.0,.08,.5),"f6fbff","Light")
	for i in 3:
		for j in 2:
			m.lamp(at(-hw*.6+i*hw*.6,d*(.3+j*.42),4.4),4.0,11.0,"eef6ff")
	browse+=[at(-hw+4.0,7.0),at(-hw+4.4,d-5.0),at(0,d-3.6),at(hw-2.6,9.0)]

# Usable wares on top of the shelves. Freeze while stocked, then use normal Jolt bodies.
func merchandise(id,p,rot,sz):
	var product=m.w.movable(id,g.to_global(p-Vector3.UP*.021),.53,sz,g.global_rotation.y+rot,{"Studio35":"Măr","Studio51":"Banane","Studio39":"Săpun","Studio40":"Dulceață","Studio43":"Conservă"}.get(id,NAMES.get(id,id)))
	product.displayed=true
	product.freeze=true
	product.shade.visible=false
	product.get_child(1).visibility_range_end=32
	product.get_child(1).cast_shadow=0
	return product

func shelf(pos,ang,big,ids,offset):
	var b=Basis(Vector3.UP,ang)
	var floors=[.14,.53,.92,1.31,1.7] if big else [.298,.858,1.418]
	var gaps=[]
	# Tripo shelves: read the real board heights from the model.
	if not big and m.w.collection.tripo.has("Stock"):
		var real=m.w.collection.boards(m.w.models["Stock"],pos)
		var usable=[]
		for y in real:
			if y>.08 and y<1.72:usable.append(y)
		if usable.size()>=2:
			floors=usable
			for j in floors.size():
				gaps.append((floors[j+1]-floors[j]-.05) if j+1<floors.size() else .4)
	var back=m.w.solid(g,pos+Vector3.UP*.96+b*Vector3(0,0,0 if big else -.286),Vector3(2.36,1.92,.075) if big else Vector3(2.17,1.46,.06))
	back.basis=b
	for y in floors:
		m.w.solid(g,pos+Vector3.UP*(y-.025),Vector3(2.39,.05,1.051) if big else Vector3(2.19,.05,.611)).basis=b
	var sides=[-1,1] if big else [1]
	for s in sides:
		for j in floors.size():
			var n=6 if big else 3
			for i in n:
				var id=ids[(offset+j+i/3+int(s<0))%ids.size()]
				var size=box(id).size
				var sz=minf(1.6,minf((.36 if big else .58)/maxf(size.x,size.y),(.42 if big else .52)/size.z))
				if gaps.size()>j:sz=minf(sz,gaps[j]/maxf(size.y,.01))
				var r=ang+(PI if s<0 else 0)
				var p=pos+b*Vector3((i-(n-1)*.5)*(.37 if big else .659),floors[j],s*(.298 if big else .0))
				if big and j in [0,4]:
					put(id,p,r,sz,false)
				else:
					merchandise(id,p,r,sz)
const STOCK={
	"hyper":["Kit","Crunch","Fizz","MilkCarton","Pudding"],
	"burger":["Burger","Fries","Cola"],"fries":["Fries","Fizz","Burger"],"grill":["Burger","Cola","Baton"],
	"bakery":["Croissant","Cake","CoffeeCup"],"wok":["NoodleBox","Fizz","Burrito"],"salad":["SaladBowl","MilkCarton","Pudding"],
	"taco":["Taco","Burrito","Fizz"],"cafe":["CoffeeCup","Croissant","Pudding"],"dessert":["Pudding","Cake","MilkCarton"],
	"electronics":["Headphones","Controller","Phone"],"phone":["Phone","Headphones","Tablet"],"tech":["Tablet","Phone","Headphones"],
	"toys":["Bonker","Teddy","ToyCar"],"arcade":["Controller","Bonker","ToyBall"],"sport":["Dash","Boost","Football"],
	"sneakers":["Sneaker","Dash","Boost"],"beauty":["Kit","Bunny","ShopBagPink"],"jewelry":["Watch","ShopBagBlack","Watch"],
	"premium":["CloudTop","Pants","Coat"],"street":["Boost","Frog","Dash"],"color":["Coat","Bunny","CloudTop"],
	"femme":["Bunny","Coat","Pants"],"home":["Vase","Pillow","TableLamp"],"furniture":["Pillow","Vase","TableLamp"],
	"gifts":["Teddy","Frog","ToyCar"],"books":["BoardGames","Kit","Frog"]}
func stock():
	var ids=STOCK.get(kind,["Kit","Fizz","Bunny"])
	var spots=[]
	for depth in [d*.67,d*.48,4.2,3.15,2.24]:
		if depth>d-1.6:continue
		for s in [1,-1]:
			for side in [true]:
				var p=at(s*(hw-.55),depth)
				var r=-s*PI/2-atan2(drift,d)
				if depth<2.1:continue
				var bounds=Vector3(.58,.8,1.19) if side else Vector3(1.18,.8,.55)
				var test=AABB(p+Vector3.UP*.84-bounds,2*bounds)
				var ok=true
				for c in g.get_children():
					if c is StaticBody3D and c.get_child_count()>0 and c.get_child(0).shape is BoxShape3D:
						var dims=c.get_child(0).shape.size
						if (c.transform*AABB(-dims*.5,dims)).intersects(test):ok=false;break
				if not ok:continue
				for v in m.w.props:
					if test.has_point(g.to_local(v.position)):ok=false;break
				if ok:spots.append([p,r])
	if spots.size()>0:
		var first=spots[0]
		put("Stock",first[0],first[1],1,false)
		shelf(first[0],first[1],false,ids,0)
		# More shelves of loose products: everything on them can be picked up.
		var placed=[first[0]]
		var most=3 if hw>5.1 else (2 if hw>3.2 else 1)
		for spot in spots:
			if placed.size()>=most:break
			var clear=true
			for q in placed:
				if spot[0].distance_to(q)<2.6:clear=false
			if clear:
				put("Stock",spot[0],spot[1],1,false)
				shelf(spot[0],spot[1],false,ids,placed.size())
				placed.append(spot[0])
	g.set_meta("stock",spots.size())
