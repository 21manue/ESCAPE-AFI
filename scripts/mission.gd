extends RefCounted
const TASK="Adună mâncarea și du-o la tejghea. Nu scăpa burgerul!"
var total=0
var complete=false
signal delivered(item)
func check(market,hands):
	if complete:return
	for i in market.targets.size():
		var ob=market.targets[i]
		if ob.served:continue
		var d=ob.position-market.pad
		if abs(d.x)>2.32+ob.dims.x*.5 or abs(d.z)>1.62+ob.dims.z*.5 or d.y>2.65 or d.y<-.3:continue
		hands.forget(ob)
		ob.served=true
		ob.freeze=true
		ob.collision_layer=0
		ob.collision_mask=0
		ob.marker.hide()
		ob.shade.hide()
		ob.get_child(1).scale*=.74
		ob.transform=Transform3D(Basis.IDENTITY,market.pad+Vector3((i-1)*1.32,1.254+ob.dims.y*.37,0))
		total+=1
		complete=total==market.targets.size()
		delivered.emit(ob)
