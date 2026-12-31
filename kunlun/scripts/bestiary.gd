extends "res://scripts/encounter.gd"
## Creature movement and attacks share the 60 Hz simulation; telegraphs and ripostes
## query the very same immutable ground shapes that resolve incoming damage.
const Incursion=preload("res://scripts/incursion.gd")
const Patrol=preload("res://scripts/patrol.gd")
const Pacts=preload("res://scripts/yao_pacts.gd")
const BEAST_NAMES=["","月刃兔","岩甲龟","双刀螳","鬼灯","竹叶青","结网蛛","夔鼓蟾","雪粉蛾",
	"破阵兕","引魂弓","老树精","白面狐","铁钳河伯","九尾明妃","衔烛苍龙",
	"负碑獬","枯井蛭","霜原貂","牵丝鹭","蜡傀","逐火蝠","鼓风狸","引蛾灯笼",
	"伏虎僧","昆吾剑匣","蜃楼蚌","丧门驭兽将"]
const BEAST_TIPS=["",
	"先从侧面绕近，再向前扑。看准箭头横向闪开。",
	"正面甲壳挡伤。绕后出手，或趁它俯身震地时破甲。",
	"两刀交叉落下。避开第一刀后，别回到交点。",
	"近身便蓄火。趁灯心烧满前将它斩灭或走出火圈。",
	"退到远处吐毒。离开毒圈，别沿原路折回。",
	"会在前路牵丝。沿线绕到尽头，或瞬步越过。",
	"鼓声加快附近同伴的脚步。蓄势时打晕它。",
	"振翅三道飞羽。向侧面走，或借门柱挡住。",
	"带甲冲阵。引它撞向门柱，趁它停步还击。",
	"远处张弓蓄箭。等红线锁定再变向。",
	"沿着你的行进方向接连穿出木刺。横切出阵。",
	"分出狐影从两侧扑来。让开交叉的狐火。",
	"双钳先后落下。环浪逼近时，贴身或退到圈外。",
	"狐影先动，真身再落火。第二轮留意脚下的花印。",
	"先吐扇形龙息，再沿直线俯冲。火环之间有空隙。",
	"背碑替身旁的小妖挡伤。沿金线找到它，近身斩开护阵。",
	"红线一亮便要吸血。退到圈外，或绕过石柱断开红线。",
	"先刨雪，再从脚下钻出。雪面一拱起，就往旁边让一步。",
	"先收两边的线，再绷紧中间一根。第一道线断后横穿。",
	"脚边积着滚蜡。裂开的小傀只追几步，别在蜡里久留。",
	"先掠过你，再沿原路折返。等它飞回去再过线。",
	"鼓起风囊向前扑风。迎风会被推开，从它身侧绕过。",
	"灯下聚起飞蛾，片刻就散。先打灭灯火，别让它们围拢。",
	"合掌时挡招，挨打越多，反震越远。用重击打断，或先退开。",
	"张匣收下飞剑和弩箭，再一并掷回。看准红线的空隙。",
	"借珠光换位，旧壳随后震开。避开两处，趁开壳时出手。",
	"一声哨响，两犬从左右扑来。避开夹击，再看正面的长枪。"]
const HARE=1
const TURTLE=2
const MANTIS=3
const LANTERN=4
const VIPER=5
const SPIDER=6
const TOAD=7
const MOTH=8
const RHINO=9
const ARCHER=10
const TREANT=11
const FOX=12
const CRAB_LORD=3
const FOX_LORD=4
const WYRM_LORD=5
const SPECIES_KINDS=[FANG,FANG,FANG,FANG,CROW,FANG,FANG,FANG,CROW,ELITE,ELITE,ELITE,ELITE,KING,KING,KING,
	FANG,FANG,FANG,FANG,FANG,CROW,FANG,CROW,ELITE,ELITE,ELITE,ELITE]
const LIFE_FACTOR=[1.,.82,1.82,1.29,1.36,1.1,1.251,1.56,.927,1.147,.762,1.086,.788,1.,1.,1.,
	1.671,1.136,.917,1.041,1.219,.853,1.289,1.276,1.148,.734,.756,.994]
const MOVEMENT=[.0,3.33,1.532,2.631,2.794,2.711,2.017,2.101,2.927,2.464,1.893,1.872,2.718,1.536,2.126,1.694,
	1.928,2.412,3.438,2.017,2.812,3.877,2.321,1.831,2.403,2.112,1.912,2.174]
