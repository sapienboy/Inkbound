extends SceneTree
## Repeat the same native wind-ups and trajectory samples, with the normal
## Creature, telegraph and collision calculation. No game state is persisted.
## Generate the baseline on the last build before the new native cels.
const View=preload("res://scripts/ink_view.gd")
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var view
var baseline="baseline" in OS.get_cmdline_user_args()
var prefix=ProjectSettings.globalize_path("res://../review/yao-native-")
var log_lines=[]
var tile=Image.create(552,3*3*244,false,Image.FORMAT_RGB8)
var count=0

func _initialize():call_deferred("scene")

func sample(b,v,key:String):
	for i in 3:
		view.show_frame(b,b.time,false)
		await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	var tag="old" if baseline else "new"
	image.save_png(prefix+tag+"-"+key+".png")
	tile.blit_rect(image,Rect2i(511,191,552,244),Vector2i(0,count*244))
	log_lines.append([key,v.pos.x,v.pos.y,v.yaw,v.phase,v.winding,v.leap,v.lift,v.hp,b.hp,b.missiles.size(),b.rng.state])
	count+=1

func catalog():
	var atlas=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/atlas.json"))
	var board=Node2D.new()
	root.add_child(board)
	view.visible=false
	var ground=ColorRect.new()
	ground.color=Color("92a7ac")
	ground.size=Vector2(756,450)
	board.add_child(ground)
	for i in 3:
		var id=i+28
		var art=atlas["bird" if i==1 else "hound"]
		var source=AtlasTexture.new()
		source.atlas=load(art.sheets[0])
		source.region=Rect2(art.w*15.,art.h*(1. if i==0 else 2.),art.w,art.h)
		source.filter_clip=true
		for j in 2:
			var panel=TextureRect.new()
			board.add_child(panel)
			panel.texture=source if not j else load("res://assets/yao/icon_%02d.png"%id)
			panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			panel.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			panel.position=Vector2(i*252+16,j*225+6)
			panel.size=Vector2(214,214)
			if i==2 and j==0:panel.modulate=Color(1.,.59,.36)
	for i in 3:await RenderingServer.frame_post_draw
	var result=root.get_texture().get_image().get_region(Rect2i(0,0,756,450))
	result.save_png(prefix+"icons.png")

func shock():
	var b=Battle.new(world,37)
	b.mobs.clear()
	b.next_pack=500.
	b.next_elite=500.
	b.next_wave=500.
	b.arc_cd=200.
	b.p=Vector2(.0,-2.)
	b.time=2.73
	var v=b.create(b.ELITE,b.p+Vector2(6.579,2.317))
	v.champion=true
	v.cooldown=.0
	b.tick(DT)
	assert(b.warnings[0].kind==b.SLAM)
	var impact=ceili(b.warnings[0].life/DT)-1
	for i in range(1,impact+7):
		b.tick(DT)
		if i not in [impact-5,impact+5]:continue
		var mode="wind2" if i<impact else "act2"
		for j in 3:
			view.show_frame(b,b.time,true)
			await RenderingServer.frame_post_draw
		var art=view.stage.beasts.figures[30]
		var uv=view.stage.groups.bins[art.key].get_instance_custom_data(0)
		assert(uv.g>=art.clips[mode][0] and uv.g<art.clips[mode][0]+art.clips[mode][1])
		root.get_texture().get_image().save_png(prefix+"30-"+mode+".png")
	print("PASS champion slam uses dedicated wind and impact poses in reduced effects")

func scene():
	root.size=Vector2i(1280,720)
	view=View.new()
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	for id in range(28,31):
		var b=Battle.new(world,37)
		b.mobs.clear()
		b.next_pack=500.
		b.next_elite=500.
		b.next_wave=500.
		b.arc_cd=200.
		b.p=Vector2(.0,-2.)
		b.time=2.73
		var v=b.create(id-28,b.p+Vector2(6.579,2.317))
		v.cooldown=10.
		for i in 6:b.tick(DT)
		await sample(b,v,str(id)+"-run")
		v.cooldown=.0
		b.tick(DT)
		assert(b.warnings.size()==1)
		var impact=ceili(b.warnings[0].life/DT)-1
		for i in range(1,impact+8):
			b.tick(DT)
			if i==impact-4:await sample(b,v,str(id)+"-wind")
			if i==impact+7:await sample(b,v,str(id)+"-strike")
		print("Native ",id," ",v.pos," ",v.yaw)
	var trace=JSON.stringify(log_lines)
	var file=prefix+"baseline.json"
	if baseline:
		assert(not view.stage.beasts.figures.has(28))
		tile.save_png(prefix+"baseline.png")
		var info=FileAccess.open(file,FileAccess.WRITE)
		info.store_string(trace)
		info.close()
	else:
		tile.save_png(prefix+"current.png")
		if FileAccess.file_exists(file):
			assert(FileAccess.get_file_as_string(file)==trace,"A visual change altered the battle.")
			var previous=Image.load_from_file(prefix+"baseline.png")
			var both=Image.create(tile.get_width()*2,tile.get_height(),false,Image.FORMAT_RGB8)
			both.blit_rect(previous,Rect2i(Vector2i.ZERO,previous.get_size()),Vector2i.ZERO)
			both.blit_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),Vector2i(tile.get_width(),0))
			both.save_png(prefix+"comparison.png")
			print("PASS same seed, times, positions, headings, HP, projectiles and RNG state")
		await shock()
		await catalog()
	quit()
