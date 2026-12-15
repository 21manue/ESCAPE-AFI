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
const AFI=preload("res://scripts/afi/layout.gd")
const S=6.9
const FOOD_KINDS=["burger","cafe","dessert","fries","grill","taco"]
# Plan metres (scripts/afi/layout.gd) to screen: north up, the whole building and both terraces fit.
func mark(px,py):return Vector2(471+px*S,214+(86-py)*S)
func world(v):
	var q=AFI.plan(v)
	return mark(q.x,q.y)
func rect(r,col):
	draw_rect(Rect2(mark(r[0],r[3]),Vector2(r[2]-r[0],r[3]-r[1])*S),Color(col))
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
	var f=1 if upper else 0
	rect([0,0,AFI.LEN,AFI.WIDTH],"3b5272")
	if not upper:rect([0,AFI.WIDTH,24.8,85],"3b5272")
	if upper:
		rect(AFI.TERRACE,GREEN)
		flag(153.8,8,"TERASA",20)
		for h in AFI.VOIDS:rect(h,"0c142a")
		draw_arc(mark(AFI.DOME.x,AFI.DOME.y),AFI.DOME.z*S,0,TAU,64,Color(MINT),3,true)
		flag(AFI.DOME.x,AFI.DOME.y,"CUPOLA",19,MINT)
	else:
		rect(AFI.TUCANO_TERRACE,GREEN)
		for d in AFI.DOORS:
			if d[0]!=0:continue
			var r=[0,d[2],0,d[3]]
			match d[1]:
				"W":r=[-1.5,d[2],1.5,d[3]]
				"E":r=[AFI.LEN-1.5,d[2],AFI.LEN+1.5,d[3]]
				"N":r=[d[2],AFI.WIDTH-1.5,d[3],AFI.WIDTH+1.5]
			rect(r,GOLD)
		flag(-7,38,"INTRARE",19,GOLD)
	for e in AFI.ESCALATORS:
		var h=AFI.escalator_hole(e)
		rect(h,BG)
		line(mark(h[0],(h[1]+h[3])*.5) if e.dir.x!=0 else mark((h[0]+h[2])*.5,h[1]),mark(h[2],(h[1]+h[3])*.5) if e.dir.x!=0 else mark((h[0]+h[2])*.5,h[3]),12,GOLD)
	for sh in AFI.SHOPS:
		if sh.floor!=f and not (sh.get("storeys",1)==2 and upper):continue
		var r=AFI.footprint(sh)
		var kind=sh.get("kind","")
		var color=SEA
		if kind in ["tech","books","jewelry"]:color=GRAPE
		if kind in ["femme","premium","street","sport","sneakers"]:color=PINK
		if kind in ["hyper","beauty","home"]:color=GREEN
		if kind in FOOD_KINDS:color=ORANGE
		rect(r,color)
		var a=mark(r[0],r[3])
		var b=mark(r[2],r[1])
		draw_rect(Rect2(a,b-a),Color(BG),false,3)
		var words=str(sh.title).split(" ",false,1)
		var c=(a+b)*.5
		var w=(b.x-a.x)*.9
		if words.size()>1 and b.y-a.y>50:
			label(c+Vector2.UP*10,words[0],18,WHITE,w)
			label(c+Vector2.DOWN*10,words[1],18,WHITE,w)
		else:label(c,sh.title,18,WHITE,w)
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
