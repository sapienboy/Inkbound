extends SceneTree
## Input and rules checks for both layouts. No player's files are written.
const Game=preload("res://scripts/game.gd")
const DT=1./60.
var g
var b
func _initialize():call_deferred("run")

func key(code:int,repeat=false):
	var event=InputEventKey.new()
	event.physical_keycode=code
	event.keycode=code
	event.pressed=true
	event.echo=repeat
	g.keyboard(event)
	event.pressed=false
	g.keyboard(event)

func start():
	g.easy=true
	g.begin(4)
	b=g.battle
	b.mobs.clear()
	b.active.clear()
	b.arc_cd=10.
	b.next_wave=10.
	b.next_pack=10.
	b.next_fang=10.
	b.next_bird=10.
	b.clearing=.0

func run():
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.quiet=true
	g.no_music=true
	start()
	b.energy=100.
	for i in 19:g.advance(DT,Vector2.ZERO)
	assert(b.energy==100. and not b.ultimate)
	g.held=1
	g.cursor=Vector2(0,-77)
	key(KEY_SPACE)
	assert(b.dash>0. and b.energy==100. and absf(b.dash_angle-PI/2.)<.01)
	start()
	b.p=b.world.BRIDGE
	b.energy=79.
	g.held=1
	g.cursor=Vector2(0,77)
	key(KEY_SPACE)
	for i in 30:g.advance(DT,Vector2.ZERO)
	assert(b.terrain_hits==1 and b.terrain_cut.cool>0. and b.energy>=79. and not b.ultimate)
	start()
	for id in [0,1,8]:b.kit.learn_item(id)
	g.helper.align(b.kit)
	assert(b.kit.highlighted==1)
	b.energy=100.
	g.action("next",-1)
	assert(b.kit.highlighted==0)
	b.kit.learn_item(21)
	g.helper.align(b.kit)
	assert(b.kit.highlighted==0)
	var foe=b.create(b.FANG,b.p+Vector2(3.54,.0))
	foe.hp=50000
	foe.max_hp=50000
	foe.lock=10.
	for i in 10:
		g.advance(DT,Vector2.ZERO)
		if b.ultimate>0.:break
	assert(b.ultimate>0. and b.energy<1. and b.volley==[0,1,8,21])
	for i in 264:g.advance(DT,Vector2.ZERO)
	for id in [0,1,8,21]:assert(b.bursts[id]>=1)
	start()
	b.spawn_lord()
	b.boss.ward=.0
	b.boss.pos=b.p+Vector2(3.,.0)
	b.kit.learn_item(0)
	b.guardian_attack(b.boss,3.)
	assert(b.breach_live and g.helper.next_action(b)=="single")
	g.action("single")
	assert(b.energy==60. and b.ultimate_id==0 and b.break_invoked)
	b.turn_attack(1)
	for i in 20:g.advance(DT,Vector2.ZERO)
	assert(b.pursuits==1)
	start()
	b.kit.boxes=1
	g.inspect()
	assert(g.page=="" and b.kit.boxes==1)
	key(KEY_B)
	assert(g.page=="treasure")
	key(KEY_SPACE)
	assert(g.page=="treasure" and b.kit.boxes==1)
	g.delay=.0
	key(KEY_SPACE,true)
	assert(g.page=="treasure")
	key(KEY_D)
	var id=b.kit.reserve[1]
	key(KEY_SPACE)
	assert(g.page=="" and b.kit.picked==[id] and b.dash==.0)
	b.kit.boxes=1
	b.time+=3.
	g.inspect()
	assert(g.page=="" and b.kit.boxes==1)
	key(KEY_B)
	assert(g.page=="treasure")
	var kept=b.kit.reserve.duplicate()
	g.action("later")
	for i in 9:g.advance(DT,Vector2.ZERO)
	assert(g.page=="" and b.kit.reserve==kept and b.kit.boxes==1)
	key(KEY_B)
	g.delay=.0
	key(KEY_1)
	b.kit.pending=1
	g.inspect()
	assert(g.page=="" and b.kit.pending==1)
	key(KEY_H)
	assert(g.page=="upgrade")
	g.delay=.0
	key(KEY_LEFT)
	var skill=b.kit.insight[-1]
	key(KEY_ENTER)
	assert(g.page=="" and b.kit.learned.has(skill))
	b.kit.gate=0
	g.inspect()
	assert(g.page=="crossroad")
	g.delay=.0
	key(KEY_RIGHT)
	key(KEY_SPACE)
	assert(g.page=="" and b.kit.boons==[1] and b.chapter==1 and b.dash==.0)
	key(KEY_ESCAPE)
	assert(g.page=="pause")
	g.action("controls")
	assert(not g.easy and g.page=="pause")
	key(KEY_ESCAPE)
	b.energy=100.
	key(KEY_SPACE)
	assert(b.ultimate>0. and b.dash==.0)
	start()
	g.action("controls")
	b.energy=100.
	for i in 8:g.advance(DT,Vector2.ZERO)
	assert(not b.ultimate and b.energy==100.)
	g.action("controls")
	g._input(mouse_right())
	assert(g.easy and b.dash>0.)
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS assisted actions, same rewards, reachable follow-up, explicit choices and manual mode")
	quit()

func mouse_right():
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT
	e.pressed=true
	return e
