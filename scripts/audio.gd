extends Node
var clips={}
var buses=["Music","Effects","Ambience","Character"]
func _ready():
	for id in buses:
		if AudioServer.get_bus_index(id)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,id)
	for key in "whiff sweep bonk squirt splash bubble dry snack bag swap thump air music mall step run hop fall land ouch take drop throw metal tray plastic cardboard chair wheels click pause slip done victory shatter".split(" "):
		clips[key]=load("res://assets/audio/"+key+".wav")
	for id in ["music","mall"]:
		var clip=clips[id]
		clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
		clip.loop_end=int(clip.get_length()*clip.mix_rate)
		play_loop(id)
func play_loop(id):
	var b=AudioStreamPlayer.new()
	b.stream=clips[id]
	b.bus="Music" if id=="music" else "Ambience"
	b.volume_db=-9 if id=="music" else -4
	add_child(b)
	b.play()
func volume(id,val):
	var i=AudioServer.get_bus_index(id)
	AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.0001,val)))
	AudioServer.set_bus_mute(i,val<=.001)
func fx(id):
	var b=AudioStreamPlayer.new()
	b.stream=clips[id]
	b.bus="Character" if id in ["step","run","hop","land","ouch","fall","slip"] else "Effects"
	b.volume_db=(-7 if id in ["step","run"] else -3)+randf_range(-1,1)
	b.pitch_scale=randf_range(.92,1.06) if id!="victory" else 1.0
	add_child(b)
	b.finished.connect(b.queue_free)
	b.play()
func at(id,pos):
	if get_child_count()>20:return
	var b=AudioStreamPlayer3D.new()
	b.stream=clips[id]
	b.bus="Effects" if id!="mall" else "Ambience"
	b.unit_size=3.0
	b.max_distance=17
	b.volume_db=randf_range(-8,-5)
	b.pitch_scale=randf_range(.84,1.16)
	add_child(b)
	b.global_position=pos
	b.play()
	if id!="mall":b.finished.connect(b.queue_free)
