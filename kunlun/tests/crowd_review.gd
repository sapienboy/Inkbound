extends "res://tests/season_review.gd"
## Art review only. Fixed mobs surround the hero at a gate, in a grove,
## by a sword and under a canopy. No rewards, positions or stats are saved.
const SPOTS=[Vector2(-1.96,13.88),Vector2(-9.916,4.4),Vector2(47.17,-8.716),Vector2(-32.3,44.13),Vector2(60.,59.),Vector2(9.13,22.16)]

func _initialize():call_deferred("inspect")

func mass(chapter:int,spot:Vector2):
	var b=fixture(chapter,spot)
	for i in range(72):
		var a=(i+.144)*2.39996
		var at=b.p+Vector2.from_angle(a)*(1.013+.151*i)
		var actor=b.create(b.CROW if i%12==10 else b.ELITE if i in [0,3,6,8] else b.FANG,at)
		actor.pos=world.free_point(at,actor.radius)
		actor.yaw=a+PI
		actor.phase=fposmod(.47*i,1.)
		actor.delta=b.p.distance_squared_to(actor.pos)
		b.active.append(actor)
	# This foreground elite deliberately overlaps the hero in the projection.
	var blocker=b.active[38]
	blocker.pos=world.free_point(b.p+Vector2(.03,-1.57),blocker.radius)
	blocker.yaw=PI*.51
	blocker.delta=b.p.distance_squared_to(blocker.pos)
	return b

func render_layer(b,player:bool,only:bool):
	view.show_frame(b,.0,low)
	for key in view.stage.groups.meshes:
		if (key.begins_with("silk") and not player) or (only and not key.begins_with("silk")):
			view.stage.groups.meshes[key].visible=false
	await RenderingServer.frame_post_draw
	var img=view.landscape.get_texture().get_image()
	for key in view.stage.groups.meshes:view.stage.groups.meshes[key].visible=view.stage.groups.counts[key]>0
	var pos=view.stage.project(b.p,1.247)/Vector2(1600.,900.)*Vector2(img.get_size())
	var rect=Rect2i(Vector2i(pos)-Vector2i(73,68),Vector2i(146,136))
	return img.get_region(rect)

func coverage(b):
	var a=await render_layer(b,true,true)
	var background=await render_layer(b,false,true)
	var none=await render_layer(b,false,false)
	var all=await render_layer(b,true,false)
	var visible=0
	var total=0
	for y in a.get_height():
		for x in a.get_width():
			var color=a.get_pixel(x,y)
			var base=background.get_pixel(x,y)
			if absf(color.r-base.r)+absf(color.g-base.g)+absf(color.b-base.b)<.153:continue
			total+=1
			var with_actor=all.get_pixel(x,y)
			var without=none.get_pixel(x,y)
			if absf(with_actor.r-without.r)+absf(with_actor.g-without.g)+absf(with_actor.b-without.b)>.061:visible+=1
	assert(total>55)
	return float(visible)/total

func inspect():
	if DisplayServer.get_name()=="headless":
		print("Crowd silhouette comparison requires a graphics device.")
		quit()
		return
	var args=OS.get_cmdline_user_args()
	mobile="mobile" in args
	low="low" in args
	size=Vector2i(844,475) if mobile else Vector2i(1280,720)
	root.size=size
	root.add_child(view)
	view.scale=Vector2.ONE*size.x/1600.
	view.setup(world,mobile)
	var prefix=("rim-" if "rim" in args else "")+("mobile-" if mobile else "")+("low-" if low else "")+("before-" if "before" in args else "")
	var board=Image.create(1280,1080,false,Image.FORMAT_RGBA8)
	for chapter in 6:
		var b=mass(chapter,SPOTS[chapter])
		await frame(b)
		b.time+=1.323
		await frame(b)
		var ratio=await coverage(b)
		print("Region ",chapter," at ",b.p," actors=",b.mobs.size()," visible=",snapped(100.*ratio,.1),"%")
		var scene=await shot(b)
		scene.save_png(ProjectSettings.globalize_path(out+prefix+"crowd%d.png"%chapter))
		scene.resize(640,360,Image.INTERPOLATE_LANCZOS)
		board.blit_rect(scene,Rect2i(0,0,640,360),Vector2i(640*(chapter%2),360*floori(chapter/2.)))
	board.save_png(ProjectSettings.globalize_path(out+prefix+"crowd.png"))
	quit()
