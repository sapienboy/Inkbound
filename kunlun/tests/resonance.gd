extends SceneTree
## These fixtures use controlled health and equipment to isolate contacts.
## Normal progression and timings are covered separately by easy_run.
const B=preload("res://scripts/combat.gd")
const L=preload("res://scripts/lineage.gd")
const W=preload("res://scripts/waystone.gd")
const World=preload("res://scripts/valley.gd")
const Layout=preload("res://scripts/district_layout.gd")
const DT=1./60.
var land=World.new()

func scene(ids:Array,block:bool=false):
	var world=World.new() if block else land
	if block:world.add_block(World.Pillar.new("rock",Vector2(2.67,.0),Vector2(.47,2.74),.0,5.,false))
	var b=B.new(world,71)
	b.transition()
	b.time=13.
	b.kit.boss_at=700.
	b.p=Vector2.ZERO
	for n in ids:assert(b.kit.learn_item(n))
	return b

func enemy(b,p:Vector2,k:int=0):
	var v=b.create(k,p)
	v.hp=200000
	v.max_hp=v.hp
	v.pos=p
	v.delta=p.length_squared()
	v.radius=.4
	v.ward=.0
	b.active.append(v)
	return v

func advance(b,n:int):
	for i in n:
		b.time+=DT
		b.weave.tick(b,DT)

func fan_contact(b):
	var q=b.throw_path(11,b.p,b.p+Vector2.RIGHT*7.,1.,14.,2.3,false)
	b.resolve_path(q,DT)
	return q

func fire_fish(b,v):
	var q=b.vault.reserve(34,1,false,b.p,v.pos,1.,2.,.0,.29)
	q.target=v
	q.mode=1
	q.age=q.life
	assert(b.vault.resolve(b,q,DT))

func ice_versus_slow():
	var b=scene([11,34])
	var v=enemy(b,Vector2(1,0))
	fan_contact(b)
	assert(v.chill>0. and v.ice_until==.0)
	fire_fish(b,v)
	assert(b.vault.converted==0)
	b.frost(v,2.414)
	fan_contact(b)
	assert(is_equal_approx(v.chill,2.414) and v.ice_until>b.time+2.4)
	fire_fish(b,v)
	assert(b.vault.converted==1)
	b.time+=3.
	fire_fish(b,v)
	assert(b.vault.converted==1)
	print("Gale slow and real frost stay distinct")

func wind():
	var b=scene([4,11])
	var q=fan_contact(b)
	assert(not q.has("ablaze"))
	var v=enemy(b,Vector2(1,0))
	b.ignite(Vector2(1,0),1.66,3.,1.)
	q=fan_contact(b)
	assert(q.ablaze and b.fire[0].life<3.)
	for frame in 43:
		b.resolve_path(q,DT)
		advance(b,1)
	assert(b.weave.uses[L.WIND]==1 and b.weave.damage[L.WIND]>0)
	assert(b.fire.filter(func(f):return f.credit==11).size()==2)
	b.fire.pop_front()
	b.time+=4.
	b.p=b.fire[0].p
	assert(not fan_contact(b).has("ablaze"),"ember fed a new tornado")
	assert(v.hp<v.max_hp)
	# A target too far for the fan or first burst receives the travelling
	# ember. Once a wall intervenes neither its sweep nor its patch may hit.
	for blocked in [false,true]:
		b=scene([4,11],blocked)
		v=enemy(b,Vector2(6.,.0))
		b.ignite(Vector2.ZERO,1.83,3.,1.)
		q=fan_contact(b)
		advance(b,36)
		assert((v.hp==v.max_hp)==blocked)
		var before=b.weave.damage[L.WIND]
		b.orbit(DT)
		assert((b.weave.damage[L.WIND]>before)==(not blocked))
		assert(b.weave.uses[L.WIND]==1)

func lightning():
	for ice in L.ICES:
		var b=scene([1,ice])
		var v=enemy(b,Vector2(1,0))
		var n=enemy(b,Vector2(4,0))
		v.chill=1.
		b.strike(v,16.,.0,1)
		assert(not b.weave.uses[L.SHATTER])
		b.frost(v,2.)
		b.strike(v,16.,.0,1)
		b.frost(v,2.)
		b.strike(v,16.,.0,1)
		advance(b,1)
		assert(b.weave.uses[L.SHATTER]==1 and n.hp<n.max_hp)
		assert(b.weave.traces.size()==6)
	var b=scene([0,1])
	var v=enemy(b,Vector2(2,0))
	enemy(b,Vector2(3,1))
	enemy(b,Vector2(5,1))
	b.strike(v,22.,.0,1)
	b.blade(b.p,v,1.,19.,false,.0,.24)
	for i in 28:b.advance_blades(DT);advance(b,1)
	assert(b.weave.uses[L.CONDUIT]==1 and b.weave.damage[L.CONDUIT]>0)
	b.time+=4.
	b.strike(v,18.,.0,1)
	b.time+=3.1
	b.weave.sword(b,v.pos,.0)
	assert(b.weave.uses[L.CONDUIT]==1)
	var wall=scene([5,1],true)
	var a=enemy(wall,Vector2(.63,0))
	var blocked=enemy(wall,Vector2(4.51,0))
	wall.frost(a,1.)
	wall.strike(a,33.,.0,1)
	advance(wall,2)
	assert(blocked.hp==blocked.max_hp)

