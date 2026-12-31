extends SceneTree
const Walker=preload("res://tests/ridge_walk.gd")
const Battle=preload("res://scripts/combat.gd")
const World=preload("res://scripts/valley.gd")
func _initialize():
	var land=World.new()
	var args=OS.get_cmdline_user_args()
	var b=Battle.new(land,int(args[0]) if args else 4)
	var step=Walker.new(b)
	step.verbose=true
	for j in 16000:
		if step.phase in ["done","fail"]:break
		step.progress()
		assert(not land.block(b.p) and b.p.is_finite())
		if j%600==0:print(j," ",b.p," ",step.phase," ",step.post," ",step.target," ",b.hp)
	print("RESULT walk ",step.phase," ",step.reason," loot ",b.ridge.relics," skills ",b.ridge.triggered," stock ",b.kit.dust," found ",b.kit.picked," hp ",b.hp)
	print("PATROL visits ",b.patrol.count," won ",b.patrol.wins," left ",b.patrol.expired)
	var crossed=b.patrol.count==1 and b.patrol.wins+b.patrol.expired==1
	if crossed and step.phase=="done" and step.forge_count and step.roll_count and b.ridge.relics==7 and b.ridge.emptied and b.ridge.triggered.min()>0:
		print("PASS walked all three from spawn, treasure, reroll and refine")
		quit()
	else:quit(1)
