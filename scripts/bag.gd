extends Control
var ui
var data
var slots=[]
var quick=[]
var hp
var life
var preview
var vp
var close_button
var hot
var details
var item_name
var wear_icons=[]
var wear_names=[]
var choice=0
var turning=false
var angle=-.27
var reticle
var dot
func prepare(canvas):
	ui=canvas
	set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.panel(self,-1600,-1200,5200,3400,"0d1735ba",0)
	var card=ui.panel(self,438,21,1044,893,"152441fb",40,19)
	ui.text(card,"RUCSAC",47,16,430,68,43,ui.GOLD,0)
	ui.text(card,"PUFI   /   ECHIPAMENT",475,25,433,57,23,ui.AQUA,2)
	close_button=ui.button(card,"closebag","×",938,21,64,61,ui.W)
	ui.panel(card,45,94,953,345,"223756",30)
	var photo=SubViewportContainer.new()
	photo.position=Vector2(327,97)
	photo.size=Vector2(390,338)
	photo.stretch=true
	photo.mouse_default_cursor_shape=Control.CURSOR_DRAG
	card.add_child(photo)
	vp=SubViewport.new()
	vp.own_world_3d=true
	vp.size=Vector2i(390,338)
	vp.transparent_bg=true
	vp.msaa_3d=Viewport.MSAA_2X
	photo.add_child(vp)
	preview=preload("res://scripts/puppet.gd").new()
	vp.add_child(preview)
	var cam=Camera3D.new()
	vp.add_child(cam)
	cam.fov=43
	cam.position=Vector3(0,1.18,3.03)
	cam.look_at(Vector3(0,1.034,0))
	for i in 2:
		var light=DirectionalLight3D.new()
		vp.add_child(light)
		light.rotation_degrees=Vector3(-35,-29 if i==0 else 143,0)
		light.light_energy=1.51 if i==0 else .86
	photo.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.button_index==1:turning=e.pressed
		if e is InputEventMouseMotion and turning and Input.is_mouse_button_pressed(1):angle+=e.relative.x*.015)
	for i in 4:
		var x=99 if i<2 else 714
		var y=114+(i%2)*155
		var cell=ui.panel(card,x+64,y,99,99,"354a6b",25,5)
		var tex=TextureRect.new()
		tex.texture=load("res://assets/"+["Hat","Top","Pack","Pants"][i]+".svg")
		tex.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		tex.size=Vector2(73,73)
		tex.position=Vector2(13,13)
		wear_icons.append(tex)
		cell.add_child(tex)
		wear_names.append(ui.text(card,["Căciulă","Hanorac","Rucsac","Pantaloni"][i],x,y+100,229,40,20,ui.W))
	ui.text(card,"OBIECTE",51,448,270,54,24,ui.GOLD,0)
	ui.text(card,"Clic dreapta   Echipează     •     Trage în bara de jos",295,448,694,54,22,"cbdbec",2,false)
	for i in 32:
		var slot=preload("res://scripts/slot.gd").new()
		card.add_child(slot)
		slot.setup(self,i)
		slot.position=Vector2(60+(i%8)*117,505+floori(i/8.0)*74)
		slots.append(slot)
	item_name=ui.text(card,"",58,804,240,54,24,ui.AQUA,0)
	details=ui.text(card,"",307,799,688,66,21,ui.W,0,false)
	details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hot=ui.panel(ui.base,707,930,506,133,"16233deb",34,8)
	for i in 4:
		var slot=preload("res://scripts/slot.gd").new()
		hot.add_child(slot)
		slot.setup(self,-i-1)
		slot.position=Vector2(21+i*121,15)
		quick.append(slot)
	hp=ui.panel(ui.play,1592,43,281,73,ui.NAVY,25,8)
	life=ui.panel(hp,22,42,235,13,"ff6663",6)
	ui.text(hp,"VIAȚĂ",23,5,220,35,20,ui.W,0)
	var number=ui.text(hp,"",22,5,232,35,20,ui.AQUA,2)
	number.name="Number"
	reticle=Control.new()
	ui.play.add_child(reticle)
	for s in [-1,1]:
		ui.panel(reticle,958,538+s*15,4,10,ui.W,2,2)
		ui.panel(reticle,955+s*15,538,10,4,ui.W,2,2)
	ui.panel(reticle,957,537,6,6,ui.GOLD,3,1)
	# A small aiming dot is always there while playing.
	dot=ui.panel(ui.play,957,537,6,6,ui.W,3,1)
	dot.modulate.a=.85
	hide()
func bind(model):
	data=model
	data.changed.connect(refresh)
	refresh()
func inspect(item):
	if not item:return
	item_name.text=data.INFO[item.id][0]
	details.text=data.INFO[item.id][1]
func refresh():
	for i in 32:slots[i].refresh(data.pack[i],choice==i)
	for i in 4:quick[i].refresh(data.bar[i],data.selected==i)
	for i in 4:
		var id=data.wardrobe[i]
		var w=data.WEAR[id] if id!="" else []
		wear_names[i].text=w[5] if w else ["Căciulă","Hanorac","Rucsac","Pantaloni"][i]
		wear_names[i].add_theme_color_override("font_color",Color(data.COLORS[w[4]] if w else ui.W))
		wear_icons[i].tooltip_text=data.INFO[id][1] if w else "Găsește echipament pe rafturi"
		wear_icons[i].texture=data.icon(id) if w else load("res://assets/"+["Hat","Top","Pack","Pants"][i]+".svg")
	life.size.x=235.0*data.hp/data.max_hp()
	hp.get_node("Number").text=str(data.hp)+" / "+str(data.max_hp())
	preview.outfit(data.active())
	reticle.visible=data.active()=="Splash"
func mode(state):
	visible=state=="bag"
	hot.visible=visible or state=="play"
	turning=false
	if visible:
		inspect(data.bar[data.selected])
		refresh()
func _process(dt):
	if visible:
		preview.pose(dt,angle,0,0,0,0,0,0)