func detonate():
	for heat in [4,27]:
		var b=scene([26,heat])
		var v=enemy(b,Vector2(1,0))
		for j in range(2,7):enemy(b,Vector2(j,0))
		b.strike(v,22.,.0,26)
		b.time+=2.
		b.strike(v,24.,.0,heat)
		assert(b.weave.uses[L.MIASMA]==0)
		b.strike(v,22.,.0,26)
		for i in 13:b.strike(v,12.,.0,heat)
		assert(b.weave.pending.size()==1)
		advance(b,31)
		assert(b.weave.uses[L.MIASMA]==1 and b.weave.damage[L.MIASMA]>0 and b.weave.pending.is_empty())
		var delayed=b.weave.traces.filter(func(e):return e.p==e.q)
		assert(delayed.size()==2,"first pulse should have faded")

func water():
	var b=scene([5])
	b.chapter=3
	var map=b.terrain_cut.map
	b.terrain_cut.under=map.zone_at(3,Vector2.ZERO)
	advance(b,1)
	assert(b.weave.sheet.is_empty())
	for j in 1100:
		var p=Vector2.from_angle(j*2.39)*(8.+fmod(j*.529,52.))
		if not b.weave.wet(b,p) or b.world.block(p,.342):continue
		b.p=p
		b.terrain_cut.under=map.zone_at(3,p)
		b.time+=.4
		advance(b,1)
		if not b.weave.sheet.is_empty():break
	assert(b.weave.sheet.size()==22)
	var grounded=enemy(b,b.p)
	var flying=enemy(b,b.p,1)
	var far=enemy(b,b.p+Vector2.RIGHT*4.)
	advance(b,18)
	assert(b.weave.frozen==1)
	assert(grounded.ice_until>b.time and flying.ice_until==0. and far.ice_until==0.)
	for p in b.weave.sheet:assert(b.weave.wet(b,p))
	advance(b,245)
	assert(b.weave.sheet.is_empty() and b.weave.uses[L.FROST]==1)
	print("Water probe ",b.p)

func accents():
	for breaker in [8,18,39]:
		for bow in [6,22]:
			var b=scene([breaker,bow])
			var v=enemy(b,Vector2(1,0))
			var n=enemy(b,Vector2(4,0))
			b.strike(v,17.,.0,bow)
			b.strike(v,22.,.0,breaker)
			assert(not b.weave.uses[L.SPLIT])
			b.strike(v,17.,.0,bow)
			advance(b,1)
			assert(b.weave.uses[L.SPLIT]==1 and n.hp<n.max_hp and b.weave.traces.size()==3)
	var b=scene([32,2])
	for i in 5:enemy(b,Vector2.from_angle(i*1.21)*4.)
	var flower=b.vault.reserve(32,1,false,b.p,b.p,1.,1.,.0,3.)
	flower.phase=1
	assert(b.vault.resolve(b,flower,DT))
	advance(b,1)
	assert(b.weave.uses[L.PETALS]==1 and b.weave.traces.size()==3 and b.weave.damage[L.PETALS]>0)
	b=scene([17,16])
	var v=enemy(b,Vector2(2,.0))
	var shot={"p":Vector2(1,.0),"angle":PI,"vec":Vector2.LEFT*9.}
	assert(not b.intercept(shot,shot.p))
	b.shade=.3
	b.missiles.append(shot.duplicate())
	assert(b.intercept(shot,shot.p))
	advance(b,1)
	assert(b.weave.silenced==1)
	assert(v.hp<v.max_hp and b.missiles.is_empty() and b.weave.uses[L.CHIME]==1)
	b=scene([17,31])
	v=enemy(b,Vector2(2,.0))
	b.strike(v,17.,.0,31)
	advance(b,1)
	assert(b.weave.uses[L.CHIME]==1)

func drafts_and_gates():
	for seed_value in 96:
		var k=B.Gear.new(seed_value)
		k.found()
		assert(k.draw_items())
		var choice=k.reserve.filter(func(id):return id in L.STARTERS)
		assert(choice)
		var first=k.take(k.reserve.find(choice[0]))
		k.found()
		assert(k.draw_items() and first in k.reserve)
		var matches=L.partners(k,[])
		assert(k.reserve.any(func(x):return x in matches))
		var initial=k.reserve.duplicate()
		assert(k.refresh() and k.reserve.all(func(x):return x not in initial))
	var b=scene([1,5,11,4])
	var v=enemy(b,Vector2(1,0))
	b.frost(v,1.)
	b.strike(v,15.,0.,1)
	advance(b,2)
	assert(b.weave.damage[L.SHATTER]>0)
	b.victories=1
	b.fastest=10.
	b.kit.gate=0
	assert(b.boon(1) and b.weave.traces.is_empty())
	var data=W.snapshot(b)
	var restored=W.restore(land,data)
	assert(restored and restored.kit.bonds==b.kit.bonds and restored.weave.damage==b.weave.damage)
	data.resonance.counts[0]=-1
	assert(not W.restore(land,data))
	data.erase("resonance")
	var legacy=W.restore(land,data)
	assert(legacy and legacy.kit.bonds==b.kit.bonds and legacy.weave.uses.max()==0)

func _initialize():
	ice_versus_slow()
	wind()
	lightning()
	detonate()
	water()
	accents()
	drafts_and_gates()
	print("PASS elemental contacts, winding paths, ground, drafts and carry-over")
	quit()
