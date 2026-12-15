extends RefCounted
# Builds the AFI mall at runtime from scripts/afi/layout.gd: the shell from primitives
# (floors, slab with voids, tall upper storey, glass dome, facades, escalators, railings,
# terraces), the real shops from res://shops and placeholders for the slots still waiting.
#
# No doubled surfaces: floors are cut around every shop footprint (shops bring their own floor),
# the structural slab sits 2 cm under the walking surface, ceilings and slab undersides are kept
# on different heights, piers stand 12 cm proud of the shopfronts.
const L=preload("res://scripts/afi/layout.gd")
const Glass=preload("res://scripts/glass.gd")
const C:=Basis(Vector3(1,0,0),Vector3(0,0,-1),Vector3(0,1,0)) # Blender Z-up -> Godot Y-up
var w
var root:Node3D
var shell:StaticBody3D
var batches={}
var mats={}
var occluders:Node3D
var stats={"shops":0,"placeholders":0,"props":0,"lights":0}

func build(world)->Node3D:
	w=world
	root=Node3D.new()
	root.name="Mall"
	w.add_child(root)
	shell=StaticBody3D.new()
	shell.name="Shell"
	root.add_child(shell)
	occluders=Node3D.new()
	occluders.name="Occluders"
	root.add_child(occluders)
	floors()
	slab()
	roof()
	dome()
	walls()
	piers()
	for s in L.SHOPS:shop(s)
	for e in L.ESCALATORS:escalator(e)
	railings()
	terraces()
	outdoors()
	lights()
	flush()
	navigation()
	print("AFI mall: ",stats)
	return root

# ------------------------------------------------------------------ geometry batching
func cell_key(id:String,p:Vector3)->String:
	return id+"|"+str(floori(p.x/36.0))+","+str(int(p.y>-3.0))+","+str(floori(p.z/36.0))
func surf(id:String,p:Vector3)->SurfaceTool:
	var k:=cell_key(id,p)
	if not batches.has(k):
		var s:=SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[k]=s
	return batches[k]
func tri(s:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,n:Vector3):
	# Godot front faces are clockwise seen from the outside.
	if (b-a).cross(c-a).dot(n)>0:
		var t:=b;b=c;c=t
	for v in [a,b,c]:
		s.set_normal(n)
		s.set_uv(Vector2(v.x+v.y,v.z+v.y)*.5)
		s.add_vertex(v)
func quad(id:String,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3):
	var s:=surf(id,(a+c)*.5)
	tri(s,a,b,c,n)
	tri(s,a,c,d,n)
# Box in world space. skip: faces left out (hidden against something else): "+x","-x","+y","-y","+z","-z".
func box(id:String,center:Vector3,size:Vector3,basis:Basis=Basis.IDENTITY,collide:=false,skip:Array=[]):
	var h:=size*.5
	var ax:=[basis.x*h.x,basis.y*h.y,basis.z*h.z]
	var faces=[["+x",0,1],["-x",0,-1],["+y",1,1],["-y",1,-1],["+z",2,1],["-z",2,-1]]
	for f in faces:
		if f[0] in skip:continue
		var n:Vector3=ax[f[1]].normalized()*f[2]
		var o:Vector3=center+ax[f[1]]*f[2]
		var u:Vector3=ax[(f[1]+1)%3]
		var v:Vector3=ax[(f[1]+2)%3]
		quad(id,o-u-v,o+u-v,o+u+v,o-u+v,n)
	if collide:solid(center,size,basis)
func solid(center:Vector3,size:Vector3,basis:Basis=Basis.IDENTITY)->CollisionShape3D:
	var cs:=CollisionShape3D.new()
	cs.shape=BoxShape3D.new()
	cs.shape.size=size
	cs.transform=Transform3D(basis,center)
	shell.add_child(cs)
	return cs
# Plan rect [x0,y0,x1,y1] -> world box between heights y0 and y1.
func pbox(id:String,r:Array,y0:float,y1:float,collide:=false,skip:Array=[]):
	var a:=L.g(r[0],r[1],y0)
	var b:=L.g(r[2],r[3],y1)
	box(id,(a+b)*.5,(b-a).abs(),Basis.IDENTITY,collide,skip)
# Horizontal surface facing up (or down) over a plan rect.
func plate(id:String,r:Array,y:float,up:=true):
	var n:=Vector3.UP if up else Vector3.DOWN
	quad(id,L.g(r[0],r[1],y),L.g(r[2],r[1],y),L.g(r[2],r[3],y),L.g(r[0],r[3],y),n)
func occlude(center:Vector3,size:Vector3,basis:Basis=Basis.IDENTITY):
	var o:=OccluderInstance3D.new()
	var bo:=BoxOccluder3D.new()
	bo.size=size
	o.occluder=bo
	o.transform=Transform3D(basis,center)
	occluders.add_child(o)
func pocclude(r:Array,y0:float,y1:float):
	var a:=L.g(r[0],r[1],y0)
	var b:=L.g(r[2],r[3],y1)
	occlude((a+b)*.5,(b-a).abs())

func flush():
	var by_mat={}
	for k in batches:
		var id:String=k.split("|")[0]
		var mesh:ArrayMesh=batches[k].commit()
		var v:=MeshInstance3D.new()
		v.mesh=mesh
		v.material_override=mat(id)
		v.name="Shell_"+id
		if id in ["glass","roof_glass","light","glow"]:v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(v)
	batches.clear()

# ------------------------------------------------------------------ materials
func tex(path:String)->Texture2D:
	return load(path) if ResourceLoader.exists(path) else null
func tiled(albedo:String,normal:String,tint:String,size:float,rough:=.6,metal:=0.0)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_texture=tex(albedo)
	m.albedo_color=Color(tint)
	if normal!="" and tex(normal):
		m.normal_enabled=true
		m.normal_texture=tex(normal)
		m.normal_scale=.6
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE/size
	m.roughness=rough
	m.metallic=metal
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m
func mat(id:String)->Material:
	if mats.has(id):return mats[id]
	var m:Material
	match id:
		"floor":m=tiled("res://textures/mall_floor_albedo.png","res://textures/mall_floor_normal.png","ffe7ad",1.6,.32)
		"floor_shop":m=tiled("res://textures/mall/floor_wood_albedo.png","res://textures/mall/floor_wood_normal.png","f4d9b0",3.0,.5)
		"plaster":m=tiled("res://assets/glaze/plaster.png","res://assets/glaze/plaster_nr.png","f6eddc",2.4,.8)
		"ceiling":m=tiled("res://textures/mall/column_white_albedo.png","res://textures/mall/column_white_normal.png","fbf8f2",4.0,.85)
		# Smooth warm plaster: fine slats shimmered in the distance without antialiasing.
		"roof_in":m=tiled("res://assets/glaze/plaster.png","res://assets/glaze/plaster_nr.png","fbefe0",3.0,.85)
		"column":m=tiled("res://textures/mall/column_white_albedo.png","res://textures/mall/column_white_normal.png","fff8ec",2.0,.45)
		"facade":m=tiled("res://textures/mall/wall_panels_albedo.png","res://textures/mall/wall_panels_normal.png","f2f0ea",3.0,.55)
		"pavement":m=tiled("res://textures/mall/floor_stone_albedo.png","res://textures/mall/floor_stone_normal.png","d9d4ca",3.0,.85)
		"grass":m=tiled("res://textures/grass_albedo.png","res://textures/grass_normal.png","a4c47c",7.0,.95)
		"deck":m=tiled("res://textures/mall/floor_wood_albedo.png","res://textures/mall/floor_wood_normal.png","d9a56b",2.5,.7)
		"steel":m=tiled("res://assets/glaze/brushed.png","","d5dce3",1.5,.32,.75)
		"belt":
			# Moving steps: plain brushed metal tinted per instance. A world-mapped texture stayed
			# still while the steps slid under it and crawled; fine grooves also shimmered.
			var b:=StandardMaterial3D.new()
			b.vertex_color_use_as_albedo=true
			b.metallic=.55
			b.roughness=.42
			m=b
		"tread":m=tiled("res://assets/glaze/tread.png","res://assets/glaze/tread_n.png","f1f4f7",.8,.35,.55)
		"glass","roof_glass":
			var g:=StandardMaterial3D.new()
			g.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			g.albedo_color=Color(.78,.93,1.0,.2 if id=="glass" else .16)
			g.roughness=.04
			g.metallic=.3
			g.metallic_specular=.9
			g.cull_mode=BaseMaterial3D.CULL_DISABLED
			m=g
		"light","glow":
			var e:=StandardMaterial3D.new()
			e.albedo_color=Color("fff6e4")
			e.emission_enabled=true
			e.emission=Color("fff1d6") if id=="light" else Color("ffcf7a")
			e.emission_energy_multiplier=2.2
			e.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			m=e
		_:
			# Plain painted colours: "c_<hex>" on the vinyl grain used across the game.
			var c:=StandardMaterial3D.new()
			c.albedo_color=Color(id.substr(2))
			c.albedo_texture=tex("res://assets/glaze/vinyl.png")
			c.uv1_triplanar=true
			c.uv1_world_triplanar=true
			c.roughness=.5
			m=c
	mats[id]=m
	return m

