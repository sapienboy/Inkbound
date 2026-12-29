extends SceneTree
## Optional authoring step after art/icons/vault_reels.py. Preserve relief and
## shaded contours. An ink rim keeps the silhouette readable in a snowfield.
const CELL=112
const FILM="res://assets/gear/vault-cels.png"
const OUTLINE=Color("162a33")
func grade(source:Image):
	var dest=source.duplicate()
	for y in range(1,source.get_height()-1):
		for x in range(1,source.get_width()-1):
			var c=source.get_pixel(x,y)
			if c.a>=.59:
				var value=c.get_luminance()
				var mix=Color(value*.769,value*.934,value*.937)
				var toned=c.lerp(mix,.107)
				toned.a=1.
				dest.set_pixel(x,y,toned)
			else:
				var border=false
				for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
					if source.get_pixel(x+v.x,y+v.y).a>.563:
						border=true
						break
				dest.set_pixel(x,y,OUTLINE if border else Color.TRANSPARENT)
	return dest
func stage_deer(bad:Array):
	var atlas=Image.create(128*10,128*8,false,Image.FORMAT_RGBA8)
	var seen={}
	for frame in 10:
		for heading in 8:
			var path=ProjectSettings.globalize_path("res://../review/stag/%d-%d.png"%[frame,heading])
			var src=Image.load_from_file(path)
			if not src or src.get_size()!=Vector2i(128,128):
				bad.append(path)
				continue
			src.convert(Image.FORMAT_RGBA8)
			var rect=src.get_used_rect()
			var key=hash(src.get_data())
			if not Rect2i(2,2,124,124).encloses(rect) or key in seen or rect.size.y<55:
				bad.append([frame,heading,rect])
			seen[key]=true
			atlas.blit_rect(grade(src),Rect2i(0,0,128,128),Vector2i(128*frame,128*heading))
	if bad.is_empty():
		if atlas.save_png("res://assets/gear/stag-cels.png")!=OK:bad.append("stag atlas save")
		print("Stag ",seen.size()," poses")

func _initialize():
	var failures=[]
	if "stag" in OS.get_cmdline_user_args():
		stage_deer(failures)
		if failures:print("Stag rejected ",failures)
		quit(0 if not failures else 1)
		return
	var atlas=Image.create(CELL*16,CELL*18,false,Image.FORMAT_RGBA8)
	var bad=[]
	var hashes=[]
	for i in 24:
		for f in 12:
			var path=ProjectSettings.globalize_path("res://../review/vault-cels/%d-%d.png"%[i+18,f])
			var source=Image.load_from_file(path)
			if not source or source.get_size()!=Vector2i(CELL,CELL):
				bad.append(path)
				continue
			source.convert(Image.FORMAT_RGBA8)
			var bounds=source.get_used_rect()
			if not Rect2i(2,2,CELL-4,CELL-4).encloses(bounds) or maxi(bounds.size.x,bounds.size.y)<32:
				bad.append([i+18,f,bounds])
			var key=hash(source.get_data())
			if key in hashes:bad.append("duplicate "+path)
			hashes.append(key)
			var cell=i*12+f
			var origin=Vector2i(cell%16,cell/16)*CELL
			atlas.blit_rect(grade(source),Rect2i(0,0,CELL,CELL),origin)
	if bad.is_empty() and atlas.save_png(FILM)==OK:
		print("Baked ",hashes.size()," projected poses, ",atlas.get_size())
		quit(0)
	else:
		print("Atlas rejected ",bad)
		quit(1)
