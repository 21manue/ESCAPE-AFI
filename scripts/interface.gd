extends CanvasLayer
const NAVY="192343"
const AQUA="42edd0"
const GOLD="ffcf39"
const W="fff8ed"
const R="ff6453"
var base=Control.new()
var font=SystemFont.new()
var normal=SystemFont.new()
var menu=Control.new()
var play=Control.new()
var hint:Label
var note:Label
var count:Label
var stats:Label
var chips=[]
var timer=0.0
var action:Callable
var settings:Dictionary
var buttons={}
var title_badge
func _ready():
	font.font_names=["Arial Black","Segoe UI Black","Arial"]
	font.font_weight=900
	normal.font_names=["Segoe UI","Arial"]
	normal.font_weight=700
	add_child(base)
	base.set_anchors_preset(Control.PRESET_CENTER)
	base.offset_left=-960
	base.offset_top=-540
	base.offset_right=960
	base.offset_bottom=540
	base.mouse_filter=Control.MOUSE_FILTER_IGNORE
	base.add_child(play)
	base.add_child(menu)
	stats=text(base,"",1620,1013,260,45,24,W)
	stats.add_theme_constant_override("outline_size",7)
	stats.add_theme_color_override("font_outline_color",Color(NAVY))
	stats.hide()
	hud()

func style(c,r=24,depth=0):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(r)
	s.shadow_size=depth
	s.shadow_offset=Vector2(0,depth*.7)
	s.shadow_color=Color(.04,.04,.16,.29)
	return s

func panel(parent,x,y,w,h,c,r=24,shadow=0):
	var p=Panel.new()
	p.position=Vector2(x,y)
	p.size=Vector2(w,h)
	p.add_theme_stylebox_override("panel",style(c,r,shadow))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func text(parent,txt,x,y,w,h,sz,c,align=1,bold=true):
	var label=Label.new()
	label.position=Vector2(x,y)
	label.size=Vector2(w,h)
	label.text=txt
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment=align
	label.add_theme_font_override("font",font if bold else normal)
	label.add_theme_font_size_override("font_size",sz)
	label.add_theme_color_override("font_color",Color(c))
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func button(parent,id,txt,x,y,w,h,c=GOLD):
	var b=Button.new()
	b.text=txt
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",34 if h>=78 else 27)
	for k in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
		b.add_theme_color_override(k,Color(NAVY))
	for k in ["normal","pressed","hover","focus"]:
		var st=style(c,29,9)
		st.border_color=Color(c).darkened(.21)
		st.border_width_bottom=7 if k!="pressed" else 1
		if k=="hover" or k=="focus":st.bg_color=Color(c).lightened(.28)
		b.add_theme_stylebox_override(k,st)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pivot_offset=b.size*.5
	b.mouse_entered.connect(func():b.create_tween().tween_property(b,"scale",Vector2.ONE*1.04,.105))
	b.mouse_exited.connect(func():b.create_tween().tween_property(b,"scale",Vector2.ONE,.1))
	b.pressed.connect(func():action.call(id))
	parent.add_child(b)
	buttons[id]=b
	return b

func hud():
	var p=panel(play,42,38,690,171,"192343f4",29,12)
	text(p,"OPERAȚIUNEA BURGERUL GIGANT",26,12,563,42,26,GOLD,0)
	count=text(p,"0 / 3",576,11,92,42,26,AQUA)
	text(p,preload("res://scripts/mission.gd").TASK,26,54,640,40,24,W,0,false)
	for i in 3:
		var chip=panel(p,24+i*217,106,206,45,"344369",16)
		chips.append(text(chip,["Burger","Pizza","Suc XXL"][i],0,0,206,45,22,W))
	var bottom=panel(play,40,977,898,66,"192343ea",22,7)
	text(bottom,"WASD   Mergi      Shift   Fugi      Spațiu   Sari      R   Cazi      Esc   Pauză",0,0,898,66,23,W,1,false)
	hint=text(play,"",0,875,1920,70,30,W)
	note=text(play,"",0,221,1920,60,37,GOLD)
	for t in [hint,note]:
		t.add_theme_color_override("font_outline_color",Color(NAVY))
		t.add_theme_constant_override("outline_size",12)
