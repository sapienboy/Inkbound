extends RefCounted
## Four trios share one read-only visual contract. Every hit uses the existing
## combat solver. No gameplay stream, random number or clock lives in the art.
const BASE=42
const END=54
const LAMP=42
const NEEDLE=43
const ARMILLARY=44
const EAGLE=45
const TIGER=46
const HIVE=47
const GATE=48
const SPRING=49
const CONCH=50
const AXE=51
const TUBE=52
const ANVIL=53
const NAMES=[
 "七星灯","引星针","浑天仪","唤鹰哨","山君符","金蜂巢",
 "玄潮闸","涌泉石","镇海螺","断岳铡","霹雳筒","锻剑砧"]
const SHORT=[
 "星灯","星针","天仪","鹰哨","虎符","蜂巢",
 "潮闸","泉石","海螺","山铡","雷筒","剑砧"]
const ACT=[
 "北斗移天","穿星引渡","乾坤倒转","鹰击长空","百兽伏地","群蜂逐日",
 "四海封关","泉脉九涌","沧浪三叠","斩尽残云","三叩雷门","千锤出锋"]
const USE=[
 "走过的地方留下星点，点灯后星火追敌","飞针穿敌，连向你或附近的星点","星珠绕身旋转，撞伤靠近的敌人",
 "放鹰俯冲，优先扑击飞妖","猛虎扑敌，落地时吼退周围敌人","先追中毒的敌人，击杀后换目标",
 "在身前立闸挡飞羽，收闸时推出一道浪","泉水从目标脚下喷出，冲伤周围的敌人","向前吹出一道越来越宽的浪",
 "优先劈残血敌人，直接斩杀残血小妖","向前散射铁砂，贴近时能连中多发","落锤震伤敌人，兵招命中时放出剑气"]
const ROLES=[
 "步行布星","穿线折返","环身截敌","俯冲猎空","虎扑震退","蜂群追击",
 "截羽推浪","泉涌破群","扇浪开路","残血追斩","近身散射","命中出剑"]
const SECOND=[
 "最多留下 5 颗星","常招多放一针","每环多一颗星珠",
 "常招多放一只鹰","虎啸能震退更远的敌人","每群多 2 只金蜂",
 "闸门加宽，挡得更久","常招在原地再喷一次","浪的范围更宽",
 "半血以下的小妖可直接斩杀","每轮多射 2 发铁砂","每次多锻一把剑"]
const LAST=[
 "星火命中时伤及周围的敌人","收线时迸出一团星火","星环收拢时再斩一次",
 "扑中飞妖时再掀起一阵风","虎啸能打断小妖的扑咬","换目标后蜂刺增伤，还能溅射",
 "挡下飞羽时震伤附近的敌人","泉涌时震晕小妖","浪退回来时再打一次",
 "斩杀后再劈一只","近距离命中可以破甲","剑气穿透目标，还能斩到后排"]
const RELEASE=[
 "七盏灯排成北斗，依次爆炸。沿路留下的星点也会点燃。",
 "5 枚飞针穿过敌群，收线时再斩一次。",
 "两道星环反向旋转，内圈扫近处，外圈扫远处。",
 "4 只鹰从两侧依次俯冲，优先扑击飞妖。",
 "3 只猛虎接连扑进敌群，落地时各吼一次。",
 "3 群金蜂依次出击，换目标后用完剩下的蜂刺。",
 "四面立闸挡飞羽，你能穿过。收闸时各推一道浪，断招时正面先推。",
 "前方 9 道泉水依次喷出，遇到山石就停。",
 "向三个方向推浪。站在两道浪交界处的敌人会多挨一次。",
 "连落 4 铡，优先追斩残血敌人。",
 "左右扫射 3 轮铁砂，最后一轮的中间一发能穿透敌人。",
 "连锤 3 次，锻出飞剑。兵招每次命中，就放出一把。"]
const CYCLE=[2.17,1.88,2.73,1.89,2.56,2.31,3.12,2.21,2.43,2.29,1.99,2.85]
const JOINT_NAMES=["七曜连珠","鹰扬虎啸","倒卷沧溟","一炉开山"]
const JOINT_TIPS=[
 "连起 3 颗星，星线合拢后爆炸","鹰先扑中目标，虎和蜂群跟上，虎啸能震得更远",
 "立闸挡飞羽，泉水喷出，再向前推浪","先射铁砂，再落重铡，兵招命中时追加剑气"]

var casts=[]
var traces=[]
var stars=[]
var charges=0
var gates=0
var implement=-1

var star_meter=.0
var last_step=Vector2.INF
var stored=[]
var next_edge=.0
var returns=[]
var star_drops=0
var star_catches=0
var dives=0
var transfers=0
var deflections=0
var judgements=0
var edge_count=0
const STAR_SPACING=3.15
const STAR_LIFE=6.4
const TRACE_LIMIT=46
const CHARGE_LIMIT=4
const STING_KEEP=1.84
const STING_MARGIN=1.4
const DIPPER=[Vector2(.0,.0),Vector2(.72,-1.93),Vector2(-.25,-4.04),
	Vector2(1.28,-5.92),Vector2(3.68,-6.6),Vector2(4.38,-4.07),Vector2(2.04,-3.11)]

