extends RefCounted
# GLBs are local game-ready proxies. The original object keys, physics sizes and pivots
# remain authoritative. Only a visual child gets the corrective transform.
const FILES=[
 "BeigeSofa6170d",
 "BeverageRefrigerator0e602",
 "BoyCharacter73b27",
 "BoyCharacter871c7",
 "BoyCharactere7036",
 "CardboardPackageb731b",
 "CashierCounter63036",
 "CerealBoxdf9ed",
 "Chair7d2dc",
 "Cheeseburger16121",
 "ClothingRack0e272",
 "ClothingRack94eb6",
 "ClothingStoreca030",
 "ClothingStoreRack1f550",
 "CoffeeCup6caa1",
 "ComputerMonitor3ca68",
 "CosmeticsShelf992ca",
 "ElectronicsStoreBooth810a9",
 "FrenchFries6404b",
 "GreenTree4f0b2",
 "GreenTreeed388",
 "GroceryShelf521ef",
 "GroceryStoreShelf1e454",
 "JewelryDisplayCase24358",
 "JewelryDisplayCaseb8a34",
 "LaptopComputerf2cdd",
 "LaptopDisplay13b38",
 "MakeupVanity33235",
 "MakeupVanityfc4b9",
 "MilkCarton3c2bb",
 "ModernStooldf370",
 "NavigationMap1f1cf",
 "PotatoChipsBagc1feb",
 "PottedPlant35e6b",
 "PufferJacket30a81",
 "RedApple73113",
 "ShelfOrganizer80d7b",
 "ShoeRack7344c",
 "ShoppingCartc5b72",
 "SoapCarton1f983",
 "StrawberryJamfcfb7",
 "StripedSodaCupdcee2",
 "SupermarketShelfe0e91",
 "TomatoCannedFood5a274",
 "ToyKitchen6c1e5",
 "TrashBinb0427",
 "WoodenBed3e512",
 "WoodenCoffeeTable6f622",
 "WoodenCratesShelf12c43",
 "WoodenShelf0150b",
 "WoodenTablee09eb",
 "YellowBananas7d9cb"
]
const FIT={
	"Sofa":0,"SofaBeige":0,"FridgeWall":1,"Box":5,"CashDeskPink":6,"CashDeskWhite":6,
	"CerealBox":7,"ChairWood":8,"Chair0":8,"Burger":9,"RackStreet":10,"RackColor":11,
	"RackPremium":13,"CoffeeCup":14,"Latte":14,"TV":15,"CosmeticShelf":16,
	"PhoneTable":17,"PhoneTableWood":17,"Fries":18,"TreeRound":19,"TreeTall":20,
	"JewelCase":24,"Laptop":25,"BeautyTable":27,"MilkCarton":29,"Stool":30,"AdTotem":31,
	"Crunch":32,"Plant":33,"PlantTall":33,"MannequinCoat":34,"Sideboard":36,
	"ShoeWallPremium":37,"Cart":38,"Cola":41,"Bin":45,"BedDouble":46,
	"CoffeeTable":47,"ProduceVeg":48,"Desk0":50
}
const ROT={8:-1,25:-1,38:-1,45:1,46:-1,29:1}
# Tripo Studio models with their own UV texture (assets/tripo, tools/tripo_manifest.py).
# They take precedence over FIT and are fitted inside the kit model's box on all axes.
const TRIPO_DIR="res://assets/tripo/"
var tripo={}
var tints={}
var variants={}
# Tripo Studio exports face +X. A quarter turn brings the front to +Z like the kit.
const TRIPO_TURN={"CarSuvT":0,"DeckChairT":0,"AirHockeyT":0}
# Long objects (cars, loungers) may lengthen in depth beyond the uniform fit.
const LONG={"CarSuvT":1.5,"CarHatchT":1.5,"DeckChairT":1.6}
# Foliage may spill past the slot width, leaves do not z-fight with neighbours.
const STRETCH={"GondolaSnacksT":1.35,"GondolaCerealT":1.35,"GondolaDrinksT":1.35,"GondolaPantryT":1.35,"GondolaHouseT":1.35,"IceCreamFreezer":1.3,"MarketShelf":1.25,"CheckoutLane":1.2,"HedgeBox":1.6,"BookWallShelf":1.3,"GiftWallShelf":1.3,"CafeWallShelf":1.3,"ToyWallShelf":1.3,"ApplianceWallShelf":1.3,"CosmeticWallShelf":1.3,"ShoeWallShelf":1.3,"BreadWallRack":1.25,"FoodCounter":1.3,"BurgerKitchen":1.25,"TacoKitchen":1.25,"WokKitchen":1.25,"CoffeeBarT":1.25,"DinerBooth":1.2,"CheckoutLaneB":1.2,"GiftWallShelfB":1.3,"GiftWallShelfC":1.3,"BookWallShelfB":1.3,"ToyWallShelfB":1.3,"ShoeWallShelfB":1.3,"CosmeticWallShelfB":1.3,"CafeWallShelfB":1.3,"ApplianceWallShelfB":1.3,"StringLightsT":1.5,"GlassRailingT":1.3,"CarHatchT":1.2,"CarSuvT":1.2}
# Light fixtures: the brightest parts of the texture glow.
const GLOW={"RingLampT":2.2,"RingLampB":2.2,"BusStopT":.5,"IceCreamCartT":.3,"TrackSpotT":1.6,"LedPanelT":1.8,"PendantConeT":1.6,"PendantGlobeT":1.8,"FloorLanternT":1.8,"StringLightsT":2.0,"BollardLightT":1.6,"OutdoorBarT":.6}
# Architecture pieces stretch to fill their box exactly, so panels meet edge to edge.
const FILL=["FrontFoodBayT","FrontFoodDoorT","FrontFoodPostT","FrontCafeBayT","FrontCafeDoorT","FrontCafePostT","FrontSweetBayT","FrontSweetDoorT","FrontSweetPostT","FrontModeBayT","FrontModeDoorT","FrontModePostT","FrontLuxBayT","FrontLuxDoorT","FrontLuxPostT","FrontTechBayT","FrontTechDoorT","FrontTechPostT","FrontKidsBayT","FrontKidsDoorT","FrontKidsPostT","FrontHomeBayT","FrontHomeDoorT","FrontHomePostT","FrontSportBayT","FrontSportDoorT","FrontSportPostT","Shop_0_0T","WallSlatPanelT","SignBoxT","StorefrontPilasterT","MallColumnT","HangingSignT","TravertineWallT","CeramicTileWallT","GreenWallT","FabricWallT","StorefrontNavyT","StorefrontOakT","StorefrontNeonT","StorefrontPastelT"]
# Kit furniture that read too small next to the chunky cast, scaled about its base.
const GROW={"ChairBlack":1.55,"ChairGreen":1.55,"ChairOrange":1.55,"ChairPurple":1.55,"ChairRed":1.55,"ChairWood":1.55,"OutChair":1.5,"Chair0":1.32,"Chair1":1.32,"Chair2":1.32,"Desk0":1.12,"Desk1":1.12,"Stool":1.45,"StoolPurple":1.45,"TableDark":1.4,"TableRound":1.4,"TableSquare":1.4,"TableWhite":1.4,"OutTable":1.38,"CoffeeTable":1.4,"ArmchairGreen":1.3,"ArmchairMustard":1.3,"ArmchairRose":1.3,"Bench":1.15,"Sofa":1.12}
# Seat height of the stock chair: seated guests are lifted by what the chair grew.
const SEAT=.46
const LOOSE=["PottedMonstera","PottedFicus","PlanterBox","FlowerBedRaised","BushRound","HedgeBox","TreeRoundToon","TreePineToon","TreeBlossomToon","TreeAutumnToon","TreeSlimToon","OliveTreePotT","PlanterBenchT","PergolaT"]
var bindings={}
var library=[]
var sources=[]
var tripo_index={}
func setup(models):
	for title in FILES:
		var s=load("res://assets/stock/"+title+".glb").instantiate()
		library.append(s.get_child(0).mesh)
		sources.append("res://assets/stock/"+title)
		s.free()
	for i in FILES.size():models["Studio"+str(i)]=library[i]
	var table={}
	if ResourceLoader.exists(TRIPO_DIR+"map.gd"):
		var map=load(TRIPO_DIR+"map.gd")
		table=map.MAP
		tints=map.TINT
		# Keys that are not in the kit files get an empty box of the target size.
		for key in map.SIZE:
			if not models.has(key):models[key]=frame(map.SIZE[key])
	for key in table:tripo[key]=table[key] if table[key] is Array else [table[key]]
	for key in FIT:
		if models.has(key) and not tripo.has(key):bind(models[key],FIT[key])
	for key in tripo:
		if not models.has(key):continue
		var options=[]
		for stem in tripo[key]:
			if not tripo_index.has(stem):
				if not ResourceLoader.exists(TRIPO_DIR+stem+".glb"):continue
				var s=load(TRIPO_DIR+stem+".glb").instantiate()
				var mi=s.find_children("*","MeshInstance3D",true,false)[0]
				library.append(mi.mesh)
				sources.append(TRIPO_DIR+stem)
				tripo_index[stem]=library.size()-1
				s.free()
			var pair=snug(models[key],tripo_index[stem],TRIPO_TURN.get(stem,-1),stem in LOOSE,STRETCH.get(stem,1.0),LONG.get(stem,1.0),stem in FILL)
			for hue in [0.0]+Array(tints.get(stem,[])):options.append([pair[0],pair[1],hue])
		if options.is_empty():continue
		bindings[models[key]]=[options[0][0],options[0][1]]
		if options.size()>1:variants[models[key]]=options
