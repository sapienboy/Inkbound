extends SceneTree
## Render the original palm and seeking seals onto the same limited inks as the live
## edges. Split pigment along the grain and leave the wrist open.
const COLORS=["0d1b27","662229","fe8a33","f6c860","ffe595","fffbe3"]

func _initialize():
	for name in ["mountain_hand","soul_talisman","soul_stamp"]:
		if not cut(name):
			quit(1)
			return
	quit()

func cut(mark:String)->bool:
	var ink=[]
	for value in COLORS:ink.append(Color(value))
	if mark!="mountain_hand":ink.insert(2,Color("c33423"))
	var src=FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://../authoring/"+mark+".svg"))
	var im=Image.new()
	if im.load_svg_from_string(src,1.5)!=OK:
		return false
	var grain=RandomNumberGenerator.new()
	grain.seed=705121
	for y in im.get_height():
		for x in im.get_width():
			var raw=im.get_pixel(x,y)
			if raw.a<.421:
				im.set_pixel(x,y,Color.TRANSPARENT)
				continue
			var distance=INF
			var tint=0
			for i in ink.size():
				var sep=raw-ink[i]
				var score=sep.r*sep.r+sep.g*sep.g+sep.b*sep.b
				if score<distance:
					tint=i
					distance=score
			var amount=grain.randf()
			var dry=smoothstep(297.,483.,y)*(.6+.38*sin(x*.45+y*.56)) if mark=="mountain_hand" else .045 if mark=="soul_stamp" else .0
			if dry>.0 and amount<dry*.764:
				im.set_pixel(x,y,Color.TRANSPARENT)
				continue
			if amount<.084:tint=maxi(0,tint-1)
			elif amount>.945:tint=mini(ink.size()-1,tint+1)
			var shade=ink[tint]
			shade.a=.88 if tint<2 and amount<.9 else 1.
			im.set_pixel(x,y,shade)
	print("Cut ",mark," ",im.get_size())
	return im.save_png("res://assets/swordplay/"+mark+".png")==OK
