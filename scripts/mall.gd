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
var w
var plan:Node3D
var g:Node3D
var batches={}
var cube=BoxMesh.new()
var pillar=CylinderMesh.new()
var tile=ShaderMaterial.new()
var glass
var white
var glow
var serial=0
var count=0
var stores=preload("res://scripts/stores.gd")
var kits={}
var reach=34.0
var kit_shadow=false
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
		mm.mesh=pillar if k=="Columns" else cube
		mm.instance_count=list.size()
		for i in list.size():
			mm.set_instance_transform(i,list[i][0])
			mm.set_instance_color(i,list[i][1])
		instance.multimesh=mm
		instance.material_override=glass if k=="Glass" else (glow if k=="Light" else white)
		if k in ["Glass","Light","Roof"]:instance.cast_shadow=0
	batches.clear()
	for id in kits:
		var list=kits[id]
		var inst=MultiMeshInstance3D.new()
		inst.name="Kit_"+id
		g.add_child(inst)
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=w.models[id] if id!="Blob" else w.shade(1,1).mesh
		mm.instance_count=list.size()
		for i in list.size():mm.set_instance_transform(i,list[i])
		inst.multimesh=mm
		if id=="Blob":inst.material_override=w.shadow_mat
		elif id in ["TreeRound","TreeAutumn","TreeBlossom","TreePine","TreeTall","Bush","FlowerBush","GrassTuft","Planter","FlowerBed"]:inst.material_override=foliage
		else:inst.material_override=w.toy
		inst.cast_shadow=1 if kit_shadow and id!="Blob" else 0
		inst.visibility_range_end=reach
		inst.visibility_range_end_margin=4.0
	kits.clear()
func part(p,d,c,k="Structure",b=Basis.IDENTITY):
	if not batches.has(k):batches[k]=[]
	batches[k].append([Transform3D(b.scaled_local(d),p),Color(c).srgb_to_linear()])
func kit(id,p,ang=0.0,sz=1.0,solid=true):
	if not kits.has(id):kits[id]=[]
	var rot=Basis(Vector3.UP,ang)
	kits[id].append(Transform3D(rot.scaled(Vector3.ONE*sz),p))
	var a=w.models[id].get_aabb()
	if solid:
		var body=w.solid(g,p+rot*a.get_center()*sz,a.size*sz)
		body.basis=rot
	return a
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
	if collide:w.solid(g,p,d).basis=b
	if k=="Structure" and d.y>3.9 and maxf(d.x,d.z)>3:occlude(p,d,b)
func line(a,b,h,t,c,collision=false,k="Structure"):
	var delta=b-a
	var dir=delta.normalized()
	var across=dir.cross(Vector3.UP).normalized()
	var basis=Basis(dir,across.cross(dir),across)
	wall((a+b)*.5,Vector3(delta.length(),h,t),c,collision,k,basis)
func trim(p,d,c,r=.085):
	var v=w.box(g,p,d,c,r)
	v.visibility_range_end=52.0
	v.visibility_range_end_margin=3.0
func lettering(p,txt,size,col=C,ang=0.0,limit=56):
	var label=w.label(g,p,txt,size,col,3)
	label.rotation.y=ang
	label.visibility_range_end=limit
	label.visibility_range_end_margin=2
	return label
func prop(id,x,z,ang=0.0,sz=1.0,y=0.0,solid=true):
	var a=w.models[id].get_aabb()
	var v=w.mesh(g,w.models[id],Vector3(x,y,z),ang,sz)
	v.material_override=w.toy
	v.visibility_range_end=27 if sz>=.7 else 18
	if id not in ["Plant","Bench","Sofa"]:v.cast_shadow=0
	v.visibility_range_end_margin=2
	if solid:
		var p=v.position+v.basis*a.get_center()*sz
		w.solid(g,p,a.size*sz).basis=v.basis
	return v
