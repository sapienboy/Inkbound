extends SceneTree
## Supplied dummies, fixed start positions and explicit equipment let each test
## change one input. Nothing here is a timed run or uses the player's save.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Gear=preload("res://scripts/loadout.gd")
const S=preload("res://scripts/constellation.gd")
const Sets=preload("res://scripts/accord.gd")
const Reactions=preload("res://scripts/lineage.gd")
const DT=1./60.
var field=Land.new()
var with_wall=Land.new()
var issues=[]
var checks=0

# Record the source as seen by the real reaction handler. One extra test
# hit inside a callback makes a leaked outer implement immediately visible.
class Contacts extends "res://scripts/resonance.gd":
	var seen=[]
	var leaked=false
	var nested=false
	func landed(b,v,id:int,angle:float):
		seen.append(id)
		if b.constellation.implement!=-1:leaked=true
		if nested:
			nested=false
			b.strike(v,2.,angle,S.NEEDLE)
		super.landed(b,v,id,angle)

func expect(ok:bool,case:String):
	checks+=1
	if not ok:issues.append(case)

func arena(id:int,tier:int=3,wall:bool=false):
	var land=with_wall if wall else field
	var b=Battle.new(land,964)
	b.mobs.clear()
	b.active.clear()
	b.arc_cd=500.
	b.energy=100.
	b.kit.rank=5
	for i in tier:b.kit.learn_item(id)
	b.known=1
	b.reloads[id]=500.
	return b

func dummy(b,x:float,y:float=.0,kind:int=0):
	var v=b.create(kind,Vector2(x,y))
	v.pos=Vector2(x,y)
	v.delta=b.p.distance_squared_to(v.pos)
	v.max_hp=1000000
	v.hp=v.max_hp
	v.lock=100.
	v.radius=1.234 if kind==b.KING else .414
	b.active.append(v)
	if kind==b.KING:b.boss=v
	return v

func advance(b,frames:int,dt:float=DT):
	for frame in frames:
		b.time+=dt
		b.constellation.tick(b,dt)

func coverage():
	for list in [S.NAMES,S.SHORT,S.ACT,S.USE,S.ROLES,S.SECOND,S.LAST,S.RELEASE,S.CYCLE]:
		expect(list.size()==S.END-S.BASE,"relic table")
	for id in range(S.BASE,S.END):
		expect(Gear.NAMES[id]==S.NAMES[id-S.BASE] and Sets.of(id)==14+floori((id-S.BASE)/3.),"entry "+str(id))
		for tier in [1,2,3,5]:
			for big in [false,true]:
				var b=arena(id,tier)
				var king=dummy(b,3.72,.0,b.KING)
				var rear=dummy(b,6.324)
				rear.ward=1.
				b.counts[id]=1
				var stream=[b.rng.state,b.kit.study.state,b.kit.roll.state,b.drops.state]
				b.relic_cast(id,big)
				if not big:expect(("charm"+str(id)) in b.sounds,"sound "+str(id))
				advance(b,158)
				var tag=" %d / %d / %s"%[id,tier,str(big)]
				expect(stream==[b.rng.state,b.kit.study.state,b.kit.roll.state,b.drops.state],"combat stream"+tag)
				expect(king.hp<king.max_hp and b.total_damage[id]==king.max_hp-king.hp,"credit"+tag)
				expect(king.stun<=.0 and rear.hp==rear.max_hp and rear.stun<=.0,"ward or control"+tag)
				expect(not b.constellation.casts and not b.constellation.traces and b.constellation.gates==0,"drain"+tag)
		var b=arena(id,3,true)
		var victim=dummy(b,7.9)
		b.relic_cast(id,true)
		advance(b,159)
		expect(victim.hp==victim.max_hp,"attack crossed wall "+str(id))

