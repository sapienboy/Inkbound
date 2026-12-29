extends "res://tests/season_review.gd"
## Draw the actual union of the seven collision circles at ground level. Scarlet
## dashes mark the wall; the golden line shows where the hero's centre stops.
## These marks exist only on the proof, never in the gameplay viewport.
func _initialize():call_deferred("inspect")

func outline(surface:Image,row,extended:bool):
	var origin=row[1]
	var previous=Vector2i.ZERO
	var count=0
	var nearby=world.pillars.filter(func(o):return o.kind=="deity" and o.p.distance_to(origin)<9.)
	for i in 461:
		var dir=Vector2.from_angle(i*TAU/460.)
		var lo=0.
		var hi=12.*row[3]
		for k in 15:
			var mid=(lo+hi)*.5
			var p=origin+dir*mid
			var inside=false
			for o in nearby:
				if o.kind=="deity" and o.p.distance_to(p)<o.radius+(.342 if extended else 0.):
					inside=true
					break
			if inside:lo=mid
			else:hi=mid
		var at=Vector2i((view.stage.project(origin+dir*lo)*.8).round())
		if i and i%11<7:
			var delta=at-previous
			var steps=maxi(1,maxi(abs(delta.x),abs(delta.y)))
			for n in steps:
				var pixel=Vector2i(Vector2(previous).lerp(at,n/float(steps)))
				surface.fill_rect(Rect2i(pixel,Vector2i(2,2)),Color("f6de70") if extended else Color("fa3156"))
		previous=at
		count+=1
	return count

func inspect():
	var args=OS.get_cmdline_user_args()
	if DisplayServer.get_name()=="headless":
		print("Collision overlay inspection requires a graphics device.")
		quit()
		return
	root.size=Vector2i(1280,720)
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world,false)
	plain=true
	for i in ([0,1,2,3] if "all" in args else [0,1]):
		var row=world.high_rocks[i]
		var board=Image.create(1280,1080,false,Image.FORMAT_RGBA8)
		for c in 6:
			var b=fixture(c,row[1]-Vector2(0.,4.8*row[3]))
			await frame(b)
			b.time+=1.331
			var im=await shot(b)
			if "raw" not in args:
				outline(im,row,true)
				outline(im,row,false)
			if i==1:im.save_png(ProjectSettings.globalize_path(out+("raw-" if "raw" in args else "")+"pier%d.png"%c))
			im.resize(640,360,Image.INTERPOLATE_LANCZOS)
			board.blit_rect(im,Rect2i(0,0,640,360),Vector2i(640*(c%2),360*floori(c/2.)))
		board.save_png(ProjectSettings.globalize_path(out+("before-" if "before" in args else "")+("raw-" if "raw" in args else "")+"steps%d.png"%i))
		print("Monument ",i," ",row[1]," done.")
	quit()