func reset():
	casts.clear()
	traces.clear()
	stars.clear()
	stored.clear()
	returns.clear()
	charges=0
	gates=0
	implement=-1
	star_meter=.0
	last_step=Vector2.INF
	next_edge=.0
	star_drops=0
	star_catches=0
	dives=0
	transfers=0
	deflections=0
	judgements=0
	edge_count=0

# A technique owns only numeric snapshots, attack paths and its own targets.
# A joint may deploy a different implement, but the leader receives credit.
func _make(id:int,kind:String,start:Vector2,end:Vector2,life:float,delay:float,r:float,force:float,tier:int,big:bool,credit:int=-1)->Dictionary:
	var q={"id":id,"type":kind,"p":start,"prev":start,"base":start,"end":end,
		"a":(end-start).angle(),"age":-delay,"life":life,"big":big,"r":r,"width":.0,
		"phase":0,"points":PackedVector2Array(),"credit":id if credit<0 else credit,
		"tier":tier,"joint":credit>=0,"force":force,"hits":[],"target":null}
	casts.append(q)
	return q

func _mark(q:Dictionary,kind:String,p:Vector2,r:float,life:float=.247,phase:int=0,end:Vector2=Vector2.INF):
	# Only decorative remnants have a queue limit. Damage is already determined.
	if traces.size()>=TRACE_LIMIT:traces.pop_front()
	var to=p if end==Vector2.INF else end
	traces.append({"id":q.id,"type":kind,"p":p,"base":p,"prev":p,"end":to,
		"age":.0,"life":life,"r":r,"width":r,"phase":phase,"a":q.a if p==to else (to-p).angle(),
		"points":PackedVector2Array(),"big":q.big,"joint":q.joint})

func _live(v)->bool:
	return v and v.alive and v.ward<=.0

func _open(b,a:Vector2,z:Vector2)->bool:
	return b.world.cast(a,z,.067,b.world.terrain(a)+.992)>=.999

func _clip(b,a:Vector2,z:Vector2)->Vector2:
	return b.stop_at(a,z.clampf(-b.world.LIMIT,b.world.LIMIT))

func _seek(b,id:int,at:Vector2,span:float,skip:Array=[]):
	var best=null
	var cost=INF
	for v in b.active:
		if not _live(v) or v in skip:continue
		var d=at.distance_squared_to(v.pos)
		if d>span*span:continue
		var score=d-48.*float(v.kind>=b.ELITE)
		if id==EAGLE:score-=500.*float(v.kind==b.CROW)
		elif id==AXE:
			score=d*.1+400.*float(v.hp)/maxi(1,v.max_hp)
		elif id in [TIGER,ANVIL]:score-=173.*float(v.kind>=b.ELITE)
		if score<cost and _open(b,at,v.pos):
			cost=score
			best=v
	if id==HIVE and best and best.kind<b.ELITE and cost>STING_KEEP*STING_KEEP and best.venom_until<=b.time:
		# Only compare regular enemies of the same kind. The squared cap
		# narrows the preference further at range. Leave enough venom life
		# for launch and travel at 30 Hz, and never steal a manual E reply.
		if b.weave.eligible(b,b.weave.Book.VENOM):
			var edge=minf(span*span,minf(cost+9.,pow(sqrt(cost)+STING_MARGIN,2.)))
			for v in b.active:
				if not _live(v) or v.kind!=best.kind or v.venom_until<=b.time+.30 or v in skip:continue
				var d=at.distance_squared_to(v.pos)
				if d<=edge and _open(b,at,v.pos):
					best=v
					edge=d
	return best

func _axis(b,from:Vector2,to:Vector2)->Vector2:
	return from.direction_to(to) if from.distance_squared_to(to)>.001 else Vector2.from_angle(b.travel)

# The damage ledger belongs to the leader, but a reaction checks the
# implement which actually struck. Preserve an outer source around every hit,
# including a sweep and a rebound deferred from the projectile iterator.
func _land(b,q:Dictionary,v,raw:float,angle:float,kick:float):
	var outer=implement
	implement=q.id
	b.strike(v,raw*q.force,angle,q.credit,q.big,kick)
	implement=outer

func _area(b,q:Dictionary,at:Vector2,radius:float,raw:float,kick:float=1.,stop:float=.0,skip=null):
	for v in b.active:
		if v==skip or not _live(v):continue
		var rr=radius+v.radius*.618
		if at.distance_squared_to(v.pos)>rr*rr or not _open(b,at,v.pos):continue
		if stop>0. and v.kind<b.ELITE:
			v.stun=maxf(v.stun,stop)
			v.leap=.0
			v.lift=.0
		_land(b,q,v,raw,b.radial_angle(at,v.pos,q.a),kick)

func _passed(b,q:Dictionary,from:Vector2,to:Vector2,width:float,raw:float,kick:float=1.):
	var outer=implement
	implement=q.id
	b.sweep_segment(from,to,width,raw*q.force,q.credit,q.big,kick,q.hits)
	implement=outer

func _star_path(b,dt:float):
	for j in range(stars.size()-1,-1,-1):
		var x=stars[j]
		x.age+=dt
		if x.age>=x.life:stars.remove_at(j)
	if last_step==Vector2.INF:last_step=b.p
	var step=last_step.distance_to(b.p)
	last_step=b.p
	if step>3.9:
		star_meter=.0
		return
	star_meter+=step
	if star_meter<STAR_SPACING:return
	star_meter-=STAR_SPACING
	for x in stars:
		if x.p.distance_squared_to(b.p)<1.831:return
	var tier=b.kit.level[LAMP]
	if stars.size()>=(5 if tier>=2 else 3):stars.pop_front()
	stars.append({"p":b.p,"age":.0,"life":STAR_LIFE})
	star_drops+=1
	b.weave.drop_star(b,b.p)

