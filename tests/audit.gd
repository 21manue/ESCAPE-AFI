extends RefCounted
# Finds furniture that intersects other furniture and objects hanging in the air.
# Prints one line per problem: group, ids, world position and the measured overlap or gap.
const SKIP=["Blob","Rug","Ivy","Cascade","Botanic","Lamp","T_TrackSpot","T_RingLamp","T_PendantGlobe","T_PendantCone","T_StringLights",
	"Menu","MenuRed","MenuOrange","MenuGreen","MenuPurple","FloorLamp","Grass","GrassTuft","FlowerBed","Bush","TreeRound","TreeAutumn",
	"TreeBlossom","TreePine","TreeTall","Mountain","Cloud","Building","Road","Car","Bulbs"]
const AIR=["Sign","Menu","Lamp","Spot","Pendant","Ring","Light","Neon","Clock","Ivy","Cascade","Shelf","Wall","Screen","TV","Mirror","Frame","Poster","Halo"]
func run(g):
	var tree=g.get_tree()
	g.settings.quality=0
	g.apply(true)
	for i in 10:await RenderingServer.frame_post_draw
	g.action("start")
	for i in 120:await RenderingServer.frame_post_draw
	var items=[]
	for inst in g.world.find_children("Kit_*","MultiMeshInstance3D",true,false):
		var id=str(inst.name).trim_prefix("Kit_")
		if id.get_slice("_",id.get_slice_count("_")-1).is_valid_int():id=id.substr(0,id.rfind("_"))
		if id in SKIP:continue
		var mm=inst.multimesh
		var local=mm.mesh.get_aabb()
		for i in mm.instance_count:
			var xf=inst.global_transform*mm.get_instance_transform(i)
			var box=xf*local
			if box.size.y<.12 or box.size.x*box.size.z>30 or box.size.y>4.5:continue
			items.append({"id":id,"box":box,"group":str(inst.get_parent().name),"prop":false})
	# Single placed models (benches, plants, vending machines) are plain MeshInstance3D nodes.
	var lib={}
	var col=g.world.collection
	for i in col.library.size():lib[col.library[i].get_aabb()]=col.sources[i].get_file()
	for v in g.world.find_children("*","MeshInstance3D",true,false):
		if v.mesh==null or not lib.has(v.mesh.get_aabb()) or v.get_parent() is RigidBody3D:continue
		var box=v.global_transform*v.mesh.get_aabb()
		if box.size.y<.12 or box.size.x*box.size.z>30 or box.size.y>4.5:continue
		items.append({"id":"M:"+lib[v.mesh.get_aabb()],"box":box,"group":str(v.get_parent().name),"prop":false})
	for ob in g.world.props:
		if ob.shelved or ob.served:continue
		var box=ob.global_transform*AABB(-ob.dims*.5,ob.dims)
		items.append({"id":ob.key,"box":box,"group":"prop","prop":true,"node":ob})
	print("AUDIT items ",items.size())
	# Overlaps on a coarse grid so the pair test stays fast.
	var cells={}
	for i in items.size():
		var b=items[i].box
		for x in range(floori(b.position.x/3),floori(b.end.x/3)+1):
			for z in range(floori(b.position.z/3),floori(b.end.z/3)+1):
				var key=Vector3i(x,floori(b.position.y/3),z)
				if not cells.has(key):cells[key]=[]
				cells[key].append(i)
	var seen={}
	var overlaps=[]
	for key in cells:
		var list=cells[key]
		for a in list.size():
			for c in range(a+1,list.size()):
				var i=list[a]
				var j=list[c]
				var pair=Vector2i(mini(i,j),maxi(i,j))
				if seen.has(pair):continue
				seen[pair]=true
				var A=items[i].box
				var B=items[j].box
				var cut=A.intersection(B)
				if cut.size.x<.06 or cut.size.y<.08 or cut.size.z<.06:continue
				var small=minf(A.get_volume(),B.get_volume())
				var ratio=cut.get_volume()/maxf(small,1e-4)
				if ratio<.15:continue
				# Goods displayed inside shelving and parasols over tables are intended.
				var di=items[i].prop and items[i].node.displayed
				var dj=items[j].prop and items[j].node.displayed
				if di!=dj:continue
				if "Mochi" in [items[i].id,items[j].id]:continue
				if items[i].id in ["Parasol","T_Pergola","Stock"] or items[j].id in ["Parasol","T_Pergola","Stock"]:continue
				# Small goods resting on a table or counter top are intended.
				if items[i].prop!=items[j].prop and absf((A.position.y if items[i].prop else B.position.y)-(B.end.y if items[i].prop else A.end.y))<.08:continue
				overlaps.append([ratio,items[i],items[j],cut.get_center()])
	overlaps.sort_custom(func(p,q):return p[0]>q[0])
	print("AUDIT overlaps ",overlaps.size())
	for o in overlaps.slice(0,400):
		print("AUDIT OVERLAP %s | %s <> %s | %.0f%% | %s" % [o[1].group if not o[1].prop else o[2].group,o[1].id,o[2].id,o[0]*100,str(o[3].snapped(Vector3.ONE*.1))])
	# Floating: a ray straight down from just above the base must find support within a few centimetres.
	var space=g.world.get_world_3d().direct_space_state
	var floating=0
	for it in items:
		var air=false
		for word in AIR:
			if it.id.contains(word):air=true
		if air:continue
		var b=it.box
		var from=Vector3(b.get_center().x,b.position.y+.04,b.get_center().z)
		var q=PhysicsRayQueryParameters3D.create(from,from-Vector3.UP*3,0xFFFF)
		if it.prop:q.exclude=[it.node.get_rid()]
		var hit=space.intersect_ray(q)
		var gap=(from.y-.04-hit.position.y) if hit else 9.0
		if gap>.09:
			floating+=1
			if floating<=120:print("AUDIT FLOAT %s | %s | gap %.2f | %s" % [it.group,it.id,gap,str(b.get_center().snapped(Vector3.ONE*.1))])
	print("AUDIT floating ",floating)
	for pt in [Vector3(2.4,1,25.9),Vector3(-2.4,1,29.4),Vector3(7,1,27),Vector3(2.4,1,20.8),Vector3(0,1,31),Vector3(0,1,33)]:
		var q2=PhysicsRayQueryParameters3D.create(pt,pt-Vector3.UP*12,0xFFFF)
		var h=space.intersect_ray(q2)
		print("AUDIT PROBE ",pt," -> ",(str(h.position.snapped(Vector3.ONE*.01))+" "+str(h.collider.name)+" in "+str(h.collider.get_parent().name)) if h else "nothing")
	tree.quit()
