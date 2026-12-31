extends "res://tests/resonance.gd"
## Controlled contacts with the actual damage, movement and reaction loops.
## The high-health stand-ins in scene() and enemy() isolate the second hit.
## No results here represent real-player scores or completion times.
var checked=0
var options=0
var reached={}

func called(b,v,id:int,heading:float=.0):
	var before=v.hp
	b.strike(v,12.,heading,id)
	assert(v.hp<before,"No contact for "+str(id))

func complete(b,i:int,id:int):
	var w=b.weave
	assert(w.uses[i]==1 and w.last==i and w.title_time>0.,"expected "+L.TITLES[i])
	assert(b.sounds.count("bind"+str(i))==1)
	var due=w.ready[i]
	assert(due>=b.time and due<=b.time+L.GAPS[i]+.001)
	var before=b.total_damage[id]
	var subtotal=w.damage[i]
	var live={}
	for j in 31:
		advance(b,1)
		for mark in w.traces:
			assert(mark.kind==i)
			assert(mark.p.is_finite() and mark.q.is_finite())
			live[mark.step]=true
	assert(live and not w.pending and not w.resolving)
	assert(w.damage[i]>0,"no damage from "+L.TITLES[i])
	assert(w.damage[i]-subtotal==b.total_damage[id]-before,"credit "+L.TITLES[i])
	assert(w.uses[i]==1,"recursive "+L.TITLES[i])
	b.time=due-.0001
	assert(not w.eligible(b,i))
	b.time=due
	assert(w.eligible(b,i))
	for key in live:reached[Vector2i(i,key)]=true
	checked+=1

func book():
	assert(L.COUNT==16 and L.TITLES.size()==16 and L.QUICK.size()==16)
	assert(L.HINT.size()==16 and L.GAPS.size()==16 and L.FIRST.size()==16 and L.OTHER.size()==16)
	var covered={}
	var gear=B.Gear.new(241)
	assert(gear.BARE==54)
	for i in range(L.STAR,L.COUNT):
		assert(L.GAPS[i]>=2.5 and L.QUICK[i].length()==4 and L.HINT[i].length()<=23)
		for first in L.FIRST[i]:
			covered[first]=true
			for other in L.OTHER[i]:
				assert(first>=42 and other<42)
				assert(gear.Sets.of(first)!=gear.Sets.of(other))
				for pair in [[first,other],[other,first]]:
					var k=B.Gear.new(241)
					assert(k.learn_item(pair[0]) and not L.enabled(k.level,i))
					assert(i in L.gains(k,pair[1]))
					assert(pair[1] in L.partners(k,[]))
					assert(pair[1] not in L.partners(k,[pair[1]]))
					assert(k.learn_item(pair[1]) and L.enabled(k.level,i))
					assert(i not in L.gains(k,pair[1]))
					assert(k.bonds&(1<<i))
					options+=1
	assert(covered.size()==12)
	for id in gear.BARE:assert(gear.learn_item(id))
	assert(gear.bonds==65535 and L.mask(gear.level)==65535)

func stride(b,dir:Vector2):
	assert(b.step(dir))
	for j in 15:
		b.time+=DT
		b.move_player(DT,dir)
		b.weave.tick(b,DT)

