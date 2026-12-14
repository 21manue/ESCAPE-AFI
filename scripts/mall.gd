extends RefCounted
# Build-time layout. Plan X runs from the wide plaza to the narrow east gallery.
# In the played scene that axis is -Z, preserving the original food court.
const H=6.4
const C="fff0cd"
const N="243354"
const A="147587"
const M="23c8b3"
const Y="ffb72e"
const O="e69850"
const R="f34e48"
const PALETTE=["c73237","14786a","67385f","b34523","147587","243354","466499","14786a","c73237","67385f","147587"]
const NORTH=[-31,-18,-7,3,14,25,36,48,63,74,85,96]
const SOUTH=[-31,-18,-8,2,12,22,34,49,59,72,84,96]
const TITLES=[
["JOACĂ JOACĂ","PAS CU PAS","VERDE CRUD","ALBASTRU","CUIB","ORBITA","LUNA PARK","PIAȚA 24","ÎN MIȘCARE","BUCLA","CAPĂT DE LINIE"],
["ATELIER 9","SOLEIL","BOB DE CAFEA","BAGAJ","STUDIO 21","LA RAFT","GALERIA MICĂ","ACASĂ","FIR CU FIR","CULOARE","PANORAMA"],
["TIMP LIBER","CAFEA CU NERVI","BURGER BOMBA","PIZZA PANIC","NOR DE ZAHĂR","TURBO","POLAR","TĂRÂMUL MIC","VÂRFUL","PE ROȚI","DINCOLO"],
["SALUT, MUNTE!","CARTOF SUPREM","PAUZA MARE","CAFEA LA DOI","SUFLEU","PUNCT","PAGINA 7","LA PAS","ECHIPĂ","PĂTRAT","VITRINA MARE"]]
const INNER=[["PIPER","BULE","AZUR"],["CLICK","GOGO","LUMINĂ"],["PIXEL","ZOOM","ȘIC"],["SARE","NORI","FUNDA"]]
# Shop blocks in the middle of the concourse: x from, x to, north face z, south face z, theme row,
# centre of the escalator well (0 = none), closed upper storey over the shops.
# E: ground floor only, in the esplanade, with walkways on both sides to the Carusel hall.
# A: replaces the old atrium void. B: fills the entrance hall void next to the gallery island.
const BLOCKS=[[-15.0,1.0,-5.5,5.5,"E",0.0,false],[14.0,38.0,-6.0,6.0,"A",26.0,true],[72.0,92.0,-6.0,3.8,"B",82.5,true]]
# Half width of an escalator well and the run of its steeper (35°) flight.
const WELL=3.0
const RUN=9.2
var isle=[]
var w
var plan:Node3D
var g:Node3D
var batches={}
var cube
var pillar
var design=preload("res://scripts/atrium.gd").new()
var tile=ShaderMaterial.new()
var glass
var white
var glow
var serial=0
var count=0
var stores=preload("res://scripts/stores.gd")
var kits={}
var reach=76.0
var kit_shadow=false
var panes=[]
# Doorway width and sign band height of the full shop front, as fractions of its width and height.
const FRONT_DOOR=.29
const FRONT_SIGN=.71
# Tripo shop fronts (full beauty front and modular bricks) stay installed but switched off.
const USE_TRIPO_FRONTS=false
# Shop kind -> modular front family (tools/shopfronts.py).
const FAMILY={"burger":"Food","fries":"Food","pizza":"Food","taco":"Food","wok":"Food","grill":"Food","salad":"Food","cafe":"Cafe","bakery":"Cafe","dessert":"Sweet","femme":"Mode","color":"Mode","beauty":"Mode","premium":"Lux","jewelry":"Lux","tech":"Tech","electronics":"Tech","phone":"Tech","toys":"Kids","arcade":"Kids","gifts":"Kids","home":"Home","furniture":"Home","books":"Home","sport":"Sport","sneakers":"Sport","street":"Sport"}
# Lamps and light fittings really light their surroundings: [height in the fitting, colour, energy, range].
const EMIT={"T_RingLamp":[.5,"ffe6c4",2.4,7.5],"T_PendantGlobe":[.2,"ffd9a0",1.4,4.8],"Lamp":[.15,"ffd9a0",1.4,4.8],"T_StringLights":[.3,"ffcf8a",.8,4.2],"T_FloorLantern":[.75,"ffcf8a",1.0,4.0],"T_Bollard":[.8,"ffe2bd",.7,3.6]}
var screens={}
var floor_mats={}
var foliage

func group(title,x=0.0,y=0.0,z=0.0,yaw=0.0):
	flush()
	g=Node3D.new()
	g.name=title
	plan.add_child(g)
	g.position=Vector3(x,y,z)
	g.rotation.y=yaw
	return g
func flush():
	for k in batches:
		var list=batches[k]
		var instance=MultiMeshInstance3D.new()
		instance.name=k
		g.add_child(instance)
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=pillar if k in ["Columns","Bulbs","Display"] else cube
		mm.instance_count=list.size()
		for i in list.size():
			mm.set_instance_transform(i,list[i][0])
			mm.set_instance_color(i,list[i][1])
		instance.multimesh=mm
		if k=="Glass":
			for body in panes:body.set_meta("mm",body.get_path_to(instance))
			panes.clear()
		instance.material_override={"Glass":glass,"Light":glow,"Columns":design.satin,"Display":design.pulse,"Wood":design.oak,"Plaster":design.plaster,"Bulbs":glow,"Tread":design.tread,"Steel":design.steel}.get(k,white)
		if k in ["Glass","Light","Roof","Bulbs","Display","Wood"]:instance.cast_shadow=0
		if k in ["Plaster","Ribs","Columns","Display","Roof","Light","Bulbs"]:instance.layers=3
		if k=="Bulbs":instance.visibility_range_end=68.
	batches.clear()
	for id in kits:
		var source=w.models[id] if id!="Blob" else w.shade(1,1).mesh
		# Split a placement list between the Tripo variants (model and colour) of a kit model.
		# ...and between 16 m cells, so frustum culling, LOD and fading work per area
		# instead of on one buffer that spans the whole concourse.
		var groups={}
		for t in kits[id]:
			var k=maxi(w.collection.pick(source,t.origin),0)
			var cell=Vector2i(floori(t.origin.x/16.0),floori(t.origin.z/16.0))
			var key=[k,cell]
			if not groups.has(key):groups[key]=[]
			groups[key].append(t)
		var big=source.get_aabb().size
		var span=maxf(big.x,maxf(big.y,big.z))*(kits[id][0].basis.get_scale().x if not kits[id].is_empty() else 1.0)
		for key in groups:
			var k=key[0]
			var list=groups[key]
			var inst=MultiMeshInstance3D.new()
			inst.name="Kit_"+id+("" if k==0 else "_"+str(k))
			g.add_child(inst)
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=source
			mm.instance_count=list.size()
			var fit=Transform3D.IDENTITY
			if w.collection.variants.has(source):
				var option=w.collection.variants[source][k]
				mm.mesh=option[0]
				fit=option[1]
				if option[2]!=0.0:inst.set_meta("hue",option[2])
			elif w.collection.bindings.has(source):
				var pair=w.collection.bindings[source]
				mm.mesh=pair[0]
				fit=pair[1]
			for i in list.size():mm.set_instance_transform(i,list[i]*fit)
			inst.multimesh=mm
			if id=="Blob":inst.material_override=w.shadow_mat
			elif id in ["Cascade","TreeRound","TreeAutumn","TreeBlossom","TreePine","TreeTall","Bush","FlowerBush","GrassTuft","Planter","FlowerBed"]:inst.material_override=foliage
			else:inst.material_override=w.toy
			# Every fitting casts a real shadow. Indoor kits carry layer 16, which the sun
			# skips (there is a roof over them): only the lamps around them shade them.
			inst.cast_shadow=0 if id=="Blob" else 1
			if not kit_shadow and id not in ["Ivy","Botanic"]:inst.layers|=16
			# Small things fade out sooner than big ones.
			inst.visibility_range_end=0. if id in ["Cascade","Ivy","Botanic"] else clampf(span*26.0,18.0,reach)
			inst.lod_bias=.52 if id!="Blob" else 1.
			inst.visibility_range_end_margin=4.0
	kits.clear()
func part(p,d,c,k="Structure",b=Basis.IDENTITY):
	if not batches.has(k):batches[k]=[]
	batches[k].append([Transform3D(b.scaled_local(d),p),Color(c).srgb_to_linear()])
