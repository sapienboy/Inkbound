extends SceneTree
## Deterministic controls for the display, drop, draft and damage paths.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Save=preload("res://scripts/waystone.gd")
const Gear=preload("res://scripts/loadout.gd")
const Road=preload("res://scripts/campaign.gd")
const DT=1./60.
var world=Land.new()

func field():
	var b=Battle.new(world,131)
	b.transition()
	b.p=Vector2.ZERO
	b.next_pack=9000.
	b.next_wave=9100.
	b.next_elite=9110.
	b.event_seen=true
	b.kit.boss_at=6666.
	return b

func health():
	var b=field()
	var k=b.kit
	assert(b.max_hp==100 and k.stat.heal==0.)
	b.hp=37.
	for i in 2400:b.tick(DT)
	assert(b.hp==37. and not b.medicine_left)
	var elite=b.create(b.ELITE,Vector2.RIGHT*2.)
	b.strike(elite,999999.,.0)
	assert(b.hp==37. and b.elite_kills==1)
	assert(k.need==Gear.xp_for(1))
	k.add_xp(k.need-k.xp,100.)
	k.add_xp(k.need,100.)
	assert(k.grade==3)
	k.xp=k.need-1
	var enemy=b.create(b.FANG,Vector2.RIGHT*3.)
	b.strike(enemy,1000.,.0)
	assert(k.grade==4 and b.max_hp==104 and b.hp==41. and k.dust==4)
	b.hp=77.
	k.stat.guard=.27
	b.shield=.0
	b.hit_player(30,.0,b.CLAW)
	assert(b.hp==77.-roundi(30.*Road.damage_scale(b.time)*.73))
	k.stat.guard=.94
	assert(b.defense==.621)
	k.stat.guard=.0
	k.stat.still=.2
	k.still_time=4.
	assert(b.defense==.2)
	k.stat.heal=.25
	b.time=b.wounds_at+5.8
	var last=b.hp
	b.move_player(DT,Vector2.ZERO)
	assert(b.hp==last)
	b.time+=1.
	for i in 240:b.move_player(DT,Vector2.ZERO)
	assert(absf(b.hp-last-1.)<.0001)
	b.hp=float(b.max_hp)-.25
	assert(is_equal_approx(b.heal(18.),.25) and b.hp==104.)
	k.stat.risk=.4
	b.hp=41.
	assert(is_equal_approx(b.power,k.stat.power+.4))
	k.boons=[5]
	b.hp=1.
	b.shield=.0
	b.hit_player(20,.0,b.SLAM)
	assert(b.hp==b.max_hp and b.reborn)
	assert(Gear.life_at(100)==200 and Gear.life_at(111)==200)

func medicine():
	var b=field()
	var v=b.create(b.FANG,Vector2(3.,4.))
	var formation=b.rng.state
	var draws=b.kit.roll.state
	var typical=0
	for kind in 3:
		var n=0
		v.kind=kind
		for j in 50000:
			b.time+=24.
			b.medicine_left=.0
			b.maybe_drop_herb(v)
			if b.medicine_left>0.:n+=1
		assert(absf(n/50000.-b.HERB_CHANCE[kind])<.004)
		print("Herb samples ",kind," ",n," / 50000")
		typical+=n
	assert(formation==b.rng.state and b.kit.roll.state==draws)
	b=field()
	b.hp=62.
	b.time=3.
	for j in 4000:
		var enemy=b.create(b.FANG,Vector2(2.,3.))
		b.strike(enemy,500.,.0)
		if b.medicine_left>0.:break
	assert(b.medicine_left>0. and b.herb_spot==Vector2(2.,3.))
	b.field_supplies(.44)
	assert(not b.foraged)
	b.p=b.herb_spot
	b.hp=float(b.max_hp)
	b.field_supplies(.41)
	assert(not b.foraged)
	b.hp-=16.
	b.field_supplies(.12)
	assert(b.foraged==1 and b.hp==b.max_hp-4. and not b.medicine_left)
	b.field_supplies(.3)
	assert(b.hp==b.max_hp-4.)
	assert(typical>0)

