extends SceneTree
## Isolated shots for threat timing, sprite anchoring and effects.
const View=preload("res://scripts/ink_view.gd")
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var view
var args=OS.get_cmdline_user_args()
var count=0
var grid:Image
func _initialize():call_deferred("scene")
func record(b,tag:String,reduced:bool=false):
	for i in 3:
		view.show_frame(b,b.time,reduced)
		await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(ProjectSettings.globalize_path("res://../review/yao-"+tag+".png"))
	var tile=image.get_region(Rect2(190,72,900,576))
	tile.resize(450,288,Image.INTERPOLATE_LANCZOS)
	grid.blit_rect(tile,Rect2i(0,0,450,288),Vector2i(count%3*480,floori(count/3.)*288))
	count+=1
func scene():
	root.size=Vector2i(1280,720)
	view=View.new()
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	var rows=[]
	var filter=[]
	for arg in args:
		if arg.is_valid_int():filter.append(int(arg))
	for id in range(1,28):
		if filter and id not in filter:continue
		if id not in view.stage.beasts.figures:continue
		for cycle in (3 if id in [13,14,15] else 1):rows.append([id,cycle])
	grid=Image.create(1440,288*ceili(rows.size()/3.),false,Image.FORMAT_RGB8)
	for row in rows:
		var id=row[0]
		var b=Battle.new(world,37)
		b.mobs.clear()
		b.next_pack=500.
		b.next_elite=500.
		b.next_wave=500.
		b.arc_cd=200.
		b.p=Vector2(.0,-2.)
		b.time=2.73
		var heading=Vector2(.917,.43).normalized()
		var v
		if id not in [13,14,15]:
			v=b.create_species(id,b.p+heading*minf(b.CAST_RANGE[id]-.1,7.1))
			if id in [7,16]:
				for j in 4:b.create_species(j+1,v.pos+Vector2.from_angle(PI/2.*j)*2.3).cooldown=100.
		else:
			b.boss=b.create(b.KING,b.p+heading*6.28)
			b.custom_lord(b.boss,id-10)
			b.boss_enraged=true
			v=b.boss
		v.cooldown=.0
		v.attack_count=row[1]
		var key=str(id)+"_"+str(row[1])
		b.tick(DT)
		assert(v.attack_count==row[1]+1 and v.winding>.0,"missing cast "+key)
		var release=roundi(v.winding*60.)
		for i in range(1,release+10):
			b.tick(DT)
			if i==release-8:await record(b,key,"low" in args)
			if i==release+7 and "after" in args:
				count-=1
				await record(b,key+"hit","low" in args)
		print("Drew ",key)
	grid.save_png(ProjectSettings.globalize_path("res://../review/yao-proof.png"))
	quit()
