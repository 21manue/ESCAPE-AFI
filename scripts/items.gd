extends RefCounted
const INFO={
	"Fist":["Pumni","Alternează mâinile și împinge obiectele din apropiere.",false],
	"Juice":["Suc de zmeură","Bea o sticlă pentru a recupera 30 de puncte de viață.",true],
	"Brush":["Mătura cu ochi","O lovitură largă pentru cutii și musafiri nepoftiți.",false],
	"Splash":["Stropici","Pistol cu apă. Apasă R pentru a umple rezervorul.",false]}
var pack=[]
var bar=[{"id":"Fist","qty":1},null,null,null]
var selected=0
var hp=76
var tank=12
var capacity=12
signal changed
func _init():
	pack.resize(24)
	for i in 3:
		var obj={"id":["Juice","Brush","Splash"][i],"qty":4 if i==0 else 1}
		pack[i]=obj
		bar[i+1]=obj
	pack[3]={"id":"Juice","qty":2}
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
	elif pack[into]:bar[-from-1]=pack[into]
	changed.emit()
func drink():
	var item=bar[selected]
	if not item or item.id!="Juice" or item.qty<1 or hp>=100:return false
	item.qty-=1
	hp=mini(100,hp+30)
	if item.qty==0:
		for i in pack.size():
			if is_same(pack[i],item):pack[i]=null
		for i in 4:
			if is_same(bar[i],item):bar[i]=null
		selected=0
	changed.emit()
	return true

