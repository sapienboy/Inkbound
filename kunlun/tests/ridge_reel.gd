extends "res://tests/hd_reel.gd"
## Seed 4. Travel and every encounter run continuously at 60 simulation Hz.
## Omitted travel is still played. This script never changes character
## stats, inventory, RNG state, enemy HP or position, or the campaign timer.
const Walk=preload("res://tests/ridge_walk.gd")
const CLIPS=[[780,863],[2019,2326],[3020,3200],[5982,6255],[6796,6949],[7652,7839],[9150,9470],[10174,10666]]
const STILLS=[797,810,2029,2119,2149,2171,2224,2269,3089,3164,6058,6088,6154,6188,6213,6838,6915,7680,7766,9217,9252,9381,9398,10260,10335,10403,10542]
func film():
	folder=ProjectSettings.globalize_path("res://../review/hd/ridge-scenes/")
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(2560,1440)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	# The route supplies all commands. Ignore any live keyboard activity
	# while the offline renderer is writing its frames.
	g.set_process_input(false)
	g.video.light=false
	g.touch=false
	g.low=false
	g.easy=false
	g.quiet=true
	g.resize()
	g.begin(4)
	var b=g.battle
	var walker=Walk.new(b)
	var rough="rough" in OS.get_cmdline_user_args()
	g.sounds.track_time=.0
	music=g.sounds.score.songs[1]
	music.volume_db= -48.
	music.play()
	assert(g.display.landscape.size==root.size and g.display.art.size==root.size)
	var part_id=0
	var written=0
	while part_id<CLIPS.size() and walker.tick<11000 and walker.phase!="fail":
		var cut=CLIPS[part_id]
		var next=walker.tick+1
		var show=next>=cut[0] and next<cut[1]
		var motion=g.display.stage.motion
		if show and b.freeze<=.0:motion.capture(b)
		elif show:motion.invalidate()
		var live_tick=walker.progress()
		assert(g.page=="")
		if not show:
			if next>=cut[1]:part_id+=1
			continue
		if next==cut[0]:
			print("CUT ",part_id," at ",written," tick ",next," gear ",b.kit.picked.size()," t ",snappedf(b.time,.01)," health ",b.hp)
		fade=clampf((float(CLIPS.back()[1])-next)/23.,.0001,1.)
		if next in STILLS:proof="play%d"%next
		if not rough or proof:
			if not rough:
				g.sounds.track_time=written/RATE
				if live_tick:g.sounds.events(b)
				if walker.asked:g.sounds.play("summon")
				if walker.fired:g.sounds.play("ult"+str(b.ultimate_id))
			await expose(.5)
			await expose(1.)
		written+=2
	print("RIDGE reel ",written," frames ",written/RATE,"s ",poses," torso positions, spells ",g.display.art.size," picked ",b.kit.picked," procs ",b.ridge.triggered)
	var ok=b.ridge.relics==7 and b.ridge.triggered==[3,29,1] and b.patrol.expired==1 and walker.forge_count>0 and walker.roll_count>0 and part_id==CLIPS.size()
	if ok:print("PASS uninterrupted route capture")
	g.sounds.retire()
	music=null
	walker=null
	b=null
	for j in 30:await process_frame
	g.queue_free()
	g=null
	for j in 3:await process_frame
	quit(0 if ok else 1)
