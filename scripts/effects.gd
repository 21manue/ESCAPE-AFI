extends RefCounted
static func pop(world,pos,kind):
	var puff=CPUParticles3D.new()
	puff.emitting=false
	puff.one_shot=true
	puff.lifetime=.58 if kind=="run" else .366
	puff.explosiveness=.96
	puff.amount={"run":5,"air":24,"water":16,"hit":12}[kind]
	puff.direction=Vector3.UP
	puff.spread=72 if kind!="air" else 90
	puff.gravity=Vector3.UP*(2.1 if kind=="run" else -5.8)
	puff.initial_velocity_min=.34 if kind=="run" else 1.8
	puff.initial_velocity_max=1.28 if kind=="run" else 4.12
	var mesh=SphereMesh.new()
	mesh.radius=.124 if kind=="run" else .057
	mesh.height=2*mesh.radius
	mesh.radial_segments=8
	mesh.rings=4
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material=mat
	puff.mesh=mesh
	var grad=Gradient.new()
	var color=Color({"run":"adb6d2","air":"7dfff8","water":"23cbff","hit":"ffbf24"}[kind])
	grad.colors=PackedColorArray([Color(color,.91),Color(color.lightened(.53),0)])
	if kind=="run":grad.add_point(.40,Color(.99,.97,.94,.83))
	puff.color_ramp=grad
	puff.scale_amount_min=.63
	puff.scale_amount_max=1.46
	if kind=="run":
		var curve=Curve.new()
		curve.max_value=2.3
		curve.add_point(Vector2(0,.54))
		curve.add_point(Vector2(.66,1.81))
		curve.add_point(Vector2(1,2.1))
		puff.scale_amount_curve=curve
	world.add_child(puff)
	puff.global_position=pos
	puff.finished.connect(puff.queue_free)
	puff.emitting=true
	if kind=="air":
		var hoop=MeshInstance3D.new()
		hoop.mesh=TorusMesh.new()
		hoop.mesh.inner_radius=.31
		hoop.mesh.outer_radius=.364
		hoop.material_override=world.material("89f7ff",true)
		world.add_child(hoop)
		hoop.position=pos
		var anim=hoop.create_tween()
		anim.tween_property(hoop,"scale",Vector3(3.38,.05,3.38),.33)
		anim.tween_callback(hoop.queue_free)