func kit(id,p,ang=0.0,sz=1.0,solid=true):
	sz*=w.collection.GROW.get(id,1.0)
	if EMIT.has(id):
		var e=EMIT[id]
		lamp(p+Vector3.UP*w.models[id].get_aabb().end.y*sz*e[0],e[2],e[3],e[1])
	if not kits.has(id):kits[id]=[]
	var rot=Basis(Vector3.UP,ang)
	kits[id].append(Transform3D(rot.scaled(Vector3.ONE*sz),p))
	var a=w.models[id].get_aabb()
	if solid:
		var body=w.solid(g,p+rot*a.get_center()*sz,a.size*sz)
		body.basis=rot
	return a
# A Tripo kit model is installed (not just its empty placeholder box).
func ready(id):
	return w.models.has(id) and w.collection.bindings.has(w.models[id])
func first(ids):
	for id in ids:
		if ready(id):return id
	return ""
# Stretch an architecture kit to an exact box: p is the bottom centre, the front faces +Z turned by ang.
func clad(id,p,size,ang=0.0,solid=false):
	if not kits.has(id):kits[id]=[]
	var fs=w.models[id].get_aabb().size
	var basis=Basis(Vector3.UP,ang)*Basis.from_scale(size/fs)
	kits[id].append(Transform3D(basis,p))
	if solid:w.solid(g,p+Vector3.UP*size.y*.5,size).basis=Basis(Vector3.UP,ang)
# Cover the straight wall a->b (bottom line, either side) with panels about `span` wide,
# their back flush on the wall and their face towards `facing`.
func panel_run(id,a,b,y,h,facing,span=2.6,th=.06):
	var length=Vector2(b.x-a.x,b.z-a.z).length()
	if length<.5:return
	var n=maxi(1,roundi(length/span))
	var dir=(b-a)/length
	dir.y=0
	var ang=atan2(facing.x,facing.z)
	for i in n:
		var c=a.lerp(b,(i+.5)/n)+facing.normalized()*th*.5
		c.y=y
		clad(id,c,Vector3(length/n+.004,h,th),ang)
func blob(p,sx,sz,ang=0.0):
	if not kits.has("Blob"):kits["Blob"]=[]
	kits["Blob"].append(Transform3D(Basis(Vector3.UP,ang).scaled(Vector3(sx,1,sz)),p+Vector3.UP*.016))
# Flat quad overlay for store floors, decks and lawns. Collision comes from the slab below.
func overlay(pts,mat,lift=.012):
	var surf=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	surf.set_normal(Vector3.UP)
	# Godot treats clockwise triangles as front faces: keep the top side visible from above.
	var order=[0,1,2,0,2,3]
	if (pts[1]-pts[0]).cross(pts[2]-pts[0]).y>0:order=[0,2,1,0,3,2]
	for i in order:
		surf.set_uv(Vector2(pts[i].x,pts[i].z))
		surf.add_vertex(pts[i]+Vector3.UP*lift)
	var v=w.mesh(g,surf.commit(),Vector3.ZERO)
	v.material_override=mat
	v.cast_shadow=0
	return v
func floor_material(pattern,a,b,joint,scale=1.0,rough=.62):
	var key=str(pattern)+a+b+joint+str(scale)
	if not floor_mats.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://assets/floor.gdshader")
		var skin="oak" if pattern in [0,6] else ("meadow" if pattern==4 else ("porcelain" if pattern in [1,2] else "plaster"))
		mat.set_shader_parameter("coat",load("res://assets/glaze/"+skin+".png"))
		mat.set_shader_parameter("grain",load("res://assets/glaze/"+skin+"_nr.png"))
		mat.set_shader_parameter("pattern",pattern)
		mat.set_shader_parameter("a",Color(a))
		mat.set_shader_parameter("b",Color(b))
		mat.set_shader_parameter("joint",Color(joint))
		mat.set_shader_parameter("scale",scale)
		mat.set_shader_parameter("rough",rough)
		floor_mats[key]=mat
	return floor_mats[key]
# Animated advertising panel.
func screen(p,size,ang,c1,c2):
	var key=c1+c2
	if not screens.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://assets/screen.gdshader")
		mat.set_shader_parameter("c1",Color(c1))
		mat.set_shader_parameter("c2",Color(c2))
		mat.set_shader_parameter("seed",float(screens.size())*1.7)
		screens[key]=mat
	var q=QuadMesh.new()
	q.size=size
	var v=w.mesh(g,q,p,ang)
	v.material_override=screens[key]
	v.cast_shadow=0
	v.visibility_range_end=45
	part(p+Basis(Vector3.UP,ang)*Vector3(0,0,-.05),Vector3(size.x+.16,size.y+.16,.08),"1d1d22","Structure",Basis(Vector3.UP,ang))
	return v
func occlude(p,d,b=Basis.IDENTITY):
	var v=OccluderInstance3D.new()
	v.occluder=BoxOccluder3D.new()
	v.occluder.size=d*.993
	v.transform=Transform3D(b,p)
	g.add_child(v)
func wall(p,d,c,collide=true,k="Structure",b=Basis.IDENTITY):
	part(p,d,c,k,b)
	if collide:
		var body=w.solid(g,p,d)
		body.basis=b
		# Tall glass is a breakable window: remember which Glass instance it draws.
		if k=="Glass" and d.y>=2.4:
			body.set_meta("pane",batches[k].size()-1)
			body.add_to_group("pane",true)
			panes.append(body)
	if k in ["Structure","Plaster"] and d.y>3.9 and maxf(d.x,d.z)>3:occlude(p,d,b)
func line(a,b,h,t,c,collision=false,k="Structure"):
	var delta=b-a
	var dir=delta.normalized()
	var across=dir.cross(Vector3.UP).normalized()
	var basis=Basis(dir,across.cross(dir),across)
	wall((a+b)*.5,Vector3(delta.length(),h,t),c,collision,k,basis)
func trim(p,d,c,r=.085):
	var v=w.box(g,p,d,c,r)
	v.visibility_range_end=92.0
	v.visibility_range_end_margin=3.0
func lettering(p,txt,size,col=C,ang=0.0,limit=56):
	var label=w.label(g,p,txt,size,col,3)
	label.rotation.y=ang
	label.visibility_range_end=maxf(90.,limit) if size>.23 else limit
	label.visibility_range_end_margin=2
	return label
func prop(id,x,z,ang=0.0,sz=1.0,y=0.0,solid=true):
	sz*=w.collection.GROW.get(id,1.0)
	var a=w.models[id].get_aabb()
	var v=w.mesh(g,w.models[id],Vector3(x,y,z),ang,sz)
	v.material_override=w.toy
	v.visibility_range_end=0 if sz>=.7 else 62
	v.lod_bias=.53
	v.visibility_range_end_margin=2
	if solid:
		# Visual pivots and nonuniform fitting must never scale a physics body.
		var rot=Basis(Vector3.UP,ang)
		var p=Vector3(x,y,z)+rot*a.get_center()*sz
		var body=w.solid(g,p,a.size*sz)
		body.basis=rot
		w.enlist(id,v,[body])
	else:w.enlist(id,v)
	return v
func lamp(p,en=3.0,r=8.0,c="ffe8c8",cast=false):
	w.lamp(g.to_global(p),c,en,r,cast)
	var l=w.lights.back()
	l.distance_fade_enabled=true
	l.distance_fade_begin=13
	l.distance_fade_length=13

func spot(p,dir,en=4.0,r=6.0,c="ffe8c8",ang=48.0,cast=false):
	w.spot(g.to_global(p),g.global_basis*dir,c,en,r,ang,cast)

# Quadrilateral slabs run right up to oblique shop fronts, with matching convex solids.
func slab(points,top,roof=false,mat=null):
	var depth=.38 if not roof else .26
	var vectors=PackedVector3Array()
	for pt in points:
		vectors.append(Vector3(pt.x,top,pt.y))
	for i in 4:vectors.append(vectors[i]-Vector3.UP*depth)
	var surf=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for quad in [[0,1,2,3],[7,6,5,4],[4,5,1,0],[5,6,2,1],[6,7,3,2],[7,4,0,3]]:
		for i in [0,1,2,0,2,3]:surf.add_vertex(vectors[quad[i]])
	surf.generate_normals()
	var obj=w.mesh(g,surf.commit(),Vector3.ZERO)
	obj.material_override=mat if mat else (design.slats if roof else tile)
	obj.cast_shadow=1
	obj.layers=3
	if not roof and top==0:
		var under=SurfaceTool.new()
		under.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in [7,6,5,7,5,4]:under.add_vertex(vectors[j]-Vector3.UP*.009)
		under.generate_normals()
		var ceil_mesh=w.mesh(g,under.commit(),Vector3.ZERO)
		ceil_mesh.material_override=design.slats
		ceil_mesh.cast_shadow=0
		var left=maxf(vectors[0].x,vectors[3].x)
		var right=minf(vectors[1].x,vectors[2].x)
		# Store slabs are wound in the opposite Z direction to the gallery.
		var a=maxf(vectors[0].z,vectors[1].z)
		var b=minf(vectors[2].z,vectors[3].z)
		var front=a if a<b else maxf(vectors[2].z,vectors[3].z)
		var back=b if a<b else minf(vectors[0].z,vectors[1].z)
		if right>left and back>front:
			occlude(Vector3((left+right)*.5,-.19,(front+back)*.5),Vector3(right-left,.33,back-front))
	var body=StaticBody3D.new()
	g.add_child(body)
	var col=CollisionShape3D.new()
	col.shape=ConvexPolygonShape3D.new()
	col.shape.points=vectors
	col.shape.margin=.002
	body.add_child(col)