# Heights of the horizontal boards of the shelf model that replaces `source` at `origin`,
# in the kit model's own space. Products are then stood exactly on the real boards.
var board_cache={}
func boards(source,origin):
	var pair=bindings.get(source)
	var k=pick(source,origin)
	if k>=0:pair=variants[source][k]
	if pair==null:return []
	var key=str(pair[0].get_rid().get_id())+"/"+str(pair[1])
	if board_cache.has(key):return board_cache[key]
	var xf=pair[1]
	var a=source.get_aabb()
	var bins={}
	for surface in pair[0].get_surface_count():
		var arr=pair[0].surface_get_arrays(surface)
		var v=arr[Mesh.ARRAY_VERTEX]
		var idx=arr[Mesh.ARRAY_INDEX]
		var count=idx.size() if idx else v.size()
		for i in range(0,count,3):
			var p0=xf*v[idx[i] if idx else i]
			var p1=xf*v[idx[i+1] if idx else i+1]
			var p2=xf*v[idx[i+2] if idx else i+2]
			var n=(p1-p0).cross(p2-p0)
			var area=n.length()*.5
			if area<1e-6 or absf(n.normalized().y)<.94:continue
			var c=(p0+p1+p2)/3.0
			# Only the inner part of the footprint: ignores side panels and the plinth lip.
			if absf(c.x-a.get_center().x)>a.size.x*.4:continue
			var b=int(round(c.y/.03))
			bins[b]=bins.get(b,0.0)+area
	var need=a.size.x*.8*a.size.z*.25
	var out=[]
	var keys=bins.keys()
	keys.sort()
	for b in keys:
		if bins[b]<need:continue
		var y=b*.03
		if out.size()>0 and y-out.back()<.16:out[-1]=y;continue
		out.append(y)
	board_cache[key]=out
	return out