func lamp(p,en=3.0,r=8.0,c="ffe8c8"):
	w.lamp(g.to_global(p),c,en,r)
	var l=w.lights.back()
	l.distance_fade_enabled=true
	l.distance_fade_begin=27
	l.distance_fade_length=6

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
	obj.material_override=mat if mat else (w.material(C) if roof else tile)
	obj.cast_shadow=0
	if not roof and top==0:
		var under=SurfaceTool.new()
		under.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in [7,6,5,7,5,4]:under.add_vertex(vectors[j]-Vector3.UP*.009)
		under.generate_normals()
		var ceil_mesh=w.mesh(g,under.commit(),Vector3.ZERO)
		ceil_mesh.material_override=w.material(C)
		ceil_mesh.cast_shadow=0
		var left=maxf(vectors[0].x,vectors[3].x)
		var right=minf(vectors[1].x,vectors[2].x)
		var front=maxf(vectors[0].z,vectors[1].z)
		var back=minf(vectors[2].z,vectors[3].z)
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
	var f=w.box(g,p,d,C,0,true)
	f.material_override=tile
	f.cast_shadow=0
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
	for t in [[-31,-23],[-17,13],[39,76],[89,96]]:rect(t[0],t[1],-9,9,0)
	for t in [[-23,-17,-6,6],[76,89,-6,5]]:
		rect(t[0],t[1],-9,t[2],0)
		rect(t[0],t[1],t[3],9,0)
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
	var angle=-atan2(z1-z0,b-a)+(PI if s>0 else 0)
	var width=Vector2(b-a,z1-z0).length()
	var d=absf(z0+z1)*.5*absf(cos(angle)) if island else [11.0,13.4,10.4,12.7,10.5,15.2,12.8,16.3,11.0,12.5,17.4][idx if s<0 else 10-idx]
	if depth>0:d=depth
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
	var side=(width-gap)*.5
	var e=width*.5
	var roof=6.22 if y==0 else H-.38
	var light=Color(color).get_luminance()>.72
	g.set_meta("entrance",Vector3(0,0,1.9))
	g.set_meta("store",title)
	g.set_meta("depth",d)
	if not island:
		var poly=[Vector2(-e+drift,-d),Vector2(e+drift,-d),Vector2(e,0),Vector2(-e,0)]
		slab(poly,0)
		if y==0:slab(poly,roof+.24,true)
	# Partition walls. Entrances are empty physical gaps between full-height shop windows.
	for t in [-1,1]:
		var i=t*(e-.094)
		line(Vector3(i,roof*.5,0),Vector3(i+drift,roof*.5,-d),roof,.188,C,true)
		var xx=t*(e-side*.5)
		wall(Vector3(xx,2,0),Vector3(side,4,.09),"8ddced",true,"Glass")
		part(Vector3(xx,.14,0),Vector3(side,.28,.28),N if not light else "3b3e48")
		part(Vector3(xx,.28,.123),Vector3(side,.044,.061),accent if not light else color)
		for j in [gap*.5,e-side*.5,e-.17]:
			part(Vector3(t*j,2.1,0),Vector3(.09,4.2,.17),N)
		part(Vector3(t*(e-.235),2.22,0),Vector3(.43,4.44,.55),color if not light else "dfe3e8")
		part(Vector3(t*(e-.235),2.24,.289),Vector3(.124,3.95,.064),"ffdfac","Light")
		part(Vector3(t*gap*.5,1.97,0),Vector3(.189,3.94,.37),color if not light else "dfe3e8")
		part(Vector3(xx,3.72,0),Vector3(side,.12,.19),N)
		if gate:
			# Glass sliding leaves parked open beside the terrace lobby portal.
			part(Vector3(t*(gap*.5-.75),2.0,-.25),Vector3(1.5,3.9,.05),"8ddced","Glass")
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
		wall(Vector3(drift,roof*.5,-d+.105),Vector3(width,roof,.211),color if not light else "e6e8eb")
	wall(Vector3(0,(roof+3.99)*.5,0),Vector3(width,roof-3.99,.53),C)
	trim(Vector3(0,4.764,.25),Vector3(width-.19,1.437,.54),color,.145)
	part(Vector3(0,5.51,.238),Vector3(width-.11,.113,.62),accent)
	part(Vector3(0,4.045,.243),Vector3(width-.14,.091,.65),"fff0cd","Light")
	var size=minf(.68 if kind!="hyper" else 1.05,width*1.08/title.length())
	lettering(Vector3(0,4.774,.542),title,size,"2b2b31" if light else "fff6ce")
	if restaurant:
		for j in 17:
			part(Vector3((j-8)*(width-.53)/17,3.92,.454),Vector3((width-.53)/17,.195,.84),accent if j%2==0 else C,"Structure",Basis(Vector3.RIGHT,.15))
	for t in [-1,1]:
		for j in ([.3,.68] if not island else [.51]):
			part(Vector3(drift*j+t*e*.45,roof-.15,-d*j),Vector3(2.42,.12,.39),"ffe8c8","Light")
	stores.new().furnish(self,th,{"e":e,"d":d,"drift":drift,"gap":gap,"roof":roof,"island":island,"width":width})
	if not island and not gate:facade(drift,width,d,roof,y)