func _light(b,from:Vector2,v,force:float,tier:int,big:bool,delay:float,base_power:float):
	var q=_make(LAMP,"lamp",from,v.pos,.24,delay,1.884*b.kit.stat.area,force,tier,big)
	q.target=v
	q.raw=base_power

func _lamps(b,target,aim:Vector2,force:float,tier:int,big:bool):
	if target:_light(b,b.p,target,force,tier,big,.0,33.4 if not big else 26.6)
	for i in stars.size():
		var at=stars[i].p
		var victim=_seek(b,LAMP,at,11.63)
		if victim:_light(b,at,victim,force,tier,big,.045*(i+1),9.9 if not big else 13.4)
	if not big:return
	var q=_make(LAMP,"dipper",aim,aim,.934,.0,2.833*b.kit.stat.area,force,tier,true)
	q.a=b.radial_angle(b.p,aim)
	q.target=target
	for offset in DIPPER:
		var point=aim+offset.rotated(q.a)*.957
		q.points.append(_clip(b,b.p,point))
	q.next=.12

func _pin(b,aim:Vector2,force:float,tier:int,big:bool):
	var origin=b.p
	var axis=_axis(b,origin,aim)
	var n=5 if big else 2 if tier>=2 else 1
	for i in n:
		var turn=(1. if i%2 else -1.)*ceilf(i*.5)*(.318 if big else .172)
		var dir=axis.rotated(turn)
		var to=_clip(b,origin,origin+dir*clampf(origin.distance_to(aim)+3.2,9.13,17.92))
		var q=_make(NEEDLE,"needle",origin,to,.61,.057*i,.547*b.kit.stat.area,force,tier,big)
		var endpoint=origin
		var gap=INF
		for x in stars:
			var dist=x.p.distance_squared_to(to)
			if dist<gap and dist>6. and _open(b,to,x.p):
				gap=dist
				endpoint=x.p
		q.points.append(endpoint)
		q.woven=gap<INF
		q.width=q.r

func _rings(b,aim:Vector2,force:float,tier:int,big:bool):
	var gap=clampf(b.p.distance_to(aim),2.46,16.56 if big else 12.06)
	for j in (2 if big else 1):
		var radius=gap if not j else (6.971 if gap<4.81 else 3.691)
		var q=_make(ARMILLARY,"orbit",b.p,aim,1.56,.087*j,radius,force,tier,big)
		q.phase=j
		q.angle0=q.a+float(j)*.849
		q.radius=radius
		q.width=.797*b.kit.stat.area
		q.points.resize(3 if tier>=2 else 2)
		q.until={}
		_orbit_positions(b,q,.0)

func _eagle(b,v,aim:Vector2,force:float,tier:int,big:bool,i:int,credit:int=-1):
	var offset=_axis(b,b.p,aim).rotated((1. if i%2 else -1.)*(1.678+.143*i))
	var from=_clip(b,b.p,b.p+offset*(3.218 if big else 1.704))
	if not _open(b,from,aim):from=b.p
	var dir=_axis(b,from,aim)
	var end=_clip(b,from,aim+dir*3.471)
	var q=_make(EAGLE,"eagle",from,end,.36,.088*i,1.078*b.kit.stat.area,force,tier,big,credit)
	q.points.append(aim)
	q.target=v
	q.spotted=false
	return q

func _tiger(b,v,aim:Vector2,force:float,tier:int,big:bool,i:int,credit:int=-1):
	var from=b.p
	if i:
		var offset=_axis(b,b.p,aim).orthogonal()*(4.473 if i%2 else -4.473)
		from=_clip(b,b.p,b.p+offset)
		if not _open(b,from,aim):from=b.p
	var q=_make(TIGER,"tiger",from,_clip(b,from,aim),.56,.20*i+(.173 if credit>=0 else .0),
		(3.869 if tier>=2 else 2.65)*b.kit.stat.area,force,tier,big,credit)
	q.target=v
	q.width=1.17*b.kit.stat.area
	return q

func _hive(b,v,aim:Vector2,force:float,tier:int,big:bool,i:int,credit:int=-1):
	var side=_axis(b,b.p,aim).orthogonal()*(i-1 if big and credit<0 else 0.)
	var from=_clip(b,b.p,b.p+side*2.674)
	var n=5 if tier>=2 else 3
	var q=_make(HIVE,"hive",from,aim,.109+.145*n,.133*i,.614,force,tier,big,credit)
	q.next=.043
	q.remaining=n
	q.target=v
	q.changed=false
	return q

func _gate(b,dir:Vector2,span:float,force:float,tier:int,big:bool,credit:int=-1,reply:bool=false):
	var distance=clampf(span*.625,.376,2.442)
	var at=_clip(b,b.p,b.p+dir*distance)
	var r=(4.472 if tier>=2 else 3.114)*minf(1.43,b.kit.stat.area)
	var side=dir.orthogonal()*r
	# On a timed reply only the front wall breaks early. The other three
	# still block incoming fire for the full duration, and the king must
	# actually be struck by the moving crest to interrupt its attack.
	var duration=.178 if reply else 1.54 if tier>=2 else 1.08
	var q=_make(GATE,"tidewall",_clip(b,at,at-side),_clip(b,at,at+side),duration+.43,.0,r,force,tier,big,credit)
	q.a=dir.angle()
	q.p=at
	q.prev=at
	q.center=at
	q.tip=_clip(b,at,at+dir*maxf(10.02,span-distance+.587))
	q.side=side
	q.width=.42
	q.hold=duration
	q.hits={}
	q.next=.0
	gates+=1

