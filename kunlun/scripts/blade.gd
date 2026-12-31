extends "res://scripts/journey.gd"
## All weapon geometry is evaluated here. Visual effects consume the resulting paths, not the reverse.
const Sets=preload("res://scripts/accord.gd")
const OPENING_CYCLE=[1.36,1.86,1.54,1.97,1.67,1.92]
const BASE_BEAT=[.0,.364,.371,.516,.478]
const REACH=[12.63,5.61,8.77,4.12,12.63]
const COMBO_CD=[0.,.0,5.8,3.52]
var reloads=[]
var counts=[]
var attacks=[0,0,0,0]
var form=0
var actual_form=1
var volley=[]
var chain_index=0
var follow_step=.0
var last_step=.0
var pair_charge=.0
var echo_ready={}
const ECHO_GAP=3.
var pair_casts=0
var pair_left=.0
var pair_caption=""
var realm_flash=.0
var last_pain=0
var max_dash:float:
	get:return 1.21 if kit.stat.step>0 else 1.71
var wave_count=0
var arc_cd=.064
var last_swing=0.
var swing=null
var shards=[]
var fire=[]
var swords=[]
var queued=[]
var origin=Vector2.ZERO
var primary_angle=0.
var ultimate_tick=0
var echo_marks=[]
var next_step=.0
var downed_by=[]
var total_damage=[]
var bursts=[]
var last_cast_time=-10.
var ripostes=0
var evade_from=Vector2.ZERO
var riposte=false
var flash_step=.0
var ink_source=-1
var last_relic=-1.
var known=0
const Current=preload("res://scripts/current.gd")
var terrain_cut=Current.new()
var terrain_hits=0

func _init(land:Land,seed_id:int):
	super(land,seed_id)
	for a in [counts,downed_by,total_damage,bursts,reloads]:
		a.resize(BARE+1)
		a.fill(0)

func interval(kind:int,heavy:bool=false)->float:
	return (BASE_BEAT[kind]+(.128 if heavy else .0))/kit.rate()

func technique_span(kind:int,heavy:bool=false)->float:
	match kind:
		1:return kit.stat.area*(5.52+.15*kit.mastery+(.83 if heavy else 0.))
		2:return kit.stat.area*(11.62 if heavy else 8.98)
		3:return kit.stat.area*(5.34 if heavy else 4.04)
		4:return kit.stat.area*(2.58 if heavy else 1.671)
	return .0

func target_range(kind:int)->float:
	return minf(sqrt(180.),(REACH[kind]+kit.mastery*.132)*kit.stat.area)

func relic_period(id:int)->float:
	return OPENING_CYCLE[id]*kit.delay_scale(id)

func joint_period(count:int)->float:
	return COMBO_CD[count]*(.8 if kit.rank>=11 else 1.)

func realm_swords(n:int):
	var targets=shortlist(p,13.8)
	for i in mini(n,targets.size()):
		var angle=TAU*i/n+facing
		var away=Vector2.from_angle(angle)
		var start=p+away*1.3
		blade(start,targets[i],2.93+world.terrain(start),43.+5.*kit.mastery,true,1.37 if i%2 else -1.37,.29+.038*i,false,BARE)

func horizon(a:float):
	var end=stop_at(p,p+Vector2.from_angle(a)*15.)
	if end.distance_squared_to(p)<.36:return
	fx("sunder",p,.42,a,p.distance_to(end),BARE,true,end,1.17)
	sweep_segment(p,end,2.32*kit.stat.area,137.,BARE,true,1.92)
	pause_hit(.31,.024)

func realm_technique(a:float,heavy:bool):
	if kit.rank<2:return
	if heavy:
		restore_ultimate(2.)
		if kit.rank>=8:
			var dir=Vector2.from_angle(a)
			for i in range(missiles.size()-1,-1,-1):
				var m=missiles[i]
				var rel=m.p-p
				if rel.length_squared()>9. or rel.dot(dir)<0.:continue
				fx("block",m.p,.182,m.angle,.84,BARE,false,Vector2.ZERO,1.06)
				missiles.remove_at(i)
	var total=attacks[0]+attacks[1]+attacks[2]+attacks[3]
	if kit.rank>=3 and total%6==0:realm_swords(1)
	if kit.rank>=13 and total%9==0:
		for side in [-1.,1.]:
			var mid=p+Vector2.from_angle(a)*3.7+Vector2.from_angle(a).orthogonal()*side
			schedule("ghost",mid,.138+.043*side,57.,5.45,BARE,true,a+.53*side)

func joint(id:int,count:int)->bool:
	if count<2:return false
	var old=ink_source
	ink_source=id
	var success=Sets.cast(self,id,count)
	ink_source=old
	if not success:return false
	pair_casts+=1
	if kit.rank>=5:
		var pool=shortlist(p,13.7)
		if pool:schedule("bolt",pool[0].pos,.239,31.,1.81,id,true,.0,1)
	pair_caption=Sets.NAMES[Sets.of(id)]
	pair_left=1.42
	return true

func strike_relic_extra(id:int,target:Vector2):
	if kit.level[id]>=5 and counts[id]%4==0:
		# Extra strikes have a separate rhythm for each trio. A full set used
		# to fire the same animation three times on top of the leader's cast.
		var group=Sets.of(id)
		if time>=echo_ready.get(group,.0) and joint(id,kit.links(id)):
			echo_ready[group]=time+ECHO_GAP
	var extra=kit.extra()
	if extra>0:
		var dir=(target-p).angle()
		for i in extra:
			var aim=stop_at(p,target+Vector2.from_angle(dir+float(i)*.243)*1.2)
			schedule("glow",aim,.157+i*.087,12.+kit.mastery*3.,1.496,id,false,dir)
			fx("glow",p,.157+i*.087,dir,.46,id,false,aim,1.1)
	if kit.stat.echo>0. and counts[id]%3==0:schedule("pulse",target,.153,22.+kit.mastery*3.,2.86,id,false)

func strike(v:Creature,base:float,angle:float,id:int=BARE,strong:bool=false,kick:float=1.):
	if not v or not v.alive or ended:return
	if ink_source>=0:id=ink_source
	var was=v.hp
	super.strike(v,base*kit.force(id),angle,id,strong,kick)
	total_damage[id]+=was-maxi(0,v.hp)
	if v.hp<=0:
		downed_by[id]+=1
		record_enemy(v)
		if kit.stat.rime>0. and v.ice_until>time and time>=shard_cd:
			shard_cd=time+.318
			fx("ice",v.pos,.237,angle,2.12,5)
			schedule("pulse",v.pos,.147,17.+kit.mastery*4.16,2.41,BARE,false)
	elif id==BARE and kit.stat.frost>0 and actual_form in [2,4]:
		frost(v,1.2)

