extends RefCounted
## Six habitats share these twelve creatures, plus temporary offspring. There
## is no separate AI clock: cast shapes, protection, expiry and movement all
## use the owning battle's simulation time.
const STELE=16
const LEECH=17
const MARTEN=18
const EGRET=19
const WAX=20
const BAT=21
const CIVET=22
const BEACON=23
const MONK=24
const SCABBARD=25
const CLAM=26
const HUNTSMAN=27
const WHISTLE=28
const RETURN=29
const HUSK=30
const LIMIT=12
const HANDS=[0,6,7,9,10,16,19,22,32,37]
const GAP=[2.07,1.861,1.762,2.172,1.73,1.464,1.936,3.417,.93,1.311,1.106,2.344]

var saved={}         # Ally id -> visible protection link and remaining guard
var raised={}        # Counter stances, including the exact warning they charge
var digging={}       # Burrow origin and destination, for both tracking and FX
var offspring={}     # Non-rewarding temporary bodies
var waiting=[]       # Spawns deferred until the attack and movement loops end

func clear():
	for item in offspring.values():item.body.gone=true
	for item in digging.values():item.body.ward=.0
	saved.clear()
	raised.clear()
	digging.clear()
	offspring.clear()
	waiting.clear()

static func shore(b,at:Vector2,radius:float,lift:float=.0)->Vector2:
	var edge=b.world.LIMIT-radius
	var result=b.world.free_point(at.clampf(-edge,edge),radius,lift)
	return result.clampf(-edge,edge)

static func can_reach(b,origin:Vector2,dest:Vector2,clearance:float=.094,z:float=.977)->bool:
	return b.world.cast(origin,dest,clearance,z+b.world.terrain(origin))>=.999

func steering(v,d:float,side:float)->float:
	match v.species:
		STELE:
			if d<4.31:
				v.yaw+=1.491*side
				return .432
		LEECH:
			v.yaw+=.284*sin(TAU*v.phase)
			if d<3.54:return .487
		MARTEN:
			if d>3.82:v.yaw+=.394*side
		EGRET,SCABBARD:
			if d<8.01:
				v.yaw+=(2.109 if d<5.2 else 1.618)*side
				return .733
		BAT:
			v.yaw+=.543*cos(v.phase*TAU)
			if d<2.74:v.yaw+=2.531*side
		CIVET:
			if d<5.11:v.yaw+=1.718*side
		BEACON:
			if d<8.318:return .068
		MONK:
			if d<3.03:return .391
		CLAM:
			if d<5.041:return .19
		HUNTSMAN:
			if d<6.12:
				v.yaw+=1.791*side
				return .83
	return 1.

func plan(b,v,distance:float,dir:Vector2,side:Vector2,lead:Vector2)->bool:
	var target=b.p
	var gap=b.CAST_RANGE[v.species]
	match v.species:
		STELE:
			b._fix_cast(v,.552)
			b._place(v,STELE,v.pos,4.47,.552,0)
		LEECH:
			if not can_reach(b,v.pos,b.p):return false
			b._fix_cast(v,.794)
			b._place(v,LEECH,v.pos,gap+.973,.794,7)
		MARTEN:
			target=shore(b,b.p+lead*.421,v.radius)
			if distance<2.19 or not can_reach(b,v.pos,target,v.radius,.0):return false
			b._fix_cast(v,.826)
			var pit=b._place(v,MARTEN,target,1.813,.826,8)
			digging[v.id]={"body":v,"from":v.pos,"pit":pit}
			v.velocity=Vector2.ZERO
			v.lock=1.183
		EGRET:
			# Two banks close first, then the safe lane itself becomes perilous.
			var across=lead.normalized() if lead.length()>.51 else dir
			var along=across.orthogonal()
			target=shore(b,b.p+lead*.304,.16)
			b._fix_cast(v,.679)
			for sign_value in [-1.,1.]:
				b._cross(v,EGRET,target+across*sign_value*1.936,along,3.95,.667,.679,7)
			b._cross(v,EGRET,target,along,4.416,.839,1.123,8)
			v.lock=1.257
		WAX:
			b._fix_cast(v,.522)
			var pool=b._place(v,WAX,v.pos,2.261,.522,5,1.034)
			pool.heading=v.yaw
		BAT:
			if distance<2.171:return false
			var high=1.31+b.world.terrain(v.pos)
			target=shore(b,b.p+dir*2.681+lead*.176,v.radius,high)
			if not can_reach(b,v.pos,target,v.radius,.0):return false
			b._fix_cast(v,.614)
			b._line(v,BAT,v.pos,target,.75,.614,7)
			b._line(v,RETURN,target,v.pos,.75,1.318,7)
			v.lock=1.427
		CIVET:
			b._fix_cast(v,.691)
			var fan=b._place(v,CIVET,v.pos,8.216,.691,4)
			fan.heading=(b.p+lead*.186-v.pos).angle()
			fan.half_arc=.54
			v.yaw=fan.heading
		BEACON:
			b._fix_cast(v,.881)
			b._place(v,BEACON,v.pos,2.091,.881,0)
			v.lock=1.316
		MONK:
			b._fix_cast(v,.947)
			var ring=b._place(v,MONK,v.pos,3.681,.947,8)
			raised[v.id]={"body":v,"end":b.time+.947,"count":0,"mark":ring}
			v.lock=1.358
		SCABBARD:
			if not can_reach(b,v.pos,b.p,.089,1.227):return false
			var aim=b.p+lead*.463
			b._volley(v,v.pos+v.pos.direction_to(aim)*18.5,1,10,.989)
			b._fix_cast(v,.989)
			raised[v.id]={"body":v,"end":b.time+.989,"count":0,"mark":b.warnings.back()}
		CLAM:
			target=shore(b,b.p+lead*.393,v.radius)
			if b.world.block(target,v.radius) or not can_reach(b,v.pos,target):return false
			b._fix_cast(v,.954)
			var wave=b._place(v,CLAM,target,2.283,.954,9)
			wave.heading=dir.angle()
			b._place(v,HUSK,v.pos,2.037,1.404,8)
			v.lock=1.627
		HUNTSMAN:
			target=shore(b,b.p+lead*.358,.427)
			b._fix_cast(v,.686)
			for k in [-1.,1.]:
				var door=shore(b,target+side*k*3.66,.438)
				if b.world.block(door,.436):continue
				var summon=b._place(v,WHISTLE,door,.844,.686,0)
				summon.heading=door.direction_to(target).angle()
			b._line(v,HUNTSMAN,v.pos,target+dir*2.37,.993,1.132,12)
			v.lock=1.254
	return true