# Exterior skin on the outer wall: pale panels, vertical fins, a glazed band and a cornice.
func facade(x,width,d,roof,y):
	var bz=-d-.06
	var low=-.42 if y==0 else 0.0
	part(Vector3(x,(roof+low)*.5,bz),Vector3(width+.04,roof-low,.1),"f2ece1")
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
			var a=cuts[i]
			var b=cuts[i+1]
			var dep=0.0
			if row==0 and i==1:
				b=cuts[4]
				dep=24.0
			elif row==0 and i==7:
				b=cuts[9]
				dep=16.3
			elif row==2 and i in [1,3]:dep=10.4
			elif row==2 and i==8:dep=16.3
			room(a,b,side,y,i,row,false,dep)
		# Short ground-floor arcade. Above it the shop row bridges both halves.
		var bays=[[45,52],[56,64],[64,72]] if y<0 else [[45,54],[54,63],[63,72]]
		for i in 3:room(bays[i][0],bays[i][1],side,y,i,row,true)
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
			for k in range(-13,14):
				part(Vector3(x+t*.168,y+2.86,z+k*width/28),Vector3(.18,5.72,.085),O)
			for i in [-1,1]:
				part(Vector3(x+t*.19,y+3,z+i*(width*.5-.25)),Vector3(.31,6,.47),C,"Columns")
			trim(Vector3(x+t*.254,y+3.5,z),Vector3(.26,1.68,width-.66),N,.11)
			part(Vector3(x+t*.26,y+2.63,z),Vector3(.31,.083,width-.73),Y,"Light")
			prop("Bench",x+t*.924,z,t*PI*.5,1.1,y)
			lettering(Vector3(x+t*.414,y+3.56,z),"GALERIA   /   "+("01" if y==0 else "00"),.53,C,t*PI*.5)
			for i in [-1,1]:prop("Plant",x+t*.87,z+i*2.5,0,1.17,y)

func rail(a,b):
	var size=a.distance_to(b)
	if size<.01:return
	var up=Vector3.UP
	line(a+up*.552,b+up*.552,1.14,.135,"91dce7",true,"Glass")
	line(a+up*.092,b+up*.092,.18,.18,A)
	line(a+up*1.13,b+up*1.13,.093,.173,N)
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
		
		line(a-Vector3.UP*.248,b-Vector3.UP*.248,.51,.245,C)
		line(a-Vector3.UP*.46,b-Vector3.UP*.46,.113,.277,O)
		line(a-Vector3.UP*.536,b-Vector3.UP*.536,.047,.269,"ffdfaa",false,"Light")
		if gaps.has(i):
			var m=gaps[i]
			rail(a,a+vec*m.x)
			rail(a+vec*m.y,b)
		else:rail(a,b)
		var v=Vector3(.58,.545,.58)
		part(a-Vector3.UP*.273,v,C,"Columns")
		part(a-Vector3.UP*.551,Vector3(.58,.07,.58),Y,"Columns")

