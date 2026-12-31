extends SceneTree
## An external event test, not included in the exported game. The harness sends
## WM_KEYDOWN and WM_KEYUP only to this instance's window. Movement is integrated
## by the normal Game and Battle objects. No global keyboard state is changed.
const Game=preload("res://scripts/game.gd")
var g
var record
var buttons=[]
var remaining=25.
var at=Vector2.ZERO
var last=Vector2.ZERO
var steps=0
var id
var last_dir=Vector2.ZERO
var clicks=0

func _initialize():call_deferred("run")
func run():
	var folder=OS.get_cmdline_user_args()[0]
	record=FileAccess.open(folder+"/motion.log",FileAccess.WRITE)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.begin(1)
	var b=g.battle
	b.mobs.clear()
	b.arc_cd=200.
	b.next_pack=200.
	b.next_wave=200.
	b.next_elite=200.
	b.event_seen=true
	b.kit.boss_at=300.
	# Register the first real window only after its drawing pipeline has run.
	# A newly created window may spend the entire input test building shaders.
	# Limit this external test only. The shipped game has no frame cap.
	Engine.max_fps=30
	for frame in 6:
		g.refresh()
		await RenderingServer.frame_post_draw
	id=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
	var signal_file=FileAccess.open(folder+"/handle",FileAccess.WRITE)
	signal_file.store_line(str(id))
	signal_file.close()
	physics_frame.connect(probe)

func probe():
	remaining-=1./60.
	var b=g.battle
	var dir=g.dir()
	if dir!=last_dir:
		if last_dir!=Vector2.ZERO:
			var span=b.p-at
			record.store_line("%.2f %.2f %.5f %.5f %d"%[last_dir.x,last_dir.y,span.x,span.y,steps])
			record.flush()
			clicks+=1
		last_dir=dir
		at=b.p
		steps=0
	if g.page=="":
		b.tick(1./60.,dir)
		steps+=1
	g.refresh()
	if clicks>=8 or remaining<0.:
		record.close()
		physics_frame.disconnect(probe)
		g.queue_free()
		quit(0 if clicks>=8 else 1)
