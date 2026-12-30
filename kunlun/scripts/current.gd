extends RefCounted
## Read the same ground masks as the landscape. An actual walked segment primes a
## single return cut. Its trail is also the area used for collision and afterglow.
const Layout=preload("res://scripts/district_layout.gd")
const TITLES=["","裂冰","斩竹","枫火","走雷","镇山","返锋"]
const CALLS=["","icepath","bamboo","redmaple","stream","stomp","ripcut"]
const ICE=1
const REED=2
const MAPLE=3
const RIVER=4
const STONE=5
const EDGE=6
const HOLD=2.1
const RECOVER=5.5
var map=Layout.new()
var under=0
var capture=0
var from=Vector2.ZERO
var tip=Vector2.ZERO
var ready=0
var used=0
var ready_for=.0
var cool=.0
var return_at=.0
var history=[]
var pending=false
var requested=false
var perfect=false
var combos=0
var redirected=0
var connected=0

func type_of(chapter:int,zone:int):
	var c=chapter%6
	if zone==Layout.BRIDGE or zone==Layout.ALTAR:return STONE
	if zone in [Layout.SHALLOW,Layout.RIVER]:return ICE if c in [0,5] else RIVER
	if zone==Layout.GROVE:return MAPLE if c==2 else REED
	if zone==Layout.ROAD and c==5:return EDGE
	return 0

func begin(b):
	from=b.p
	pending=true
	requested=false
	perfect=b.riposte
	capture=0 if cool>0. else type_of(b.chapter,map.zone_at(b.chapter,from))

func moved(b):
	under=map.zone_at(b.chapter,b.p)
	if not pending:return
	if cool<=.0:
		var kind=type_of(b.chapter,under)
		if kind:capture=kind
	if b.byway.active and b.byway.selection==0 and cool<=.0 and from.distance_squared_to(b.byway.spots[0])<=33.64:capture=EDGE
	if b.dash>0.:return
	pending=false
	if perfect and not capture and cool<=.0:capture=EDGE
	if capture and from.distance_squared_to(b.p)>1.96:
		tip=b.p
		ready=capture
		ready_for=HOLD
		b.sounds.append("windup")
		if requested:invoke(b)

func offer(b)->bool:
	# An early tap during the dash is buffered only when the ground qualifies.
	if pending and capture and cool<=.0:
		requested=true
		return true
	if ready and ready_for>0.:
		invoke(b)
		return true
	return false

func invoke(b):
	used=ready
	ready=0
	ready_for=.0
	combos+=1
	b.terrain_hits+=1
	cool=RECOVER
	requested=false
	return_at=.066
	var back=tip.direction_to(from)
	var dest=b.stop_at(tip,from+back*(3.92 if used==EDGE else 1.56))
	var main={"a":tip,"z":dest,"mode":used,"life":.481,"age":.0,"wait":return_at,"fired":false,"power":1.,"width":1.47,"branch":0,"seen":[]}
	history.append(main)
	if used==REED or used==EDGE:
		var side=back.orthogonal()
		var mid=tip.lerp(dest,.64)
		for i in [-1,1]:
			var q=main.duplicate(false)
			q.a=mid
			q.z=b.stop_at(mid,mid+(side*i+back*.32)*4.7)
			q.branch=i
			q.width=.971
			q.wait+=.081
			q.power=.74
			history.append(q)
	if used==MAPLE:
		for j in 3:
			var q=main.duplicate(true)
			q.a=tip.lerp(dest,(j+.5)/3.)
			q.z=q.a
			q.width=2.18
			q.wait+=.189+.132*j
			q.power=.68
			q.branch=j+1
			history.append(q)
	if used==STONE:main.width=2.724
	if used==RIVER:main.width=2.11
	if b.byway.bonuses>0:
		b.byway.bonuses-=1
		if b.byway.selection==1:
			b.repel_missiles(true)
			b.fx("gift",tip,.391,.0,4.36,16,true)
		else:
			var n=0
			for v in b.shortlist(tip,13.):
				if b.stop_at(tip,v.pos).distance_squared_to(v.pos)>.04:continue
				b.blade(tip,v,1.69+b.world.terrain(tip),69.+b.kit.mastery*12.,true,-1.19+n*2.38,.226,false,b.BARE)
				n+=1
				if n==2:break
	if b.ultimate<=0. and not b.swing and not perfect:b.act("back",.318,back.angle())

