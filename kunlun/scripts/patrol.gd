extends RefCounted
## Six mid-chapter hunts. The field clock stops during the duel. Neither
## the hero nor existing attacks freeze and the next trial stays on schedule.
const Ink=preload("res://scripts/incursion.gd")
const ASPECT=6
const FRACTION=.538
const LIMIT=22.
const REWARD=2
const LIFE=[16200,42400,79700,126000,176000,235000]

var met=false
var wins=0
var durations=[]
var count=0
var expired=0
var appeared_at=-1.

static func figure(aspect:int)->int:
	if aspect>=ASPECT:return Ink.ROYAL+aspect-ASPECT
	return (10 if aspect>=3 else 31)+aspect

static func playing(b)->bool:
	return b.boss!=null and b.boss.aspect>=ASPECT

static func left(b)->float:
	return maxf(.0,LIMIT-(b.time-b.boss_began)) if playing(b) else .0

func reset():
	met=false
	appeared_at=-1.

func ready(b)->bool:
	if b.boss or met or b.chapter>=6 or b.remaining<=31.:return false
	if b.chap_time<b.Road.duration(b.chapter)*FRACTION:return false
	if b.trial>=0 or b.trial_slot<2 or b.byway.active or b.blockade.mode>=0 or b.ridge.choice>=0:return false
	if b.tide.waiting>0. or b.tide.active>0. or b.tide.queue:return false
	return b.kit.gate<0 and not b.ended

func start(b):
	var i=b.chapter
	met=true
	appeared_at=b.time
	count+=1
	var body=Ink.ROYAL_BODY[i]
	var at=b.opening(b.p,8.96,b.travel-.882,body[1])
	var v=b.create(b.KING,at)
	b.boss=v
	b.boss_began=b.time
	b.boss_enraged=false
	b.reset_duel()
	v.aspect=i+ASPECT
	v.max_hp=LIFE[i]
	v.hp=v.max_hp
	v.speed=body[0]
	v.radius=body[1]
	v.eye_level=body[2]
	v.size=1.
	v.pos=InkAnchor.shore(b,at,v.radius)
	v.cooldown=.81
	v.ward=.351
	v.touch_after=b.time+1.24
	b.mark_species(v)
	b.fx("summon",v.pos,1.19,.0,4.841,b.BARE,true)
	b.sounds.append("patrol"+str(i))
	b.shield=maxf(.72,b.shield)
	b.pause_hit(.43,.028)
	b.notify(b.boss_name+"巡山　·　"+Ink.TELLS[i],2.29)

func tick(b,dt:float):
	if playing(b):
		# Advance the absolute deadlines together, including any visits
		# already made. A timed-out hunt is never counted as a victory.
		b.origin_time+=dt
		b.kit.boss_at+=dt
		if left(b)<.000001:finish(b,false)
	elif ready(b):start(b)

func finish(b,won:bool):
	var v=b.boss
	var name=b.boss_name
	durations.append(b.time-b.boss_began)
	# Only this king's spells leave with it. A pre-existing toxic pool,
	# a living archer and the player's volley all continue normally.
	for i in range(b.warnings.size()-1,-1,-1):
		if b.warnings[i].owner==v:b.warnings.remove_at(i)
	for i in range(b.wild_casts.size()-1,-1,-1):
		if b.wild_casts[i].owner==v:b.wild_casts.remove_at(i)
	for i in range(b.missiles.size()-1,-1,-1):
		if b.missiles[i].get("owner_id",-1)==v.id:b.missiles.remove_at(i)
	if won:
		wins+=1
		b.kit.dust+=REWARD
		b.sounds.append("gem")
		b.notify("斩落"+name+"　·　灵砂 +%d"%REWARD,2.43)
	else:
		expired+=1
		b.fx("vanish",v.pos,.811,v.yaw,4.17,b.BARE,true)
		v.gone=true
		b.notify(name+"退去　·　继续赶路",1.78)
	b.reset_duel()
	b.boss=null
	b.boss_enraged=false
	b.next_wave=maxf(b.next_wave,b.time+3.1)
	b.next_elite=maxf(b.next_elite,b.time+4.28)
	b.shield=maxf(.66,b.shield)

