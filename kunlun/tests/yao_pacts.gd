extends SceneTree
## Fixed positions. Recreate the same fight before changing a single decision.
const Battle=preload("res://scripts/combat.gd")
const Bestiary=preload("res://scripts/bestiary.gd")
const Pact=preload("res://scripts/yao_pacts.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var count=0

func setup():
	var b=Bestiary.new(world,62481)
	b.mobs.clear()
	b.p=Vector2.ZERO
	return b

func foe(b,id:int,distance:float=5.):
	var v=b.create_species(id,Vector2(minf(distance,b.CAST_RANGE[id]-.17),.0))
	v.cooldown=.0
	return v

func advance(b,frames:int):
	for i in frames:
		b.time+=DT
		b.shield=maxf(.0,b.shield-DT)
		b.dash=maxf(.0,b.dash-DT)
		b.advance_hostiles(DT)

func casts():
	for id in range(16,28):
		var b=setup()
		var v=foe(b,id)
		advance(b,1)
		assert(v.attack_count==1 and v.winding>.0)
		advance(b,floori((v.winding-.087)*60.))
		assert(b.hp==100.,"early hit "+str(id))
		advance(b,62)
		if id==Pact.STELE:assert(b.hp==100.)
		elif id==Pact.BEACON:assert(b.pacts.offspring.size()==3)
		elif id==Pact.WAX:assert(b.hp<100. and b.wild_casts.size()==1)
		else:assert(b.hp<100.,"expected contact "+str(id))
		print(id," ",b.BEAST_NAMES[id]," hp ",b.hp)
		b.clear_wild()
		assert(not b.pacts.offspring and not b.pacts.raised and not b.pacts.saved and not b.pacts.digging)
		count+=1

func guard():
	for break_it in [false,true]:
		var b=setup()
		var host=foe(b,Pact.STELE)
		var friend=b.create(b.FANG,Vector2(5.,1.4))
		friend.lock=10.
		friend.hp=100
		advance(b,37)
		assert(b.pacts.saved.has(friend.id))
		if break_it:b.strike(host,2.,.0,b.BARE)
		b.strike(friend,10.,.0,6)
		assert(friend.hp==(90 if break_it else 97))
		count+=1
	for break_it in [false,true]:
		var b=setup()
		var v=foe(b,Pact.MONK)
		advance(b,10)
		b.strike(v,5.,.0,6,false,.0)
		assert(b.wild_casts[0].radius>4. and b.wild_casts[0].damage==10)
		if break_it:b.strike(v,1.,.0,b.BARE,true,.0)
		advance(b,54)
		assert((b.hp==100.)==break_it)
		count+=1
	var b=setup()
	var box=foe(b,Pact.SCABBARD)
	advance(b,10)
	for i in 4:b.strike(box,1.,.0,0,false,.0)
	assert(b.warnings[0].number==5)
	b.strike(box,1.,.0,0,true,.0)
	assert(b.warnings[0].number==1)
	advance(b,52)
	assert(b.missiles.size()==1)
	count+=1

func evade():
	var wax=setup()
	foe(wax,Pact.WAX)
	advance(wax,14)
	wax.p=Vector2(-2.5,.0)
	advance(wax,81)
	assert(wax.hp==100.)
	count+=1
	for mode in range(4):
		var b=setup()
		var leech=foe(b,Pact.LEECH)
		leech.hp=2
		advance(b,25)
		if mode==1:b.p=Vector2(-3.,.0)
		elif mode==2:b.dash=.65
		elif mode==3:b.shield=.61
		advance(b,25)
		assert((leech.hp>2)==(mode==0))
		assert((b.hp<100.)==(mode==0))
		count+=1
	for sprint in [false,true]:
		var b=setup()
		foe(b,Pact.CIVET)
		if sprint:b.dash=1.
		advance(b,44)
		assert((b.push.length()>.0)!=sprint and b.push.length()<7.)
		count+=1
	var b=setup()
	var marten=foe(b,Pact.MARTEN)
	advance(b,27)
	assert(marten.ward>0. and b.pacts.submerged(marten))
	var hp=marten.hp
	b.strike(marten,900.,.0)
	assert(marten.hp==hp)
	marten.stun=.921
	advance(b,31)
	assert(not b.pacts.submerged(marten) and marten.ward==.0 and b.hp==100.)
	count+=1
	b=setup()
	var bat=foe(b,Pact.BAT)
	advance(b,41)
	assert(bat.pos.x<-.1)
	var first=b.hp
	advance(b,41)
	assert(bat.pos.x>3.71 and b.hp<first)
	count+=1
	b=setup()
	var shell=foe(b,Pact.CLAM)
	var before=shell.hp
	b.strike(shell,10.,.0,6,false,.0)
	assert(shell.hp==before-4)
	advance(b,60)
	assert(shell.pos.length()<.2)
	before=shell.hp
	b.strike(shell,10.,.0,6,false,.0)
	assert(shell.hp==before-10)
	count+=1

func summons():
	for id in [Pact.WAX,Pact.BEACON,Pact.HUNTSMAN]:
		var b=setup()
		var v=foe(b,id)
		if id==Pact.WAX:b.strike(v,5000.,.0)
		advance(b,58)
		assert(b.pacts.offspring.size()==(3 if id==Pact.BEACON else 2))
		var kills=b.kills
		var award=b.energy
		var unit=b.pacts.offspring.values()[0].body
		b.strike(unit,10000.,.0)
		assert(not unit.alive and kills==b.kills and b.energy==award)
		v.cooldown=1000.
		advance(b,288)
		assert(b.pacts.offspring.is_empty() and not b.pacts.waiting)
		count+=1
	var b=setup()
	for i in 50:b.pacts.spawn(b,[Pact.WAX,Vector2(73.,74.),.0])
	assert(b.pacts.offspring.size()==Pact.LIMIT)
	for item in b.pacts.offspring.values():
		assert(item.body.pos.x<=world.LIMIT and item.body.pos.y<=world.LIMIT)
	b.clear_wild()
	assert(not b.pacts.offspring)
	b=setup()
	for i in b.CAP-2:b.create(b.FANG,Vector2(8.+i*.03,.0))
	for i in 9:b.pacts.spawn(b,[Pact.WAX,Vector2(5.,5.),.0])
	assert(b.mobs.size()<b.CAP)
	count+=1

func temporary_score():
	for source in [Pact.WAX,Pact.BEACON,Pact.WHISTLE]:
		var b=Battle.new(world,3967)
		b.mobs.clear()
		b.next_pack=500.
		b.next_wave=500.
		b.next_elite=500.
		b.time=63.
		b.pacts.spawn(b,[source,Vector2(4.,.0),PI])
		var item=b.pacts.offspring.values()[0]
		var v=item.body
		var scores=[b.kills,b.chain,b.energy,b.kit.xp,b.kit.grade,b.loot_index,b.downed_by[0],b.total_damage[0]]
		var studied=b.get("studied_mobs").duplicate() if "studied_mobs" in b else {}
		var hp=v.hp
		b.strike(v,.25,.0,0)
		assert(v.hp==hp and item.integrity==hp-1)
		b.strike(v,10000.,.0,0)
		assert(v.gone and v.hp>0)
		assert(scores==[b.kills,b.chain,b.energy,b.kit.xp,b.kit.grade,b.loot_index,b.downed_by[0],b.total_damage[0]])
		if "studied_mobs" in b:assert(b.get("studied_mobs")==studied)
		count+=1
	for expire in [true,false]:
		var b=setup()
		b.pacts.spawn(b,[Pact.WAX,Vector2(3.,.0),PI])
		var item=b.pacts.offspring.values()[0]
		item.body.pos=b.p
		if expire:item.end=b.time
		else:b.strike(item.body,10000.,.0)
		advance(b,1)
		assert(b.hp==100. and not b.mobs and not b.pacts.offspring)
		count+=1
	for id in [Pact.MONK,Pact.SCABBARD]:
		var b=setup()
		var v=foe(b,id)
		advance(b,49)
		assert(v.winding>.0 and v.winding<.22)
		b.strike(v,1.,.0,0,false,.0)
		assert(b.pacts.raised[v.id].count==0)
		if id==Pact.MONK:assert(is_equal_approx(b.wild_casts[0].radius,3.681))
		else:assert(b.warnings[0].number==1)
		count+=1

func _initialize():
	casts()
	guard()
	evade()
	summons()
	temporary_score()
	assert(count==38)
	print("PASS ",count," regional enemy casts, counters, leech and summon limits")
	quit()
