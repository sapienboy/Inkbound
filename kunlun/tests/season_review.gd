extends SceneTree
## Art proof only. Chapters are pinned to compare the same attack and the
## same camera position. No battle progress is inferred from these stills.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const View=preload("res://scripts/ink_view.gd")
const DT=1./60.
const ANCHOR=[Vector2.ZERO,Vector2(-.94,19.14),Vector2(48.,-9.),Vector2(-31.,43.5),Vector2(14.,-50.),Vector2(47.,35.),Vector2(-35.,-36.),Vector2(-41.,13.),Vector2(-61.,-43.),Vector2(8.,.3),Vector2(-60.,59.),Vector2(60.,59.),Vector2(59.,-59.),Vector2(-59.,-58.),Vector2(-2.,8.5),Vector2(-8.,-5.),Vector2(-6.,.0),Vector2(-9.,-15.),Vector2(-8.17,36.4),Vector2(-5.2,36.4),Vector2(0.,36.4),Vector2(9.,8.1),Vector2(-1.93,13.7),Vector2(-6.32,36.4),Vector2(-7.11,36.4),Vector2(-5.89,36.4)]
var world=Land.new()
var view=View.new()
var out="res://../review/"
var mobile=false
var low=false
var took=[]
var size=Vector2i(1280,720)
var armed=false
var plain=false
var wide=false

func _initialize():call_deferred("show")
func frame(b):
	view.show_frame(b,1.116,low)
	await RenderingServer.frame_post_draw
func shot(b):
	for j in 3:await frame(b)
	var im=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	return im
func fixture(c:int,at:Vector2):
	var b=Battle.new(world,4)
	b.p=world.free_point(at,.343)
	b.chapter=c
	b.time=81.417+127.*c
	b.mobs.clear()
	b.active.clear()
	b.pose="draw"
	b.pose_end=.346
	b.pose_age=.178
	b.facing=.083
	if plain:return b
	for i in range(38):
		var a=i*2.39996+.148
		var pt=b.p+Vector2.from_angle(a)*(4.3+.28*i+sin(3.*i))
		var v=b.create(b.CROW if i%6==4 else b.ELITE if i==15 else b.FANG,pt)
		v.pos=world.free_point(pt,v.radius)
		v.yaw=a+PI
		v.phase=fposmod(.617*i,1.)
		v.delta=b.p.distance_squared_to(v.pos)
		b.active.append(v)
	var caster=b.active[8]
	b.telegraph(caster,b.p+Vector2(3.5,-3.1),2.93,.871,11,b.SLAM)
	b.telegraph(b.active[11],b.p,b.active[11].radius+.37,.41,9,b.BITE)
	b.telegraph(b.active[16],b.p,.25,.684,9,b.FEATHER)
	for w in b.warnings:w.age=w.life*.5
	if armed:
		b.slash(b.p,.471,6.031,14.,true,4)
		b.fx("bolt",b.p+Vector2(-4.,2.),.46,.44,2.83,1,true)
		for e in b.events:e.age=.467*e.life
	return b
func show():
	var args=OS.get_cmdline_user_args()
	mobile="mobile" in args
	low="low" in args
	armed="armed" in args
	plain="plain" in args
	wide="wide" in args
	size=Vector2i(844,475) if mobile else Vector2i(1920,1080) if wide else size
	root.size=size
	root.add_child(view)
	view.scale=Vector2.ONE*size.x/1600.
	view.setup(world,mobile)
	if DisplayServer.get_name()=="headless":
		for c in 6:
			var b=fixture(c,ANCHOR[0])
			view.show_frame(b,.0,low)
			assert(view.stage.climate.zone==c)
		print("Headless: six season bindings checked. Screens and timings require a graphics device.")
		quit()
		return
	var modes=[]
	for key in args:
		if key.is_valid_int():modes.append(clampi(key.to_int(),0,ANCHOR.size()-1))
	if modes.is_empty():modes=[0,1,3,4,9]
	var prefix=("mobile-" if mobile else "")+("low-" if low else "")+("armed-" if armed else "")+("plain-" if plain else "")+("wide-" if wide else "")
	for j in modes:
		var board=Image.create(1280,1080,false,Image.FORMAT_RGBA8)
		for c in 6:
			var b=fixture(c,ANCHOR[j])
			await frame(b)
			b.time+=1.137
			var im=await shot(b)
			assert(view.stage.climate.zone==c)
			im.save_png(ProjectSettings.globalize_path(out+prefix+"season%d-%d.png"%[c,j]))
			im.resize(640,360,Image.INTERPOLATE_LANCZOS)
			board.blit_rect(im,Rect2i(0,0,640,360),Vector2i(640*(c%2),360*floori(c/2.)))
		board.save_png(ProjectSettings.globalize_path(out+prefix+"proof%d.png"%j))
		print("season art set ",j," ",size," ",ANCHOR[j])
	if "pace" in args:
		Engine.max_fps=60
		for c in 6:
			var b=fixture(c,ANCHOR[c])
			var samples=[]
			var start=Time.get_ticks_usec()
			for i in 161:
				b.time+=DT
				await frame(b)
				var now=Time.get_ticks_usec()
				if i>11:samples.append((now-start)*.001)
				start=now
			samples.sort()
			print("Season ",c," 149 frames ",size," median=",snapped(samples[74],.01)," p95=",snapped(samples[141],.01)," p99=",snapped(samples[147],.01)," max=",snapped(samples[-1],.01))
	quit()
