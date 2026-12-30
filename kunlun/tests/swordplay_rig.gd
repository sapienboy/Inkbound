extends "res://scripts/swordplay_rig.gd"
func _init():
	var file=FileAccess.open(ProjectSettings.globalize_path("res://../review/swordplay.klm"),FileAccess.READ)
	assert(file and file.get_buffer(4).get_string_from_ascii()=="INK1")
	for i in file.get_32():
		var key=file.get_buffer(file.get_16()).get_string_from_utf8()
		var pivot=Vector3(file.get_float(),file.get_float(),file.get_float())
		var n=file.get_32()
		var indices=file.get_32()
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
		data[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
		data[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
		data[Mesh.ARRAY_INDEX]=file.get_buffer(indices*4).to_int32_array()
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		parts[key]={"pivot":pivot,"mesh":mesh}
		if key.begins_with("foot"):
			parts[key].sole=[]
			for v in data[Mesh.ARRAY_VERTEX]:
				if v.y<-.116:parts[key].sole.append(v)
	assert(file.get_position()==file.get_length())
	file.close()
