extends SceneTree
## Match the first minutes, then separate difficulty from automation, damage,
## item growth, side quests and the original gate transition.
const Game=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Gate=preload("res://scripts/waystone.gd")
const DT=1./60.
var world=Land.new()

func sample(hard:bool=true):
	var b=Game.new(world,402)
	b.tempest=hard
	b.mobs.clear()
	b.time=740.
	b.kit.boss_at=940.
	b.origin_time=640.
	b.chapter=3
	b.trial_slot=2
	b.clearing=.0
	b.next_pair=.0
	b.p=Vector2.ZERO
	return b

func forces():
	var easy=sample(false)
	var hard=sample()
	for b in [easy,hard]:
		b.flanks()
		var v=b.create_species(52,Vector2(7.,.0))
		b.tempest_plan.join(b,v)
		b.time+=.96
		b.tempest_plan.tick(b)
		assert(b.mobs.size()==2)
		b.time+=.25
		b.tempest_plan.tick(b)
		assert(b.tempest_plan.ally<0)
	assert(hard.next_pair<easy.next_pair)
	assert(hard.mobs.size()==3 and easy.mobs.size()==2 and hard.tempest_plan.paired==1)
	var guard=hard.mobs[-1]
	assert(guard.champion and guard.kind==hard.ELITE and guard.species!=52)
	assert(guard.touch_after>hard.time and not world.block(guard.pos,guard.radius))
	assert(is_equal_approx(easy.power,hard.power) and easy.max_hp==hard.max_hp)
	assert(easy.mobs[1].hp==hard.mobs[1].hp)
	for condition in 5:
		var b=sample()
		var v=b.create_species(52,Vector2(7.,.0))
		b.tempest_plan.join(b,v)
		assert(b.tempest_plan.ally>=0)
		match condition:
			0:b.trial=0
			1:b.byway.active=true
			2:b.ridge.choice=2
			3:b.blockade.mode=2
			4:b.spawn_lord()
		b.time+=1.3
		b.tempest_plan.tick(b)
		assert(b.tempest_plan.ally<0 and b.tempest_plan.paired==0)

func dodge_thunder():
	for avoid in [false,true]:
		var b=sample()
		var v=b.create_species(52,Vector2(8.,.0))
		b.active.append(v)
		b.momentum=Vector2.RIGHT*5.861
		b.tempest_plan.lightning(b,v)
		var near=b.wild_casts[0]
		var far=b.wild_casts[1]
		assert(near.committed and far.committed and far.delay-near.delay>.57)
		assert(far.start.x>near.start.x+4.)
		b.strike(v,1e7,.0)
		b.clearing=100.
		b.shield=.0
		for i in 107:
			b.time+=DT
			# A straight dash evades the first mark. The second has been
			# visible since that first frame. A turn clears both.
			if i==44:b.step(Vector2.RIGHT)
			b.move_player(DT,Vector2.UP if avoid and i>57 else Vector2.RIGHT)
			b.advance_hostiles(DT)
		assert((b.hp==100.)==avoid,"second mark "+str([avoid,b.hp,b.p,far.start]))

func paired_casts():
	for chapter in 6:
		for active in [false,true]:
			for phase in [false,true]:
				var b=sample(active)
				b.chapter=chapter
				b.spawn_lord()
				var v=b.boss
				v.ward=.0
				b.boss_enraged=phase
				v.pos=Vector2(5.27,.0)
				v.attack_count=1
				b.momentum=Vector2(.0,4.)
				b.guardian_attack(v,5.27)
				assert(v.attack_count==2)
				var shapes=b.wild_casts.filter(func(a):return a.shape==55+chapter)
				assert((not shapes.is_empty())==(phase and active))
				assert(b.tempest_plan.echoed==int(phase and active))
				for a in shapes:
					assert(a.owner==v and a.delay>=1.319 and a.delay<v.cooldown)
					assert(a.damage>0 and a.angry and not a.resolved)
				b.transition()
				b.boss=null
				b.spawn_lord()
				b.boss_enraged=true
				b.boss.ward=.0
				b.guardian_attack(b.boss,8.51)
				assert(b.breach_live)
				b.turn_attack(0)
				assert(b.staggered and b.pursuit_ready)
				b.transition()
				assert(not b.wild_casts and not b.warnings and b.tempest_plan.ally<0)

func saves():
	var b=Game.new(world,99)
	b.tempest=true
	b.spawn_lord()
	for phase in 2:
		b.boss.ward=.0
		b.strike(b.boss,1e7,.0)
	assert(b.boon(1) and b.tempest)
	var snap=Gate.snapshot(b)
	assert(snap.tempest and Gate.restore(world,snap).tempest)
	snap.tempest="yes"
	assert(Gate.restore(world,snap)==null)
	snap.erase("tempest")
	assert(not Gate.restore(world,snap).tempest)

func _initialize():
	forces()
	dodge_thunder()
	paired_casts()
	saves()
	print("PASS tempest pairs, six local echoes, break, area guards and resume")
	quit()