const CONTACT=[.0,.279,.521,.404,.321,.368,.413,.469,.297,.837,.522,.794,.666,1.305,1.074,1.267,
	.502,.374,.287,.358,.388,.32,.431,.36,.649,.562,.817,.743]
const ELEVATION=[.0,.547,.585,.848,1.47,.467,.518,.726,1.55,1.312,1.578,1.631,1.14,1.694,2.082,2.485,
	.823,.421,.498,1.12,.788,1.428,.727,1.511,1.468,1.287,.814,1.638]
const CAST_DELAY=[.0,2.482,3.412,2.951,2.046,3.638,4.67,4.026,3.68,3.41,3.167,3.81,3.369,.0,.0,.0,
	4.174,3.16,2.936,4.291,3.267,3.644,3.782,5.653,3.148,3.923,3.987,5.293]
const CAST_RANGE=[.0,7.93,3.48,5.281,3.58,11.93,11.4,13.18,12.94,11.15,15.134,13.46,12.18,.0,.0,.0,
	11.679,5.446,9.87,10.892,2.173,8.316,7.656,12.02,3.556,14.412,10.964,12.84]
const SHELL=2
const SCYTHE=3
const PYRE=4
const VENOM=5
const SILK=6
const DRUM=7
const BRANCH=8
const MIRAGE=9
const TALON=10
const TIDE=11
const BREATH=12
const BLAZE=13
const VOLCANO=15

class GroundAttack:
	var owner:Creature
	var shape:int
	var start:Vector2
	var end:Vector2
	var radius:float
	var gap:float
	var half_arc:float
	var damage:int
	var source:int
	var delay:float
	var linger:float
	var age=.0
	var heading:float
	var next_tick=.0
	var resolved=false
	var committed=false
	var angry=false

	func cancelled()->bool:
		return not resolved and not committed and (not owner.alive or owner.stun>0.)

	func touches(pt:Vector2)->bool:
		if start!=end and half_arc==.0:
			var spot=Geometry2D.get_closest_point_to_segment(pt,start,end)
			return spot.distance_squared_to(pt)<=radius*radius
		var from=pt-start
		var d2=from.length_squared()
		if d2>radius*radius or d2<gap*gap:return false
		return half_arc<=.0 or absf(angle_difference(heading,from.angle()))<=half_arc

	func live()->bool:
		return not resolved or age<=delay+linger
	func fade()->float:
		return 1.-clampf((age-delay-linger)*4.96,.0,1.)

var wild_casts:Array[GroundAttack]=[]
var clan_timer=PackedFloat32Array(CAST_DELAY)
var pacts=Pacts.new()
var wild_pressure=.0

func _init(land:Land,run_seed:int):
	super(land,run_seed)
	clan_timer.resize(Incursion.ROYAL)
	clan_timer.fill(.0)

func create_species(id:int,at:Vector2)->Creature:
	if id>=Incursion.FIRST:return Incursion.creature(self,id,at)
	assert(id>=1 and id<BEAST_NAMES.size() and id not in [13,14,15],"Invalid creature id")
	var v=create(SPECIES_KINDS[id],at)
	v.species=id
	v.size=.942+v.phase*.12
	v.speed=MOVEMENT[id]*(.916+.17*v.phase)
	v.radius=CONTACT[id]*v.size
	v.eye_level=ELEVATION[id]*v.size
	v.pos=Pacts.shore(self,at,v.radius,1.31+world.terrain(at) if v.kind==CROW else .0)
	v.hp=maxi(1,roundi(v.max_hp*LIFE_FACTOR[id]))
	v.max_hp=v.hp
	v.plated=id in [TURTLE,RHINO]
	v.cooldown=.206+v.phase*.838
	return v

func custom_lord(v:Creature,aspect:int):
	assert(aspect>=3 and aspect<=5 and v.kind==KING)
	v.aspect=aspect
	v.size=1.
	v.speed=MOVEMENT[10+aspect]
	v.radius=CONTACT[10+aspect]
	v.eye_level=ELEVATION[10+aspect]
	v.pos=world.free_point(v.pos,v.radius)

func clear_wild():
	pacts.clear()
	wild_casts.clear()
	clan_timer.fill(.0)
	wild_pressure=.0

