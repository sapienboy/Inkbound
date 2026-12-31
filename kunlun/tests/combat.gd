extends SceneTree
## Isolated simulation fixtures deliberately supply items and targets.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const STEP=1./60.
var world=Land.new()
func dummy():
	var b=Battle.new(world,312)
	b.next_pack=100.
	b.next_elite=100.
	b.next_wave=100.
	b.mobs.clear()
	b.arc_cd=20.
	b.energy=100.
	b.event_seen=true
	b.kit.boss_at=600.
	b.hp=64.
	return b
func targets(b):
	for j in 38:
		var pos=Vector2.from_angle(j*2.4)*(1.726+(j%7)*1.013)
		var v=b.create(b.FANG,pos)
		v.lock=116.
		v.hp=500000
		v.max_hp=v.hp
		v.radius=.497
	b.advance_hostiles(STEP)
func attack(id:int,level:int):
	var b=dummy()
	for i in level:assert(b.kit.learn_item(id))
	targets(b)
	for f in 251:b.tick(STEP)
	assert(b.counts[id]>0 and b.total_damage[id]>0,"no normal damage %d tier %d"%[id,level])
	var normal=b.total_damage[id]
	b.reloads[id]=999.
	b.fire.clear()
	b.paths.clear()
	b.runes.clear()
	b.circles.clear()
	b.swords.clear()
	b.queued.clear()
	assert(b.burst(true))
	assert(b.energy==60. and b.ultimate_id==id)
	assert(not b.burst(true) and b.energy==60.)
	for f in 230:b.tick(STEP)
	assert(b.bursts[id]==1 and b.total_damage[id]>normal,"missing ult %d"%id)
	assert(b.counts[id]>0)
	if level==3:print("T3 ",id," normal ",normal," ult ",b.total_damage[id]-normal)
func all_together():
	var b=dummy()
	targets(b)
	for id in b.BARE:assert(b.kit.learn_item(id))
	assert(b.kit.lead(16))
	var order=b.kit.order()
	assert(order.slice(0,4)==[16,17,18,19] and order.size()==b.BARE)
	assert(b.burst() and b.energy==0.)
	b.kit.cycle(1)
	var order_seen=[]
	for f in 884:
		if b.ultimate>0. and not b.ultimate_id in order_seen:order_seen.append(b.ultimate_id)
		if f==31:
			b.kit.pending=1
			assert(b.step(Vector2.RIGHT))
		if f==100:
			assert(b.ultimate>0.)
			b.kit.pending=0
		b.tick(STEP)
	assert(order_seen==order and b.ultimate<=0.,"unfinished chorus "+str(order_seen))
	assert(b.bursts.slice(0,b.BARE).min()==1 and b.bursts.slice(0,b.BARE).max()==1)
	assert(b.counts.slice(0,b.BARE).min()>0)
	assert(b.total_damage.slice(0,b.BARE).min()>0)
	print("Together ",b.bursts," damage ",b.total_damage)
	var c=dummy()
	c.kit.learn_item(8)
	c.kit.learn_item(4)
	c.kit.boons=[1,3]
	assert(c.kit.order()==[8,4,8] and c.kit.cost==25)
	c.energy=24.
	assert(not c.burst(true) and c.energy==24.)
	c.energy=25.
	assert(c.burst(true) and c.energy==.0)
	for j in 110:c.tick(STEP)
	c.energy=100.
	assert(c.burst())
	for j in 262:c.tick(STEP)
	assert(c.bursts[8]==3 and c.bursts[4]==1)
func styles():
	for i in 4:
		var b=dummy()
		b.arc_cd=.0
		b.set_form(i+1)
		targets(b)
		for j in 164:b.tick(STEP)
		assert(b.attacks[i]>1 and b.total_damage[b.BARE]>0)
		for q in 4:
			if i!=q:assert(b.attacks[q]==0)
	print("Manual techniques and automatic chains PASS")
func support():
	var b=dummy()
	targets(b)
	b.kit.learn_item(13)
	b.relic_cast(13,true)
	var before=b.total_damage[13]
	b.strike(b.linked[0],50.,.1)
	assert(b.total_damage[13]>before and b.thread_echoes>=5)
	b.kit.learn_item(16)
	b.relic_cast(16,true)
	var hp=b.hp
	b.missiles.append({"p":Vector2(3.44,0.),"vec":Vector2(-11.,.0),"z":1.5,"angle":PI,"age":.0,"damage":6})
	b.resolve_threats(STEP)
	assert(b.reflected==1 and b.missiles.is_empty() and b.hp==hp)
	b.kit.learn_item(12)
	# Isolate the cast from an independently triggered ordinary lotus.
	b.known=b.kit.picked.size()
	b.reloads[12]=200.
	b.relic_cast(12,true)
	for i in 72:b.tick(STEP)
	assert(b.lotus_health==4. and b.hp==hp+4.)
	var chain=dummy()
	targets(chain)
	chain.kit.learn_item(12)
	chain.known=1
	chain.reloads[12]=200.
	chain.in_volley=true
	chain.relic_cast(12,true)
	chain.in_volley=false
	for i in 72:chain.tick(STEP)
	assert(chain.lotus_health==2.)
	var miss=dummy()
	miss.kit.learn_item(12)
	miss.relic_cast(12,true)
	for i in 72:miss.tick(STEP)
	assert(miss.lotus_health==0. and miss.hp==64.)
	print("Echo, parry, lotus healing PASS")
func _initialize():
	for level in [1,2,3,4,5]:
		for id in range(18):attack(id,level)
	all_together()
	styles()
	support()
	print("PASS 18 normal and 18 ultimate attacks × 5 grades + all 54 together")
	quit()
