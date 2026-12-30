extends SceneTree
## Capture the real game pages in desktop, landscape and rotated layouts.
const Game=preload("res://scripts/game.gd")
var g
var b
var out=ProjectSettings.globalize_path("res://../review/easy-ui/")
var count=0

func _initialize():call_deferred("run")

func shot(label:String):
	g.refresh()
	for j in 2:await RenderingServer.frame_post_draw
	var seen=[]
	for item in g.panel.actions:
		var center=item[0].get_center()
		assert(Rect2(0.,0.,1600.,900.).encloses(item[0]),label+" clipped "+item[1])
		assert(g.panel.hit(center)==item)
		seen.append(item[1])
	if g.page=="" and g.battle and g.easy:assert("dash" in seen and "single" not in seen and "burst" not in seen)
	if g.page=="" and g.battle and not g.easy:assert("dash" in seen and "single" in seen and "burst" in seen)
	var im=root.get_texture().get_image()
	im.save_png(out+str(root.size.x)+"-"+label+".png")
	count+=1

func tap(id:String,number:int=-1,index:int=2):
	for item in g.panel.actions:
		if item[1]==id and item[2]==number:
			var p=g.frame.get_global_transform_with_canvas()*item[0].get_center()
			g.press(index,p,g.touch)
			g.release(index,p,false)
			return
	assert(false,"no control "+id)

func key(code:int):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g.keyboard(e)
	e.pressed=false
	g.keyboard(e)

func run():
	DirAccess.make_dir_recursive_absolute(out)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.low=false
	g.easy=true
	g.quiet=true
	g.no_music=true
	g.force_seed=4
	for dimensions in [Vector2i(1600,900),Vector2i(844,390),Vector2i(390,844)]:
		root.size=dimensions
		g.touch=dimensions.x<1600
		g.orientation_override=g.touch
		await process_frame
		g.resize()
		await shot("title")
		tap("guide")
		await shot("help")
		tap("close")
		await shot("home")
		tap("settings")
		await shot("settings")
		tap("controls")
		assert(not g.easy)
		await shot("manual")
		tap("controls")
		tap("close")
		await shot("start")
		tap("enter")
		b=g.battle
		for j in 34:g.advance(1./60.,Vector2.ZERO)
		await shot("battle")
		var center=g.frame.get_global_transform_with_canvas()
		var from=g.local_point(center*Vector2(247,622))
		assert(from.distance_to(Vector2(247,622))<.001)
		g.press(0,center*Vector2(247,622),true)
		g.cursor=Vector2(340,622)
		tap("dash",-1,1)
		assert(b.dash>0. and g.held==0 and absf(b.dash_angle)<.01)
		g.release(0,center*Vector2(340,622),false)
		for j in 24:g.advance(1./60.,Vector2.RIGHT)
		await shot("cool")
		tap("pause")
		await shot("pause")
		tap("settings")
		await shot("pausedsettings")
		tap("close")
		assert(g.page=="pause")
		await shot("pausedagain")
		tap("controls")
		await shot("oldpause")
		tap("close")
		await shot("oldkeys")
		key(KEY_ESCAPE)
		await shot("again")
		tap("controls")
		tap("close")
		assert(g.easy)
		for j in 830:
			if g.battle.kit.boxes:break
			g.advance(1./60.,Vector2.ZERO)
		assert(g.page=="" and g.battle.kit.boxes>0)
		key(KEY_B)
		assert(g.page=="treasure")
		key(KEY_RIGHT)
		await shot("choice")
		g.delay=.0
		tap("study" if g.page=="upgrade" else "take",1)
		assert(g.page=="")
		await shot("back")
		g.home()
		g.milestone.clear()
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS easy controls ",count," UI captures and simultaneous dash")
	quit()