func strike(v:Creature,base:float,angle:float,id:int=BARE,strong:bool=false,kick:float=1.):
	if not v or not v.alive or ended or v.ward>.0:return
	if (v.species>=Pacts.STELE and v.species<=Pacts.HUNTSMAN) or pacts.offspring.has(v.id) or pacts.saved.has(v.id):
		base=pacts.hit(self,v,base,id,strong)
		if base<=.0:return
	if v.vigor_until>time:base*=.849
	if v.plated and v.species==TURTLE:
		# A flanking hit or a strike during the exposed head-butt breaks the shell.
		if v.winding>.0 or cos(angle-v.yaw)>-.324 or strong or v.stun>.0:
			v.plated=false
			fx("block",v.pos,.267,angle,1.288,3,true,Vector2.ZERO,v.eye)
		else:
			v.plated=false
			super.strike(v,base*.33,angle,id,strong,kick*.392)
			v.plated=v.alive
			return
	super.strike(v,base,angle,id,strong,kick)
	if v.species==Pacts.WAX and not v.alive:pacts.split(v)

func can_regroup(v:Creature)->bool:
	if not super.can_regroup(v):return false
	for a in wild_casts:
		if not a.resolved and not a.committed and a.owner==v:return false
	return true

func move_one(v:Creature,dt:float):
	if v.gone:return
	if v.species==Pacts.MARTEN and pacts.move_digger(v,dt):return
	super.move_one(v,dt)

func species_steering(v:Creature,distance:float)->float:
	var flank=1. if v.id%2 else -1.
	if pacts.offspring.has(v.id):return 1.
	if v.species>=Incursion.FIRST:return Incursion.steering(v,distance,flank)
	if v.kind==KING and v.aspect>=Patrol.ASPECT:return Patrol.drift(v,distance,flank)
	if v.species>=Pacts.STELE:return pacts.steering(v,distance,flank)
	if v.kind==KING:
		if v.aspect==CRAB_LORD and distance<7.4:
			v.yaw+=1.27*flank
			return .879
		if v.aspect==FOX_LORD and distance<6.13:
			v.yaw+=1.812*flank
			return 1.111
		return 1.
	match v.species:
		HARE:
			if distance>3.36:v.yaw+=flank*(.641+.212*cos(time*3.947+v.id))
		VIPER:
			v.yaw+=.344*sin(v.phase*TAU)
			if distance<6.42:v.yaw+=flank*1.922
		SPIDER,MOTH:
			if distance<7.62:
				v.yaw+=flank*1.71
				return .761
		TOAD:
			if distance<7.041:
				v.yaw+=flank*1.74
				return .488
		ARCHER:
			if distance<9.513:
				v.yaw+=flank*(1.882 if distance>5.6 else 2.482)
				return .936
		TREANT:
			if distance<6.185:return .38
		FOX:
			if distance<7.245:
				v.yaw+=flank*1.653
				return .968
	return 1.

func _fix_cast(v:Creature,delay:float):
	v.cast_life=delay
	v.winding=delay
	v.lock=delay+.082
	v.yaw=(p-v.pos).angle()
	v.action_time=time+delay
	if v.armor_until>time:v.armor_until=minf(v.armor_until,time+delay)

func _place(v:Creature,shape:int,at:Vector2,r:float,delay:float,damage:int,linger:float=.0)->GroundAttack:
	var a=GroundAttack.new()
	a.owner=v
	a.shape=shape
	a.start=at
	a.end=at
	a.radius=r
	a.delay=delay
	a.damage=damage
	a.source=SLAM
	a.linger=linger
	a.heading=(at-v.pos).angle()
	a.angry=boss_enraged
	wild_casts.append(a)
	return a

func _line(v:Creature,shape:int,start:Vector2,end:Vector2,width:float,delay:float,damage:int,linger:float=.0)->GroundAttack:
	var a=_place(v,shape,start,width,delay,damage,linger)
	a.end=start.lerp(end,world.cast(start,end,.079,.921+world.terrain(start)))
	a.heading=(end-start).angle()
	a.source=RUSH if shape==MIRAGE else CLAW
	return a

func _ring(v:Creature,shape:int,at:Vector2,gap:float,r:float,delay:float,damage:int):
	var a=_place(v,shape,at,r,delay,damage)
	a.gap=gap

