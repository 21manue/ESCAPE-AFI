extends Control
var game
func _draw():
	if not game or game.state!="play":return
	var cam=game.orbit.cam
	var inv=get_global_transform_with_canvas().affine_inverse()
	for n in game.crowd.guards:
		if n.actor.shelved or n.actor.rag or n.alert<=0:continue
		var point=n.body.position+Vector3.UP*(n.actor.size_factor*1.95)
		if cam.is_position_behind(point):continue
		var pos=inv*cam.unproject_position(point)
		draw_line(pos+Vector2.UP*17,pos+Vector2.UP*53,Color("162039"),21,true)
		draw_line(pos+Vector2.UP*18,pos+Vector2.UP*52,Color("ffea92"),12,true)
		draw_line(pos+Vector2.UP*18,pos+Vector2.UP*(18+34*n.alert),Color("ff303f"),12,true)
		draw_circle(pos,10,Color("162039"),true,-1,true)
		draw_circle(pos,6,Color("ff303f"),true,-1,true)
	if game.shift.flash>0:
		draw_rect(Rect2(-200,-200,2320,1480),Color(1,.08,.04,game.shift.flash*.64))
