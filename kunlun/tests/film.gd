extends SceneTree
## Optional internal capture tool. Time cuts across seeded runs, no items or levels granted.
const Game=preload("res://scripts/game.gd")
const Route=preload("res://tests/route.gd")
const DT=1./60.
var g
var nav
var frame=0
var loglines=[]
var proof=false
var next_image=""

func _initialize():call_deferred("film")
func note(subject:String):
	var b=g.battle
	var data=[frame,subject]
	if b:data.append_array([snapped(b.time,.01),roundi(b.hp),b.kit.picked.duplicate(),b.kills,roundi(b.energy),b.chapter,b.ripostes])
	print(data)
	loglines.append(data)
func record():
	g.refresh()
	await RenderingServer.frame_post_draw
	if next_image:
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review/show-"+next_image+".png"))
		next_image=""
	frame+=1
	g.sounds.track_time=frame*DT
func silent_cut(seed_id:int):
	g.sounds.hush()
	g.begin(seed_id)
	nav.start()
func decide(b,accept:bool=true):
	var k=b.kit
	if k.gate>=0:b.boon(0)
	if k.pending and b.ultimate<=0.:
		k.draw_insight()
		b.study(0)
	if k.boxes and accept:
		k.draw_items()
		b.claim(0)
func play(at:Vector2,heard:bool=true,boxes:bool=true):
	var b=g.battle
	if b.ended:return
	decide(b,boxes)
	if b.freeze>0.:
		b.freeze-=DT
		b.shake*=.85
	else:
		b.tick(DT,at)
		if heard:
			for s in b.sounds:g.sounds.play(s)
func vignette(seed_id:int,style:int,clip:String):
	silent_cut(seed_id)
	var b=g.battle
	b.set_form(style)
	for i in 700:
		if b.time>=2.86 and b.kit.picked and b.energy>=40.:break
		play(Vector2.ZERO,false)
	note(clip)
	for j in 135:
		if j==13:g.action("single")
		if j==118:g.action("dash")
		var move=Vector2.ZERO if j<50 else Vector2.from_angle(j*.011+seed_id)
		play(move)
		if j in [35,48,72]:next_image=clip+str(j)
		await record()
func film():
	root.size=Vector2i(1280,720)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.resize()
	g.low=false
	g.quiet=false
	nav=Route.new(g.world)
	note("title")
	for j in 79:
		g.menu_time=j*DT
		if j==68:next_image="title"
		await record()
	silent_cut(25)
	var b=g.battle
	note("bridge")
	for j in 273:
		if j==64:g.action("dash")
		if j==104:g.action("form",2)
		if j==172:g.action("single")
		if j==237:g.action("form",0)
		play(Vector2.DOWN if b.p.y<19.78 else Vector2.RIGHT*.06,true,false)
		if j in [59,158,204,242]:next_image="bridge"+str(j)
		await record()
	if b.kit.boxes:
		g.open_box()
		note("chest")
		for j in 67:
			g.delay=.0
			if j==22:g.panel.hot=Vector2(421,440)
			if j==38:next_image="chest"
			await record()
		g.action("take",0)
		g.panel.hot=Vector2(-200,-200)
	await vignette(4,1,"fire")
	await vignette(44,3,"thunder")
	await vignette(11,4,"dragon")
	if "test" in OS.get_cmdline_user_args():
		await finish()
		return
	silent_cut(4)
	b=g.battle
	for j in 1770:
		if b.time>=18.83 or b.ended:break
		nav.move(b,DT)
		b.freeze=.0
	note("trial")
	for j in 216:
		var motion=b.p.direction_to(b.objective())
		if b.p.distance_to(b.objective())<2.7:motion=motion.rotated(PI*.46)
		if b.imminent() and b.dash_cd<=0.:b.step(motion)
		if b.energy>=100. and b.ultimate<=0.:g.action("burst")
		play(motion)
		if j in [69,134,181]:next_image="trial"+str(j)
		await record()
	silent_cut(9)
	b=g.battle
	for j in 4000:
		if b.time>=49.84 or b.ended:break
		nav.move(b,DT)
		b.freeze=.0
	note("first guardian")
	for j in 244:
		if b.energy>=100. and b.ultimate<=0. and b.boss and j>89:g.action("burst")
		play(nav.steer(b))
		if j in [59,94,129,195]:next_image="falcon"+str(j)
		await record()
	# Carry the same simulation through to a break in the second wave.
	var reached=false
	for j in 8400:
		if b.ended:break
		if b.kit.picked.size()==18 and b.energy>=100. and b.ultimate<=0. and b.kit.pending==0:
			reached=true
			break
		if b.kit.picked.size()<18:nav.move(b,DT)
		else:play(nav.steer(b),false)
		b.freeze=.0
	if not reached:
		note("missing full set")
		await finish()
		return
	g.sounds.hush()
	g.action("see")
	note("all relics")
	for j in 101:
		if j==21:g.action("select",15)
		if j==59:g.action("select",0)
		if j==75:next_image="arsenal"
		await record()
	g.action("lead")
	g.action("burst")
	note("chorus")
	for j in 644:
		if b.ended:break
		if j==113:g.action("form",1)
		if j==224:g.action("form",2)
		if j==366:g.action("form",3)
		if j==480:g.action("form",0)
		if j in [94,274,453]:b.step(nav.steer(b))
		play(nav.steer(b))
		if j in [24,78,177,238,346,489,527]:next_image="chorus"+str(j)
		await record()
	note("second wave end")
	# Late combat, stop before the last guardian.
	for j in 6600:
		if b.time>=181.3 or b.ended:break
		nav.move(b,DT)
		b.freeze=.0
	g.sounds.hush()
	note("summit")
	for j in 248:
		if b.ended:break
		if b.energy>=100. and b.ultimate<=0.:g.action("burst")
		var move=nav.steer(b)
		if b.imminent() and b.dash_cd<=0.:b.step(move)
		play(move)
		if j in [33,57,106,143,209]:next_image="peak"+str(j)
		await record()
	note("end")
	await finish()

func finish():
	var out=FileAccess.open(ProjectSettings.globalize_path("res://../review/shots.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(loglines))
	out.close()
	g.sounds.hush()
	for voice in g.sounds.voices:voice.stream=null
	for j in 8:await process_frame
	g.queue_free()
	await process_frame
	quit()