func _firebreath(v:Creature,aim:Vector2,delay:float,angle:float):
	var a=_place(v,BREATH,v.pos,12.67,delay,13,.287)
	a.half_arc=.42 if boss_enraged else .345
	a.heading=(aim-v.pos).angle()+angle

func _cross(v:Creature,shape:int,center:Vector2,direction:Vector2,length:float,width:float,delay:float,damage:int,linger:float=.0):
	# Start at the middle and stop both ends at scenery. A pillar splits the cut.
	if world.block(center,.085,.91):return
	var half=direction.normalized()*length
	var pt=center-half*world.cast(center,center-half,.079,.921+world.terrain(center))
	_line(v,shape,pt,center+half,width,delay,damage,linger)

func _volley(v:Creature,aim:Vector2,n:int,damage:int,delay:float):
	telegraph(v,aim,.25,delay,damage,FEATHER)
	warnings.back().number=n

func _direct(v:Creature,dest:Vector2,z:float=.934)->bool:
	return world.cast(v.pos,dest,.095,z+world.terrain(v.pos))>.999

func warn_attacks(v:Creature,d:float):
	if not v.species:
		super.warn_attacks(v,d)
		return
	var id=v.species
	if v.cooldown>0. or time<clan_timer[id]:return
	var invading=id>=Incursion.FIRST
	if d>(Incursion.BODY[id-Incursion.FIRST][5] if invading else CAST_RANGE[id]):return
	if v.kind<ELITE and time<wild_pressure:return
	if v.kind<ELITE and warnings.size()+wild_casts.size()>=(6 if boss else 8):
		v.cooldown=.219
		return
	var dir=v.pos.direction_to(p)
	var side=dir.orthogonal()
	var s=1. if v.id%2 else -1.
	var lead=momentum.limit_length(6.1)
	if kit.gate>=0:return
	match id:
		HARE,RHINO:
			if d<2.09 or world.cast(v.pos,p,v.radius)<.999:
				v.cooldown=.29
				return
			var target=p+lead*(.217 if id==HARE else .387)+dir*(1.263 if id==HARE else 2.04)
			telegraph(v,target,1.064 if id==HARE else 1.16,.437 if id==HARE else .653,9 if id==HARE else 14,BITE if id==HARE else RUSH)
			_fix_cast(v,warnings.back().life)
		TURTLE:
			_fix_cast(v,.628)
			_place(v,SHELL,v.pos,3.571,.628,9)
		MANTIS:
			var spot=p+lead*.106
			_fix_cast(v,.469)
			_cross(v,SCYTHE,spot,dir+side*s,3.56,.747,.469,8)
			_cross(v,SCYTHE,spot,dir-side*s,3.56,.747,.836,8)
			v.lock=.926
		LANTERN:
			_fix_cast(v,.781)
			_place(v,PYRE,v.pos,3.918,.781,10)
		VIPER:
			var aim=world.free_point(p+lead*.293,.247)
			if not _direct(v,aim):
				v.cooldown=.297
				return
			_fix_cast(v,.637)
			_place(v,VENOM,aim,1.98,.637,6,1.283)
		SPIDER:
			var target=world.free_point(p+lead*.541,.232)
			_fix_cast(v,.722)
			var crossing=lead.normalized().orthogonal() if lead.length()>.5 else side
			_cross(v,SILK,target,crossing,3.695,.573,.722,6,1.427)
		TOAD:
			_fix_cast(v,.724)
			_place(v,DRUM,v.pos,6.768,.724,0)
		MOTH:
			if not _direct(v,p,1.21):
				v.cooldown=.313
				return
			_volley(v,p+lead*.257,3,6,.558)
			_fix_cast(v,.558)
		ARCHER:
			if not _direct(v,p,1.231):
				v.cooldown=.35
				return
			var aim=p+lead*.443
			_volley(v,v.pos+v.pos.direction_to(aim)*18.8,1,13,.684)
			_fix_cast(v,.684)
		TREANT:
			_fix_cast(v,.591)
			var heading=lead.normalized() if lead.length()>.5 else dir
			for j in 4:
				var at=p+heading*(j*2.397-.435)
				if not world.block(at,.313):_place(v,BRANCH,at,1.662,.591+.212*j,10)
			v.lock=1.196
		FOX:
			_fix_cast(v,.64)
			var spot=p+lead*.316
			for j in [-1.,1.]:
				_cross(v,MIRAGE,spot,dir+side*j,6.282,.978,.794+.154*j,10)
			v.lock=1.015
		_:
			var planned=Incursion.plan(self,v,d,dir,side,lead) if invading else pacts.plan(self,v,d,dir,side,lead)
			if not planned:
				v.cooldown=.278
				return
	v.attack_count+=1
	v.cooldown=(Incursion.BODY[id-Incursion.FIRST][4] if invading else CAST_DELAY[id])/(1.+.078*minf(5.421,ferocity))
	if v.kind<ELITE:wild_pressure=time+(.324 if boss else .147)
	if invading:
		clan_timer[id]=time+Incursion.BODY[id-Incursion.FIRST][6]
		if v.brace>time:v.brace=minf(v.brace,time+v.winding)
	elif id>=Pacts.STELE:clan_timer[id]=time+Pacts.GAP[id-Pacts.STELE]
	else:clan_timer[id]=time+([.0,.563,1.081,.857,.84,1.458,2.366,3.032,1.241][id] if v.kind<ELITE else .456)