# Independent presentation channel. A passive item can cast while the
# swordsman's hands finish their swing. It must not restart the rig.
var gesture=""
var gesture_at=-1.
var gesture_end=-1.
var bearing=.0
var accent=0
var emphasis=false
var gesture_id=0

func act(clip:String,sec:float,angle:float,priority:int=0):
	pose=clip
	pose_end=sec
	pose_age=0.
	facing=angle
	if priority==0 and time<gesture_end-.022:return
	if priority<2 and accent==2 and time<gesture_at+.177:return
	if priority==0 and (dash>0. or swing or chain_index>0 and arc_cd<.17):return
	gesture=clip
	gesture_at=time
	gesture_end=time+sec
	gesture_id+=1
	bearing=angle
	accent=priority
	emphasis=priority==1 and wave_count>0 and wave_count%3==0

func move_player(dt:float,input:Vector2):
	var before=p
	push*=exp(-dt*8.31)
	shield=maxf(.0,shield-dt)
	flash_step=maxf(.0,flash_step-dt)
	dash_cd=maxf(.0,dash_cd-dt)
	if follow_step>0.:
		follow_step=maxf(0.,follow_step-dt)
		if follow_step<=0.:dash_cd=maxf(0.,last_step+max_dash-time)
	red=maxf(.0,red-dt)
	if input.length_squared()>.006:travel=input.angle()
	var jump=dash>0.
	var delta=Vector2.from_angle(dash_angle)*21.246 if jump else input.limit_length()*5.861*kit.stat.speed
	p=world.stride(p,(delta+push)*dt,jump)
	var length=p.distance_to(before)
	momentum=momentum.lerp(((p-before)/dt).limit_length(7.5),.163)
	if jump:
		dash=maxf(0.,dash-dt)
		if length<.16:
			dash=0.
			fx("block",p,.24,dash_angle,.78,BARE,false,Vector2.ZERO,.38)
		if dash<=0. and kit.rank>=6:impulse(p,2.93,21.,BARE)
		if dash<=0. and riposte:
			riposte=false
			flash_step=.593
			ripostes+=1
			pack.riposte(self)
			trial_evade()
			energy=minf(100.,energy+18.)
			dash_cd=minf(.594,dash_cd)
			var away=(evade_from-p).normalized()
			if away==Vector2.ZERO:away=-Vector2.from_angle(dash_angle)
			var edge=stop_at(p,p+away*8.918)
			var hits=sweep_segment(p,edge,2.229*kit.stat.area,64.+kit.mastery*7.,BARE,true,2.566)
			if hits and kit.stat.leech>0:heal(4.)
			if kit.rank>=4:schedule("ghost",p.lerp(edge,.43),.098,54.,4.73,BARE,true,away.angle()+PI*.44)
			if kit.rank>=9:
				for i in 3:schedule("bolt",p.lerp(edge,.23+.29*i),.176+i*.118,39.,2.36,BARE,true,.0,1)
			if kit.rank>=12 and kit.picked:reloads[kit.highlighted]=.0
			if 10 in kit.boons:
				for j in [-1.,1.]:
					var angle=away.rotated(j*.277)
					schedule("sunder",p+4.*angle,.081+.063*j,74.,6.7,BARE,true,angle.angle())
			fx("sunder",p,.321,away.angle(),8.918,BARE,true,edge,1.171)
			act("back",.326,away.angle(),2)
			pause_hit(.337,.038)
			if not staggered:notify("踏险反斩　·　蓄气 +18",.817)
		if dash<=0. and 2 in kit.picked:
			slash(p,dash_angle,3.91*kit.stat.area,22.,true,2)
	stride=minf(1.,length/dt/5.5)
	motion=lerpf(motion,stride,.239)
	gait=fposmod(gait+length*.379,1.)
	pose_age+=dt
	if pose_age>=pose_end:
		if motion>.1:
			pose="run"
			facing=lerp_angle(facing,travel,.41)
		else:pose="idle"
	if length>.024 and time>next_step:
		next_step=time+.218
		if not jump:sounds.append("foot")
		var foot=p+Vector2.from_angle(travel).orthogonal()*(.158 if gait<.5 else -.158)
		marks.append({"p":foot,"a":travel,"age":.0,"k":0.,"radius":.153})
	kit.tick(dt,length)
	if kit.stat.heal>.0 and time-wounds_at>=6.:heal(kit.stat.heal*dt)
	restore_ultimate(dt*(3.86+kit.mastery*.318))
	if aim_site<=0 or aim_site in kit.visits:
		aim_site=world.closest(p,kit.visits)
	if site>0 and site in kit.visits:site=-1
	for index in range(1,world.sites.size()):
		if not kit.visits.has(index) and p.distance_squared_to(world.sites[index])<12.96:
			var found=kit.reach(index,boss!=null)
			var msg=Gear.NAMES[found]+" · " if found>=0 else ""
			notify(world.names[index]+"　·　"+msg+Land.GIFTS[index],2.36)
			fx("gift",world.sites[index],.742,0.,3.8,0,true)
			aim_site=world.closest(p,kit.visits)
			shield=maxf(.51,shield)
	if site<=0 and int(time*6.)!=int((time-dt)*6.):aim_site=world.closest(p,kit.visits)

func imminent()->bool:
	if pack.opportunity>=0 or wild_imminent() or trial_imminent():return true
	if blockade.wait>0. and blockade.wait<.207 and blockade.danger(p):return true
	for w in warnings:
		if not w.owner.alive or w.life-w.age>.21:continue
		if w.kind==SLAM:
			if w.p.distance_to(p)<=w.r+.181:return true
		elif w.kind==RUSH or w.kind==BITE:
			if Geometry2D.get_closest_point_to_segment(p,w.owner.pos,w.p).distance_to(p)<rush_radius(w.owner,w.r):return true
	for m in missiles:
		var end=m.p+m.vec*.211
		if Geometry2D.get_closest_point_to_segment(p,m.p,end).distance_to(p)<.609 and world.cast(m.p,p,.11,m.z)>=1.:return true
	for v:Creature in active:
		if v.alive and v.leap>0. and v.pos.distance_to(p)<3.621 and (p-v.pos).dot(Vector2.from_angle(v.yaw))>0.:return true
	return false