# ------------------------------------------------------------------ floors and slabs
func footprints(level:int)->Array:
	var out:=[]
	for s in L.SHOPS:
		var on:bool=s.floor==level or (s.get("storeys",1)==2 and level==1)
		if not on:continue
		if s.get("island",false):continue # islands stand on the walking floor
		out.append(L.footprint(s))
	return out
func building()->Array:
	return [[0.0,0.0,L.LEN,L.WIDTH]]
func holes_upper()->Array:
	var h:=L.VOIDS.duplicate()
	for e in L.ESCALATORS:h.append(L.escalator_hole(e))
	return h
func floors():
	# Ground floor walking surface around the shops (one big collider under everything).
	for r in L.subtract(building(),footprints(0)):plate("floor",r,L.G0)
	pbox("pavement",[-2.0,-2.0,L.LEN+2.0,L.WIDTH+12.0],L.G0-.6,L.G0,true,["+y"])
	# Upper floor walking surface.
	for r in L.subtract(L.subtract(building(),holes_upper()),footprints(1)):plate("floor",r,L.G1)
func slab():
	# Structural slab: underside is the ground-floor ceiling at SLAB, top 2 cm under the upper floor.
	for r in L.subtract(building(),holes_upper()):
		pbox("ceiling",r,L.SLAB,L.G1-.02,true,["+y"])
		pocclude(r,L.SLAB+.05,L.G1-.07)
	# Nosing band along every opening edge hides the slab edge and frames the void.
	for h in holes_upper():
		for r in nosing(h):pbox("c_2a3140",r,L.SLAB-.03,L.G1+.04)
	# Recessed light strips in the ground-floor ceiling over the corridors (emissive, no extra lights).
	for c in L.CORRIDORS:
		var mid=(c[0]+c[1])*.5
		for x in range(4,int(L.LEN)-4,8):
			var r:=[float(x),mid-.12-3.0,float(x)+5.0,mid+.12-3.0]
			if not hits(r,holes_upper()):pbox("light",r,L.SLAB-.03,L.SLAB,false,["+y"])
			r=[float(x),mid-.12+3.0,float(x)+5.0,mid+.12+3.0]
			if not hits(r,holes_upper()):pbox("light",r,L.SLAB-.03,L.SLAB,false,["+y"])
# Four thin plan rects running just outside each edge of a hole: [rect, side]. The S and N
# rects take the corners; W and E stop 2 cm short of them so no two faces share a plane.
func edges(h:Array)->Array:
	var t:=.12
	return [[[h[0]-t,h[1]-t,h[2]+t,h[1]],"S"],[[h[0]-t,h[3],h[2]+t,h[3]+t],"N"],[[h[0]-t,h[1]+.02,h[0],h[3]-.02],"W"],[[h[2],h[1]+.02,h[2]+t,h[3]-.02],"E"]]
# Edge band of an opening: stands 3 cm proud of the slab edge face into the hole (never coplanar).
func nosing(h:Array)->Array:
	var t:=.12
	var p:=.03
	return [[h[0]-t,h[1]-t,h[2]+t,h[1]+p],[h[0]-t,h[3]-p,h[2]+t,h[3]+t],[h[0]-t,h[1]+p,h[0]+p,h[3]-p],[h[2]-p,h[1]+p,h[2]+t,h[3]-p]]
func hits(r:Array,list:Array)->bool:
	for h in list:
		if not (h[0]>=r[2] or h[2]<=r[0] or h[1]>=r[3] or h[3]<=r[1]):return true
	return false

func dome_square()->Array:
	var d:=L.DOME
	return [d.x-d.z,d.y-d.z,d.x+d.z,d.y+d.z]
func roof():
	var top:=L.ROOF+L.ROOF_T
	var sky:=[]
	# Skylights over the voids (outside the dome).
	for v in L.VOIDS:sky.append(v)
	var holes:=sky.duplicate()
	holes.append(dome_square())
	for r in L.subtract(building(),holes):
		pbox("roof_in",r,L.ROOF,top,false,["+y"])
		plate("c_b8b2a8",r,top)
		pocclude(r,L.ROOF+.05,top-.05)
	for r in L.subtract(sky,[dome_square()]):
		# Glass panes with a steel grid.
		plate("roof_glass",r,top-.04,false)
		for e in nosing(r):pbox("steel",e,L.ROOF-.06,top+.03)
		var x:float=r[0]+3.0
		while x<r[2]-.5:
			pbox("steel",[x-.06,r[1],x+.06,r[3]],top-.2,top)
			x+=3.0
	# The square around the dome with a round opening: a ring plate, top, underside and drum.
	var d:=L.DOME
	var n:=64
	for i in n:
		var a0:=TAU*i/n
		var a1:=TAU*(i+1)/n
		var c0:=Vector2(cos(a0),sin(a0))
		var c1:=Vector2(cos(a1),sin(a1))
		var s0:=c0/maxf(absf(c0.x),absf(c0.y))
		var s1:=c1/maxf(absf(c1.x),absf(c1.y))
		for y in [L.ROOF,top]:
			var up:bool=y==top
			var p:=[Vector2(d.x,d.y)+c0*d.z,Vector2(d.x,d.y)+c1*d.z,Vector2(d.x,d.y)+s1*d.z,Vector2(d.x,d.y)+s0*d.z]
			quad("roof_in" if not up else "c_e9e4dc",L.g(p[0].x,p[0].y,y),L.g(p[1].x,p[1].y,y),L.g(p[2].x,p[2].y,y),L.g(p[3].x,p[3].y,y),Vector3.UP if up else Vector3.DOWN)
		# Drum: the inner face of the round opening.
		var q0:=Vector2(d.x,d.y)+c0*d.z
		var q1:=Vector2(d.x,d.y)+c1*d.z
		var inward:=-L.g(((c0+c1)*.5).x,((c0+c1)*.5).y,0)+L.g(0,0,0)
		quad("column",L.g(q0.x,q0.y,L.ROOF-.6),L.g(q1.x,q1.y,L.ROOF-.6),L.g(q1.x,q1.y,top+.3),L.g(q0.x,q0.y,top+.3),inward.normalized())
		quad("c_ffb72e",L.g(q0.x,q0.y,L.ROOF-.6),L.g(q1.x,q1.y,L.ROOF-.6),L.g(q1.x+c0.x*.25,q1.y+c0.y*.25,L.ROOF-.6),L.g(q0.x+c0.x*.25,q0.y+c0.y*.25,L.ROOF-.6),Vector3.DOWN)

func dome():
	var d:=L.DOME
	var base:=L.ROOF+L.ROOF_T+.3
	var rings:=10
	var seg:=48
	var pts:=[]
	for j in rings+1:
		var phi:=PI*.5*j/rings
		var row:=[]
		var r:float=d.z*cos(phi)
		for i in seg+1:
			var a:=TAU*i/seg
			row.append(L.g(d.x+cos(a)*r,d.y+sin(a)*r,base+L.DOME_RISE*sin(phi)))
		pts.append(row)
	var centre:=L.g(d.x,d.y,base)
	for j in rings:
		for i in seg:
			var a:Vector3=pts[j][i]
			var b:Vector3=pts[j][i+1]
			var c:Vector3=pts[j+1][i+1]
			var e:Vector3=pts[j+1][i]
			var n:=((a+c)*.5-centre).normalized()
			if j==rings-1:
				var s:=surf("roof_glass",a)
				tri(s,a,b,c,n)
			else:quad("roof_glass",a,b,c,e,n)
	# Ribs (meridians) and rings in white steel.
	for i in range(0,seg,3):
		for j in rings:
			rib(pts[j][i],pts[j+1][i],.16)
	for j in range(0,rings,2):
		for i in seg:rib(pts[j][i],pts[j][i+1],.13)
	# Lantern ring at the crown.
	var crown:=L.g(d.x,d.y,base+L.DOME_RISE)
	box("c_ffb72e",crown,Vector3(1.6,.35,1.6))
