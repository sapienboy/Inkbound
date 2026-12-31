extends RefCounted
## Timed attacks by ordinary wolves and birds. A telegraph locks the route.
## Interrupting or killing the attacker cancels the attack in resolve_threats.
const PINCER=0
const FAN=1
const LANES=2
const MIXED=3
const GATE=4
const RELAY=5
const NAMES=["双狼夹扑","交错飞羽","横列截路","狼鸦合围","双狼锁门","三才连扑"]
const HINT=["横移避开交点","从箭雨的空隙穿过","从两道红线之间穿过","先避狼扑，再躲飞羽","先走中间，再侧身躲飞羽","三狼依次扑来，斜退或反斩"]
const ORDER=[[PINCER,FAN,PINCER,LANES],[LANES,FAN,PINCER,MIXED],[FAN,MIXED,GATE,PINCER],
 [MIXED,PINCER,GATE,LANES],[GATE,MIXED,RELAY,FAN],[RELAY,LANES,GATE,MIXED]]
const PAY=3
var counters=0
var last_broken=-1
var answer=-1
var opportunity=-1
var sent=0
var mode=-1
var caption=.0
var launched=0
var warned=0
var cuts=0
var reward_left=.0

func clear():
	answer=-1
	opportunity=-1
	mode=-1
	caption=.0
	reward_left=.0

func plan(b)->int:
	if b.boss or b.ridge.choice>=0 or b.chap_time<16. or b.remaining<4.:return -1
	if b.blockade.wait>.0 or b.byway.active or b.wild_casts.size()+b.warnings.size()>5:return -1
	if b.chapter==0 and b.wave_id%2==1:return -1
	var row=ORDER[b.chapter%6]
	var n=floori(b.wave_id*.5) if b.chapter==0 else b.wave_id
	return row[posmod(n-1,row.size())]

func start(b,pattern:int,count:int)->int:
	if pattern<0 or pattern>=NAMES.size():return 0
	var total=mini(count,mini(b.CAP-b.mobs.size(),2 if pattern in [PINCER,FAN] else 3))
	if total<3 and pattern in [GATE,RELAY]:pattern=PINCER
	if total<2:return 0
	# A fixed line of flight leaves the original position safe to revisit.
	# Try real openings if this bank, pier or clump of trees is in the way.
	var forward=Vector2.from_angle(b.travel)
	var side=forward.orthogonal()
	var pace=b.momentum.limit_length(6.7)
	var rise=smoothstep(14.,1070.,b.time)
	var n=0
	var plans=[]
	for i in total:
		var hand=1. if i%2==0 else -1.
		var bird=pattern==FAN or pattern in [MIXED,GATE] and i==2
		var distance=10.34 if bird else 8.61
		var angle=b.travel+hand*(1.09 if bird else 1.39)
		var delay=.74-.16*rise+.133*i
		var offset=Vector2.ZERO
		if pattern==LANES:
			offset=side*float(i-1)*3.52
			angle=b.travel
			delay=.83-.14*rise+.057*absf(i-1)
		elif pattern==MIXED and bird:
			angle=b.travel+PI*.867
			delay=1.074-.143*rise
		elif pattern==GATE:
			# Two parallel charges first. A slower feather then crosses
			# the empty aisle. All three endpoints lock at the tell.
			angle=b.travel
			if bird:
				distance=12.13
				delay=.836
			else:
				offset=side*hand*2.84
				delay=.831-.178*rise
		elif pattern==RELAY:
			angle=b.travel+.47+i*TAU/3.
			delay=.792-.163*rise+.236*i
			distance=8.08+.43*i
		var source=b.opening(b.p+offset,distance,angle,.48)
		if source.distance_squared_to(b.p)<25.:continue
		var t=delay+(.79 if bird else .317)
		if i==0 and pattern in [PINCER,FAN]:t*=.12
		var aim=b.p+pace*t+offset
		if pattern==GATE:
			aim=b.p+offset-forward*(1.2 if bird else 3.52)
			if (source-b.p).dot(forward)<5. or absf((source-b.p-offset).dot(side))>.72:continue
		elif pattern==RELAY:
			aim=b.p+pace*([.0,.583,1.041][i])
		if not bird:aim+=source.direction_to(aim)*1.79
		aim=source+(aim-source).limit_length(16.9 if bird else 13.89)
		if b.world.cast(source,aim,.112 if bird else .427,1.28 if bird else .0)<.71:continue
		plans.append([source,aim,bird,delay])
	# A broken flank must not advertise a misleading safe route. Use an
	# existing two-member attack instead, never put a wolf through a wall.
	if pattern in [GATE,RELAY] and plans.size()!=3:return start(b,PINCER,count)
	for plan_ in plans:
		var source=plan_[0]
		var aim=plan_[1]
		var bird=plan_[2]
		var delay=plan_[3]
		var v=b.create(b.CROW if bird else b.FANG,source)
		v.hunt=b.wave_id
		v.champion=true
		v.size*=1.17
		v.max_hp=roundi(v.max_hp*(2.06+(1.21+2.58*rise)*b.ferocity))
		v.hp=v.max_hp
		v.cooldown=delay+1.18
		v.brace=b.time+delay
		v.touch_after=v.brace
		v.yaw=(aim-v.pos).angle()
		b.telegraph(v,aim,.25 if bird else .686,delay,8 if bird else 10,b.FEATHER if bird else b.BITE)
		var w=b.warnings.back()
		w.volley=true
		if bird:w.number=1 if pattern==GATE else 3
		n+=1
	if n:
		mode=pattern
		caption=1.28
		launched+=1
		warned+=n
	return n

