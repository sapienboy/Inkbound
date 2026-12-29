extends SceneTree
## Fixed-position gameplay probes. Only the input/clock tests measure ordinary progression.
const Battle=preload("res://scripts/combat.gd")
const Valley=preload("res://scripts/valley.gd")
const DT=1./60.
var land=Valley.new()
var checked=0
func setup(n):
	var b=Battle.new(land,361)
	b.chapter=n
	b.begin_section()
	b.hp=46.
	b.time=61.
	b.origin_time=.0
	b.shield=.0
	b.blockade.due=1000.
	b.next_wave=500.
	b.next_elite=500.
	b.next_pack=200.
	b.arc_cd=500.
	b.clearing=.0
	b.trial_slot=1
	b.energy=0.
	b.kit.boss_at=b.Road.duration(n)
	return b

func touch(b,w):
	b.p=w
	assert(not b.world.block(w,.342))
	for i in 17:b.byway.tick(b,DT)
	assert(not b.byway.active)
	b.p=Vector2.ZERO
	b.byway.tick(b,DT)
	assert(b.byway.hold==.0)
	b.p=w
	for i in 50:b.byway.tick(b,DT)
	assert(b.byway.active and not b.byway.available(b))

func pilgrimages(n):
	for i in 2:
		var b=setup(n)
		var q=b.byway
		b.kit.learn_item(0)
		var at=q.spots[i]
		assert(q.enterable(b))
		touch(b,at)
		assert(q.selection==i)
		if i==0:
			b.kit.lead(0)
			for j in 3:
				assert(q.rival and not b.world.block(q.rival.pos,.311))
				b.strike(q.rival,9999999.,.0,b.BARE,true)
				assert(q.rival.hp<=0)
				for v in 60:q.tick(b,DT)
			assert(q.active and not q.won)
			b.dash_cd=.0
			assert(b.step(at.direction_to(b.opening(at,4.21,.0,.43))))
			for v in 17:b.tick(DT)
			assert(b.terrain_cut.ready and b.terrain_cut.offer(b))
			for v in 6:b.tick(DT)
			assert(q.won and q.bonuses==2,"quest %s stage %d %d returned %s"%[q.proof,q.stage,b.terrain_hits,q.won])
			assert(b.kit.picked.size()==2 and b.Sets.of(b.kit.picked[1])==0)
		else:
			for v in 123:q.tick(b,DT)
			var before=q.progress
			b.p=Vector2.ZERO
			q.tick(b,DT)
			assert(q.progress==before)
			b.p=at
			b.hit_player(9,.0,b.SLAM)
			b.shield=.0
			q.tick(b,DT)
			assert(q.progress<before-.95)
			before=b.hp
			for v in 320:q.tick(b,DT)
			assert(q.won and q.reserve_hit and b.hp-before==16.)
			b.hit_player(9,.0,b.SLAM)
			assert(b.hp-before==16. and not q.reserve_hit)
			b.shield=.0
			b.hit_player(9,.0,b.SLAM)
			assert(b.hp-before<16.)
		assert(q.over and not q.active and b.itineraries==[n*2+i])
		b.p=q.spots[1-i]
		for v in 132:q.tick(b,DT)
		assert(q.selection==i and b.itineraries.size()==1)
		b.begin_section()
		assert(not b.byway.reserve_hit and b.byway.bonuses==0 and not b.byway.active)
		checked+=1
	var lost=setup(n)
	touch(lost,lost.byway.spots[1])
	lost.p=Vector2.ZERO
	for v in 869:lost.byway.tick(lost,DT)
	assert(lost.byway.over and not lost.byway.won and lost.itineraries.is_empty())

func trials():
	for i in 12:
		var b=setup(i%6)
		b.challenge(i)
		for frame in 1920:
			if b.trial<0:break
			if i in [0,2,3,4,5,6,7,8,9,11] and b.trial_targets:b.p=b.objective()
			if i==4:b.dash=.03
			if i==5 and b.trial_cast>.0 and b.trial_cast<.1:b.p=b.trial_warning+Vector2(4.,.0)
			if i==8:b.kills+=1
			if i==10 and b.trial_imminent() and b.dash_cd<=0.:assert(b.step(Vector2.RIGHT))
			if i in [1,7]:
				for foe in b.hunt:
					if foe.alive:b.strike(foe,999999.,.0)
			if i==10:b.tick(DT)
			else:b.trial_tick(DT)
		assert(b.trial<0 and b.optional==1 and b.completed==[i],"trial %d progress %.2f"%[i,b.trial_progress])
		checked+=1