func step(dir:Vector2)->bool:
	if dash_cd>0. or ended or kit.gate>=0:return false
	var parry=deflect_dash()
	pack.answer=pack.find_counter(self)
	riposte=parry or pack.answer>=0 or imminent()
	evade_from=p
	dash_angle=dir.angle() if dir.length_squared()>.001 else travel
	dash=.193
	shield=maxf(shield,.343)
	dash_cd=max_dash
	var target=p+Vector2.from_angle(dash_angle)*4.19
	var end=p.lerp(target,world.cast(p,target,.342))
	fx("dash",p,.283,dash_angle,1.,BARE,false,end,1.)
	if 9 in kit.boons:
		if follow_step>0.:follow_step=.0
		else:
			follow_step=.836
			dash_cd=.221
	last_step=time
	if 6 in kit.boons:schedule("sunder",(p+end)*.5,.5,52.+kit.mastery*5.,p.distance_to(end)*.5+1.,BARE,true,dash_angle)
	if kit.stat.chase>0.:
		var near=shortlist(p,10.62)
		if near:blade(p,near[0],2.02+world.terrain(p),39.+kit.mastery*4.,true,1.21,.296,false,BARE)
	if 2 in kit.picked:slash(p,dash_angle,4.93,23.,true,2)
	if 4 in kit.picked:ignite(p,1.53,1.873,.881)
	if kit.stat.step>0.:impulse(p,4.62,18.,BARE)
	if 0 in kit.boons:
		for i in 3:
			schedule("ghost",end,.193+.127*i,31.+kit.mastery*3.,5.7*kit.stat.area,BARE,true,dash_angle+i*PI/3.)
	if ridge.owns(1):ridge.dodge(self)
	terrain_cut.begin(self)
	act("dash",.216,dash_angle,2)
	return true

func prioritize(at:Vector2,list:Array):
	if not breach_live or not break_invoked or in_volley or boss not in list:return
	if stop_at(at,boss.pos).distance_squared_to(boss.pos)>.001:return
	list.erase(boss)
	list.push_front(boss)

func shortlist(at:Vector2,radius:float,priority:bool=true)->Array:
	var list=[]
	var r=radius*radius
	for q:Creature in active:
		if q.alive and q.pos.distance_squared_to(at)<r:list.append(q)
	list.sort_custom(func(a,b):
		var da=at.distance_squared_to(a.pos)-(42. if priority and a.kind>=ELITE else .0)
		var db=at.distance_squared_to(b.pos)-(42. if priority and b.kind>=ELITE else .0)
		return da<db)
	return list

func schedule(kind:String,at:Vector2,delay:float,damage:float,radius:float,id:int,big:bool,angle:float=0.,repeat:int=0):
	var item={"name":kind,"p":at,"left":delay,"dmg":damage,"r":radius,"id":id,"big":big,"a":angle,"repeat":repeat}
	queued.append(item)
	return item

func slash(at:Vector2,a:float,r:float,dmg:float,big:bool,id:int=BARE,side:int=1,fire_edge:bool=false):
	var e=fx("slash",at,.336 if big else .254,a,r,id,big,Vector2.ZERO,1.02)
	e.fire_edge=fire_edge
	e.side=side
	var hits=0
	for q:Creature in active:
		if not q.alive:continue
		var d2=at.distance_squared_to(q.pos)
		if d2>(r+q.radius)*(r+q.radius):continue
		var dir=radial_angle(at,q.pos,a)
		if absf(angle_difference(a,dir))>(1.723 if big else 1.354) and d2>2.56:continue
		if world.cast(at,q.pos,.052,world.terrain(at)+(1.37 if q.kind==CROW else .92))<1.:continue
		strike(q,dmg,dir,id,big,1.53 if big else .85)
		hits+=1
	if big and hits>=2 and ultimate<=0.:pause_hit(.242,.024)

func set_form(id:int=-1):
	if ended or kit.gate>=0:return
	form=(form+1)%5 if id<0 else clampi(id,0,4)
	arc_cd=minf(arc_cd,.193)
	notify(Gear.FORM_TITLES[form],.712)

func sweep_segment(at:Vector2,end:Vector2,width:float,dmg:float,id:int,big:bool,kick:float=1.,hits:Array=[]):
	var span=end-at
	var a=span.angle()
	var midpoint=(end+at)*.5
	var half=span.abs()*.5
	var inv=1./maxf(.0000001,span.length_squared())
	for unit:Creature in active:
		if not unit.alive:continue
		var delta=(unit.pos-midpoint).abs()
		var r=unit.radius+width
		if delta.x>half.x+r or delta.y>half.y+r or unit.id in hits:continue
		var near=at+span*clampf((unit.pos-at).dot(span)*inv,.0,1.)
		if unit.pos.distance_squared_to(near)>r*r:continue
		if world.cast(near,unit.pos,.056,world.terrain(near)+1.)<.999:continue
		hits.append(unit.id)
		strike(unit,dmg,a,id,big,kick)
	return hits.size()

func stop_at(at:Vector2,dest:Vector2,z:float=.992)->Vector2:
	return at.lerp(dest,world.cast(at,dest,.067,world.terrain(at)+z))

