extends "res://scripts/encounter.gd"
## Time and player movement drive the valley. Menus never advance this clock.
const JOURNEY=["风入雪关","月照群峰","万妖叩山"]
const GUARDIANS=["夜啼鸦后","吞月狼王","镇山君"]
const EVENTS=["守灯","追猎","破阵"]
const EVENT_HELP=["留在灯火内，共守六秒","斩落金印标记的三只妖","踏破三处阵眼，顺序不限"]
const CLOCK=[62.,78.,96.]
var chapter=0
var origin_time=.0
var victories=0
var optional=0
var chap_time:float:
	get:return time-origin_time
var act_index:int:
	get:return chapter%3
var chapter_text:String:
	get:return JOURNEY[chapter] if chapter<3 else "无尽 · 第 %d 劫"%(chapter-2)
var boss_name:String:
	get:return GUARDIANS[act_index]
var endless:bool:
	get:return chapter>=3
var event_seen=false
var trial=-1
var trial_timer=.0
var trial_progress=.0
var trial_targets=[]
var hunt=[]
var completed=[]
var next_wave=11.
var wave_id=0
var elite_kills=0
var attempted=0
var clearing=.0
var fastest=INF
var boss_began=.0

func prize(request:int=-1,refine:bool=false,caption:String=""):
	var id=kit.award(request,refine)
	if id>=0:
		notify(caption+Gear.NAMES[id]+" · "+Gear.GRADES[kit.level[id]],1.81)
		fx("gift",p,.529,.0,2.21,id,true)
	else:
		restore_ultimate(13.)
		hp=minf(100.,hp+7.)
		notify(caption+"气血 +7　·　蓄气 +13")
	return id

func elite_drop(_v:Creature):
	elite_kills+=1
	if elite_kills%3==0 and kit.picked:prize(-1,true,"炼宝　")

func begin_section():
	origin_time=time
	event_seen=false
	trial=-1
	trial_targets.clear()
	hunt.clear()
	boss=null
	boss_enraged=false
	kit.boss_at=time+(CLOCK[chapter] if chapter<3 else maxf(33.,55.-2.*(chapter-3)))
	next_elite=time+7.
	next_wave=time+6.
	energy=100.
	hp=minf(100.,hp+30.)
	shield=2.
	clearing=.68
	chain_duration=2.24
	notify(chapter_text+"　·　气血 +30",2.1)

func boon(which:int)->bool:
	if which<0 or which>=3 or kit.gate<0 or kit.gate>1:return false
	var id=kit.gate*3+which
	kit.boons.append(id)
	kit.gate=-1
	if id==2:protections=2
	chapter+=1
	begin_section()
	return true

func continue_endless()->bool:
	if not won or dead or chapter!=2:return false
	won=false
	chapter=3
	begin_section()
	return true

func defeat_guardian(_v:Creature):
	victories+=1
	fastest=minf(fastest,time-boss_began)
	warnings.clear()
	missiles.clear()
	if chapter<2:
		kit.gate=chapter
		prize(-1,false,"破关　")
	elif chapter==2:
		won=true
	else:
		chapter+=1
		begin_section()
		prize(-1,true,"渡劫　")

func opening(start:Vector2,distance:float,angle:float,clearance:float)->Vector2:
	for i in 24:
		var u=angle+i*2.4
		var dest=start+Vector2.from_angle(u)*(distance if i<12 else distance*.728)
		if absf(dest.x)>68.:continue
		if absf(dest.y)>68. or world.block(dest,clearance):continue
		if world.cast(start,dest,minf(clearance,.384))>.999:return dest
	return world.free_point((start+start.direction_to(Vector2.ZERO)*distance).clampf(-67.,67.),clearance)

func spawn_lord():
	boss=create(KING,opening(p,8.51,travel+.911,1.34))
	boss_began=time
	boss.aspect=act_index
	boss.max_hp=roundi([13800.,33800.,53500.][act_index]*(1. if chapter<3 else 1.87+.62*(chapter-3)))
	boss.hp=boss.max_hp
	boss.size=[2.84,2.71,1.296][act_index]
	boss.radius=[1.13,1.264,1.281][act_index]
	boss.speed=[2.02,2.33,1.314][act_index]
	boss.cooldown=.635
	boss.ward=.627
	fx("summon",boss.pos,1.412,.0,5.,BARE,true)
	notify(boss_name+"　·　"+["留意交错飞羽","避开连扑","当心山崩"][act_index],2.)
	energy=100.
	shield=maxf(.83,shield)
	pause_hit(.397,.032)

