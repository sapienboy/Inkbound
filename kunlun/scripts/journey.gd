extends "res://scripts/duel.gd"
## Enemy formations, boss timing, rewards and handoff to the next area.
const JOURNEY=Road.CHAPTERS
const GUARDIANS=Road.NAMES
const CLOCK=Road.LENGTHS
var patrol=Patrol.new()
var tempest_plan=preload("res://scripts/tempest.gd").new()
var patrol_live:bool:
	get:return Patrol.playing(self)
var kings_slain:int:
	get:return victories+patrol.wins
var victories=0
var next_wave=11.
var next_pair=36.
var wing_due=INF
var pairs_sent=0
var wave_id=0
var elite_kills=0
var clearing=.0
var fastest=INF
var boss_began=.0
var segment_times=[]
var king_times=[]
var first_seen=[]
var studied_mobs={}
var last_intent=-1
var chapter_steps=0
var chapter_slain=0
var chapter_hits=0
var chapter_rewards=0
var previous_boon=-1
var transit=false
var advance_request=false
var wave_name:String:
	get:return Road.BEATS[wave_kind()]
var boss_name:String:
	get:return Incursion.NAMES[beast_id(boss)-Incursion.FIRST] if patrol_live else GUARDIANS[act_index]

func elite_drop(_v:Creature):
	elite_kills+=1
	if _v.ridge>=0:ridge.trophy(self,_v)
	if elite_kills%5==0:
		kit.dust+=1
		if _v.ridge<0:notify("连破五将　·　灵砂 +1",1.23)

func rest_weapons():
	pass

func transition():
	# Do not carry a queued flanking strike into a new field, a restored
	# gate, or a deliberately cleared formation.
	next_pair=INF
	wing_due=INF
	pairs_sent=0
	patrol.reset()
	tempest_plan.clear()
	tempest_plan.next_bolt=.0
	ridge.transition()
	pack.clear()
	weave.reset_field()
	tide.clear()
	# Called outside all attack and creature loops.
	mobs.clear()
	active.clear()
	warnings.clear()
	missiles.clear()
	marks.clear()
	texts.clear()
	events.clear()
	clear_wild()
	reset_duel()
	end_trial()
	rest_weapons()
	if has_method("clear_relics"):call("clear_relics")
	for item in chests:kit.found()
	chests.clear()

func begin_section():
	transition()
	origin_time=time
	blockade.restart(self)
	byway=Ways.new()
	byway.reset(self)
	event_seen=false
	chapter_steps=0
	chapter_slain=kills
	chapter_hits=got_hit.reduce(func(a,n):return a+n,0)
	chapter_rewards=kit.taken
	boss=null
	boss_enraged=false
	kit.boss_at=time+Road.duration(chapter)
	next_elite=time+8.
	next_wave=time+6.
	begin_flanks()
	next_bird=time+2.08
	next_fang=time+2.38
	next_pack=.0
	last_intent=-1
	energy=100.
	var restored=heal(18.)
	shield=2.
	clearing=.471
	chain_duration=2.24
	medicine_left=.0
	transit=true
	advance_request=false
	notify(chapter_text+("　·　气血 +%d"%ceili(restored) if restored>.0 else ""),2.1)

func boon(which:int)->bool:
	if which<0 or which>=3 or kit.gate<0 or kit.gate>4:return false
	var id=Road.BOON_ORDER[kit.gate]*3+which
	kit.boons.append(id)
	previous_boon=id
	kit.gate=-1
	if id==2:
		protections=2
		ward_ready=time+21.
	chapter+=1
	begin_section()
	return true

func continue_endless()->bool:
	if not won or dead or chapter!=5:return false
	won=false
	chapter=6
	begin_section()
	return true

func defeat_guardian(_v:Creature):
	if patrol_live:
		patrol.finish(self,true)
		return
	victories+=1
	var duration=time-boss_began
	fastest=minf(fastest,duration)
	king_times.append(duration)
	segment_times.append(chap_time)
	warnings.clear()
	missiles.clear()
	clear_wild()
	shield=maxf(shield,1.)
	if chapter<5:
		kit.gate=chapter
		if kit.found()==-1:notify("破关　·　宝匣 +1")
	elif chapter==5:won=true
	else:advance_request=true