func technique():
	var a=swing.a
	var heavy=swing.big
	var kind=swing.mode
	var hits=0
	var rank=kit.mastery
	var area=kit.stat.area
	var force=1.07+.183*rank+minf(1.35,kit.grade*.016)
	var dir=Vector2.from_angle(a)
	var foe=swing.foe
	if not foe.alive:
		var pool=shortlist(p,12.)
		if pool:
			foe=pool[0]
			a=(foe.pos-p).angle()
			dir=Vector2.from_angle(a)
	facing=a
	attacks[kind-1]+=1
	match kind:
		1:
			var fire_cut=heavy and 4 in kit.picked
			var size=technique_span(1,heavy)
			# The fire belongs to the flask, but the heavy sword strike is still
			# a hand technique. A tier-one item must not weaken it by 32%.
			slash(p,a,size,(29. if heavy else 17.)*force,heavy,BARE,swing.side,fire_cut)
			if fire_cut:
				for n in 4:ignite(p+Vector2.from_angle(a-1.+n*.666)*size*.735,1.86,1.663,.819)
		2:
			for i in (3 if heavy else 1):
				var angle=a+(i-1)*.241 if heavy else a
				var at=p+dir.orthogonal()*(i-1)*.195 if heavy else p
				var end=stop_at(at,at+Vector2.from_angle(angle)*technique_span(2,heavy))
				fx("pierce",at,.291 if heavy else .222,angle,.91 if heavy else .61,6,heavy,end,1.04)
				hits+=sweep_segment(at,end,(.74 if heavy else .511)*area,(26. if heavy else 20.)*force,BARE,heavy,1.51)
			if hits>1:pause_hit(.23 if heavy else .119,.023 if heavy else 0.)
		3:
			var at=stop_at(p,p+dir*1.219)
			var r=technique_span(3,heavy)
			fx("palm",at,.354,a,r,3,heavy,Vector2.ZERO,1.17)
			for unit:Creature in active:
				if not unit.alive or at.distance_to(unit.pos)>r+unit.radius:continue
				if world.cast(p,unit.pos,.052,world.terrain(p)+1.)<.999:continue
				if unit.kind!=KING:
					if unit.kind!=ELITE or time>=unit.control_after:
						unit.stun=.463 if heavy else .143
						unit.control_after=time+1.5
					else:unit.chill=maxf(unit.chill,.49)
					unit.leap=0.
					unit.lift=0.
				strike(unit,(37. if heavy else 17.)*force,radial_angle(at,unit.pos,a),BARE,heavy,5.1 if heavy else 2.31)
				hits+=1
			if hits:pause_hit(.334 if heavy else .18,.036 if heavy else 0.)
		4:
			var targets=shortlist(p,13.731)
			for i in mini(targets.size(),4 if heavy else 2):
				var q=targets[i]
				var entry=schedule("talisman",q.pos,.248+.062*i,(32. if heavy else 18.)*force,technique_span(4,heavy),BARE,heavy,a)
				entry.target=q
				entry.from=p
				entry.visual=fx("tag",p,entry.left,a,1.,17,heavy,q.pos,1.251)
	if heavy:
		if kit.stat.repel>0.:repel_missiles(true)
		if kit.stat.river>0.:restore_ultimate(3.)
		if 13 in kit.boons and follow_step<=0.:dash_cd*=.5
	if kind in [1,3] and kit.stat.sweep>0.:slash(p,a+PI,3.761*area,14.*force,false,BARE)
	if heavy and kit.stat.edge>0.:
		for i in range(4):schedule("ghost",p+dir.rotated(i*PI*.5)*3.1,.046,28.*force,3.516,BARE,false,a+PI*.5*i)
	if heavy and 4 in kit.boons:
		var targets=shortlist(p,12.719)
		for i in 3:
			var aim=targets[i%targets.size()].pos if targets else p+dir*4.
			schedule("bolt",aim,.099+.123*i,38.,2.216,BARE,true,a,2)
	realm_technique(a,heavy)
	swing=null

func melee(dt:float):
	arc_cd-=dt
	if swing:
		swing.left-=dt
		if swing.left<=0.:technique()
	if arc_cd>0. or swing or dash>0. or (ultimate>1.46 and chain_index==0):return
	var closest=null
	var dist=pow(target_range(form),2.)
	var close=0
	var crash=false
	var line=0
	for q:Creature in active:
		if not q.alive:continue
		if q.delta<19.817:
			close+=1
			if q.leap>0. or q.kind==ELITE or q.plated:crash=true
		if q.delta>dist or world.cast(p,q.pos,.05,world.terrain(p)+.99)<1.:continue
		closest=q
		dist=q.delta
	if not closest:return
	var a=(closest.pos-p).angle()
	if form==0 and dist<79. and close<6:
		for unit:Creature in active:
			if unit.alive and unit.delta<81. and absf(angle_difference(a,(unit.pos-p).angle()))<.218:line+=1
	var kind=form
	if kind==0:
		if crash or close>=4 or (dist<8.31 and close>=2) or (dist<14. and wave_count%5==2):kind=3
		elif dist>77.:kind=4
		elif line>=4 or dist>25. or (closest.kind>=ELITE and wave_count%3==1):kind=2
		else:kind=1
	actual_form=kind
	wave_count=1 if time-last_swing>1.527 else wave_count+1
	last_swing=time
	var beat=(wave_count-1)%3
	var heavy=beat==2
	var clips=["draw","back","break"] if kind==1 else ["","draw","spear","palm","seal"]
	var clip=clips[beat] if kind==1 else clips[kind]
	var speed=kit.rate()
	var wind=[.0,.318,.276,.361,.35][kind]+(.117 if heavy else 0.)
	var duration=wind/sqrt(speed)
	arc_cd=interval(kind,heavy)
	swing={"a":a,"mode":kind,"big":heavy,"r":5.52,"side":-1 if beat==1 else 1,"foe":closest,"left":duration*(.456 if heavy else .379)}
	act(clip,duration,a,1)

func blade(at:Vector2,target:Creature,z:float,dmg:float,big:bool,arc:float=.0,life:float=.299,back:bool=false,credit:int=0):
	var tangent=target.pos-at
	var to_z=target.eye+world.terrain(target.pos)
	var entry={"p":at,"q":target.pos,"v":target,"prev":at,"start_z":z,"end_z":to_z,"pos":at,"z":z,"a":tangent.angle(),"life":life,"age":0.,"dmg":dmg,"big":big,"arc":arc,"struck":[],"back":back,"credit":credit}
	swords.append(entry)
	if not sounds.has("blade"):sounds.append("blade")