# Empty placeholder with the footprint of a kit model that only exists as a Tripo model.
func frame(size):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	st.add_vertex(Vector3(-size.x*.5,0,-size.z*.5))
	st.add_vertex(Vector3(size.x*.5,size.y,size.z*.5))
	return st.commit()
# Stable choice of a variant for a placement, the same in every build.
func pick(source,origin):
	if not variants.has(source):return -1
	var q=Vector3i((origin*4.0).round())
	return posmod(q.x*73856093^q.y*19349663^q.z*83492791,variants[source].size())
func snug(source,index,turns,loose=false,stretch=1.0,long=1.0,fill=false):
	# Largest uniform scale that fits width and height, then depth is limited to the
	# slot so nothing pokes into walls or neighbours. Bottom and centre stay aligned.
	var a=source.get_aabb()
	var mesh=library[index]
	var b=mesh.get_aabb()
	var rot=Basis(Vector3.UP,turns*PI*.5)
	var size=(rot*b.size).abs()
	var s=a.size/size
	var fit=minf(s.x,s.y)
	if loose:fit=minf(s.y,minf(s.x,s.z)*1.3)
	var depth=fit if loose else minf(fit*long,s.z)
	# Long fixtures (shelving runs, chest freezers) may widen a little to close gaps.
	var wide=clampf(s.x,fit,fit*stretch) if not loose else fit
	var high=clampf(s.y,fit,fit*1.15) if not loose else fit
	if fill:
		wide=s.x
		high=s.y
		depth=s.z
	var basis=Basis.from_scale(Vector3(wide,high,depth))*rot
	var center=a.get_center()
	center.y=a.position.y+size.y*high*.5
	return [mesh,Transform3D(basis,center-basis*b.get_center())]
