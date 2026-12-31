extends SceneTree
## Deliberate high-density fixture. Start with all 54 fully refined so graphics
## regressions can be compared at the same frame, without claiming a human run.
const Game=preload("res://scripts/game.gd")
const DT=1./60.
var g
var export_dir=ProjectSettings.globalize_path("res://../review/")
var short_probe=false
func _initialize():call_deferred("play")

func reset(zone:int):
	g.begin(247)
	var b=g.battle
	var k=b.kit
	b.chapter=zone
	b.time=zone*258.+112.
	b.begin_section()
	b.trial_slot=3
	b.origin_time-=126.
	b.kit.boss_at-=126.
	b.clearing=.0
	b.next_elite=b.time+.29
	b.next_wave=b.time+.21
	b.shield=21.
	b.chain=79
	b.chain_duration=2.28
	b.kills=37004
	b.max_chain=604
	k.grade=82
	k.rank=6
	k.need=1892
	var order=[3,5,16,6,28,7,18,0,9,10,4,1,21,2,23,30,41]
	for id in k.BARE:
		if id not in order:order.append(id)
	for id in order:
		for tier in k.MAX_TIER:k.learn_item(id)
	for i in [0,1,2,3,4,6,8,11,12,15,16,17,23]:
		k.stat[k.INSIGHTS[i][2]]+=k.INSIGHTS[i][3]
	k.stat.power+=1.458
	k.boons=[1,6,4,11,13]
	k.visits=[1,2,3,4,5,6,7]
	for i in 102:
		var a=i*2.398266
		var p=Vector2.from_angle(a)*(5.9+fmod(4.371*i,7.5))
		if i%5==0:b.create_species(b.Road.GROUPS[zone][i%b.Road.GROUPS[zone].size()],p)
		else:b.create(b.FANG if i%8 else b.CROW,p)
	b.energy=100.
	b.burst()
	return b

func stats(series):
	series.sort()
	var n=series.size()
	return "%.2f/%.2f/%.2f/%.2f"%[series.reduce(func(a,x):return a+x,0.)/n,series[floori(.5*n)],series[floori(.95*n)],series[-1]]

func play():
	var args=OS.get_cmdline_user_args()
	g=Game.new()
	g.automated=true
	root.add_child(g)
	short_probe="short" in args
	var cap=251 if short_probe else 718
	var shots=[20,49,84,123,181,247,327,461,539,624,699] if not "nosave" in args else []
	var widths=[1920,2560]
	if args and args[0].is_valid_int():widths=[int(args[0])]
	for width in widths:
		root.size=Vector2i(width,roundi(width*.5625))
		g.resize()
		g.low="low" in args
		g.quiet="mute" in args
		var zone=5 if not "lotus" in args else 3
		var b=reset(zone)
		var cpu=[]
		var logic=[]
		var periods=[]
		var sim=[]
		var post=[]
		var last=Time.get_ticks_usec()
		var high=0
		var most=0
		var main=0
		var count=0
		var previous_shot=false
		var slow="none"
		var slowest=0
		for n in cap:
			var t=Time.get_ticks_usec()
			var before=Vector2.from_angle(n*.019)
			if b.freeze>0.:
				b.freeze=maxf(.0,b.freeze-DT)
				b.shake*=.896
			else:
				if n%187==36:b.step(before)
				if b.kit.pending and b.ultimate<=.0:b.kit.draw_insight();b.study(0)
				if b.ultimate<=.0 and b.energy>=100.:b.burst()
				b.tick(DT,before)
				if not g.quiet:g.sounds.events(b)
			var now=Time.get_ticks_usec()
			if "world" in args:
				g.display.stage.fight(b,g.low)
				g.display.landscape.render_target_update_mode=SubViewport.UPDATE_ONCE
			else:g.refresh()
			var submit=Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			var end=Time.get_ticks_usec()
			var len_=(end-last)*.001
			var take=n in shots
			if n>12 and not take and not previous_shot:
				periods.append(len_)
				cpu.append((submit-t)*.001)
				logic.append((now-t)*.001)
				sim.append((end-t)*.001)
				post.append((end-submit)*.001)
				if len_>slowest:
					slowest=len_
					slow="%d relic %d mobs %d fx %d paths %d circles %d fire %d runes %d marks %d vault %d"%[n,b.ultimate_id,b.mobs.size(),b.events.size(),b.paths.size(),b.circles.size(),b.fire.size(),b.runes.size(),b.marks.size(),b.vault.casts.size()]
			if take:
				var png=root.get_texture().get_image()
				png.save_png(export_dir+"barrage-"+str(width)+"-"+str(n)+("-low" if g.low else "")+".png")
			previous_shot=take
			high=maxi(high,b.mobs.size())
			most=maxi(most,b.events.size())
			main=maxi(main,b.marks.size())
			last=Time.get_ticks_usec()
		print("BARRAGE ",width,"px ",cap," frames ",periods.size()," normal intervals mean/p50/p95/max ms ",stats(periods)," >33.4 ",periods.filter(func(z):return z>33.4).size()," real ",stats(sim)," tick ",stats(logic)," tick+setup ",stats(cpu)," render ",stats(post)," mobs ",high," marks ",main," fx ",most," slow ",slow)
		print("Total ",b.kills," casts ",b.bursts.slice(0,b.BARE).reduce(func(x,z):return x+z,0)," sound ",g.sounds.rendered)
	g.sounds.retire()
	var until=Time.get_ticks_msec()+241
	while Time.get_ticks_msec()<until:await process_frame
	g.queue_free()
	await process_frame
	quit()