func rib(a:Vector3,b:Vector3,t:float):
	var dir:=b-a
	var l:=dir.length()
	if l<.01:return
	var x=dir/l
	var up:=Vector3.UP if absf(x.dot(Vector3.UP))<.95 else Vector3.RIGHT
	var z:=x.cross(up).normalized()
	var y=z.cross(x).normalized()
	box("c_f4f1ea",(a+b)*.5,Vector3(l+t*.5,t,t),Basis(x,y,z))

# ------------------------------------------------------------------ walls and facades
const WT=.4
func walls():
	var bot:=L.G0
	var top:=L.ROOF+L.ROOF_T+.6
	# South side (py=0): solid. Inner face 0.1 behind the shop backs.
	wall_run("S",0.0,0.0,L.LEN,[],bot,top)
	# North side: Zaza reaches 85, the rest 76.
	var zaza_back:=L.WIDTH+9.0
	pbox("facade",[0.0,zaza_back+.1,24.8,zaza_back+.1+WT],bot,top-1.0,true)
	pbox("facade",[24.8,L.WIDTH+.1,24.8+WT,zaza_back+.1+WT],bot,top-1.0,true)
	wall_run("N",L.WIDTH,24.8,L.LEN,[[0,139.4,145.8]],bot,top)
	# West side: two-storey glass curtain wall between the shop rows, entrance doors below.
	wall_run("W",0.0,0.0,9.0,[],bot,top)
	wall_run("W",0.0,67.0,L.WIDTH+9.0,[],bot,top)
	curtain("W",0.0,9.0,67.0,[[0,31.0,45.0]])
	# East side: hypermarket back solid, exit doors, food court glass to the terrace.
	wall_run("E",L.LEN,0.0,47.0,[],bot,L.G1)
	wall_run("E",L.LEN,47.0,L.WIDTH,[[0,54.0,66.0]],bot,L.G1)
	wall_run("E",L.LEN,0.0,12.0,[],L.G1,top)
	wall_run("E",L.LEN,64.0,L.WIDTH,[],L.G1,top)
	curtain("E",L.LEN,12.0,64.0,[[1,28.0,48.0]],L.G1)
# A wall along one side of the building from a..b with door openings [floor,from,to].
func wall_run(side:String,at:float,a:float,b:float,doors:Array,y0:float,y1:float):
	var spans:=[[a,b]]
	for dr in doors:
		var fy:=L.level_y(dr[0])
		# The door cut only reaches 3.6 m on its own floor; above it the wall runs on.
		var next:=[]
		for s in spans:
			if dr[2]<=s[0] or dr[1]>=s[1]:next.append(s);continue
			if dr[1]>s[0]:next.append([s[0],dr[1]])
			if dr[2]<s[1]:next.append([dr[2],s[1]])
			side_box(side,at,[dr[1],dr[2]],fy+3.6,y1)
			if fy>y0:side_box(side,at,[dr[1],dr[2]],y0,fy)
			door_frame(side,at,dr[1],dr[2],fy)
		spans=next
	for s in spans:side_box(side,at,s,y0,y1)
func side_box(side:String,at:float,s:Array,y0:float,y1:float):
	if y1-y0<.01:return
	var r:Array
	match side:
		"S":r=[s[0],at-.1-WT,s[1],at-.1]
		"N":r=[s[0],at+.1,s[1],at+.1+WT]
		"W":r=[at-.1-WT,s[0],at-.1,s[1]]
		_:r=[at+.1,s[0],at+.1+WT,s[1]]
	pbox("facade",r,y0,y1,true)
	pocclude(r,y0+.05,y1-.05)
func door_frame(side:String,at:float,a:float,b:float,fy:float):
	# Steel frame and a glass transom over an open entrance.
	var t:=.18
	for x in [a,b]:
		var r:Array
		match side:
			"S","N":r=[x-t,at-.3,x+t,at+.5]
			_:r=[at-.3,x-t,at+.5,x+t]
		pbox("c_2a3140",r,fy,fy+3.6)
	var top:Array
	match side:
		"S","N":top=[a,at-.3,b,at+.5]
		_:top=[at-.3,a,at+.5,b]
	pbox("c_ffb72e",top,fy+3.45,fy+3.75)
	var sill:Array
	match side:
		"S","N":sill=[a,at-.7,b,at+.7]
		_:sill=[at-.7,a,at+.7,b]
	pbox("c_c9d3dc",sill,fy-.03,fy+.01)
# Glass curtain wall from the ground (or y0) to the roof with mullions, doors cut at floor level.
func curtain(side:String,at:float,a:float,b:float,doors:Array,y0:=L.G0):
	var top:=L.ROOF+L.ROOF_T
	var plane:=func(s0:float,s1:float,h0:float,h1:float):
		var r:Array=[at-.16,s0,at-.12,s1] if side=="W" else [at+.12,s0,at+.16,s1]
		pbox("glass",r,h0,h1)
		var cs:=solid((L.g(r[0],r[1],h0)+L.g(r[2],r[3],h1))*.5,(L.g(r[2],r[3],h1)-L.g(r[0],r[1],h0)).abs())
		cs.get_parent()
	var cut:=[]
	for dr in doors:cut.append([dr[1],dr[2],L.level_y(dr[0])])
	# Panes between floor bands.
	var y=y0
	var bands:=[L.G0,L.SLAB,L.G1,top] if y0<L.SLAB else [L.G1,top]
	for i in bands.size()-1:
		var h0:float=bands[i]
		var h1:float=bands[i+1]
		if h1-h0<.6:
			# Slab edge band in the facade.
			var r:Array=[at-.4,a,at+.1,b] if side=="W" else [at-.1,a,at+.4,b]
			pbox("c_2a3140",r,h0-.05,h1+.05,true)
			continue
		var spans:=[[a,b,h0,h1]]
		for c in cut:
			if absf(c[2]-h0)<.1:
				var next:=[]
				for s in spans:
					if c[1]<=s[0] or c[0]>=s[1]:next.append(s);continue
					if c[0]>s[0]:next.append([s[0],c[0],s[2],s[3]])
					if c[1]<s[1]:next.append([c[1],s[1],s[2],s[3]])
					next.append([maxf(c[0],s[0]),minf(c[1],s[1]),h0+3.6,s[3]])
					door_frame(side,at,c[0],c[1],h0)
				spans=next
		for s in spans:plane.call(s[0],s[1],s[2],s[3])
	# Mullions every 2.4 m and transoms every 3 m.
	var m:=a
	while m<=b+.01:
		var r:Array=[at-.22,m-.06,at-.06,m+.06] if side=="W" else [at+.06,m-.06,at+.22,m+.06]
		var skip_door:=false
		for c in cut:
			if m>c[0]+.1 and m<c[1]-.1:skip_door=true
		if skip_door:pbox("c_e9eef2",r,y0+3.6,top)
		else:pbox("c_e9eef2",r,y0,top)
		m+=2.4
	var t:=y0+3.6
	while t<top-.5:
		var r:Array=[at-.2,a,at-.08,b] if side=="W" else [at+.08,a,at+.2,b]
		pbox("c_e9eef2",r,t-.05,t+.05)
		t+=3.0