func connect_lightning(b,x,weight:float):
	var pivot=x.z
	for i in 6:
		var distance=5.27*5.27
		var next
		for enemy in b.active:
			if not enemy.alive or enemy.id in x.seen:continue
			var near=pivot.distance_squared_to(enemy.pos)
			if near>distance:continue
			if b.world.cast(pivot,enemy.pos,.066,b.world.terrain(pivot)+1.)<.998:continue
			next=enemy
			distance=near
		if not next:return
		x.seen.append(next.id)
		b.fx("arc",pivot,.216,.0,.55,1,true,next.pos,.786)
		b.strike(next,weight*(1.-i*.072),(next.pos-pivot).angle(),b.BARE,false,.753)
		pivot=next.pos
		if map.zone_at(b.chapter,pivot) not in [Layout.SHALLOW,Layout.RIVER] and i>=2:break

func impact(b,x):
	var damage=(48.+9.*b.kit.mastery+6.6*b.chapter)*x.power
	var n=x.seen.size()
	b.sweep_segment(x.a,x.z,x.width,damage,b.BARE,true,1.12,x.seen)
	if x.branch==0:
		b.sounds.append(CALLS[x.mode])
		match x.mode:
			RIVER:connect_lightning(b,x,damage*.738)
			ICE,STONE:
				for v in b.active:
					if not v.alive or v.id not in x.seen:continue
					if x.mode==ICE:v.chill=maxf(v.chill,2.17 if v.kind!=b.KING else .631)
					elif v.kind!=b.KING and v.control_after<=b.time:
						v.stun=maxf(v.stun,.55)
						v.control_after=b.time+1.52
			EDGE:
				b.restore_ultimate(7.)
				b.repel_missiles(false)
	if x.branch==0 and x.seen.is_empty():
		# The initiating dash can arrive after the automatic weapons. In that
		# case a single sliver leaves the end of the cut and pursues a live
		# target. It still needs an unobstructed path from the end of the cut.
		var best
		var cost=INF
		for enemy in b.active:
			if not enemy.alive or enemy.ward>0.:continue
			var d=x.z.distance_squared_to(enemy.pos)
			if d>158.76:continue
			var score=d-128.*float(enemy.kind>=b.ELITE)-37.*float(enemy==b.boss)
			if score>=cost:continue
			if b.world.cast(x.z,enemy.pos,.07,b.world.terrain(x.z)+.98)<.999:continue
			best=enemy
			cost=score
		if best:
			var to=best.pos
			x.seen.append(best.id)
			redirected+=1
			var q=x.duplicate(false)
			q.a=x.z
			q.z=to
			q.branch=8
			q.wait=.0
			q.age=.0
			q.fired=true
			q.width=.44
			q.life=.271
			history.append(q)
			b.strike(best,damage*.92,(to-x.z).angle(),b.BARE,true,1.14)
			if x.mode==ICE:best.chill=maxf(best.chill,1.67)
			elif x.mode==STONE and best.kind!=b.KING and best.control_after<=b.time:
				best.stun=maxf(best.stun,.39)
				best.control_after=b.time+1.52
	if n<x.seen.size():
		if x.branch==0:connected+=1
		b.pause_hit(.21,.021)

func tick(b,dt:float):
	cool=maxf(.0,cool-dt)
	ready_for=maxf(.0,ready_for-dt)
	if ready_for<=.0:ready=0
	for i in range(history.size()-1,-1,-1):
		var x=history[i]
		x.age+=dt
		if not x.fired and x.age>=x.wait:
			x.fired=true
			impact(b,x)
		if x.age>=x.wait+x.life:history.remove_at(i)