func rect(x1,x2,z1,z2,y):
	var d=Vector3(x2-x1,.38,z2-z1)
	var p=Vector3((x1+x2)*.5,y-.19,(z1+z2)*.5)
	var f=w.box(g,p,d,C,.036,true)
	f.material_override=tile
	f.cast_shadow=1
	f.layers=3
	if y==0:
		part(p-Vector3.UP*.195,Vector3(d.x,.027,d.z),C,"Roof")
		occlude(p,d)
func edge(x,s):
	if x< -18:return s*(10.0+7*(x+31)/13.0)
	return -17.0+maxf(0,x-48)*5.0/48 if s<0 else 17.0-maxf(0,x-34)*7.5/62
func floorplan():
	group("Galerii")
	# Ground floor and the continuous side promenades on both storeys.
	for span in [[-31,-18],[-18,34],[34,48],[48,96]]:
		var a=span[0]
		var b=span[1]
		for s in [-1,1]:
			var u=edge(a,s)
			var v=edge(b,s)
			var inside=9*s
			var poly=[Vector2(a,inside),Vector2(b,inside),Vector2(b,v),Vector2(a,u)]
			if s<0:poly.reverse()
			for y in [-H,0]:slab(poly,y)
	rect(-31,96,-9,9,-H)
	# The upper floor is continuous: only the escalator wells stay open.
	var x0=-31.0
	for b in BLOCKS:
		if b[5]==0.0:continue
		var zt=well_top(b)
		rect(x0,b[5]-WELL,-9,9,0)
		rect(b[5]-WELL,b[5]+WELL,-9,zt,0)
		rect(b[5]-WELL,b[5]+WELL,zt+RUN,9,0)
		x0=b[5]+WELL
	rect(x0,96,-9,9,0)
	for y in [0,-H]:
		for s in [-1,1]:
			for t in [[-31,-18],[-18,34],[34,48],[48,96]]:
				var a=t[0]
				var b=t[1]
				for n in [0,1]:
					var dz=s*(1.55+n*.19)
					line(Vector3(a,y+.007,edge(a,s)-dz),Vector3(b,y+.007,edge(b,s)-dz),.012,.135 if n==0 else .058,A if n==0 else Y)