# ------------------------------------------------------------------ piers between shops
func piers():
	var rows:={}
	for s in L.SHOPS:
		if s.get("island",false) or s.face in ["W","E"]:continue
		if s.front in [L.BAND[0],L.BAND[1]]:continue
		var levels:=[s.floor]
		if s.get("storeys",1)==2:levels=[0,1]
		var w:float=L.width(s)+L.PIER
		for f in levels:
			var key=str(f)+"|"+str(s.front)+"|"+s.face
			if not rows.has(key):rows[key]={}
			# The fast-food fronts from Blender have pilasters 0.55 m proud whose sides share a
			# plane with the shop's side wall; the pier comes forward far enough to hide that seam.
			var proud:=.12
			var asset:String=s.get("asset","")
			if asset!="" and ResourceLoader.exists("res://shops/%s/%s.glb"%[asset,asset]):proud=.565
			for x in [snappedf(s.x0,.01),snappedf(s.x0+w,.01)]:
				rows[key][x]=maxf(rows[key].get(x,0.0),proud)
	for key in rows:
		var parts:PackedStringArray=key.split("|")
		var f:=int(parts[0])
		var front:=float(parts[1])
		var face:=parts[2]
		var y0:=L.level_y(f)
		var y1:=L.SLAB if f==0 else 5.97
		var out:=1.0 if face=="N" else -1.0
		for x in rows[key]:
			if x>L.LEN-.5:continue # the east wall closes the last slot
			var pr:float=rows[key][x]
			var r:=[x-L.PIER*.5,minf(front-out*1.0,front+out*pr),x+L.PIER*.5,maxf(front-out*1.0,front+out*pr)]
			pbox("column",r,y0,y1,true)
			pbox("c_ffb72e",[r[0]-.02,r[1]-.02,r[2]+.02,r[3]+.02],y0,y0+.12)
	# Upper storey: a bulkhead runs over the shopfronts up to the tall roof.
	for row in [[L.SOUTH_FRONT,0.0,L.LEN,"N"],[L.NORTH_FRONT,0.0,L.LEN,"S"]]:
		var front:float=row[0]
		var out:=1.0 if row[3]=="N" else -1.0
		var r:=[row[1],minf(front-out*.3,front+out*.12),row[2],maxf(front-out*.3,front+out*.12)]
		pbox("plaster",r,5.97,L.ROOF,true)
		pbox("c_ffb72e",[r[0],minf(front+out*.12,front+out*.2),r[2],maxf(front+out*.12,front+out*.2)],6.55,6.85)
		pbox("c_2a3140",[r[0],minf(front+out*.12,front+out*.18),r[2],maxf(front+out*.12,front+out*.18)],L.ROOF-.6,L.ROOF)
	# Blocks in the central band: end caps and the spine between the back-to-back shops.
	for b in [[0,37.6,63.2],[0,76.0,88.8],[1,39.2,64.8]]:
		var y0:=L.level_y(b[0])
		var y1:=L.SLAB if b[0]==0 else 6.3
		var xs:=[b[1],b[2]]
		if b[0]==1:xs.append(52.0)
		if b[0]==0 and b[1]==37.6:xs.append(50.4)
		for x in xs:
			var r:=[x-L.PIER*.5,L.BAND[0]-.12,x+L.PIER*.5,L.BAND[1]+.12]
			pbox("column",r,y0,y1,true)
			pbox("c_ffb72e",[r[0]-.02,r[1]-.02,r[2]+.02,r[3]+.02],y0,y0+.12)
		if b[0]==1:
			# Roof cap and cornice over the free-standing upper block.
			pbox("plaster",[b[1]-.4,L.BAND[0]-.12,b[2]+.4,L.BAND[1]+.12],5.97,6.3,true)
			pbox("c_ffb72e",[b[1]-.5,L.BAND[0]-.22,b[2]+.5,L.BAND[1]+.22],6.3,6.5)
			# No occluder inside the blocks: it hid the shops built in them (SEFORIA vanished).
	# Filler between the south row end and the hypermarket.
	pbox("column",[113.6,0.0,116.8,9.12],L.G0,L.SLAB,true)

# ------------------------------------------------------------------ shops
func shop(s:Dictionary):
	var t:=L.origin(s)
	var node:=Node3D.new()
	node.name="Shop_"+str(s.title).replace(" ","_").replace("'","").replace(".","").replace("&","and")
	node.transform=t
	root.add_child(node)
	node.set_meta("store",s.title)
	node.set_meta("kind",s.kind)
	var asset:String=s.get("asset","")
	var dir:="res://shops/"+asset+"/"
	var placed:=false
	if asset!="":
		if ResourceLoader.exists(dir+asset+".glb"):
			placed=own_shop(node,dir,asset)
		elif ResourceLoader.exists(dir+"Static.glb"):
			placed=mac_shop(node,dir,asset)
	if not placed:
		if s.get("island",false):island_placeholder(node,s)
		elif s.kind=="hyper":hyper_placeholder(node,s)
		else:placeholder(node,s)
		stats.placeholders+=1
	else:stats.shops+=1
	# Shops sit under the slab or the roof, which already shade them from the sun: keep their
	# heavy meshes out of the sun's shadow pass (layer 16 is masked off in main.apply).
	if placed and not s.get("island",false):no_sun(node)
	crowd_meta(node,s)
	if not s.get("island",false):
		# The module walls hide whatever lies behind them.
		var fp:=L.footprint(s)
		var y0:=L.level_y(s.floor)
		var y1:=y0+(12.3 if s.get("storeys",1)==2 else 5.8)
		if s.face in ["N","S"]:
			pocclude([fp[0],fp[1],fp[0]+.15,fp[3]],y0+.2,y1)
			pocclude([fp[2]-.15,fp[1],fp[2],fp[3]],y0+.2,y1)
		var back_wall:Array
		match s.face:
			"N":back_wall=[fp[0],fp[1],fp[2],fp[1]+.15]
			"S":back_wall=[fp[0],fp[3]-.15,fp[2],fp[3]]
			"E":back_wall=[fp[0],fp[1],fp[0]+.15,fp[3]]
			_:back_wall=[fp[2]-.15,fp[1],fp[2],fp[3]]
		pocclude(back_wall,y0+.2,y1)

func statics(scene:Node):
	# COL_* meshes become box colliders (collision-proxy convention) and are removed.
	for m in scene.find_children("COL_*","MeshInstance3D",true,false):
		var mi:=m as MeshInstance3D
		var ab:=mi.get_aabb()
		var body:=StaticBody3D.new()
		mi.get_parent().add_child(body)
		body.transform=mi.transform
		var cs:=CollisionShape3D.new()
		cs.shape=BoxShape3D.new()
		cs.shape.size=ab.size
		cs.position=ab.get_center()
		body.add_child(cs)
		mi.free()
	merge(scene)
# One mesh per material for a whole shop: the Blender shops arrive as hundreds of small
# objects (planks, trims, shelves), each its own draw call. Merged, a shop costs a few dozen.
func merge(scene:Node3D):
	var groups:={}
	var order:=[]
	var gone:=[]
	for m in scene.find_children("*","MeshInstance3D",true,false):
		var mi:=m as MeshInstance3D
		if mi.mesh==null or mi.skeleton!=NodePath("") and mi.get_node_or_null(mi.skeleton) is Skeleton3D:continue
		var t:=_rel(scene,mi)
		# Size class keeps the old fade-out: small details vanish at 26 m and cast no shadow.
		var size:=mi.mesh.get_aabb().size.length()*t.basis.get_scale().x
		var cls:=0 if size<.7 else (1 if size<2.2 else (2 if size<5.0 else 3))
		for i in mi.mesh.get_surface_count():
			var mt:Material=mi.material_override
			if mt==null:mt=mi.get_surface_override_material(i)
			if mt==null:mt=mi.mesh.surface_get_material(i)
			var fmt:int=mi.mesh.surface_get_format(i)&(Mesh.ARRAY_FORMAT_TANGENT|Mesh.ARRAY_FORMAT_COLOR|Mesh.ARRAY_FORMAT_TEX_UV|Mesh.ARRAY_FORMAT_TEX_UV2)
			var key:=str(mt.get_instance_id() if mt else 0)+"|"+str(fmt)+"|"+str(cls)
			if not groups.has(key):
				groups[key]={"mat":mt,"parts":[],"cls":cls}
				order.append(key)
			groups[key].parts.append([mi.mesh,i,t])
		gone.append(mi)
	# Transforms are all read before anything is taken out of the tree.
	for mi in gone:
		if is_instance_valid(mi) and mi.get_parent():
			mi.get_parent().remove_child(mi)
			mi.queue_free()
	for key in order:
		var st:=SurfaceTool.new()
		for part in groups[key].parts:st.append_from(part[0],part[1],part[2])
		st.index()
		var arrays:=st.commit_to_arrays()
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX]==null:continue
		# Automatic LODs for the merged mesh (the shops total ~8 M triangles at full detail).
		var im:=ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},groups[key].mat)
		if arrays[Mesh.ARRAY_INDEX] and arrays[Mesh.ARRAY_INDEX].size()>900:im.generate_lods(25.0,60.0,[])
		var mesh:=im.get_mesh()
		var v:=MeshInstance3D.new()
		v.mesh=mesh
		v.material_override=groups[key].mat
		v.name="Merged"
		var cls:int=groups[key].cls
		if cls<3:
			v.visibility_range_end=[26.0,48.0,80.0][cls]
			v.visibility_range_end_margin=4.0
			v.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if cls==0:v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scene.add_child(v)
		stats.merged=stats.get("merged",0)+1