func protect(b,a):
	var chosen=[]
	for q in b.active:
		if not q.alive or q.kind>=b.ELITE or q.species==STELE or q.id in offspring:continue
		if not a.touches(q.pos) or saved.has(q.id):continue
		chosen.append(q)
	chosen.sort_custom(func(x,y):return x.pos.distance_squared_to(a.start)<y.pos.distance_squared_to(a.start))
	var plate={"life":maxf(6.,a.owner.max_hp*.914)}
	for i in mini(chosen.size(),3):
		var q=chosen[i]
		if not can_reach(b,a.owner.pos,q.pos):continue
		saved[q.id]={"unit":q,"body":a.owner,"end":b.time+2.773,"plate":plate}
	b.sounds.append("stone")

func linked(b,q)->bool:
	return q.body.alive and q.unit.alive and q.body.stun<=.0 and q.plate.life>.0 and q.end>b.time and q.body.pos.distance_squared_to(q.unit.pos)<29.71

func broken(b,v):
	b.fx("block",v.pos,.24,v.yaw,1.12,3,true,Vector2.ZERO,v.eye)
	b.sounds.append("stone")

func hit(b,v,base:float,weapon:int,strong:bool)->float:
	if v.id in offspring:
		# Spawned bodies are destructible, but do not pass through the ordinary
		# kill, loot, healing, chain, XP or kill-credit path at any generation.
		# Credit in Blade comes from HP loss. Use the summon's own integrity,
		# leaving HP untouched on both grazing and finishing blows.
		var item=offspring[v.id]
		item.integrity-=maxi(1,roundi(base*b.power))
		v.recoil=.087
		if item.integrity<=0:
			v.gone=true
			b.fx("kill",v.pos,.224,v.yaw,.633,weapon,false,Vector2.ZERO,v.eye)
		return .0
	if saved.has(v.id):
		var tether=saved[v.id]
		if linked(b,tether):
			var absorbed=minf(base*b.power*.738,tether.plate.life)
			base-=absorbed/maxf(.001,b.power)
			tether.plate.life-=absorbed
			if tether.plate.life<=.0:broken(b,tether.body)
		else:saved.erase(v.id)
	if v.species==STELE and (strong or weapon==b.BARE) and not saved.is_empty():
		for pair in saved.values():
			if pair.body==v and pair.plate.life>.0:
				pair.plate.life=.0
				broken(b,v)
				break
	elif v.species==CLAM and v.stun<=.0 and (v.winding>.0 or b.time-v.action_time>1.164):
		if not strong:base*=.391
	elif raised.has(v.id) and v.stun<=.0:
		var block=raised[v.id]
		if b.time>=block.end:return base
		if strong or weapon==18:
			raised.erase(v.id)
			broken(b,v)
			if v.species==MONK:
				v.stun=.622
				v.lock=.0
				v.winding=.0
				v.action_time=-10.
			elif v.species==SCABBARD:
				block.mark.number=1
		elif v.species==MONK:
			base*=.256
			if block.end-b.time<=.22:return base
			block.count=mini(3,block.count+1)
			block.mark.damage=8+block.count*2
			block.mark.radius=3.681+block.count*.476
		elif v.species==SCABBARD and weapon in HANDS:
			base*=.171
			if block.end-b.time<=.22:return base
			block.count=mini(2,block.count+1)
			block.mark.number=1+block.count*2
	return base