func room(a,b,s,y,idx,row,island=false,depth=0.0):
	var z0=edge(a,s) if not island else (5.9-(a-45)*.078 if s<0 else -6.0)
	var z1=edge(b,s) if not island else (5.9-(b-45)*.078 if s<0 else -6.0)
	if island and not isle.is_empty():
		z0=isle[1] if s<0 else isle[0]
		z1=z0
	var angle=-atan2(z1-z0,b-a)+(PI if s>0 else 0)
	var width=Vector2(b-a,z1-z0).length()
	var d=absf(z0+z1)*.5*absf(cos(angle)) if island else [11.0,13.4,10.4,12.7,10.5,15.2,12.8,16.3,11.0,12.5,17.4][idx if s<0 else 10-idx]
	if depth>0:d=depth
	elif not island and idx in [4,5,6,7,8] and a>=14:d+=1.55
	var drift=d*tan(angle)
	var place=Vector3((a+b)*.5,y,(z0+z1)*.5)
	var th=stores.theme(row,idx,island)
	var title=th[0]
	var kind=th[1]
	var level="P" if y<0 else "E"
	count+=1
	group(level+str(count)+"_"+title.replace(" ","_").replace("&","Si"),place.x,y,place.z,angle)
	var color=th[2]
	var accent=th[3]
	var restaurant=kind in stores.FOOD
	var gate=kind=="gate"
	var gap=minf(5.4,width*.46)
	if kind=="hyper":gap=7.2
	if gate:gap=width-2.4
	# Full Tripo shop front (frame with open window holes and a doorway): the walk-in gap
	# matches its doorway and the breakable glass sits inside its window holes.
	# Disabled: the user prefers the original pilaster-and-glass fronts.
	var front=""
	if USE_TRIPO_FRONTS and kind=="beauty" and not island and ready("T_FrontBeauty"):front="T_FrontBeauty"
	if front!="":gap=clampf(width*FRONT_DOOR,2.4,3.6)
	# Otherwise the front is assembled from its style family's Tripo bricks.
	var fam=FAMILY.get(kind,"")
	var bay="T_%sBay"%fam
	var modular=USE_TRIPO_FRONTS and front=="" and fam!="" and not gate and ready(bay)
	var side=(width-gap)*.5
	var e=width*.5
	var roof=6.22 if y==0 else H-.38
	var light=Color(color).get_luminance()>.72
	g.set_meta("entrance",Vector3(0,0,1.9))
	g.set_meta("store",title)
	g.set_meta("depth",d)
	g.set_meta("width",width)
	# Zarva spans both storeys: its upper sales floor has a well for the inner escalator.
	var flagship=title=="ZARVA" and not island
	var esc={}
	if flagship:
		var sgn=1.0 if drift>=0 else -1.0
		esc={"sgn":sgn,"xc":sgn*(e-3.25),"dt":1.7,"db":1.7+RUN}
	if not island:
		var poly=[Vector2(-e+drift,-d),Vector2(e+drift,-d),Vector2(e,0),Vector2(-e,0)]
		if flagship and y==0:
			var P=func(x,dep):return Vector2(x+drift*dep/d,-dep)
			var Q=func(x,dep):return Vector2(x,-dep)
			var lo=esc.xc-WELL
			var hi=esc.xc+WELL
			slab([P.call(-e,esc.dt),P.call(e,esc.dt),P.call(e,0),P.call(-e,0)],0)
			slab([P.call(-e,d),P.call(e,d),P.call(e,esc.db),P.call(-e,esc.db)],0)
			slab([P.call(-e,esc.db),Q.call(lo,esc.db),Q.call(lo,esc.dt),P.call(-e,esc.dt)],0)
			slab([Q.call(hi,esc.db),P.call(e,esc.db),P.call(e,esc.dt),Q.call(hi,esc.dt)],0)
		else:slab(poly,0)
		if y==0:slab(poly,roof+.24,true)
	# Partition walls. Entrances are empty physical gaps between full-height shop windows.
	for t in [-1,1]:
		var i=t*(e-.094)
		line(Vector3(i,roof*.5,0),Vector3(i+drift,roof*.5,-d),roof,.188,C,true,"Plaster")
		var xx=t*(e-side*.5)
		for h in [.154,roof-.18]:
			line(Vector3(i-t*.104,h,-.38),Vector3(i+drift-t*.104,h,-d+.18),.27,.14,"dab390" if h<1.0 else "ffe8cf",false,"Wood")
		wall(Vector3(xx,2,-.38),Vector3(side,4,.09),"8ddced",true,"Glass")
		if front!="":continue
		if modular:
			var post="T_%sPost"%fam
			var inner=gap*.5+(.45 if ready("T_%sDoor"%fam) else .0)
			var outer=e-(.42 if ready(post) else .0)
			var n=maxi(1,roundi((outer-inner)/2.7))
			var bw=(outer-inner)/n
			for k in n:clad(bay,Vector3(t*(inner+bw*(k+.5)),0,-.38),Vector3(bw+.03,4.12,.5))
			if ready(post):clad(post,Vector3(t*(e-.21),0,-.3),Vector3(.44,4.6,.62))
			continue
		part(Vector3(xx,.14,-.38),Vector3(side,.28,.28),N if not light else "3b3e48")
		part(Vector3(xx,.28,-.257),Vector3(side,.044,.061),accent if not light else color)
		for j in [gap*.5,e-side*.5,e-.17]:
			part(Vector3(t*j,2.1,-.38),Vector3(.09,4.2,.17),N)
		if ready("T_Pilaster"):
			clad("T_Pilaster",Vector3(t*(e-.275),0,-.09),Vector3(.62,4.44,.85))
			if not gate:clad("T_Pilaster",Vector3(t*(gap*.5+.12),0,-.29),Vector3(.3,3.94,.55))
		else:
			part(Vector3(t*(e-.275),2.22,-.09),Vector3(.53,4.44,.85),color if not light else "dfe3e8")
			part(Vector3(t*(e-.275),2.24,.35),Vector3(.124,3.95,.064),"ffdfac","Light")
			part(Vector3(t*(gap*.5+.095),1.97,-.29),Vector3(.213,3.94,.55),color if not light else "dfe3e8")
		part(Vector3(xx,3.72,-.38),Vector3(side,.12,.19),N)
		if gate:
			# Glass sliding leaves parked open beside the terrace lobby portal.
			part(Vector3(t*(gap*.5-.75),2.0,-.25),Vector3(1.5,3.9,.05),"8ddced","Glass")
	if modular and ready("T_%sDoor"%fam):
		clad("T_%sDoor"%fam,Vector3(0,0,-.38),Vector3(gap+.92,4.12,.5))
	if gate:
		# Glazed rear wall with a wide open door onto the roof terrace.
		var door=4.8
		var pane=(width-door)*.5
		for t in [-1,1]:
			var cx=drift+t*(door*.5+pane*.5)
			wall(Vector3(cx,2.1,-d+.1),Vector3(pane,4.2,.12),"8ddced",true,"Glass")
			for k in 3:part(Vector3(drift+t*(door*.5+k*pane*.5),2.1,-d+.1),Vector3(.1,4.2,.2),N)
			part(Vector3(drift+t*(door*.5+.85),2.0,-d+.32),Vector3(1.6,3.9,.05),"8ddced","Glass")
		wall(Vector3(drift,(roof+4.2)*.5,-d+.1),Vector3(width,roof-4.2,.2),C)
		part(Vector3(drift,4.22,-d+.1),Vector3(width,.14,.26),N)
		part(Vector3(drift,4.0,-d-1.3),Vector3(door+2.6,.2,2.6),C)
		part(Vector3(drift,3.89,-d-1.3),Vector3(door+2.2,.03,2.2),"fff0cd","Light")
		for t in [-1,1]:part(Vector3(drift+t*(door*.5+1.1),1.95,-d-2.4),Vector3(.16,3.9,.16),N,"Columns")
	else:
		wall(Vector3(drift,roof*.5,-d+.106),Vector3(width,roof,.204),color if not light else "e6e8eb",true,"Plaster")
	# No sign panel: the shop name stands straight on the wall above the entrance.
	if front!="":
		clad(front,Vector3(0,0,-.15),Vector3(width-.02,roof,.5))
		w.solid(g,Vector3(0,(roof+3.99)*.5,0),Vector3(width,roof-3.99,.53))
	else:
		wall(Vector3(0,(roof+3.99)*.5,0),Vector3(width,roof-3.99,.53),C)
		part(Vector3(0,roof-.19,.18),Vector3(width-.04,.32,.72),"ffead9")
		part(Vector3(0,3.95,-.095),Vector3(width-.39,.18,1.18),"ffead9")
		for k in 6:
			part(Vector3(width*(k-2.5)/6.,3.84,.22),Vector3(.235,.08,.235),"ffe1a3","Bulbs")
	if not island and not restaurant and not gate:
		if w.models.has("T_RingLamp"):kit("T_RingLamp",Vector3(0,roof-2.5,-d*.35),0.,1.,false)
		else:
			design.ring(Vector3(0,roof-.96,-d*.35),1.22)
			for t in [-1,1]:
				var p=Vector3(t*1.22,roof-.47,-d*.35)
				part(p,Vector3(.035,.94,.035),N,"Columns")

	var size=minf(.68 if kind!="hyper" else 1.05,width*1.08/title.length())
	var ink_c=accent if Color(color).get_luminance()>.6 else color
	if Color(ink_c).get_luminance()>.62:ink_c="2b2b31"
	if front!="":design.letters(Vector3(0,roof*FRONT_SIGN,.14),title,width*.62,.7,0.,false,ink_c)
	else:design.letters(Vector3(0,4.9,.3),title,width*.806,.814,0.,false,ink_c)
	if restaurant:
		for j in 17:
			part(Vector3((j-8)*(width-.53)/17,3.92,.454),Vector3((width-.53)/17,.195,.84),accent if j%2==0 else C,"Structure",Basis(Vector3.RIGHT,.15))
	for t in [-1,1]:
		for j in ([.3,.68] if not island else [.51]):
			if w.models.has("T_LedPanel"):kit("T_LedPanel",Vector3(drift*j+t*e*.45,roof-.82,-d*j),0.,1.,false)
			else:part(Vector3(drift*j+t*e*.45,roof-.15,-d*j),Vector3(2.42,.12,.39),"ffe8c8","Light")
	stores.new().furnish(self,th,{"e":e,"d":d,"drift":drift,"gap":gap,"roof":roof,"island":island,"width":width})
	if not island and not gate:facade(drift,width,d,roof,y)
	if flagship:
		# Clear the fittings out of the escalator's path on both storeys, then rail the well
		# and run the flight from the upper floor down towards the back of the shop.
		clear_zone(esc.xc-3.7,esc.xc+3.7,-(esc.db+1.3),-.6)
		if y==0:
			var sgn=esc.sgn
			var xc=esc.xc
			rail(Vector3(xc-sgn*WELL,0,-esc.dt),Vector3(xc-sgn*WELL,0,-esc.db))
			rail(Vector3(xc-WELL,0,-esc.db),Vector3(xc+WELL,0,-esc.db))
			rail(Vector3(xc+sgn*WELL,0,-esc.dt-.4),Vector3(xc+sgn*WELL,0,-esc.db))
			var top=g.transform*Vector3(xc,0,-esc.dt)
			flight("Rulante_Zarva",top.x,top.z,g.rotation.y+PI*.5,true,RUN)
# Remove what the furnishing put inside a local rectangle of the current shop: kit models,
# props, bodies and loose wares, plus the browse, staff and seat spots there.
func clear_zone(x0,x1,z0,z1):
	var inside=func(p:Vector3):return p.x>x0 and p.x<x1 and p.z>z0 and p.z<z1
	for id in kits.keys():
		kits[id]=kits[id].filter(func(t):return not inside.call(t.origin))
		if kits[id].is_empty():kits.erase(id)
	for c in g.get_children():
		if (c is StaticBody3D or c is MeshInstance3D) and c.position!=Vector3.ZERO and inside.call(c.position):
			c.free()
	for o in w.props.duplicate():
		if not is_instance_valid(o):continue
		var q=g.to_local(o.position)
		if inside.call(q) and absf(q.y)<4.5:
			w.props.erase(o)
			if o.shade and is_instance_valid(o.shade):o.shade.free()
			o.free()
	for key in ["browse","staff","seats"]:
		if not g.has_meta(key):continue
		var keep=[]
		for item in g.get_meta(key):
			var p=item if item is Vector3 else item[0]
			if not inside.call(p):keep.append(item)
		g.set_meta(key,keep)
# Exterior skin on the outer wall: pale panels, vertical fins, a glazed band and a cornice.
func facade(x,width,d,roof,y):
	var bz=-d-.06
	var low=-.42 if y==0 else 0.0
	part(Vector3(x,(roof+low)*.5,bz),Vector3(width+.04,roof-low,.1),"f2ece1")
	# Street side: Tripo shop facades (window, door, blank sign band), one or two per unit.
	var styles=["T_FrontNavy","T_FrontOak","T_FrontNeon","T_FrontPastel"]
	var ready_styles=styles.filter(func(id):return ready(id))
	if not ready_styles.is_empty():
		var fronts=1 if width<11 else 2
		var tall=minf(roof-low-.5,5.2)
		for k in fronts:
			var id=ready_styles[(count*3+k+int(absf(x)))%ready_styles.size()]
			var cx=x-width*.5+(k+.5)*width/fronts
			clad(id,Vector3(cx,low,bz-.22),Vector3(width/fronts-.12,tall,.55),PI)
		if y==0:
			part(Vector3(x,roof+.44,bz-.04),Vector3(width+.1,.42,.26),"f2ece1")
			part(Vector3(x,roof+.27,bz-.15),Vector3(width+.1,.08,.1),"ffb72e")
		return
	var n=maxi(2,int(width/2.7))
	for k in n+1:
		part(Vector3(x-width*.5+k*width/n,(roof+low)*.5,bz-.1),Vector3(.2,roof-low,.16),"e4d9c6")
	part(Vector3(x,roof*.56,bz-.05),Vector3(width-.3,1.5,.06),"a9d6e6")
	part(Vector3(x,roof*.56+.8,bz-.12),Vector3(width,.12,.2),"147587")
	if y<0:
		part(Vector3(x,.32,bz-.07),Vector3(width+.06,.64,.16),"b9b3a8")
	else:
		part(Vector3(x,roof+.44,bz-.04),Vector3(width+.1,.42,.26),"f2ece1")
		part(Vector3(x,roof+.27,bz-.15),Vector3(width+.1,.08,.1),"ffb72e")