func guardian_attack(v:Creature,distance:float):
	if distance>14.37:return
	var n=v.attack_count
	v.attack_count+=1
	var target=p+momentum*.226
	match act_index:
		0:
			v.cooldown=1.63 if boss_enraged else 2.093
			if n%3==1:
				for j in range(5 if boss_enraged else 3):
					var angle=j*TAU/(5 if boss_enraged else 3)+time*.316
					var at=opening(p,9.74,angle,.452)
					var q=create(CROW,at)
					q.champion=true
					q.cooldown=.511+.127*j
					q.hp*=3
					q.max_hp=q.hp
					q.size=1.117
					fx("summon",at,.45,.0,1.72,2)
				telegraph(v,p,2.593,.94,10,SLAM)
			else:
				telegraph(v,target,.25,.607,9,FEATHER)
				if boss_enraged:telegraph(v,p+momentum*.63,2.18,1.11,8,SLAM)
			v.lock=1.06
		1:
			v.cooldown=1.163 if boss_enraged else 1.79
			if n%3==2 or distance<2.43 or world.cast(v.pos,p,v.radius)<.99:
				telegraph(v,p,2.92,.723,12,SLAM)
				var side=Vector2.from_angle(v.yaw).orthogonal()
				if boss_enraged:
					for s in [-1.,1.]:telegraph(v,p+side*(s*4.493),1.89,1.113,11,SLAM)
				v.lock=.95
			else:
				telegraph(v,target+v.pos.direction_to(p)*1.871,1.212,.603,14,RUSH)
		2:
			v.cooldown=1.532 if boss_enraged else 2.167
			v.smash=1.352
			var offset=Vector2.from_angle(time*.516)
			if n%3==1:
				for j in (6 if boss_enraged else 4):
					var pt=target+offset.rotated(j*TAU/(6. if boss_enraged else 4.))*4.84
					telegraph(v,pt,2.256,.795+.031*j,12,SLAM)
				telegraph(v,target,2.91,1.442,15,SLAM)
			else:
				telegraph(v,p,3.64 if boss_enraged else 3.21,.891,16,SLAM)
				for s in [-1.,1.]:
					telegraph(v,p+offset*(s*5.74),2.36,1.122,12,SLAM)
				if boss_enraged:telegraph(v,p+momentum*.93,2.71,1.36,12,SLAM)
			v.lock=1.193

func challenge():
	event_seen=true
	attempted+=1
	trial=act_index
	trial_progress=0.
	trial_timer=24. if trial!=1 else 21.
	trial_targets.clear()
	hunt.clear()
	match trial:
		0:trial_targets.append(opening(p,5.51,travel,.891))
		1:
			for i in 3:
				var v=create(CROW if i==2 else ELITE,opening(p,9.12,travel+TAU*i/3.,.712))
				v.elite_mark=true
				v.champion=true
				v.cooldown=.97+i*.349
				v.hp=roundi(223.+ferocity*582.)
				v.max_hp=v.hp
				v.size=1.66 if i!=2 else 1.47
				hunt.append(v)
		2:
			for j in 3:
				var at=opening(p,6.48+j*.879,travel+TAU*j/3.,.654)
				for i in 8:
					if trial_targets.all(func(q):return q.distance_to(at)>4.9):break
					at=opening(p,7.71,travel+TAU*j/3.+.76*(i+1),.59)
				trial_targets.append(at)
	notify(EVENTS[trial]+"　·　"+EVENT_HELP[trial],2.85)
	sounds.append("gift")

func objective()->Vector2:
	if trial<0:return p
	if trial==1:
		for v in hunt:
			if v.alive:return v.pos
	if trial_targets.is_empty():return p
	var at=trial_targets[0]
	for pt in trial_targets:
		if pt.distance_squared_to(p)<at.distance_squared_to(p):at=pt
	return at