func travel_on():
	if not advance_request:return
	chapter+=1
	begin_section()
	prize(-1,true,"渡劫　")

func spawn_lord():
	boss=create(KING,opening(p,8.51,travel+.911,1.34))
	boss_began=time
	boss.aspect=act_index
	sounds.append("lord"+str(act_index))
	boss.max_hp=Road.max_health(chapter)
	boss.hp=boss.max_hp
	if act_index>=3:custom_lord(boss,act_index)
	else:
		boss.size=[2.84,2.71,1.296][act_index]
		boss.radius=[1.13,1.264,1.281][act_index]
		boss.speed=[2.02,2.33,1.314][act_index]
	boss.cooldown=.635
	boss.ward=.218
	mark_species(boss)
	fx("summon",boss.pos,1.412,.0,5.,BARE,true)
	notify(boss_name+"　·　"+Road.TELLS[act_index],2.)
	energy=100.
	shield=maxf(.83,shield)
	pause_hit(.397,.032)

func guardian_attack(v:Creature,distance:float):
	# The first committed swing of both phases has an interrupt window.
	# Do not launch it during the invulnerability of the transformation.
	if v.ward>.0:return
	var warn_count=warnings.size()
	var shape_count=wild_casts.size()
	var before=v.attack_count
	lord_skill(v,distance)
	if v.attack_count!=before:
		if tempest:tempest_plan.echo(self,v,warn_count,shape_count)
		open_breach(warn_count,shape_count)

func lord_skill(v:Creature,distance:float):
	if v.aspect>=Patrol.ASPECT:
		Patrol.attack(self,v,distance)
		return
	if v.aspect>=3:
		custom_lord_attack(v,distance)
		return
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

func wave_kind()->int:
	return Road.wave(chapter,chap_time/Road.duration(chapter))

func beast_id(v:Creature)->int:
	if v.ridge>=0:return ridge.FIRST+v.ridge
	if v.species>0:return v.species
	if v.kind!=KING:return 28+v.kind
	return Patrol.figure(v.aspect)

func mark_species(v:Creature):
	var index=beast_id(v)
	if not studied_mobs.has(index):
		first_seen.append(index)
		studied_mobs[index]=0

func record_enemy(v:Creature):
	mark_species(v)
	var index=beast_id(v)
	studied_mobs[index]+=1

func log_visible():
	if first_seen.size()>=Incursion.LAST:return
	for unit in active:
		if unit.alive and unit.delta<155. and not studied_mobs.has(beast_id(unit)):mark_species(unit)

func special_foe(index:int,at:Vector2)->Creature:
	var id=index
	# Support and area-denial units occupy a bounded number of places in the pack.
	if id>=Incursion.FIRST:
		var slots=Incursion.allowance(id)
		for q in mobs:
			if q.alive and q.species==id:slots-=1
			if slots<=0:
				id=1 if id<Incursion.CAPTAIN else 9
				break
	elif id in [4,5,6,7,8,10,11,12,16,17,18,19,20,21,22,23,24,25,26,27]:
		var cap=2 if id in [7,10,11,12,16,19,23,24,25,26,27] else 4 if id in [4,6,8,17,18,20,21,22] else 5
		for q in mobs:
			if q.alive and q.species==id:cap-=1
			if cap<=0:
				id=1 if id<9 or id in range(16,24) else 9
				break
	return create_species(id,at)