# +X goes down the flight. The ramp is a single continuous walkable collider.
func flight(id,x,z,ang,auto_stairs):
	group(id,x,0,z,ang)
	var n=32
	var lanes=[-1.31,1.31] if auto_stairs else [0]
	var width=2.49 if auto_stairs else 3.9
	var delta=Vector3(12,-H,0)
	var rot=Basis(Vector3.BACK,-atan2(H,12))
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
			belt.position=start
			belt.material_override=white
			belt.multimesh=MultiMesh.new()
			belt.multimesh.transform_format=MultiMesh.TRANSFORM_3D
			belt.multimesh.use_colors=true
			belt.multimesh.mesh=cube
			belt.multimesh.instance_count=(n+2)*2
			g.add_child(belt)
			belt.draw_steps()
			for i in [0,1]:
				var landing=start+delta*i+Vector3((2*i-1)*.49,.018,0)
				part(landing,Vector3(.99,.035,width),N)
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
		line(start-Vector3.UP*.353,start+delta-Vector3.UP*.353,.357,width,N if auto_stairs else C)
	for s in ([-2.61,0,2.61] if auto_stairs else [-2,2]):
		var a=Vector3(0,0,s)
		var b=a+delta
		var up=Vector3.UP
		# Guard both sides and the central escalator divider.
		line(a+up*.4,b+up*.4,1.39,.175,"87ddec",true,"Glass")
		line(a+up*1.07,b+up*1.07,.132,.197,N)
		line(a+up*.99,b+up*.99,.054,.184,M if auto_stairs else Y)
		line(a-up*.17,b-up*.17,.65,.225,A)
		line(a-up*.41,b-up*.41,.071,.241,"ffe8c8",false,"Light")
		for i in 2:
			var p=a.lerp(b,i)
			part(p+up*.51,Vector3(.24,1.16,.231),N,"Columns")
			part(p+up*.82,Vector3(.26,.17,.246),Y,"Columns")
		if not auto_stairs:
			for i in range(1,8):part(a.lerp(b,i/8.0)+up*.55,Vector3(.075,1.1,.075),N)