func custom_lord_attack(v:Creature,distance:float):
	if distance>15.7:return
	var beat=v.attack_count
	v.attack_count+=1
	var rage=boss_enraged
	var dir=v.pos.direction_to(p)
	var side=dir.orthogonal()
	var lead=momentum.limit_length(5.851)
	var target=p+lead*.231
	var sign_side=1. if beat%2 else -1.
	v.action_time=time
	match v.aspect:
		CRAB_LORD:
			v.cooldown=1.491 if rage else 2.071
			match beat%3:
				0:
					_fix_cast(v,.632)
					var center=p+lead*.194
					for j in [-1.,1.]:
						var start=v.pos+side*(j*1.472)
						var end=center+dir*3.922-side*j*1.649
						_line(v,TALON,start,end,1.099,j*.114+.746,12)
					if rage:_place(v,SHELL,center,2.453,1.182,13)
					v.lock=1.246
				1:
					_fix_cast(v,.912)
					_ring(v,TIDE,v.pos,2.426,7.921,.912,13)
					if rage:_ring(v,TIDE,v.pos,7.921,13.262,1.322,11)
					v.lock=1.401
				2:
					_fix_cast(v,.671)
					_cross(v,TALON,target,side,7.28,1.272,.671,12)
					_cross(v,TALON,target,dir,7.28,1.272,1.139,12)
					if rage:_cross(v,TALON,target,dir.rotated(.8),7.28,.849,1.391,11)
					v.lock=1.418
		FOX_LORD:
			v.cooldown=1.616 if rage else 2.192
			if beat%3==1:
				_fix_cast(v,.872)
				var n=6 if rage else 4
				for j in n:
					var at=target+dir.rotated(TAU*j/n)*4.084
					if not world.block(at,.22):_place(v,PYRE,at,1.821,.872,11)
				_place(v,PYRE,target,2.564,1.258,14)
				v.lock=1.273
			elif beat%3==2:
				_fix_cast(v,.566)
				_volley(v,target,5 if rage else 3,10,.566)
				_cross(v,MIRAGE,target,side,9.154,1.033,.891,11)
				if rage:_cross(v,MIRAGE,target,dir,8.938,1.034,1.159,11)
				v.lock=1.212
			else:
				_fix_cast(v,.676)
				var n=4 if rage else 3
				for j in n:
					var heading=dir.rotated(PI*j/n+time*.413)
					_cross(v,MIRAGE,target,heading,8.181,1.037,.676+.172*j,12)
				v.lock=1.214
		WYRM_LORD:
			v.cooldown=1.677 if rage else 2.176
			if beat%3==0:
				_fix_cast(v,.746)
				_firebreath(v,target,.746,.0)
				if rage:_firebreath(v,target,1.223,sign_side*.846)
				v.lock=1.392
			elif beat%3==1 and distance>3.1 and world.cast(v.pos,p,v.radius)>.999:
				telegraph(v,p+dir*2.21,1.88,.707,18,RUSH)
				_fix_cast(v,.707)
				for i in (5 if rage else 3):
					var drop=v.pos.lerp(warnings.back().p,(i+.61)/(5. if rage else 3.))
					_place(v,BLAZE,drop,1.612,.882+i*.132,10,.714)
			else:
				_fix_cast(v,.722)
				_place(v,VOLCANO,target,2.764,.722,13)
				_ring(v,TIDE,target,4.11,7.48,1.084,14)
				if rage:_ring(v,TIDE,target,8.921,12.326,1.426,12)
				v.lock=1.414
	sounds.append("alarm")

