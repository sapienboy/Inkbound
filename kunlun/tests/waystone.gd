extends SceneTree
const Waystone=preload("res://scripts/waystone.gd")
const Battle=preload("res://scripts/combat.gd")
const Valley=preload("res://scripts/valley.gd")
const FILE="user://gate_check_only.sav"
var world=Valley.new()
func _initialize():
	var b=Battle.new(world,126)
	assert(Waystone.snapshot(b).is_empty())
	for i in 21:b.kit.award()
	b.kit.boxes=1
	b.kit.draw_items()
	b.kit.lead(b.kit.picked[8])
	b.energy=100.
	b.burst()
	for i in 92:b.tick(1./60.,Vector2.RIGHT)
	for index in 5:
		if b.kit.pending:b.kit.draw_insight();b.study(0)
		b.spawn_lord()
		var v=b.boss
		for i in 2:
			v.ward=0.
			b.strike(v,1000000.,.0)
		assert(b.boon(index%3))
		var state=Waystone.snapshot(b)
		assert(not state.is_empty())
		assert(Waystone.write_file(FILE,state))
		var data=Waystone.read_file(FILE)
		var restored=Waystone.restore(world,data)
		assert(restored!=null,"restore failed")
		assert(restored.kit.picked==b.kit.picked and restored.kit.reserve==b.kit.reserve)
		assert(restored.kit.level==b.kit.level and restored.kit.boons==b.kit.boons)
		assert(absf(restored.hp-b.hp)<.0001 and restored.time==b.time)
		assert(restored.kit.stat==b.kit.stat and restored.ultimate_id==b.ultimate_id)
		assert(restored.bursts==b.bursts and restored.kit.focus==b.kit.focus)
		assert(restored.rng.state==b.rng.state and restored.kit.roll.state==b.kit.roll.state)
		assert(restored.p==b.p and not world.block(restored.p))
		assert(restored.next_pair==b.next_pair and b.wing_due==restored.wing_due and b.pairs_sent==restored.pairs_sent)
		var bad=state.duplicate(true)
		bad.kit.picked.append(89)
		assert(Waystone.restore(world,bad)==null)
		assert(not restored.dead and not restored.boss and restored.chapter==index+1)
		for frame in 600:
			for w in [b,restored]:
				if w.kit.pending and w.ultimate<=0.:w.kit.draw_insight();w.study(0)
				w.tick(1./60.,Vector2.from_angle(frame*.019))
			if b.kills!=restored.kills or b.hp!=restored.hp:
				print("differ at ",index," frame ",frame," K ",b.kills,"/",restored.kills," hits ",b.hp,"/",restored.hp)
				quit(1)
				return
		assert(b.p==restored.p and b.kit.level==restored.kit.level and b.total_damage==restored.total_damage and b.rng.state==restored.rng.state)
		print("PASS checkpoint ",index+1," K ",b.kills)
	Waystone.discard(FILE)
	assert(not FileAccess.file_exists(FILE))
	print("PASS checkpoint restore 5 stages x 600 frames")
	quit()