func _spring(b,at:Vector2,force:float,tier:int,big:bool,delay:float,credit:int=-1):
	var q=_make(SPRING,"spring",at,at,.24,delay,(2.68 if big else 2.47)*b.kit.stat.area,force,tier,big,credit)
	q.a=b.radial_angle(b.p,at)

func _wave(b,dir:Vector2,force:float,tier:int,big:bool,delay:float=.0,credit:int=-1,gap:float=.0):
	var span=(13.13 if big else 12.027)*minf(b.kit.stat.area,1.36)
	span=maxf(span,gap)
	var q=_make(CONCH,"fan",b.p,b.p+dir*span,.91 if tier>=3 else .54,delay,.0,force,tier,big,credit)
	q.span=span
	q.width=(1.345 if tier>=2 else 1.092) if big and credit<0 else (.956 if tier>=2 else .661)
	q.inward=tier>=3
	q.hits={}

func _axe(b,v,aim:Vector2,force:float,tier:int,big:bool,delay:float,repeat:bool,credit:int=-1):
	var q=_make(AXE,"guillotine",aim,aim,.31,delay,(2.286 if big else 2.594)*b.kit.stat.area,force,tier,big,credit)
	q.source=b.p
	q.a=b.radial_angle(b.p,aim)
	q.target=v
	q.repeat=repeat

func _scatter(b,axis:Vector2,force:float,tier:int,big:bool,i:int,credit:int=-1):
	var dir=axis.rotated(.146 if i==1 else -.146 if i==2 else .0)
	var q=_make(TUBE,"scatter",b.p,b.p+dir*11.83,.14,.163*i,.219*b.kit.stat.area,force,tier,big,credit)
	var n=7 if tier>=2 else 5
	q.phase=i
	q.width=.464
	for j in n:
		var turn=(2.*j/float(n-1)-1.)*q.width
		var shot=dir.rotated(turn)*11.83
		if i==2 and j==(n>>1):shot=axis*16.56
		q.points.append(_clip(b,q.base,q.base+shot))
	q.fired=false

func _hammer(b,v,aim:Vector2,force:float,tier:int,big:bool,i:int,credit:int=-1):
	var q=_make(ANVIL,"hammer",aim,aim,.24,.234*i,(3.688 if credit>=0 else 2.863)*b.kit.stat.area,force,tier,big,credit)
	q.target=v
	q.a=b.radial_angle(b.p,aim)
	q.source=b.p
	q.give=(1+int(tier>=2)) if not i or credit>=0 else 1

# A gate is useful even if there is no living archer left in the scene.
# Aim at the earliest incoming trajectory instead of the last slain archer.
func _incoming(b)->Vector2:
	var best=INF
	var point=Vector2.INF
	for shot in b.missiles:
		var axis=shot.get("vec",Vector2.ZERO)
		if axis.length_squared()<.01:continue
		var until=(b.p-shot.p).dot(axis)/axis.length_squared()
		if until<=.0 or until>1.18 or until>best:continue
		if (shot.p+axis*until).distance_squared_to(b.p)>9.:continue
		if not _open(b,b.p,shot.p):continue
		point=shot.p
		best=until
	return point

func cast(b,id:int,big:bool):
	if id<BASE or id>=END:return
	var tier=int(b.kit.level[id])
	if tier<=0:return
	var force=(1.+.093*b.kit.mastery+.139*mini(2,tier-1))*(1.865 if big else 1.)
	var reach=16.56 if big else 12.06
	var focus=null
	if big and not b.in_volley and b.break_invoked and b.breach_live and id in [b.break_id,b.second_break_id]:
		if b.p.distance_squared_to(b.boss.pos)<reach*reach and _open(b,b.p,b.boss.pos):focus=b.boss
	var target=focus if focus else _seek(b,id,b.p,reach)
	var aim=target.pos if target else b.p+Vector2.from_angle(b.travel)*5.76
	if id==GATE and not focus:
		var incoming=_incoming(b)
		if incoming.is_finite():aim=incoming
	aim=_clip(b,b.p,aim)
	var dir=_axis(b,b.p,aim)
	if not big:
		b.strike_relic_extra(id,aim)
		b.sounds.append("charm"+str(id))
	match id:
		LAMP:_lamps(b,target,aim,force,tier,big)
		NEEDLE:_pin(b,aim,force,tier,big)
		ARMILLARY:_rings(b,aim,force,tier,big)
		EAGLE:
			var chosen=[]
			for j in (4 if big else 2 if tier>=2 else 1):
				var v=_seek(b,id,b.p,reach,chosen) if j else target
				if v:chosen.append(v)
				else:v=target
				_eagle(b,v,v.pos if v else aim,force,tier,big,j)
		TIGER:
			for j in (3 if big else 1):_tiger(b,target,aim,force,tier,big,j)
		HIVE:
			var chosen=[]
			for j in (3 if big else 1):
				var v=_seek(b,id,b.p,reach,chosen) if j else target
				if v:chosen.append(v)
				else:v=target
				_hive(b,v,v.pos if v else aim,force,tier,big,j)
		GATE:
			for j in (4 if big else 1):
				_gate(b,dir.rotated(PI*.5*j),b.p.distance_to(aim),force,tier,big,-1,j==0 and focus!=null)
		SPRING:
			_spring(b,aim,force,tier,big,.0)
			if big:
				# Two staggered banks around the target, clipped to the
				# player's side of the nearest wall before registering.
				for i in 8:
					var offset=dir*(floori(i*.5)-1.5)*2.043+dir.orthogonal()*(1.781 if i%2 else -1.781)
					_spring(b,_clip(b,b.p,aim+offset),force,tier,big,.117+i*.086)
			elif tier>=2:_spring(b,aim,force,tier,false,.259)
		CONCH:
			for i in (3 if big else 1):
				_wave(b,dir.rotated(TAU*i/3.),force,tier,big,.092*i,-1,b.p.distance_to(aim) if not i else .0)
		AXE:
			var chosen=[]
			for i in (4 if big else 1):
				var v=_seek(b,id,b.p,reach,chosen) if i else target
				if v:chosen.append(v)
				else:v=target
				_axe(b,v,v.pos if v else aim,force,tier,big,.171*i,tier>=3)
		TUBE:
			for i in (3 if big else 1):_scatter(b,dir,force,tier,big,i)
		ANVIL:
			for i in (3 if big else 1):_hammer(b,target,aim,force,tier,big,i)

