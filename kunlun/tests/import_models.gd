extends SceneTree

func _initialize() -> void:
	var file=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.READ)
	assert(file and file.get_buffer(4).get_string_from_ascii()=="KLN1")
	var meta={}
	for k in file.get_32():
		var name=file.get_buffer(file.get_16()).get_string_from_utf8()
		var parent=file.get_buffer(file.get_16()).get_string_from_utf8()
		var pivot=Vector3(file.get_float(),file.get_float(),file.get_float())
		var count=file.get_32()
		var triangles=file.get_32()
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=file.get_buffer(count*12).to_vector3_array()
		arrays[Mesh.ARRAY_NORMAL]=file.get_buffer(count*12).to_vector3_array()
		arrays[Mesh.ARRAY_COLOR]=file.get_buffer(count*16).to_color_array()
		arrays[Mesh.ARRAY_INDEX]=file.get_buffer(triangles*12).to_int32_array()
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.resource_name=name
		mesh.set_meta("pivot", pivot)
		mesh.set_meta("parent_part",parent)
		var path="res://assets/mesh/"+name+".res"
		var ok=ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)
		if ok!=OK:
			push_error("Could not write "+name)
			quit(1)
			return
		meta[name]=triangles
		print(name," ",triangles," ",mesh.get_aabb())
	assert(file.get_position()==file.get_length())
	print("本次导入 ",meta.size()," 个网格")
	quit()
