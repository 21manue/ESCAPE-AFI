extends RefCounted
# Ground probes on the baked static shell. Keep bridges and the passage on separate layers.
var graph=AStar3D.new()
var row=-216
var done=false
var ray=PhysicsRayQueryParameters3D.new()
# Walkers keep their body clear of walls, shelves and furniture: probe two spheres above each node.
var probe=PhysicsShapeQueryParameters3D.new()
func clear(space,p):
	for h in [.45,1.05]:
		probe.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*h)
		if not space.intersect_shape(probe,1).is_empty():return false
	return true
func id(x,z,l):return (l*280+z+221)*112+x+55
func bake(world):
	if done:return
	var space=world.get_world_3d().direct_space_state
	ray.collision_mask=1
	ray.hit_from_inside=true
	if not probe.shape:
		probe.shape=SphereShape3D.new()
		probe.shape.radius=.3
		probe.collision_mask=1
	for k in 5:
		var z=row
		row+=1
		if z>47:
			for x in range(-25,-20):
				join(id(x,-116,2),id(x,-115,0))
				join(id(x,-148,2),id(x,-149,0))
			for x in [5,6]:
				join(id(x,-27,1),id(x,-26,0))
				join(id(x,-39,1),id(x,-40,1))
			done=true
			print("Walkable nodes ",graph.get_point_count())
			return
		for l in 3:
			if (l==1 and z< -96) or (l==2 and (z< -148 or z> -116)):continue
			for x in range(-46,47):
				var h=-6.4 if l==0 else 0.0
				if l==2:
					if abs(x+23)>2:continue
					h=-6.4-minf(3.6,minf(z+148,-z-116)*.45)
				elif l==0 and z< -116 and z> -148 and abs(x+23)<3 and (z> -125 or z< -139):continue
				elif l==0 and abs(x+1)<4 and z<=-102 and z>=-113:h+=minf(.9,minf(-z-102,113.4+z)*.45)
				elif x in [5,6] and z>=-39 and z<=-27 and l==1:h=-(39+z)*6.4/12.0
				ray.from=Vector3(x+.09,h+1.65,z+.117)
				ray.to=Vector3(x+.09,h-.38,z+.117)
				var hit=space.intersect_ray(ray)
				if (l==1 and x in [5,6] and z>=-39 and z<=-27) or l==2:
					hit={"position":Vector3(x+.09,h,z+.117)}
				elif not hit or hit.normal.y<.69 or absf(hit.position.y-h)>.33 or not clear(space,hit.position):continue
				var a=id(x,z,l)
				graph.add_point(a,hit.position)
				for b in [a-1,a-112,a-113,a-111]:
					if not graph.has_point(b):continue
					if (b==a-113 or b==a-111) and (not graph.has_point(a-112) or not graph.has_point(b+112)):continue
					var p=graph.get_point_position(b)
					if absf(p.y-hit.position.y)>.72:continue
					ray.from=p+Vector3.UP*.71
					ray.to=hit.position+Vector3.UP*.71
					if not space.intersect_ray(ray):graph.connect_points(a,b)
				if (l==1 and z==-27 and x in [5,6]) or (l==2 and z in [-148,-116]):
					for j in [-1,0,1]:
						var b=id(x,z+j,0)
						if graph.has_point(b):graph.connect_points(a,b)
func join(a,b):
	if graph.has_point(a) and graph.has_point(b):graph.connect_points(a,b)
func path(a,b):
	if not done:return []
	var start=graph.get_closest_point(a)
	var end=graph.get_closest_point(b)
	var pts=Array(graph.get_point_path(start,end,true))
	if pts.size()>1 and a.distance_to(pts[1])<1.38:pts.pop_front()
	return pts
