extends SceneTree
const Menu=preload("res://scripts/game.gd")
var g
func _initialize():call_deferred("main")
func key(k):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._input(event)
	event.pressed=false
	g._input(event)
func tap(id:String,value:int=-1):
	for btn in g.panel.actions:
		if btn[1]!=id or btn[2]!=value:continue
		var point=g.frame.get_global_transform_with_canvas()*btn[0].get_center()
		g.press(-2,point,false)
		g.release(-2,point,false)
		return true
	push_error("No such button "+id+" "+str(value)+" on "+g.page)
	return false
func shot(name:String):
	for i in 3:
		g.refresh()
		await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	im.save_png(ProjectSettings.globalize_path("res://../review/gui-"+name+".png"))
	print("PAGE ",name," ",g.page," ",im.get_size()," ",g.panel.actions.size())
func main():
	root.size=Vector2i(1280,720)
	g=Menu.new()
	g.automated=true
	g.force_seed=4
	root.add_child(g)
	g.resize()
	await shot("title")
	tap("guide")
	await shot("guide")
	tap("close")
	await shot("title")
	tap("enter")
	var b=g.battle
	assert(b and b.kit.picked.is_empty())
	for j in range(264):
		b.tick(1./60.)
		if b.kit.pending:break
	await shot("start")
	key(KEY_M)
	await shot("map")
	tap("track",3)
	assert(b.site==3)
	key(KEY_ESCAPE)
	if b.energy>=100.:b.burst()
	for j in range(29):b.tick(1./60.)
	await shot("fire")
	for i in range(1090):
		if b.kit.pending:
			g.inspect()
			await shot("upgrade")
			g.delay=.0
			tap("study",0)
		if b.kit.boxes:
			g.open_box()
			break
		b.tick(1./60.)
	await shot("chest")
	g.delay=0.
	tap("take",0)
	assert(b.kit.picked.size()>=2)
	key(KEY_B)
	await shot("bag")
	var old=b.kit.highlighted
	tap("select",b.kit.picked[1])
	await shot("chosen")
	tap("lead")
	assert(b.kit.highlighted==g.selected)
	key(KEY_ESCAPE)
	await shot("pause")
	tap("close")
	for id in 18:
		if not b.kit.level[id]:b.kit.learn_item(id)
	g.bag()
	await shot("eighteen")
	key(KEY_ESCAPE)
	key(KEY_Q)
	assert(b.form==1)
	key(KEY_3)
	assert(b.form==3)
	key(KEY_0)
	assert(b.form==0)
	key(KEY_TAB)
	assert(b.kit.highlighted!=g.selected)
	b.ultimate=.0
	b.energy=100.
	var focused=b.kit.highlighted
	key(KEY_E)
	assert(b.ultimate_id==focused and b.energy==60.)
	for j in 115:
		b.tick(1./60.)
		if b.kit.pending and b.ultimate<=0.:
			b.kit.draw_insight()
			b.study(0)
	g.action("dash")
	b.tick(1./60.,Vector2.UP)
	assert(b.dash_cd>0.)
	b.energy=100.
	key(KEY_SPACE)
	assert(b.volley.size()==18)
	for j in 520:
		b.tick(1./60.,Vector2.from_angle(j*.018))
		if j in [33,82,155,239,337,455]:
			await shot("chorus"+str(j))
	assert(b.ultimate<=0.)
	for i in 18:assert(b.bursts[i]>0)
	if b.kit.pending:
		g.inspect()
		await shot("upgrade")
		g.delay=0.
		tap("study",0)
	b.kit.pending=0
	for i in 3:
		b.kit.pending=0
		b.kit.boss_at=b.time
		b.clearing=.0
		b.tick(1./60.)
		await shot("boss"+str(i))
		assert(b.boss)
		for l in 2:
			b.boss.ward=.0
			b.strike(b.boss,100000.,.0)
		if i<2:
			g.inspect()
			await shot("boon"+str(i))
			assert(g.page=="crossroad")
			key(KEY_ESCAPE)
			assert(g.page=="crossroad")
			g.delay=.0
			tap("boon",i)
			assert(b.chapter==i+1)
	assert(b.won)
	g.modal("ending")
	await shot("victory")
	tap("endless")
	assert(b.endless and not b.ended)
	await shot("endless")
	g.touch=true
	root.size=Vector2i(844,390)
	g.resize()
	g.bag()
	await shot("mobile")
	tap("form",2)
	assert(b.form==2)
	tap("close")
	root.size=Vector2i(390,844)
	g.resize()
	await shot("rotate")
	var q=g.frame.get_global_transform_with_canvas()*Vector2(66.,69.)
	g.press(0,q,true)
	g.release(0,q,false)
	assert(b.form==3)
	g.sounds.hush()
	for voice in g.sounds.voices:voice.stream=null
	for j in 12:await process_frame
	g.queue_free()
	for i in 5:await process_frame
	print("PASS menus")
	quit()