func stars():
	var b=arena(S.LAMP,1)
	var c=b.constellation
	advance(b,36)
	expect(c.stars.is_empty(),"idle lamp")
	b.p=Vector2(18.,0.)
	advance(b,1)
	expect(c.stars.is_empty(),"teleport")
	b.p=Vector2.ZERO
	advance(b,1)
	for i in 216:
		b.p+=Vector2(.082,.0)
		advance(b,1)
	expect(c.stars.size()==3 and c.star_drops==5,"three lights")
	b.kit.learn_item(S.LAMP)
	for i in 84:
		b.p+=Vector2(.082,.0)
		advance(b,1)
	expect(c.stars.size()==5,"fifth light")
	b.kit.learn_item(S.NEEDLE)
	var victim=dummy(b,b.p.x+2.47)
	b.relic_cast(S.NEEDLE)
	expect(c.casts[0].woven and c.casts[0].points[0]!=b.p,"needle catches last light")
	advance(b,41)
	expect(c.star_catches==1 and victim.hp<victim.max_hp,"thread returns")
	b.relic_cast(S.LAMP)
	expect(c.casts.size()>=3,"trail launches additional starfire")
	advance(b,400)
	expect(c.stars.is_empty(),"star lifespan")
	b=arena(S.ARMILLARY)
	dummy(b,5.2)
	b.relic_cast(S.ARMILLARY,true)
	advance(b,1)
	var a=b.constellation.casts[0].a
	b.p=Vector2(.21,.0)
	advance(b,25)
	var rings=b.constellation.casts
	expect(rings.size()==2 and rings[0].a>a and rings[1].a<rings[1].angle0,"counterrotating")
	expect(rings[0].base==b.p and rings[0].points.size()==3,"orbit follows walker")

func beasts():
	var b=arena(S.EAGLE,1)
	var ground=dummy(b,-2.68,.0)
	var bird=dummy(b,.2,7.75,b.CROW)
	b.relic_cast(S.EAGLE)
	expect(b.constellation.casts[0].target==bird,"bird priority")
	advance(b,26)
	expect(bird.hp<bird.max_hp and b.constellation.dives==1 and ground.hp==ground.max_hp,"bird impact")
	b=arena(S.TIGER)
	var prey=dummy(b,4.1)
	prey.leap=.61
	prey.lift=.54
	b.relic_cast(S.TIGER)
	advance(b,15)
	expect(prey.hp==prey.max_hp and prey.leap>0.,"tiger windup")
	advance(b,22)
	expect(prey.hp<prey.max_hp and prey.stun>0. and prey.leap==.0 and prey.lift==.0,"tiger roar")
	b=arena(S.HIVE)
	var first=dummy(b,2.6)
	first.hp=1
	var last=dummy(b,5.12)
	b.relic_cast(S.HIVE)
	advance(b,18)
	expect(not first.alive and last.hp==last.max_hp,"first bee kills")
	advance(b,67)
	expect(last.hp<last.max_hp and b.constellation.transfers>0 and not b.constellation.casts,"bee rerouted")

	# A hit, not just owning both implements, spreads the roar. Once
	# the scout kills its prey the surviving bees redirect the tiger.
	for shield in [false,true]:
		b=arena(S.EAGLE)
		b.kit.learn_item(S.TIGER)
		b.kit.learn_item(S.HIVE)
		bird=dummy(b,2.71,.0,b.CROW)
		bird.hp=1
		var rival=dummy(b,8.2)
		b.joint(S.EAGLE,3)
		var leap=b.constellation.casts.filter(func(q):return q.id==S.TIGER)[0]
		var initial=leap.r
		if shield:bird.ward=.87
		advance(b,30)
		expect((leap.r>initial)==(not shield),"eagle must land before roar")
		expect(leap.target==rival,"swarm redirects pounce")