func boxes():
	var b=field()
	var k=b.kit
	b.chests.append({"p":b.p,"age":.36,"first":true,"moving":true})
	b.tick_loot(DT)
	assert(k.boxes==1 and k.picked.is_empty() and k.draw_items())
	var old=k.reserve.duplicate()
	assert(k.refresh() and k.reserve.size()==3 and k.dust==2)
	for id in k.reserve:assert(id not in old)
	var first=k.reserve[1]
	assert(k.take(1)==first)
	assert(not k.refresh() and k.boxes==0 and k.dust==2)
	k.found()
	k.draw_items()
	var offer=k.reserve.duplicate()
	assert(not k.can_refine(-1) and k.can_refine(first))
	assert(k.refine((first+1)%Gear.BARE)==-1 and k.dust==2 and k.boxes==1 and k.reserve==offer)
	assert(k.refine(first)==first and k.level[first]==2 and not k.dust and not k.boxes and k.reserve.is_empty())
	for j in 4:k.found()
	assert(k.draw_items())
	var rng=k.roll.state
	assert(not k.refresh() and k.roll.state==rng)
	k.dust=8
	for i in 3:
		assert(k.draw_items())
		assert(b.claim(first,true)==first)
	assert(k.level[first]==5 and k.boxes==1 and k.dust==2)
	assert(not k.learn_item(first) and not k.can_refine(first))
	assert(k.draw_items() and first not in k.reserve)
	b.kit.grade=12
	b.hp=109.
	b.chapter=1
	b.victories=1
	b.fastest=21.
	k.boons=[0]
	b.origin_time=b.time
	var stored=Save.snapshot(b)
	var resumed=Save.restore(world,stored)
	assert(resumed and resumed.kit.dust==2 and resumed.kit.level==k.level and resumed.hp==109.)
	assert(resumed.drops.state==b.drops.state and resumed.kit.reserve==k.reserve)
	assert(resumed.kit.refresh() and k.refresh() and resumed.kit.reserve==k.reserve)
	var bad=stored.duplicate(true)
	bad.forge.dust=-1
	assert(not Save.restore(world,bad))
	bad=stored.duplicate(true)
	bad.kit.level[first]=6
	assert(not Save.restore(world,bad))
	bad=stored.duplicate(true)
	bad.kit.reserve[0]=bad.kit.reserve[1]
	assert(not Save.restore(world,bad))
	bad=stored.duplicate(true)
	bad.kit.boxes=Gear.BARE*Gear.MAX_TIER+1
	assert(not Save.restore(world,bad))
	var legacy=stored.duplicate(true)
	legacy.erase("forge")
	legacy.erase("ridge")
	legacy.kit.level[first]=3
	legacy.kit.taken-=2
	legacy.battle.hp=85.
	legacy.kit.visits=[3]
	legacy.kit.stat.heal=1.
	resumed=Save.restore(world,legacy)
	assert(resumed and resumed.kit.level[first]==3 and resumed.kit.stat.heal==.25)
	assert(resumed.hp==97. and resumed.kit.dust==6)
	var all=Gear.new(4)
	for i in Gear.BARE:
		for tier in (4 if i<3 else 5):all.learn_item(i)
	all.found()
	assert(all.draw_items() and all.reserve.size()==3)
	assert(not all.can_refresh() and not all.refresh() and all.dust==3)

func combo():
	var levels=[]
	for id in Gear.BARE:
		assert(id in Gear.Sets.SETS[Gear.Sets.of(id)])
		var b=field()
		var k=b.kit
		var target=b.create(b.FANG,Vector2.RIGHT*3.)
		target.delta=9.
		target.hp=100000
		target.max_hp=target.hp
		b.active.append(target)
		k.learn_item(id)
		var cd=b.relic_period(id)
		var hits=[]
		var group=Gear.Sets.SETS[Gear.Sets.of(id)].duplicate()
		group.erase(id)
		for n in 3:
			if n>0:k.learn_item(group[n-1])
			b.time+=.5
			var old=target.hp
			b.strike(target,1000.,.0,id)
			hits.append(old-target.hp)
		assert(hits==[680,898,1095] and k.links(id)==3,"Relic %d hits %s"%[id,str(hits)])
		for i in 3:k.learn_item(id)
		assert(is_equal_approx(b.relic_period(id),cd*.8))
		k.learn_item(id)
		b.counts[id]=3
		b.strike_relic_extra(id,target.pos)
		assert(not b.pair_casts)
		b.counts[id]=4
		b.strike_relic_extra(id,target.pos)
		assert(b.pair_casts==1 and b.pair_caption==Gear.Sets.NAMES[Gear.Sets.of(id)])
		levels=hits
	print(Gear.BARE," matched hits, first tier alone, pair, trio ",levels)

func pressure():
	var steepest=.0
	for i in range(0,1800):
		assert(Road.speed_scale(i+1)>Road.speed_scale(i))
		assert(Road.damage_scale(i+1)>Road.damage_scale(i))
		assert(Road.damage_scale(i+1)-Road.damage_scale(i)<.001)
		assert(Road.aggression(i+1)>Road.aggression(i))
	for chapter in 6:
		var prev=Road.flow(chapter,.0)
		for i in range(1,roundi(60.*Road.duration(chapter))):
			var next=Road.flow(chapter,i/60.)
			steepest=maxf(steepest,absf(next-prev))
			prev=next
	assert(steepest<.001)
	print("Largest change in formation intensity per tick ",steepest)

func _initialize():
	health()
	medicine()
	boxes()
	combo()
	pressure()
	print("PASS progression, voluntary draft, rarity, loadout, levels, stats and smooth pressure")
	quit()
