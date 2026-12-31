extends SceneTree
## Reuse the inks of the dragon. Keep gaps between the three articulated pieces.
const Pigments=preload("res://../authoring/bake_ink_dragon.gd")
func _initialize():
	var args=OS.get_cmdline_user_args()
	var path=args[0] if args else "res://assets/swordplay/ascension.png"
	var xml=FileAccess.get_file_as_string("res://../authoring/ascension.svg")
	var image=Image.new()
	if image.load_svg_from_string(xml,1.5)!=OK:
		quit(1)
		return
	assert(image.get_size()==Vector2i(540,420))
	var tones=[]
	for key in Pigments.PALETTE:tones.append(Color(key))
	for y in image.get_height():
		for x in image.get_width():
			var raw=image.get_pixel(x,y)
			if raw.a<.437:
				image.set_pixel(x,y,Color.TRANSPARENT)
				continue
			var match_color=Color.TRANSPARENT
			var best=INF
			for color:Color in tones:
				var d=raw-color
				var error=d.r*d.r+d.g*d.g+d.b*d.b
				if error<best:
					match_color=color
					best=error
			image.set_pixel(x,y,match_color)
	if image.save_png(path)!=OK:
		quit(1)
		return
	print("PASS crane ",image.get_size()," atlas bytes ",image.save_png_to_buffer().size())
	quit()
