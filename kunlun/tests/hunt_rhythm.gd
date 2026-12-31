extends SceneTree
## Controlled formations use only ordinary FANG/CROW bodies. No elite, boss,
## free damage or superior equipment is placed in the collision checks.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/loadout.gd")
const Waystone=preload("res://scripts/waystone.gd")
const Road=preload("res://scripts/campaign.gd")
const DT=1./60.
var world=Land.new()

func field():
	var b=Battle.new(world,312)
	b.transition()
	b.p=Vector2.ZERO
	b.time=35.
	b.clearing=.0
	b.arc_cd=123.
	b.next_pack=600.
	b.next_wave=600.
	b.next_elite=600.
	b.kit.boss_at=600.
	b.energy=.0
	b.event_seen=true
	b.wave_id=1
	b.travel=.0
	return b

func pack_trial(style:int,reaction:int):
	var b=field()
	var pack=b.pack
	var count=pack.start(b,style,4)
	assert(count>=2 and b.warnings.size()==count)
	if style in [pack.GATE,pack.RELAY]:
		assert(pack.mode==style and count==3)
		if style==pack.GATE:
			for i in 2:
				var lane=b.warnings[i]
				assert(lane.kind==b.BITE and absf(lane.p.y)>2.4 and lane.p.y*lane.start.y>0.)
			assert(b.warnings[2].kind==b.FEATHER and b.warnings[2].number==1)
		else:
			for i in 2:assert(b.warnings[i+1].life-b.warnings[i].life>.22)
	var routes=[]
	for w in b.warnings:
		assert(w.owner.kind<b.ELITE and w.owner.species==0)
		assert(w.life>=.58)
		routes.append([w,w.p])
		if reaction==2:w.owner.stun=3.
		if reaction==3:b.strike(w.owner,30000.,.0,b.BARE,true)
	var pressed=false
	for j in 121:
		if reaction==1 and not pressed and b.pack.opportunity>=0:
			var dir=Vector2.UP if style==pack.LANES else Vector2.RIGHT
			assert(b.step(dir))
			pressed=true
		b.tick(DT)
		for pair in routes:assert(pair[0].p==pair[1])
	if reaction==0:
		assert(b.hp<100. and (b.got_hit[b.BITE]+b.got_hit[b.FEATHER])>0,"idle formation "+str(style))
	elif reaction==1:
		assert(pressed and pack.counters==1 and pack.cuts>0 and b.hp==100.,"counter "+str(style))
		assert(b.ripostes==1 and b.pack.last_broken==1)
		assert(b.events.all(func(x):return x.age<=x.life))
	elif reaction>=2:assert(b.hp==100. and not b.missiles and not b.warnings)
	return [roundi(100.-b.hp),pack.counters,pack.cuts]

func leave_the_lane():
	# Walking is sufficient. First wait in the gap while the wolves
	# cross, then sidestep the single feather. No parry and no shield.
	var b=field()
	assert(b.pack.start(b,b.pack.GATE,3)==3)
	for frame in 122:
		b.tick(DT,Vector2.ZERO if frame<69 else Vector2.UP)
	assert(b.hp==100. and not b.ripostes and b.pack.sent==3 and absf(b.p.y)>2.)
	b=field()
	assert(b.pack.start(b,b.pack.RELAY,3)==3)
	for frame in 121:b.tick(DT,Vector2(-1.,1.).normalized())
	assert(b.hp==100. and not b.ripostes and b.pack.sent==3)
	b=field()
	assert(b.pack.start(b,b.pack.GATE,2)==2 and b.pack.mode==b.pack.PINCER)

