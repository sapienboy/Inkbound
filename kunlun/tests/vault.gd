extends SceneTree
## Supply one relic and fixed, high-life targets to isolate its contribution.
const Battle=preload("res://scripts/combat.gd")
const World=preload("res://scripts/valley.gd")
const Gear=preload("res://scripts/loadout.gd")
const Vault=preload("res://scripts/vault.gd")
const DT=1./60.
var world=World.new()
var failures=[]

func verify(ok:bool,message:String):
	if not ok:failures.append(message)

func arena(id:int,tier:int=3):
	var b=Battle.new(world,964)
	b.mobs.clear()
	b.next_pack=300.
	b.next_elite=300.
	b.next_wave=300.
	b.event_seen=true
	b.kit.boss_at=900.
	b.arc_cd=900.
	b.hp=74.
	b.energy=100.
	if id>=0:
		for k in tier:verify(b.kit.learn_item(id),"learn %d"%id)
	return b

func target(b,kind:int,at:Vector2):
	var v=b.create(kind,at)
	v.lock=400.
	v.hp=500000
	v.max_hp=v.hp
	v.radius=.486
	return v

func subjects(b,duel:bool):
	if duel:
		b.boss=target(b,b.KING,Vector2(3.641,.011))
		b.boss.radius=1.22
	else:
		for i in 26:target(b,b.FANG,Vector2.from_angle(i*2.39996)*(1.722+(i%7)*.97))
	b.advance_hostiles(DT)

func attack(id:int,tier:int,duel:bool):
	var b=arena(id,tier)
	subjects(b,duel)
	for f in 175:b.tick(DT)
	var n=b.total_damage[id]
	verify(n>0 and b.counts[id]>0,"normal %d tier %d king %s damage %d"%[id,tier,str(duel),n])
	b=arena(id,tier)
	subjects(b,duel)
	b.reloads[id]=999.
	verify(b.burst(true) and b.energy==60.,"cast "+str(id))
	for f in 166:b.tick(DT)
	var u=b.total_damage[id]
	verify(u>0 and b.bursts[id]==1,"absolute %d tier %d king %s damage %d"%[id,tier,str(duel),u])
	return [n,u]

func mixed():
	var b=arena(-1)
	subjects(b,false)
	for id in Gear.BARE:
		for level in 3:b.kit.learn_item(id)
	b.kit.stat.rate=2.7
	b.kit.lead(33)
	var order=b.kit.order()
	b.burst()
	var seen=[]
	var peak=0
	var maxfx=0
	for f in 1450:
		for v in b.active:
			v.velocity=Vector2.ZERO
			v.pos=Vector2.from_angle(2.4*v.id)*(2.+v.id%6)
		if b.ultimate>0 and b.ultimate_id not in seen:seen.append(b.ultimate_id)
		b.tick(DT)
		peak=maxi(peak,b.vault.casts.size())
		maxfx=maxi(maxfx,b.events.size())
	print("Rotation ",seen," normals ",b.counts," peak active ",peak," fx ",maxfx)
	var rate=b.counts.slice(6,Gear.BARE).reduce(func(a,c):return a+c,0)*60./1450.
	print("extra normal casts/s ",rate)
	verify(rate>=20. and rate<=24.,"dispatch rate")
	verify(order==seen,"volley order")
	verify(b.counts.slice(0,Gear.BARE).min()>0,"scheduler")
	verify(b.bursts.slice(0,Gear.BARE).min()==1,"chain")
	verify(b.total_damage.slice(0,Gear.BARE).min()>0,"inactive")
	verify(peak<128,"backlog")
	b.clear_relics()
	verify(b.vault.casts.is_empty() and b.paths.is_empty() and b.runes.is_empty() and b.circles.is_empty() and b.linked.is_empty(),"round reset")
	verify(b.kit.level.min()==3,"grades lost")

func interactions():
	var b=arena(18)
	var v=target(b,b.FANG,Vector2(6.,.0))
	v.plated=true
	b.advance_hostiles(DT)
	b.relic_cast(18)
	for f in 9:b.vault.tick(b,DT)
	verify(not v.plated and b.vault.crushed>0,"halberd break")
	b=arena(20)
	v=target(b,b.FANG,Vector2(2.5,.0))
	b.advance_hostiles(DT)
	b.strike(v,1200.,.0,b.BARE)
	verify(b.vault.furnace==90.,"kiln capacity")
	b.relic_cast(20)
	for f in 39:b.vault.tick(b,DT)
	verify(b.vault.furnace==0. and b.total_damage[20]>0,"kiln recycle")
	b=arena(25)
	for j in 3:
		v=target(b,b.FANG,Vector2(3.1,1.7*j))
		v.hp=13000
	b.advance_hostiles(DT)
	b.relic_cast(25)
	for f in 62:b.vault.tick(b,DT)
	verify(b.vault.executions==3 and b.downed_by[25]==3,"lot cull")
	b=arena(31)
	v=target(b,b.FANG,Vector2(2.1,.0))
	b.advance_hostiles(DT)
	b.relic_cast(31)
	v.leap=.4
	b.vault.tick(b,DT)
	verify(v.leap<=0. and v.stun>0.,"shield")
	b=arena(32)
	b.energy=.0
	subjects(b,false)
	b.relic_cast(32,true)
	for f in 175:b.vault.tick(b,DT)
	verify(b.vault.petal_gain>1. and b.vault.petal_gain<13.,"basket cap")
	b=arena(33)
	v=target(b,b.CROW,Vector2(1.666,.0))
	b.advance_hostiles(DT)
	b.relic_cast(33)
	v.pos=Vector2(1.67,-2.68)
	for f in 56:b.vault.tick(b,DT)
	verify(v.pos.distance_to(Vector2(1.666,.0))<.058 and v.stun>0.,"glass rewind")
	b=arena(34)
	subjects(b,true)
	b.relic_cast(34,true)
	for f in 98:b.vault.tick(b,DT)
	verify(b.vault.converted>=1,"fish steam")
	b=arena(37)
	subjects(b,true)
	b.step(Vector2.RIGHT)
	for f in 20:b.tick(DT)
	verify(b.vault.wind_steps==1,"boots")
	b=arena(38)
	subjects(b,false)
	b.missiles.append({"p":Vector2(-3.,.0),"vec":Vector2(12.,0.),"angle":0.,"age":.0,"z":1.,"damage":7})
	b.relic_cast(38,true)
	b.vault.tick(b,DT)
	verify(b.missiles.is_empty(),"whisk")
	b=arena(41)
	b.vault.remember(0)
	b.vault.remember(5)
	subjects(b,true)
	b.relic_cast(41)
	verify(b.vault.duets==1 and b.vault.casts.size()==3,"compass sequence")

func _initialize():
	for id in range(Vault.HALBERD,Gear.BARE):
		var results=[]
		for level in [1,2,3,4,5]:
			results.append([attack(id,level,false),attack(id,level,true)])
		print(id," ",Gear.NAMES[id]," ",results)
	interactions()
	mixed()
	if failures:
		print("FAILED ",failures)
		quit(1)
		return
	print("PASS relic vault")
	quit()