func recoil():
	# A held enemy starts outside contact range. Even if the player does
	# not move, a centered impact cannot throw it back into the player.
	for id in [S.LAMP,S.SPRING,S.ANVIL]:
		for tier in [1,3]:
			for side in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
				var b=arena(id,tier)
				b.time=13.
				b.shield=.0
				var v=dummy(b,side.x*1.17,side.y*1.17)
				v.lock=1.3
				v.touch_after=.0
				v.cooldown=500.
				b.relic_cast(id)
				for frame in 65:
					b.time+=DT
					b.move_one(v,DT)
					v.delta=v.pos.distance_squared_to(b.p)
					b.constellation.tick(b,DT)
				var tag=" %d/%d %s"%[id,tier,str(side)]
				expect(not b.hurt_frame and v.pos.dot(side)>1.17,"outward recoil"+tag)
				expect(absf(v.pos.cross(side))<.001,"straight recoil"+tag)
	# Walk onto the spring while it is charging. At exact overlap, the
	# initial direction must survive. Every off-center hit stays radial.
	var b=arena(S.SPRING,1)
	var center=dummy(b,-1.17)
	var off=dummy(b,-1.17,.74)
	var near=dummy(b,-1.17,-.004)
	b.relic_cast(S.SPRING)
	b.p=center.pos
	advance(b,16)
	expect(center.velocity.normalized().is_equal_approx(Vector2.LEFT),"origin keeps cast direction")
	expect(off.velocity.normalized().is_equal_approx(Vector2.DOWN),"radial hit")
	expect(near.velocity.normalized().is_equal_approx(Vector2.UP),"nearby is not centered")
	for id in [S.SPRING,S.ANVIL,S.AXE,S.LAMP,S.HIVE,S.CONCH]:
		b=arena(id,1)
		b.facing=PI*.5
		b.travel=PI*.5
		center=dummy(b,.0)
		b.relic_cast(id)
		advance(b,23)
		expect(center.velocity.normalized().is_equal_approx(Vector2.DOWN),"cast at player origin "+str(id))

func venom_choice():
	# Same formation. Change only the venom, its availability, the class
	# of target, or its proximity. An E reply stays on the exposed king.
	for mode in ["ready","solo","close","far","air","elite","wall","ward","stale","cooldown","king"]:
		var b=arena(S.HIVE,3,mode=="wall")
		if mode!="solo":b.kit.learn_item(26)
		var base=2.51
		var marked=3.81
		match mode:
			"close":base=1.31;marked=1.94
			"far":marked=5.73
			"wall":base=3.44;marked=4.61
			"elite":base=5.28
			"king":base=8.174
		var near=dummy(b,base,.0,b.ELITE if mode=="elite" else b.KING if mode=="king" else b.FANG)
		var other=dummy(b,marked,.0,b.CROW if mode=="air" else b.FANG)
		if mode=="solo":other.venom_until=1.8
		else:b.strike(other,9.,.0,26)
		if mode=="ward":other.ward=1.
		if mode=="stale":other.venom_until=.286
		if mode=="cooldown":b.weave.ready[Reactions.VENOM]=1.
		if mode=="king":
			b.breach_until=b.OPEN_TIME
			b.ready_single(S.HIVE)
		b.relic_cast(S.HIVE,mode=="king")
		expect(b.constellation.casts[0].target==(other if mode=="ready" else near),"sting priority "+mode)
		if mode=="ready":
			advance(b,20)
			b.weave.tick(b,DT)
			expect(b.weave.uses[Reactions.VENOM]==1 and near.venom_until>b.time,"venom spread lands")