func find_counter(b)->int:
	for w in b.warnings:
		if w.owner.hunt<=last_broken or w.owner.hunt<0 or not w.owner.alive or w.owner.stun>0.:continue
		if w.kind!=b.BITE or w.life-w.age>.29:continue
		var nearest=Geometry2D.get_closest_point_to_segment(b.p,w.owner.pos,w.p)
		if nearest.distance_to(b.p)<b.rush_radius(w.owner,w.r):return w.owner.hunt
	for m in b.missiles:
		var number=m.get("hunt",-1)
		if number<0 or number<=last_broken:continue
		var ahead=Geometry2D.get_closest_point_to_segment(b.p,m.p,m.p+m.vec*.264)
		if ahead.distance_squared_to(b.p)<.369 and b.world.cast(m.p,b.p,.1,m.z)>=.999:
			return number
	for v in b.active:
		if v.hunt<=last_broken or v.hunt<0 or not v.alive or v.leap<=.0:continue
		if v.pos.distance_squared_to(b.p)<13.1 and (b.p-v.pos).dot(Vector2.from_angle(v.yaw))>0.:
			return v.hunt
	return -1

func riposte(b):
	if answer<0 or answer<=last_broken:return
	last_broken=answer
	answer=-1
	opportunity=-1
	counters+=1
	reward_left=1.54
	caption=.0
	if counters%PAY==0:b.kit.dust+=1
	for i in range(b.missiles.size()-1,-1,-1):
		var m=b.missiles[i]
		if m.get("hunt",-1)==last_broken:
			b.fx("block",m.p,.23,m.angle,.83,b.BARE,true,Vector2.ZERO,.83)
			b.missiles.remove_at(i)
	# A clean dodge calls a sword against every surviving member of this
	# formation. It is still possible for terrain to intercept the sword.
	for v in b.active:
		if v.hunt!=last_broken or not v.alive:continue
		v.brace=.0
		v.stun=maxf(.52,v.stun)
		v.leap=.0
		v.lift=.0
		b.blade(b.p,v,2.32+b.world.terrain(b.p),64.+b.kit.mastery*16.,true,-.75 if v.id%2 else .75,.207,false,b.BARE)
		cuts+=1
	b.fx("counter",b.p,.395,b.dash_angle,2.47,b.BARE,true)
	b.sounds.append("counteredge")

func tick(dt:float):
	caption=maxf(.0,caption-dt)
	reward_left=maxf(.0,reward_left-dt)
