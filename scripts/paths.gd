extends RefCounted
# Walkable routes over the AFI mall: the navigation mesh is baked at start from the static
# colliders (scripts/afi/builder.gd, async). Until it is ready, done stays false.
var done=false
var map:RID
func bake(world):
	if done:return
	if world.has_meta("nav_ready"):
		map=world.get_world_3d().navigation_map
		done=NavigationServer3D.map_get_iteration_id(map)>0
func path(a,b):
	if not done:return []
	var pts=Array(NavigationServer3D.map_get_path(map,a,b,true))
	if pts.size()>1 and a.distance_to(pts[1])<1.38:pts.pop_front()
	return pts