func waters():
	var b=arena(S.GATE)
	var m={"p":Vector2(4.85,0.),"vec":Vector2(-11.5,.0),"angle":PI,"z":1.8,"age":.0,"damage":8,"hunt":-1}
	b.missiles.append(m)
	b.reloads[S.GATE]=.0
	b.more_relics(DT)
	var c=b.constellation
	expect(c.gates==1 and b.counts[S.GATE]==1,"gate answers lone feather")
	expect(not b.intercept({"p":Vector2(4.,6.1)},Vector2(1.,6.1)),"off-axis feather")
	var v=dummy(b,3.63)
	var hp=b.hp
	for i in 20:b.resolve_threats(DT)
	expect(not b.missiles and b.hp==hp and c.deflections==1 and v.hp==v.max_hp,"gate defers rebound")
	advance(b,1)
	expect(v.hp<v.max_hp,"rebound")
	var x=b.world.walk(Vector2(2.,.0),Vector2(1.,.0),.32,.0)
	expect(x.x>2.9,"player crosses gate")
	var far=dummy(b,8.4)
	advance(b,97)
	expect(not b.intercept({"p":Vector2(3.6,.0)},Vector2(1.,.0)),"retiring gate")
	advance(b,25)
	expect(far.hp<far.max_hp and c.gates==0,"outgoing tide")
	b=arena(S.SPRING)
	var stone=dummy(b,4.)
	b.relic_cast(S.SPRING)
	advance(b,13)
	expect(stone.hp==stone.max_hp,"spring windup")
	advance(b,4)
	var hp1=stone.hp
	advance(b,17)
	expect(hp1<stone.max_hp and stone.hp<hp1 and stone.stun>0.,"two springs")
	b=arena(S.CONCH)
	var front=dummy(b,4.54)
	var back=dummy(b,-4.88)
	b.relic_cast(S.CONCH)
	advance(b,31)
	hp1=front.hp
	advance(b,30)
	expect(hp1<front.max_hp and front.hp<hp1 and back.hp==back.max_hp,"fan direction and return")

func forges():
	for tier in [1,2,3]:
		var b=arena(S.AXE,tier)
		var v=dummy(b,3.5)
		v.hp=413000
		var second=dummy(b,8.1)
		b.relic_cast(S.AXE)
		advance(b,68)
		expect(v.alive==(tier==1),"execution threshold "+str(tier))
		expect((second.hp<second.max_hp)==(tier==3),"single bonus chop "+str(tier))
	for kind in [Battle.ELITE,Battle.KING]:
		var b=arena(S.AXE)
		var v=dummy(b,3.2,.0,kind)
		b.boss_enraged=true
		v.hp=30000
		b.relic_cast(S.AXE,true)
		advance(b,82)
		expect(v.hp>28000 and v.hp<30000 and b.constellation.judgements==0,"no elite cull "+str(kind))
	var pellet=[]
	for d in [1.21,8.13]:
		var b=arena(S.TUBE)
		var v=dummy(b,d)
		b.relic_cast(S.TUBE)
		advance(b,11)
		pellet.append(v.max_hp-v.hp)
	expect(pellet[0]>pellet[1] and pellet[1]>0,"close pellet overlap")
	var tube=arena(S.TUBE)
	dummy(tube,2.74)
	var rear=dummy(tube,6.21)
	tube.relic_cast(S.TUBE,true)
	advance(tube,15)
	expect(rear.hp==rear.max_hp,"front enemy stops the first two bursts")
	advance(tube,6)
	expect(rear.hp<rear.max_hp,"last round pierces rank")
	for tier in [2,3]:
		var b=arena(S.TUBE,tier)
		var v=dummy(b,3.1)
		v.plated=true
		v.species=b.TURTLE
		v.yaw=PI
		b.relic_cast(S.TUBE)
		advance(b,13)
		expect(v.plated==(tier==2),"frontal shell "+str(tier))
		b=arena(S.ANVIL,tier)
		var seed=dummy(b,2.78)
		var other=dummy(b,6.71)
		var c=b.constellation
		b.relic_cast(S.ANVIL)
		advance(b,16)
		var struck=b.total_damage[S.ANVIL]
		expect(struck>0 and c.charges==2,"hammer lands")
		b.strike(seed,11.,.0,S.ANVIL)
		seed.ward=.4
		b.strike(seed,46.,.0,b.BARE)
		expect(c.charges==2,"spend on real weapon impact only")
		seed.ward=.0
		b.strike(seed,24.,.0,b.BARE)
		b.strike(seed,24.,.0,b.BARE)
		expect(c.charges==1 and c.edge_count==1,"one charge per swing")
		advance(b,14)
		expect(b.total_damage[S.ANVIL]>struck+27 and (other.hp<other.max_hp)==(tier==3),"blade reach "+str(tier))
		b.relic_cast(S.ANVIL,true)
		advance(b,52)
		expect(c.charges==S.CHARGE_LIMIT,"blade stock bounded")

