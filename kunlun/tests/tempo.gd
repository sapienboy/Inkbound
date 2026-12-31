extends SceneTree
## Controlled arena for seal timing, the passive route, rare offers and saves.
const Battle=preload("res://scripts/combat.gd")
const Road=preload("res://scripts/campaign.gd")
const World=preload("res://scripts/valley.gd")
const Gate=preload("res://scripts/waystone.gd")
const Gear=preload("res://scripts/loadout.gd")
const Tide=preload("res://scripts/tide.gd")
const DT=1./60.
var world=World.new()

func setup(level:int=0,slot:int=0):
	var b=Battle.new(world,4)
	b.chapter=level
	b.begin_section()
	b.time=Road.duration(level)*Tide.TIMES[slot]+.01
	b.tide.slot=slot
	b.clearing=0.
	b.arc_cd=900.
	b.next_pack=800.
	b.next_elite=900.
	b.next_wave=920.
	b.trial_slot=3
	b.blockade.due=900.
	return b

func open(b):
	var t=b.tide
	var p=b.p
	var state=b.kit.roll.state
	t.advance(b,DT)
	assert(t.waiting>0. and t.offered==1)
	assert(not world.block(t.seal,.4) and world.cast(p,t.seal,.36)>.998)
	assert(p.distance_to(t.seal)>Tide.EDGE)
	assert(state==b.kit.roll.state)

func step(b,n):
	for _j in n:
		b.time+=DT
		b.tide.advance(b,DT)

func strengths():
	var highest=.0
	var speeds=[]
	for level in 6:
		var duration=Road.duration(level)
		var last=Tide.density(.0,duration)
		var integral=.0
		for j in range(1,int(duration*60.)):
			var value=Tide.density(j*DT,duration)
			integral+=value*DT
			assert(value>.84 and value<1.14)
			highest=maxf(highest,absf(value-last))
			last=value
		assert(absf(integral-duration)<1.61,"density "+str(integral))
		speeds.append(snappedf(integral/duration,.001))
	assert(highest<.001)
	print("Formation pulse, ratio ",speeds," largest step ",highest)

func timings():
	for area in 6:
		for slot in 2:
			var b=setup(area,slot)
			open(b)
			var t=b.tide
			var v=b.create(b.FANG,t.seal+Vector2.RIGHT*1.1)
			v.hp=9898989
			v.max_hp=v.hp
			b.active.append(v)
			var left=b.kit.dust
			b.p=t.seal
			step(b,1)
			assert(t.taken==1 and t.active>5.8 and t.answered==0)
			assert(b.kit.dust==left and b.shield<=2.)
			step(b,415)
			assert(t.active==0. and t.strokes.is_empty() and t.queue.is_empty())
			assert(t.damage>0 and t.peak<=8 and t.spent==6)
			assert(t.damage==v.max_hp-v.hp and t.damage==b.total_damage[b.BARE])
	var walked=setup()
	open(walked)
	var original=walked.kit.dust
	step(walked,510)
	assert(walked.tide.missed==1 and walked.tide.taken==0 and walked.kit.dust==original)
	assert(walked.kit.gate<0 and not walked.ended)
	walked.time=Road.duration(0)*Tide.TIMES[1]+.01
	step(walked,1)
	assert(walked.tide.offered==2)
	for i in 4:
		var b=setup()
		match i:
			0:b.ridge.choice=1
			1:b.trial=3
			2:b.byway.active=true
			3:b.spawn_lord()
		step(b,410)
		assert(b.tide.offered==0)
	print("12 timed seals, three patterns, pass and occupied routes OK")

func counter():
	var b=setup()
	open(b)
	var t=b.tide
	var prior=b.kit.dust
	b.p=t.seal+Vector2(0.,2.66)
	var v=b.create(b.FANG,b.p+Vector2.RIGHT*2.45)
	b.telegraph(v,b.p,.556,.1,9,b.BITE)
	assert(b.step(Vector2.LEFT) and b.riposte)
	for j in 14:
		b.move_player(DT,Vector2.LEFT)
		step(b,1)
	assert(t.answered==1 and t.full==8. and is_equal_approx(t.active,8.-14.*DT) and b.kit.dust==prior+1)
	step(b,526)
	assert(t.taken==1 and t.spent==8 and b.kit.dust==prior+1)
	b.kit.gate=0
	b.victories=1
	b.fastest=12.
	assert(b.boon(2))
	var data=Gate.snapshot(b)
	var restored=Gate.restore(world,data)
	assert(restored and restored.tide.snapshot()==t.snapshot() and restored.tide.slot==0 and restored.tide.strokes.is_empty())
	data.tide[2]=9
	assert(not Gate.restore(world,data))
	data.erase("tide")
	assert(Gate.restore(world,data).tide.offered==0)

func specials():
	for seed_no in 64:
		var k=Gear.new(seed_no)
		var group=0
		var indexes=[]
		for j in 36:
			k.found()
			assert(k.draw_items())
			var gold=k.golden()
			if gold:
				indexes.append(j+1)
				assert(j%12>=6 and j%12<=10)
				assert(k.refresh() and k.golden())
				group+=1
			var id=k.reserve[0]
			var before=k.level[id]
			var end=k.next_tier(id)
			var dust=k.dust
			assert(k.take(0)==id and end==k.level[id] and end<=5)
			assert(end==mini(5,before+(2 if gold else 1)))
			assert(k.dust==dust+int(gold and before==4))
			if j%12==11:
				assert(group==1)
				group=0
		assert(k.gold_count==3)
	var b=setup()
	var k=b.kit
	while not k.golden():
		if k.boxes:
			k.draw_items()
			assert(k.take(0)>=0)
		k.found()
	k.found()
	assert(k.golden() and k.draw_items())
	var id=k.picked.back()
	while k.level[id]<4:k.learn_item(id)
	k.dust=4
	assert(k.golden() and k.next_tier(id)==5)
	b.victories=1
	b.fastest=12.
	k.gate=0
	assert(b.boon(1))
	var data=Gate.snapshot(b)
	var resumed=Gate.restore(world,data)
	assert(resumed and resumed.kit.golden() and resumed.kit.reserve==k.reserve)
	assert(k.refine(id)==id and k.level[id]==5 and k.dust==3 and k.gold_count==1)
	assert(k.boxes==1 and not k.golden())
	# A full queue must not lose a future choice to an extra free tier.
	var full=Gear.new(17)
	for i in full.BARE:
		for n in (3 if i==0 else 5):full.learn_item(i)
	full.boxes=2
	full.discovered=8
	while not full.golden():full.discovered+=1
	assert(full.draw_items() and full.next_tier(0)==4)
	assert(full.take(0)==0 and full.boxes==1 and full.dust==4)
	assert(full.draw_items() and full.take(0)==0 and full.level[0]==5)
	print("192 gilded boxes, bank, reroll, capacity, forge and save OK")

func _initialize():
	strengths()
	timings()
	counter()
	specials()
	print("PASS tide, risk, positions, cadence and gilded offers")
	quit()
