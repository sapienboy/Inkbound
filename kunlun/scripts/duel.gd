extends "res://scripts/field_trials.gd"
## A break is attached to an actual move. Only that move and its deferred follow-ups
## are canceled. Existing projectiles, persistent pools and other attackers remain.
const OPEN_TIME=1.134
const STAGGER=1.371
var breach_until=.0
var stagger_until=.0
var breach_next=.0
var breach_phase=false
var breach_marks=0
var breach_count=0
var openings=0
var break_by=[0,0,0]
var breach_early=false
var break_invoked=false
var break_id=-1
var respond_at=.0
var shielded_damage=.0
var counters=0
var last_cut=-1.
var breach_live:bool:
	get:return boss!=null and boss.alive and boss_enraged==breach_phase and time<breach_until and boss.ward<=0.
var staggered:bool:
	get:return boss!=null and boss.alive and boss_enraged==breach_phase and time<stagger_until
var breach_window:float:
	get:return maxf(.0,breach_until-time) if breach_live else .0

func reset_duel():
	breach_until=.0
	stagger_until=.0
	breach_next=.0
	breach_marks=0
	break_invoked=false
	break_id=-1
	respond_at=.0
	shielded_damage=.0
	breach_early=false
	last_cut=-1.

func open_breach(warn_start:int,shape_start:int):
	if not boss or not boss.alive or boss.ward>0. or time<breach_next or boss.stun>0.:return
	if (boss.attack_count-1)%3!=0:return
	var windup=INF
	for i in range(warn_start,warnings.size()):
		var w=warnings[i]
		if w.owner==boss:windup=minf(windup,w.life)
	for i in range(shape_start,wild_casts.size()):
		var shape=wild_casts[i]
		if shape.owner==boss and shape.damage>0:windup=minf(windup,shape.delay)
	if windup==INF:return
	var hold=maxf(.0,OPEN_TIME-windup)
	for i in range(warn_start,warnings.size()):
		if warnings[i].owner==boss:warnings[i].life+=hold
	for i in range(shape_start,wild_casts.size()):
		if wild_casts[i].owner==boss:wild_casts[i].delay+=hold
	boss.lock+=hold
	boss.winding+=hold
	boss.action_time+=hold
	boss.cast_life+=hold
	boss.cooldown+=hold
	openings+=1
	breach_until=time+maxf(windup,OPEN_TIME)
	breach_next=breach_until+3.16
	breach_phase=boss_enraged
	breach_marks=0
	stagger_until=.0
	break_invoked=false
	last_cut=-1.
	sounds.append("crystal")

func aimed_at_hero()->bool:
	if not breach_live or breach_window>.225:return false
	for w in warnings:
		if w.owner!=boss or w.life-w.age>.239:continue
		if w.kind==SLAM and w.p.distance_to(p)<=w.r+.181:return true
		if w.kind in [BITE,RUSH,FEATHER]:
			if Geometry2D.get_closest_point_to_segment(p,w.start,w.p).distance_to(p)<w.r+.641:return true
	for shape in wild_casts:
		if shape.owner==boss and not shape.resolved and shape.delay-shape.age<=.239 and _can_land(shape):return true
	return false

func turn_attack(method:int):
	if not breach_live:return
	for i in range(warnings.size()-1,-1,-1):
		if warnings[i].owner==boss:warnings.remove_at(i)
	for i in range(wild_casts.size()-1,-1,-1):
		var q=wild_casts[i]
		if q.owner==boss and not q.resolved:wild_casts.remove_at(i)
	breach_until=.0
	stagger_until=time+STAGGER
	breach_count+=1
	break_by[method]+=1
	boss.stun=STAGGER
	boss.smash=.0
	boss.leap=.0
	boss.lock=.0
	boss.winding=.0
	boss.cooldown=STAGGER+.476
	boss.velocity=Vector2.ZERO
	break_invoked=false
	var angle=(boss.pos-p).angle()
	fx("sunder",p,.317,angle,2.28,BARE,true,boss.pos,1.341)
	fx("gift",boss.pos,.521,angle,4.43,3,true)
	pause_hit(.481,.048)
	energy=minf(100.,energy+14.)
	sounds.append("breakseal")
	notify(["踏险断招","绝式断招","破甲断招"][method]+"　·　追击",1.09)

func deflect_dash()->bool:
	if not aimed_at_hero():return false
	turn_attack(0)
	return true

func ready_single(id:int):
	if not breach_live:return
	break_invoked=true
	respond_at=time
	break_id=id

func guard_impact(id:int,heavy:bool):
	if not breach_live:return
	if break_invoked and id==break_id and time-respond_at<=1.19:
		turn_attack(1)
		return
	if not (heavy and id==BARE or id in [9,18,39]):return
	# Automatic weapons can prime the opening, but cannot complete it alone.
	if last_cut+.128>time:return
	last_cut=time
	if id==BARE:
		breach_marks+=1
		if breach_marks>=2:turn_attack(2)
	else:breach_marks=maxi(1,breach_marks)

func strike(v:Creature,base:float,angle:float,id:int=BARE,strong:bool=false,kick:float=1.):
	if v!=null and v==boss and v.alive and v.ward<=0.:
		guard_impact(id,strong)
		if staggered:base*=1.42
		elif breach_live:base*=.76
		var rage=boss_enraged
		super.strike(v,base,angle,id,strong,kick)
		if rage!=boss_enraged:
			breach_until=.0
			stagger_until=.0
			breach_next=time+.32
			for i in range(warnings.size()-1,-1,-1):
				if warnings[i].owner==v:warnings.remove_at(i)
		return
	super.strike(v,base,angle,id,strong,kick)