func joint(b,id:int,tier:int)->bool:
	if tier<2 or id<BASE or id>=END:return false
	var target=_seek(b,id,b.p,13.7)
	if not target:return false
	var aim=target.pos
	var dir=_axis(b,b.p,aim)
	var full=tier>=3
	var force=(1.+.14*b.kit.mastery)*(1.784 if full else 1.29)
	var size=minf(1.361,b.kit.stat.area)
	match floori((id-BASE)/3.):
		0:
			var q=_make(LAMP,"starnet",aim,aim,.53,.0,(4.963 if full else 3.987)*size,force,tier,true,id)
			var basis=aim.direction_to(stars.back().p) if stars else dir
			if basis.length_squared()<.1:basis=dir
			for j in 3:
				var arm=basis.rotated(TAU*j/3.)*q.r
				q.points.append(_clip(b,aim,aim+arm))
			q.a=basis.angle()
			q.width=.847*size
			q.start=q.points.duplicate()
		1:
			# Retain the two lightweight cast records until the tiger leaves.
			# A dying target can redirect the whole hunt without spawning
			# another eagle, another tiger or a fresh supply of bees.
			var scout=_eagle(b,target,aim,force*.834,tier,true,0,id)
			var swarm=_hive(b,target,aim,force*.89,tier,true,0,id)
			swarm.age=-.128
			var leap=_tiger(b,target,aim,force*.943,tier,true,0,id)
			leap.scout=scout
			leap.swarm=swarm
		2:
			_gate(b,dir,b.p.distance_to(aim),force*.781,tier,true,id)
			_spring(b,aim,force,tier,true,.0,id)
			if full:_spring(b,aim,force*.721,tier,true,.342,id)
			_wave(b,dir,force*.91,tier,true,.329,id,b.p.distance_to(aim))
		3:
			_scatter(b,dir,force*.879,tier,true,0,id)
			_axe(b,target,aim,force*.941,tier,true,.054,false,id)
			_hammer(b,target,aim,force*.72,tier,true,1,id)
	return true

func intercept(b,feather,dest:Vector2)->bool:
	if gates==0:return false
	for q in casts:
		if q.id!=GATE or q.age<.0 or q.phase!=0:continue
		var x=Geometry2D.get_closest_point_to_segment(feather.p,q.base,q.end)
		var z=Geometry2D.get_closest_point_to_segment(dest,q.base,q.end)
		var touch=feather.p.distance_squared_to(x)<=q.width*q.width
		if not touch and dest.distance_squared_to(z)>q.width*q.width:
			var crossing=Geometry2D.segment_intersects_segment(feather.p,dest,q.base,q.end)
			if crossing==null:continue
			z=crossing
		var at=x if touch else z
		deflections+=1
		_mark(q,"breakwater",at,1.564,.209)
		if not b.sounds.has("block"):b.sounds.append("block")
		b.weave.intercept(b,GATE,at)
		# Return damage is deferred. Killing a guardian while its feather
		# array is being iterated would invalidate the caller's index.
		if q.tier>=3:returns.append([q,at])
		return true
	return false

func weapon_hit(b,v,angle:float,heavy:bool):
	# Spend once per swing. Several targets in a broad palm strike still
	# leave a blade for the next attack. No recursion from a forged blade.
	if charges==0 or b.time<next_edge or b.ended or b.kit.gate>=0:return
	var stock=stored.pop_front()
	charges=stored.size()
	next_edge=b.time+.169
	edge_count+=1
	var axis=b.p.direction_to(v.pos)
	if axis.length_squared()<.01:axis=Vector2.from_angle(angle)
	var to=v.pos+axis*(4.411 if stock.tier>=3 else .253)
	var q=_make(ANVIL,"tempered",b.p,_clip(b,b.p,to),.168,.0,.864*b.kit.stat.area,
		stock.force*(1.173 if heavy else 1.),stock.tier,stock.big,stock.credit if stock.joint else -1)
	q.width=q.r