# Small details fade out with distance: shop interiors are dense.
func tune(scene:Node):
	for m in scene.find_children("*","MeshInstance3D",true,false):
		var mi:=m as MeshInstance3D
		if mi.mesh==null:continue
		var size:=mi.get_aabb().size.length()*mi.global_basis.get_scale().x if mi.is_inside_tree() else mi.get_aabb().size.length()
		if size<.7:
			mi.visibility_range_end=26.0
			mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif size<2.2:mi.visibility_range_end=48.0
		elif size<5.0:mi.visibility_range_end=80.0
		if mi.visibility_range_end>0:
			mi.visibility_range_end_margin=4.0
			mi.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

# A shop's static part, merged with LODs, is cached next to its GLB (_baked_*.scn) and rebuilt
# whenever the GLB is newer, so a new or re-exported shop is picked up on the next start.
func baked(src:String,out:String,make:Callable)->Node3D:
	if ResourceLoader.exists(out) and fresh(src,out):
		var cached=load(out)
		if cached is PackedScene:return cached.instantiate()
	var made:Node3D=make.call()
	for n in made.find_children("*","",true,false):n.owner=made
	var ps:=PackedScene.new()
	if ps.pack(made)==OK:ResourceSaver.save(ps,out,ResourceSaver.FLAG_COMPRESS)
	return made
func fresh(src:String,out:String)->bool:
	if not OS.has_feature("editor"):return true
	return FileAccess.get_modified_time(out)>=FileAccess.get_modified_time(src)

func own_shop(node:Node3D,dir:String,asset:String)->bool:
	var glb:=dir+asset+".glb"
	var scene:=baked(glb,dir+"_baked_static.scn",func():
		var s:Node3D=load(glb).instantiate()
		statics(s)
		return s)
	node.add_child(scene)
	shop_lights(node,12.0,9.0,4.9)
	var path:=dir+"props.json"
	if FileAccess.file_exists(path):
		var data=JSON.parse_string(FileAccess.get_file_as_string(path))
		for p in data:
			var ps:="%sprops/%s.glb"%[dir,str(p.type)]
			if not ResourceLoader.exists(ps):continue
			var m:Array=p.matrix
			var b:=Basis(Vector3(m[0][0],m[1][0],m[2][0]),Vector3(m[0][1],m[1][1],m[2][1]),Vector3(m[0][2],m[1][2],m[2][2]))
			var local:=Transform3D(C*b*C.inverse(),C*Vector3(m[0][3],m[1][3],m[2][3]))
			var model:Node3D=load(ps).instantiate()
			glb_prop(model,node.global_transform*local,str(p.type),str(p.type))
	return true

func mac_shop(node:Node3D,dir:String,asset:String)->bool:
	var scene:=baked(dir+"Static.glb",dir+"_baked_static.scn",func():
		var s:Node3D=load(dir+"Static.glb").instantiate()
		statics(s)
		return s)
	if asset=="Nubi":
		# NUBI's origin is the centre of its doorstep: move it into the 12 m module and frame it.
		scene.position=Vector3(6.0,0,0)
		node.add_child(scene)
		nubi(node)
	else:
		node.add_child(scene)
	var sz:=Vector2(24.0,18.0) if asset=="Zaza" else Vector2(12.0,9.0)
	shop_lights(node,sz.x,sz.y,5.15)
	if asset=="Zaza":shop_lights(node,sz.x,sz.y,11.55,true)
	if ResourceLoader.exists(dir+"Decor.glb"):
		var decor:Node3D=load(dir+"Decor.glb").instantiate()
		node.add_child(decor)
		for p in decor.find_children("PROP_*","Node3D",true,false):
			if not p.get_parent() or p.get_parent().name.begins_with("PROP_"):continue
			var t:Transform3D=p.global_transform
			p.get_parent().remove_child(p)
			var key=String(p.name).trim_prefix("PROP_").split(".")[0]
			p.transform=Transform3D.IDENTITY
			glb_prop(p,t,key,key)
		# What is left after the props (shelves, trims, dressing) is merged and cached.
		node.remove_child(decor)
		var rest:=baked(dir+"Decor.glb",dir+"_baked_decor.scn",func():
			merge(decor)
			return decor)
		if rest!=decor:decor.queue_free()
		node.add_child(rest)
	return true
func nubi(node:Node3D):
	# Colliders from NubiModul.tscn (the GLB has none), shifted by the same 6 m.
	var o:=Vector3(6.0,0,0)
	for c in [[Vector3(-5.25,2.38,-3.8),Vector3(.23,4.75,7.6)],[Vector3(5.25,2.38,-3.8),Vector3(.23,4.75,7.6)],
		[Vector3(0,2.38,-7.56),Vector3(10.5,4.75,.24)],[Vector3(-3.55,1.6,-.02),Vector3(2.55,3.2,.22)],
		[Vector3(3.55,1.6,-.02),Vector3(2.55,3.2,.22)],[Vector3(-4.33,.75,-3.42),Vector3(1.05,1.5,5.1)],[Vector3(0,.55,-3.67),Vector3(2.7,1.1,1.8)]]:
		var b:=StaticBody3D.new()
		node.add_child(b)
		b.position=o+c[0]
		w.collider(b,c[1])
	# Frame: side fillers to the 12 m module, a lid over its 5.1 m roof up to the slab.
	var t:=node.global_transform
	var put:=func(id:String,a:Vector3,b:Vector3):
		box(id,t*((a+b)*.5),(b-a).abs(),t.basis,true)
	put.call("plaster",Vector3(0,0,-9.0),Vector3(.56,5.97,0))
	put.call("plaster",Vector3(11.44,0,-9.0),Vector3(12.0,5.97,0))
	put.call("plaster",Vector3(.56,5.12,-9.0),Vector3(11.44,5.97,-.02))
	put.call("c_ffb72e",Vector3(.56,5.12,-.05),Vector3(11.44,5.2,.02))
	# The floor of the module behind NUBI's own floor slab edges.
	put.call("floor_shop",Vector3(.56,-.05,-9.0),Vector3(11.44,-.01,-8.0))

# A free prop made from a GLB node: collider from its COL_ boxes, registered with the world's props.
func glb_prop(model:Node3D,t:Transform3D,key:String,title:String):
	var body:=preload("res://scripts/prop.gd").new()
	var shapes:=0
	var box_all:=AABB()
	var first:=true
	body.transform=t
	body.add_child(model)
	for c in model.find_children("COL_*","MeshInstance3D",true,false):
		var mi:=c as MeshInstance3D
		var ab:=mi.get_aabb()
		var rel:Transform3D=model.transform*_rel(model,mi)*Transform3D(Basis(),ab.get_center())
		var cs:=CollisionShape3D.new()
		cs.shape=BoxShape3D.new()
		var sc:=rel.basis.get_scale()
		cs.shape.size=(ab.size*sc).abs().max(Vector3.ONE*.04)
		cs.transform=Transform3D(rel.basis.orthonormalized(),rel.origin)
		body.add_child(cs)
		var bb:=AABB(rel.origin-cs.shape.size*.5,cs.shape.size)
		box_all=bb if first else box_all.merge(bb)
		first=false
		shapes+=1
		mi.free()
	if shapes==0:
		var ab:=AABB()
		var f:=true
		for c in model.find_children("*","MeshInstance3D",true,false):
			var mi:=c as MeshInstance3D
			var bb:AABB=model.transform*_rel(model,mi)*mi.get_aabb()
			ab=bb if f else ab.merge(bb)
			f=false
		if f:ab=AABB(Vector3(-.1,0,-.1),Vector3(.2,.2,.2))
		var cs:=CollisionShape3D.new()
		cs.shape=BoxShape3D.new()
		cs.shape.size=ab.size.max(Vector3.ONE*.05)
		cs.position=ab.get_center()
		body.add_child(cs)
		box_all=ab
	var dims:=box_all.size
	body.key=key
	body.title=title.capitalize()
	body.dims=dims
	body.home=t
	var vol:=dims.x*dims.y*dims.z
	body.mass=clampf(vol*90.0,.3,28.0)
	body.can_sleep=true
	body.sleeping=true
	body.shade=w.shade(maxf(dims.x,.2)*1.5,maxf(dims.z,.2)*1.5)
	body.shade.position=t.origin+Vector3.UP*.016
	tune(model)
	w.add_child(body)
	w.props.append(body)
	stats.props+=1
	return body
