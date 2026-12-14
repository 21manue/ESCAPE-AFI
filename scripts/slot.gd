extends Panel
var host
var index:int
var item
var icon=TextureRect.new()
var amount
var hot=false
var picked=false
func setup(owner_ui,id):
	host=owner_ui
	index=id
	hot=id<0
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	size=Vector2.ONE*(102 if hot else 69)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size=Vector2.ONE*(72 if hot else 60)
	icon.position=(size-icon.size)*.5
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(icon)
	amount=host.ui.text(self,"",0,size.y-29,size.x-8,26,19,"fffde8",2)
	amount.add_theme_constant_override("outline_size",7)
	amount.add_theme_color_override("font_outline_color",Color("152342"))
	if hot:
		var pill=host.ui.panel(self,3,3,29,29,"192343",11)
		host.ui.text(pill,str(-id),0,0,29,28,18,"fff0b0")
	mouse_entered.connect(func():paint(true);host.inspect(item))
	mouse_exited.connect(func():paint(false))
func paint(over=false):
	var s=host.ui.style("546898" if over else ("386579" if picked else ("273c61" if item else "202f50")),19,4)
	s.set_border_width_all(5 if picked else 2)
	s.border_color=Color("ffcf39" if picked else ("5cedd9" if over else "47587a"))
	if item and item.id in host.data.WEAR:s.border_color=Color(host.data.COLORS[host.data.WEAR[item.id][4]])
	add_theme_stylebox_override("panel",s)
func refresh(obj,sel):
	item=obj
	picked=sel
	icon.texture=host.data.icon(item.id) if item else null
	amount.text=""
	tooltip_text=""
	if item:
		var info=host.data.INFO[item.id]
		tooltip_text=info[0]+"\n"+info[1]
		if info[2]:amount.text="×"+str(item.qty)
		if item.id=="Splash":amount.text=str(host.data.tank)+"/"+str(host.data.capacity)
	paint()
func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==2 and item:
		host.data.equip(item)
		host.inspect(item)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index==1 and item:
		if hot:host.data.select(-index-1)
		else:host.choice=index;host.refresh()
		host.inspect(item)
func _get_drag_data(_p):
	if not item or index==-1:return null
	var pic=TextureRect.new()
	pic.texture=icon.texture
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.size=Vector2(76,76)
	set_drag_preview(pic)
	return {"source":index}
func _can_drop_data(_p,d):return index!=-1 and d is Dictionary and d.has("source")
func _drop_data(_p,d):
	host.data.move(d.source,index)
	host.choice=index
	host.refresh()
	host.inspect(item)
