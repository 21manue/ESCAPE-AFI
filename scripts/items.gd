extends RefCounted
const WEAR={
	"Bunny":[0,"stamina",42,"ed94ac","Rar","Urechi Turbo","+42 energie"],
	"Frog":[0,"haste",.25,"79d44a","Epic","Broscoiul","+25% ritm de atac"],
	"Coat":[1,"hp",40,"f27e3a","Rar","Geaca Matlasă","+40 viață maximă"],
	"CloudTop":[1,"power",.45,"66d3ff","Legendar","Nor cu tunete","+45% daune"],
	"Boost":[2,"throw",.45,"ad62f3","Epic","Rucsac orbital","+45% forță la aruncare"],
	"Dash":[3,"speed",.18,"20c8cc","Epic","Colanți Fulger","+18% viteză"],
	"Pants":[3,"power",.22,"e75174","Rar","Blugi de forță","+22% daune"]}
const COLORS={"Rar":"6ddcff","Epic":"dc93ff","Legendar":"ffcf39"}
const FOOD={
	"Juice":["Suc de zmeură",30,3],"Kit":["Plasture XXL",65,0],"Pudding":["Budinca vie",24,9],
	"Fizz":["Soda Turbo",9,6],"Crunch":["Crocantul",10,8],"MilkCarton":["Lapte ninja",20,4],
	"CerealBox":["Cereale",13,6],"CoffeeCup":["Cafea",6,4],"Croissant":["Corn pufos",15,5],
	"Fries":["Cartofi",12,4],"Burger":["Burger",32,7],"Cola":["Cola",8,5],"Cake":["Tort",19,6],
	"Taco":["Taco",17,6],"Burrito":["Burrito",21,6],"SaladBowl":["Salată",25,5],"NoodleBox":["Tăiței",15,5]}
var INFO={
	"Baton":["Bagheta magică","Rapidă și crocantă. Daune de bază 29.",false],
	"Bonker":["Ciocan pufos","Jucărie de carnaval. Daune de bază 54.",false],
	"Fist":["Pumni","Alternează mâinile și împinge obiectele din apropiere.",false],
	"Juice":["Suc de zmeură","Bea o sticlă pentru a recupera 30 de puncte de viață.",true],
	"Brush":["Mătura cu ochi","O lovitură largă pentru cutii și musafiri nepoftiți.",false],
	"Splash":["Stropici","Pistol cu apă. Apasă R pentru a umple rezervorul.",false]}
var pack=[]
var bar=[{"id":"Fist","qty":1},null,null,null]
var selected=0
var hp=100
var wardrobe=["","","",""]
var nutrition=0
var energy=100.0
signal ate
func stat(id):
	var value=0.0
	for key in wardrobe:
		if key!="" and WEAR[key][1]==id:value+=WEAR[key][2]
	return value
func max_hp():return 100+int(stat("hp"))
func cap():return 100+nutrition+int(stat("stamina"))
func wear(id):
	var i=WEAR[id][0]
	var before=max_hp()
	wardrobe[i]=id
	hp=mini(max_hp(),hp+maxi(0,max_hp()-before))
	energy=minf(cap(),energy)
	changed.emit()
func equip(obj):
	if obj.id in WEAR:wear(obj.id)
	else:
		var i=bar.find(obj)
		if i<0:i=1 if obj.id in FOOD else 2
		bar[i]=obj
		select(i)
func add(id):
	for obj in pack:
		if obj and obj.id==id:
			if id in FOOD:obj.qty+=1
			equip(obj)
			return true
	var i=pack.find(null)
	if i<0:return false
	pack[i]={"id":id,"qty":1}
	equip(pack[i])
	return true
func icon(id):
	var path="res://assets/icons/"+id+".png"
	if ResourceLoader.exists(path):return load(path)
	return load("res://assets/"+(id if id in ["Fist","Splash","Brush","Juice"] else ("Hat" if id in WEAR else "Juice"))+".svg")
var tank=12
var capacity=12
signal changed
func _init():
	for id in WEAR:
		var w=WEAR[id]
		INFO[id]=[w[5],w[4]+"  •  "+w[6]+"    /    Clic dreapta pentru echipare",false]
	for id in FOOD:
		var f=FOOD[id]
		INFO[id]=[f[0],"+%d viață   •   +%d energie maximă (bonus din hrană până la 80)"%[f[1],f[2]],true]
	pack.resize(32)
	for i in 3:
		var obj={"id":["Juice","Brush","Splash"][i],"qty":2 if i==0 else 1}
		pack[i]=obj
		bar[i+1]=obj

func active():
	return bar[selected].id if bar[selected] else ""
func select(i):
	if bar[i]:
		selected=i
		changed.emit()
func move(from,into):
	if from==into or from==-1 or into==-1:return
	var obj=pack[from] if from>=0 else bar[-from-1]
	if not obj:return
	if into<0 and obj.id in WEAR:wear(obj.id);return
	if into<0:
		var i=-into-1
		for j in range(1,4):
			if is_same(bar[j],obj):bar[j]=bar[i]
		bar[i]=obj
	elif from>=0:
		var other=pack[into]
		if other and obj.id==other.id and INFO[obj.id][2]:
			other.qty+=obj.qty
			pack[from]=null
			for i in 4:
				if is_same(bar[i],obj):bar[i]=other
		else:
			pack[into]=obj
			pack[from]=other
	elif pack[into] and not pack[into].id in WEAR:bar[-from-1]=pack[into]
	changed.emit()
func drink():
	var item=bar[selected]
	if not item or not item.id in FOOD or item.qty<1:return false
	item.qty-=1
	hp=mini(max_hp(),hp+FOOD[item.id][1])
	nutrition=mini(80,nutrition+FOOD[item.id][2])
	energy=minf(cap(),energy+38)
	ate.emit()
	if item.qty==0:
		for i in pack.size():
			if is_same(pack[i],item):pack[i]=null
		for i in 4:
			if is_same(bar[i],item):bar[i]=null
		selected=0
	changed.emit()
	return true