func _rel(top:Node3D,n:Node3D)->Transform3D:
	var t:=Transform3D.IDENTITY
	var cur:Node=n
	while cur and cur!=top:
		t=cur.transform*t
		cur=cur.get_parent()
	return t

# One row of lamps down the middle of the shop (two per 12 m module). They only light the
# shop, so they fade out early: far shops cost nothing on the GPU.
func shop_lights(node:Node3D,wd:float,dp:float,h:float,upper:=false):
	var cols:=int(ceil(wd/6.5))
	for i in cols:
		var p:=node.global_transform*Vector3(wd*(i+.5)/cols,h,-dp*.5)
		w.lamp(p,"ffe6c6",1.9,7.8)
		var l:OmniLight3D=w.lights[-1]
		l.distance_fade_begin=13.0
		l.distance_fade_length=5.0
		stats.lights+=1

func no_sun(n:Node):
	for g in n.find_children("*","GeometryInstance3D",true,false):g.layers|=16

# Placeholder room: walls, ceiling, floor, glazed front with a central doorway, fascia with the
# parody name, a counter and a few display tables. Replaced as soon as the real shop exists.
func placeholder(node:Node3D,s:Dictionary):
	var wd:float=L.width(s)
	var dp:float=s.get("depth",L.DEPTH)
	var t:=node.global_transform
	var col:String=s.get("color","3a6ea5")
	var put:=func(id:String,a:Vector3,b:Vector3,collide:=true):
		box(id,t*((a+b)*.5),(b-a).abs(),t.basis,collide)
	put.call("floor_shop",Vector3(0,-.12,-dp),Vector3(wd,0,0),false)
	solid(t*Vector3(wd*.5,-.06,-dp*.5),Vector3(wd,.12,dp),t.basis)
	put.call("plaster",Vector3(0,0,-dp),Vector3(.2,5.9,-.3))
	put.call("plaster",Vector3(wd-.2,0,-dp),Vector3(wd,5.9,-.3))
	put.call("plaster",Vector3(.2,0,-dp),Vector3(wd-.2,5.9,-dp+.2))
	put.call("ceiling",Vector3(0,5.9,-dp),Vector3(wd,5.95,-.3),false)
	# Brand wall at the back and a counter.
	put.call("c_"+col,Vector3(1.2,.6,-dp+.2),Vector3(wd-1.2,4.6,-dp+.26),false)
	put.call("c_"+col,Vector3(wd*.5-2.0,0,-dp+1.4),Vector3(wd*.5+2.0,1.05,-dp+2.2))
	put.call("c_f4f1ea",Vector3(wd*.5-2.1,1.05,-dp+1.35),Vector3(wd*.5+2.1,1.12,-dp+2.25),false)
	for k in int(wd/6.0):
		var cx:=6.0*k+3.0
		put.call("c_f4f1ea",Vector3(cx-1.0,0,-dp*.55-.6),Vector3(cx+1.0,.85,-dp*.55+.6))
		put.call("c_"+col,Vector3(cx-1.05,.85,-dp*.55-.65),Vector3(cx+1.05,.9,-dp*.55+.65),false)
	# Front: fascia band and glass either side of the doorway.
	put.call("c_"+col,Vector3(0,4.4,-.3),Vector3(wd,5.97,0))
	put.call("c_ffb72e",Vector3(0,4.36,-.32),Vector3(wd,4.44,.02),false)
	var door:=minf(4.4,wd*.4)
	var d0:=wd*.5-door*.5
	var d1:=wd*.5+door*.5
	for g in [[.2,d0],[d1,wd-.2]]:
		pane(t,Vector3(g[0],0,-.16),Vector3(g[1],4.36,-.12))
		put.call("c_2a3140",Vector3(g[0],0,-.2),Vector3(g[1],.18,-.08))
	for x in [d0,d1]:put.call("c_2a3140",Vector3(x-.06,0,-.22),Vector3(x+.06,4.4,-.06))
	var title=w.label(node,Vector3(wd*.5,5.2,.05),s.title,.82,"ffffff",18)
	title.modulate=Color("ffffff") if Color(col).get_luminance()<.6 else Color("1d1d22")
	title.outline_modulate=Color(col).darkened(.45)
	var soon=w.label(node,Vector3(wd*.5,3.3,-dp+.3),"OPENING SOON",.42,"ffffff",10)
	soon.visibility_range_end=28.0
	shop_lights(node,wd,dp,5.0)
# A glass pane that can be shattered by a heavy throw (glass.gd), as in the old shopfronts.
func pane(t:Transform3D,a:Vector3,b:Vector3):
	var c:=t*((a+b)*.5)
	var size:=(b-a).abs()
	box("glass",c,size,t.basis)
	var body:=StaticBody3D.new()
	body.transform=Transform3D(t.basis,c)
	body.add_to_group("pane")
	root.add_child(body)
	w.collider(body,size)

func island_placeholder(node:Node3D,s:Dictionary):
	# Module 12 x 9, front looks along local +Z. Core, wrap-around counter and a canopy with the name.
	var t:=node.global_transform
	var col:String=s.get("color","d62300")
	# Drawn for 12 x 9 and scaled to the island's "size" (slim stands keep 12 x 9 proportions).
	var sz:Vector2=s.get("size",Vector2(12.0,9.0))
	var k:=Vector3(sz.x/12.0,1.0,sz.y/9.0)
	var put:=func(id:String,a:Vector3,b:Vector3,collide:=true):
		box(id,t*((a+b)*.5*k),((b-a)*k).abs(),t.basis,collide)
	put.call("c_f4f1ea",Vector3(.3,0,-8.7),Vector3(11.7,.11,-.3))
	put.call("c_"+col,Vector3(3.0,.11,-6.5),Vector3(9.0,3.4,-3.2))
	for side in [[Vector3(1.4,.11,-1.6),Vector3(10.6,1.08,-1.0)],[Vector3(1.4,.11,-8.0),Vector3(10.6,1.08,-7.4)],
		[Vector3(1.0,.11,-8.0),Vector3(1.6,1.08,-1.0)],[Vector3(10.4,.11,-8.0),Vector3(11.0,1.08,-1.0)]]:
		put.call("c_f4f1ea",side[0],side[1])
		put.call("c_"+col,side[0]+Vector3(-.03,.97,-.03),side[1]+Vector3(.03,.05,.03),false)
	for p in [Vector3(1.2,0,-1.2),Vector3(10.8,0,-1.2),Vector3(1.2,0,-7.8),Vector3(10.8,0,-7.8)]:
		put.call("c_2a3140",p+Vector3(-.12,.11,-.12),p+Vector3(.12,3.6,.12))
	put.call("c_"+col,Vector3(.8,3.6,-8.2),Vector3(11.2,4.1,-.8),false)
	put.call("c_ffb72e",Vector3(.75,3.55,-8.25),Vector3(11.25,3.62,-.75),false)
	for side in [[Vector3(6.0,3.85,-.78),0.0],[Vector3(6.0,3.85,-8.22),PI],[Vector3(.78,3.85,-4.5),-PI*.5],[Vector3(11.22,3.85,-4.5),PI*.5]]:
		var lab=w.label(node,side[0]*k,s.title,.55*minf(1.0,sz.x/9.0),"ffffff",14)
		lab.rotation.y=side[1]
	w.lamp(t*(Vector3(6,3.2,-4.5)*k),"ffe6c6",1.4,7.0)
	stats.lights+=1

