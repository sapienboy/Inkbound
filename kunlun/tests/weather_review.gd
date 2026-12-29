extends "res://tests/season_review.gd"
## Same camera, real terrain, fixed presentation clock. The live tests use
## a copied scene, without changing an encounter or granting any progress.
const POINTS=[Vector2(4.9,-6.6),Vector2(-3.4,5.4),Vector2(6.9,16.41),
	Vector2(3.68,-10.45),Vector2(6.75,19.4),Vector2(-12.,51.1)]
const TIMES=[10.199,313.987,614.632,907.436,1213.89,1519.56]
const FOCUS=[Vector2i(980,293),Vector2i(337,248),Vector2i(208,438),Vector2i(349,440),Vector2i(295,181),Vector2i(849,242)]
const SPACING=[.293,.823,.912,1.32,.197,1.52]

func _initialize():call_deferred("inspect")

func inspect():
	var args=OS.get_cmdline_user_args()
	mobile="mobile" in args
	low="low" in args
	plain="combat" not in args
	wide="wide" in args
	size=Vector2i(844,475) if mobile else Vector2i(1920,1080) if wide else size
	root.size=size
	root.add_child(view)
	view.scale=Vector2.ONE*size.x/1600.
	view.setup(world,mobile)
	if DisplayServer.get_name()=="headless":
		check()
		quit()
		return
	var prefix="weather-"+("mobile-" if mobile else "wide-" if wide else "")+("low-" if low else "")+("" if plain else "combat-")
	if "before" in args:prefix+="before-"
	var board=Image.create(1280,1080,false,Image.FORMAT_RGBA8)
	var detail=Image.create(1600,1440,false,Image.FORMAT_RGBA8)
	for c in 6:
		var b=fixture(c,POINTS[c])
		b.time=TIMES[c]-1.45
		await frame(b)
		b.time=TIMES[c]
		var im=await shot(b)
		var hill=view.stage
		print(c," at ",b.p," time=",b.time," light=",hill.climate.light," birds=",hill.birds.count)
		if "trace" in args:
			if c==3:print("Routes ",hill.birds.runs)
			for row in hill.accents:
				var pt=view.fx.project(row[1])
				if pt.x>0 and pt.x<640 and pt.y>0 and pt.y<440:print(row," maps to ",pt)
		actual(im,prefix+str(c))
		im.resize(640,360,Image.INTERPOLATE_LANCZOS)
		board.blit_rect(im,Rect2i(0,0,640,360),Vector2i(640*(c%2),360*floori(c/2.)))
		if "sequence" in args:
			for j in 4:
				b.time=TIMES[c]+(j-1.)*SPACING[c]
				var picture=await shot(b)
				picture.resize(1280,720,Image.INTERPOLATE_LANCZOS)
				var region=Rect2i(FOCUS[c]-Vector2i(200,120),Vector2i(400,240))
				detail.blit_rect(picture,region,Vector2i(400*j,240*c))
	actual(board,prefix+"all")
	if "sequence" in args:actual(detail,prefix+"strip")
	quit()

func actual(im:Image,label:String):
	assert(im.save_png(ProjectSettings.globalize_path(out+label+".png"))==OK)

func check():
	var hill=view.stage
	var props=world.props.duplicate(true)
	var obstacles=world.pillars.duplicate()
	var peak=0
	for c in 6:
		var b=fixture(c,POINTS[c])
		var original=b.p
		b.time=TIMES[c]
		view.show_frame(b,.0,false)
		var n=hill.groups.counts.wind
		var birds=hill.birds.count
		assert(n>0 or c==3)
		assert((hill.groups.counts.cirrus>0)==(c==5))
		assert((hill.wind.strike>.1)==(c==4))
		if c==4:assert(Vector2(hill.wind.rod.x,hill.wind.rod.y).distance_to(world.gates[0][1])<.001)
		if c==3:
			assert(birds==2)
			for p in hill.birds.runs:assert(hill.birds.viable(hill,p))
		else:assert(birds==0)
		for i in 36:
			b.time+=.237
			view.show_frame(b,.0,false)
			for key in ["wind","cirrus","mandarins"]:
				assert(hill.groups.counts[key]<hill.groups.bins[key].instance_count)
			peak=maxi(peak,hill.groups.counts.wind)
		assert(b.p==original)
		assert(hill.wind.strike==.0)
		view.show_frame(b,.0,true)
		assert(hill.accents.is_empty() and hill.wind.strike==.0)
		assert(hill.groups.counts.wind==0 and hill.groups.counts.steps==0)
		b.time=TIMES[c]
		view.show_frame(b,.0,false)
		assert(hill.groups.counts.wind==n and hill.birds.count==birds)
		print("Weather ",c," at ",b.p," motifs ",n,", waterbirds ",birds)
	view.show_frame(null,1.36,false)
	assert(hill.groups.counts.wind==0 and hill.groups.counts.cirrus==0 and hill.birds.count==0)
	assert(world.props==props and world.pillars==obstacles)
	print("Weather OK, peak ",peak," motifs. Same contacts, no motion leaked after switching.")