func retail():
	for row in 4:
		var side=-1 if row%2==0 else 1
		var y=-H if row<2 else 0.0
		var cuts=NORTH if side<0 else SOUTH
		for i in cuts.size()-1:
			# Merged ground floor units: the hypermarket and the furniture showroom.
			if row==0 and i in [2,3,8]:continue
			# Zarva: one flagship over two storeys at the entrance end of the south side.
			if row in [1,3] and i==10:continue
			var a=cuts[i]
			var b=cuts[i+1]
			var dep=0.0
			if row==0 and i==1:
				b=cuts[4]
				dep=24.0
			elif row==0 and i==7:
				b=cuts[9]
				dep=16.3
			elif row in [1,3] and i==9:b=cuts[11]
			elif row==2 and i in [1,3]:dep=10.4
			elif row==2 and i==8:dep=16.3
			room(a,b,side,y,i,row,false,dep)
		# Short ground-floor arcade. Above it the shop row bridges both halves.
		var bays=[[45,52],[56,64],[64,72]] if y<0 else [[45,54],[54,63],[63,72]]
		for i in 3:room(bays[i][0],bays[i][1],side,y,i,row,true)
	blocks()
	hyper_annex()
	# Cap the central shopping island and close the ceiling above it.
	group("Pasaj_Transversal",54,-H,0)
	for t in [-1,1]:
		part(Vector3(t*1.93,2.95,-.37),Vector3(.14,5.91,11.02),C)
		part(Vector3(t*1.86,.39,-.37),Vector3(.079,.78,11.02),A)
		part(Vector3(t*1.845,.83,-.37),Vector3(.084,.083,11.02),Y)
		part(Vector3(t*1.84,4.27,-.37),Vector3(.102,.12,11.02),Y,"Light")
		var pos=5.1 if t>0 else -5.95
		wall(Vector3(0,5.04,pos),Vector3(4.08,1.94,.37),A)
		part(Vector3(0,4.09,pos),Vector3(4.08,.12,.43),Y)
		lettering(Vector3(0,4.96,pos+t*.21),"PASAJ",.455,C,0 if t>0 else PI)
		part(Vector3(0,5.9,t*2.7),Vector3(2.62,.12,.39),C,"Light")
	lamp(Vector3(0,4,0),3.7,6)
	group("Insula")
	part(Vector3(58.5,6.35,0),Vector3(27,.25,12.2),C,"Roof")
	for y in [-H,0]:
		for t in [-1,1]:
			var x=58.5+t*13.5
			var width=11.9-(x-45)*.078
			var z=width*.5-6
			wall(Vector3(x,y+3,z),Vector3(.23,6,width),A)
			var skin=first(["T_WallTravertine","T_WallSlats"])
			if skin!="":
				var face=Vector3(t,0,0)
				panel_run(skin,Vector3(x+t*.115,0,z-width*.5+.5),Vector3(x+t*.115,0,z+width*.5-.5),y+.3,5.4,face,2.7,.08)
			else:
				for k in range(-13,14):
					part(Vector3(x+t*.168,y+2.86,z+k*width/28),Vector3(.18,5.72,.085),O)
			for i in [-1,1]:
				if ready("T_Pilaster"):clad("T_Pilaster",Vector3(x+t*.19,y,z+i*(width*.5-.25)),Vector3(.47,6,.36),t*PI*.5)
				else:part(Vector3(x+t*.19,y+3,z+i*(width*.5-.25)),Vector3(.31,6,.47),C,"Columns")
			if skin=="":
				trim(Vector3(x+t*.254,y+3.5,z),Vector3(.26,1.68,width-.66),N,.11)
				part(Vector3(x+t*.26,y+2.63,z),Vector3(.31,.083,width-.73),Y,"Light")
			# The east end now continues into block B.
			if t>0:continue
			prop("Bench",x+t*.924,z,t*PI*.5,1.1,y)
			lettering(Vector3(x+t*(.414 if skin=="" else .225),y+3.56,z),"GALERIA   /   "+("01" if y==0 else "00"),.53,C if skin=="" else N,t*PI*.5)
			for i in [-1,1]:prop("Plant",x+t*.87,z+i*2.5,0,1.17,y)

func in_block(x,z,margin=0.0):
	for b in BLOCKS:
		if x>b[0]-margin and x<b[1]+margin and z>b[2]-margin and z<b[3]+margin:return true
	return false
# Shop blocks in the concourse: walk-in shops back to back on the ground floor, split by the
# escalator passage; upstairs the block continues as a closed showcase volume.
func blocks():
	for b in BLOCKS:
		var halves=[[b[0],b[1]]]
		if b[5]!=0.0:halves=[[b[0],b[5]-WELL-.4],[b[5]+WELL+.4,b[1]]]
		elif b[1]-b[0]>12:halves=[[b[0],(b[0]+b[1])*.5],[(b[0]+b[1])*.5,b[1]]]
		isle=[b[2],b[3]]
		for s in [-1,1]:
			for i in halves.size():
				room(halves[i][0],halves[i][1],s,-H,i,b[4]+("0" if s<0 else "1"),true,(b[3]-b[2])*.5)
		isle=[]
		group("Bloc_"+b[4]+"_Capete",0,-H,0)
		var ends=[b[0],b[1]]
		if b[5]!=0.0:ends+=[b[5]-WELL-.4,b[5]+WELL+.4]
		for i in ends.size():
			var x=ends[i]
			# Outer ends face away from the block, the ends on the escalator passage face into it.
			var t=(-1.0 if i%2==0 else 1.0)*(1.0 if i<2 else -1.0)
			if b[4]=="B" and i==0:continue
			block_end(x,t,b[2],b[3],i<2)
		if b[6]:
			if b[5]!=0.0:
				closed_block(b[0],b[5]-WELL-.2,b[2],b[3],b[4]=="B")
				closed_block(b[5]+WELL+.2,b[1],b[2],b[3],false)
			else:closed_block(b[0],b[1],b[2],b[3],false)
# Dressed end wall of a block: cladding, a lit band, benches and plants where people pass.
func block_end(x,t,zn,zs,outer):
	var width=zs-zn
	var z=(zn+zs)*.5
	var skin=first(["T_WallSlats","T_WallTravertine"])
	if skin!="":
		panel_run(skin,Vector3(x+t*.11,0,zn+.4),Vector3(x+t*.11,0,zs-.4),.3,5.4,Vector3(t,0,0),2.7,.08)
	else:
		for k in range(int(width*2)):
			part(Vector3(x+t*.16,2.86,zn+(k+.5)*.5),Vector3(.16,5.72,.085),O)
	for i in [-1,1]:
		if ready("T_Pilaster"):clad("T_Pilaster",Vector3(x+t*.19,0,z+i*(width*.5-.25)),Vector3(.47,6,.36),t*PI*.5)
		else:part(Vector3(x+t*.19,3,z+i*(width*.5-.25)),Vector3(.31,6,.47),C,"Columns")
	part(Vector3(x+t*.26,4.4,z),Vector3(.12,.16,width-.8),Y,"Light")
	if outer:
		prop("Bench",x+t*.95,z,t*PI*.5,1.0)
		for i in [-1,1]:prop("Plant",x+t*.9,z+i*(width*.5-1.2),0,1.15)
