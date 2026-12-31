extends SceneTree
## One 312 × 288 atlas. Top 216 rows are the carved inkstone face.
## The remaining tile runs along a bent strip, rather than pasting body
## segments one over the next. Both prints use the same thirteen pigments.
const PALETTE=["0d1b27","1f3240","145767","2cbbb3","9af8de","8bdfed","9e532c","f6c860","ffe595","fffbe3","662229","c33423","f45424"]

func skin()->String:
	var parts=PackedStringArray()
	parts.append('<g transform="translate(0,148)"><rect width="208" height="40" fill="#0d1b27"/>')
	parts.append('<path fill="#145767" d="M0 5H208V34H0Z"/><path fill="#2cbbb3" d="M0 4H208V10H0Z"/>')
	for i in range(-1,12):
		var ink="#145767" if i%2 else "#1f3240"
		var shift=18*i
		parts.append('<g transform="translate(%d,0)">'%shift)
		parts.append('<path d="M0 28L14 28L20 36L6 36Z" fill="#9e532c" stroke="#0d1b27" stroke-width="1.9"/>')
		parts.append('<path d="M2 29H13L18 33L6 34Z" fill="#f6c860"/>')
		parts.append('<path d="M-2 17Q0 38 17 26L23 16Z" fill="%s" stroke="#0d1b27" stroke-width="2.1"/>'%ink)
		parts.append('<path d="M3 23Q6 30 17 25Q7 27 3 23" fill="#2cbbb3"/>')
		parts.append('<path d="M7 10Q8 30 26 21L29 10Z" fill="#145767" stroke="#0d1b27" stroke-width="1.7"/>')
		parts.append('<path d="M9 14Q12 27 25 20Q11 21 9 14" fill="#2cbbb3"/>')
		parts.append('<path d="M-2 6Q1 21 14 16L23 7Z" fill="#2cbbb3" stroke="#145767" stroke-width="2.2"/>')
		parts.append('<path d="M1 8Q7 20 17 13Q6 14 1 8" fill="#9af8de"/>')
		parts.append('<path d="M1 6L10 4L19 6L14 9Z" fill="#9af8de"/>')
		if i%3==0:parts.append('<path d="M3 5L13 5L11 7Z" fill="#fffbe3"/>')
		parts.append('</g>')
	parts.append('</g>')
	return "".join(parts)

func _initialize():
	var input=OS.get_cmdline_user_args()
	var src=input[0] if input.size()==2 else "res://../authoring/ink_dragon.svg"
	var dst=input[1] if input.size()==2 else "res://assets/swordplay/ink_dragon.png"
	var xml=FileAccess.get_file_as_string(src).replace("<!--SCALES-->",skin())
	var image=Image.new()
	if image.load_svg_from_string(xml,1.5)!=OK:
		quit(1)
		return
	assert(image.get_size()==Vector2i(312,288))
	var ink=[]
	for code in PALETTE:ink.append(Color(code))
	var grain=RandomNumberGenerator.new()
	grain.seed=3895
	for y in image.get_height():
		for x in image.get_width():
			var raw=image.get_pixel(x,y)
			if raw.a<.437:
				image.set_pixel(x,y,Color.TRANSPARENT)
				continue
			var best=INF
			var match_id=0
			for i in ink.size():
				var d=raw-ink[i]
				var error=d.r*d.r+d.g*d.g+d.b*d.b
				if error<best:
					match_id=i
					best=error
			# Keep the silhouette and the gold eye crisp. Scumble only the
			# interior jade midtones, using a fixed, independent random stream.
			if match_id in [1,2,3,4] and grain.randf()<.046:match_id-=1
			image.set_pixel(x,y,ink[match_id])
	var code=image.save_png(dst)
	print("Ink dragon ",image.get_size()," atlas bytes ",image.save_png_to_buffer().size()," result ",code)
	quit(0 if code==OK else 1)