func hyper_placeholder(node:Node3D,s:Dictionary):
	# Large hall: local x along the front (span), depth toward -Z.
	var wd:float=s.span
	var dp:float=s.depth
	var t:=node.global_transform
	var col:String=s.get("color","1f4fa3")
	var put:=func(id:String,a:Vector3,b:Vector3,collide:=true):
		box(id,t*((a+b)*.5),(b-a).abs(),t.basis,collide)
	put.call("floor_shop",Vector3(0,-.12,-dp),Vector3(wd,0,0),false)
	solid(t*Vector3(wd*.5,-.06,-dp*.5),Vector3(wd,.12,dp),t.basis)
	put.call("ceiling",Vector3(0,5.9,-dp),Vector3(wd,5.95,0),false)
	put.call("plaster",Vector3(0,0,-dp),Vector3(.2,5.9,0))
	put.call("plaster",Vector3(wd-.2,0,-dp),Vector3(wd,5.9,0))
	# The front: the part beside the south row (local x 38..47, py 0..9) is a solid wall.
	put.call("c_"+col,Vector3(38.0,0,-.3),Vector3(wd,5.97,0))
	put.call("c_"+col,Vector3(0,4.4,-.3),Vector3(38.0,5.97,0))
	put.call("c_ffb72e",Vector3(0,4.36,-.32),Vector3(38.0,4.44,.02),false)
	# Glass with two wide entrances.
	for g in [[.2,6.0],[16.0,22.0],[32.0,37.8]]:
		pane(t,Vector3(g[0],0,-.16),Vector3(g[1],4.36,-.12))
	for x in [6.0,16.0,22.0,32.0]:put.call("c_2a3140",Vector3(x-.08,0,-.24),Vector3(x+.08,4.4,-.04))
	var title=w.label(node,Vector3(19.0,5.18,.05),s.title,1.1,"ffffff",22)
	title.outline_modulate=Color(col).darkened(.5)
	# Gondolas with goods, checkouts by the entrance.
	var goods:=["CerealBox","MilkCarton","Juice","Crunch","Cola","Fizz","Pudding","Kit"]
	var gi:=0
	for row in 5:
		var z:=-9.0-row*4.0
		for seg in [[3.0,17.0],[21.0,35.0]]:
			put.call("c_f4f1ea",Vector3(seg[0],0,z-.6),Vector3(seg[1],1.9,z+.6))
			put.call("c_"+col,Vector3(seg[0]-.05,1.9,z-.65),Vector3(seg[1]+.05,2.05,z+.65),false)
			put.call("c_f4f1ea",Vector3(seg[0],.86,z+.6),Vector3(seg[1],.92,z+1.0))
			for k in 4:
				var id:String=goods[gi%goods.size()]
				gi+=1
				if not w.models.has(id):continue
				var p:=t*Vector3(seg[0]+1.6+k*3.6,.93,z+.8)
				var ob=w.movable(id,p,.4,1.0,t.basis.get_euler().y)
				ob.displayed=true
	for k in 4:
		var x=7.0+k*3.0
		put.call("c_2a3140",Vector3(x,0,-4.4),Vector3(x+1.1,.95,-2.6))
		put.call("c_f4f1ea",Vector3(x-.02,.95,-4.42),Vector3(x+1.12,1.0,-2.58),false)
	for i in 3:
		for j in 2:
			w.lamp(t*Vector3(7.0+i*12.0,5.0,-8.0-j*12.0),"f4f6ff",1.6,10.0)
			stats.lights+=1

# Crowd metadata in the shop's local frame: entrance, browse spots, staff spots, seats.
func crowd_meta(node:Node3D,s:Dictionary):
	var browse:=[]
	var staff:=[]
	var entrance:Vector3
	if s.get("island",false):
		var sz:Vector2=s.get("size",Vector2(12.0,9.0))
		var k:=Vector3(sz.x/12.0,1.0,sz.y/9.0)
		entrance=Vector3(6.0*k.x,0,1.4)
		staff=[[Vector3(6.0,.11,-2.2)*k,PI],[Vector3(6.0,.11,-6.9)*k,0.0]]
		browse=[Vector3(3.0*k.x,0,1.0),Vector3(9.0*k.x,0,1.0),Vector3(-1.2,0,-4.5*k.z),Vector3(sz.x+1.2,0,-4.5*k.z)]
	elif s.kind=="hyper":
		entrance=Vector3(19.0,0,1.5)
		staff=[[Vector3(7.5,0,-3.5),PI*.5],[Vector3(10.5,0,-3.5),PI*.5],[Vector3(13.5,0,-3.5),PI*.5],[Vector3(16.5,0,-3.5),PI*.5]]
		for k in 6:browse.append(Vector3(4.0+k*5.6,0,-7.0-(k%3)*4.0))
	else:
		var wd:float=L.width(s)
		var dp:float=s.get("depth",L.DEPTH)
		entrance=Vector3(wd*.5,0,1.2)
		staff=[[Vector3(wd*.5,0,-dp+.9),0.0]]
		for k in maxi(2,s.mods*3):
			browse.append(Vector3(2.5+(wd-5.0)*float(k)/maxf(1.0,s.mods*3-1),0,-2.4-(k%2)*1.6))
	node.set_meta("entrance",entrance)
	node.set_meta("browse",browse)
	node.set_meta("staff",staff)
	node.set_meta("seats",[])
	var uni:String=s.get("color","147587")
	if Color(uni).get_luminance()>.8:uni="2a3140"
	node.set_meta("staff_color",uni)

# ------------------------------------------------------------------ escalators
var cube:BoxMesh
func escalator(e:Dictionary):
	var b:Vector2=e.bottom
	var d:Vector2=e.dir
	var top:=b+d*L.RUN
	var g:=Node3D.new()
	g.name="Escalator_"+e.id
	root.add_child(g)
	g.position=L.g(top.x,top.y,L.G1)
	g.rotation.y=atan2(-d.y,-d.x)
	var gt:=g.global_transform
	var run:=L.RUN
	var delta:=Vector3(run,-L.H,0)
	var rot:=Basis(Vector3.BACK,-atan2(L.H,run))
	if cube==null:
		cube=BoxMesh.new()
		cube.size=Vector3.ONE
	var put:=func(id:String,c:Vector3,size:Vector3,basis:=Basis.IDENTITY,collide:=false):
		box(id,gt*c,size,gt.basis*basis,collide)
	# Clad base under the high end so nobody walks under the truss.
	# Pulled 2 m out past the high end (user's request) so the base reads as a block in front.
	var reach:=run*(1.0-2.3/L.H)
	var pull:=2.0
	put.call("plaster",Vector3(reach*.5-pull,-L.H+.95,0),Vector3(reach,1.9,5.0),Basis.IDENTITY,true)
	put.call("c_ffb72e",Vector3(reach*.5-pull,-L.H+1.92,0),Vector3(reach,.06,5.06))
	for lane in [-1.31,1.31]:
		var start:=Vector3(0,0,lane)
		var ramp:=StaticBody3D.new()
		g.add_child(ramp)
		ramp.transform=Transform3D(rot,start+delta*.5-rot.y*.179)
		w.collider(ramp,Vector3(delta.length(),.37,2.49))
		var dir:=1.0 if lane<0 else -1.0
		ramp.constant_linear_velocity=gt.basis*delta.normalized()*dir*2.15
		var belt:=MultiMeshInstance3D.new()
		belt.name="Down" if dir>0 else "Up"
		belt.set_script(preload("res://scripts/escalator.gd"))
		belt.direction=dir
		belt.run=run
		belt.position=start
		belt.material_override=mat("belt")
		belt.multimesh=MultiMesh.new()
		belt.multimesh.transform_format=MultiMesh.TRANSFORM_3D
		belt.multimesh.use_colors=true
		belt.multimesh.mesh=cube
		belt.multimesh.instance_count=68
		g.add_child(belt)
		belt.draw_steps()
		for i in [0,1]:
			var landing=start+delta*i+Vector3((2*i-1)*.49,.018,0)
			put.call("tread",landing,Vector3(.99,.035,2.49))
			put.call("c_ffb72e",landing+Vector3(0,.022,0),Vector3(.118,.025,2.37))
		# Truss under the steps.
		var mid=start+delta*.5-rot.y*.55
		put.call("steel",mid,Vector3(delta.length(),.65,2.45),rot)
	for side in [-2.61,0.0,2.61]:
		var a:=Vector3(0,0,side)
		var bb:=a+delta
		var up:=Vector3.UP
		var mid=(a+bb)*.5
		var l:=delta.length()
		put.call("glass",mid+rot.y*.95,Vector3(l,1.0,.05),rot,true)
		put.call("c_1d2433",mid+rot.y*1.48,Vector3(l+.2,.13,.2),rot)
		put.call("c_ffb72e",mid+rot.y*1.4,Vector3(l+.18,.05,.185),rot)
		put.call("c_c9d3dc",mid-rot.y*.3,Vector3(l,.65,.23),rot)
		put.call("light",mid-rot.y*.62,Vector3(l,.07,.24),rot)
		for i in 2:
			var p:=a.lerp(bb,i)
			put.call("c_1d2433",p+up*.55,Vector3(.24,1.16,.231))