func trial_tick(dt:float):
	if not event_seen and not boss and chap_time>minf(18.+act_index*3.,(kit.boss_at-origin_time)*.31) and remaining>25.:
		challenge()
	if trial<0:return
	trial_timer-=dt
	match trial:
		0:
			if trial_targets[0].distance_squared_to(p)<20.25:trial_progress+=dt
		1:
			trial_progress=0
			for v in hunt:
				if v.hp<=0:trial_progress+=1
		2:
			for i in range(trial_targets.size()-1,-1,-1):
				var pt=trial_targets[i]
				if p.distance_squared_to(pt)<4.:
					trial_targets.remove_at(i)
					trial_progress+=1
					restore_ultimate(15.)
					fx("gift",pt,.411,.0,3.12,11)
					break
	if trial_progress>=(5.999 if trial==0 else 3.):
		optional+=1
		completed.append(trial)
		hp=minf(100.,hp+16.)
		energy=100.
		shield=maxf(shield,1.)
		prize(-1,false,EVENTS[trial]+"成　·　")
	elif trial_timer<=0. or boss:
		notify("错过"+EVENTS[trial]+"　·　继续斩妖")
	else:return
	for v in hunt:v.elite_mark=false
	trial_targets.clear()
	hunt.clear()
	trial=-1

func band():
	wave_id+=1
	next_wave=time+maxf(6.32,13.-time*.026)
	var which=0 if time<30. else (wave_id%(2 if time<67. else 3))
	var count=mini(8,3+floori(time/48.))
	var angle=travel+.19+rng.randf_range(-.483,.483)
	for i in count:
		if mobs.size()>=CAP:break
		var a=angle+TAU*i/count if which==0 else angle+(PI if i%2 else .0)+.253*(i-count*.5)
		var loc=p+Vector2.from_angle(a)*(9.27+.32*i)
		var unit=create(CROW if which==1 or which==2 and i>2 else FANG,loc)
		unit.champion=true
		unit.cooldown=.44+i*.167
		unit.hp=roundi(unit.max_hp*(1.86+.31*ferocity))
		unit.max_hp=unit.hp
		unit.armor=.18 if which==2 else .078
		unit.plated=which==2 or (chapter>0 and i%3==0)
		if unit.plated:unit.speed*=1.2
		unit.size*=1.23
		unit.speed*=1.12
	if time<90. or wave_id%3==0:notify(["狼阵合围","鸦群交射","赤甲突围"][which],1.042)

func form_pack(dt:float):
	clearing=maxf(0.,clearing-dt)
	if clearing>0.:return
	next_pack-=dt
	if next_pack<=0.:
		var q=ferocity
		var n=10+floori(minf(12.,q*3.39))+(4 if fposmod(time,22.)>14.1 else 0)
		if boss:n=ceili(n*.793)
		var a=travel+rng.randf_range(-.97,.97) if motion>.24 and rng.randf()<.56 else rng.randf()*TAU
		for i in n:
			if mobs.size()>=CAP:break
			var angle=a+(3.051 if i%3==1 else 0.)+.138*(i-n*.5)+rng.randf_range(-.216,.216)
			var dist=(11.64 if mobs.size()<26 else 14.369)+rng.randf()*2.427
			var v=create(CROW if rng.randf()<(.145 if time<23. else .217) else FANG,p+Vector2.from_angle(angle)*dist)
			if time>28. and v.id%11==1:
				v.armor=minf(.56,.182+q*.067)
				v.plated=v.kind==FANG
				v.size*=1.196
				v.hp*=2
				v.max_hp=v.hp
		next_pack=maxf(.296,.604-.092*q)*(.746 if mobs.size()<33 else 1.)
	if not boss and time>=next_wave:band()
	if not boss and time>=next_elite:
		var v=create(ELITE,p+Vector2.from_angle(rng.randf()*TAU)*10.41)
		v.champion=time>47. and v.id%3!=0
		next_elite+=maxf(6.,14.472-time*.043)
		if time<24.:notify("赤角现身　·　留意冲锋")
	if remaining<=.001 and not boss:spawn_lord()
	trial_tick(dt)