func stars():
	for source in [42,43]:
		for old in [2,37]:
			var b=scene([source,old])
			var v=enemy(b,Vector2(3.74,.0))
			var n=enemy(b,Vector2(-1.24,.0))
			if source==42:b.weave.drop_star(b,v.pos)
			else:called(b,v,43)
			assert(b.weave.routes.stars.size()==1)
			advance(b,5)
			assert(not b.weave.uses[L.STAR])
			stride(b,Vector2.RIGHT)
			assert(b.weave.uses[L.STAR]==1 and n.hp<n.max_hp)
			assert(b.weave.routes.stars.is_empty())
			complete(b,L.STAR,source)
	for test in ["expired","far","pillar","walking","missing"]:
		var b=scene([42] if test=="missing" else [42,37],test=="pillar")
		var target=Vector2(8.,.0) if test=="far" else Vector2(3.36,.0) if test=="pillar" else Vector2(1.,.0)
		b.weave.drop_star(b,target)
		if test=="expired":advance(b,306)
		if test=="walking":
			for i in 33:
				b.time+=DT
				b.move_player(DT,Vector2.RIGHT)
				b.weave.tick(b,DT)
		else:stride(b,Vector2.RIGHT)
		assert(not b.weave.uses[L.STAR],test)
	var b=scene([42,43,2])
	for i in 12:b.weave.drop_star(b,Vector2(float(i),.0))
	assert(b.weave.routes.stars.size()==b.weave.routes.FLARE_LIMIT)
	b.weave.reset_field()
	assert(not b.weave.routes.stars and not b.weave.routes.stepping)
	for again in [false,true]:
		b=scene([43,2])
		var target=enemy(b,Vector2(3.,.0))
		if again:called(b,target,43)
		assert(b.step(Vector2.RIGHT))
		for j in 15:
			b.time+=DT
			b.move_player(DT,Vector2.RIGHT)
			if j==1:called(b,target,43)
			b.weave.tick(b,DT)
		# Later hits cannot start a reaction on a past or ongoing step.
		# They also cannot cancel a visible mark present before it.
		assert(b.weave.uses[L.STAR]==int(again))

func chorus():
	for ids in [[44,14,L.BOARD],[46,21,L.HOWL],[45,10,L.EAGLE]]:
		var source=ids[0]
		var old=ids[1]
		var kind=ids[2]
		for reverse in [false,true]:
			var b=scene([source,old])
			var a=enemy(b,Vector2(-2.,.0))
			var z=enemy(b,Vector2(2.,.0))
			var across=enemy(b,Vector2(.0,3.17))
			var first=source if reverse else old
			var next=old if reverse else source
			called(b,a,first)
			called(b,z,first)
			assert(not b.weave.uses[kind])
			called(b,a,next)
			if reverse and kind==L.EAGLE:
				assert(not b.weave.uses[kind])
				called(b,z,source)
			else:
				called(b,a,first)
				called(b,z,next)
			complete(b,kind,source)
			if kind==L.BOARD:assert(across.hp<across.max_hp,"second rank")
			if kind==L.HOWL:assert(across.stun>0. and across.velocity.length()>7.)
		for fail in ["late","pillar","immune"]:
			var b=scene([source,old],fail=="pillar")
			var a=enemy(b,Vector2(-2.,.0))
			var z=enemy(b,Vector2(4.32,.0))
			if fail=="immune":
				a.ward=1.
				b.strike(a,100.,.0,old)
			else:called(b,a,old)
			if fail=="late":b.time+=3.001
			called(b,z,source)
			advance(b,18)
			assert(not b.weave.uses[kind],fail+" "+str(ids))
	var b=scene([14,44])
	var same=enemy(b,Vector2(1.,.0))
	called(b,same,14)
	called(b,same,44)
	complete(b,L.BOARD,44)
	b=scene([45,10])
	var crane=enemy(b,Vector2(.7,.0))
	var ground=enemy(b,Vector2(1.,1.))
	var air=enemy(b,Vector2(1.,-.9),b.CROW)
	called(b,crane,10)
	called(b,crane,45)
	advance(b,5)
	assert(ground.hp==air.hp and air.hp==air.max_hp)
	advance(b,6)
	assert(air.hp<ground.hp and ground.hp<ground.max_hp and air.stun>0.)

