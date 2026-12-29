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
		for x in range(-69,70,7):
			for y in range(-70,71,7):positions.append(Vector2(x,y))
		for hero in positions:
			var boxes=Map.compose(hero,world.sites,routes)
			var player=Map.RECT.get_center()+hero*Map.SCALE
			for i in boxes.size():
				var label=boxes[i]
				assert(Map.RECT.encloses(label),"label outside chart")
				assert(not label.grow(18.).has_point(player),"covered marker")
				for j in i:
					assert(not boxes[j].intersects(label.grow(3.)),"overlapping map tags")
			checked+=1
	print("PASS chart positions ",checked," including shared pins")
	quit()
