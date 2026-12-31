extends RefCounted
## Optional high-pressure route. Keep the same player, early choices, maximum
## health, damage table and hit geometry. Change the combinations and timing.
const Ink=preload("res://scripts/incursion.gd")
const ALLIES=[10,11,25,26,24,27]
const OTHER=[9,10,12,11,25,12]
var due=INF
var ally=-1
var angle=.0
var paired=0
var echoed=0
var omens=0
var next_bolt=.0

func clear():
	due=INF
	ally=-1

func join(b,leader):
	if not b.tempest or b.time<68. or b.remaining<8. or b.boss:return
	if b.trial>=0 or b.byway.active or b.ridge.choice>=0 or b.blockade.mode>=0:return
	if b.chapter<2 and b.chapter_steps%2==0:return
	var district=b.chapter%6
	var chief=Ink.CAPTAIN+district
	ally=chief if leader.species!=chief else ALLIES[district]
	for unit in b.mobs:
		if unit.alive and unit.species==ally:
			ally=OTHER[district]
			break
	if ally==leader.species:ally=ALLIES[district] if leader.species!=ALLIES[district] else chief
	# It approaches from the other bank. No contact, collision or targeting
	# until the second creature has actually been placed in open terrain.
	angle=(leader.pos-b.p).angle()+PI+(.349 if b.chapter_steps%2 else -.349)
	due=b.time+1.16

func tick(b):
	if ally<0 or b.time<due:return
	if b.time-due>1.37 or b.remaining<6. or b.trial>=0 or b.byway.active or b.boss or b.ridge.choice>=0 or b.blockade.mode>=0:
		clear()
		return
	if b.mobs.size()>=b.CAP-1 or b.warnings.size()+b.wild_casts.size()>6:return
	var pos=b.opening(b.p,3.55 if ally==24 else 8.66,angle,.981)
	if b.p.distance_squared_to(pos)<8.:
		clear()
		return
	var guard=b.special_foe(ally,pos)
	guard.champion=true
	b.elite_entry(guard)
	guard.cooldown=maxf(guard.cooldown,.29)
	guard.touch_after=maxf(guard.touch_after,b.time+.96)
	b.fx("summon",guard.pos,.53,guard.yaw,1.974,b.BARE)
	paired+=1
	if b.time>=maxf(180.,next_bolt) and b.warnings.size()+b.wild_casts.size()<=4:
		lightning(b,guard)
	clear()

func lightning(b,guard):
	# Both strikes leave the caster on arrival. Their centres lock now,
	# leaving a perpendicular escape even if dash is still recharging.
	var lead=b.momentum.limit_length(6.837)
	var axis=lead.normalized() if lead.length_squared()>.64 else Vector2.from_angle(b.travel)
	var near=Ink.aim_point(b,lead,.936)
	var far=b.p+lead*1.549+axis*2.249
	far=b.Pacts.shore(b,far,.312)
	if far.distance_squared_to(near)<5.29:
		far=b.Pacts.shore(b,near+axis*3.78,.312)
	b._place(guard,Ink.BULL,near,2.613,.941,13).committed=true
	b._place(guard,Ink.BULL,far,2.645,1.573,13).committed=true
	if omens==0 or b.message_left<.01:b.notify("双重劫雷　·　转向避开第二道",1.62)
	b.sounds.append("alarm")
	omens+=1
	next_bolt=b.time+16.3

func echo(b,v,start_warning:int,start_shape:int):
	# Only the middle beat of an enraged gate lord borrows its local
	# patrol's technique. All attacks lock before the player reacts.
	if not b.tempest or not b.boss_enraged or b.patrol_live or v.attack_count%3!=2:return
	var arrival=1.32
	for i in range(start_warning,b.warnings.size()):
		var w=b.warnings[i]
		if w.owner==v:
			arrival=maxf(arrival,w.life+(.801 if w.kind==b.RUSH else .511))
	for i in range(start_shape,b.wild_casts.size()):
		var a=b.wild_casts[i]
		if a.owner==v:arrival=maxf(arrival,a.delay+.529)
	var pace=b.momentum.limit_length(6.283)
	var run=pace.normalized() if pace.length()>.51 else Vector2.from_angle(b.travel)
	var spot=Ink.aim_point(b,pace,minf(1.394,arrival*.846))
	var mark=Ink.ROYAL+b.chapter%6
	var dir=v.pos.direction_to(spot)
	if dir.length_squared()<.001:dir=run
	var old=b.wild_casts.size()
	match mark:
		Ink.STAG:b._cross(v,mark,spot,run.orthogonal(),6.87,1.091,arrival,12)
		Ink.PEACOCK:
			for i in [-1.,.0,1.]:Ink.lane(b,v,mark,v.pos,dir.rotated(.413*i),.92,arrival,12)
		Ink.TAOTIE:b._place(v,mark,spot,2.861,arrival,13,.741)
		Ink.TURTLE:b._ring(v,mark,Ink.aim_point(b,pace,.537),2.56,7.891,arrival,13)
		Ink.BULL:
			b._place(v,mark,spot,2.45,arrival,12)
			b._place(v,mark,b.p,2.32,arrival+.326,12)
			arrival+=.326
		Ink.SUN:
			b._cross(v,mark,spot,run.rotated(.641),7.812,1.09,arrival,13)
			b._cross(v,mark,spot,run.rotated(-.93),7.812,1.09,arrival+.211,13)
			arrival+=.211
	if old!=b.wild_casts.size():
		echoed+=1
		v.cooldown=maxf(v.cooldown,arrival+.138)
		v.touch_after=maxf(v.touch_after,b.time+arrival)