# Upper storey of a block: a closed volume dressed as lit showcases you can look into.
func closed_block(x1,x2,zn,zs,joined):
	var cx=(x1+x2)*.5
	var cz=(zn+zs)*.5
	var lx=x2-x1
	group("Vitrine_"+str(serial),cx,0,cz)
	serial+=1
	var hz=(zs-zn)*.5
	var top=4.7
	wall(Vector3(0,top*.5,0),Vector3(lx,top,(hz-.85)*2),C,true,"Plaster")
	var colors=["ff5c9e","23c8b3","ffb51b","3878bc","e84a3a","8f5ad8"]
	var wares=["Vase","Teddy","Sneaker","TableLamp","Pillow","Headphones","ToyCar","Coat"]
	for side in [-1,1]:
		var fz=side*(hz-.06)
		var rot=0.0 if side>0 else PI
		var n=maxi(1,roundi(lx/3.6))
		var bay=lx/n
		for k in n:
			var bx=-lx*.5+(k+.5)*bay
			var c=colors[(serial+k*2+(1 if side>0 else 0))%colors.size()]
			# Back panel in the shop colour, a lit plinth with wares and the glass in front.
			part(Vector3(bx,1.75,side*(hz-.84)),Vector3(bay-.3,3.3,.06),c,"Plaster")
			part(Vector3(bx,.32,side*(hz-.5)),Vector3(bay-.4,.64,.62),"fff4e6")
			part(Vector3(bx,.66,side*(hz-.5)),Vector3(bay-.46,.04,.56),"fff0cd","Light")
			for j in 2:
				var id=wares[(k*2+j+serial+(3 if side>0 else 0))%wares.size()]
				if w.models.has(id):
					var a=w.models[id].get_aabb()
					var sz=clampf(.62/maxf(a.size.y,maxf(a.size.x,a.size.z)),.3,2.4)
					kit(id,Vector3(bx+(j-.5)*bay*.42,.68-a.position.y*sz,side*(hz-.5)),rot,sz,false)
			wall(Vector3(bx,1.65,fz),Vector3(bay-.12,3.3,.08),"8ddced",true,"Glass")
			part(Vector3(bx-bay*.5,2.35,fz),Vector3(.14,4.7,.2),N)
			part(Vector3(bx,3.42,side*(hz-.4)),Vector3(bay-.1,.06,.7),"ffe8c8","Light")
		part(Vector3(lx*.5,2.35,side*(hz-.06)),Vector3(.14,4.7,.2),N)
		part(Vector3(0,4.05,side*(hz-.1)),Vector3(lx+.04,1.3,.2),C)
		part(Vector3(0,3.45,side*(hz-.02)),Vector3(lx+.06,.1,.12),Y)
		for k in int(lx/1.4):
			part(Vector3(-lx*.5+(k+.5)*lx/int(lx/1.4),3.62,side*(hz+.06)),Vector3(.2,.07,.2),"ffe1a3","Bulbs")
	# End faces: cladding and a planted ledge.
	for t in [-1,1]:
		if joined and t<0:continue
		var skin=first(["T_WallSlats","T_WallTravertine"])
		if skin!="":panel_run(skin,Vector3(t*lx*.5+t*.05,0,-hz+.3),Vector3(t*lx*.5+t*.05,0,hz-.3),.2,4.4,Vector3(t,0,0),2.7,.08)
		else:part(Vector3(t*(lx*.5+.04),2.35,0),Vector3(.08,4.6,hz*2-.2),O)
		part(Vector3(t*(lx*.5+.1),.4,0),Vector3(.2,.8,hz*2-.6),A)
	part(Vector3(0,top+.08,0),Vector3(lx+.1,.16,hz*2+.1),N)
	for k in maxi(1,int(lx/3.0)):
		var px=-lx*.5+(k+.5)*lx/maxi(1,int(lx/3.0))
		if w.models.has("Planter"):kit("Planter",Vector3(px,top+.16,0),0.,1.0,false)
	for side in [-1,1]:
		for k in 2:prop("Bench",(k-.5)*lx*.5,side*(hz+1.1),0 if side>0 else PI,1.0)
	lamp(Vector3(0,3.2,hz+1.6),2.6,7.5,"ffe6c4")
	lamp(Vector3(0,3.2,-hz-1.6),2.6,7.5,"ffe6c4")
# Carusel hypermarket: a new hall under the Tâmpa terrace, behind the rest zone. The mall's
# west glass wall gets a wide portal into it on the ground floor.
func hyper_annex():
	var e=21.6
	var d=13.9
	var th=["CARUSEL","hyper","2b4fa3","e84a3a"]
	count+=1
	group("P"+str(count)+"_CARUSEL",-31.3,-H,0,PI*.5)
	g.set_meta("entrance",Vector3(0,0,1.9))
	g.set_meta("store","CARUSEL")
	g.set_meta("depth",d)
	g.set_meta("width",2*e)
	var roof=6.02
	slab([Vector2(-e,-d),Vector2(e,-d),Vector2(e,0),Vector2(-e,0)],0)
	wall(Vector3(0,roof*.5,-d+.1),Vector3(2*e,roof,.2),"f2ece1",true,"Plaster")
	for t in [-1,1]:
		wall(Vector3(t*(e-.1),roof*.5,-d*.5),Vector3(.2,roof,d),"f2ece1",true,"Plaster")
		# Front wall behind the end shops; the middle is the mall's glass wall and portal.
		wall(Vector3(t*(e+10.0)*.5,roof*.5,-.12),Vector3(e-10.0,roof,.2),"f2ece1",true,"Plaster")
	stores.new().furnish(self,th,{"e":e,"d":d,"drift":0.0,"gap":9.0,"roof":roof,"island":false,"width":2*e})
	# Street faces: blue band, red stripe, glazing and the name on the west and north walls.
	part(Vector3(0,3.4,-d-.08),Vector3(2*e+.3,1.9,.14),"2b4fa3")
	part(Vector3(0,2.36,-d-.1),Vector3(2*e+.3,.16,.16),"e84a3a")
	part(Vector3(0,1.1,-d-.06),Vector3(2*e-.6,1.6,.08),"9fd8ea","Glass")
	lettering(Vector3(0,3.4,-d-.2),"CARUSEL",1.25,"fff6ce",PI,150)
	for t in [-1,1]:
		part(Vector3(t*(e+.08),3.4,-d*.5),Vector3(.14,1.9,d+.2),"2b4fa3")
		part(Vector3(t*(e+.1),2.36,-d*.5),Vector3(.16,.16,d+.2),"e84a3a")
		lettering(Vector3(t*(e+.2),3.4,-d*.5),"CARUSEL",.9,"fff6ce",t*PI*.5,120)
	# Big portal sign on the mall side, over the entrance.
	part(Vector3(0,5.0,.62),Vector3(10.6,1.3,.24),"2b4fa3")
	part(Vector3(0,4.3,.66),Vector3(10.6,.12,.26),"e84a3a")
	lettering(Vector3(0,5.0,.76),"CARUSEL",.82,"fff6ce",0.0,110)

func rail(a,b):
	var size=a.distance_to(b)
	if size<.01:return
	var up=Vector3.UP
	line(a+up*.552,b+up*.552,1.14,.135,"91dce7",true,"Glass")
	line(a+up*.092,b+up*.092,.18,.18,"384265")
	line(a+up*1.17,b+up*1.17,.166,.212,"ae6447",false,"Wood")
	line(a+up*1.074,b+up*1.074,.042,.149,Y)
	var n=ceili(size/2.42)
	for j in n+1:part(a.lerp(b,float(j)/n)+up*.57,Vector3(.056,1.14,.056),N)
func opening(x1,x2,z1,z2,gaps):
	var corners=[Vector3(x1,0,z1),Vector3(x2,0,z1),Vector3(x2,0,z2),Vector3(x1,0,z2)]
	for i in 4:
		var a=corners[i]
		var b=corners[(i+1)%4]
		var vec=a.direction_to(b)
		var d=a.distance_to(b)
		
		line(a-Vector3.UP*.248,b-Vector3.UP*.248,.51,.325,"ffe9dd")
		line(a-Vector3.UP*.46,b-Vector3.UP*.46,.113,.374,"ef9764",false,"Wood")
		line(a-Vector3.UP*.536,b-Vector3.UP*.536,.067,.39,"ffdfaa",false,"Light")
		if gaps.has(i):
			var m=gaps[i]
			rail(a,a+vec*m.x)
			rail(a+vec*m.y,b)
		else:rail(a,b)
		var v=Vector3(.58,.545,.58)
		part(a-Vector3.UP*.273,v,C,"Columns")
		part(a-Vector3.UP*.551,Vector3(.58,.07,.58),Y,"Columns")