func elite_entry(v:Creature):
	if v.species>=Incursion.CAPTAIN:
		v.champion=true
		v.max_hp=ceili(v.max_hp*(1.+.483*smoothstep(84.,925.,time)))
		v.hp=v.max_hp
		v.cooldown=.207
		v.brace=time+.901
		v.armor_until=time+1.28
		v.control_after=v.armor_until
		v.touch_after=time+1.13
		return
	if chapter<2 or v.kind!=ELITE:return
	# Only the first telegraphed move. Copied summons, minions and kings get no protection.
	if v.species==24:v.touch_after=time+1.18
	if chapter>=3 and v.species in [10,25]:v.armor=maxf(v.armor,.197)
	v.cooldown=.113
	v.armor_until=time+1.367
	v.control_after=maxf(v.control_after,v.armor_until)

func band():
	wave_id+=1
	var q=ferocity
	var kind=wave_kind()
	next_wave=time+maxf(8.32,14.27-q*1.35)
	var count=mini(9,3+floori(q*1.151))
	var angle=travel+.19+rng.randf_range(-.483,.483)
	var hunters=pack.start(self,pack.plan(self),count)
	for i in range(count-hunters):
		if mobs.size()>=CAP:break
		var a=angle+TAU*i/count if kind in [0,3,5] else angle+(PI if i%2 else .0)+.253*(i-count*.5)
		var loc=p+Vector2.from_angle(a)*(9.27+.32*i)
		var v:Creature
		var local=Road.GROUPS[chapter%6]
		match kind:
			0:v=special_foe(local[wave_id%local.size()],loc) if i==0 else create(FANG,loc)
			1:v=special_foe(3 if i%3==0 else 1,loc)
			2:v=special_foe(8,loc) if i%3==0 else create(CROW,loc)
			3:v=create(FANG,loc) if i%3 else special_foe(1,loc)
			4:v=special_foe(2,loc) if i%2==0 else create(FANG,loc)
			5:v=special_foe(6 if i%4==0 else 4,loc)
			6:v=special_foe(7 if i==0 else local[i%local.size()],loc)
			7:v=special_foe(5 if i%2 else 3,loc)
			8:v=special_foe(9,loc) if i==0 else special_foe(local[i%local.size()],loc)
			_:v=special_foe(local[i%local.size()],loc)
		v.champion=true
		v.cooldown=.549+i*.173+(.71 if hunters else .0)
		elite_entry(v)
		if v.kind<ELITE:
			v.hp=roundi(v.max_hp*(1.52+.19*q))
			v.max_hp=v.hp
			v.armor=.16 if kind==4 else .061
			if kind==4 or chapter>=2 and i%3==0:v.plated=true
			if v.plated:v.speed*=1.12
			v.size*=1.15
			v.speed*=1.08
	if last_intent!=kind:
		last_intent=kind
		if not hunters and message_left<=.0:notify(wave_name,1.315)

func begin_flanks():
	next_pair=time+11.46
	wing_due=INF
	pairs_sent=0

func flanks():
	if boss or remaining<5. or ridge.choice>=0 or byway.active:
		wing_due=INF
		return
	if time<next_pair and time<wing_due:return
	var district=chapter%6
	var side=1. if pairs_sent%2 else -1.
	if time>=wing_due:
		wing_due=INF
		if mobs.size()<=CAP-2 and wild_casts.size()+warnings.size()<=6 and blockade.mode<0:
			Incursion.post(self,pairs_sent%2,-side,district)
		return
	if mobs.size()>CAP-3 or wild_casts.size()+warnings.size()>5 or blockade.mode>=0 or pack.caption>.2:
		next_pair=time+.558
		return
	Incursion.post(self,pairs_sent%2,side,district)
	if chapter>0 or chap_time>76.:wing_due=time+lerpf(1.243,.857,smoothstep(88.,1257.,time))
	if pairs_sent==0 and message_left<=.0:notify(Incursion.TITLES[district],1.39)
	pairs_sent+=1
	var span=lerpf(16.81,6.28,smoothstep(48.,1118.,time))
	if tempest:span*=lerpf(1.,.63,smoothstep(28.,419.,time))
	next_pair=time+span