func advance_blades(dt:float):
	for i in range(swords.size()-1,-1,-1):
		var b=swords[i]
		var q:Creature=b.v
		b.age+=dt
		var u=minf(1.,b.age/b.life)
		var bow=sin(u*PI)
		if q and q.alive:
			b.q=q.pos
			b.end_z=q.eye+world.terrain(q.pos)
		elif q==null:
			b.q=p
			b.end_z=1.27+world.terrain(p)
		b.a=(b.q-b.p).angle()
		var tx=b.p.lerp(b.q,u)+Vector2.from_angle(b.a).orthogonal()*(bow*b.arc)
		var z=lerpf(b.start_z,b.end_z,u)+bow*.258
		var stop=world.cast(b.pos,tx,.068,(b.z+z)*.5)
		b.prev=b.pos
		b.pos=b.pos.lerp(tx,stop)
		b.z=lerpf(b.z,z,stop)
		for v:Creature in active:
			if not v.alive:continue
			var span=v.radius+(.266 if b.big else .18)
			if v.pos.distance_squared_to(b.pos)>(span+1.8)*(span+1.8) or v.id in b.struck:continue
			var point=Geometry2D.get_closest_point_to_segment(v.pos,b.prev,b.pos)
			if point.distance_squared_to(v.pos)>span*span:continue
			if v!=q and b.z>v.eye+.91+world.terrain(v.pos):continue
			if world.cast(b.prev,v.pos,.067,b.z)<1.:continue
			b.struck.append(v.id)
			var before=v.hp
			strike(v,b.dmg*(1. if v==q else .792),b.a,b.credit,b.big,.961)
			if b.credit==0 and v.hp<before:weave.sword(self,v.pos,b.a)
		if stop<1. or u>=.999:
			swords.remove_at(i)
			if stop<1.:
				fx("block",b.pos,.229,b.a,.59,BARE,false,Vector2.ZERO,b.z-world.terrain(b.pos))
				continue
			if b.big:
				for v:Creature in active:
					if v.alive and not v.id in b.struck and b.pos.distance_squared_to(v.pos)<2.94 and world.cast(b.pos,v.pos,.073,b.z)>.999:
						strike(v,b.dmg*.549,b.a,b.credit,false,.72)
			if b.back:
				swords.append({"p":b.pos,"q":p,"v":null,"prev":b.pos,"pos":b.pos,"start_z":b.z,"end_z":1.27,"z":b.z,"a":b.a+PI,"life":.327,"age":.0,"dmg":b.dmg*.863,"big":false,"arc":-b.arc*.75,"struck":[],"back":false,"credit":b.credit})

func impulse(at:Vector2,r:float,dmg:float,id:int,big:bool=false,inward:bool=false):
	var e=fx("ring",at,.473 if not big else .698,0.,r,id,big)
	e.inward=inward
	if id==3:
		for i in range(missiles.size()-1,-1,-1):
			var b=missiles[i]
			if b.p.distance_squared_to(at)<r*r:
				fx("block",b.p,.241,b.angle,.693,id,false,Vector2.ZERO,1.11)
				missiles.remove_at(i)
	for v:Creature in active:
		if not v.alive or at.distance_squared_to(v.pos)>r*r:continue
		var direction=(v.pos-at).normalized()
		if inward and v.kind!=KING:
			v.velocity= -direction*(minf(52.,v.pos.distance_to(at)*4.069) if big else 14.3)
			v.chill=maxf(.568,v.chill)
			if v.kind==FANG:
				v.leap=.0
				v.lift=.0
		if id==5:frost(v,2.11)
		if dmg>0.:strike(v,dmg,radial_angle(at,v.pos),id,big,.0 if inward else (2.14 if big else 1.1))

func ignite(at:Vector2,r:float,duration:float,weight:float,credit:int=4):
	if ink_source>=0:credit=ink_source
	# A fresh flame refreshes the same patch, without stacking a pile of explosions.
	for f in fire:
		if f.credit==credit and f.p.distance_squared_to(at)<pow(minf(r,f.r)*.52,2.):
			f.life=maxf(duration,f.life-f.age)
			f.age=.0
			f.r=maxf(f.r,r)
			f.dmg=maxf(weight,f.dmg)
			return
	fire.append({"p":at,"r":r,"age":0.,"life":duration,"dmg":weight,"a":time+at.x+at.y,"burst":credit==4 and kit.level[4]>=3,"credit":credit})
	if fire.size()>34:fire.pop_front()
	if not sounds.has("ember"):sounds.append("ember")

func orbit(dt:float):
	shards.clear()
	var level=mini(3,kit.level[5])
	var big=ultimate>0. and ultimate_id==5
	if kit.picked.has(5) or big:
		var n=3+2*(level-1)+mini(kit.mastery,3)+(9 if big else 0)
		var r=(7.18-4.286*cos((1.64-ultimate)*3.831) if big else 3.152)*kit.stat.area
		for i in n:
			var a=i*TAU/n+time*(6.48 if big else 3.534)
			var at=p+Vector2.from_angle(a)*r
			shards.append({"p":at,"a":a,"z":.814+.236*sin(3.*a+time)})
			for v:Creature in active:
				if not v.alive or v.ice_tick>time:continue
				if v.pos.distance_squared_to(at)>(4.6 if v.kind==KING else 1.375):continue
				v.ice_tick=time+(.184 if big else .427)
				frost(v,1.17)
				strike(v,(32. if big else 12.+kit.mastery*2.12)*.81,a,5,false,.39)
				if level>=3:
					fx("ice",v.pos,.288,a,1.85,5)
					for other:Creature in active:
						if other!=v and other.alive and other.ice_tick<=time and other.pos.distance_squared_to(v.pos)<3.42:
							strike(other,12.,radial_angle(v.pos,other.pos),5,false,.29)
	for i in range(fire.size()-1,-1,-1):
		var f=fire[i]
		f.age+=dt
		for v:Creature in active:
			if not v.alive or v.fire_tick>time:continue
			var r=f.r+(.942 if v.kind==KING else .14)
			if v.pos.distance_squared_to(f.p)>r*r:continue
			if f.credit==11 and not weave.clear_path(self,f.p,v.pos):continue
			v.fire_tick=time+.36
			var before=total_damage[f.credit]
			strike(v,(10.4+2.1*kit.mastery)*f.dmg,radial_angle(f.p,v.pos),f.credit,false,.174)
			if f.credit==11:weave.damage[Gear.Links.WIND]+=total_damage[11]-before
		if f.age>f.life:
			if f.burst:impulse(f.p,f.r*.87,17.8*f.dmg,f.credit,false)
			fire.remove_at(i)