const InkAnchor=preload("res://scripts/yao_pacts.gd")

static func drift(v,distance:float,side:float)->float:
	if distance>7.6:return 1.
	match v.aspect-ASPECT:
		0,4:
			v.yaw+=side*(1.77 if distance<4.1 else .419)
		1,5:
			v.yaw+=side*(1.932 if distance<4.58 else 1.327)
			return 1.27
		2,3:return .422 if distance<4.461 else .82
	return 1.

static func attack(b,v,distance:float):
	if distance>15.61 or v.ward>0.:return
	var district=v.aspect-ASPECT
	var mark=Ink.ROYAL+district
	var stage=v.attack_count%3
	var rage=b.boss_enraged
	var aim=b.momentum.limit_length(6.24)
	var focus=Ink.aim_point(b,aim,.34)
	var run=aim.normalized() if aim.length()>.4 else Vector2.from_angle(b.travel)
	var dir=v.pos.direction_to(focus)
	if dir.length_squared()<.1:dir=Vector2.from_angle(v.yaw)
	var side=dir.orthogonal()
	var hand=1. if v.attack_count%2 else -1.
	v.attack_count+=1
	v.cooldown=(1.759 if rage else 2.208)+[.0,-.093,.067,.141,-.036,-.04][district]
	v.action_time=b.time
	match mark:
		Ink.STAG:
			match stage:
				0:
					b._fix_cast(v,.73)
					for j in [-1.,1.]:
						var base=v.pos+side*j*1.48
						b._line(v,mark,base,focus+side*j*2.894+dir*4.92,1.182,.73,12)
					b._cross(v,mark,Ink.aim_point(b,aim,1.08),run.orthogonal(),7.24,1.214,1.246,12)
					if rage:b._place(v,mark,focus,2.18,1.479,11)
				1:
					b._fix_cast(v,.761)
					for j in 5:
						var petal=focus+run.rotated(j*TAU/5.)*4.291
						b._place(v,mark,petal,1.846,.761+.059*j,11)
					b._place(v,mark,focus,2.381,1.289,13)
				2:
					b._fix_cast(v,.741)
					b._ring(v,mark,v.pos,3.14,8.219,.741,13)
					b._ring(v,mark,v.pos,8.68,13.962,1.294,12)
					if rage:b._place(v,mark,v.pos,2.96,1.468,11)
		Ink.PEACOCK:
			match stage:
				0:
					b._fix_cast(v,.746)
					for j in range(-2,3):
						Ink.lane(b,v,mark,v.pos,dir.rotated(j*.371),.833,.746+.085*absi(j),11)
					if rage:Ink.fan(b,v,mark,focus,.474,10.7,1.472,12)
				1:
					b._volley(v,Ink.aim_point(b,aim,1.036),9 if rage else 7,10,.592)
					b._fix_cast(v,.592)
					b._ring(v,mark,focus,2.917,6.524,1.18,11)
				2:
					b._fix_cast(v,.621)
					for j in 4:
						var slash=dir.rotated((j-1.5)*.566*hand)
						Ink.fan(b,v,mark,v.pos+slash,.304,14.148,.621+j*.233,11)
					if rage:b._place(v,mark,Ink.aim_point(b,aim,1.28),2.181,1.482,12)
		Ink.TAOTIE:
			match stage:
				0:
					b._fix_cast(v,.683)
					Ink.fan(b,v,mark,focus,.863,12.81,.683,9)
					Ink.fan(b,v,mark,focus,.594,11.152,1.434,15,.387)
					if rage:b._ring(v,mark,v.pos,11.47,14.64,1.433,12)
				1:
					b._fix_cast(v,.665)
					for i in (4 if rage else 3):
						var pit=Ink.aim_point(b,aim,.28+.461*i)+run.orthogonal()*hand*(-1. if i%2 else 1.)*1.391
						b._place(v,mark,pit,2.619,.665+.193*i,11,1.413)
				2:
					b._fix_cast(v,.84)
					b._ring(v,mark,v.pos,3.282,10.13,.84,14)
					b._place(v,mark,v.pos,3.615,1.431,14)
					if rage:Ink.lane(b,v,mark,v.pos,dir,1.521,1.51,12,.743)
		Ink.TURTLE:
			match stage:
				0:
					b._fix_cast(v,.733)
					for j in 3:
						var oar=focus+run*(j-1)*4.17
						b._cross(v,mark,oar,run.orthogonal(),9.33,1.411,.733+.357*j,13,.174)
					if rage:b._cross(v,mark,focus,run,8.2,.961,1.514,11)
				1:
					b._fix_cast(v,.797)
					b._ring(v,mark,focus,6.636,10.711,.797,12)
					b._ring(v,mark,focus,2.72,6.636,1.132,12)
					b._place(v,mark,focus,2.72,1.513,13)
				2:
					b._fix_cast(v,.666)
					for j in [-1.,1.]:
						b._cross(v,mark,focus+side*j*3.321,dir,7.693,1.52,.666,12,.26)
					b._cross(v,mark,focus+dir*1.219,side,8.499,1.69,1.283,13)
					if rage:b._cross(v,mark,focus-dir*3.821,side,8.213,1.39,1.526,12)
		Ink.BULL:
			match stage:
				0:
					b._fix_cast(v,.692)
					b._place(v,mark,focus,3.18,.692,13)
					b._ring(v,mark,focus,3.179,7.572,1.198,13)
					if rage:b._ring(v,mark,focus,7.573,12.341,1.472,12)
				1:
					b._fix_cast(v,.602)
					for j in (4 if rage else 3):
						var spot=Ink.aim_point(b,aim,.379+j*.361)
						b._place(v,mark,spot,2.279,.602+.248*j,12)
					b._cross(v,mark,focus,run.orthogonal(),8.24,.85,1.404,12)
				2:
					if distance>=3.33 and b.world.cast(v.pos,b.p,v.radius)>.999:
						b.telegraph(v,focus+dir*3.42,1.817,.701,17,b.RUSH)
						b._fix_cast(v,.701)
						var stop=b.warnings.back().p
						b._ring(v,mark,stop,1.957,6.849,1.356,12)
						if rage:b._cross(v,mark,stop,side,8.,1.041,1.528,12)
					else:
						b._fix_cast(v,.663)
						Ink.fan(b,v,mark,focus,1.281,8.481,.663,14)
						b._ring(v,mark,v.pos,6.02,12.166,1.307,12)
		Ink.SUN:
			match stage:
				0:
					b._fix_cast(v,.62)
					for j in (4 if rage else 3):
						b._cross(v,mark,focus,dir.rotated(hand*(.274+PI*j/(4. if rage else 3.))),10.39,1.051,.62+.246*j,13)
				1:
					b._fix_cast(v,.703)
					for j in 3:
						var ray=run.rotated(TAU*j/3.)
						b._cross(v,mark,focus+ray*3.692,ray.orthogonal(),7.6,1.013,.703+.095*j,12)
					b._place(v,mark,focus,3.343,1.341,14)
					if rage:b._ring(v,mark,focus,6.163,10.81,1.526,12)
				2:
					b._fix_cast(v,.663)
					Ink.lane(b,v,mark,v.pos,dir,1.647,.663,14)
					for j in [-1.,1.]:
						Ink.lane(b,v,mark,v.pos,dir.rotated(.594*j),1.416,1.183,13,.193)
					b._ring(v,mark,Ink.aim_point(b,aim,1.12),2.619,6.83,1.539,13)
	v.yaw=Ink.cast_angle(b,v,dir)
	v.lock=1.561
	v.touch_after=b.time+1.562
	b.sounds.append("alarm")