# +X goes down the flight. The ramp is a single continuous walkable collider.
func flight(id,x,z,ang,auto_stairs,run=12.0):
	group(id,x,0,z,ang)
	var n=32
	var lanes=[-1.31,1.31] if auto_stairs else [0]
	var width=2.49 if auto_stairs else 3.9
	var delta=Vector3(run,-H,0)
	var rot=Basis(Vector3.BACK,-atan2(H,run))
	if auto_stairs:
		# Clad base under the high end: nobody walks into the underside of the truss.
		var reach=run*(1.0-2.3/H)
		wall(Vector3(reach*.5,-H+.95,0),Vector3(reach,1.9,5.0),"fff0cd",true,"Plaster")
		part(Vector3(reach*.5,-H+1.92,0),Vector3(reach,.06,5.06),Y)
		part(Vector3(reach*.5,-H+.07,0),Vector3(reach+.04,.14,5.08),A)
	for pos in lanes:
		var start=Vector3(0,0,pos)
		var b=w.solid(g,start+delta*.5-rot.y*.179,Vector3(delta.length(),.37,width))
		b.basis=rot
		if auto_stairs:
			var dir=1.0 if pos<0 else -1.0
			b.constant_linear_velocity=g.global_basis*delta.normalized()*dir*2.15
			var belt=MultiMeshInstance3D.new()
			belt.name="Down" if dir>0 else "Up"
			belt.set_script(preload("res://scripts/escalator.gd"))
			belt.direction=dir
			belt.run=run
			belt.position=start
			belt.material_override=design.tread
			belt.multimesh=MultiMesh.new()
			belt.multimesh.transform_format=MultiMesh.TRANSFORM_3D
			belt.multimesh.use_colors=true
			belt.multimesh.mesh=cube
			belt.multimesh.instance_count=(n+2)*2
			g.add_child(belt)
			belt.draw_steps()
			for i in [0,1]:
				var landing=start+delta*i+Vector3((2*i-1)*.49,.018,0)
				part(landing,Vector3(.99,.035,width),"aeb7c1","Tread")
				part(landing+Vector3.UP*.022,Vector3(.118,.025,width-.12),Y)
				for sign_side in [-1,1]:
					var flow=1 if dir>0 else -1
					part(landing+Vector3(0,.035,.142*sign_side),Vector3(.093,.02,.395),Y,"Light",Basis(Vector3.UP,-.66*sign_side*flow))
				for s in [-1,1]:
					var mark=landing+Vector3(s*.078,.029,s*.77)
					part(mark,Vector3(.182,.019,.212),M if (i==0)==(dir>0) else R,"Light")
		else:
			for i in n:
				var p=start+delta*((i+.5)/n)
				part(p-Vector3.UP*.18,Vector3(.375,.36,width),C)
				part(p-Vector3.UP*.02,Vector3(.376,.054,width),O)
				part(p+Vector3(.158,.008,0),Vector3(.053,.018,width),N)
		line(start-Vector3.UP*.353,start+delta-Vector3.UP*.353,.357,width,"8f9aa6" if auto_stairs else C,false,"Steel" if auto_stairs else "Structure")
	for s in ([-2.61,0,2.61] if auto_stairs else [-2,2]):
		var a=Vector3(0,0,s)
		var b=a+delta
		var up=Vector3.UP
		# Guard both sides and the central escalator divider.
		line(a+up*.4,b+up*.4,1.39,.175,"87ddec",true,"Glass")
		line(a+up*1.07,b+up*1.07,.132,.197,N)
		line(a+up*.99,b+up*.99,.054,.184,M if auto_stairs else Y)
		line(a-up*.17,b-up*.17,.65,.225,"c9d3dc" if auto_stairs else A,false,"Steel" if auto_stairs else "Structure")
		line(a-up*.41,b-up*.41,.071,.241,"ffe8c8",false,"Light")
		for i in 2:
			var p=a.lerp(b,i)
			part(p+up*.51,Vector3(.24,1.16,.231),N,"Columns")
			part(p+up*.82,Vector3(.26,.17,.246),Y,"Columns")
		if not auto_stairs:
			for i in range(1,8):part(a.lerp(b,i/8.0)+up*.55,Vector3(.075,1.1,.075),N)
func well_top(b):
	return (b[2]+b[3])*.5-RUN*.5
# Escalators run across the width of the mall, inside the shop blocks: the floor above
# is only cut for the flights, with a railing around the well.
func stairs():
	for b in BLOCKS:
		if b[5]==0.0:continue
		var zt=well_top(b)
		group("Balustrade_"+b[4])
		opening(b[5]-WELL,b[5]+WELL,zt,zt+RUN,{0:Vector2(0,2*WELL)})
		flight("Rulante_"+b[4],b[5],zt,-PI*.5,true,RUN)
func branch(x,z,p):
	# A structural tree, with a bright collar and a four-way roof connection.
	for item in [[-H+.37,.74,1.31,A],[-H+.793,.11,1.37,Y],[-.35,10.48,.89,C],[4.83,.24,1.02,O],[4.98,.094,1.08,Y]]:
		part(Vector3(x,item[0],z),Vector3(item[2],item[1],item[2]),item[3],"Columns")
	w.solid(g,Vector3(x,-.61,z),Vector3(1.02,11.58,1.02))
	for a in [-1,1]:
		for t in [-1,1]:
			var foot=Vector3(x,4.76,z)
			var elbow=Vector3(x+a*1.38,6.52,z+t*1.26)
			var cap=Vector3(x+a*3.43,8.38,z+t*2.81)
			cap.z=signf(z)*8.88
			design.pipe(foot,elbow,.49,"fff4e8")
			design.pipe(elbow,cap,.35,"fff4e8")
			design.pipe(elbow,elbow.lerp(foot,.09),.55,"f2d5b8")
			design.pipe(elbow,Vector3(x+a*1.74,8.38,signf(z)*8.87),.18,C)
	if p:prop("Plant",x+.98,z,0,1.16)
func roof():
	group("Luminatoare")
	# Covered aisles flank the high central skylight.
	for span in [[-31,-18],[-18,34],[34,48],[48,96]]:
		var a=span[0]
		var b=span[1]
		for s in [-1,1]:
			var u=edge(a,s)
			var v=edge(b,s)
			var inside=8.9*s
			var poly=[Vector2(a,inside),Vector2(b,inside),Vector2(b,v),Vector2(a,u)]
			if s<0:poly.reverse()
			slab(poly,6.45,true)
			line(Vector3(a,7.44,inside),Vector3(b,7.44,inside),2.15,.22,C,false,"Roof")
			line(Vector3(a,6.21,inside),Vector3(b,6.21,inside),.43,.34,O,false,"Roof")
			line(Vector3(a,6.047,inside),Vector3(b,6.047,inside),.089,.405,"fff4db",false,"Light")
	design.canopy()
	# Keep the line of sight onto the escalators clear: the atrium trees stand either side of it.
	for x in [-26,-15,11,19.5,32.5,41,74,91]:
		for s in [-1,1]:
			branch(x,s*(7.13 if x in [-26,-15] else (9.94 if x in [19.5,32.5] else 8.29)),x not in [19.5,32.5,91])
	for x in [-25,-12,0,12,24,36,48,60,72,84,94]:
		for s in [-1,1]:
			var z=edge(x,s)-s*3.54
			for y in [-H,0]:lamp(Vector3(x,4.5+y,z),4.3,9.3,"ffe8c8",true)
		if not in_block(x,0,1.0):lamp(Vector3(x,4.75-H,0),4,9.6)

