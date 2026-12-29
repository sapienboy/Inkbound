extends SceneTree
## Rasterize our own SVG through Godot for the Windows application icon.
func _initialize():
	var source=FileAccess.get_file_as_string("res://assets/seal.svg")
	var images=[]
	for side in [16,24,32,48,64,128,256]:
		var img=Image.new()
		assert(img.load_svg_from_string(source,float(side)/128.)==OK)
		img.resize(side,side,Image.INTERPOLATE_LANCZOS)
		images.append(img.save_png_to_buffer())
	var path=ProjectSettings.globalize_path("res://../review/Inkbound.ico")
	var target=FileAccess.open(path,FileAccess.WRITE)
	target.store_16(0)
	target.store_16(1)
	target.store_16(images.size())
	var i=0
	var offset=6+images.size()*16
	for side in [16,24,32,48,64,128,256]:
		target.store_8(side%256)
		target.store_8(side%256)
		target.store_16(0)
		target.store_16(1)
		target.store_16(32)
		target.store_32(images[i].size())
		target.store_32(offset)
		offset+=images[i].size()
		i+=1
	for data in images:target.store_buffer(data)
	target.close()
	var proof=FileAccess.open(ProjectSettings.globalize_path("res://../review/brand.png"),FileAccess.WRITE)
	proof.store_buffer(images.back())
	proof.close()
	print("Seal ",offset)
	quit()
