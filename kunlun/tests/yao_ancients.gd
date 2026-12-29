extends SceneTree
## Establish the original guardian attacks and prove that rebaking the artwork
## leaves combat unchanged. Scripted targets isolate every wind-up and impact.
const View=preload("res://scripts/ink_view.gd")
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var view
var baseline="baseline" in OS.get_cmdline_user_args()
var low="low" in OS.get_cmdline_user_args()
var prefix=ProjectSettings.globalize_path("res://../review/ancients-")
var trace=[]
var row=0
var grid=Image.create(525,15*297,false,Image.FORMAT_RGB8)

func _initialize():call_deferred("run")

func record(b,key:String,show:bool=true):
	for i in 3:
		view.show_frame(b,b.time,low)
		await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	var tag="old" if baseline else "low" if low else "new"
	shot.save_png(prefix+tag+"-"+key+".png")
	if show:
		var cut=shot.get_region(Rect2i(356,50,875,495))
		cut.resize(525,297,Image.INTERPOLATE_LANCZOS)
		grid.blit_rect(cut,Rect2i(Vector2i.ZERO,cut.get_size()),Vector2i(0,row*297))
		row+=1
	var v=b.boss
	var actions=[]
	for w in b.warnings:actions.append([w.kind,w.start.x,w.start.y,w.p.x,w.p.y,w.age,w.life,w.damage,w.number])
	for m in b.missiles:actions.append([m.p.x,m.p.y,m.vec.x,m.vec.y,m.damage])
	trace.append([key,b.time,v.pos.x,v.pos.y,v.yaw,v.phase,v.winding,v.leap,v.lift,v.hp,b.hp,v.attack_count,b.boss_enraged,actions,b.mobs.size(),b.rng.state])

func phase_check():
	var cast=view.stage.beasts
	var tag="low-" if low else "new-"
	for aspect in 3:
		var b=Battle.new(world,927)
		b.mobs.clear()
		b.next_pack=500.
		b.next_elite=500.
		b.next_wave=500.
		b.arc_cd=200.
		b.p=Vector2(.0,-2.)
		b.time=2.73
		b.chapter=([0,2,5] if b.has_method("open_breach") else [0,1,2])[aspect]
		b.boss=b.create(b.KING,b.p+Vector2(7.118,1.981))
		var v=b.boss
		v.aspect=aspect
		v.size=[2.84,2.71,1.296][aspect]
		v.radius=[1.13,1.264,1.281][aspect]
		v.cooldown=5.
		b.strike(v,999999.,.0,b.BARE,true,.0)
		assert(b.boss_enraged and v.ward>.0 and v.attack_count==0)
		var id=31+aspect
		var entry=cast.figures[id]
		var seen=[]
		for i in 21:
			b.tick(DT)
			view.show_frame(b,b.time,low)
			assert(cast.active_lord==id)
			for other in cast.GUARDIANS:
				var loaded=cast.figures[other].mat.get_shader_parameter("sheet")!=null
				assert(loaded==(id==other))
			var uv=view.stage.groups.bins[entry.key].get_instance_custom_data(0)
			assert(uv.g>=entry.clips.flare[0] and uv.g<entry.clips.flare[0]+entry.clips.flare[1])
			if uv.g not in seen:seen.append(uv.g)
			if i==11:
				for j in 3:
					view.show_frame(b,b.time,low)
					await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(prefix+tag+"phase-"+str(id)+".png")
		assert(seen.size()==entry.clips.flare[1])
		for i in 10:b.tick(DT)
		view.show_frame(b,b.time,low)
		assert(v.attack_count==1 and cast.native_casts.has(v.id))
		v.stun=1.2
		v.winding=.0
		view.show_frame(b,b.time,low)
		var row_id=view.stage.groups.bins[entry.key].get_instance_custom_data(0).g
		assert(row_id>=entry.clips.hurt[0] and row_id<entry.clips.hurt[0]+entry.clips.hurt[1])
		assert(not cast.native_casts.has(v.id))
		if aspect==2:
			v.pos=b.p+Vector2(.15,1.06)
			v.stun=.0
			for j in 3:
				view.show_frame(b,b.time,low)
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(prefix+tag+"overlap.png")
		b.mobs.clear()
		b.boss=null
		b.kit.boss_at=b.time+50.
		view.show_frame(b,b.time,low)
		assert(cast.active_lord==0)
		for other in cast.GUARDIANS:
			assert(cast.figures[other].mat.get_shader_parameter("sheet")==null)
	print("PASS original lords phase change, interrupted wind-ups and texture release")

