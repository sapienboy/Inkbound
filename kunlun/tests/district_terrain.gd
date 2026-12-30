extends SceneTree
## The playable coordinate system and the inked field must agree.
const Layout=preload("res://scripts/district_layout.gd")
const Valley=preload("res://scripts/valley.gd")
var layout=Layout.new()
var world=Valley.new()

func _initialize():
	var errors=0
	var digest={}
	# The introductory ice inlet and the first bamboo grove are both on foot.
	for sample in [[0,Vector2(-8.,-5.),Layout.RIVER],[1,Vector2(-6.,0.),Layout.GROVE],[5,Vector2(-9.,-15.),Layout.RIVER]]:
		var destination=sample[1]
		var position=Vector2.ZERO
		for step in 210:
			position=world.walk(position,(destination-position).limit_length(.09768))
			if position.distance_to(destination)<.02:
				print("Walk ",sample[0]," reached ",position," in ",step+1," steps; region ",layout.zone_at(sample[0],position))
				break
		assert(position.distance_to(destination)<.02)
		assert(layout.zone_at(sample[0],position)==sample[2])
	for chapter in 6:
		var map=layout.data(chapter)
		assert(map.get_size()==Vector2i(Layout.SIZE,Layout.SIZE))
		assert(not map.has_mipmaps())
		var img=Image.load_from_file(ProjectSettings.globalize_path(Layout.PATH+Layout.MAPS[chapter]+".png"))
		var raw=img.get_data()
		assert(raw==map.get_data())
		var code=hash(raw)
		assert(not digest.has(code))
		digest[code]=true
		var counts=[0,0,0,0,0,0,0]
		var coords=[[],[],[],[],[],[],[]]
		for y in range(-144,145):
			for x in range(-144,145):
				var p=Vector2(x,y)
				var key=layout.zone_at(chapter,p)
				counts[key]+=1
				if x%3 or y%3 or world.block(p,1.1):continue
				if layout.zone_at(chapter,p+Vector2(.42,.42))!=key or layout.zone_at(chapter,p-Vector2(.42,.42))!=key:continue
				coords[key].append(p)
		for row in world.props:
			var key=layout.zone_at(chapter,row[1])
			if row[0] in ["plum","canopy","cedar","lamp","stele","pavilion","relic","gate"] and key in [Layout.SHALLOW,Layout.RIVER]:
				print("Wet footing ",chapter," ",row)
				errors+=1
		for p in world.sites:
			assert(layout.zone_at(chapter,p) in [Layout.ROAD,Layout.ALTAR])
		for sign_v in [-1,1]:
			assert(layout.zone_at(chapter,Layout.ARCH+Vector2(sign_v*3.58,0))==Layout.RIVER)
			assert(layout.zone_at(chapter,Layout.ARCH+Vector2(0.,sign_v*5.994))==Layout.BRIDGE)
			assert(layout.zone_at(chapter,Layout.ARCH+Vector2(0.,sign_v*6.018))==Layout.ROAD)
		var examples=[]
		for index in range(1,6):
			if not coords[index]:continue
			var nearest=coords[index][0]
			for pos in coords[index]:
				if pos.length_squared()<nearest.length_squared():nearest=pos
			examples.append(nearest)
		print(Layout.MAPS[chapter]," counts ",counts," road, shallows, main, grove, altar ",examples)
	assert(errors==0)
	print("District terrain checks passed.")
	quit()