func _can_land(a:GroundAttack)->bool:
	if not a.touches(p):return false
	if a.shape>=Incursion.FIRST and a.start==a.end:
		var offset=p-a.start
		var reach=Incursion.radial_reach(world,a.start,offset.normalized(),a.radius)
		return reach>a.gap+.011 and offset.length()<=reach+.00001
	if a.shape in [BREATH,PYRE,SHELL,VENOM,VOLCANO,BLAZE,Pacts.LEECH,Pacts.MARTEN,Pacts.WAX,Pacts.CIVET,Pacts.MONK,Pacts.CLAM,Pacts.HUSK]:
		return world.cast(a.start,p,.049,world.terrain(a.start)+.887)>.999
	return true

func wild_imminent()->bool:
	if ridge.imminent(self):return true
	for a:GroundAttack in wild_casts:
		if not a.live() or a.damage<=0:continue
		if a.cancelled():continue
		var next=a.next_tick if a.resolved else a.delay
		if next-a.age<=.21 and next<=a.delay+a.linger and _can_land(a):return true
	return false

func _land(a:GroundAttack):
	var v=a.owner
	if not a.resolved:
		a.resolved=true
		if a.shape>=Incursion.FIRST:Incursion.sounded(self,a)
		elif a.shape>=Pacts.STELE:pacts.awake(self,a)
		elif a.shape==DRUM:
			for other:Creature in active:
				if not other.alive or other.kind>=ELITE or other==v:continue
				if a.touches(other.pos):
					other.vigor_until=time+2.397
					if other.cooldown>.38:other.cooldown*=.558
			sounds.append("gong")
		elif a.shape==PYRE and v.species==LANTERN:
			v.velocity=(v.pos-p).normalized()*19.
			sounds.append("fire")
		elif a.shape in [TALON,SCYTHE,MIRAGE]:
			sounds.append("draw" if a.shape==SCYTHE else "dash")
		elif a.shape in [BLAZE,BREATH,VOLCANO]:sounds.append("fire")
		elif a.shape==TIDE:sounds.append("gong")
		elif a.shape in [VENOM,SILK]:sounds.append("crystal")
		else:sounds.append("impact")
		if v.kind==KING:pause_hit(.133)
	if a.damage>0 and _can_land(a):
		var angle=a.heading if a.start!=a.end else (p-a.start).angle()
		var health=hp
		hit_player(a.damage,angle,a.source)
		if hp<health:
			if a.shape>=Incursion.FIRST:Incursion.landed(self,a)
			elif a.shape>=Pacts.STELE:pacts.landed(self,a)
	a.next_tick=a.age+.167

func advance_hostiles(dt:float):
	pacts.prune(self)
	super.advance_hostiles(dt)
	if maxf(absf(p.x),absf(p.y))>world.LIMIT-25.:
		for v:Creature in active:
			if v.kind<ELITE and v.species<Pacts.STELE and not pacts.offspring.has(v.id):continue
			if maxf(absf(v.pos.x),absf(v.pos.y))+v.radius>world.LIMIT:
				v.pos=Pacts.shore(self,v.pos,v.radius,1.31+world.terrain(v.pos) if v.kind==CROW else .0)
	for i in range(wild_casts.size()-1,-1,-1):
		var a:GroundAttack=wild_casts[i]
		a.age+=dt
		var v=a.owner
		if a.shape==Pacts.LEECH and not a.resolved:
			a.start=v.pos
			a.end=v.pos
		if a.cancelled() or (not a.resolved and v.kind==KING and a.angry!=boss_enraged):
			v.winding=.0
			v.action_time=-10.
			if a.shape==Pacts.MARTEN:pacts.finish_dig(v)
			wild_casts.remove_at(i)
			continue
		if a.age>a.delay+a.linger+.213:
			wild_casts.remove_at(i)
			continue
		if a.age>=a.delay and (not a.resolved or (a.live() and a.age>=a.next_tick)):
			_land(a)