func stairs():
	group("Balustrade")
	opening(13,39,-9,9,{3:Vector2(6.39,11.61),1:Vector2(12.8,16.8)})
	# The far escalator was removed; its void is kept as a double height entrance hall.
	opening(76,89,-6,5,{})
	opening(-23,-17,-6,6,{2:Vector2(1,5)})
	flight("Rulante_Atriu",13,0,0,true)
	flight("Trepte_Atriu",39,5.8,PI,false)
	flight("Trepte_Esplanada",-20,6,PI*.5,false)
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
			line(foot,elbow,.51,.49,C)
			line(elbow,cap,.347,.34,C)
			line(elbow,Vector3(x+a*1.74,8.38,z+t*.15),.19,.18,C)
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
	# A pale glazed roof over a cream lattice with a central ridge.
	for s in [-1,1]:
		line(Vector3(32.5,9.86,0),Vector3(32.5,8.65,s*9),.164,127,"93d6ec",false,"Light")
		for j in range(5):
			part(Vector3(32.5,9.51-.298*j,s*2.21*j),Vector3(127,.19,.156),C,"Roof")
	for i in 24:
		var x=-31+i*(127.0/23)
		for s in [-1,1]:
			line(Vector3(x,9.67,0),Vector3(x,8.46,9*s),.311,.242,C,false,"Roof")
			line(Vector3(x,8.32,0),Vector3(x,8.32,9*s),.243,.266,C,false,"Roof")
			for j in range(4):
				var z=2.16*j
				line(Vector3(x,8.34,s*z),Vector3(x,9.51-.287*j,s*(z+1.05)),.085,.129,C,false,"Roof")
				line(Vector3(x,9.51-.287*j,s*(z+1.05)),Vector3(x,8.34,s*(z+2.16)),.085,.129,C,false,"Roof")
			for y in [-.42,6.14]:
				var z=(8.9+absf(edge(x,s)))*.5
				part(Vector3(x,y,z*s),Vector3(3.21,.085,.29),"ffedc8","Light")
	for x in [-26,-15,11,26,41,74,91]:
		for s in [-1,1]:
			branch(x,s*(7.13 if x in [-26,-15,74,91] else (9.94 if x==26 else 8.29)),x not in [26,91])
	for x in [-25,-12,0,12,24,36,48,60,72,84,94]:
		for s in [-1,1]:
			var z=edge(x,s)-s*3.54
			for y in [-H,0]:lamp(Vector3(x,4.5+y,z),4.3,9.3)
		lamp(Vector3(x,4.75-H,0),4,9.6)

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
		lettering(Vector3(0,top+2.6,-.3),"MALL  MAYHEM",1.3,"fff6ce",PI,140)
		for t in [-1,1]:
			part(Vector3(0,low+.012,t*1.7),Vector3(dw-.4,.02,2.6),"3b3e48")
	else:
		wall(Vector3(0,1.3,-.08),Vector3(size+.12,15.5,.18),"8cd7e4",true,"Glass")
	for i in range(9):
		var mx=(i-4)*size/8
		if entrance and absf(mx)<dw*.5+.3:
			part(Vector3(mx,(top+9.09)*.5,.04),Vector3(.138,9.09-top,.285),C)
		else:
			part(Vector3(mx,1.29,.04),Vector3(.138,15.59,.285),C)
	for yy in [-6.25,-3.35,-.18,2.83,6.04,8.52]:
		if entrance and yy<top:
			for t in [-1,1]:part(Vector3(t*(dw*.5+(size-dw)*.25),yy,.098),Vector3((size-dw)*.5,.111,.27),N)
		else:
			part(Vector3(0,yy,.098),Vector3(size,.111,.27),N)
	for y in [-H,0]:
		var door=entrance and y<0
		if door:
			for t in [-1,1]:
				var w3=(size-dw)*.5
				part(Vector3(t*(dw*.5+w3*.5),y+.34,.23),Vector3(w3,.68,.45),A)
				part(Vector3(t*(dw*.5+w3*.5),y+.72,.24),Vector3(w3,.094,.55),Y)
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
	for t in [-1,1]:part(Vector3(t*span*.4,5.63,0),Vector3(.055,2.34,.056),N)
	trim(Vector3(0,4.35,0),Vector3(span,1.22,.19),N,.08)
	part(Vector3(0,3.795,0),Vector3(span-.3,.065,.201),Y,"Light")
	for side in [-1,1]:
		var rot=0 if side>0 else PI
		lettering(Vector3(0,4.55,.113*side),txt,.405,C,rot,48)
		lettering(Vector3(0,4.102,.113*side),sub,.217,"ffdc66",rot,40)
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
				if x==82:z=t*6.89
				if y==0 and x<13:continue
				prop("Bench",x,z,0 if t>0 else PI,.98)
				prop("Plant",x-1.94,z,.52,1.0)
		for pt in [[-25,5],[42,-4],[73,3]]:
			prop("Vend",pt[0],pt[1],PI/2 if pt[0]<0 else -PI/2)
			prop("Bin",pt[0],pt[1]+1.23)
		if y<0:
			for x in [-6,6,31]:
				for s in [-1,1]:
					prop("Sofa",x,s*4.74,PI if s>0 else 0)
					prop("Plant",x+1.93,s*4.74,.34,1.13)
					var p=g.to_global(Vector3(x,0,s*3.39))
					w.movable("Desk1",p,14.7,1,PI*.5,"Masă")
					w.movable("Chair0",g.to_global(Vector3(x,0,s*2.15)),3.7,1,-s*PI*.5,"Scaun")
			for x in [-11,42,72]:
				w.movable("Cart",g.to_global(Vector3(x,0,-1.89)),8.4,1,-.38,"Cărucior")
				w.movable("Box",g.to_global(Vector3(x+1.4,0,-1.68)),1.6,1,.29,"Colet")
		var title="01   /   ETAJ" if y==0 else "00   /   PARTER"
		board(12,y,-12.97,-PI*.5,title,"ESPLANADĂ    •    ATRIU    •    PANORAMĂ")
		board(40,y,12,-PI*.5,"GALERIA SUD","PIAȚETA   /   "+title)
		board(71,y,-9.69,-PI*.5,"GALERIA NORD","PANORAMĂ   /   "+title)
		board(-16,y,0,-PI*.5,"ESPLANADĂ","RESTAURANTE   /   01" if y==0 else "SCĂRI   /   SPRE ETAJ")
		board(88,y,7.44,-PI*.5,title,"INTRARE   /   PIAȚETA" if y<0 else "BALCON   /   HOL INTRARE",5.2)
func build(world):
	w=world
	plan=w.group_at(Vector3.ZERO,PI*.5)
	plan.name="Mall"
	tile.shader=preload("res://assets/tiles.gdshader")
	white=w.material(C).duplicate()
	white.albedo_color=Color.WHITE
	white.vertex_color_use_as_albedo=true
	glass=white.duplicate()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color(1,1,1,.201)
	glass.roughness=.21
	glow=white.duplicate()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	pillar.height=1.0
	pillar.top_radius=.5
	pillar.bottom_radius=.5
	pillar.radial_segments=24
	foliage=ShaderMaterial.new()
	foliage.shader=preload("res://assets/foliage.gdshader")
	floorplan()
	retail()
	stairs()
	roof()
	gallery()
	flush()
	preload("res://scripts/outdoor.gd").new().build(self)
	flush()
	print("Mall: ",count," stores, 2 levels")