func ranged(dt:float):
	if kit.picked.is_empty():return
	# Spread first shots and simultaneous cooldowns without losing stored time.
	while known<kit.picked.size():
		var item=kit.picked[known]
		reloads[item]=.021*float(known%7)
		known+=1
	for id in kit.picked:reloads[id]=maxf(-.166,reloads[id]-dt)
	var selected=[]
	for id in kit.picked:
		if id>=6 or reloads[id]>0.:continue
		if time-last_relic<.033:continue
		var rank=kit.mastery
		var bonus=kit.level[id]-1
		var area=kit.stat.area
		var weight=.82
		selected=shortlist(p,9.67 if id==0 else 8.685)
		if selected.is_empty() and (id<3 or id==3 and missiles.is_empty()):
			reloads[id]=.084
			continue
		var aim=selected[0].pos if selected.size()>0 else p+Vector2.from_angle(travel)*3.1
		var a=(aim-p).angle()
		counts[id]+=1
		var beat=counts[id]
		last_relic=time
		strike_relic_extra(id,aim)
		reloads[id]+=relic_period(id)
		match id:
			0:
				var n=2+mini(5,rank)+(2 if bonus>0 else 0)
				for i in n:
					var offset=(i-(n-1)*.5)*.342
					var from=p+Vector2.from_angle(a+PI/2.)*offset-Vector2.from_angle(a)*.239
					var target=selected[i%selected.size()]
					blade(from,target,1.67+absf(offset)*.17+world.terrain(p),(13.+rank*1.76)*weight,i==0 and rank>=2,.223*offset,.182+.016*i+minf(.119,p.distance_to(target.pos)*.008),bonus>=2)
			1:
				var n=1+floori(rank/3.)
				for i in n:
					var target=selected[(i*4)%selected.size()].pos
					var radius=area*(1.72+.212*rank)
					var links=mini(5,rank+1)+(2 if bonus>0 else 0)
					var item=schedule("bolt",target,.187+.086*i,(19.+rank*4.95)*weight,radius,id,i==0 and beat%3==0,a,links)
					fx("charge",target,item.left,a,radius,1)
					if bonus>=2:schedule("bolt",target,.663+.086*i,(13.+rank*3.92)*weight,radius*.82,id,false,a,links-1)
			2:
				var n=2+floori(rank*.65)+mini(bonus,1)
				for i in n:
					var target=selected[(i*2)%selected.size()].pos
					var yaw=(target-p).angle()+.584*sin(i*4.47+beat)
					schedule("ghost",target,float(i)*.082+.044,(15.+rank*2.46)*weight,(2.58+rank*.32)*area,2,i==n-1,yaw)
					if bonus>=2:schedule("scar",target,.448+i*.082,(12.+rank)*weight,3.11*area,2,false,yaw)
			3:
				var reach=(5.26+rank*.462)*(1.2 if bonus>0 else 1.)*area
				impulse(p,reach,6.*weight,3,false,true)
				schedule("pulse",p,.21,(24.+rank*4.7)*weight,reach,3,true)
				if bonus>=2:schedule("pulse",p,.531,21.*weight,reach*1.056,3,false)
			4:
				var size=(2.15+rank*.144)*area
				var duration=1.927+mini(1,bonus)
				ignite(p,size,duration,weight)
				ignite(aim,size*1.23,duration,weight)
				if beat%2==0:slash(p,a,4.476*area,24.+rank*2.,true,4)
			5:
				if selected:impulse(p,(4.46+rank*.677)*area,21.+rank*3.28,5,false)
	orbit(dt)

func deliver(dt:float):
	for i in range(queued.size()-1,-1,-1):
		var q=queued[i]
		if q.name=="talisman":
			if q.target.alive:q.p=q.target.pos
			q.visual.q=stop_at(q.from,q.p)
		q.left-=dt
		if q.left>.0001:continue
		queued.remove_at(i)
		var at=q.p
		match q.name:
			"ghost","scar","sunder":
				var delta=Vector2.from_angle(q.a)*q.r
				var from=at-delta
				var end=at+delta
				var blade_width=2.136 if q.name=="sunder" else 1.036
				fx(q.name,from,.244 if q.name!="sunder" else .369,q.a,q.r,q.id,q.big,end,1.17)
				for v:Creature in active:
					if not v.alive:continue
					var near=Geometry2D.get_closest_point_to_segment(v.pos,from,end)
					if v.pos.distance_squared_to(near)<blade_width*blade_width:
						strike(v,q.dmg,q.a,q.id,q.big,2.13 if q.big else 1.)
				if q.big:pause_hit(.196)
			"bolt":
				fx("bolt",at,.39,q.a,q.r,1,q.big)
				pause_hit(.286 if q.big else .091)
				for v:Creature in active:
					if v.alive and v.pos.distance_squared_to(at)<q.r*q.r:
						strike(v,q.dmg,radial_angle(at,v.pos,q.a),q.id,q.big,1.147)
				var struck=[]
				var start=at
				for j in q.repeat:
					var best=null
					var d2=37.191
					for v:Creature in active:
						if not v.alive or v.id in struck:continue
						var dist=v.pos.distance_squared_to(start)
						if dist<d2:
							best=v
							d2=dist
					if not best:break
					fx("arc",start,.156,q.a,.523,1,false,best.pos,best.eye)
					strike(best,q.dmg*.79*pow(.84,j),radial_angle(start,best.pos,q.a),q.id,false,.659)
					struck.append(best.id)
					start=best.pos
			"pulse":
				impulse(at,q.r,q.dmg,q.id,q.big)
			"talisman","glow":
				if q.name=="talisman":at=q.visual.q
				fx("bloom" if q.name=="talisman" else "block",at,.296,q.a,q.r,17 if q.name=="talisman" else q.id,q.big)
				for unit:Creature in active:
					if unit.alive and unit.pos.distance_squared_to(at)<q.r*q.r and world.cast(at,unit.pos,.04,1.12)>.99:
						strike(unit,q.dmg,q.a,q.id,q.big,.78)
			"flame":
				ignite(at,q.r,2.24,1.342)
				fx("flame",at,.554,q.a,q.r,4,true)
				for v:Creature in active:
					if v.alive and v.pos.distance_squared_to(at)<q.r*q.r:
						strike(v,q.dmg,q.a,4,true,2.12)

func burst(single:bool=false,selected:int=-1)->bool:
	var price=kit.cost if single else 100
	if ended or energy+.001<price or ultimate>0. or kit.gate>=0:return false
	if selected>=0 and not kit.lead(selected):return false
	energy=maxf(.0,energy-price)
	volley=[kit.highlighted] if single else kit.order()
	if single:ready_single(kit.highlighted)
	if single and 11 in kit.boons:
		var friend=Sets.pair(kit,kit.highlighted)
		if friend>=0:
			volley.append(friend)
			if break_invoked:second_break_id=friend
	if single and kit.stat.recall>0.:
		for id in kit.picked:reloads[id]-=.5
	in_volley=not single
	chain_index=0
	last_cast_time=time
	start_ultimate()
	return true

