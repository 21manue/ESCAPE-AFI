extends Control
var g
var upper=true
const BG="13213f"
const WHITE="fff7e6"
const GOLD="ffcd47"
const MINT="49f0d2"
const SEA="27668b"
const PINK="a34367"
const GRAPE="6851a7"
const GREEN="197964"
const ORANGE="ae522c"
func mark(x,z):return Vector2(482+x*8.64,546+z*8.64)
func world(v):return mark(-v.z,v.x)
func block(x,z,w,h,col):
	draw_rect(Rect2(mark(x,z),Vector2(w,h)*8.64),Color(col))
func line(a,b,w,c):
	draw_line(a,b,Color(c),w,true)
func label(at,value,fs=21,col=WHITE,max_width=999):
	var font=g.ui.normal
	var w=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if w>max_width:fs=maxi(10,int(fs*max_width/w))
	w=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	draw_string(font,at+Vector2(-w*.5,fs*.35),value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(col))
func flag(x,z,msg,fs=21,col=WHITE):label(mark(x,z),msg,fs,col)
func _draw():
	if not is_instance_valid(g):return
	draw_rect(Rect2(-1500,-1200,4900,3600),Color("0c142aeb"))
	draw_style_box(g.ui.style(BG,40,14),Rect2(69,47,1782,986))
	label(Vector2(327,118),"AFI    /    GHIDUL MALLULUI",33,GOLD)
	label(Vector2(959,119),"[ 1 ]    PARTER            [ 2 ]    ETAJ",29)
	line(Vector2(981 if upper else 747,151),Vector2(1164 if upper else 942,151),5,MINT)
	label(Vector2(1615,118),"M  /  Esc    Înapoi la joc",24)
	block(-31,-17,127,34,"3b5272")
	if upper:
		block(-45.6,-22,14.4,51,GREEN)
		flag(-39,4,"TERASA TÂMPA",24)
		for b in preload("res://scripts/mall.gd").BLOCKS:
			if not b[6]:continue
			block(b[0],b[2],b[1]-b[0],b[3]-b[2],"2a3a5a")
		flag(26,-7.2,"ATRIU",21,MINT)
		flag(-8,-5.7,"ESPLANADĂ",22)
		flag(-8,-2.2,"Mese și gustări",18)
	else:
		block(96,-31,12,62,"3b5272")
		block(108,-32,17,65,"314661")
		block(125,-37,14,74,"253349")
		for i in 12:block(132,-35+i*6,.25,3,"a1aec4")
		block(116,-26,32,6,SEA)
		flag(132,-23,"PASAJ   →   CAMERA DE COMERȚ",17)
		block(121,6,3,11,MINT)
		flag(123,20,"STAȚIE AFI",18,MINT)
		block(102,-5,12,8,GOLD)
		flag(108,-1,"IEȘIRE",19,BG)
		flag(116,28,"15 NOIEMBRIE",17)
	var plan=preload("res://scripts/mall.gd")
	for b in plan.BLOCKS:
		if b[5]==0.0:continue
		var zt=(b[2]+b[3])*.5-plan.RUN*.5
		block(b[5]-plan.WELL,zt,plan.WELL*2,plan.RUN,BG)
		line(mark(b[5],zt),mark(b[5],zt+plan.RUN),30,GOLD)
		flag(b[5],zt+plan.RUN*.5,"RULANTE",15,BG)
	for s in g.world.get_node("Mall").get_children():
		if not s.has_meta("store") or (s.position.y> -3)!=upper:continue
		var d=s.get_meta("depth")
		var w=s.get_meta("width",10.0)
		var drift=d*tan(s.rotation.y)
		var name_id=s.get_meta("store")
		var kind=s.get_meta("kind","")
		var color=SEA
		if kind in ["tech","arcade","electronics","phone","toys","books"]:color=GRAPE
		if kind in ["color","femme","premium","street","sport","sneakers"]:color=PINK
		if kind in ["hyper","gate","beauty"]:color=GREEN
		if kind in preload("res://scripts/stores.gd").FOOD:color=ORANGE
		var poly=PackedVector2Array()
		for coord in [Vector3(-w*.5,0,0),Vector3(w*.5,0,0),Vector3(w*.5+drift,0,-d),Vector3(-w*.5+drift,0,-d)]:
			poly.append(world(s.to_global(coord)))
		draw_colored_polygon(poly,Color(color))
		poly.append(poly[0])
		draw_polyline(poly,Color(BG),3,true)
		var center=(poly[0]+poly[2])*.5
		var words=name_id.split(" ",false,1)
		if words.size()>1 and d>6:
			label(center+Vector2.UP*11,words[0],20,WHITE,w*7.75)
			label(center+Vector2.DOWN*11,words[1],20,WHITE,w*7.75)
		else:label(center,name_id,20,WHITE,w*7.75)
		line(world(s.to_global(Vector3(-1.28,0,0))),world(s.to_global(Vector3(1.28,0,0))),4,MINT)
	var here=g.player.position
	if (here.y> -3)==upper:
		var raw=world(here)
		var p=raw.clamp(Vector2(122,195),Vector2(1785,888))
		var v=Vector2.RIGHT.rotated(-g.orbit.yaw)
		draw_circle(p,19,Color(BG))
		draw_circle(p,14,Color(MINT))
		draw_colored_polygon(PackedVector2Array([p+v*34,p+v.orthogonal()*10,p-v.orthogonal()*10]),Color(MINT))
		draw_circle(p,6,Color(WHITE))
		if raw!=p:label(p+Vector2.UP*33,"ÎN EXTERIOR",20,MINT)
	var labels=["Mâncare","Haine și sport","Tech și joacă","Îngrijire și alimente","Alte magazine","Scări","Tu"]
	for i in labels.size():
		var x=185+[0,212,445,709,1003,1236,1416][i]
		draw_circle(Vector2(x,953),12,Color([ORANGE,PINK,GRAPE,GREEN,SEA,GOLD,MINT][i]))
		draw_string(g.ui.normal,Vector2(x+23,961),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color(WHITE))