func venom():
	var b=scene([47,26])
	var v=enemy(b,Vector2(1.,.0))
	called(b,v,26)
	assert(v.venom_until>b.time and "没中毒" in b.weave.guidance(b,L.VENOM))
	called(b,v,47)
	assert(not b.weave.uses[L.VENOM],"no fresh target")
	var points=[]
	for j in range(1,5):points.append(enemy(b,Vector2(1.,j)))
	assert("蜂刺" in b.weave.guidance(b,L.VENOM))
	b.time+=1.81
	called(b,v,47)
	assert(not b.weave.uses[L.VENOM],"expired")
	called(b,v,26)
	called(b,v,47)
	var before=b.time
	complete(b,L.VENOM,47)
	for i in points.size():
		assert((points[i].hp<points[i].max_hp)==(i<3))
		assert((points[i].venom_until>before)==(i<3))
	b=scene([47,26],true)
	v=enemy(b,Vector2(1.,.0))
	enemy(b,Vector2(3.84,.0))
	called(b,v,26)
	called(b,v,47)
	assert(not b.weave.uses[L.VENOM],"sting crossed wall")
	b=scene([47,26,4])
	v=enemy(b,Vector2(-1.,.0))
	var other=enemy(b,Vector2(1.,.0))
	called(b,v,26)
	called(b,v,47)
	advance(b,1)
	assert(b.weave.uses[L.MIASMA]==0 and other.venom_until>b.time)
	called(b,other,4)
	assert(b.weave.uses[L.MIASMA]==1)

func bolts():
	for crossbow in [6,22]:
		var b=scene([48,crossbow])
		var v=enemy(b,Vector2(1.52,.0))
		var point=Vector2(.94,.15)
		called(b,v,48)
		b.weave.intercept(b,16,point)
		assert(not b.weave.uses[L.SALVO])
		var before=v.hp
		b.missiles.append({"p":point})
		for j in 7:b.weave.intercept(b,48,point)
		assert(v.hp==before and b.missiles.size()==1 and b.weave.pending.size()==1)
		advance(b,1)
		assert(v.hp<before and b.weave.traces.size()==1 and b.missiles.size()==1)
		complete(b,L.SALVO,48)
	var b=scene([48,6],true)
	var block=enemy(b,Vector2(4.,0.))
	b.weave.intercept(b,48,Vector2(.62,.0))
	advance(b,18)
	assert(block.hp==block.max_hp and b.weave.damage[L.SALVO]==0)
	for ray in b.weave.traces:assert(ray.q.x<2.5)
	b=scene([48])
	b.weave.intercept(b,48,Vector2.ZERO)
	assert(not b.weave.uses[L.SALVO])

func whitecaps():
	for source in [49,50]:
		for ice in L.ICES:
			var b=scene([source,ice])
			var v=enemy(b,Vector2(.72,.0))
			var flank=enemy(b,Vector2(.72,4.66))
			var wing=enemy(b,Vector2(.72,-4.38),b.CROW)
			var leap=enemy(b,Vector2(.72,-1.2))
			leap.leap=.45
			v.chill=.5
			called(b,v,source)
			assert(not b.weave.uses[L.SLEET],"simple slow")
			b.frost(v,.83)
			called(b,v,source)
			var t=b.time
			complete(b,L.SLEET,source)
			assert(flank.ice_until>t and flank.stun>0.)
			assert(not wing.ice_until and not leap.ice_until)
			assert(wing.hp==wing.max_hp and leap.hp==leap.max_hp)
	var b=scene([49,5])
	var v=enemy(b,Vector2(.0,2.))
	var flank=enemy(b,Vector2(4.63,2.))
	var behind=enemy(b,Vector2(.0,6.))
	b.frost(v,.93)
	called(b,v,49)
	advance(b,1)
	assert(flank.hp<flank.max_hp and behind.hp==behind.max_hp)
	b=scene([49,5],true)
	b.p=Vector2(1.,-1.5)
	v=enemy(b,Vector2(1.,.0))
	var other=enemy(b,Vector2(4.,.0))
	b.frost(v,.93)
	called(b,v,49)
	advance(b,1)
	assert(other.hp==other.max_hp and not other.ice_until)
	var ray=b.weave.traces.back()
	assert(ray.q.x<2.42 and ray.p.x<2.42)