func joints():
	for id in range(S.BASE,S.END):
		for n in [2,3]:
			var b=arena(id)
			var group=Sets.SETS[Sets.of(id)]
			for next in group:
				if next!=id and b.kit.links(id)<n:b.kit.learn_item(next)
			# Enable the contact callback even on trios without another
			# cross-set partner. An absent instrument may never reach it.
			b.kit.learn_item(5)
			b.weave=Contacts.new()
			expect(not b.joint(id,n),"empty combo "+str(id))
			var victim=dummy(b,4.62)
			expect(b.joint(id,n) and b.pair_casts==1 and b.pair_caption==S.JOINT_NAMES[Sets.of(id)-14],"combo caption "+str(id))
			expect(b.constellation.casts.all(func(q):return q.big and q.joint and q.credit==id),"combo ownership "+str(id))
			advance(b,148)
			expect(b.total_damage[id]==victim.max_hp-victim.hp and b.total_damage[id]>0 and b.ink_source==-1,"combo payout "+str(id))

			expect(b.weave.seen.all(func(actual):return b.kit.level[actual]>0),"borrowed contact "+str(id))
			if Sets.of(id)==17:
				var before=b.total_damage[id]
				var next_leader=Sets.pair(b.kit,id)
				b.kit.lead(next_leader)
				b.strike(victim,12.,.0,b.BARE)
				advance(b,14)
				expect(b.total_damage[id]>before and not b.total_damage[next_leader],"stored credit "+str(id))

func reactions():
	for group in [[S.EAGLE,S.TIGER,S.HIVE],[S.GATE,S.SPRING,S.CONCH],[S.AXE,S.TUBE,S.ANVIL]]:
		for leader in group:
			var b=arena(leader)
			for id in group:
				if id!=leader:b.kit.learn_item(id)
			b.kit.learn_item(26)
			if not b.kit.level[S.HIVE]:b.kit.learn_item(S.HIVE)
			var recorder=Contacts.new()
			b.weave=recorder
			var prey=dummy(b,2.74)
			for i in 6:dummy(b,5.2+i*.4)
			if S.HIVE in group:
				b.strike(prey,11.,.0,26)
				recorder.seen.clear()
				recorder.nested=true
			b.joint(leader,3)
			if S.HIVE in group:
				advance(b,18)
				expect(not recorder.uses[Reactions.VENOM] and recorder.seen.slice(0,2)==[S.EAGLE,S.NEEDLE],"no early venom "+str(leader))
				advance(b,13)
				expect(recorder.uses[Reactions.VENOM]==1,"sting works with any leader "+str(leader))
				var before=b.total_damage[S.HIVE]
				b.weave.tick(b,DT)
				var spread=b.total_damage[S.HIVE]-before
				expect(spread>0 and spread==recorder.damage[Reactions.VENOM],"derived damage owner "+str(leader))
				expect(b.active.filter(func(v):return v.venom_until>b.time).size()==4,"spread cap")
			advance(b,127)
			for id in group:expect(id in recorder.seen,"actual implement %d led by %d"%[id,leader])
			expect(not recorder.leaked and b.constellation.implement==-1,"source restored "+str(leader))

func borrowed():
	# A two-piece combo can borrow its third instrument for the animation
	# and primary damage. Only a real, owned source may then spend a mark.
	for index in [16,17]:
		var group=Sets.SETS[index]
		for absent in group:
			var leader=group[1] if group[0]==absent else group[0]
			var b=arena(leader)
			for id in group:
				if id!=leader and id!=absent:
					for t in 3:b.kit.learn_item(id)
			b.kit.learn_item(8 if index==17 else 5)
			var victim=dummy(b,4.91)
			if index==17:b.strike(victim,17.,.0,8)
			else:b.frost(victim,5.)
			expect(b.joint(leader,2),"borrowed combo "+str(absent))
			for frame in 135:
				advance(b,1)
				b.weave.tick(b,DT)
			var which=Reactions.FORGE if index==17 else Reactions.SLEET
			expect(b.weave.uses[which]==1 and b.weave.damage[which]>0,"later owned contact "+str(absent))
			expect(b.total_damage[leader]>0 and b.kit.level[absent]==0 and not b.total_damage[absent],"no phantom credit "+str(absent))

