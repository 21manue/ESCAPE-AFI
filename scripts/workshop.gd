extends RefCounted

static func install(room):
	var add=preload("res://assets/Workshop.glb").instantiate()
	for obj in add.get_children():room.models[obj.name]=obj.mesh
	add.free()
	# Preserve the original scene. Replace the fixed tables, place settings and sofas in place.
	for side in [-1,1]:
		for z in [-6.4,0,6.6,13.43]:
			var sofa=z>10
			var pos=Vector3((5.4 if sofa else 6.7)*side,0,z)
			for n in room.get_children():
				if not (n is StaticBody3D or n is MeshInstance3D):continue
				if n.position.slide(Vector3.UP).distance_to(pos)>.7 or n.position.y>1.49:continue
				if n is MeshInstance3D and n.mesh is PlaneMesh and n.position.y>.014:continue
				n.free()
			if sofa:
				room.movable("Sofa",pos,32,1,PI,"Canapea").difficulty=1.84
			else:
				room.movable("Desk1" if z==0 else "Desk0",pos,14.7,1,0,"Masă").difficulty=1.22
				room.movable("Plate",pos+Vector3(-.34,.973,0),.34,1,0,"Farfurie")
				room.movable("Slice" if side==1 else "Burger",pos+Vector3(-.34,1.091,-.124),.25,.41,0,"Gustare")
	room.movable("Door",Vector3(-8.78,0,10.72),9,1,-.38,"Ușă")
	room.movable("Foam",Vector3(-2.87,0,12.77),4.8,1,PI/2,"Saltea")
	room.movable("Cabinet",Vector3(-6.26,0,11.86),17,1,PI,"Dulap")
	room.movable("Bed",Vector3(2.44,0,11.91),20,1,-.25,"Pat").difficulty=1.32
	room.movable("Door",Vector3(8.42,0,11.33),9,1,.42,"Ușă")
	for i in 4:room.movable("Box",Vector3(8.86+1.03*(i%2),.89*floor(i/2.0),5.41),1.9,1.2)
	for ob in room.props:
		compound(room,ob)
		if ob.mass>8 and ob.key not in ["Cart","Mop"]:ob.sound_material="thump"
		if ob.key=="Foam":ob.physics_material_override.bounce=.23
		if ob.key=="Box":ob.physics_material_override.friction=.74
	# Limit very small details behind the atrium. Physics remains active throughout the mall.
	for n in room.get_children():
		if n is MeshInstance3D and n.mesh and n.mesh.get_aabb().size.length()<4.5:
			n.visibility_range_end=34.0
		if n is RigidBody3D:
			for m in n.get_children():
				if m is MeshInstance3D:
					m.visibility_range_end=22 if n.dims.length()<1.25 else 39
					m.visibility_range_end_margin=2
	# String lights and striped storefront trim in the original palette.
	for j in range(4):
		var g=room.group_at(Vector3.ZERO,j*PI*.5)
		for s in [-1,1]:
			for i in 9:
				var p=Vector3(s*(1.06+i*1.41),5.79,-10.65)
				var ball=SphereMesh.new()
				ball.radius=.075
				ball.height=.15
				ball.radial_segments=10
				ball.rings=5
				var v=room.mesh(g,ball,p)
				v.material_override=room.material("ffdb8d",true)
				v.cast_shadow=0
			room.box(g,Vector3(6.7*s,5.866,-10.65),Vector3(11.45,.047,.05),room.INK,0)
		for x in [-12.4,12.4]:
			var pot=room.fixed("Plant",Vector3(x,0,-12.88),0,1.41,Vector3(.89,2.1,.89),g)
			pot.rotation.y=j
	room.env.ssao_radius=.8
	room.env.ssao_intensity=2.65
	room.env.ambient_light_energy=.55
	room.sun.shadow_opacity=.74
	room.sun.light_color=Color("fff0da")

static func compound(room,o):
	var parts=[]
	if o.key.begins_with("Chair"):
		parts=[[Vector3(0,.499,0),Vector3(.58,.13,.55)],[Vector3(0,.775,-.224),Vector3(.58,.5,.136)]]
		for s in [-1,1]:
			for j in [-1,1]:parts.append([Vector3(s*.219,.236,j*.196),Vector3(.08,.47,.082)])
	elif o.key.begins_with("Desk"):
		parts=[[Vector3(0,.852,0),Vector3(1.67,.18,1.07) if o.key=="Desk1" else Vector3(1.48,.18,1.48)],[Vector3(0,.42,0),Vector3(.18,.84,.18)],[Vector3(0,.056,0),Vector3(.703,.112,.703)]]
	elif o.key=="Bed":
		parts=[[Vector3(0,.604,0),Vector3(1.53,.61,2.39)],[Vector3(0,.93,-1.15),Vector3(1.53,.54,.145)]]
		for s in [-1,1]:
			for j in [-1,1]:parts.append([Vector3(s*.616,.21,j*1.018),Vector3(.17,.42,.17)])
	elif o.key=="Sofa":
		parts=[[Vector3(0,.32,0),Vector3(2.79,.64,1)],[Vector3(0,.956,-.338),Vector3(2.81,.73,.339)]]
	elif o.key=="Cart":
		parts=[[Vector3(0,.248,0),Vector3(.79,.495,1.14)]]
		for s in [-1,1]:
			parts.append([Vector3(.381*s,.756,0),Vector3(.044,.54,1.14)])
			parts.append([Vector3(0,.756,s*.541),Vector3(.8,.54,.052)])
	if parts.is_empty():return
	o.get_child(0).free()
	for data in parts:room.collider(o,data[1]).position=data[0]-Vector3.UP*o.dims.y*.5
	o.center_of_mass_mode=RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	o.center_of_mass=Vector3.DOWN*o.dims.y*.089