func _grant(q):
	for j in q.give:
		if stored.size()==CHARGE_LIMIT:stored.pop_front()
		stored.append({"credit":q.credit,"tier":q.tier,"force":q.force,"big":q.big,"joint":q.joint})
	charges=stored.size()

func _lamp_step(b,q,done:bool,u:float)->bool:
	if not _live(q.target):
		q.target=_seek(b,LAMP,q.p,9.72)
		if not q.target:return true
	q.end=_clip(b,q.base,q.target.pos)
	q.p=q.base.lerp(q.end,u)
	q.a=b.radial_angle(q.base,q.end)
	if not done:return false
	if q.target.pos.distance_squared_to(q.end)<.014:
		_land(b,q,q.target,q.raw,q.a,.52)
		if q.tier>=3:_area(b,q,q.p,q.r,q.raw*.48,.49)
	_mark(q,"star",q.p,q.r if q.tier>=3 else .716)
	return true

func _dipper_step(b,q,done:bool)->bool:
	while q.phase<7 and q.age>=q.next-.0001:
		var point=q.points[q.phase]
		_mark(q,"star",point,q.r,.329,q.phase)
		_area(b,q,point,q.r,32.2,.39)
		q.phase+=1
		q.next+=.117
	return done

func _needle_step(b,q,done:bool)->bool:
	if q.phase==0:
		q.p=q.base.lerp(q.end,minf(1.,q.age/.2))
		_passed(b,q,q.prev,q.p,q.r,19. if q.big else 21.4,.44)
		if q.age>=.2-.0001:
			q.phase=1
			q.hits.clear()
			_mark(q,"thread",q.base,q.r,.134,0,q.end)
	if q.phase==1 and q.age>=.286:
		q.phase=2
		q.a=(q.points[0]-q.end).angle()
		if q.woven:star_catches+=1
	if q.phase==2:
		q.p=q.end.lerp(q.points[0],clampf((q.age-.286)/.324,.0,1.))
		_passed(b,q,q.prev,q.p,q.r*(1.52 if q.woven else 1.241),26.4 if q.woven else 19. if q.big else 16.6,.61)
		if done:
			_mark(q,"thread",q.end,q.r,.209,1,q.p)
			if q.tier>=3:
				var r=2.358*b.kit.stat.area
				_mark(q,"spark",q.p,r,.29)
				_area(b,q,q.p,r,19. if q.big else 15.4,1.177)
	return done

func _orbit_positions(b,q,u:float):
	q.base=b.p
	var direction=-1. if q.phase else 1.
	q.a=q.angle0+direction*TAU*(1.176*u+.126*u*u)
	q.r=q.radius*(1.-.843*smoothstep(.758,1.,u))
	for j in q.points.size():
		var pos=q.base+Vector2.from_angle(q.a+TAU*j/q.points.size())*q.r
		q.points[j]=_clip(b,q.base,pos)
	q.p=q.points[0]

func _orbit_step(b,q,done:bool,u:float)->bool:
	_orbit_positions(b,q,u)
	var direction=-1. if q.phase else 1.
	for v in b.active:
		if not _live(v) or q.until.get(v.id,.0)>q.age:continue
		var r=q.width+v.radius
		if v.pos.distance_squared_to(q.base)>(q.r+r)*(q.r+r):continue
		for pt in q.points:
			if pt.distance_squared_to(v.pos)>r*r:continue
			if not _open(b,pt,v.pos):continue
			q.until[v.id]=q.age+.491
			_land(b,q,v,(23.1 if q.big else 20.4),(pt-q.base).angle()+direction*PI*.5,.62)
			break
	if done and q.tier>=3:
		var r=4.267*b.kit.stat.area
		_mark(q,"close",q.base,r,.317)
		_area(b,q,q.base,r,22.,1.329)
	return done

func _net_step(b,q,done:bool,u:float)->bool:
	var radius=1.-smoothstep(.25,.979,u)
	for i in 3:q.points[i]=q.p.lerp(q.start[i],radius)
	for i in 3:
		var a=q.points[i]
		var z=_clip(b,a,q.points[(i+1)%3])
		_passed(b,q,a,z,q.width,34.,.794)
	if done:
		_mark(q,"nova",q.p,q.r,.33)
		_area(b,q,q.p,q.r,47.,1.714)
	return done

func _eagle_step(b,q,done:bool,u:float)->bool:
	q.p=q.base.lerp(q.end,u*(.56+.44*u))
	var hp=q.target.hp if q.target else 0
	_passed(b,q,q.prev,q.p,q.r,32.3 if q.big else 39.,.887)
	if not q.spotted and hp>0 and q.target.hp<hp and q.target.id in q.hits:
		q.spotted=true
		if q.target.kind==b.CROW:
			dives+=1
			var r=3.047*b.kit.stat.area if q.tier>=3 else .684
			_mark(q,"feather",q.p,r)
			if q.tier>=3:_area(b,q,q.p,r,26.9,1.138)
		elif q.joint:_mark(q,"feather",q.target.pos,1.174,.279,1)
	if done:_mark(q,"stoop",q.base,q.r,.198,0,q.end)
	return done