func start_ultimate():
	ultimate=1.64
	ultimate_id=volley[chain_index]
	origin=p
	ultimate_tick=0
	echo_marks.clear()
	bursts[ultimate_id]+=1
	if ridge.owns(2):ridge.chorus(self)
	if 8 in kit.boons:ignite(origin,2.38,2.,.72,BARE)
	if chain_index==0:
		freeze=maxf(.027,freeze)
		shield=maxf(.731 if not in_volley else 1.21,shield)
	else:
		sounds.append("ult"+str(ultimate_id))
	var pick=shortlist(p,15.69)
	prioritize(p,pick)
	primary_angle=(pick[0].pos-p).angle() if pick.size()>0 else travel
	if chain_index==0 and in_volley and kit.rank>=14:horizon(primary_angle)
	if not swing and dash<=0.:
		act("cast" if ultimate_id not in [2,4,9,BARE] else "break",.618 if chain_index==0 else .268,primary_angle)
	if chain_index==0 and not breach_live:notify("万宝齐鸣" if volley.size()>1 else Gear.ACT[ultimate_id],.939)
	fx("ultimate",origin,1.674 if volley.size()<3 else .482,primary_angle,11.9*kit.stat.area,ultimate_id,true)

func relic_cast(_id:int,_strong:bool=false):
	pass

func more_relics(_dt:float):
	pass

func special(dt:float):
	if ultimate<=0.:return
	# Preserve the established cadence, then hold a full chorus near 13 s.
	# Each entry still receives at least 14 simulation ticks, enough for
	# the nine ancestral hits and one independent cast of every later art.
	var cap=5.26*maxf(1.,volley.size()/42.)
	var fast=1. if volley.size()==1 else clampf(1.17+.22*volley.size(),1.,cap)
	if not in_volley and chain_index==0 and volley.size()==2 and second_break_id>=0 and time-respond_at<=.92:fast=3.81
	ultimate=maxf(0.,ultimate-dt*fast)
	var age=1.64-ultimate
	var interval=[.176,.207,.185,.342,.22,.286][ultimate_id] if ultimate_id<6 else .218
	var index=ultimate_tick
	var area=kit.stat.area
	if age>.116+interval*index:
		ultimate_tick+=1
		if ultimate_id>=6 and ultimate_id<BARE:
			if index==0:relic_cast(ultimate_id,true)
		else:ancestral_art(age,index,area)
	if ultimate<=.0:
		if chain_index+1<volley.size():
			chain_index+=1
			start_ultimate()
		else:
			if in_volley and 12 in kit.boons:final_forms()
			if in_volley and kit.rank>=10:realm_swords(5)
			in_volley=false
			if volley.size()>1:pause_hit(.288,.039)

func ancestral_art(age:float,index:int,area:float):
	var targets=shortlist(origin,16.617)
	prioritize(origin,targets)
	var count=targets.size()
	match ultimate_id:
		0:
			if index>=2 and index<=7:
				for i in mini(12,count):
					var a=(i*TAU/12.)+age*4.411
					var from=origin+Vector2.from_angle(a)*(2.81+.382*sin(i))
					blade(from,targets[0 if i==0 and break_invoked and breach_live else (i+index*3)%count],3.86+world.terrain(from),28.,true,sin(a)*1.33,.207+.011*i)
				if index in [2,5]:pause_hit(.346,.024)
			if index==8:
				var yaw=(targets[0].pos-origin).angle() if count else primary_angle
				var centre=origin+Vector2.from_angle(yaw)*4.13
				schedule("sunder",centre,.0,107.,10.26,0,true,yaw)
				act("break",.457,yaw)
				pause_hit(.521,.054)
		1:
			if index in [0,1,2,3,4,5]:
				for j in 2:
					var pt=targets[(index+j*5)%count].pos if count else origin+Vector2.from_angle(index*.963+j*PI)*6.34
					fx("charge",pt,.14,primary_angle,3.18,1,true)
					schedule("bolt",pt,.132,49.,3.18*area,1,true,float(j),3)
			if index==6:
				var at=targets[0].pos if count>0 else origin
				schedule("bolt",at,.168,126.,6.27*area,1,true,0.,8)
				fx("charge",at,.168,0.,6.27,1,true)
				pause_hit(.432,.035)
		2:
			if index<6:
				var a=primary_angle+index*2.39996
				if count:a=(targets[index%count].pos-origin).angle()
				var at=origin+Vector2.from_angle(a)*3.312
				echo_marks.append([at,a])
				schedule("ghost",at,.0,48.,8.41*area,2,true,a)
				if count>1:
					schedule("ghost",targets[(index+1)%count].pos,.08,32.,5.49*area,2,false,a+1.122)
				if index%2==1:act("back",.304,a)
			if index==7:
				for mark in echo_marks:schedule("scar",mark[0],.0,33.,9.54*area,2,true,mark[1])
				pause_hit(.51,.077)
				act("draw",.31,primary_angle)
		3:
			if index<3:
				impulse(origin,12.92*area,26.,3,true,true)
				pause_hit(.228,.021)
			if index==3:
				impulse(origin,13.22*area,118.,3,true,false)
				pause_hit(.564,.061)
		4:
			if index==1:
				slash(origin,primary_angle,8.4*area,67.,true,4)
				pause_hit(.491,.056)
			if index>=1 and index<=5:
				var radius=2.64*index*area
				for i in range(-2,3):
					var a=primary_angle+i*.502
					var at=origin+Vector2.from_angle(a)*radius
					schedule("flame",at,.025*absf(i),32.,2.89,4,true,a)
				if index==4:act("back",.43,primary_angle+PI)
			if index==6:slash(origin,primary_angle+PI,8.92*area,72.,true,4,-1)
		5:
			if index in [0,2,4]:impulse(p,(6.+5.*sin(age*1.89))*area,38.,5,true)
			if index==5:
				for v:Creature in active:
					if v.alive and v.ice_until>time:
						fx("ice",v.pos,.409,0.,2.54,5,true)
						strike(v,88.,radial_angle(p,v.pos),5,true,2.)
				pause_hit(.415,.041)
		BARE:
			var a=primary_angle+index*2.239
			slash(p,a,8.86*area,41.,true,BARE)
			act("draw" if index%2==0 else "back",.236,a)