func anvils():
	for source in [51,52,53]:
		for breaker in [8,18,39]:
			var b=scene([breaker,source])
			var v=enemy(b,Vector2(1.,.0))
			var heavy=enemy(b,Vector2(6.,.0))
			var intact=enemy(b,Vector2(6.,1.4))
			heavy.hp=40000
			called(b,v,breaker)
			b.time+=2.19
			called(b,v,source)
			assert(not b.weave.uses[L.FORGE])
			called(b,v,breaker)
			called(b,v,source)
			assert(v.cracked_until==.0)
			advance(b,8)
			assert(heavy.hp==40000 and intact.hp==intact.max_hp)
			complete(b,L.FORGE,source)
			assert(40000-heavy.hp>intact.max_hp-intact.hp and intact.hp<intact.max_hp)
	for first in [6,51]:
		var b=scene([8,6,51])
		var v=enemy(b,Vector2(1.,.0))
		called(b,v,8)
		called(b,v,first)
		called(b,v,51 if first==6 else 6)
		assert((b.weave.uses[L.SPLIT]==1)==(first==6))
		assert((b.weave.uses[L.FORGE]==1)==(first==51))

func reset():
	var b=scene([42,44,14,37])
	var v=enemy(b,Vector2.ONE)
	b.weave.drop_star(b,Vector2.ONE)
	called(b,v,44)
	called(b,v,14)
	advance(b,1)
	var w=b.weave
	assert(w.pending and w.traces and w.routes.stars)
	var save=w.snapshot()
	w.reset_field()
	assert(not w.pending and not w.traces and not w.routes.stars and not w.routes.pairs)
	assert(w.uses[L.BOARD]==1 and w.ready.max()==.0)
	var fresh=B.new(land,113).weave
	assert(fresh.restore(save) and fresh.uses==w.uses and fresh.damage==w.damage)
	for bad in [8,15,17]:
		var wrong=save.duplicate(true)
		wrong.counts.resize(bad)
		assert(not fresh.restore(wrong))
		wrong=save.duplicate(true)
		wrong.power.resize(bad)
		assert(not fresh.restore(wrong))
	assert(fresh.uses==w.uses and fresh.damage==w.damage)

func guidance():
	var b=scene([])
	var w=b.weave
	assert(w.guidance(b,-1)=="" and w.guidance(b,L.COUNT)=="")
	for i in L.COUNT:
		var missing:String=w.guidance(b,i)
		assert(missing.begins_with("缺") and missing.length()<=20,missing)
		for side in [L.FIRST[i],L.OTHER[i]]:
			for id in side:assert(b.kit.SHORT[id] in missing)
	b=scene([8])
	assert(b.weave.guidance(b,L.SPLIT)=="缺云弩/弩台")
	assert(b.weave.guidance(b,L.FORGE)=="缺山铡/雷筒/剑砧")
	b=scene([52,6])
	assert(b.weave.guidance(b,L.SPLIT)=="缺山碑/战戟/山尺")
	assert(b.weave.guidance(b,L.FORGE)=="缺山碑/战戟/山尺")
	for j in b.kit.BARE:assert(b.kit.learn_item(j))
	w=b.weave
	var before=b.rng.state
	var counts=w.snapshot()
	for i in L.COUNT:
		var hint:String=w.guidance(b,i)
		assert(not hint.is_empty() and not hint.begins_with("缺") and hint.length()<=20,hint)
		w.ready[i]=b.time+.011
		assert("冷却 0.1秒" in w.guidance(b,i))
		w.ready[i]=.0
	assert(before==b.rng.state and counts==w.snapshot())
	var v=enemy(b,Vector2.ONE)
	called(b,v,8)
	var mark=v.cracked_until
	for i in [L.SPLIT,L.FORGE]:
		var s:String=w.guidance(b,i)
		assert("裂痕" in s and "2.2秒" in s and "先命中先触发" in s and s.length()<=20,s)
	assert(v.cracked_until==mark)
	called(b,v,52)
	advance(b,1)
	assert("重剑落下" in w.guidance(b,L.FORGE))
	assert("先打出裂痕" in w.guidance(b,L.SPLIT) and "先命中先触发" not in w.guidance(b,L.SPLIT))
	called(b,v,14)
	called(b,v,10)
	called(b,v,46)
	assert("棋痕" in w.guidance(b,L.BOARD))
	assert("虎威" in w.guidance(b,L.HOWL))
	assert("鹤印" in w.guidance(b,L.EAGLE))
	w.drop_star(b,b.p)
	assert("星痕" in w.guidance(b,L.STAR))
	b.frost(v,1.8)
	for i in [L.SHATTER,L.SLEET]:
		assert("寒气" in w.guidance(b,i))
	called(b,v,26)
	assert("蛊毒" in w.guidance(b,L.VENOM))
	assert("蛊毒" in w.guidance(b,L.MIASMA))
	called(b,v,1)
	assert("余电" in w.guidance(b,L.CONDUIT))
	b.shade=.76
	assert("张伞" in w.guidance(b,L.CHIME))
	b.ignite(Vector2.ZERO,2.8,3.,1.)
	assert("地火" in w.guidance(b,L.WIND))
	w.thaw=b.time+.9
	w.sheet.append(Vector2.ZERO)
	assert("冰面" in w.guidance(b,L.FROST))
	v.hp=0
	for i in [L.SLEET,L.VENOM,L.SPLIT]:
		assert("秒" not in w.guidance(b,i))