func _tiger_step(b,q,done:bool)->bool:
	if q.phase==0:
		if q.joint and _live(q.swarm.target):q.target=q.swarm.target
		if _live(q.target):
			q.end=_clip(b,q.base,q.target.pos)
			q.a=b.radial_angle(q.base,q.end)
		if q.age<.28:return false
		q.phase=1
		if q.joint and q.scout.spotted:q.r*=1.183
	q.p=q.base.lerp(q.end,clampf((q.age-.28)/.28,.0,1.))
	_passed(b,q,q.prev,q.p,q.width,24. if q.big else 27.6,.86)
	if done:
		_mark(q,"roar",q.end,q.r,.339)
		_area(b,q,q.end,q.r,28.6 if q.big else 32.1,2.42,.36 if q.tier>=3 else .0)
	return done

func _hive_step(b,q,done:bool)->bool:
	while q.remaining and q.age>=q.next:
		if not _live(q.target) or not _open(b,q.base,q.target.pos):
			if q.target:q.changed=true
			q.target=_seek(b,HIVE,q.base,13.87)
			if not q.target:return done
			if q.changed:transfers+=1
		q.end=q.target.pos
		q.a=b.radial_angle(q.base,q.end)
		var shot=_make(HIVE,"bee",q.base,q.end,.22,.0,q.r,q.force,q.tier,q.big,q.credit if q.joint else -1)
		shot.target=q.target
		shot.phase=int(q.changed)
		shot.rerouted=false
		q.remaining-=1
		q.next+=.145
		q.phase+=1
	return done

func _bee_step(b,q,done:bool,u:float)->bool:
	# A drifter may switch prey exactly once. Dense dying packs cannot
	# keep a swarm airborne indefinitely, or create an extra sting.
	if not _live(q.target):
		if q.rerouted:return true
		q.target=_seek(b,HIVE,q.p,9.76)
		if not q.target:return true
		q.base=q.p
		q.end=q.target.pos
		q.age=.0
		q.rerouted=true
		q.phase=1
		transfers+=1
		return false
	q.end=_clip(b,q.base,q.target.pos)
	q.a=b.radial_angle(q.base,q.end)
	q.p=q.base.lerp(q.end,u)
	if not done:return false
	if q.target.pos.distance_squared_to(q.end)<.014:
		var raw=15.3 if q.big else 17.1
		if q.phase and q.tier>=3:raw*=1.55
		_land(b,q,q.target,raw,q.a,.25)
		_mark(q,"sting",q.p,1.604 if q.phase and q.tier>=3 else q.r,.19,q.phase)
		if q.phase and q.tier>=3:_area(b,q,q.p,1.604,9.7,.297,.0,q.target)
	return true

func _gate_step(b,q,done:bool)->bool:
	if q.age<q.hold:
		if q.age<q.next:return false
		q.next+=.073
	else:
		if q.phase==0:
			q.phase=1
			q.hits.clear()
		q.p=q.center.lerp(q.tip,clampf((q.age-q.hold)/.43,.0,1.))
		q.base=_clip(b,q.p,q.p-q.side)
		q.end=_clip(b,q.p,q.p+q.side)
	# The push must follow the normal of the moving wall. A segment
	# sweep here would push wounded enemies sideways along its edge.
	var half=q.p.distance_to(q.prev)*.5
	var offset=(q.p-q.prev)*.5
	for v in b.active:
		if not _live(v) or v.id in q.hits:continue
		var near=Geometry2D.get_closest_point_to_segment(v.pos+offset,q.base,q.end)
		var r=half+(.51 if q.phase else q.width)+v.radius
		if v.pos.distance_squared_to(near-offset)>r*r or not _open(b,near,v.pos):continue
		q.hits[v.id]=true
		var raw=(42.2 if q.big else 41.5) if q.phase else 15.8
		_land(b,q,v,raw,q.a,1.838 if q.phase else 1.12)
	if done:_mark(q,"surge",q.base,.817,.201,1,q.end)
	return done

func _wave_step(b,q,done:bool)->bool:
	var prev=q.r
	if q.inward and q.age>.54:
		if not q.phase:
			q.phase=1
			q.hits.clear()
			prev=q.span
		q.r=q.span*clampf((q.life-q.age)/.37,.0,1.)
	else:q.r=q.span*clampf(q.age/.54,.0,1.)
	var outer=maxf(prev,q.r)
	var inner=minf(prev,q.r)
	for v in b.active:
		if not _live(v) or v.id in q.hits:continue
		var delta=v.pos-q.base
		var d=delta.length()
		if d>outer+.35+v.radius or d<inner-.35-v.radius:continue
		var a=b.radial_angle(q.base,v.pos,q.a)
		var delta_angle=absf(angle_difference(q.a,a))
		if delta_angle>q.width+atan2(v.radius,d):continue
		if not _open(b,q.base,v.pos):continue
		q.hits[v.id]=true
		# A fan has a strong central crest and a softer outer edge. Two
		# crossing edges can still strike twice without doubling full power.
		var edge=smoothstep(.601,1.,delta_angle/q.width)
		var raw=(43.5 if q.big else 34.7)*(1.-.5*edge)
		if q.phase:raw*=.518
		_land(b,q,v,raw,a+PI*q.phase,.691 if q.phase else 1.742)
	return done

func _guide(b,q):
	if not _live(q.target):q.target=_seek(b,q.id,q.source,13.87)
	if q.target:
		q.p=_clip(b,q.source,q.target.pos)
		q.base=q.p
		q.end=q.p
		q.a=b.radial_angle(q.source,q.p,q.a)