func window_end(s):
	var x=-31 if s<0 else 96
	var z0=edge(x,-1)
	var z1=edge(x,1)
	group("Esplanada" if s<0 else "Panorama",x,0,(z1+z0)*.5,-s*PI*.5)
	var size=z1-z0
	var entrance=s>0
	var dw=7.2
	var low=-H
	var top=-H+4.3
	# Curtain wall for both storeys. Local -z faces the street.
	if entrance:
		wall(Vector3(0,(top+9.05)*.5,-.08),Vector3(size+.12,9.05-top,.18),"8cd7e4",true,"Glass")
		var w2=(size-dw)*.5
		for t in [-1,1]:
			wall(Vector3(t*(dw*.5+w2*.5),(low+top)*.5,-.08),Vector3(w2,top-low,.18),"8cd7e4",true,"Glass")
			part(Vector3(t*(dw*.5+.95),low+2.08,.16),Vector3(1.9,4.1,.05),"8cd7e4","Glass")
			part(Vector3(t*(dw*.5+.06),(low+top)*.5,-.08),Vector3(.26,top-low,.34),N)
			part(Vector3(t*(dw*.5+3.3),top+.22-.08*0,-3.4),Vector3(.36,.36,6.6),C)
			part(Vector3(t*(dw*.5+2.4),(low+top+.6)*.5,-6.3),Vector3(.42,top+.6-low,.42),C,"Columns")
			w.solid(g,Vector3(t*(dw*.5+2.4),(low+top+.6)*.5,-6.3),Vector3(.42,top+.6-low,.42))
			part(Vector3(t*(dw*.5+2.4),low+.3,-6.3),Vector3(.6,.6,.6),Y,"Columns")
		part(Vector3(0,top+.13,-.08),Vector3(dw+.5,.26,.34),N)
		# Entrance canopy with a lit underside and the mall name.
		part(Vector3(0,top+.6,-3.3),Vector3(dw+6.4,.42,6.9),C)
		part(Vector3(0,top+.37,-3.3),Vector3(dw+6.0,.04,6.5),"fff0cd","Light")
		part(Vector3(0,top+.6,-6.78),Vector3(dw+6.5,.5,.12),A)
		part(Vector3(0,top+.33,-6.8),Vector3(dw+6.5,.06,.14),Y)
		lettering(Vector3(0,top+.62,-6.86),"MALL   MAYHEM",.42,C,PI,70)
		
		for t in [-1,1]:
			part(Vector3(0,low+.012,t*1.7),Vector3(dw-.4,.02,2.6),"3b3e48")
	else:
		# Upper storey door onto the Tâmpa terrace; below it the wide portal into the Carusel hall.
		var w2=(size-dw)*.5
		var pw=9.0
		var w4=(size-pw)*.5
		for t in [-1,1]:
			wall(Vector3(t*(pw*.5+w4*.5),-3.225,-.08),Vector3(w4+.06,6.45,.18),"8cd7e4",true,"Glass")
			part(Vector3(t*(pw*.5+.08),-H+2.2,-.08),Vector3(.3,4.4,.36),N)
			part(Vector3(t*(pw*.5-.9),-H+2.1,.12),Vector3(1.7,4.1,.05),"8cd7e4","Glass")
		wall(Vector3(0,-1.0,-.08),Vector3(pw,2.0,.18),"8cd7e4",true,"Glass")
		part(Vector3(0,-H+4.48,-.08),Vector3(pw+.5,.26,.38),N)
		part(Vector3(0,-H+4.3,.1),Vector3(pw+.3,.05,.3),"ffe7b0","Light")
		for t in [-1,1]:
			part(Vector3(0,-H+.012,t*1.8),Vector3(pw-.4,.02,2.6),"3b3e48")
		wall(Vector3(0,6.675,-.08),Vector3(size+.12,4.75,.18),"8cd7e4",true,"Glass")
		for t in [-1,1]:
			wall(Vector3(t*(dw*.5+w2*.5),2.15,-.08),Vector3(w2,4.3,.18),"8cd7e4",true,"Glass")
			part(Vector3(t*(dw*.5+.06),2.15,-.08),Vector3(.26,4.3,.34),N)
			part(Vector3(t*(dw*.5+.95),2.08,.16),Vector3(1.9,4.1,.05),"8cd7e4","Glass")
		part(Vector3(0,4.43,-.08),Vector3(dw+.5,.26,.34),N)
		part(Vector3(0,4.9,-2.2),Vector3(dw+3.2,.3,4.4),C)
		part(Vector3(0,4.73,-2.2),Vector3(dw+2.8,.04,4.0),"fff0cd","Light")
		part(Vector3(0,4.9,-4.42),Vector3(dw+3.3,.36,.1),"3d9a5c")
	var gap_low=-H if entrance else 0.0
	var gap_top=top if entrance else 4.3
	for i in range(9):
		var mx=(i-4)*size/8
		if absf(mx)<dw*.5+.3:
			part(Vector3(mx,(gap_top+9.09)*.5,.04),Vector3(.138,9.09-gap_top,.285),C)
			if not entrance:part(Vector3(mx,-1.0,.04),Vector3(.138,2.0,.285),C)
		else:
			part(Vector3(mx,1.29,.04),Vector3(.138,15.59,.285),C)
	for yy in [-6.25,-3.35,-.18,2.83,6.04,8.52]:
		if not entrance and yy<-2.0:
			for t in [-1,1]:part(Vector3(t*(4.5+(size-9.0)*.25),yy,.098),Vector3((size-9.0)*.5,.111,.27),N)
			continue
		if yy>gap_low and yy<gap_top:
			for t in [-1,1]:part(Vector3(t*(dw*.5+(size-dw)*.25),yy,.098),Vector3((size-dw)*.5,.111,.27),N)
		else:
			part(Vector3(0,yy,.098),Vector3(size,.111,.27),N)
	for y in [-H,0]:
		var door=(entrance and y<0) or not entrance
		if door:
			var dd=9.0 if not entrance and y<0 else dw
			for t in [-1,1]:
				var w3=(size-dd)*.5
				part(Vector3(t*(dd*.5+w3*.5),y+.34,.23),Vector3(w3,.68,.45),A)
				part(Vector3(t*(dd*.5+w3*.5),y+.72,.24),Vector3(w3,.094,.55),Y)
		else:
			part(Vector3(0,y+.34,.23),Vector3(size,.68,.45),A)
			part(Vector3(0,y+.72,.24),Vector3(size,.094,.55),Y)
		for t in [-1,1]:
			prop("Bench",t*(6.2 if door else 3.86),1.23 if not door else 2.6,0,1.12,y)
			prop("Plant",t*(8.4 if door else 6.37),1.41,0,1.42,y)
		lamp(Vector3(0,y+3.45,2.73),4.4,8)
func board(x,y,z,ang,txt,sub,span=6.9):
	group("Directii_"+str(serial),x,y,z,ang)
	serial+=1
	var top=12.52 if y==0 and z==0 else (6.2 if y==0 else 6.03)
	for t in [-1,1]:part(Vector3(t*span*.4,(top+4.89)*.5,0),Vector3(.065,top-4.89,.065),N)
	trim(Vector3(0,4.35,0),Vector3(span,1.22,.19),N,.08)
	part(Vector3(0,3.795,0),Vector3(span-.3,.065,.201),Y,"Light")
	for side in [-1,1]:
		var rot=0 if side>0 else PI
		lettering(Vector3(0,4.55,.113*side),txt,minf(.405,span*.115),C,rot,48)
		lettering(Vector3(0,4.102,.113*side),sub,minf(.217,span*.051),"ffdc66",rot,40)
func gallery():
	window_end(-1)
	window_end(1)
	for y in [0,-H]:
		group("Odihna_"+("Etaj" if y==0 else "Parter"),0,y)
		for x in [-12,3,17,32,55,(64.5 if y<0 else 63),82]:
			for t in [-1,1]:
				if y<0 and x==55:continue
				var z=t*10.19
				if x>42:z=t*7.42
				if x==82:z=t*9.4
				if y==0 and x<13:continue
				prop("Bench",x,z,0 if t>0 else PI,.98)
				prop("Plant",x-1.94,z,.52,1.0)
		for pt in [[-27,6.6],[42,-4],[94,-5.4]]:
			prop("Vend",pt[0],pt[1],PI/2 if pt[0]<0 else -PI/2)
			prop("Bin",pt[0],pt[1]+1.23)
		if y<0:
			# Rest zone in front of the Carusel portal, and a second one between the blocks.
			for x in [-22,7]:
				for s in [-1,1]:
					prop("Sofa",x,s*4.74,PI if s>0 else 0)
					prop("Plant",x+1.93,s*4.74,.34,1.13)
					var p=g.to_global(Vector3(x,0,s*3.21))
					w.movable("Desk1",p,14.7,1,PI*.5,"Masă")
					w.movable("Chair0",g.to_global(Vector3(x,0,s*1.66)),3.7,1,-s*PI*.5,"Scaun")
			for x in [-27,-26]:
				w.movable("Cart",g.to_global(Vector3(x,0,-6.4+(x+27)*1.1)),8.4,1,-.38,"Cărucior")
		var title="01   /   ETAJ" if y==0 else "00   /   PARTER"
		board(15.2,y,-12.96,-PI*.5,title,"ESPLANADĂ    •    ATRIU    •    PANORAMĂ",6.06)
		board(39,y,12.41,-PI*.5,"GALERIA SUD","PIAȚETA   /   "+title,5.35)
		board(69,y,-9.97,-PI*.5,"GALERIA NORD","PANORAMĂ   /   "+title,5.34)
		board(-16,y,0,-PI*.5,"ESPLANADĂ","RESTAURANTE   /   01" if y==0 else "ZONA DE ODIHNĂ")
		board(86,y,7.27,-PI*.5,title,"INTRARE" if y<0 else "BALCON",3.42)
func build(world):
	w=world
	plan=w.group_at(Vector3.ZERO,PI*.5)
	plan.name="Mall"
	tile.shader=preload("res://assets/tiles.gdshader")
	design.prepare(self)
	foliage=ShaderMaterial.new()
	foliage.shader=preload("res://assets/foliage.gdshader")
	floorplan()
	retail()
	stairs()
	roof()
	gallery()
	design.gallery_garden()
	design.basin()
	design.probes()
	flush()
	preload("res://scripts/outdoor.gd").new().build(self)
	flush()
	design.m=null
	print("Mall: ",count," stores, 2 levels, decor removed ",w.declutter())
