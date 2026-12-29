extends SceneTree
func _initialize():
	var path="res://assets/Godot-notices.txt"
	var out=FileAccess.open(path,FileAccess.WRITE)
	out.store_string(Engine.get_license_text())
	out.store_string("\n\nThird party notices for the "+Engine.get_version_info().string+" runtime\n")
	for part in Engine.get_copyright_info():
		out.store_string("\n"+str(part.name)+"\n")
		for sub in part.parts:
			for line in sub.copyright:out.store_string(str(line)+"\n")
			out.store_string(str(sub.license)+"\n")
	var licenses=Engine.get_license_info()
	for name in licenses:
		out.store_string("\n"+name+"\n"+licenses[name]+"\n")
	print("Notices ",out.get_position())
	out.close()
	quit()
