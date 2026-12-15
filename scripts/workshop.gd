extends RefCounted

static func install(room):
	var add=preload("res://assets/Workshop.glb").instantiate()
	for obj in add.get_children():room.models[obj.name]=obj.mesh
	add.free()
	for ob in room.props:
		compound(room,ob)
		if ob.mass>8 and ob.key not in ["Cart","Mop"]:ob.sound_material="thump"
		if ob.key=="Foam":ob.physics_material_override.bounce=.23
		if ob.key=="Box":ob.physics_material_override.friction=.74
	# Limit very small details behind the atrium. Physics remains active throughout the mall.
	for n in room.get_children():
		if n is MeshInstance3D and n.mesh and n.mesh.get_aabb().size.length()<4.5:
			n.visibility_range_end=70.0 if n.mesh.get_aabb().size.length()>1.1 else 38.
		if n is RigidBody3D:
			for m in n.get_children():
				if m is MeshInstance3D:
					var extent=n.dims.length()
					m.lod_bias=.56
					m.visibility_range_end=34 if extent<.9 else (58 if extent<1.6 else 86)
					m.visibility_range_end_margin=5
					m.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
					if extent<.57:m.cast_shadow=0
	room.env.ssao_radius=1.09
	room.env.ssao_intensity=3.64
	room.env.ambient_light_energy=.55
	room.sun.shadow_opacity=.93
	room.sun.light_color=Color("fff0da")

static func compound(room,o):
	var parts=[]
	if o.key in ["Chair0","Chair1","Chair2"]:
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
