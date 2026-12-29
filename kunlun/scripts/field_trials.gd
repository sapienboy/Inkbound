extends "res://scripts/bestiary.gd"
## Optional challenges occupy the existing terrain. The normal fight and timer continue.
const Pincer=preload("res://scripts/blockade.gd")
var blockade=Pincer.new()
const Ways=preload("res://scripts/pilgrimage.gd")
var byway=Ways.new()
var itineraries=[]
const EVENTS=Road.EVENTS
const EVENT_HELP=Road.HELP
var trial=-1
var trial_timer=.0
var trial_progress=.0
var trial_targets=[]
var hunt=[]
var completed=[]
var attempted=0
var optional=0
var trial_slot=0
var trial_origins=[]
var trial_age=.0
var trial_last_kills=0
var trial_side=0
var trial_moving=false
var trial_path=[]
var trial_cast=.0
var trial_flash=.0
var trial_warning=Vector2.ZERO
var trial_hit=false
var trial_pulse=.0
var stage_at_start=[]
var chapter=0
var origin_time=.0
var chap_time:float:
	get:return time-origin_time
var act_index:int:
	get:return Road.LORDS[chapter%6]
var chapter_text:String:
	get:return Road.CHAPTERS[chapter] if chapter<6 else "无尽 · 第 %d 劫"%(chapter-5)
var endless:bool:
	get:return chapter>=6
var trial_goal:float:
	get:return Road.NEED[trial] if trial>=0 else 0
var event_seen:bool:
	get:return trial_slot>=(1 if endless else 3)
	set(value):trial_slot=3 if value else 0

func spend_spring()->bool:
	if not byway.reserve_hit:return false
	byway.reserve_hit=false
	return true

func prize(request:int=-1,refine:bool=false,caption:String=""):
	var id=kit.award(request,refine)
	if id>=0:
		notify(caption+Gear.NAMES[id]+" · "+Gear.GRADES[kit.level[id]],1.81)
		fx("gift",p,.529,.0,2.21,id,true)
	else:
		var before=energy
		restore_ultimate(13.)
		var before_hp=hp
		if chapter<3 or hp<62.:hp=minf(100.,hp+7.)
		var reward=""
		if hp>before_hp:reward="气血 +%d"%ceili(hp-before_hp)
		if energy>before:reward+=("　·　" if reward else "")+"蓄气 +%d"%ceili(energy-before)
		notify(caption+(reward if reward else "法宝尽满"))
	return id

func opening(start:Vector2,distance:float,angle:float,clearance:float)->Vector2:
	for i in 24:
		var u=angle+i*2.4
		var dest=start+Vector2.from_angle(u)*(distance if i<12 else distance*.728)
		if absf(dest.x)>68.:continue
		if absf(dest.y)>68. or world.block(dest,clearance):continue
		if world.cast(start,dest,minf(clearance,.384))>.999:return dest
	return world.free_point((start+start.direction_to(Vector2.ZERO)*distance).clampf(-67.,67.),clearance)

func leaves(n:int,base:float,gap:float):
	for j in n:
		var at=opening(p,base+j*.618,travel+TAU*j/n,.684)
		for i in 13:
			if trial_targets.all(func(q):return q.distance_to(at)>gap):break
			at=opening(p,base+.926,travel+TAU*j/n+.67*(i+1),.596)
		trial_targets.append(at)

func quarry(which:int,at:Vector2):
	var id=Road.CHIEFS[chapter%6][which%3]
	var v=create_species(id,at)
	v.elite_mark=true
	v.cooldown=.977+which*.315
	v.hp=roundi(v.hp*(1.04+.18*ferocity))
	v.max_hp=v.hp
	v.size*=1.13
	hunt.append(v)
	fx("summon",at,.514,.0,2.189,2)

func challenge(which:int=-1):
	end_trial()
	attempted+=1
	trial=which if which>=0 else Road.TRIALS[chapter%6][trial_slot%3]
	trial_slot+=1
	trial_progress=0.
	trial_timer=Road.LIMITS[trial]
	trial_age=.0
	trial_side=0
	trial_last_kills=kills
	trial_cast=.0
	trial_flash=.0
	trial_pulse=.0
	trial_hit=false
	trial_moving=false
	match trial:
		0,8:trial_targets.append(opening(p,5.51,travel,.891))
		1:
			for i in 3:quarry(i,opening(p,9.12,travel+TAU*i/3.,.878))
		2,4,5,7:leaves(3,6.487,5.33)
		3:leaves(5,4.253,2.93)
		6:
			var start=opening(p,4.22,travel,.751)
			var end=opening(start,18.712,travel,.477)
			trial_path=[start,end]
			trial_targets.append(start)
		9:leaves(2,4.39,6.734)
		11:leaves(4,6.17,4.41)
	for pt in trial_targets:trial_origins.append(pt)
	notify(EVENTS[trial]+"　·　"+EVENT_HELP[trial],2.85)
	sounds.append("gift")

func end_trial():
	for v in hunt:v.elite_mark=false
	hunt.clear()
	trial_path.clear()
	trial_origins.clear()
	trial_targets.clear()
	trial=-1

