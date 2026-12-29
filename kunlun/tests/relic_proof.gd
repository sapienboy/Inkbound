extends SceneTree
## Check imported originals side by side, at the sizes used by the game.
const Gear=preload("res://scripts/loadout.gd")
func _initialize():
	var sheet=Image.create(1080,7*132,false,Image.FORMAT_RGBA8)
	var hashes=[]
	var bad=[]
	for id in Gear.BARE:
		var file="res://assets/gear/%d.png"%id
		var tex=load(file)
		if not tex:
			bad.append(file)
			continue
		var cel=tex.get_image()
		if cel.is_compressed():cel.decompress()
		cel.convert(Image.FORMAT_RGBA8)
		var bounds=cel.get_used_rect()
		var digest=hash(cel.get_data())
		if digest in hashes or cel.get_width()!=384 or cel.get_height()!=384:bad.append(id)
		if not Rect2i(4,4,376,376).encloses(bounds) or maxi(bounds.size.x,bounds.size.y)<301:bad.append(id)
		hashes.append(digest)
		var pt=Vector2i(id%6*180,floori(float(id)/6.)*132)
		sheet.fill_rect(Rect2i(pt,Vector2i(179,131)),Color("d5dfd6"))
		sheet.fill_rect(Rect2i(pt+Vector2i(116,0),Vector2i(63,131)),Color("192e3a"))
		for side in [112,56,36]:
			var icon=cel.duplicate()
			icon.resize(side,side,Image.INTERPOLATE_LANCZOS)
			var offset=Vector2i(2,9) if side==112 else Vector2i(119,6) if side==56 else Vector2i(129,79)
			sheet.blend_rect(icon,Rect2i(0,0,side,side),pt+offset)
	var out=ProjectSettings.globalize_path("res://../review/relic-proof.png")
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	sheet.save_png(out)
	print("Imported ",hashes.size()," unique ",hashes.size()-bad.size()," errors ",bad)
	quit(0 if bad.is_empty() else 1)
