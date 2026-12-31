extends RefCounted
## Optional detours are chosen by standing on one of two marks. A beacon and a
## spring are exclusive for this district. Reading the map cannot consume either.
const ROUTES=[
 [],
 [Vector2(-41.,-12.),Vector2(24.,5.)],
 [Vector2(24.,-25.),Vector2(-25.,-6.)],
 [Vector2(-16.,-50.),Vector2(30.,-36.)],
 [Vector2(-49.,-14.),Vector2(42.,10.)],
 [Vector2(31.,-37.),Vector2(-22.,-6.)]]
const GUARDS=[[],[22,11,24],[23,25,9],[19,26,12],[25,24,10],[27,11,25]]
const NAMES=["战帖","灵泉"]
const DURATION=[18.,14.]
const ENTRY=.83
var spots=[]
var track=-1
var selection=-1
var hover=-1
var hold=.0
var active=false
var over=false
var won=false
var waiting=.0
var progress=.0
var stage=0
var rival
var wounds=0
var leader=-1
var turn=.0
var glow=.0
var result=""
var start_skill=0
var start_dodge=0
var proof=false
var reserve_hit=false
var bonuses=0
var prompted=false

func reset(b):
	spots.clear()
	if b.chapter<1 or b.chapter>=6:return
	for pos in ROUTES[b.chapter]:spots.append(b.world.free_point(pos,1.118))

func available(b)->bool:
	return spots.size()==2 and b.trial_slot>0 and b.chap_time>=41. and not over and not active and not b.boss and b.remaining>54.

func enterable(b)->bool:
	return available(b) and b.trial<0 and b.blockade.mode<0 and b.chap_time>3.6 and b.Road.next_event(b.chapter,b.trial_slot)-b.chap_time>20.

func offer_text(b)->String:
	if active:return ("斩将 %d / 3"%stage if selection==0 else "守泉 %.1f / 6 秒"%progress)+"　余 %d 秒"%ceili(waiting)
	if over:return result
	if not available(b):return "暂时不能进入"
	if b.trial>=0:return "等试炼结束"
	if b.blockade.mode>=0:return "躲过这波攻击再进"
	if b.chap_time<=3.6:return "等山门开启"
	if not enterable(b):return "下次试炼结束后再进"
	return "二选一，站进圈里稍等"

func message():
	if selection==0:
		return "已斩 %d / 3　·　还剩 %d 秒"%[stage,ceili(waiting)]
	return "留在泉中 %.1f / 6 秒　·　还剩 %d 秒"%[progress,ceili(waiting)]

func begin(b,i:int):
	selection=i
	active=true
	turn=.0
	track=-1
	progress=.0
	waiting=DURATION[i]
	hold=.0
	b.site=-1
	leader=b.kit.highlighted
	start_skill=b.terrain_hits
	start_dodge=b.ripostes
	wounds=b.hurt_frame
	b.notify("圈内斩三将　·　借势或反斩一次" if not i else "守灵泉　·　受伤扣 1 秒",1.51)
	b.sounds.append("gift")
	if not i:summon(b)

func summon(b):
	var id=GUARDS[b.chapter][stage]
	var spot=b.opening(b.p,3.21 if id==24 else 6.3,b.travel+stage*2.4,.882)
	rival=b.create_species(id,spot)
	rival.elite_mark=true
	rival.hp=ceili(rival.hp*(1.85 if stage==0 else 1.473))
	rival.max_hp=rival.hp
	rival.size*=1.139
	b.elite_entry(rival)
	rival.cooldown=.439
	b.fx("summon",rival.pos,.596,.0,2.12,8)

func grant(b):
	if selection==1:
		var before=b.hp
		b.heal(16.)
		reserve_hit=b.protections==0
		result="灵泉　·　气血 +%d"%roundi(b.hp-before)+("　护体一次" if reserve_hit else "　接下来两次回锋可挡飞羽")
	else:
		var kit=b.kit
		var goal=-1
		var group=b.Sets.of(leader)
		if group>=0:
			var list=b.Sets.SETS[group]
			for tier in kit.MAX_TIER:
				for id in list:
					if kit.level[id]==tier and id not in kit.reserve:
						goal=id
						break
				if goal>=0:break
		var earned=kit.award(goal,true)
		if earned>=0:result="战帖　·　"+kit.NAMES[earned]+" "+kit.GRADES[kit.level[earned]]
		else:
			b.energy=100.
			result="战帖　·　蓄气已满"
	bonuses=2
	b.itineraries.append(b.chapter*2+selection)
	b.fx("gift",b.p,.673,.0,3.37,b.BARE,true)

func end(b,success:bool):
	active=false
	over=true
	glow=1.733
	won=success
	if rival!=null:rival.elite_mark=false
	rival=null
	if success:grant(b)
	else:result=NAMES[selection]+"　·　时间到"
	b.notify(result,1.81)

func tick(b,dt:float):
	if spots.is_empty():return
	if over:
		glow=maxf(.0,glow-dt)
		return
	if b.boss or b.ended:
		if active:end(b,false)
		return
	if not active:
		if not available(b):
			track=-1
			hover=-1
			return
		if not prompted and b.chap_time>=5.86 and b.message_left<.01:
			prompted=true
			b.notify("战帖拿法宝，灵泉能回血　·　打开地图二选一",2.74)
		hover=-1
		for i in 2:
			if b.p.distance_squared_to(spots[i])<7.18:
				hover=i
				break
		if hover<0 or not enterable(b):
			hold=.0
			return
		hold+=dt
		if hold>=ENTRY:begin(b,hover)
		return
	waiting-=dt
	if not proof and (b.terrain_hits>start_skill or b.ripostes>start_dodge):
		proof=b.p.distance_squared_to(spots[0])<33.64
		start_skill=b.terrain_hits
		start_dodge=b.ripostes
	if selection==0:
		if rival!=null and not rival.alive:
			if rival.hp<=0:
				if b.p.distance_squared_to(spots[0])<33.64:stage+=1
				else:b.notify("回到金圈里，斩将才算数",1.32)
			rival=null
			turn=.877
		if stage>=3:
			if proof:end(b,true)
		elif rival==null:
			turn-=dt
			if turn<=.0:summon(b)
	else:
		if b.p.distance_squared_to(spots[1])<15.21:progress+=dt
		if wounds!=b.hurt_frame:
			wounds=b.hurt_frame
			progress=maxf(.0,progress-1.)
		if progress>=6.:end(b,true)
	if waiting<=.0 and not over:end(b,false)
