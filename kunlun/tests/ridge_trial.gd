extends SceneTree
## Focused fixtures for choice, danger geometry, withdrawal, actual pickups
## and carried powers. Separate from the no-duel full campaign simulation.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Check=preload("res://scripts/waystone.gd")
const DT=1./60.
var world=Land.new()

func setup(i:int):
	var b=Battle.new(world,717+i)
	b.transition()
	b.p=world.SHRINES[i]+Vector2(-2.4,-.7)
	b.time=22.
	b.kit.boss_at=222.
	b.next_elite=426.
	b.next_wave=449.
	b.next_pack=99.
	b.event_seen=true
	return b

func voluntary(i:int):
	var b=setup(i)
	var h=b.ridge
	# Walking over the centre does not invite, even under automatic attack.
	for k in 56:b.tick(DT,Vector2.RIGHT)
	assert(h.near(b)==i and h.choice<0 and b.mobs.is_empty() and h.wins==0)
	assert(h.invite(b) and not h.invite(b))
	var v=h.champion
	assert(v.alive and b.beast_id(v)==34+i)
	h.begin_move(b)
	var contact:Vector2
	var safe:Vector2
	var t=h.WARM[i]
	match i:
		0:
			t+=.62
			safe=h.anchor+Vector2.from_angle(h.wave_angle(0))*h.wave_radius(0,t)
			contact=h.anchor+Vector2.from_angle(h.aim)*h.wave_radius(0,t)
			assert(absf(angle_difference(h.wave_angle(0),h.wave_angle(1)))>1.2)
		1:
			t+=.403
			contact=h.blade_point(-1,.5,false)
			safe=h.anchor+Vector2.from_angle(h.aim)*h.stretch*.5
		2:
			t+=.061
			safe=h.anchor+Vector2(1.97,1.97)
			contact=h.grid_line(0,1)
	assert(not h.touches(safe,0,t))
	assert(h.touches(contact,0,t) and not h.touches(contact,0,h.WARM[i]-.1))
	b.p=contact
	h.clock=t-.06
	assert(h.imminent(b))
	b.shield=.0
	b.dash=.0
	var hp=b.hp
	h.move(b,v,.06)
	assert(b.hp<hp and h.landed==1)
	hp=b.hp
	b.shield=.0
	h.move(b,v,.001)
	assert(b.hp==hp)
	# The line is a retreat signal, never a clamp.
	b.p=h.shrine+Vector2.RIGHT*(h.FENCE-.04)
	b.tick(DT,Vector2.RIGHT)
	assert(b.p.distance_to(h.shrine)>h.FENCE and h.choice<0 and not v.alive)
	assert(not h.wins and not h.relics and b.elite_kills==0 and h.fallen.is_empty())
	b.p=h.shrine
	assert(h.invite(b))
	var due=b.kit.boss_at
	b.time=due-.001
	b.tick(DT)
	assert(b.boss and h.choice<0 and not h.champion and b.kit.boss_at==due)
	assert(not h.invite(b) and not h.wins)

func training_target(b,pos:Vector2):
	var v=b.create(b.FANG,pos)
	v.hp=3000
	v.max_hp=3000
	v.delta=pos.distance_squared_to(b.p)
	b.active.append(v)
	return v

func prizes():
	var b=setup(0)
	var h=b.ridge
	for i in 3:
		b.p=world.SHRINES[i]
		assert(h.invite(b))
		var v=h.champion
		for k in 25:b.tick(DT)
		b.strike(v,900000.,0.)
		assert(h.won(i) and not h.owns(i) and h.fallen.has(i))
		assert(h.choice<0 and not h.invite(b))
		assert(b.studied_mobs[34+i]==1)
		h.collect(b)
		assert(not h.owns(i))
		b.time+=.502
		h.collect(b)
		assert(not h.owns(i) and h.fallen.size()==1)
		b.p=h.destination(i)
		h.tick(b,DT)
		assert(h.owns(i) and not h.fallen and not h.invite(b))
		b.transition()
	assert(h.wins==7 and h.relics==7 and not b.kit.picked)
	var foe=training_target(b,b.p+Vector2.RIGHT*1.21)
	var hp=b.hp
	b.shield=.0
	b.hit_player(11,1.,b.CLAW)
	assert(b.hp==hp and h.next_guard>b.time+17.)
	h.tick(b,DT)
	assert(foe.hp<3000 and foe.velocity.length()>0.)
	b.shield=.0
	b.hit_player(10,1.,b.CLAW)
	assert(b.hp<hp)
	var feather=training_target(b,b.p+Vector2.from_angle(.451)*6.8)
	assert(b.step(Vector2.RIGHT) and h.flock.size()==2)
	for i in 42:
		b.time+=DT
		h.tick(b,DT)
		if i==17:assert(feather.hp<3000 and feather.hp>2940)
	assert(feather.hp<2940 and not h.flock)
	for j in 3:
		b.energy=100.
		b.ultimate=.0
		assert(b.burst(true))
		if j<2:assert(h.constellation.is_empty())
	assert(h.constellation.size()==1 and h.triggered==[1,1,1])
	var before=foe.hp
	b.time+=.42
	h.tick(b,DT)
	assert(foe.hp<before and not h.constellation)
	h.beat=2
	b.spawn_lord()
	var king=b.boss
	for j in 2:
		king.ward=.0
		b.strike(king,1000000.,0.)
	assert(b.boon(0))
	var data=Check.snapshot(b)
	var replay=Check.restore(world,data)
	assert(replay and replay.ridge.encode()==h.encode() and h.beat==2)
	var bad=data.duplicate(true)
	bad.ridge.won=3
	assert(not Check.restore(world,bad))
	bad=data.duplicate(true)
	bad.ridge.relics=3
	assert(not Check.restore(world,bad))
	bad.ridge.fallen={2:Land.SHRINES[2]}
	assert(Check.restore(world,bad).ridge.destination(2)==Land.SHRINES[2])
	bad.ridge.fallen={2:Vector2.ZERO}
	assert(not Check.restore(world,bad))

func caches():
	var b=setup(1)
	var h=b.ridge
	var initial=b.kit.dust
	for i in Land.RINGS.size():
		h.focus=i+h.SAND
		b.p=Land.RINGS[i]+Vector2.RIGHT*2.4
		h.tick(b,DT)
		assert(h.stocked(i) and h.destination(h.focus)==Land.RINGS[i] and h.title(h.focus)==Land.FIELDS[i])
		b.p=Land.RINGS[i]
		h.tick(b,DT)
		assert(not h.stocked(i) and h.focus<0 and h.choice<0)
		assert(b.kit.dust==initial+(i+1)*h.SAND_VALUE)
		b.transition()
		h.tick(b,DT)
		assert(b.kit.dust==initial+(i+1)*h.SAND_VALUE)
		var copy=b.ridge.get_script().new()
		assert(copy.restore(h.encode()) and not copy.stocked(i))
	var bad=h.encode()
	bad.focus=h.SAND
	assert(not h.restore(bad))

func _initialize():
	caches()
	for i in 3:voluntary(i)
	prizes()
	print("PASS ridge voluntary, 3 warning patterns, retry and boss priority, 3 drops, damage and restore")
	quit()
