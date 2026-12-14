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

var result=""
var best=0
var overlay
var banner
var stamina
var value
var alert
var points
func hud():
	overlay=preload("res://scripts/markers.gd").new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	play.add_child(overlay)
	var p=panel(play,42,38,426,191,"192343ee",29,10)
	count=text(p,"",24,8,378,49,26,GOLD,0)
	panel(p,25,57,372,3,"445578",1)
	for i in 3:chips.append(text(p,"",24,65+i*38,380,36,22,W,0,false))
	var score=panel(play,484,40,164,54,"192343df",19,5)
	points=text(score,"",0,0,164,54,23,GOLD)
	var meter=panel(play,1592,126,281,73,NAVY,25,8)
	stamina=panel(meter,22,42,235,13,AQUA,6)
	text(meter,"ENERGIE",23,5,220,35,20,W,0)
	value=text(meter,"",22,5,232,35,20,AQUA,2)
	var bottom=panel(play,40,974,598,66,"192343ea",22,7)
	text(bottom,"E  Ia    M  Hartă    Tab  Rucsac    N  Noapte    Esc  Ajutor",0,0,598,66,21,W,1,false)
	hint=text(play,"",0,836,1920,70,26,W)
	note=text(play,"",0,238,1920,60,34,GOLD)
	alert=text(play,"",660,37,600,56,30,R)
	for t in [hint,note,alert]:
		t.add_theme_color_override("font_outline_color",Color(NAVY))
		t.add_theme_constant_override("outline_size",11)
	banner=headline(play,"",0,351,1920,97,GOLD)
func announce(msg):
	banner.text=msg
	banner.show()
	banner.pivot_offset=Vector2(960,70)
	banner.scale=Vector2.ONE*.62
	banner.create_tween().tween_property(banner,"scale",Vector2.ONE,.39).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func clock(s):
	var sec=ceili(s.remaining)
	count.text=("%s %d     •     %02d:%02d"%["NOAPTEA" if s.night else "ZIUA",s.day,sec/60,sec%60])
	count.add_theme_color_override("font_color",Color(AQUA if s.night else GOLD))
	points.text="★   "+str(s.score)
	value.text="%d / %d"%[s.items.energy,s.items.cap()]
	stamina.size.x=235*s.items.energy/s.items.cap()
	stamina.modulate=Color("ff9856") if s.spent else Color.WHITE
	alert.text="URMĂRIT   ×"+str(s.pursuit) if s.pursuit else ("ATENȚIE LA PAZĂ!" if s.crime>0 else ("NU TE LĂSA VĂZUT" if s.night else ""))
	alert.add_theme_color_override("font_color",Color(R if s.pursuit else GOLD))
func list_tasks(s):
	for i in 3:
		var id=s.tasks[i]
		var task=s.TASKS[id]
		var ok=s.counts[id]>=task[1]
		chips[i].text=("✓    " if ok else "•    ")+task[0]+("   %d/%d"%[s.counts[id],task[1]] if task[1]>1 else "")
		chips[i].add_theme_color_override("font_color",Color(AQUA if ok else W))
func toast(txt):
	note.text=txt
	timer=2.1
	note.scale=Vector2.ONE*.85
	note.pivot_offset=note.size*.5
	note.create_tween().tween_property(note,"scale",Vector2.ONE,.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update(dt,hands,fallen,items):
	timer-=dt
	note.visible=timer>0
	if fallen:hint.text="Pufi își revine..."
	elif hands.held:
		hint.text="Q   Aruncă      •      Balans + dă drumul   Aruncă tare      •      Rotiță   Distanță      •      Clic mijloc   Rotește"
		if hands.held.quest:hint.text+="      •      La tejghea!"
	elif hands.nearest:
		hint.text="Ține clic dreapta   •   "+hands.nearest.title
		if hands.nearest.get("person"):hint.text="E   Vorbește   •   Ține clic dreapta   Ridică   •   "+hands.nearest.title
	else:hint.text=""
	var o=hands.held if hands.held else hands.nearest
	if not fallen and o and o.key in items.INFO:
		hint.text="E   Pune în rucsac   •   "+items.INFO[o.key][0]+"      /      "+("Q   Aruncă" if hands.held else "Clic dreapta   Ridică")
		if o.key in items.WEAR:hint.text+="    •    "+items.WEAR[o.key][6]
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
		text(band,"T U R A   D E   N O A P T E",0,0,562,77,32,W)
		button(menu,"hero","PERSONAJ:  "+["BĂIAT","FATĂ"][int(settings.get("hero",0))%2],204,590,469,70,AQUA)
		button(menu,"start","JOACĂ",204,674,469,90,GOLD)
		button(menu,"options","SETĂRI",204,778,469,74,W)
		button(menu,"exit","IEȘIRE",204,866,469,74,W)
		text(menu,"BRAȘOV   /   REZISTĂ CÂT MAI MULTE NOPȚI   •   RECORD  "+str(best),96,962,690,49,22,W)
	else:
		panel(menu,-1800,-1400,5400,3800,"0d17359e",0)
		if kind=="options":options()
		if kind=="pause":
			var card=panel(menu,535,92,850,899,NAVY,54,26)
			text(card,"PAUZĂ",0,34,850,93,61,GOLD)
			text(card,"WASD   Mers    Shift   Sprint    Ctrl   Ghemuire    Spațiu ×2   Salt\nClic dreapta   Ține    Mijloc   Rotește    Q   Aruncă    Balans+drumul  Aruncă tare    Rotiță   Zoom\n1–4   Alege    Clic stânga   Folosește    R   Reumple    Tab   Rucsac\nE  Adună     M  Hartă     N  Sari la noapte     F3  FPS",20,141,810,201,23,W,1,false)
			for i in 5:button(card,["resume","restart","options","home","exit"][i],["CONTINUĂ","REÎNCEPE","SETĂRI","MENIU PRINCIPAL","IEȘIRE"][i],153,379+i*98,544,79,[GOLD,AQUA,W,W,W][i])
		if kind=="dead":
			var card=panel(menu,440,188,1040,686,NAVY,54,28)
			text(card,"★     ★     ★",0,39,1040,94,67,GOLD)
			text(card,"TE-A PRINS PAZA!",0,156,1040,116,69,AQUA)
			text(card,result,0,285,1040,61,34,W,1,false)
			button(card,"home","MENIU PRINCIPAL",214,397,612,94,GOLD)
			button(card,"restart","ÎNCĂ O RUNDĂ",214,518,612,84,W)
	menu.modulate.a=0
	menu.create_tween().tween_property(menu,"modulate:a",1.0,.13)

func options():
	var card=panel(menu,472,45,976,990,NAVY,50,24)
	text(card,"SETĂRI",0,25,976,80,54,GOLD)
	var keys=["Master","Music","Effects","Ambience","Character","sens","quality","size","full","vsync","fps"]
	var tags=["Volum general","Muzică","Efecte sonore","Ambianță","Personaj","Sensibilitate mouse","Calitate grafică","Rezoluție","Ecran complet","Sincronizare verticală","Afișează FPS"]
	var options={"quality":["Economic","Echilibrat","Ridicat"],"size":["1280 × 720","1600 × 900","1920 × 1080"]}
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
			var choices=options.get(key,["Nu","Da"])
			var b=button(card,key,choices[int(settings[key])],486,y,411,58,AQUA)
			b.pressed.connect(func():
				settings[key]=(int(settings[key])+1)%choices.size()
				b.text=choices[settings[key]]
				action.call("apply"))
	button(card,"back","ÎNAPOI",266,897,444,73,GOLD)