func objective()->Vector2:
	if trial<0:return p
	if trial in [1,7]:
		for v in hunt:
			if v.alive:return v.pos
	if trial_targets.is_empty():return p
	if trial==9:return trial_targets[trial_side]
	if trial==11:return trial_targets[0]
	var at=trial_targets[0]
	for pt in trial_targets:
		if pt.distance_squared_to(p)<at.distance_squared_to(p):at=pt
	return at

func trial_readout()->String:
	if trial in [0,6]:return "%.1f / %d 秒"%[trial_progress,roundi(trial_goal)]
	return "%d / %d"%[roundi(trial_progress),roundi(trial_goal)]

func trial_imminent()->bool:
	return trial in [5,10] and trial_cast>0. and trial_cast<.214 and p.distance_to(trial_warning)<2.677

func trial_evade():
	if trial==10:trial_progress+=1.

func storm(dt:float):
	trial_pulse-=dt
	if trial_pulse<=0.:
		trial_pulse=2.214 if trial==10 else 2.59
		trial_cast=1.089
		trial_warning=p
		trial_hit=false
		sounds.append("alarm")
	if trial_cast<=0.:return
	trial_cast=maxf(0.,trial_cast-dt)
	if trial_cast>0.:return
	trial_flash=.321
	if p.distance_to(trial_warning)<2.677:hit_player(10,.43,SLAM)
	fx("quake",trial_warning,.369,.0,2.677,2,true)
	sounds.append("thunder")
	if trial==5:
		for j in range(trial_targets.size()-1,-1,-1):
			if trial_warning.distance_squared_to(trial_targets[j])<7.161:
				consume_target(j)
				break

func consume_target(i:int):
	var pt=trial_targets[i]
	trial_targets.remove_at(i)
	trial_origins.remove_at(i)
	trial_progress+=1
	restore_ultimate(8.)
	fx("gift",pt,.411,.0,2.681,11)

func trial_tick(dt:float):
	byway.tick(self,dt)
	if byway.active:return
	blockade.step(self,dt)
	if trial<0 and blockade.mode<0 and not event_seen and not boss and chap_time>=Road.next_event(chapter,trial_slot) and remaining>37.:
		challenge()
	if trial<0:return
	trial_timer-=dt
	trial_age+=dt
	trial_flash=maxf(.0,trial_flash-dt)
	match trial:
		0:
			if trial_targets[0].distance_squared_to(p)<20.25:trial_progress+=dt
		1,7:
			if trial==7:
				for i in range(trial_targets.size()-1,-1,-1):
					if p.distance_squared_to(trial_targets[i])<7.841:
						quarry(i,trial_targets[i])
						trial_targets.remove_at(i)
			trial_progress=0.
			for v in hunt:
				if v.hp<=0:trial_progress+=1.
		2,3,4,11:
			for i in range(trial_targets.size()-1,-1,-1):
				if trial==11 and i>0:continue
				if trial==3:
					var point=trial_origins[i]+Vector2.from_angle(trial_age*1.71+i*1.821)*.81
					trial_targets[i]=world.free_point(point,.416)
				if trial==4 and dash<=0.:continue
				if p.distance_squared_to(trial_targets[i])<(4.34 if trial!=3 else 3.07):
					consume_target(i)
					break
		5,10:storm(dt)
		6:
			trial_moving=trial_targets[0].distance_squared_to(p)<19.36
			if trial_moving:
				trial_progress+=dt
				trial_targets[0]=trial_path[0].lerp(trial_path[1],minf(1.,trial_progress/10.))
		8:
			if trial_targets[0].distance_squared_to(p)<30.25:trial_progress+=kills-trial_last_kills
			trial_last_kills=kills
		9:
			if p.distance_squared_to(trial_targets[trial_side])<3.868:
				fx("gift",trial_targets[trial_side],.425,.0,2.334,11)
				trial_side=1-trial_side
				trial_progress+=1.
	if trial_progress>=trial_goal-.001 and not ended:
		optional+=1
		completed.append(trial)
		hp=minf(100.,hp+16.)
		if kit.stat.pilgrim>0:
			hp=100.
			protections=mini(2,protections+1)
		energy=100.
		shield=maxf(shield,1.)
		prize(-1,true,EVENTS[trial]+"成　·　")
	elif trial_timer<=0. or boss:notify("错过"+EVENTS[trial]+"　·　继续斩妖")
	else:return
	end_trial()

func field_supplies(dt:float):
	# A visible detour offers recovery to players who have not reached the healing landmark.
	if ended or kit.gate>=0:return
	if medicine_left>0.:
		medicine_left=maxf(.0,medicine_left-dt)
		if p.distance_squared_to(herb_spot)<2.26 and hp<99.9:
			var amount=22. if chapter==0 else 17.
			var recovered=ceili(minf(100.-hp,amount))
			hp=minf(100.,hp+amount)
			medicine_left=.0
			foraged+=1
			fx("gift",p,.69,.0,2.38,11)
			notify("灵芝　·　气血 +%d"%recovered,1.)
		return
	if time<herbs_next or hp>62. or time<17.:return
	herbs_next=time+(24. if chapter==0 else 38.)
	medicine_left=17.
	herb_spot=opening(p,5.4,travel+(1. if mushrooms%2 else -1.)*.57,.689)
	mushrooms+=1
	if message_left<.12:notify("青光处有灵芝　·　靠近回血",1.4)