# ------------------------------------------------------------------ railings
func railings():
	for v in L.VOIDS:rail_rect(v,[])
	for e in L.ESCALATORS:
		var h:=L.escalator_hole(e)
		var d:Vector2=e.dir
		var open:="E" if d.x>0 else ("W" if d.x<0 else ("N" if d.y>0 else "S"))
		rail_rect(h,[open])
func rail_rect(h:Array,skip:Array):
	for e in edges(h):
		if e[1] in skip:continue
		var r:Array=e[0]
		var y=L.G1
		pbox("glass",r,y+.15,y+1.08)
		pbox("c_1d2433",[r[0]-.03,r[1]-.03,r[2]+.03,r[3]+.03],y+1.08,y+1.16)
		pbox("c_ffb72e",[r[0]-.04,r[1]-.04,r[2]+.04,r[3]+.04],y+1.16,y+1.19)
		pbox("c_2a3140",r,y+.04,y+.15)
		var a:=L.g(r[0],r[1],y)
		var b:=L.g(r[2],r[3],y+1.15)
		solid((a+b)*.5,(b-a).abs()+Vector3(.02,0,.02))
		# Posts every 2 m.
		var horizontal:bool=r[2]-r[0]>r[3]-r[1]
		var len:float=(r[2]-r[0]) if horizontal else (r[3]-r[1])
		var n:=int(len/2.0)
		for i in n+1:
			var f:=float(i)/maxf(1,n)
			var px:float=lerpf(r[0],r[2],f) if horizontal else (r[0]+r[2])*.5
			var py:float=(r[1]+r[3])*.5 if horizontal else lerpf(r[1],r[3],f)
			pbox("c_1d2433",[px-.04,py-.04,px+.04,py+.04],y+.04,y+1.08)

# ------------------------------------------------------------------ terraces and outdoors
func terraces():
	var t:=L.TERRACE
	# Deck starts past the facade wall (its top at the floor line would fight with the deck).
	var deck:=[t[0]+.5,t[1],t[2],t[3]]
	pbox("deck",deck,L.G1-.4,L.G1,true)
	for e in edges(deck):
		if e[1]=="W":continue
		var r:Array=e[0]
		pbox("glass",r,L.G1+.15,L.G1+1.08)
		pbox("c_1d2433",[r[0]-.03,r[1]-.03,r[2]+.03,r[3]+.03],L.G1+1.08,L.G1+1.16)
		var a:=L.g(r[0],r[1],L.G1)
		var b:=L.g(r[2],r[3],L.G1+1.15)
		solid((a+b)*.5,(b-a).abs())
	var x=t[0]+3.0
	while x<t[2]:
		var y=t[1]+3.0
		while y<t[3]:
			pbox("column",[x-.3,y-.3,x+.3,y+.3],L.G0,L.G1-.4,true)
			y+=13.0
		x+=8.0
	# Outdoor tables on the terrace for the displayed goods.
	var tu:=L.TUCANO_TERRACE
	pbox("deck",tu,L.G0,L.G0+.12,true)
	for e in edges(tu):
		if e[1]=="S":continue
		pbox("c_1d2433",e[0],L.G0+.12,L.G0+1.0,true)
func outdoors():
	var outside:=[[-40.0,-35.0,203.0,125.0]]
	var inner:=[[-.5,-.5,L.LEN+.5,L.WIDTH+.5],[-.5,L.WIDTH,25.3,L.WIDTH+9.6],L.TUCANO_TERRACE,L.TERRACE]
	for r in L.subtract(outside,inner):
		plate("pavement" if r[0]>-20 and r[2]<170 and r[1]>-20 and r[3]<105 else "grass",r,L.G0-.01)
	solid(L.g(75.0,45.0,L.G0-.5),Vector3(230,1.0,160))
	# Planters and lamp posts along the west plaza.
	for py in [8.0,20.0,56.0,68.0]:
		pbox("c_8c6a4e",[-9.0,py-1.5,-6.0,py+1.5],L.G0,L.G0+.7,true)
		pbox("grass",[-8.8,py-1.3,-6.2,py+1.3],L.G0+.7,L.G0+.75)
	for py in [26.0,50.0]:
		pbox("c_1d2433",[-12.1,py-.1,-11.9,py+.1],L.G0,L.G0+5.0,true)
		pbox("glow",[-12.4,py-.4,-11.6,py+.4],L.G0+5.0,L.G0+5.3)
	# AFI letters over the main entrance.
	var sign=w.label(root,L.g(-.9,38.0,L.G1+4.0),"AFI  BRASOV",2.6,"ffb72e",40)
	sign.rotation.y=-PI*.5

func lights():
	# Ground floor: corridor lamps under the slab (no shadows), the band and the exit hall.
	for c in L.CORRIDORS:
		var mid:float=(c[0]+c[1])*.5
		for x in range(8,int(L.LEN),16):
			if x>114 and c[0]<20:continue
			w.lamp(L.g(float(x),mid,L.G0+5.0),"fff0dc",1.7,13.0)
			stats.lights+=1
	for x in [4.0,36.4,69.8,102.8]:
		w.lamp(L.g(x,38.0,L.G0+5.0),"fff0dc",1.5,11.0)
		stats.lights+=1
	for p in [Vector2(124.8,58.0),Vector2(140.0,60.0)]:
		w.lamp(L.g(p.x,p.y,L.G0+5.0),"fff0dc",1.6,12.0)
		stats.lights+=1
	# Upper floor: tall space, pendant lamps at 8 m, food court lamps.
	for c in [[12.0,"S"],[64.0,"N"]]:
		for x in range(10,104,16):
			w.lamp(L.g(float(x),c[0],L.G1+7.5),"fff0dc",2.0,15.0)
			stats.lights+=1
	for p in [Vector2(112.8,20.0),Vector2(136.8,20.0),Vector2(112.8,44.0),Vector2(136.8,44.0),Vector2(112.8,60.0),Vector2(136.8,60.0)]:
		w.lamp(L.g(p.x,p.y,L.G1+7.5),"ffe9cc",2.1,16.0)
		stats.lights+=1
	# Dome: a warm wash under the glass.
	w.lamp(L.g(L.DOME.x,L.DOME.y,L.ROOF-1.0),"fff3e0",2.6,26.0)
	stats.lights+=1

# Navigation mesh baked from the static colliders (async) for the crowd and the guards.
var region:NavigationRegion3D
func navigation():
	region=NavigationRegion3D.new()
	region.name="Navigation"
	var nm:=NavigationMesh.new()
	nm.agent_height=1.5
	nm.agent_radius=.5
	nm.agent_max_climb=.25
	nm.agent_max_slope=40.0
	nm.cell_size=.25
	nm.cell_height=.25
	nm.geometry_parsed_geometry_type=NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask=1
	var lo:=L.g(-20.0,L.WIDTH+20.0,L.G0-1.0)
	var hi:=L.g(L.LEN+20.0,-20.0,L.G1+3.0)
	nm.filter_baking_aabb=AABB(lo,hi-lo)
	root.add_child(region)
	var source:=NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm,source,w)
	NavigationServer3D.bake_from_source_geometry_data_async(nm,source,func():
		region.navigation_mesh=nm
		w.set_meta("nav_ready",true)
		print("AFI navigation polygons ",nm.get_polygon_count()))
