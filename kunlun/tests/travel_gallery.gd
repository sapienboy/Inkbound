extends "res://tests/hd_layout.gd"
## Reference pages from a live walk, without editing inventory, health,
## score or speed. Captures deliberately include the menus a player opens.
const Walk=preload("res://tests/ridge_walk.gd")
func run():
	folder=ProjectSettings.globalize_path("res://../review/hd/live-route/")
	DirAccess.make_dir_recursive_absolute(folder)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.set_process_input(false)
	root.size=Vector2i(1920,1080)
	await process_frame
	g.video.light=false
	g.touch=false
	g.easy=true
	g.quiet=true
	g.no_music=true
	g.resize()
	g.action("settings")
	await render("settings")
	g.action("close")
	g.begin(4)
	var b=g.battle
	var k=b.kit
	var w=Walk.new(b)
	var open=false
	var forge=false
	var map=false
	while w.phase not in ["fail","done"] and w.tick<11500:
		var advanced=w.progress()
		if not advanced:continue
		if not open and k.boxes and k.picked.is_empty():
			open=true
			send(KEY_B)
			await render("choice")
			g.action("later")
		if not forge and k.boxes>0 and k.picked.size()>=3 and k.ready_to_refine():
			forge=true
			send(KEY_B)
			await render("choice2")
			send(KEY_F)
			await render("forge")
			assert(g.forging)
			g.action("close")
			g.action("later")
		if w.now=="cache":
			await render("sand",true)
		if not map and w.tick>898:
			map=true
			send(KEY_M)
			await render("map")
			tap("hunt",1)
			await render("hunt")
			tap("hunt",1)
			tap("mapback")
		if w.tick in [2119,2149,2453,6088,6154,7680,9217,9398,10260]:
			await render("live%d"%w.tick,true)
		if w.now=="return":
			send(KEY_C)
			await render("stats")
			send(KEY_C)
			send(KEY_I)
			await render("arsenal")
			send(KEY_I)
			g.action("bestiary")
			await render("collection")
			g.action("bookback")
			assert(g.page=="")
			break
	print("GALLERY ",w.phase," held ",k.picked," ",k.level.max()," rewards ",b.ridge.relics," stepped ",b.p," hp ",b.hp," grade ",k.grade)
	assert(b.ridge.relics==7 and open and forge and map and w.phase=="return")
	g.sounds.retire()
	for i in 12:await process_frame
	g.queue_free()
	await process_frame
	print("PASS live gallery ",captures)
	quit()
