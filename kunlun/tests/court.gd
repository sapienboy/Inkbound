extends SceneTree
## Fixtures only. Unpack each cell after import and check the actual run-time
## indexing, including the nonchronological order in which boons are offered.
const Gear=preload("res://scripts/loadout.gd")
const Pages=preload("res://scripts/interface.gd")
const Painting=preload("res://tests/paint_court.gd")
var inspected={}
func atlas(source:Texture2D,cols:int,keys:Array,data:Array):
	var image=source.get_image()
	assert(image.get_width()==128*cols)
	assert(keys.size()==data.size() and keys.size()*128*128==image.get_width()*image.get_height())
	for i in keys.size():
		assert(keys[i]==data[i][0],"misnamed illustration "+str(i))
		var tile=image.get_region(Rect2i(i%cols*128,floori(float(i)/cols)*128,128,128))
		var ink=tile.get_used_rect()
		assert(Rect2i(2,2,124,124).encloses(ink) and ink.get_area()>4000)
		var id=hash(tile.get_data())
		assert(not id in inspected)
		inspected[id]=keys[i]

func _initialize():
	atlas(Pages.INSIGHT_CELS,7,Painting.INSIGHTS,Gear.INSIGHTS)
	atlas(Pages.BOON_CELS,5,Painting.BOONS,Gear.BOONS)
	var choices=[]
	for gate in 5:
		for k in 3:
			var id=Gear.Road.BOON_ORDER[gate]*3+k
			assert(id not in choices and id>=0 and id<15)
			choices.append(id)
	var sheet=Pages.new()
	for item in Gear.INSIGHTS:
		var lines=sheet.lines_for(item[1],11,26)
		assert(lines.size()<=3,item[0]+" overflows")
		print(item[0]," "," / ".join(lines))
	for item in Gear.BOONS:
		var lines=sheet.lines_for(item[1],12,25)
		assert(lines.size()<=3,item[0]+" overflows")
		print(item[0]," "," / ".join(lines))
	for items in [Gear.USE,Gear.SECOND,Gear.LAST]:
		for item in items:assert(sheet.lines_for(item,11,27).size()<=2,item+" overflows")
	sheet.free()
	assert(inspected.size()==43 and choices.size()==15)
	print("PASS 43 illustrations, full silhouettes, distinct cells, five gates")
	quit()
