extends RefCounted
var m
var g
const STEEL="20334b"
const WHITE="f5f4ec"
const LIME="6cbf62"
const H=6.4
func panel(pos,d):
	var v=m.w.box(g,pos,d,WHITE,0)
	v.material_override=ShaderMaterial.new()
	v.material_override.shader=preload("res://assets/facade.gdshader")
	m.w.solid(g,pos,d)
func ramp(a,b,width,n):
	var v=b-a
	var bse=Basis(Vector3.BACK,atan2(v.y,v.x))
	m.w.solid(g,(a+b)*.5-bse.y*.144,Vector3(v.length(),.3,width)).basis=bse
	for i in n:
		var at=a.lerp(b,(i+.5)/n)
		m.part(at-Vector3.UP*.14,Vector3(v.x/n+.001,.28,width),"bcb7ab")
		m.part(at+Vector3.UP*.013,Vector3(v.x/n,.042,width),WHITE)
		m.part(at+Vector3(v.x/n*.41,.036,0),Vector3(.034,.009,width),"7d848a")
func build(o):
	m=o.m
	g=m.group("Bulevard_15_Noiembrie",0,-H,0)
	m.reach=146
	m.kit_shadow=true
	# Two-storey glass vestibule, cladding, a wide high landing and a stepped apron.
	for s in [-1,1]:
		var z=-1.24+s*17.82
		panel(Vector3(108,7.23,z),Vector3(.25,14.46,27.42))
		panel(Vector3(102,7.23,-1.24+s*31.42),Vector3(12.1,14.46,.24))
		for j in range(1,8):
			m.part(Vector3(108.155,j*1.806,z),Vector3(.069,.048,27.39),STEEL)
		for j in 10:
			m.part(Vector3(108.19,7.25,-1.24+s*(4.17+j*3)),Vector3(.14,14.54,.085),STEEL)
		for j in 4:
			var p=Vector3(100.5+j*1.95,0,s*9-1)
			m.kit("Planter",p,0,1.3)
		for j in 3:
			var p=Vector3(101,0,s*(14+j*6))
			m.kit("ParkBench",p,PI/2)
			m.kit("TreeTall",p+Vector3(0,0,2.4),0,.87,false)
			m.lamp(p+Vector3.UP*4,4.7,9)
		for j in 5:
			var x=99+j*2
			m.part(Vector3(x,9.3,s*13),Vector3(.24,.24,33),WHITE)
		for j in 6:
			var at=Vector3(105.4,0,s*(9+j*3.47))
			m.kit("OutTable",at)
			for k in [-1,1]:m.kit("OutChair",at+Vector3(k*.87,0,0),-k*PI/2)
		for j in 2:
			m.part(Vector3(107.99,2.8,-1.24+s*(4.13+j*3.7)),Vector3(.38,5.6,.33),STEEL)
		m.part(Vector3(109,5.58,-1.24+s*3.85),Vector3(7,.25,.23),STEEL)
		m.kit("Bin",Vector3(111,.0,s*9.1))
		for j in 3:
			var zz=-1.24+s*(9.6+j*2.39)
			m.kit(["FlagTeal","FlagSun","FlagRed"][j],Vector3(112,0,zz),PI/2,1.24,false)
		for j in 10:
			var p=Vector3(114.34,0,s*(8+j*1.29))
			m.kit("FlowerBush",p,j,.85,false)
		m.kit("FlowerBed",Vector3(114.3,0,s*11),PI/2,1.88)
		for j in 4:
			var v=Vector3(110.3,0,s*(15+j*3.67))
			m.kit("OutTable",v)
			for k in [-1,1]:m.kit("OutChair",v+Vector3(0,0,k*.81),PI if k==1 else 0)
			m.kit("Parasol",v,0,.91,false)
		for j in 5:
			var p=Vector3(113.8,0,s*(21+j*3.4))
			m.kit("Planter",p)
			m.kit("TreeRound",p,0,.73,false)
	m.wall(Vector3(102,14.53,-1.24),Vector3(12.6,.48,63.4),STEEL,true,"Roof")
	panel(Vector3(108,10.05,-1.24),Vector3(.26,8.82,8.25))
	m.wall(Vector3(108,5.64,-1.24),Vector3(8,.32,16),STEEL)
	m.part(Vector3(108,5.43,-1.24),Vector3(7.85,.072,15.92),"ffedbf","Light")
	m.part(Vector3(108.25,14.3,-1.24),Vector3(.38,.41,63.28),STEEL)
	m.lettering(Vector3(108.49,12.58,-1.24),"AFI  BRAȘOV",2.4,WHITE,PI/2,200)
	m.lettering(Vector3(112.04,5.64,-1.24),"INTRARE     •     15 NOIEMBRIE",.229,WHITE,PI/2,76)
	for t in [-1,1]:
		m.lettering(Vector3(108.46,8.81,-1.24+18*t),"ALTCEVA" if t<0 else "ZARVA",1.3,"fff8e2",PI/2,98)
		m.lettering(Vector3(108.46,7.07,-1.24+18*t),"NAIBA" if t<0 else "NOR DE ZAHĂR",.91,"ffbe54",PI/2,96)
		for j in 3:
			m.lamp(Vector3(110,4.1,-1.25+t*(3+j*8)),3.1,9)
	ramp(Vector3(102,0,-1.24),Vector3(104,.9,-1.24),8.1,6)
	m.wall(Vector3(107.7,.45,-1.24),Vector3(7.4,.9,8.1),"ddd9d2")
	ramp(Vector3(111.4,.9,-1.24),Vector3(113.4,0,-1.24),8.1,6)
	for s in [-1,1]:
		m.rail(Vector3(104,.9,-1.24+s*4.05),Vector3(111.4,.9,-1.24+s*4.05))
	for x in [118.8,124.4]:
		for z in [-17,3,23,36]:
			m.part(Vector3(x,3.98,z),Vector3(.132,7.96,.132),"438c58","Columns")
			m.line(Vector3(x,7.8,z),Vector3(x+3,8.22,z),.094,.12,STEEL)
			m.part(Vector3(x+3,8.18,z),Vector3(1,.13,.35),"fff2cb","Light")
	for x in [128.5,129.2,135.2,135.9]:
		m.part(Vector3(x,7.49,0),Vector3(.029,.033,129),STEEL)
	for z in [-43,-17,3,23,36]:m.part(Vector3(132,7.52,z),Vector3(24,.03,.044),STEEL)
	for z in [-16,4,14,24]:
		m.lamp(Vector3(122,5.6,z),4.4,10.7,"ffdfa0")
	for z in [8,14]:
		m.kit("BusStop",Vector3(122.67,0,z),PI/2)
		m.kit("FlowerBed",Vector3(121,0,z),PI/2)
	m.kit("Bus",Vector3(127.79,0,10.8),PI)
	m.lamp(Vector3(127.79,1,4.52),2.65,5.6,"fcf6d4")
	m.lettering(Vector3(127.79,2.58,5.46)," 4   •   GARA",.183,"ffda6f",PI,60)
	m.part(Vector3(124.5,1.78,4.4),Vector3(.114,3.56,.114),STEEL)
	m.part(Vector3(124.5,3.22,4.4),Vector3(.145,.75,2.64),"166685")
	m.lettering(Vector3(124.39,3.22,4.4),"STAȚIE   /   AFI",.212,WHITE,-PI*.5,63)
	for z in [-14,22,32]:
		m.kit("ParkBench",Vector3(122.48,0,z),PI/2)
	for j in 4:
		var p=Vector3(152.2,0,-34+j*19)
		m.kit(["BlockA","BlockC"][j%2],p,PI*.5,.88)
		if j==0:m.lettering(Vector3(144.65,5,-34),"CAMERA DE COMERȚ",.71,WHITE,-PI/2,105)
	o.paths["plaza"]=[Vector3(117,-H,19),Vector3(119,-H,6),Vector3(118,-H,-12),Vector3(115,-H,-15),Vector3(116,-H,-1),Vector3(118,-H,7)]
	tunnel()