func bind(source,index):
	var a=source.get_aabb()
	var mesh=library[index]
	var b=mesh.get_aabb()
	var rot=Basis(Vector3.UP,ROT.get(index,0)*PI*.5)
	var size=(rot*b.size).abs()
	var sizes=a.size/size
	# Keep the original silhouette. Shelves use the width and height budget,
	# tables also have to meet their existing tabletop physics height.
	var fit=minf(sizes.x,sizes.y)
	if index in [19,20,33]:fit=minf(sizes.y,sizes.x*1.25)
	elif index in [50]:fit=sizes.y
	elif index in [30,17,6]:fit=minf(sizes.x*1.24,sizes.y)
	elif index in [8,29,32,14,18,34]:fit=minf(sizes.x*1.06,sizes.y)
	elif index in [0,46,47,38,7,9,25]:fit=minf(fit,sizes.z*1.08)
	var basis=rot.scaled(Vector3.ONE*fit)
	var center=a.get_center()
	center.y=a.position.y+size.y*fit*.5
	bindings[source]=[mesh,Transform3D(basis,center-basis*b.get_center())]
func skin(v,source):
	var k=pick(source,v.position)
	if k>=0:
		var option=variants[source][k]
		v.mesh=option[0]
		v.transform=v.transform*option[1]
		if option[2]!=0.0:v.set_meta("hue",option[2])
	elif bindings.has(source):
		v.mesh=bindings[source][0]
		v.transform=v.transform*bindings[source][1]

var pairs=[]
var reach=24.0
var quality=1:
	set(value):
		quality=value
		for row in pairs:
			var radius=maxf([4.0,7.8,10.4][value],reach)
			row[0].visibility_range_begin=radius
			row[1].visibility_range_end=radius
# Held, worn or carried copies of a kit (hands, hats, bags) get the same Tripo model and paint.
var toy
var held_paint={}
func dress(v,source):
	if not (bindings.has(source) or variants.has(source)) or toy==null:return false
	if variants.has(source):
		v.mesh=variants[source][0][0]
		v.transform=v.transform*variants[source][0][1]
	else:
		v.mesh=bindings[source][0]
		v.transform=v.transform*bindings[source][1]
	var i=library.find(v.mesh)
	if i<0 or not sources[i].begins_with(TRIPO_DIR):return true
	if not held_paint.has(i):
		var mat=toy.duplicate()
		mat.set_shader_parameter("original",load(sources[i]+".png"))
		mat.set_shader_parameter("tripo",true)
		held_paint[i]=mat
	v.material_override=held_paint[i]
	return true
func finish(world):
	toy=world.toy
	var matches={}
	var detail={}
	var paint={}
	for i in library.size():
		matches[library[i].get_aabb()]=i
		var path=sources[i]
		if path.begins_with(TRIPO_DIR):
			var mat=world.toy.duplicate()
			mat.set_shader_parameter("original",load(path+".png"))
			mat.set_shader_parameter("tripo",true)
			if path.get_file() in GLOW:mat.set_shader_parameter("glow",GLOW[path.get_file()])
			paint[i]=mat
			continue
		var fine="res://assets/stock/detail/"+FILES[i]
		if ResourceLoader.exists(fine+".glb"):
			var src=load(fine+".glb").instantiate()
			detail[i]=src.get_child(0).mesh
			src.free()
			path=fine
		if not ResourceLoader.exists(path+".jpg"):continue
		var mat=world.toy.duplicate()
		mat.set_shader_parameter("original",load(path+".jpg"))
		mat.set_shader_parameter("tripo",true)
		paint[i]=mat
	var nodes=world.find_children("*","MeshInstance3D",true,false)+world.find_children("*","MultiMeshInstance3D",true,false)
	for node in nodes:
		var instanced=node is MultiMeshInstance3D
		var mesh=node.multimesh.mesh if instanced else node.mesh
		if not mesh:continue
		var i=matches.get(mesh.get_aabb(),-1)
		if not paint.has(i):continue
		if not detail.has(i):
			var hue=node.get_meta("hue",0.0)
			if hue==0.0:
				node.material_override=paint[i]
				continue
			if not paint.has(Vector2(i,hue)):
				var tinted=paint[i].duplicate()
				tinted.set_shader_parameter("hue",hue)
				paint[Vector2(i,hue)]=tinted
			node.material_override=paint[Vector2(i,hue)]
			continue
		var near
		if instanced:
			near=MultiMeshInstance3D.new()
			near.multimesh=node.multimesh.duplicate()
			near.multimesh.mesh=detail[i]
		else:
			near=MeshInstance3D.new()
			near.mesh=detail[i]
		node.add_child(near)
		near.name="Detaliu"
		near.material_override=paint[i]
		near.cast_shadow=node.cast_shadow
		near.visibility_range_end_margin=.32
		node.visibility_range_begin_margin=.32
		pairs.append([node,near])
	quality=quality
	print("Studio textures ",paint.size()," detailed versions ",detail.size()," LOD pairs ",pairs.size())