func reward():
	var b=field()
	var k=b.kit
	var initial=k.dust
	for i in 3:
		b.transition()
		b.dash_cd=.0
		b.wave_id=i+1
		assert(b.pack.start(b,b.pack.PINCER,2)==2)
		for frame in 60:
			b.tick(DT)
			if b.pack.opportunity>=0:break
		assert(b.pack.opportunity==i+1,"wave %d, opportunities %d, warnings %d"%[i+1,b.pack.opportunity,b.warnings.size()])
		assert(b.step(Vector2.RIGHT))
		for frame in 18:b.tick(DT)
		assert(b.pack.counters==i+1 and k.dust==initial+int(i==2))
		b.p=Vector2.ZERO
		b.momentum=Vector2.ZERO
	b.victories=1
	b.fastest=9.
	b.kit.gate=0
	assert(b.boon(1))
	var save=Waystone.snapshot(b)
	var next=Waystone.restore(world,save)
	assert(next and next.pack.counters==3 and next.kit.dust==initial+1)
	var bad=save.duplicate(true)
	bad.hunt_counters=bad.battle.wave_id+1
	assert(Waystone.restore(world,bad)==null)
	b.p=world.free_point(Vector2(117.,61.),.79)
	var at=b.opening(b.p,7.,1.2,.35)
	assert(at.distance_to(b.p)<8. and at.x>90.)

func progression():
	var grade=Gear.new(7)
	assert(grade.need==112 and grade.rank==1)
	var marks=[]
	var previous=1
	for i in 105:
		grade.add_xp(grade.need,0.)
		if grade.rank>previous:
			previous=grade.rank
			marks.append(grade.grade)
		assert(grade.mastery<=6 and grade.mastery>=1)
		assert(grade.next_level()>grade.grade)
	assert(marks==Gear.THRESHOLDS.slice(1))
	assert(grade.rank==15 and grade.extra_realms()>=2 and grade.pending==Gear.MILESTONES.size())
	var realm=field()
	var k=realm.kit
	k.learn_item(0)
	k.learn_item(2)
	k.rank=6
	var cd=realm.relic_period(0)
	var period=realm.joint_period(2)
	k.rank=7
	assert(is_equal_approx(realm.relic_period(0),cd*.85))
	k.lead(2)
	assert(is_equal_approx(realm.relic_period(0),cd))
	k.rank=11
	assert(is_equal_approx(realm.joint_period(2),period*.8))
	k.rank=9
	realm.pack.opportunity=-1
	realm.energy=.0
	var q=realm.create(realm.FANG,Vector2.RIGHT*3.)
	q.hp=55000
	q.lock=200.
	realm.advance_hostiles(DT)
	realm.attacks[0]=6
	realm.realm_technique(.0,true)
	assert(realm.energy==2. and realm.swords.size()==1)
	realm.riposte=true
	realm.dash_angle=.0
	realm.dash=DT*.4
	realm.move_player(DT,Vector2.RIGHT)
	assert(realm.queued.filter(func(x):return x.name=="bolt").size()==3)
	assert(realm.queued.any(func(x):return x.name=="ghost"))
	var count=realm.pair_casts
	for i in 4:
		k.learn_item(0)
		k.learn_item(2)
	for id in [0,2]:
		realm.counts[id]=4
		realm.strike_relic_extra(id,q.pos)
	assert(realm.pair_casts==count+1)
	realm.time+=realm.ECHO_GAP
	realm.counts[2]=8
	realm.strike_relic_extra(2,q.pos)
	assert(realm.pair_casts==count+2)

func boxes():
	assert(Road.next_drop(2.)==0 and Road.next_drop(600.)<=18)
	for i in 55:
		assert(Road.next_drop(Road.chest_time(i)-.1)==i)
		assert(Road.next_drop(Road.chest_time(i)+.01)==i+1)
	var first_full=INF
	# Even a collector always picking fresh items is not done in ten
	# minutes. This exercise measures draft supply, not campaign survival.
	for seed_number in 32:
		var k=Gear.new(seed_number)
		var index=0
		for j in range(1,8):k.reach(j,false)
		for j in 2:k.found()
		while index<Road.next_drop(600.):
			k.found()
			index+=1
		while k.boxes:
			assert(k.draw_items() and k.reserve.size()==3)
			var pick=k.reserve.filter(func(id):return k.level[id]==0)
			assert(pick and k.take(k.reserve.find(pick[0]))>=0)
		assert(k.picked.size()<27)
		for j in 3:k.found()
		while k.picked.size()<Gear.BARE:
			if not k.boxes:
				k.found()
				index+=1
			assert(k.draw_items())
			var pick=k.reserve.filter(func(id):return k.level[id]==0)
			assert(pick and k.take(k.reserve.find(pick[0]))>=0)
		first_full=minf(first_full,Road.chest_time(index-1))
	assert(first_full>1120.)
	print("Fast draft with every landmark, earliest complete set ",first_full)

