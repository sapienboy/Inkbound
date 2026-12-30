extends SceneTree
## Window sizes here are actual output pixels, not logical paper dimensions.
const Game=preload("res://scripts/game.gd")
const Video=preload("res://scripts/video.gd")
const DEST="res://../review/hd/pages/"
var g
var folder
var captures=0

func _initialize():call_deferred("run")

func render(label="",spell=false):
	g.refresh()
	for n in 2:await RenderingServer.frame_post_draw
	if label=="" or "nosave" in OS.get_cmdline_user_args():return
	var shot=root.get_texture().get_image()
	assert(shot.get_size()==root.size)
	var path=folder+str(root.size.x)+"x"+str(root.size.y)+"-"+label
	assert(shot.save_png(path+".png")==OK)
	if spell:
		var layer=g.display.art.get_texture().get_image()
		assert(layer.get_size()==Video.HD and layer.get_used_rect().has_area())
		assert(layer.save_png(path+"-fx.png")==OK)
	captures+=1

func tap(id:String,i:int=-1):
	for a in g.panel.actions:
		if a[1]!=id or i>=0 and a[2]!=i:continue
		var loc=a[0].get_center()
		var p=g.frame.get_global_transform_with_canvas()*loc
		assert(g.local_point(p).distance_to(loc)<.002)
		assert(g.panel.hit(g.local_point(p))==a)
		g.press(-2,p,g.touch)
		g.release(-2,p,false)
		return
	assert(false,"Missing action "+id)

func send(code:int,alt:bool=false):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	e.alt_pressed=alt
	g.keyboard(e)
	e.pressed=false
	g.keyboard(e)

func run():
	folder=ProjectSettings.globalize_path(DEST)
	DirAccess.make_dir_recursive_absolute(folder)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.low=false
	g.easy=true
	g.video.light=false
	g.quiet=true
	g.no_music=true
	g.force_seed=4
	assert(Engine.max_fps==0 and Engine.physics_ticks_per_second==60)
	for s in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(2560,1080),Vector2i(1600,1000),Vector2i(1366,768),Vector2i(844,390),Vector2i(390,844)]:
		root.size=s
		await process_frame
		g.touch=s.x<1000
		g.orientation_override=g.touch
		g.menu_time=1.165
		g.resize()
		var primary=s.y in [1080,1440] and s.x*9==s.y*16
		await render("gate")
		assert(g.frame.get_global_transform_with_canvas().origin.distance_to(g.frame.position)<.02)
		assert(g.display.landscape.size==g.video.native_size)
		assert(g.display.art.size==Video.HD)
		assert(g.display.fx.precision==4.)
		assert(g.display.stage.artist.mode=="menu")
		var center=g.local_point(Vector2(s)*.5)
		assert(center.distance_to(Vector2(800.,450.))<.002)
		if primary:assert(g.display.landscape.size==s)
		if s==Vector2i(2560,1080):
			print("Ultra-wide margin ",g.frame.position," scale ",g.frame.scale)
			assert(g.frame.position==Vector2(320.,0.))
			g.press(-2,Vector2(218,650),false)
			assert(g.held==-1 and not g.taps.has(-2))
		tap("settings")
		await render("settings")
		tap("quality")
		await render()
		assert(g.display.landscape.size.x<=1600 and g.display.art.size==Video.HD)
		tap("quality")
		await render()
		assert(g.display.landscape.size==g.video.native_size)
		tap("close")
		await render()
		tap("enter")
		for i in 19:g.advance(1./60.,Vector2.DOWN)
		await render("fight",primary)
		assert(g.display.stage.artist.mode!="menu")
		var b=g.battle
		g.press(0,g.frame.get_global_transform_with_canvas()*Vector2(320.,642.),true)
		g.cursor=g.anchor+Vector2(92.,.0)
		assert(g.dir().x>.999)
		tap("dash")
		assert(b.dash>.0 and g.held==0)
		g.release(0,g.frame.get_global_transform_with_canvas()*Vector2(371.,642.),false)
		assert(g.held==-1)
		tap("pause")
		await render("pause" if primary else "")
		tap("settings")
		await render()
		tap("close")
		assert(g.page=="pause")
		send(KEY_ESCAPE)
		assert(g.page=="")
		b.kit.boxes+=1
		g.action("box")
		await render("choice" if primary else "")
		assert(g.page=="treasure")
		g.delay=.0
		tap("take",2)
		assert(g.page=="")
		print("SIZE ",root.size," theatre ",g.display.landscape.size," effects ",g.display.art.size," rotated ",g.rotated)
		g.home()
		g.milestone.clear()
	if "window" in OS.get_cmdline_user_args() and g.video.available:
		g.orientation_override=false
		g.touch=false
		root.size=Vector2i(1280,720)
		await process_frame
		g.action("settings")
		await render()
		send(KEY_F11)
		await render("fullscreen")
		assert(g.video.is_full(root))
		print("F11 ",root.size," native ",g.display.landscape.size," effects ",g.display.art.size)
		send(KEY_ENTER,true)
		await render()
		assert(not g.video.is_full(root) and g.page=="settings")
		print("ALT ENTER ",root.size)
	g.sounds.retire()
	for i in 10:await process_frame
	g.queue_free()
	await process_frame
	print("PASS native display, centred input, two-touch dodge and quality. Captures ",captures)
	quit()