func _axe_step(b,q,done:bool)->bool:
	if q.age<.132:_guide(b,q)
	if not done:return false
	var slain=false
	for v in b.active:
		if not _live(v):continue
		var r=q.r+.62*v.radius
		if v.pos.distance_squared_to(q.p)>r*r or not _open(b,q.p,v.pos):continue
		var frac=float(v.hp)/maxi(1,v.max_hp)
		var execute=v.kind<b.ELITE and frac<(.5 if q.tier>=2 else .32)
		var raw=(46. if q.big else 51.2)+18.*(1.-frac)
		# Keep wards, rescues, guard and all credit in Battle.strike.
		# Elite and king damage never scales with their max health.
		if execute:
			var reserve=8. if v.plated or v.brace>b.time or v.armor_until>b.time else 2.39
			raw=maxf(raw,float(v.hp)*reserve/maxf(.1,b.power*q.force*b.kit.force(q.credit)))
		_land(b,q,v,raw,q.a,1.544)
		if v.hp<=0:
			slain=true
			if execute:judgements+=1
	_mark(q,"cleave",q.p,q.r,.251,int(slain))
	if slain and q.repeat and not b.ended:
		var prey=_seek(b,AXE,b.p,13.87)
		if prey:_axe(b,prey,prey.pos,q.force*.734,q.tier,q.big,.0,false,q.credit if q.joint else -1)
	return true

func _scatter_step(b,q,done:bool)->bool:
	if q.fired:return done
	q.fired=true
	var landed={}
	for i in q.points.size():
		# Last volley keeps one straight, piercing shot. No extra pellet
		# or invisible damage channel beyond its shown, clipped endpoint.
		if q.phase==2 and i==(q.points.size()>>1):
			_passed(b,q,q.base,q.points[i],q.r,18.,.677)
			continue
		var first=null
		var nearest=INF
		var impact=q.points[i]
		for v in b.active:
			if not _live(v):continue
			var touch=Geometry2D.get_closest_point_to_segment(v.pos,q.base,q.points[i])
			var r=q.r+v.radius
			if v.pos.distance_squared_to(touch)>r*r:continue
			var d=q.base.distance_squared_to(touch)
			if d<nearest and _open(b,touch,v.pos):
				nearest=d
				first=v
				impact=touch
		if first:
			if q.tier>=3 and first.plated and first.pos.distance_squared_to(q.base)<=23.04:
				first.plated=false
				b.fx("block",first.pos,.263,q.a,1.103,3,true,Vector2.ZERO,first.eye)
			var n=landed.get(first.id,0)
			landed[first.id]=n+1
			var raw=(18. if q.big else 19.5)*maxf(.395,1./(1.+n*.391))
			_land(b,q,first,raw,(q.points[i]-q.base).angle(),.446)
			q.points[i]=impact
	return done

func _advance(b,q)->bool:
	var done=q.age>=q.life-.000001
	var u=clampf(q.age/q.life,.0,1.)
	match q.type:
		"lamp":return _lamp_step(b,q,done,u)
		"dipper":return _dipper_step(b,q,done)
		"needle":return _needle_step(b,q,done)
		"orbit":return _orbit_step(b,q,done,u)
		"starnet":return _net_step(b,q,done,u)
		"eagle":return _eagle_step(b,q,done,u)
		"tiger":return _tiger_step(b,q,done)
		"hive":return _hive_step(b,q,done)
		"bee":return _bee_step(b,q,done,u)
		"tidewall":return _gate_step(b,q,done)
		"spring":
			if done:
				_mark(q,"geyser",q.p,q.r,.331)
				_area(b,q,q.p,q.r,25.7 if q.big else 39.,1.768,.349 if q.tier>=3 else .0)
		"fan":return _wave_step(b,q,done)
		"guillotine":return _axe_step(b,q,done)
		"scatter":return _scatter_step(b,q,done)
		"hammer":
			if q.age<.14:_guide(b,q)
			if done:
				_mark(q,"strike",q.p,q.r,.247)
				_area(b,q,q.p,q.r,42. if q.big else 37.8,1.389)
				_grant(q)
		"tempered":
			q.p=q.base.lerp(q.end,u)
			_passed(b,q,q.prev,q.p,q.r,25.7,.762)
			if done:_mark(q,"temper",q.base,q.r,.172,0,q.end)
	return done

func tick(b,dt:float):
	if b.ended or b.kit.gate>=0:return
	if b.kit.level[LAMP]:_star_path(b,dt)
	for i in range(traces.size()-1,-1,-1):
		var x=traces[i]
		x.age+=dt
		if x.age>=x.life:traces.remove_at(i)
	if not casts and not returns:return
	var saved=b.ink_source
	b.ink_source=-1
	for item in returns:
		_area(b,item[0],item[1],1.674*b.kit.stat.area,16.,.832)
	returns.clear()
	# New children join at the tail. They cannot resolve recursively on
	# their parent's frame, including executions that drop another axe.
	for i in range(casts.size()-1,-1,-1):
		if b.ended or b.kit.gate>=0:break
		var q=casts[i]
		q.age+=dt
		if q.age<.0:continue
		q.prev=q.p
		if _advance(b,q):
			if q.id==GATE:gates-=1
			casts.remove_at(i)
	b.ink_source=saved
