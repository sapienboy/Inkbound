extends RefCounted
## Two optional sword seals per chapter. Their clock and geometry are separate
## from upgrades, drops and relic dispatch. Proximity is the only input.
const TITLES=["横江","落星","归宗"]
const TIMES=[.315,.62]
const REACH=1.56
const EDGE=5.18
const LINGER=8.
const LENGTH=6.
var slot=0
var offered=0
var taken=0
var answered=0
var damage=0
var kills=0
var mode=0
var seal=Vector2.ZERO
var waiting=.0
var active=.0
var full=.0
var elapsed=.0
var spent=0
var counters_at=0
var planted=.0
var perfect=false
var strokes=[]
var queue=[]
var missed=0
var peak=0

static func density(local:float,duration:float)->float:
	# Eight seconds of pressure before the crest, a thinning wave behind
	# it and a continuous supply of enemies for the combo timer.
	var d=local-duration*(TIMES[0] if local/duration<.473 else TIMES[1])
	if d< -9. or d>25.:return 1.
	return 1.+.13*(smoothstep(-9.,.4,d)-smoothstep(1.,10.,d))-.148*(smoothstep(5.,15.,d)-smoothstep(15.,25.,d))

func clear():
	slot=0
	waiting=.0
	active=.0
	full=.0
	elapsed=.0
	spent=0
	strokes.clear()
	queue.clear()
	perfect=false

func snapshot()->Array:
	return [offered,taken,answered,damage,kills]

func restore(values)->bool:
	if values==null:return true
	if not values is Array or values.size()!=5:return false
	for v in values:
		if not v is int or v<0 or v>99999999999:return false
	if values[0]>12 or values[1]>values[0] or values[2]>values[1]:return false
	offered=values[0]
	taken=values[1]
	answered=values[2]
	damage=values[3]
	kills=values[4]
	missed=offered-taken
	return true

func place(b)->bool:
	var hand=1. if (b.chapter+slot)%2 else -1.
	for delta in [.62,-.68,1.32,-1.61,2.19,-2.34,.0,3.14]:
		var dir=Vector2.from_angle(b.travel+delta*hand)
		var here=b.p+dir*5.34
		if b.world.block(here,.57) or b.world.cast(b.p,here,.36)<.999:continue
		seal=here
		mode=posmod(b.chapter+slot,3)
		waiting=LINGER
		planted=b.time
		counters_at=b.ripostes
		offered+=1
		b.sounds.append("tidecall")
		# A normal telegraphed pack guards the opening. It may be killed or
		# stunned, and can be skipped. No extra charge if a lane is already busy.
		if b.pack.caption<=.0 and b.warnings.size()<3 and b.mobs.size()<=b.CAP-4:
			b.wave_id+=1
			b.pack.start(b,[b.pack.PINCER,b.pack.FAN,b.pack.LANES][mode],3)
			b.next_wave=maxf(b.next_wave,b.time+5.)
		return true
	return false

func collect(b,by_counter:bool):
	taken+=1
	perfect=by_counter
	if perfect:
		answered+=1
		b.kit.dust+=1
	waiting=.0
	full=LENGTH+(2. if perfect else .0)
	active=full
	elapsed=.0
	spent=0
	b.sounds.append("tidedraw")
	b.pause_hit(.416,.03)
	b.fx("gift",seal,.49,.0,3.06,b.BARE,true)
	b.fx("gift",b.p,.52,b.travel,2.34,b.BARE,true)

func record(a:Vector2,z:Vector2,wide:float,duration:float,order:int,fall:bool=false):
	strokes.append({"a":a,"z":z,"r":wide,"life":duration,"age":.0,"n":order,"fall":fall,"style":mode})
	peak=maxi(peak,strokes.size())

func crowd_center(b,near:Array)->Vector2:
	# Sample across the radius. Rapid builds often empty the six metres
	# nearest the player, leaving isolated stragglers ahead of a large flock.
	var best=b.p
	var quality=-1
	var stride=maxi(1,ceili(float(near.size())/22.))
	for i in range(0,near.size(),stride):
		var v=near[i]
		var score=2 if v.kind>=b.ELITE else 0
		for other in near:
			if v.pos.distance_squared_to(other.pos)<12.96:score+=1
		if score<=quality:continue
		if b.stop_at(b.p,v.pos).distance_squared_to(v.pos)>.004:continue
		best=v.pos
		quality=score
	return best