func toast(txt):
	note.text=txt
	timer=2.1
	note.scale=Vector2.ONE*.85
	note.pivot_offset=note.size*.5
	note.create_tween().tween_property(note,"scale",Vector2.ONE,.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func progress(world,mission):
	count.text=str(mission.total)+" / 3"
	for i in 3:
		var checked=world.targets[i].served
		chips[i].get_parent().add_theme_stylebox_override("panel",style(AQUA if checked else "36456c",16))
		chips[i].text=("✓  " if checked else "")+["Burger","Pizza","Suc XXL"][i]
		chips[i].add_theme_color_override("font_color",Color(NAVY if checked else W))

func update(dt,hands,fallen,done):
	timer-=dt
	note.visible=timer>0
	if fallen:hint.text="R   Ridică-te"
	elif hands.parts().size()>0:
		hint.text="E   Lasă      •      Q   Aruncă"
		if hands.parts().any(func(o):return o.quest):hint.text+="      •      Du comanda la tejgheaua turcoaz"
	elif hands.nearest:hint.text="E   Ia  "+hands.nearest.title.to_lower()+"      •      Ține clic stânga sau dreapta"
	elif done:hint.text="Explorează în voie   •   Esc pentru o rundă nouă"
	else:hint.text=""
func headline(parent,txt,x,y,w,sz,col):
	var t=text(parent,txt,x,y,w,sz*1.5,sz,col)
	t.add_theme_constant_override("outline_size",24)
	t.add_theme_color_override("font_outline_color",Color(NAVY))
	t.add_theme_color_override("font_shadow_color",Color(NAVY))
	t.add_theme_constant_override("shadow_offset_y",11)
	t.add_theme_constant_override("shadow_outline_size",19)
	return t
func display(kind):
	for n in menu.get_children():
		menu.remove_child(n)
		n.queue_free()
	buttons.clear()
	play.visible=kind=="play"
	menu.visible=not play.visible
	if play.visible:return
	if kind=="home":
		var fade=TextureRect.new()
		var tx=GradientTexture2D.new()
		tx.gradient=Gradient.new()
		tx.gradient.colors=PackedColorArray([Color("12224afd"),Color("19294cc0"),Color("19234300")])
		tx.gradient.offsets=PackedFloat32Array([0,.27,.68])
		fade.texture=tx
		fade.position=Vector2(-480,-480)
		fade.size=Vector2(2600,2100)
		menu.add_child(fade)
		var logo=Control.new()
		menu.add_child(logo)
		logo.position=Vector2(105,126)
		logo.rotation=-.057
		headline(logo,"ESCAPE",0,0,700,110,W)
		headline(logo,"AFI!",0,98,700,191,GOLD)
		var band=panel(logo,69,355,562,79,R,22,10)
		text(band,"M A L L   M A Y H E M",0,0,562,77,32,W)
		button(menu,"start","JOACĂ",204,625,469,94,GOLD)
		button(menu,"options","SETĂRI",204,738,469,81,W)
		button(menu,"exit","IEȘIRE",204,839,469,81,W)
		text(menu,"BRAȘOV    /    FOOD COURT    •    ORA 22:01",96,962,690,49,22,W)
	else:
		panel(menu,-1800,-1400,5400,3800,"0d17359e",0)
		if kind=="options":options()
		if kind=="pause":
			var card=panel(menu,535,92,850,899,NAVY,54,26)
			text(card,"PAUZĂ",0,34,850,93,61,GOLD)
			text(card,"Clic stânga / dreapta   •   Ține obiecte în mâini\nE   Ia / lasă       Q   Aruncă       R   Cazi / ridică-te\nC / Ctrl   Ghemuire       Rotiță   Zoom       F3   FPS\nT   Readuce comenzile nelivrate la locul lor",20,141,810,201,27,W,1,false)
			for i in 5:button(card,["resume","restart","options","home","exit"][i],["CONTINUĂ","REÎNCEPE","SETĂRI","MENIU PRINCIPAL","IEȘIRE"][i],153,379+i*98,544,79,[GOLD,AQUA,W,W,W][i])
		if kind=="win":
			var card=panel(menu,440,188,1040,686,NAVY,54,28)
			text(card,"★     ★     ★",0,39,1040,94,67,GOLD)
			text(card,"COMANDĂ LIVRATĂ!",0,156,1040,116,69,AQUA)
			text(card,"3 din 3. Până și sucul a ajuns în picioare!",0,285,1040,61,34,W,1,false)
			button(card,"resume","MAI EXPLOREAZĂ",214,397,612,94,GOLD)
			button(card,"restart","ÎNCĂ O RUNDĂ",214,518,612,84,W)
	menu.modulate.a=0
	menu.create_tween().tween_property(menu,"modulate:a",1.0,.13)

func options():
	var card=panel(menu,472,45,976,990,NAVY,50,24)
	text(card,"SETĂRI",0,25,976,80,54,GOLD)
	var keys=["Master","Music","Effects","Ambience","Character","sens","quality","size","full","vsync","fps"]
	var tags=["Volum general","Muzică","Efecte sonore","Ambianță","Personaj","Sensibilitate mouse","Calitate grafică","Rezoluție","Ecran complet","Sincronizare verticală","Afișează FPS"]
	for i in keys.size():
		var key=keys[i]
		var y=122+i*68
		text(card,tags[i],62,y,426,54,28,W,0,false)
		if i<6:
			var slider=HSlider.new()
			slider.position=Vector2(493,y+7)
			slider.size=Vector2(290,44)
			slider.max_value=200 if key=="sens" else 100
			slider.min_value=12 if key=="sens" else 0
			slider.value=settings[key]
			slider.add_theme_stylebox_override("slider",style("52658d",8))
			slider.get_theme_stylebox("slider").content_margin_top=7
			slider.get_theme_stylebox("slider").content_margin_bottom=7
			var fill=style(AQUA,7)
			slider.add_theme_stylebox_override("grabber_area",fill)
			slider.add_theme_stylebox_override("grabber_area_highlight",fill)
			var val=text(card,str(int(slider.value))+"%",793,y,126,56,25,AQUA)
			slider.value_changed.connect(func(num):settings[key]=num;val.text=str(int(num))+"%";action.call("apply"))
			card.add_child(slider)
		else:
			var choices=[["Economic","Echilibrat","Ridicat"],["1280 × 720","1600 × 900","1920 × 1080"],["Nu","Da"]][mini(i-6,2)]
			var b=button(card,key,choices[int(settings[key])],486,y,411,58,AQUA)
			b.pressed.connect(func():
				settings[key]=(int(settings[key])+1)%choices.size()
				b.text=choices[settings[key]]
				action.call("apply"))
	button(card,"back","ÎNAPOI",266,897,444,73,GOLD)