func reply():
	# Dense foreground and stationary king. A successful reply must be an
	# actual E hit while the opening is live. Just casting is insufficient.
	for id in range(S.BASE,S.END):
		var b=arena(id)
		var king=dummy(b,8.174,.0,b.KING)
		dummy(b,2.38,-1.4,b.CROW)
		for j in 18:
			var pt=Vector2.from_angle(j*2.39996)*(2.278+(j%7)*.892)
			dummy(b,pt.x,pt.y)
		b.breach_until=b.OPEN_TIME
		b.time=.2
		expect(b.burst(true,id) and b.energy==60.,"E cost "+str(id))
		for t in 53:
			b.time+=DT
			b.more_relics(DT)
			b.special(DT)
		expect(b.break_by[1]==1 and king.hp<king.max_hp and b.pursuit_ready,"E interruption "+str(id))

	# A covered king must keep the attack. Aimed casting may not bypass
	# the physical obstruction, including the last piercing round.
	for id in range(S.BASE,S.END):
		var b=arena(id,3,true)
		var king=dummy(b,8.17,.0,b.KING)
		b.breach_until=b.OPEN_TIME
		b.time=.2
		b.burst(true,id)
		for i in 53:
			b.time+=DT
			b.constellation.tick(b,DT)
			b.special(DT)
		expect(b.break_by[1]==0 and king.hp==king.max_hp,"covered king "+str(id))

func timing():
	for id in range(S.BASE,S.END):
		var rates=[]
		for hz in [30,60,120]:
			var b=arena(id)
			dummy(b,3.72,.0,b.KING)
			b.relic_cast(id,true)
			advance(b,3*hz,1./hz)
			rates.append(b.total_damage[id])
		expect(rates.min()>0 and rates.min()>=rates.max()*.85,"rate drift "+str(id)+" "+str(rates))

func simultaneous():
	var b=arena(S.LAMP)
	for id in range(S.BASE,S.END):
		for t in 5:b.kit.learn_item(id)
		b.reloads[id]=.0
	b.known=b.kit.picked.size()
	for i in 22:
		var point=Vector2.from_angle(i*2.39996)*(2.228+(i%7)*.994)
		dummy(b,point.x,point.y)
	var peak=0
	var marks=0
	b.burst()
	for f in 527:
		b.time+=DT
		b.fade_ink(DT)
		b.ranged(DT)
		b.more_relics(DT)
		b.special(DT)
		b.advance_blades(DT)
		b.deliver(DT)
		b.weave.tick(b,DT)
		peak=maxi(peak,b.constellation.casts.size())
		marks=maxi(marks,b.constellation.traces.size())
	expect(b.total_damage.slice(S.BASE,S.END).min()>0,"every relic attacks")
	expect(b.bursts.slice(S.BASE,S.END).min()==1 and b.bursts.slice(S.BASE,S.END).max()==1,"one volley per relic")
	expect(peak<=82 and marks<=S.TRACE_LIMIT,"bounded simultaneous effects")
	print("Concurrent techniques ",peak,", traces ",marks)
	b.transition()
	var c=b.constellation
	expect(not c.casts and not c.traces and not c.stars and not c.charges and not c.gates and not c.returns,"section cleanup")
	expect(b.kit.level.slice(S.BASE,S.END).min()==5,"preserve equipment")

func _initialize():
	with_wall.add_block(Land.Pillar.new("gate",Vector2(4.,.0),Vector2(.338,3.4),.0,3.7,false))
	coverage()
	stars()
	beasts()
	recoil()
	venom_choice()
	waters()
	forges()
	joints()
	reactions()
	borrowed()
	reply()
	timing()
	simultaneous()
	print("Constellation checks ",checks,", issues ",issues)
	if not issues:print("PASS 12 constellations")
	quit(0 if not issues else 1)