# Put all twelve through the actual item dispatcher, including a walked
# lamp charge and a shutter intercept. Auto fire stays held so no other
# shot can trigger a reaction on behalf of the cast under test.
func deploy():
	var older=[2,37,14,10,21,26,6,19,19,8,8,8]
	var counts=0
	for id in range(42,54):
		var old=older[id-42]
		var kind=L.STAR
		while id not in L.FIRST[kind]:kind+=1
		var b=scene([old,id])
		b.cast_after=99.
		enemy(b,Vector2(3.48,.0),b.CROW if id==45 else 0)
		enemy(b,Vector2(5.7,-1.))
		# The cauldron poisons a second foe on its own. Leave a healthy
		# third neighbour for the independent sting to be able to spread.
		if id==47:enemy(b,Vector2(3.8,4.91))
		b.travel=.0
		if id>=44 and id!=48:b.relic_cast(old)
		for j in 128:
			if j==44:b.relic_cast(id)
			if id==42 and j<35:b.move_player(DT,Vector2.RIGHT)
			if id in [42,43] and j==66:assert(b.step(Vector2.RIGHT))
			if b.dash>.0:b.move_player(DT,Vector2.RIGHT)
			b.time+=DT
			b.more_relics(DT)
			if id==48 and j==49:
				assert(not b.weave.uses[kind] and b.constellation.gates==1)
				var dart={"p":Vector2(3.87,.0),"vec":Vector2(-4.,.0)}
				assert(b.intercept(dart,b.p))
				assert(b.weave.damage[kind]==0 and not b.weave.traces)
			b.weave.tick(b,DT)
		assert(b.weave.uses[kind]==1 and b.weave.damage[kind]>0,"cast failed to react "+str(id))
		assert(b.total_damage[id]>=b.weave.damage[kind] and b.sounds.has("bind"+str(kind)))
		counts+=1
	assert(counts==12)

func _initialize():
	land.grid.clear()
	book()
	stars()
	chorus()
	venom()
	bolts()
	whitecaps()
	anvils()
	reset()
	guidance()
	deploy()
	assert(checked==29 and options==50 and reached.size()==16)
	print("PASS eight new reactions, ",options," ingredient orders, ",checked," credited casts, ",reached.size()," marks, 12 relic deployments")
	quit()
