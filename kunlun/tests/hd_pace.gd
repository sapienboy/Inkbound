extends "res://tests/barrage.gd"
## Actual wall clock. The fixture drives keys and the three-way choices.
## Game._physics_process and Game._process run at their own engine rates.
## It never reads or writes a checkpoint. "crowd" is the full 54-item stress set.
class Run extends Game:
	var rolling=false
	var stress=false
	var ticks=0
	var views=0
	var hits=0
	var fx_peak=0
	var changed=0
	var double_pose=0
	var last_physics=0
	var prev_t=-1.
	var prev=Vector2.ZERO
	var start=0.
	var worst_turn=.0
	var direction=.0
	var bad_steps=0
	func save():pass
	func keep():pass
	func dir()->Vector2:
		return Vector2.from_angle((battle.time-start)*1.14) if stress else Vector2(-.491,.827)
	func _physics_process(dt:float):
		if not rolling:return
		if page in CHOICES:
			delay=.0
			choose_key(KEY_1)
		if page!="":
			push_error("Unexpected interruption "+page)
			return
		if stress and ticks%187==36:action("dash")
		if not stress and ticks in [59,209,358]:action("dash")
		if stress and battle.ultimate<=.0 and battle.energy>=100.:action("burst")
		automated=false
		super(dt)
		automated=true
		ticks+=1
		hits=maxi(hits,battle.mobs.size())
		fx_peak=maxi(fx_peak,battle.events.size())
	func _process(dt:float):
		if not rolling:return
		automated=false
		super(dt)
		automated=true
		var stage=display.stage
		var pos=stage.motion.hero
		var t=stage.now
		if views>3 and t>prev_t:
			if ticks==last_physics:
				double_pose+=1
				if pos.distance_squared_to(prev)>.000001:changed+=1
			worst_turn=maxf(worst_turn,absf(angle_difference(direction,stage.artist.face)))
		if views>3 and t<prev_t-.00001:bad_steps+=1
		prev=pos
		prev_t=t
		direction=stage.artist.face
		last_physics=ticks
		views+=1
	func reset_measures():
		hits=0
		fx_peak=0
		changed=0
		double_pose=0
		ticks=0
		views=0
		bad_steps=0
		worst_turn=.0

func play():
	var args=OS.get_cmdline_user_args()
	g=Run.new()
	g.automated=true
	root.add_child(g)
	g.set_process_input(false)
	g.low=false
	g.easy=true
	g.quiet="mute" in args
	g.no_music=g.quiet
	g.video.light="lighter" in args
	print("DISPLAY ",DisplayServer.screen_get_size()," @",DisplayServer.screen_get_refresh_rate()," Hz | FPS cap ",Engine.max_fps," sync ",DisplayServer.window_get_vsync_mode()," sim ",Engine.physics_ticks_per_second)
	for width in ([int(args[0])] if args and args[0].is_valid_int() else [1920,2560]):
		root.size=Vector2i(width,width*9/16)
		await process_frame
		g.resize()
		for test in ([true] if "crowd" in args else [false] if "field" in args else [false,true]):
			g.stress=test
			if test:reset(5)
			else:g.begin(4)
			var b=g.battle
			g.start=b.time
			g.reset_measures()
			g.rolling=true
			var periods=[]
			var last=Time.get_ticks_usec()
			var start=last
			var length=4. if "short" in args else 12.7 if test else 7.5
			var test_start=0
			while (last-start)*.000001<length:
				await RenderingServer.frame_post_draw
				var stamp=Time.get_ticks_usec()
				if last-start>=490000:
					if test_start==0:test_start=last
					periods.append((stamp-last)*.001)
				last=stamp
			g.rolling=false
			var fps=periods.size()*1e6/(last-test_start)
			var dt=(last-start)*.000001
			var rate=g.ticks/dt
			var r=stats(periods)
			var p99=periods[floori(periods.size()*.99)]
			var casts=b.bursts.slice(0,b.BARE).reduce(func(a,x):return a+int(x>0),0)
			print("PERF ",width," ","crowd" if test else "field"," ",snappedf(fps,.1),"fps intervals ",r," p99 ",snappedf(p99,.01)," >33ms ",periods.filter(func(x):return x>33.4).size(),"/",periods.size()," sim ",snappedf(rate,.1)," ticks/s field ",g.display.landscape.size," fx ",g.display.art.size," mobs ",g.hits," events ",g.fx_peak," casts ",casts," turn ",snappedf(rad_to_deg(g.worst_turn),.1)," smooth frames ",g.changed,"/",g.double_pose," clock reversals ",g.bad_steps)
			assert(Engine.max_fps==0 and Engine.physics_ticks_per_second==60)
			assert(g.display.art.size==Vector2i(2560,1440))
			assert(g.bad_steps==0)
			g.sounds.hush()
	g.sounds.retire()
	var retire_at=Time.get_ticks_msec()+243
	while Time.get_ticks_msec()<retire_at:await process_frame
	g.queue_free()
	await process_frame
	print("PASS HD pacing")
	quit()