func form_pack(dt:float):
	clearing=maxf(0.,clearing-dt)
	if clearing>0.:return
	patrol.tick(self,dt)
	if tempest:tempest_plan.tick(self)
	if ridge.choice>=0 and not boss and remaining>.01:
		# Clear the foreground for the duel without advancing its rewards
		# or unleashing a backlog of spawns on exit.
		next_wave=maxf(time+1.5,next_wave)
		next_elite=maxf(time+3.5,next_elite)
		next_pack=maxf(next_pack,.611)
		trial_tick(dt)
		return
	next_pack-=dt
	var q=ferocity
	var style=wave_kind()
	flanks()
	var local=Road.GROUPS[chapter%6]
	if next_pack<=0.:
		var n=Road.wave_size(time)
		if boss:n=ceili(n*.657)
		var face=travel+rng.randf_range(-.97,.97) if motion>.24 and rng.randf()<.56 else rng.randf()*TAU
		# Leave enough places for the next ambush or marked hunt.
		var allowance=CAP-(8 if next_wave<time+.719 else 2)
		for i in n:
			if mobs.size()>=allowance:break
			var a=face+(.094*(i-n*.5)+rng.randf_range(-.176,.176))
			if style in [1,4]:a+=PI if i%2 else .0
			elif style==5:a+=TAU*i/n
			elif style==7:a+=cos(time*.711)*1.751
			else:a+=3.051 if i%3==1 else .0
			var dist=(11.71 if mobs.size()<26 else 14.139)+rng.randf()*2.487
			var spot=p+Vector2.from_angle(a)*dist
			var unit:Creature
			if time>6. and rng.randf()<minf(.337,.105+.048*q)*smoothstep(6.,33.,time):
				var id=local[rng.randi_range(0,local.size()-1)]
				if chap_time>13. and serial%7 in [2,5]:id=Incursion.GROUPS[chapter%6][floori(serial/7.)%2]
				elif chapter>0 and i%5==0:id=rng.randi_range(1,8)
				unit=special_foe(id,spot)
			else:
				var bird_rate=.376 if style==2 else .128 if style in [3,4,5] else .184
				unit=create(CROW if rng.randf()<bird_rate else FANG,spot)
			if time>35. and unit.id%11==1:
				var armor_ramp=smoothstep(35.,87.,time)
				unit.armor=minf(.487,.137+q*.067)*armor_ramp
				if unit.kind==FANG and armor_ramp>.47:unit.plated=true
				unit.size*=1.155
				unit.hp=roundi(unit.hp*(1.+.94*armor_ramp))
				unit.cooldown=minf(unit.cooldown,.39)
				unit.speed*=1.+.134*armor_ramp
				unit.max_hp=unit.hp
		var rhythm=tide.density(chap_time,Road.duration(chapter)) if not boss and chapter<6 else 1.
		next_pack+=Road.spacing(time,Road.flow(chapter,chap_time)*rhythm,mobs.size())
	if not boss and time>=next_wave:
		band()
		next_elite=maxf(next_elite,time+2.41)
	if not boss and time>=next_elite:
		var here=p+Vector2.from_angle(rng.randf()*TAU)*10.481
		var v:Creature
		if chapter_steps%3==2:
			var id=Incursion.CAPTAIN+chapter%6
			here=opening(p,8.72,travel+(1.018 if chapter_steps%2 else -1.243),.96)
			v=special_foe(id,here)
		elif time<25. or chapter_steps%4==3:
			v=create(ELITE,here)
			v.champion=time>52.
		else:
			var picks=Road.CHIEFS[chapter%6]
			var nth=chapter_steps-floori(chapter_steps/4.)
			var id=picks[nth%picks.size()]
			if id==24:here=opening(p,3.48,travel+.876,.807)
			v=special_foe(id,here)
		elite_entry(v)
		if tempest:tempest_plan.join(self,v)
		chapter_steps+=1
		next_elite+=maxf(9.08,19.34-q*2.332)*lerpf(1.,.769,smoothstep(620.,990.,time))
		if time<24.:notify("赤角现身　·　留意冲锋")
	if remaining<=.001 and not boss:spawn_lord()
	trial_tick(dt)
