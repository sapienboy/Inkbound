extends SceneTree
## Posed rehearsal. Uses normal Stage, InkView and Batch paths, including the
## lighting, floor and overlay. Synthetic phases and afterimages grant no items.
const View=preload("res://scripts/ink_view.gd")
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const OUT="res://../review/"
const BEATS={"idle":.289,"walk":.147,"run":.713,"turnL":.618,"turnR":.162,
	"draw":.419,"back":.447,"break":.302,"cast":.441,"dash":.492,
	"hurt":.392,"palm":.479,"spear":.449,"seal":.237}
var world=Land.new()
var view=View.new()
var mobile="mobile" in OS.get_cmdline_user_args()
var low="low" in OS.get_cmdline_user_args()
var label=("compact-" if mobile else "")+("low-" if low else "")+"silk-"
var checked=0

func _initialize():call_deferred("review")

func show(b,t:float=.0):
	view.show_frame(b,t,low)
	await RenderingServer.frame_post_draw

func capture(path):
	var shot=root.get_texture().get_image()
	var ok=shot.save_png(ProjectSettings.globalize_path(OUT+label+path+".png"))
	assert(ok==OK)

func presentation()->bool:
	var stage=view.stage
	var menu=stage.silk.tracks.menu
	var seen={}
	for i in menu[2]:
		await show(null,i*stage.silk.ORBIT/menu[2])
		assert(stage.groups.counts[menu[0]]==1)
		var current=stage.groups.bins[menu[0]].get_instance_custom_data(0)
		seen[roundi(current.g)]=true
		if i in [3,33,50,56,64,76] and (not low or i==3):capture("title"+str(i))
	if seen.size()!=(1 if low else menu[2]):return false
	print("Title images ",seen.size()," / ",menu[2]," reduced=",low)
	return true

func turntable(b,clip):
	var stage=view.stage
	var seq=stage.silk.tracks[clip]
	var size=view.landscape.size
	var tile=Vector2i(204,154) if mobile else Vector2i(296,216)
	var board=Image.create(tile.x*4,tile.y*4,false,Image.FORMAT_RGBA8)
	b.pose="run" if clip in stage.silk.STEPS else clip
	b.motion=.318 if clip=="walk" else .929
	b.pose_end=.41
	b.pose_age=b.pose_end*BEATS[clip]
	b.gait=BEATS[clip]
	var headings={}
	for direction in 16:
		b.facing=TAU*direction/16.
		b.travel=b.facing+(.529 if clip=="turnL" else -.529 if clip=="turnR" else .0)
		await show(b)
		assert(stage.groups.counts[seq[0]]==1)
		var mesh=stage.groups.bins[seq[0]]
		var flags=mesh.get_instance_custom_data(0)
		var pivot=mesh.get_instance_transform(0).origin
		assert(roundi(flags.r)==direction and int(flags.g)>=seq[1] and int(flags.g)<seq[1]+seq[2])
		assert(pivot.distance_to(stage.world.xyz(b.p,.037))<.0001)
		var pos=stage.project(b.p,1.217)*Vector2(size)/Vector2(1600.,900.)
		var image=view.landscape.get_texture().get_image()
		var rect=Rect2i(Vector2i(pos)-tile/2,tile)
		var content=image.get_region(rect)
		headings[hash(content.get_data())]=true
		board.blit_rect(image,rect,Vector2i(direction%4,direction/4)*tile)
		checked+=1
	assert(headings.size()==16)
	var ok=board.save_png(ProjectSettings.globalize_path(OUT+label+clip+".png"))
	assert(ok==OK)

func review():
	if DisplayServer.get_name()=="headless":
		print("A graphics device is required for the swordplay contact sheets.")
		quit()
		return
	var size=Vector2i(844,475) if mobile else Vector2i(1600,900)
	root.size=size
	view.scale=Vector2.ONE*size.x/1600.
	root.add_child(view)
	view.setup(world,mobile)
	var complete=await presentation()
	if not complete:
		push_error("Title loop skipped one or more frames")
		quit(1)
		return
	var b=Battle.new(world,4)
	b.mobs.clear()
	b.active.clear()
	b.events.clear()
	b.p=Vector2.ZERO
	b.time=7.441
	b.wave_count=1
	for clip in BEATS:await turntable(b,clip)
	# The heavy and light throw must still show paper immediately BEFORE
	# impact, and the open hand immediately AFTER it.
	var seal=view.stage.silk.tracks.seal
	b.pose="seal"
	b.pose_end=1.
	for beat in [1,3]:
		b.wave_count=beat
		var release=.456 if beat==3 else .379
		for dt in [-.001,.001]:
			b.pose_age=release+dt
			await show(b)
			var cel=view.stage.groups.bins[seal[0]].get_instance_custom_data(0)
			assert(roundi(cel.g)-seal[1]==roundi(.379*(seal[2]-1))-(1 if dt<.0 else 0))
	b.pose="dash"
	b.facing=.127
	for j in 4:b.fx("dash",b.p-Vector2(3.7,0),.36,.127,1.,b.BARE,false,b.p).age=.042*j
	var before=b.events.duplicate(true)
	await show(b)
	var key=view.stage.silk.tracks.dash[0]
	assert(view.stage.groups.counts[key]==(1 if low else 5) and b.events==before)
	capture("echo")
	print("PASS ",checked," rendered turns, ",view.stage.groups.counts[key]-1," echoes, ",size," low=",low)
	quit()
