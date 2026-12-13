extends MultiMeshInstance3D
@export var direction=1.0
var offset=0.0
func _process(dt):
	if not is_visible_in_tree():return
	offset=fposmod(offset+dt*direction*2.15/13.6*32,1)
	if get_viewport().get_camera_3d() and get_viewport().get_camera_3d().global_position.distance_squared_to(global_position)<2601:
		draw_steps()
func draw_steps():
	for i in 34:
		var step=i-1+offset
		var left=clampf(step,0,32)
		var right=clampf(step+1,0,32)
		var f=(left+right)*.5
		var width=maxf(.0001,(right-left)*.375)
		var center=Vector3(f*.375,-.2*f,0)
		multimesh.set_instance_transform(i*2,Transform3D(Basis.from_scale(Vector3(width,.29,2.44)),center-Vector3.UP*.135))
		multimesh.set_instance_transform(i*2+1,Transform3D(Basis.from_scale(Vector3(minf(width,.038),.024,2.44)),center+Vector3(width*.405,.014,0)))
		multimesh.set_instance_color(i*2,Color("526580").srgb_to_linear())
		multimesh.set_instance_color(i*2+1,Color("ffcc55").srgb_to_linear())