func slopes():
	var b=setup(0)
	for row in [[0,-8,-5,1],[1,-6,0,2],[2,9,0,3],[3,0,-9,4],[4,-1,19,5],[5,6,6,6]]:
		b=setup(row[0])
		var spot=Vector2(row[1],row[2])
		b.p=spot
		assert(not b.world.block(spot,.342))
		var c=b.terrain_cut
		var expected=c.type_of(b.chapter,c.map.zone_at(b.chapter,spot))
		assert(expected==row[3],"wrong map material %s actual %d"%[row,expected])
		b.dash_cd=.0
		var dir=spot.direction_to(b.opening(spot,4.33,.0,.471))
		assert(b.step(dir))
		for k in 14:b.tick(DT)
		assert(c.ready>0)
		var target=b.create(b.FANG,b.p)
		target.lock=8.
		target.hp=900
		target.max_hp=900
		var power=b.energy
		assert(c.offer(b) and b.energy==power)
		assert(not c.offer(b))
		for k in 10:b.tick(DT)
		assert(target.hp<900 and b.terrain_hits==1)
		assert(not c.history.is_empty())
		checked+=1
	var chase=setup(1)
	chase.p=Vector2(-6.,.0)
	chase.step(Vector2.RIGHT)
	for f in 18:chase.tick(DT)
	var afar=chase.create(chase.ELITE,chase.opening(Vector2(-6.,0.),8.71,1.21,.69))
	afar.lock=333.
	afar.hp=8888
	assert(chase.terrain_cut.offer(chase))
	for f in 18:chase.tick(DT)
	assert(chase.terrain_cut.redirected==1 and afar.hp<8888)

func break_test():
	for chapter in 6:
		var b=setup(chapter)
		b.spawn_lord()
		var lord=b.boss
		lord.ward=.0
		b.active.append(lord)
		var left=lord.hp
		b.breach_phase=false
		b.breach_until=b.time+1.
		b.kit.learn_item(0)
		assert(b.burst(true))
		b.strike(lord,12.,.1,0,true)
		assert(not b.staggered)
		b.time+=.178
		b.strike(lord,12.,.1,0,false)
		assert(not b.staggered)
		b.p=lord.pos+Vector2(.4,.0)
		b.strike(lord,12.,.1,0,true)
		assert(b.staggered and b.pursuit_ready and b.ultimate>0.)
		assert(b.pursue() and lord.hp<left*.93 and b.pursuits==1)
		assert(not b.pursuit_ready and not b.pursue() and b.pursuits==1)
		checked+=1
	var far=setup(1)
	far.spawn_lord()
	far.boss.ward=.0
	far.breach_until=far.time+1.01
	for n in 3:
		far.strike(far.boss,11.,.0,far.BARE,true)
		far.time+=.157
	assert(not far.staggered)

func dangers():
	for i in 6:
		for n in 10:
			var b=setup((i+1)%6)
			b.travel=n*.614
			var h=b.blockade
			h.begin(b,i)
			for v in h.gaps:
				var mid=v[0].lerp(v[1],.5)
				assert(not h.danger(mid) and not b.world.block(mid,.34))
				assert(v[0].distance_to(v[1])>2.99)
			b.p=h.lines[0][0].lerp(h.lines[0][1],.5) if h.lines else h.circles[0][0]
			assert(h.danger(b.p))
			var before=b.hp
			for f in 130:h.step(b,DT)
			assert(b.hp<before and h.hurt==1)
			checked+=1

func _initialize():
	for n in range(1,6):pilgrimages(n)
	trials()
	slopes()
	break_test()
	dangers()
	assert(checked==94)
	print("PASS 94 branches, trials, return cuts, answers and safe lanes.")
	quit()