func fade(list:Array,dt:float,duration:float=0.):
	for i in range(list.size()-1,-1,-1):
		var e=list[i]
		e.age+=dt
		if e.age>=(duration if duration>0. else e.life):
			list.remove_at(i)

func fade_ink(dt:float):
	fade(events,dt)
	fade(texts,dt,.576)
	fade(marks,dt,3.92)
	message_left=maxf(0.,message_left-dt)
	shake*=exp(-dt*10.67)

func tick(dt:float,input:Vector2=Vector2.ZERO):
	if ended or kit.gate>=0:return
	time+=dt
	sounds.clear()
	fade_ink(dt)
	pack.tick(dt)
	chain_duration=maxf(0.,chain_duration-dt)
	if chain_duration<=0.:chain=0
	var rank=kit.rank
	var turns=kit.extra_realms()
	var slain=kills
	move_player(dt,input)
	ridge.tick(self,dt)
	terrain_cut.moved(self)
	advance_hostiles(dt)
	if dead:return
	terrain_cut.tick(self,dt)
	if ended:return
	if int(time*5.)!=int((time-dt)*5.):log_visible()
	feedback(dt)
	melee(dt)
	ranged(dt)
	more_relics(dt)
	special(dt)
	advance_blades(dt)
	deliver(dt)
	weave.tick(self,dt)
	tide.advance(self,dt)
	tick_loot(dt)
	field_supplies(dt)
	pack.opportunity=pack.find_counter(self) if dash_cd<=.0 else -1
	travel_on()
	if not ended and kit.gate<0 and kit.rank>=15 and floori(kills/200.)>floori(slain/200.):
		horizon(facing)
	if (kit.rank!=rank or turns!=kit.extra_realms()) and not ended:
		energy=100.
		shield=maxf(1.,shield)
		realm_flash=2.61
		notify("踏入"+kit.realm_title+"　·　绝式已满",1.875)
		fx("gift",p,.756,facing,4.38,kit.highlighted,true)

func claim(which:int,refine_choice:bool=false)->int:
	var gold=kit.golden()
	var item=kit.refine(which) if refine_choice else kit.take(which)
	if item>=0:
		var note=("金匣　" if gold else "")+Gear.NAMES[item]+"　·　"+Gear.GRADES[kit.level[item]]
		if gold:
			sounds.append("gem")
			if kit.extra_dust:note+="　·　灵砂 +1"
			fx("gift",p,.89,travel,3.86,item,true)
		notify(note)
		shield=maxf(shield,.872)
		fx("gift",p,.614,facing,2.241,item)
	return item

func study(which:int):
	if not kit.choose(which):return false
	notify("习得　"+Gear.INSIGHTS[kit.learned.back()][0])
	shield=maxf(.792,shield)
	fx("gift",p,.572,facing,2.955,kit.highlighted)
	return true


func repel_missiles(reflect:bool):
	for i in range(missiles.size()-1,-1,-1):
		# Finishing a patrol can remove only its own feathers from the
		# remaining volley. A crow's distant shot must stay in play.
		if i>=missiles.size():continue
		var shot=missiles[i]
		if shot.p.distance_squared_to(p)>37.661:continue
		missiles.remove_at(i)
		fx("block",shot.p,.244,shot.angle,.87,16,true,Vector2.ZERO,1.141)
		if reflect:
			var from=shot.p
			var to=stop_at(from,from-shot.vec.normalized()*9.22)
			fx("pierce",from,.183,shot.angle+PI,.7,16,true,to,1.171)
			sweep_segment(from,to,.615,39.+kit.mastery*3.74,BARE,true)

func final_forms():
	# The full finale follows the current facing. The first hit is physical.
	var a=facing
	var end=stop_at(p,p+Vector2.from_angle(a)*14.296)
	slash(p,a,8.1,78.,true,BARE)
	fx("pierce",p,.254,a,1.,6,true,end,1.121)
	sweep_segment(p,end,1.557,144.,BARE,true,1.763)
	schedule("pulse",p,.202,88.,7.335,BARE,true)
	var list=shortlist(p,14.)
	for i in mini(6,list.size()):
		var unit=list[i]
		var item=schedule("talisman",unit.pos,.316+.053*i,99.,2.62,BARE,true,a)
		item.target=unit
		item.from=p
		item.visual=fx("tag",p,item.left,a,1.,17,true,item.p,1.3)
	pause_hit(.392,.031)

func feedback(dt:float):
	pair_left=maxf(.0,pair_left-dt)
	realm_flash=maxf(.0,realm_flash-dt)
	if hurt_frame!=last_pain:
		last_pain=hurt_frame
		if kit.stat.counter>0.:
			schedule("ghost",p,.127,46.+kit.grade*.674,5.98,BARE,true,facing)
			schedule("ghost",p,.274,46.+kit.grade*.674,5.98,BARE,true,facing+PI*.5)
		if 7 in kit.boons:
			impulse(p,5.83,25.+kit.grade*.722,BARE,false)
			repel_missiles(false)
			for v in active:
				if v.kind!=KING and v.delta<27.:v.stun=maxf(.797,v.stun)
	if kit.picked.size()<2:return
	pair_charge=maxf(0.,pair_charge-dt)
	if pair_charge>0.:return
	var id=kit.highlighted
	var count=kit.links(id)
	if joint(id,count):pair_charge=joint_period(count)
	else:pair_charge=.277

func rest_weapons():
	# Remove transit effects from the old arena. A running cascade may continue in the next.
	for arr in [shards,fire,swords,queued]:arr.clear()
	terrain_cut=Current.new()
	riposte=false
	swing=null
	dash_cd=.0
	dash=.0
	follow_step=.0
	flash_step=.0
	arc_cd=.073
	hit_power=.0
	pose="idle"
	pose_end=.0
	gesture=""
	gesture_end=-1.
	gesture_at=-1.
	accent=0
	pair_left=.0
	pair_charge=.0
	echo_ready.clear()
	push=Vector2.ZERO
	momentum=Vector2.ZERO
	shake=.0
	red=.0
	freeze=.0
	known=0
	for id in kit.picked:reloads[id]=.0