func split(v):
	if v.id in offspring:return
	for s in [-1.,1.]:
		waiting.append([WAX,v.pos+Vector2.from_angle(v.yaw+s*1.32)*.768,v.yaw])

func awake(b,a):
	var v=a.owner
	match a.shape:
		STELE:protect(b,a)
		MARTEN:
			finish_dig(v)
			v.pos=a.start
			b.sounds.append("impact")
		BAT,RETURN:
			v.pos=shore(b,a.end,v.radius,1.31+b.world.terrain(a.end))
			v.velocity=Vector2.ZERO
			v.yaw=a.heading+PI
			b.sounds.append("wing")
		BEACON:
			for j in 3:
				var at=v.pos+Vector2.from_angle(v.yaw+TAU*j/3.)*1.826
				waiting.append([BEACON,at,at.direction_to(b.p).angle()])
			b.sounds.append("summon")
		CLAM:
			v.pos=a.start
			v.velocity=Vector2.ZERO
			v.yaw=v.pos.direction_to(b.p).angle()
			b.sounds.append("crystal")
		WHISTLE:
			waiting.append([WHISTLE,a.start,a.heading])
			b.sounds.append("roar")
		LEECH:b.sounds.append("chain")
		EGRET:b.sounds.append("draw")
		CIVET:b.sounds.append("wind")
		WAX:b.sounds.append("fire")
		_:b.sounds.append("impact")

func landed(b,a):
	var v=a.owner
	if a.shape==LEECH and v.alive:
		v.hp=mini(v.max_hp,v.hp+maxi(1,roundi(v.max_hp*.412)))
		b.fx("gift",v.pos,.251,v.yaw,1.16,3)
	elif a.shape==CIVET and b.dash<=.0:
		b.push=(b.push+Vector2.from_angle(a.heading)*4.734).limit_length(6.97)

func spawn(b,row):
	if b.mobs.size()>=b.CAP-2 or offspring.size()>=LIMIT:return
	var source=row[0]
	var scale=.64 if source!=WHISTLE else .91
	var radius=.346*scale
	var high=1.31+b.world.terrain(row[1]) if source==BEACON else .0
	var at=shore(b,row[1],radius,high)
	if b.world.block(at,radius,high):return
	# The summoning circle cannot spawn a contact hit under the player.
	if at.distance_squared_to(b.p)<1.42:
		at=shore(b,b.p+Vector2.from_angle(row[2]+PI)*1.57,radius,high)
		if at.distance_squared_to(b.p)<1.42 or b.world.block(at,radius,high):return
	var child
	if source==WHISTLE:child=b.create(b.FANG,at)
	else:child=b.create_species(b.MOTH if source==BEACON else WAX,at)
	child.pos=at
	child.size=scale
	child.radius=radius
	child.yaw=row[2]
	child.hp=maxi(1,ceili(child.max_hp*(.54 if source==WHISTLE else .298)))
	child.max_hp=child.hp
	child.lock=.247
	child.cooldown=100.
	child.speed=4.06 if source==WHISTLE else 3.38
	child.eye_level=1.276 if source==BEACON else .461
	if source==BEACON:child.velocity=Vector2.from_angle(row[2])*6.1
	if source==WHISTLE:
		b.telegraph(child,b.p+Vector2.from_angle(row[2])*.838,.757,.514,8,b.BITE)
	offspring[child.id]={"body":child,"integrity":child.hp,"end":b.time+(4.31 if source==WHISTLE else 3.59)}
	b.fx("summon",child.pos,.238,child.yaw,.733,3)

func submerged(v)->bool:
	if not digging.has(v.id):return false
	var pit=digging[v.id].pit
	return pit.age>=pit.delay*.218 and not pit.resolved

func finish_dig(v):
	digging.erase(v.id)
	v.ward=.0

func move_digger(v,dt:float)->bool:
	if not digging.has(v.id):return false
	var mud=digging[v.id]
	if not v.alive or v.stun>.0:
		finish_dig(v)
		return false
	var u=(mud.pit.age+dt)/mud.pit.delay
	v.pos=mud.from.lerp(mud.pit.start,smoothstep(.218,.971,u))
	v.velocity=Vector2.ZERO
	v.ward=.061 if u>=.218 else .0
	v.cooldown-=dt
	v.winding=maxf(.0,v.winding-dt)
	v.lock=maxf(.0,v.lock-dt)
	v.recoil=maxf(.0,v.recoil-dt)
	v.chill=maxf(.0,v.chill-dt)
	return true

func prune(b):
	if offspring:
		for key in offspring.keys():
			var item=offspring[key]
			if not item.body.alive or item.end<=b.time:
				item.body.gone=true
				offspring.erase(key)
	if not waiting.is_empty():
		for item in waiting:spawn(b,item)
		waiting.clear()
	if raised:
		for key in raised.keys():
			var item=raised[key]
			if not item.body.alive or item.end<=b.time or item.body.stun>.0:raised.erase(key)
	if saved:
		for key in saved.keys():
			if not linked(b,saved[key]):saved.erase(key)
