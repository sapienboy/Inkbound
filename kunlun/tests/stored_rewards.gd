extends SceneTree
## Uses the real keyboard dispatcher without reading or writing any player
## progress. Pressing the last confirmation should actually close this test.
const Game=preload("res://scripts/game.gd")
const DT=1./60.
var g
var closing_at=0

func _initialize():call_deferred("test")

func key(code:int,echo:bool=false):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	e.physical_keycode=code
	e.echo=echo
	g._input(e)
	e.pressed=false
	g._input(e)

func pause_exit():
	var b=g.battle
	var k=b.kit
	var checkpoint=g.milestone.duplicate(true)
	key(KEY_ESCAPE)
	assert(g.page=="pause")
	key(KEY_Q)
	assert(g.page=="exit_game" and not g.exit_requested)
	key(KEY_ENTER)
	key(KEY_ENTER,true)
	assert(not g.exit_requested and g.page=="exit_game")
	key(KEY_ESCAPE)
	assert(g.page=="pause" and g.milestone==checkpoint)
	key(KEY_ESCAPE)
	assert(g.page=="" and g.battle==b and k==b.kit)

func test():
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.quiet=true
	g.no_music=true
	g.easy=true
	assert(g.native_exit)
	g.action("settings")
	var modes=[]
	for i in 3:
		g.action("effects")
		g.refresh()
		assert(g.display.fx.effect_mode==g.effect_mode and g.display.alerts.effect_mode==0)
		modes.append(g.effect_mode)
	assert(modes==[1,2,0])
	g.action("close")
	for id in g.Gear.BARE:
		for label in [g.Gear.USE[id],g.Gear.SECOND[id],g.Gear.LAST[id],g.Gear.LATE[0],g.Gear.LATE[1]]:
			assert(g.panel.lines_for(label,11,25).size()<=2,"chest description overlaps "+label)
	key(KEY_ESCAPE)
	assert(g.page=="exit_game")
	key(KEY_ESCAPE)
	assert(g.page=="" and not g.battle)
	g.begin(4)
	var b=g.battle
	var k=b.kit
	var prior=k.grade
	var first=-1.
	var closest=INF
	var last=.0
	# This fixture provides immunity solely to isolate timing, UI and
	# keyboard state while deliberately ignoring all rewards for 120s.
	b.shield=123.
	for j in 7200:
		g.advance(DT,Vector2.from_angle(.009*j))
		assert(g.page=="" and not b.ended)
		if k.grade!=prior:
			if first<0.:first=b.time
			closest=minf(closest,b.time-last)
			last=b.time
			prior=k.grade
	assert(b.time>119.99 and k.pending>0 and k.boxes>0)
	assert(k.insight.is_empty() and k.reserve.is_empty())
	assert(first>3. and k.grade<16 and closest>2.)
	print("Uninterrupted 120s, level ",k.grade," first ",snappedf(first,.01)," smallest interval ",snappedf(closest,.01)," boxes ",k.boxes," insights ",k.pending)
	var count=k.boxes
	key(KEY_ESCAPE)
	key(KEY_B)
	assert(g.page=="treasure")
	key(KEY_H)
	key(KEY_ESCAPE)
	assert(g.page=="pause")
	key(KEY_ESCAPE)
	key(KEY_B)
	assert(g.page=="treasure")
	var first_offer=k.reserve.duplicate()
	key(KEY_ESCAPE)
	assert(g.page=="")
	key(KEY_H)
	assert(g.page=="upgrade")
	var initial=k.insight.duplicate()
	key(KEY_B)
	assert(g.page=="treasure" and k.reserve==first_offer)
	key(KEY_H)
	assert(g.page=="upgrade" and k.insight==initial)
	g.action("later")
	assert(g.page=="")
	var t=b.time
	for j in 61:g.advance(DT,Vector2.UP)
	assert(g.page=="" and b.time>t+.99 and k.boxes==count)
	b.dash_cd=.0
	key(KEY_SPACE)
	assert(b.dash>0.)
	b.ultimate=.0
	b.in_volley=false
	b.energy=100.
	assert(b.burst())
	key(KEY_B)
	assert(g.page=="treasure" and k.reserve==first_offer)
	g.delay=.0
	key(KEY_2)
	assert(g.page=="" and k.boxes==count-1)
	key(KEY_H)
	assert(g.page=="upgrade" and k.insight==initial)
	g.delay=.0
	var pending=k.pending
	key(KEY_1)
	assert(g.page=="" and k.learned==[initial[0]] and k.pending==pending-1)
	key(KEY_C)
	assert(g.page=="attributes")
	g.action("realms")
	assert(g.page=="realms")
	key(KEY_ESCAPE)
	assert(g.page=="attributes")
	key(KEY_ESCAPE)
	assert(g.page=="")
	# Empty both queues in a single pause. The inventory stays accessible
	# when only insights are left. No attack, movement or clock advance.
	var paused_time=b.time
	key(KEY_ESCAPE)
	while k.boxes>0:
		var before=k.boxes
		g.action("box")
		assert(g.page=="treasure")
		g.delay=.0
		key(KEY_1)
		assert(g.page=="pause" and k.boxes==before-1 and b.time==paused_time)
	assert(k.pending>0)
	g.action("bag")
	assert(g.page=="inventory")
	key(KEY_ESCAPE)
	assert(g.page=="pause")
	while k.pending>0:
		var before=k.pending
		g.action("insight")
		assert(g.page=="upgrade")
		g.delay=.0
		key(KEY_1)
		assert(g.page=="pause" and k.pending==before-1 and b.time==paused_time)
	key(KEY_ESCAPE)
	assert(g.page=="" and b.time==paused_time)
	pause_exit()
	b.fastest=15.
	b.victories=1
	k.gate=0
	g.inspect()
	assert(g.page=="crossroad")
	g.delay=.0
	key(KEY_1)
	assert(g.page=="" and not g.milestone.is_empty())
	var saved=g.milestone.duplicate(true)
	pause_exit()
	b.won=true
	g.modal("ending")
	g.action("exit")
	assert(g.page=="exit_game")
	g.action("cancel_exit")
	assert(g.page=="ending" and g.milestone==saved)
	g.home()
	g.action("exit")
	g.delay=.0
	# Flush the long simulated frame before measuring real shutdown latency.
	await process_frame
	await process_frame
	Engine.max_fps=120 # Bound the headless shutdown probe, after the run.
	closing_at=Time.get_ticks_usec()
	key(KEY_ENTER)
	assert(g.exit_requested and not g.ready_for_play and not g.is_physics_processing())
	print("PASS stored rewards, pause, cancellation, gate retention and desktop quit")

func _process(_dt:float)->bool:
	if closing_at>0 and Time.get_ticks_usec()-closing_at>1200000:
		push_error("desktop quit timeout")
		quit(1)
	return false

func _finalize():
	if closing_at>0:
		var elapsed=(Time.get_ticks_usec()-closing_at)/1000.
		print("Confirmed desktop shutdown in ",elapsed," ms")
		if elapsed<148.:push_error("Quit signaled before audio was released")