func portrait():
	var atlas=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/atlas.json"))
	var panel=Node2D.new()
	root.add_child(panel)
	view.visible=false
	var background=ColorRect.new()
	background.size=Vector2(816,456)
	background.color=Color("92a7ac")
	panel.add_child(background)
	for i in 3:
		var data=atlas[["queen","moon","king"][i]]
		var spot=AtlasTexture.new()
		spot.atlas=load(data.sheets[0])
		spot.region=Rect2(data.w*15.,data.h*2.,data.w,data.h)
		spot.filter_clip=true
		for j in 2:
			var sprite=TextureRect.new()
			panel.add_child(sprite)
			sprite.texture=spot if j==0 else load("res://assets/yao/icon_%02d.png"%(31+i))
			sprite.position=Vector2(16+272*i,10+228*j)
			sprite.size=Vector2(236,212)
			sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().get_region(Rect2i(0,0,816,456)).save_png(prefix+"icons.png")

func run():
	root.size=Vector2i(1280,720)
	view=View.new()
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	for aspect in 3:
		for cycle in 3:
			var b=Battle.new(world,927)
			b.mobs.clear()
			b.next_pack=500.
			b.next_elite=500.
			b.next_wave=500.
			b.arc_cd=200.
			b.p=Vector2(.0,-2.)
			b.time=2.73
			b.chapter=([0,2,5] if b.has_method("open_breach") else [0,1,2])[aspect]
			b.boss=b.create(b.KING,b.p+Vector2(7.118,1.981))
			b.boss_enraged=cycle>0
			var v=b.boss
			v.aspect=aspect
			v.size=[2.84,2.71,1.296][aspect]
			v.radius=[1.13,1.264,1.281][aspect]
			v.speed=[2.02,2.33,1.314][aspect]
			v.attack_count=([0,2,1] if aspect==1 else [0,1,2])[cycle]
			v.cooldown=5.
			var key=str(31+aspect)+"-"+str(cycle)
			for i in 4:b.tick(DT)
			if cycle==0:await record(b,key+"-run")
			v.cooldown=.0
			b.tick(DT)
			var release=100.
			for w in b.warnings:
				if w.owner==v:release=minf(release,w.life)
			assert(release<2.)
			var hit=ceili(release/DT)-1
			for i in range(1,hit+17):
				b.tick(DT)
				if i==hit-5:await record(b,key+"-wind",cycle<2)
				if i==hit+5:await record(b,key+"-land",cycle<2)
			print(key," first hit ",release," HP ",b.hp)
	var data=JSON.stringify(trace)
	var file=prefix+"baseline.json"
	if baseline:
		grid.save_png(prefix+"old.png")
		var log_file=FileAccess.open(file,FileAccess.WRITE)
		log_file.store_string(data)
		log_file.close()
	else:
		grid.save_png(prefix+("low" if low else "new")+".png")
		if FileAccess.file_exists(file):
			assert(data==FileAccess.get_file_as_string(file),"The renderer changed the battle")
			var first=Image.load_from_file(prefix+"old.png")
			var compare=Image.create(grid.get_width()*2,grid.get_height(),false,Image.FORMAT_RGB8)
			compare.blit_rect(first,Rect2i(Vector2i.ZERO,first.get_size()),Vector2i.ZERO)
			compare.blit_rect(grid,Rect2i(Vector2i.ZERO,grid.get_size()),Vector2i(grid.get_width(),0))
			compare.save_png(prefix+("reduced" if low else "compare")+".png")
			print("PASS ",trace.size()," samples with identical timings, hazards, poses, HP, projectiles, population and RNG")
		await phase_check()
		if not low:await portrait()
	quit()
