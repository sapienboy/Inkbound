extends SceneTree
## The equipment, dummies, wall and missing life in this test are fixtures. Pairs
## differ only in the one listed condition. Creature movement and knockback use
## the production walk/collision solver. This does not measure real campaign time.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Relic=preload("res://scripts/vault.gd")
const DT=1./60.
var field=Land.new()
var failures=[]
class MovingElite:
	var kind=2
	var control_after=.0
	var stun=.0
	var lift=.0
	var leap=.0
	var chill=.0

func arena(id:int,wall:bool=false):
	var land=Land.new() if wall else field
	if wall:land.add_block(Land.Pillar.new("rock",Vector2(5.491,.0),Vector2(.412,1.72),.0,4.,false))
	var b=Battle.new(land,964)
	b.mobs.clear()
	for t in 3:b.kit.learn_item(id)
	b.kit.rank=5
	b.arc_cd=500.
	b.known=1
	b.reloads[id]=500.
	b.shield=600.
	b.energy=100.
	return b

func dummy(b,at:Vector2,kind:int=0):
	var v=b.create(kind,at)
	v.pos=at
	v.delta=at.length_squared()
	v.max_hp=1000000
	v.hp=v.max_hp
	v.lock=100.
	v.radius=1.233 if kind==b.KING else .453
	b.active.append(v)
	if kind==b.KING:b.boss=v
	return v

func act(b,id:int,frames:int,dynamic:bool=false):
	for f in frames:
		b.time+=DT
		if dynamic:
			for v in b.active:
				b.move_one(v,DT)
				v.delta=v.pos.distance_squared_to(b.p)
		b.vault.tick(b,DT)
		b.deliver(DT)
	return b.total_damage[id]

func compare(label:String,low:float,high:float):
	print(label," ",low," -> ",high)
	if high<=low:failures.append(label)

func sample(id:int,prepare:bool)->int:
	var b=arena(id,id==Relic.SPIKE and prepare)
	var dist=9.83 if id==Relic.HOOK and prepare else 3.71
	var kind=b.KING if id in [Relic.LOT,Relic.VENOM,Relic.WINE,Relic.DEER,Relic.DRUM] else b.CROW if id==Relic.HOOK else b.FANG
	var q=dummy(b,Vector2(dist,0.),kind)
	match id:
		Relic.HALBERD:q.plated=prepare
		Relic.KILN:
			if prepare:b.strike(q,1440.,0.,b.BARE)
		Relic.DRUM:b.chain=86 if prepare else 0
		Relic.BRUSH:
			for j in 11:
				var at=Vector2(11.-j,.346*sin(j))
				if prepare:b.vault.line.append(at)
				if j%2==0:dummy(b,at)
		Relic.LOT:
			q.hp=244000 if prepare else q.max_hp
			b.boss_enraged=prepare
		Relic.VENOM:
			b.relic_cast(id)
			act(b,id,14)
			if not prepare:b.vault.casts.clear()
		Relic.DEER:b.vault.footsteps=15.5 if prepare else .0
		Relic.GLASS:pass
		Relic.WINE:b.hp=39. if prepare else 100.
		Relic.COMPASS:
			b.vault.remember(0)
			b.vault.remember(5 if prepare else 4)
	b.relic_cast(id,id!=Relic.KILN)
	if id==Relic.GLASS and prepare:q.pos+=Vector2(3.,2.21)
	return act(b,id,151,id in [Relic.SPIKE,Relic.HOOK])

func planned():
	for id in [Relic.HALBERD,Relic.SPIKE,Relic.KILN,Relic.DRUM,Relic.BRUSH,Relic.HOOK,Relic.LOT,Relic.VENOM,Relic.DEER,Relic.GLASS,Relic.WINE,Relic.COMPASS]:
		compare("condition "+str(id),sample(id,false),sample(id,true))
	var b=arena(18)
	var elite=MovingElite.new()
	elite.kind=b.ELITE
	var first=b.vault.interrupt(b,elite,.411)
	b.time=.48
	elite.stun=.0
	elite.leap=.33
	var repeat=b.vault.interrupt(b,elite,.487)
	var protected=elite.stun==.0 and elite.chill>.0 and elite.leap>.0
	b.time=1.52
	var recovered=b.vault.interrupt(b,elite,.388)
	if not first or repeat or not protected or not recovered:failures.append("elite retaliation")
	print("Elite stun, resist, recover ",[first,repeat,recovered])

func moving(id:int,layout:int):
	var b=arena(id)
	var king=dummy(b,Vector2(4.72,0.),b.KING)
	var positions=[]
	for j in (26 if layout==2 else 0):
		var at=Vector2.from_angle(j*2.39996)*(.419*(j%8)+2.97)
		positions.append(at)
		dummy(b,at)
	b.burst(true)
	for f in 151:
		b.time+=DT
		b.fade_ink(DT)
		if layout>0:
			king.pos=Vector2.from_angle(.0173*f)*4.72
			king.delta=king.pos.length_squared()
		for j in positions.size():
			var v=b.active[j+1]
			v.pos=positions[j].rotated(-.0068*f)
			v.delta=v.pos.distance_squared_to(b.p)
		b.special(DT)
		b.vault.tick(b,DT)
		b.deliver(DT)
	var result=[king.max_hp-king.hp,b.total_damage[id]]
	if king.stun>.0 or king.leap>.0:failures.append("boss control "+str(id))
	return result

func _initialize():
	planned()
	for i in range(18,42):
		var variants=[]
		for layout in 3:variants.append(moving(i,layout))
		print("MOBILE ",i," ",variants)
		if variants[0][0]<=0 or variants[2][1]<=0:failures.append("dark cast "+str(i))
	print("Tactical errors ",failures)
	quit(0 if failures.is_empty() else 1)
