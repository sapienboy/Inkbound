extends SceneTree
## Dispatch actual Godot input. Releasing an inventory selection should not
## spend a second command on the battlefield that appears underneath it.
const Game=preload("res://scripts/game.gd")
var g
var b
func _initialize():call_deferred("run")
func setup():
	g.begin(4)
	b=g.battle
	for id in [0,2,4]:b.kit.learn_item(id)
	b.energy=100.

func send(code,down:bool,modifier=false):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.shift_pressed=modifier
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func key(code,modifier=false):
	send(code,true,modifier)
	send(code,false,modifier)

func run():
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.easy=false
	g.quiet=true
	g.no_music=true
	setup()
	b.p=b.world.BRIDGE
	b.step(Vector2.UP)
	for i in 15:b.tick(1./60.)
	var terrain=b.terrain_cut.ready
	assert(terrain!=0)
	key(KEY_I)
	key(KEY_E)
	assert(g.page=="" and b.ultimate>0. and b.bursts[0]==1)
	assert(b.message==b.Gear.ACT[0] and b.terrain_cut.ready==terrain and b.terrain_hits==0)
	setup()
	b.spawn_lord()
	b.boss.ward=.0
	b.guardian_attack(b.boss,b.p.distance_to(b.boss.pos))
	b.turn_attack(0)
	assert(b.pursuit_ready)
	var hp=b.boss.hp
	key(KEY_I)
	key(KEY_SPACE)
	assert(b.pursuit_ready and b.pursuits==0 and b.boss.hp==hp and b.energy==0.)
	assert(b.message=="万宝齐鸣" and g.page=="")
	key(KEY_SPACE)
	assert(not b.pursuit_ready and b.pursuits==1 and b.boss.hp<hp)
	setup()
	send(KEY_SHIFT,true,true)
	key(KEY_TAB,true)
	send(KEY_SHIFT,false)
	g.commit_shift()
	assert(b.kit.focus==4 and b.dash==.0 and b.dash_cd==.0)
	key(KEY_TAB)
	assert(b.kit.focus==0)
	key(KEY_R)
	assert(b.kit.focus==4)
	send(KEY_SHIFT,true,true)
	g.commit_shift()
	assert(b.dash>.0)
	key(KEY_TAB,true)
	assert(b.kit.focus==4)
	send(KEY_SHIFT,false)
	setup()
	key(KEY_I)
	key(KEY_PAGEDOWN)
	key(KEY_RIGHT)
	var id=g.selected
	g.action("codex")
	key(KEY_ESCAPE)
	assert(g.selected==id and g.page=="inventory" and g.bag_page==1)
	g.action("turn",0)
	assert(g.selected==id)
	var msg=b.message
	key(KEY_E)
	assert(g.page=="inventory" and b.ultimate<=0. and b.energy==100. and b.message==msg)
	key(KEY_ESCAPE)
	assert(g.page=="")
	send(KEY_SHIFT,true,true)
	key(KEY_ESCAPE)
	send(KEY_SHIFT,false)
	key(KEY_ESCAPE)
	g.commit_shift()
	assert(g.page=="" and b.dash<=0. and b.dash_cd==0.)
	key(KEY_ESCAPE)
	key(KEY_I)
	assert(g.page=="inventory")
	key(KEY_ESCAPE)
	assert(g.page=="pause")
	key(KEY_ESCAPE)
	b.kit.boxes=1
	g.open_box()
	var reserved=b.kit.reserve.duplicate()
	key(KEY_I)
	assert(g.page=="inventory")
	key(KEY_B)
	assert(g.page=="treasure" and b.kit.reserve==reserved)
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS page input, E, pursuit, simultaneous shift, codex, unknown relics, pause")
	quit()
