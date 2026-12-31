extends SceneTree
## Cut together actual play on seed 4. Generate five starting saves first with
## tests/press_route.gd. No item grants, health overrides or scripted hits.
const Game=preload("res://scripts/game.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const Gate=preload("res://scripts/waystone.gd")
const DT=1./60.
const OUT="res://../review/film/"
var preview=false
var g
var pilot
var frame=0
var notes=[]
var section=""
var at_start=0
var music
var fade=1.

func _initialize():call_deferred("film")

func note(name_:String):
	section=name_
	at_start=frame
	var b=g.battle
	var data=[frame,section]
	if b:data.append_array([b.chapter,snappedf(b.time,.01),b.kills,b.chain,b.kit.picked.size(),b.energy,b.hp,b.pursuits])
	notes.append(data)
	print("CUT ",data)

func record():
	var f=frame-at_start
	# One uninterrupted cue from the game's score keeps the music in time
	# across edits. The dialogue-free action and warnings are live.
	g.sounds.track_time=frame*DT
	music.volume_db=linear_to_db(maxf(.0001,fade*minf(1.,(frame+1)/15.)*(.22 if g.page!="" else .213 if g.battle else .29)))
	var snapshot=f%39==11 or section in ["title","end"] and f==64 or section=="streak" and f in [245,250] or section=="shatter" and f in [25,30,68,81]
	if not preview or snapshot:
		g.refresh()
		await RenderingServer.frame_post_draw
		if snapshot:
			var target=ProjectSettings.globalize_path(OUT+section+"-%03d.png"%f)
			root.get_texture().get_image().save_png(target)
	frame+=1

func gate(n:int):
	g.sounds.hush()
	if n==0:g.begin(4)
	else:
		var file=ProjectSettings.globalize_path(OUT+"cut%d.sav"%n)
		g.milestone=Gate.read_file(file)
		if not g.resume():
			push_error("Run press_route before the capture")
			quit(1)
			return
	assert(g.battle.chapter==n)
	pilot=Pilot.new(g.world,"trials")

func skip_to(moment:float,ready:bool=false):
	var b=g.battle
	for j in 18000:
		if b.ended or b.kit.gate>=0:break
		if b.chap_time>=moment:
			if not ready:break
			pilot.choose(b)
			if b.energy>=99.999 and b.ultimate<=.0:break
			b.tick(DT,pilot.roam(b))
		else:pilot.move(b,DT)
		b.freeze=.0
	if ready:assert(b.ultimate<=0. and b.energy>=99.999 and not b.ended)

func live(movement:Vector2,manage=true):
	var b=g.battle
	if b.freeze>0.:
		b.freeze=maxf(.0,b.freeze-DT)
		b.shake*=.857
		return
	if manage:pilot.choose(b)
	b.tick(DT,movement)
	g.sounds.events(b)

func step_move(v:Vector2):
	if g.battle.step(v):g.sounds.play("dash")

func montage(n:int,moment:float,frames:int,name_:String,form:int,lead:int):
	gate(n)
	skip_to(moment,true)
	var b=g.battle
	b.set_form(form)
	b.kit.lead(lead)
	note(name_)
	for i in frames:
		var movement=pilot.roam(b)
		if i==16:g.action("single" if n!=3 else "burst")
		if i in [69,173] and b.dash_cd<=0.:step_move(movement)
		if i==96 and b.terrain_cut.ready:g.action("single")
		live(movement)
		await record()

func film():
	preview="proof" in OS.get_cmdline_user_args()
	root.size=Vector2i(1280,720)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.easy=true
	g.touch=false
	g.low=false
	g.no_music=false
	g.quiet=false
	g.resize()
	g.sounds.track_time=.0
	music=g.sounds.score.songs[1]
	music.volume_db= -48.
	music.play()
	note("title")
	for j in 105:
		g.menu_time=.091+j*DT
		if j==88:g.panel.hot=Vector2(311,525)
		await record()
	g.panel.hot=Vector2(-100,-100)
	gate(0)
	g.sounds.play("stamp")
	var b=g.battle
	note("bridge")
	# The opening demonstrates the shipping defaults. A movement vector,
	# one dodge and the ordinary choice controls are the only inputs.
	for j in 1100:
		if g.page!="":break
		if b.freeze>0.:
			b.freeze=maxf(.0,b.freeze-DT)
			b.shake*=.857
		else:
			if j==67:step_move(Vector2.DOWN)
			var direction=Vector2.DOWN if b.p.y<19.51 else Vector2.RIGHT*.09
			g.advance(DT,direction if j<270 else pilot.roam(b))
		if j<363 and g.page=="":await record()
	assert(g.page in g.CHOICES)
	print("FIRST CHOICE ",g.page)
	note("chest")
	for j in 121:
		g.delay=maxf(.0,g.delay-DT)
		if j==42:g.choose_key(KEY_RIGHT)
		await record()
	g.choose_key(KEY_SPACE)
	assert(g.page=="")
	g.action("pause")
	note("controls")
	for j in 117:
		if j==27:g.panel.hot=Vector2(536,653)
		if j==65:g.action("controls")
		await record()
	assert(not g.easy)
	g.panel.hot=Vector2(-100,-100)
	g.action("close")
	gate(0)
	b=g.battle
	for i in 2800:
		if b.chain>=66:break
		pilot.move(b,DT)
		b.freeze=.0
	note("streak")
	var initiated=false
	for j in 333:
		pilot.choose(b)
		if b.freeze<=.0:
			if j in [12,162]:g.action("dash")
			if not initiated and j>=37 and b.energy>=b.kit.cost and b.ultimate<=0.:
				g.action("single")
				initiated=true
			elif j>195 and b.energy>=100. and b.ultimate<=.0:g.action("burst")
		live(pilot.roam(b),false)
		await record()
	print("HUNDRED ",b.chain)
	await montage(1,25.,203,"bamboo",4,1)
	await montage(2,46.,192,"maples",3,15)
	await montage(3,17.,215,"lotus",1,12)
	if "early" in OS.get_cmdline_user_args():
		await finish()
		return
	# An earned opening, followed by an E interrupt and the free pursuit.
	gate(4)
	b=g.battle
	for j in 19800:
		if b.boss:break
		if b.remaining<=12.:
			pilot.choose(b)
			b.tick(DT,pilot.roam(b))
		else:pilot.move(b,DT)
		b.freeze=.0
	assert(b.boss!=null and b.boss.alive)
	g.sounds.play("lord"+str(b.act_index))
	note("dragon")
	var began= -100
	var answered= -99
	for j in 365:
		if b.breach_live and j-began>97:
			began=j
			note("shatter" if j<95 else "counter"+str(j))
		if j==began+15 and b.breach_live:g.action("single")
		if b.pursuit_ready and j-began>=37 and j-answered>101:
			answered=j
			g.action("burst")
		live(pilot.roam(b))
		await record()
	print("PURSUIT ",b.pursuits," ",b.break_by)
	gate(5)
	skip_to(87.,true)
	b=g.battle
	assert(b.kit.level[15]>0)
	b.kit.lead(15)
	g.action("see")
	note("arsenal")
	for j in 134:
		if j==69:g.action("turn",1)
		await record()
	g.action("close")
	note("chorus")
	var seen={}
	var earned=[]
	for j in 1000:
		if j==13:
			earned=b.kit.picked.duplicate()
			g.action("burst")
		var way=pilot.roam(b)
		if j in [98,311,549]:step_move(way)
		live(way)
		if b.ultimate>0.:seen[b.ultimate_id]=true
		await record()
		if j>=735 and b.ultimate<=.0:break
	print("CHORUS ",seen.size()," of ",earned.size()," HP ",b.hp)
	assert(not earned.is_empty() and seen.size()==earned.size() and earned.all(func(id):return seen.has(id)))
	g.home()
	g.easy=true
	note("end")
	for j in 117:
		fade=minf(1.,(117.-j)/54.)
		g.menu_time=3.04+j*DT
		await record()
	await finish()

func finish():
	var log=FileAccess.open(ProjectSettings.globalize_path(OUT+("early.json" if "early" in OS.get_cmdline_user_args() else "cues.json")),FileAccess.WRITE)
	log.store_string(JSON.stringify(notes))
	log.close()
	print("PASS sequence ",frame," frames ",frame*DT," seconds")
	g.sounds.retire()
	if preview:
		var until=Time.get_ticks_msec()+226
		while Time.get_ticks_msec()<until:await process_frame
	else:
		for j in 12:await process_frame
	g.queue_free()
	await process_frame
	quit()