func summon(b):
	var near=b.shortlist(b.p,16.34)
	var center=crowd_center(b,near)
	var aim=b.p.direction_to(center) if center.distance_squared_to(b.p)>.25 else Vector2.from_angle(b.travel)
	var axis=aim.rotated(.23 if spent%2 else -.23)
	var seen=[]
	var power=(53.+b.kit.mastery*14.+b.chapter*13.)*(1.15 if perfect else 1.)
	if spent==0:
		# A first cut clears a landing space, but the sword gives no immunity.
		record(b.p,b.p,5.63,.426,-1)
		b.sweep_segment(b.p,b.p,5.63,power,b.BARE,true,2.12,seen)
	match mode:
		0:
			# Aim the long edge across the densest flank, not past it.
			var side=axis.orthogonal()
			var left=b.stop_at(center,center-side*10.43)
			var right=b.stop_at(center,center+side*10.43)
			if spent%2:
				var swap=right
				right=left
				left=swap
			record(left,right,2.21,.35,spent)
			b.sweep_segment(left,right,2.21,power*1.44,b.BARE,true,1.22,seen)
			var far=b.stop_at(b.p,center+aim*2.68)
			if b.p.distance_squared_to(far)>3.:
				record(b.p,far,1.41,.23,spent)
				b.sweep_segment(b.p,far,1.41,power,b.BARE,true,1.45,seen)
		1:
			var sites=[center]
			for other in near:
				if sites.size()>=3:break
				if other.pos.distance_squared_to(center)<26.6 or (sites.size()>1 and other.pos.distance_squared_to(sites[1])<26.6):continue
				if b.stop_at(b.p,other.pos).distance_squared_to(other.pos)<.004:sites.append(other.pos)
			for j in 3:
				var dest=sites[j] if j<sites.size() else b.stop_at(b.p,b.p+axis.rotated(j*2.094)*5.4)
				queue.append({"p":dest,"at":b.time+.136+.071*j,"force":power*1.27,"n":j})
				record(dest,dest,3.37,.136+.071*j,j,true)
		2:
			for j in 4:
				var origin=b.stop_at(center,center+axis.rotated(j*PI*.5)*11.12)
				if origin.distance_squared_to(center)<.08:continue
				record(origin,center,1.472,.352,j)
				b.sweep_segment(origin,center,1.472,power*1.39,b.BARE,true,.9,seen)
	spent+=1
	b.sounds.append("tidecut"+str(mode))

func advance(b,dt:float):
	for i in range(strokes.size()-1,-1,-1):
		strokes[i].age+=dt
		if strokes[i].age>=strokes[i].life:strokes.remove_at(i)
	if b.chapter>=6 or b.ended or b.kit.gate>=0:return
	if b.boss or b.ridge.choice>=0:
		if waiting>0.:missed+=1
		waiting=.0
		active=.0
		queue.clear()
		return
	if waiting>0.:
		var answered_now=b.ripostes>counters_at or (b.dash>0. and b.riposte and b.last_step>=planted)
		var parry=answered_now and minf(b.evade_from.distance_squared_to(seal),b.p.distance_squared_to(seal))<=EDGE*EDGE
		counters_at=b.ripostes
		if parry or b.p.distance_squared_to(seal)<=REACH*REACH:
			collect(b,parry)
		else:
			waiting=maxf(.0,waiting-dt)
			if waiting<=.0:missed+=1
	if active>0. or queue:
		var before=b.total_damage[b.BARE]
		var ko=b.kills
		if active>0.:
			elapsed+=dt
			active=maxf(.0,full-elapsed)
			if elapsed>=spent*.971 and spent*.971<full-.32:summon(b)
		for i in range(queue.size()-1,-1,-1):
			var cut=queue[i]
			if cut.at>b.time:continue
			queue.remove_at(i)
			record(cut.p,cut.p,3.37,.293,cut.n)
			b.sweep_segment(cut.p,cut.p,3.37,cut.force,b.BARE,true,1.32)
			if cut.n==0:b.sounds.append("impact")
		damage+=b.total_damage[b.BARE]-before
		kills+=b.kills-ko
		return
	if slot>=TIMES.size() or waiting>0. or b.remaining<20.:return
	var after=b.chap_time-TIMES[slot]*b.Road.duration(b.chapter)
	if after<0.:return
	if after>6.:slot+=1;return
	if b.blockade.wait>0. or b.byway.active or b.trial>=0 or b.clearing>0.:return
	if place(b):slot+=1
