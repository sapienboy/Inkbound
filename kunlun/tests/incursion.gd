extends SceneTree
## Known open ground, no player weapons, no helper, no randomized movement.
## Each paired replay changes exactly one action after the warning is shown.
const Battle=preload("res://scripts/combat.gd")
const Beasts=preload("res://scripts/bestiary.gd")
const Waystone=preload("res://scripts/waystone.gd")
const New=preload("res://scripts/incursion.gd")
const Patrol=preload("res://scripts/patrol.gd")
const Folio=preload("res://scripts/folio.gd")
const Cast=preload("res://scripts/yao_cast.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var cases=0

func alone():
	var b=Battle.new(world,842)
	b.mobs.clear()
	b.clearing=100.
	b.p=Vector2.ZERO
	return b

func step(b,frames:int):
	for i in frames:
		b.time+=DT
		b.shield=maxf(.0,b.shield-DT)
		b.advance_hostiles(DT)

func pages():
	assert(New.BODY.size()==18 and New.ROYAL_BODY.size()==6)
	assert(New.NAMES.size()==24 and New.ANSWER.size()==24 and New.NOTES.size()==24)
	assert(Cast.SHADOW.size()==61 and Cast.RECOVERY.size()==61)
	assert(Folio.BOOK.size()==60)
	var book=Folio.new()
	var names={}
	var total=[0,0,0]
	for id in range(1,61):
		assert(Folio.BOOK.count(id)==1 and not book.name_of(id) in names)
		names[book.name_of(id)]=id
		assert(book.answer_of(id).length()>0 and book.clue_of(id).length()>6)
		var family=book.family(id)
		assert((id in Cast.GUARDIANS)==(family==2))
		total[family]+=1
	book.free()
	assert(total==[30,18,12])

func test_body():
	for id in range(New.FIRST,New.ROYAL):
		for replay in 3:
			var b=alone()
			var from=Vector2(minf(6.92,New.BODY[id-New.FIRST][5]-.231),.0)
			var v=b.create_species(id,from)
			v.cooldown=.0
			step(b,1)
			assert(v.kind==(b.ELITE if id>=49 else b.CROW if id in New.SKY else b.FANG))
			assert(b.beast_id(v)==id and v.attack_count==1 and v.winding>.0,"cast "+str(id))
			assert(b.wild_casts or b.warnings)
			var life=10.
			for a in b.wild_casts:life=minf(life,a.delay)
			for w in b.warnings:life=minf(life,w.life)
			assert(life>=.55 and is_equal_approx(v.cast_life,life))
			if id==New.LOTUS:b.p=Vector2(.0,3.5)
			if id==New.DRAGONFLY:b.p=Vector2(.0,.71)
			step(b,floori((life-.061)*60.))
			assert(b.hp==100.,"damage during tell "+str(id))
			if replay==1:
				b.p=Vector2(.0,-10.)
				v.cooldown=5.
			elif replay==2:
				v.stun=2.
				step(b,1)
				assert(b.wild_casts.is_empty() and b.warnings.is_empty())
			step(b,64)
			assert((b.hp<100.)==(replay==0),"body "+str([id,replay,b.hp]))
			b.clear_wild()
			assert(not b.wild_casts)
			cases+=1
	for id in [New.DRAGONFLY,New.LOTUS]:
		var b=alone()
		var v=b.create_species(id,Vector2(8.,.0))
		v.cooldown=.0
		step(b,95)
		assert(v.attack_count==1 and b.hp==100.,"centre gap "+str(id))

func test_release():
	for id in [New.SHOOT,New.CARP,New.JELLY,New.YAKSHA,New.MIRROR]:
		var b=alone()
		var v=b.create_species(id,Vector2(6.,.0))
		v.cooldown=.0
		step(b,1)
		var windup=v.winding
		step(b,ceili((windup+.033)*60.))
		var flying=b.wild_casts.filter(func(a):return not a.resolved and a.committed)
		assert(flying.size()>0,"second cast "+str(id))
		var strike=flying[0]
		b.strike(v,1e6,.0)
		b.p=strike.start.lerp(strike.end,.5)
		b.shield=.0
		var health=b.hp
		assert(not strike.cancelled())
		step(b,ceili((strike.delay-strike.age+.046)*60.))
		assert(b.hp<health,"lost shot "+str(id))
		cases+=1

func king(i:int):
	var b=alone()
	b.chapter=i
	b.patrol.start(b)
	var v=b.boss
	v.pos=Vector2(6.,.0)
	v.yaw=PI
	v.ward=.0
	v.cooldown=.0
	b.shield=.0
	assert(b.boss_name==New.NAMES[18+i] and b.beast_id(v)==55+i)
	return b

# Starting 6 units west of the king, react after 12+ frames and walk at
# starting speed. One direction change or stop is allowed. Each pair of
# phases has the same exit, without a dash, shield, weapon or damage bonus.
# Entries are [direction (32nds), second direction or stop, turn, reaction].
const STEPS=[
	[[8,8,53,12],[16,16,53,12],[16,0,53,12]],
	[[4,4,53,12],[14,-1,36,13],[4,4,53,12]],
	[[4,4,53,12],[12,12,53,12],[0,24,53,12]],
	[[4,4,53,12],[8,24,36,13],[16,16,53,12]],
	[[8,24,58,13],[16,16,53,12],[8,8,53,12]],
	[[8,8,53,12],[16,-1,53,12],[12,12,53,12]]]

func walk_gap(i:int,beat:int,angry:bool):
	var b=king(i)
	b.boss_enraged=angry
	b.boss.attack_count=beat
	var path=STEPS[i][beat]
	step(b,1)
	b.boss.cooldown=6.
	for frame in 129:
		var direction=path[0] if frame<path[2] else path[1]
		var vec=Vector2.ZERO if frame<path[3] or direction==-1 else Vector2.from_angle(TAU*direction/32.)
		b.p=world.stride(b.p,vec*5.861*DT,false)
		step(b,1)
		assert(b.hp==100.,"walk gap "+str([i,beat,angry,frame]))
	cases+=1

func test_lords():
	for i in 6:
		for angry in [false,true]:
			for beat in 3:
				walk_gap(i,beat,angry)
				for escape in [false,true]:
					var b=king(i)
					var v=b.boss
					b.boss_enraged=angry
					v.attack_count=beat
					step(b,1)
					assert(v.attack_count==beat+1 and (b.wild_casts or b.warnings))
					assert(b.breach_live==(beat==0))
					var first=10.
					for a in b.wild_casts:first=minf(first,a.delay)
					for w in b.warnings:first=minf(first,w.life)
					assert(first>=.55)
					# First move of each phase can always be countered.
					if beat==0:assert(is_equal_approx(first,b.OPEN_TIME))
					v.cooldown=6.
					step(b,30)
					assert(b.hp==100.)
					if escape:
						if beat==0:b.turn_attack(1)
						else:b.p=Vector2(16.8,-11.1)
					step(b,85)
					if escape:assert(b.hp==100.,"escape "+str([i,beat,angry,b.hp]))
					else:assert(b.hp<100.,"boss harm "+str([i,beat,angry]))
					cases+=1

func test_clock():
	for i in 6:
		for expire in [false,true]:
			var b=alone()
			b.chapter=i
			b.time=b.Road.duration(i)*.55
			b.kit.boss_at=b.Road.duration(i)-4.
			b.trial_slot=2
			b.tide.slot=1
			b.trial=2
			assert(not b.patrol.ready(b))
			b.trial=-1
			b.ridge.choice=1
			assert(not b.patrol.ready(b))
			b.ridge.choice=-1
			b.byway.active=true
			assert(not b.patrol.ready(b))
			b.byway.active=false
			b.blockade.mode=1
			assert(not b.patrol.ready(b))
			b.blockade.mode=-1
			b.tide.active=.21
			assert(not b.patrol.ready(b))
			b.tide.active=.0
			var left=b.remaining
			var time=b.chap_time
			var dust=b.kit.dust
			b.patrol.tick(b,DT)
			assert(b.patrol_live and b.patrol.count==1)
			var v=b.boss
			v.ward=.0
			var other=b.create_species(5,Vector2(-4.,.0))
			b._place(other,5,b.p,1.,1.,6)
			b._place(v,b.beast_id(v),b.p,2.,1.,12)
			b.telegraph(v,b.p,2.,1.,12,b.SLAM)
			b.missiles.append({"owner_id":v.id})
			b.missiles.append({"owner_id":other.id})
			if expire:
				b.time+=Patrol.LIMIT
				b.patrol.tick(b,Patrol.LIMIT)
				assert(v.gone and b.patrol.expired==1 and b.kills==0)
				assert(b.kit.dust==dust and b.studied_mobs[b.beast_id(v)]==0)
			else:
				b.time+=1.4
				b.patrol.tick(b,1.4)
				b.strike(v,1e7,.0)
				assert(v.alive and v.ward>0. and b.boss_enraged and v.hp==floori(v.max_hp*.5))
				v.ward=.0
				b.strike(v,1e7,.0)
				assert(not v.alive and b.patrol.wins==1 and b.kings_slain==1)
				assert(b.kit.dust==dust+Patrol.REWARD and b.studied_mobs[b.beast_id(v)]==1)
			assert(is_equal_approx(b.remaining,left) and is_equal_approx(b.chap_time,time))
			assert(b.missiles.size()==1 and b.missiles[0].owner_id==other.id)
			assert(not b.warnings and b.wild_casts.size()==1 and b.wild_casts[0].owner==other)
			assert(not b.patrol.ready(b) and not b.boss and not b.boss_enraged and b.victories==0)
			assert(not b.ended and b.kit.gate<0 and b.trial_slot==2 and b.tide.slot==1)
			b.spawn_lord()
			assert(b.boss.aspect==b.Road.LORDS[i] and not b.patrol_live)
			assert(b.boss_name==b.Road.NAMES[b.act_index])
			cases+=1

func test_interrupt():
	var b=king(4)
	var v=b.boss
	v.pos=Vector2(1.,.0)
	b.guardian_attack(v,1.)
	step(b,43)
	b.turn_attack(1)
	step(b,105)
	assert(b.pursuit_ready and v.stun>0. and b.hp==100.)
	assert(v.action_time<.0 and v.cast_life==.0)
	b=king(4)
	v=b.boss
	b.guardian_attack(v,6.)
	step(b,58)
	assert(b.imminent() and b.breach_live)
	b.strike(v,1e7,.0)
	assert(b.boss_enraged and not b.wild_casts and not b.imminent())
	assert(b.step(Vector2.RIGHT) and not b.riposte)
	cases+=2

func test_edge_arrivals():
	# Face out from every border and corner. A distant enemy must be able
	# to return to the arena without materializing on top of the player.
	for stop in 8:
		var ray=Vector2.from_angle(TAU*stop/8.)
		for royal in 12:
			var b=king(royal) if royal<6 else alone()
			if royal>=6:
				b.chapter=royal-6
				b.spawn_lord()
			b.travel=ray.angle()
			b.p=ray*((world.LIMIT-.6)/maxf(absf(ray.x),absf(ray.y)))
			var v=b.boss
			v.ward=.0
			v.pos=b.p-ray*20.
			step(b,1)
			assert(maxf(absf(v.pos.x),absf(v.pos.y))+v.radius<=world.LIMIT+.0001,"outside return "+str(v.pos))
			assert(not world.block(v.pos,v.radius) and b.p.distance_to(v.pos)>7. and b.p.distance_to(v.pos)<16.)
			assert(v.touch_after>b.time and v.cooldown>1. and b.hp==100.)
			cases+=1

func test_charge():
	var b=king(4)
	var v=b.boss
	b.p=Vector2(-28.,26.)
	v.pos=Vector2(-42.,26.)
	v.attack_count=2
	b.guardian_attack(v,14.)
	var tip=b.warnings[0].p
	for j in 68:
		b.time+=DT
		b.move_player(DT,Vector2.RIGHT if j<42 else Vector2.DOWN)
		var before=v.pos
		b.advance_hostiles(DT)
		assert(v.pos.distance_to(before)<.62,"charge reversed during warning")
	assert(v.pos.distance_to(tip)<.25 and b.got_hit[b.RUSH]==0)
	cases+=1

func test_bearing():
	for id in [37,38,39,42,45,51,53,56,59]:
		for run in [Vector2.RIGHT,Vector2.UP]:
			var b=king(id-55) if id>=55 else alone()
			b.momentum=run*5.861
			var v=b.boss if id>=55 else b.create_species(id,Vector2(3.5,.0))
			if id>=55:v.attack_count=1 if id==56 else 2
			v.pos=Vector2(3.5,.0)
			v.cooldown=.0
			b.warn_attacks(v,3.5)
			assert(b.warnings or b.wild_casts)
			var aim=(b.warnings[0].p-v.pos).angle() if b.warnings else b.wild_casts[1 if id==37 else 0].heading
			assert(absf(angle_difference(aim,v.yaw))<.0001,"angle "+str(id))
			cases+=1

func test_reflections():
	for whisk in [true,false]:
		var b=king(1)
		var v=b.boss
		b.boss_enraged=true
		v.pos=Vector2(5.,.0)
		v.delta=25.
		v.hp=1
		b.active.append(v)
		for j in 7:
			var outside=j in [0,4]
			var point=Vector2(-7.-j,.0) if outside else Vector2(1.4+j*.11,.0)
			b.missiles.append({"owner_id":v.id+int(outside),"p":point,"angle":PI,"vec":Vector2.LEFT*11.})
		if whisk:
			for t in 3:b.kit.learn_item(b.Vault.WHISK)
			var q=b.vault.reserve(b.Vault.WHISK,3,true,b.p,Vector2.RIGHT,1.,3.,.0,.31)
			q.charge=PI
			assert(b.vault.resolve(b,q,DT))
		else:b.repel_missiles(true)
		assert(not v.alive and b.missiles.size()==2 and b.patrol.wins==1)
		assert(b.missiles[0].p.x==-7. and b.missiles[1].p.x==-11.)
		assert(b.victories==0 and b.kit.gate<0)
		cases+=1

func test_phase_opening():
	for chapter in 6:
		for patrol_king in [false,true]:
			var b=king(chapter) if patrol_king else alone()
			if not patrol_king:
				b.chapter=chapter
				b.spawn_lord()
				b.boss.pos=Vector2(5.,.0)
				b.boss.ward=.0
			var v=b.boss
			b.strike(v,1e7,.0)
			assert(v.ward>0. and b.boss_enraged)
			step(b,24)
			assert(not v.attack_count and not b.warnings and not b.wild_casts)
			step(b,24)
			assert(v.attack_count==1 and b.breach_live and not v.ward,"phase "+str([chapter,patrol_king]))
			b.turn_attack(0)
			v.hp=1
			assert(b.pursuit_ready and b.pursue() and not v.alive)
			if patrol_king:assert("灵砂 +" in b.message and b.patrol.wins==1)
			else:assert(b.victories==1)
			cases+=1

func test_save():
	var b=king(0)
	for tries in 2:
		b.boss.ward=.0
		b.strike(b.boss,1e7,.0)
	b.spawn_lord()
	for tries in 2:
		b.boss.ward=.0
		b.strike(b.boss,1e7,.0)
	assert(b.boon(0))
	var data=Waystone.snapshot(b)
	assert(not data.is_empty())
	var old=Waystone.restore(world,data)
	assert(old!=null and old.patrol.wins==1 and not old.patrol.met and old.victories==1)
	assert(old.studied_mobs[55]==1 and old.patrol.count==1)
	data.patrol=[1,2]
	assert(Waystone.restore(world,data)==null)
	data.erase("patrol")
	assert(Waystone.restore(world,data).patrol.wins==0)
	data.battle.first_seen.append(61)
	assert(Waystone.restore(world,data)==null)

func _initialize():
	pages()
	test_body()
	test_release()
	test_lords()
	test_clock()
	test_bearing()
	test_charge()
	test_edge_arrivals()
	test_interrupt()
	test_reflections()
	test_phase_opening()
	test_save()
	print("PASS ",cases," fixed replays, 60 portraits, 18 bodies, 6 patrols, gate and clock")
	quit()
