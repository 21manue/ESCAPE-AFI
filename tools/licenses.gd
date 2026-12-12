extends SceneTree
func _initialize():
	var f=FileAccess.open("res://documentation/Godot-Licenses.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	for c in Engine.get_copyright_info():
		f.store_line(c.name)
		for p in c.parts:
			for line in p.copyright:f.store_line(line)
			f.store_line(p.license)
	var terms=Engine.get_license_info()
	for key in terms:
		f.store_line(key)
		f.store_line(terms[key])
	f.close()
	quit()