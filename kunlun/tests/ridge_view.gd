extends "res://tests/hd_layout.gd"
## Review fixtures pose a known inventory and fixed attack clocks. Inputs and
## presentation use the shipped game. No progress is read or saved.
func run():
	folder=ProjectSettings.globalize_path("res://../review/hd/ridge/")
	DirAccess.make_dir_recursive_absolute(folder)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.low=false
	g.easy=true
	g.video.light=false
	g.quiet=true
	g.no_music=true
	var short="quick" in OS.get_cmdline_user_args()
	var sizes=[Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(844,390),Vector2i(390,844),Vector2i(1280,800)]
	if short:sizes=[Vector2i(1920,1080),Vector2i(844,390)]
	for s in sizes:
		root.size=s
		await process_frame
		g.touch=s.x<1000
		g.orientation_override=g.touch
		g.resize()
		g.begin(96)
		var b=g.battle
		var k=b.kit
		var land=g.world
		var h=b.ridge
		var detailed=s.x==1920 or s.x==2560
		b.transition()
		b.time=31.62
		k.grade=16
		k.rank=3
		k.dust=6
		for id in [0,0,0,0,2,37,5,9,1,4,6,10,12,20,31,32]:k.learn_item(id)
		k.stat.guard=.22
		k.stat.area=1.32
		k.stat.rate=1.4
		k.stat.power=1.57
		b.hp=109.
		b.actual_form=2
		b.form=0
		k.found()
		await render("field")
		tap("attributes")
		await render("stats")
		tap("attributes_back")
		await render()
		tap("bag")
		await render("box")
		var before=k.reserve.duplicate()
		tap("reroll")
		await render("rolled")
		assert(k.dust==5 and k.reserve!=before)
		tap("forge")
		await render("forge")
		assert(g.forging and g.selected==0)
		tap("refine")
		assert(k.level[0]==5 and k.boxes==0 and k.dust==3)
		await render()
		send(KEY_I)
		await render("book")
		tap("close")
		await render()
		tap("map")
		await render("map")
		tap("sand",1)
		await render("outpost")
		assert(h.focus==4)
		tap("hunt",0)
		assert(h.focus==0)
		await render("hunt")
		tap("mapback")
		await render("route")
		b.p=land.RINGS[0]+Vector2(-4.,-1.)
		await render("sand")
		b.p=land.RINGS[0]
		h.tick(b,.016)
		assert(k.dust==5)
		for i in 3:
			b.transition()
			b.chapter=[0,1,4][i]
			b.p=land.SHRINES[i]+Vector2(-3.2,-1.57)
			b.facing=.49
			b.time=53.8
			k.boss_at=200.
			await render("invite%d"%i if detailed or i==0 else "")
			if i==0:
				send(KEY_M)
				await render("here")
				tap("mapback")
				await render()
			if g.touch:tap("challenge")
			else:send(KEY_F)
			assert(h.choice==i)
			var v=h.champion
			h.begin_move(b)
			b.events.clear()
			b.message_left=.0
			b.time+=1.5
			h.move(b,v,[1.814,1.329,1.236][i])
			await render("fight%d"%i,detailed)
			if detailed:
				b.events.clear()
				h.move(b,v,[.981,.987,.817][i])
				await render("return%d"%i)
			v.ward=.0
			b.strike(v,9999999.,.5)
			assert(h.won(i) and not h.owns(i))
			b.mobs.clear()
			b.events.clear()
			b.texts.clear()
			b.time+=.56
			b.message_left=.0
			await render("loot%d"%i if detailed or i==1 else "")
			b.p=h.destination(i)
			h.tick(b,.016)
			assert(h.owns(i))
		g.library={34:1,35:1,36:1}
		b.first_seen=[34,35,36]
		g.action("bestiary")
		await render("bestiary")
		send(KEY_RIGHT)
		await render("six")
		send(KEY_ESCAPE)
		await render()
		send(KEY_C)
		await render("owned")
		send(KEY_C)
		print("RIDGE ",s," combat, chart, 3 challenges, pickups, attributes and refine. Rotated ",g.rotated)
		g.home()
	g.sounds.retire()
	for i in 8:await process_frame
	g.queue_free()
	await process_frame
	print("PASS ridge displays ",captures)
	quit()