func migration():
	var b=field()
	b.victories=1
	b.fastest=9.
	b.kit.gate=0
	b.boon(0)
	var k=b.kit
	k.grade=75
	k.rank=k.rank_at(k.grade)
	k.need=Gear.xp_for(k.grade)
	k.xp=30
	k.pending=2
	k.found()
	k.draw_items()
	k.draw_insight()
	var original=Waystone.snapshot(b)
	var next=Waystone.restore(world,original)
	assert(next.kit.rank==k.rank and next.kit.need==k.need and next.kit.xp==30)
	assert(next.kit.pending==2 and next.kit.insight==k.insight and next.kit.reserve==k.reserve)
	var legacy=original.duplicate(true)
	legacy.erase("cultivation")
	legacy.erase("hunt_counters")
	legacy.kit.need=1000
	legacy.kit.xp=700
	legacy.battle.loot_index=81
	var old=Waystone.restore(world,legacy)
	assert(old and old.loot_index==Road.next_drop(b.time) and old.kit.rank==k.rank)
	assert(absf(float(old.kit.xp)/old.kit.need-.7)<.001 and old.kit.reserve==k.reserve)
	assert(legacy.battle.loot_index==81 and legacy.kit.need==1000)
	legacy.kit.insight.append(legacy.kit.insight[0])
	assert(not Waystone.restore(world,legacy))

func reflected_finish(whisk:bool):
	var b=field()
	b.spawn_lord()
	b.boss_enraged=true
	var v=b.boss
	v.ward=.0
	v.hp=1
	v.pos=Vector2(5.,0.)
	v.delta=25.
	b.active.append(v)
	for i in 5:b.missiles.append({"p":Vector2(1.4+i*.11,0.),"angle":PI,"vec":Vector2.LEFT*11.})
	if whisk:
		for t in 3:b.kit.learn_item(b.Vault.WHISK)
		var q=b.vault.reserve(b.Vault.WHISK,3,true,b.p,Vector2.RIGHT,1.,3.,.0,.31)
		q.charge=PI
		assert(b.vault.resolve(b,q,DT))
	else:b.repel_missiles(true)
	assert(not v.alive and b.missiles.is_empty() and b.victories==1 and b.kit.gate==0)

func sword_credit():
	var totals=[]
	for tier in [0,1,5]:
		var b=field()
		for j in tier:assert(b.kit.learn_item(4))
		var foe=b.create(b.FANG,Vector2(3.,0.))
		foe.hp=4000
		foe.lock=10.
		b.active.append(foe)
		b.swing={"a":.0,"mode":1,"big":true,"side":1,"foe":foe}
		b.technique()
		totals.append(b.total_damage[b.BARE])
		assert(b.total_damage[4]==0 and (b.fire.size()>0)==(tier>0))
	assert(totals[0]>0 and totals.min()==totals.max())

func exact_charge():
	var b=field()
	var wolf=b.create(b.FANG,Vector2(6.,3.))
	var end=Vector2(1.,2.)
	b.telegraph(wolf,end,.686,.5,10,b.BITE)
	var route=b.warnings[0].p
	b.resolve_threats(.51)
	assert(wolf.leap>.0 and is_equal_approx(wolf.bite_reach,1.046))
	for i in 27:b.move_one(wolf,DT)
	assert(wolf.pos.distance_to(route)<.003 and not wolf.leap)

func _initialize():
	sword_credit()
	exact_charge()
	reflected_finish(false)
	reflected_finish(true)
	var pack=field().pack
	assert(pack.GATE in pack.ORDER[2] and pack.RELAY in pack.ORDER[4])
	for i in pack.NAMES.size():
		var outcomes=[]
		for n in 4:outcomes.append(pack_trial(i,n))
		print("Ordinary formation ",i," still / counter / stun / defeat ",outcomes)
	leave_the_lane()
	reward()
	progression()
	boxes()
	migration()
	print("PASS hunting patterns, counter windows, realm gifts, paced loot and checkpoint upgrades")
	quit()
