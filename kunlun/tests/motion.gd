extends SceneTree
const Composition=preload("res://scripts/ink_view.gd")
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/loadout.gd")
var world=Land.new()
var view
func _initialize():
	call_deferred("proof")
func capture(game,path):
	for i in 2:
		view.show_frame(game,.491,false)
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review/"+path+".png"))
	print("Shot ",path," ",game.time if game else .0)
func proof():
	root.size=Vector2i(1280,720)
	view=Composition.new()
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	await capture(null,"gtitle")
	var seeds={}
	for j in 512:
		var id=Gear.new(j).found()
		if id not in seeds:seeds[id]=j
	print("ITEM SEEDS ",seeds)
	for id in 18:
		var b=Battle.new(world,seeds[id])
		var ult_time=0.
		var once=false
		for f in 670:
			if b.kit.pending>0:
				b.kit.draw_insight()
				b.study(0)
			b.tick(1./60.)
			if b.time>4.51 and b.energy>99.99 and not once:
				once=b.burst(true)
				if once:ult_time=b.time
			if once:
				var idx=roundi((b.time-ult_time)*60.)
				if idx in [20,28,46,71]:
					await capture(b,"attack%d-%d"%[id,idx])
				if idx>73:break
		print("Test ",id," ",b.kit.picked," ult ",once," health ",b.hp)
	var grid=Image.create(1080,1218,false,Image.FORMAT_RGBA8)
	for id in 18:
		var path=ProjectSettings.globalize_path("res://../review/attack%d-%d.png"%[id,46 if id in [0,1,4,8,10] else 28])
		var im=Image.load_from_file(path)
		im.convert(Image.FORMAT_RGBA8)
		im.resize(360,203,Image.INTERPOLATE_LANCZOS)
		grid.blit_rect(im,Rect2i(0,0,360,203),Vector2i((id%3)*360,floori(id/3.)*203))
	grid.save_png(ProjectSettings.globalize_path("res://../review/catalogue.png"))
	quit()