func tunnel():
	var a=Vector3(116,0,-23)
	var b=Vector3(124,-3.6,-23)
	var c=Vector3(140,-3.6,-23)
	var d=Vector3(148,0,-23)
	ramp(a,b,5.94,22)
	ramp(c,d,5.94,22)
	m.wall(Vector3(132,-3.75,-23),Vector3(16,.3,6),WHITE)
	for s in [-1,1]:
		var z=-23+3*s
		m.wall(Vector3(132,-1.84,z),Vector3(32,3.68,.22),"84a6bd")
		m.part(Vector3(132,-2.14,z-.127*s),Vector3(22,.24,.055),"147587")
		for x in [116,140]:
			m.rail(Vector3(x,0,z),Vector3(x+8,0,z))
		for x in [124,140]:
			m.part(Vector3(x,1.53,z),Vector3(.14,3.06,.14),STEEL)
	for x in [124,140]:
		m.part(Vector3(x,3.11,-23),Vector3(.22,.96,6.27),"147587")
		m.lettering(Vector3(x-.13,3.11,-23),"PASAJ   •   CAMERA DE COMERȚ",.272,WHITE,-PI/2,56)
		m.lettering(Vector3(x+.13,3.11,-23),"PASAJ   •   AFI",.32,WHITE,PI/2,56)
	for i in 6:
		m.part(Vector3(125+i*2.72,-.534,-23),Vector3(.48,.108,3.63),"fff6d8","Light")
		m.lamp(Vector3(125+i*2.72,-.96,-23),1.81,5.5)
