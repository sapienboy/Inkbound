extends SceneTree
## Authoring pass only, run after both Blender studios have rendered sixteen poses.
func _initialize():
	var file="res://assets/gear/ancestral.png"
	var atlas=Image.create(16*112,18*112,false,Image.FORMAT_RGBA8)
	var preview=Image.create(112*6,112*3,false,Image.FORMAT_RGBA8)
	preview.fill(Color("8da0a9"))
	var clipped=[]
	var poses={}
	for id in 18:
		for index in 16:
			var path=ProjectSettings.globalize_path("res://../review/master-poses/%d-%d.png"%[id,index])
			var tile=Image.load_from_file(path)
			if not tile:
				quit(1)
				return
			tile.convert(Image.FORMAT_RGBA8)
			var src=tile.duplicate()
			for y in 112:
				for x in 112:
					var c=src.get_pixel(x,y)
					if c.a<.513:
						var ink=false
						for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT]:
							var p=Vector2i(x,y)+d
							if p.x>=0 and p.y>=0 and p.x<112 and p.y<112 and src.get_pixelv(p).a>.584:ink=true
						c=Color("203138") if ink else Color.TRANSPARENT
					else:
						c.a=1.
						var q=c.get_luminance()
						c=c.lerp(Color(.83*q,.94*q,.917*q),.094)
					tile.set_pixel(x,y,c)
			var crop=tile.get_used_rect()
			if not Rect2i(1,1,110,110).encloses(crop):clipped.append([id,index])
			poses[hash(tile.get_data())]=true
			assert(crop.size.x>=18 and crop.size.y>=18)
			atlas.blit_rect(tile,Rect2i(0,0,112,112),Vector2i(index*112,id*112))
			if index==3:preview.blend_rect(tile,Rect2i(0,0,112,112),Vector2i(id%6*112,floori(id/6.)*112))
	preview.save_png(ProjectSettings.globalize_path("res://../review/reliquary.png"))
	print("Master models ",poses.size()," cropped ",clipped)
	if clipped.is_empty():assert(atlas.save_png(file)==OK)
	quit(0 if clipped.is_empty() else 1)
