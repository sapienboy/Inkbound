extends SceneTree
## Run with --main-pack from a directory containing no project or raw assets.
## Read back the imported resources, not the source PNG and WAV files.
func _initialize():
	call_deferred("audit")

func reject(label:String):
	printerr("FAILED packaged resource ",label)
	quit(1)

func audit():
	var expected=OS.get_cmdline_user_args()
	if expected.size()!=1 or ProjectSettings.get_setting("application/config/version","")!=expected[0]:
		return reject("version")
	var hero=load("res://assets/swordplay/duelist.res")
	if not hero or not hero.has_meta("shapes") or hero.get_meta("shapes").is_empty():
		return reject("live duelist rig")
	for piece in hero.get_meta("shapes").values():
		if not piece.mesh is Mesh or piece.mesh.get_surface_count()<1:return reject("duelist mesh")
	var swords=JSON.parse_string(FileAccess.get_file_as_string("res://assets/swordplay/deck.json"))
	var trails=0
	for entry in swords.values():
		if not entry.clips.has("dash"):continue
		var sheet=load(entry.sheet)
		if not sheet is Texture2D or sheet.get_image().get_used_rect().size.x==0:return reject("dash trail")
		trails+=1
	if trails==0:return reject("no dash sheet")
	var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://assets/yao/manifest.json"))
	if not catalog is Dictionary or catalog.size()!=60:return reject("catalog")
	var poses=0
	for id in range(1,61):
		var icon=load("res://assets/yao/icon_%02d.png"%id)
		if not icon is Texture2D or icon.get_size()!=Vector2(112.,96.) or not icon.get_image().get_used_rect().has_area():
			return reject("portrait "+str(id))
		var record=catalog[str(id)]
		if record.sheet!="res://assets/yao/yao_%02d.png"%id:return reject("id "+str(id))
		var atlas=load(record.sheet)
		if not atlas is Texture2D:return reject(record.sheet)
		var bounds=Rect2i(Vector2i.ZERO,atlas.get_image().get_size())
		var packed=Marshalls.base64_to_raw(record.regions)
		if not bounds.has_area() or packed.is_empty() or packed.size()%8!=0:return reject(record.sheet)
		for p in range(0,packed.size(),8):
			var region=Rect2i(packed[p]*256+packed[p+1],packed[p+2]*256+packed[p+3],packed[p+4],packed[p+5])
			if not region.has_area() or not bounds.encloses(region):return reject("region "+str(id))
			poses+=1
	if poses!=15440:return reject("poses "+str(poses))
	# Check imported alpha, including every bristle variant in the sheet.
	var brushes={"sumi_trails":Vector2i(320,576),"mountain_hand":Vector2i(384,480),
		"soul_talisman":Vector2i(144,372),"soul_stamp":Vector2i(198,198),"ink_dragon":Vector2i(312,288),"ascension":Vector2i(540,420)}
	for name in brushes:
		var asset=load("res://assets/swordplay/"+name+".png")
		if not asset is Texture2D:return reject(name)
		var bitmap=asset.get_image()
		if bitmap==null or bitmap.is_empty() or bitmap.get_size()!=brushes[name]:return reject(name)
		var bounds=bitmap.get_used_rect()
		if not bounds.has_area() or bitmap.detect_alpha()==Image.ALPHA_NONE:return reject(name+" alpha")
		if name=="ink_dragon":
			if not bitmap.get_region(Rect2i(0,0,312,216)).get_used_rect().has_area():return reject("dragon head")
			if not bitmap.get_region(Rect2i(0,216,312,72)).get_used_rect().has_area():return reject("dragon scales")
		if name=="sumi_trails":
			var bands={}
			for i in 12:
				var band=bitmap.get_region(Rect2i(0,i*48,320,48))
				var extent=band.get_used_rect()
				var key=hash(band.get_data())
				if bands.has(key) or extent.size.x<204 or extent.size.y<15:return reject("brush "+str(i))
				bands[key]=true
	var print_ink=load("res://assets/swordplay/cinnabar.png")
	if not print_ink is Texture2D or print_ink.get_size()!=Vector2(288,224):return reject("cinnabar")
	var kit=load("res://scripts/loadout.gd")
	if kit.BARE!=54 or kit.Sets.SETS.size()!=18 or kit.Links.COUNT!=16:return reject("relics")
	var icons={}
	for i in kit.BARE:
		var relic=load("res://assets/gear/%d.png"%i)
		if not relic is Texture2D or relic.get_size()!=Vector2(384,384):return reject("relic size "+str(i))
		var rgba=relic.get_image()
		if rgba==null or rgba.detect_alpha()==Image.ALPHA_NONE:return reject("relic alpha "+str(i))
		var used=rgba.get_used_rect().size
		if maxi(used.x,used.y)<300:return reject("relic bounds "+str(i))
		var fingerprint=hash(rgba.get_data())
		if icons.has(fingerprint):return reject("relic duplicate "+str(i))
		icons[fingerprint]=true
	var actor=load("res://assets/gear/constellation_actors.png")
	if not actor is Texture2D or actor.get_size()!=Vector2(768,876):return reject("animal poses")
	var manual=load("res://scripts/manual.gd")
	var entries=0
	for topics in manual.PAGES:entries+=topics.size()
	if entries!=60 or manual.PAGES.size()!=7:return reject("manual")
	var scene=load("res://summit.tscn")
	if not scene is PackedScene:return reject("main scene")
	var audio=load("res://scripts/foley.gd").new()
	root.add_child(audio)
	var n=audio.streams.size()
	var missing=""
	for key in audio.streams:
		var clip=audio.streams[key]
		if not clip is AudioStreamWAV or clip.get_length()<=.0:missing=key
	audio.retire()
	audio.queue_free()
	await process_frame
	await process_frame
	if missing or n!=206:return reject("sounds "+str(n)+" "+missing)
	print("PASS packaged ",expected[0]," creatures ",catalog.size()," poses ",poses," entries ",entries," sounds ",n," brush bands 12, seals 3, dragon 2, relics 54 at 384, sets 18, reactions 16")
	quit()
