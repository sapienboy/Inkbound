extends SceneTree
const Map=preload("res://scripts/map_labels.gd")
const Field=preload("res://scripts/valley.gd")
const Trails=preload("res://scripts/pilgrimage.gd")
var checked=0
func _initialize():
	var world=Field.new()
	for section in 6:
		var routes=[]
		for spot in Trails.ROUTES[section]:routes.append(world.free_point(spot,1.118))
		var positions=world.sites.duplicate()
		positions.append_array(routes)
		positions.append_array(world.SHRINES)
		for x in range(-144,145,6):
			for y in range(-144,145,6):positions.append(Vector2(x,y))
		for hero in positions:
			var pins=Map.medallions(hero,world.SHRINES)
			var sand=[]
			for i in Field.RINGS:sand.append(Map.RECT.get_center()+i*Map.SCALE)
			var boxes=Map.compose(hero,world.sites,routes,pins,sand)
			var player=Map.RECT.get_center()+hero*Map.SCALE
			for mark in sand:
				for label in boxes:assert(not label.grow(20.).has_point(mark),"covered cache")
			for pin in pins:
				assert(Map.RECT.grow(-27.).has_point(pin),"charm outside")
				assert(pin.distance_to(player)>48.,"charm covers hero")
				for label in boxes:
					assert(not label.grow(30.).has_point(pin),"charm covers tag")
			for i in boxes.size():
				var label=boxes[i]
				assert(Map.RECT.encloses(label),"label outside chart")
				assert(not label.grow(18.).has_point(player),"covered marker")
				for j in i:
					assert(not boxes[j].intersects(label.grow(3.)),"overlapping map tags")
			checked+=1
	print("PASS chart positions ",checked," including shared pins")
	quit()
