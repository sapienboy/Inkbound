extends SceneTree
func _initialize():
	var a=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/atlas.json"))
	var issues=[]
	var count=0
	for id in a:
		var k=a[id]
		var j=0
		for src in k.sheets:
			var im=Image.new()
			im.load_png_from_buffer(FileAccess.get_file_as_bytes(src))
			for y in floori(im.get_height()/k.h):
				for x in int(k.dir):
					var boundary=im.get_region(Rect2i(x*k.w,y*k.h,k.w,k.h)).get_used_rect()
					if boundary.position.x<1 or boundary.end.x>k.w-1 or boundary.position.y<1 or boundary.end.y>k.h-1:issues.append([id,j,x,y,boundary])
					count+=1
			j+=1
	print("Cells ",count," edge contact ",issues.size()," ",issues.slice(0,5).map(func(a):return str(a[0],a[1]," ",a[3]," xy=",a[4].position,"-",a[4].end)))
	quit(0 if not issues else 1)
