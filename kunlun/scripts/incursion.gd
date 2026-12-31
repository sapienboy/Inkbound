extends RefCounted
## The new pages start after the three outer shrines. Species IDs, portrait
## indices, cast symbols and kill records all use these same permanent numbers.
const HEDGEHOG=37
const RAM=38
const GLIDER=39
const SHOOT=40
const KILN=41
const DRAGONFLY=42
const LOTUS=43
const CARP=44
const SCORPION=45
const OWL=46
const PUPPET=47
const TAPIR=48
const SABER=49
const APE=50
const BOAR=51
const JELLY=52
const YAKSHA=53
const MIRROR=54
const STAG=55
const PEACOCK=56
const TAOTIE=57
const TURTLE=58
const BULL=59
const SUN=60
const FIRST=HEDGEHOG
const CAPTAIN=SABER
const ROYAL=STAG
const LAST=SUN
const NAMES=[
	"冰棘猬","踏霜羊","穿林鼯","青笋魈","爆竹瓮","烬尾蜓",
	"荷叶童","回波鲤","引雷蝎","铜铃枭","纸舞伶","食梦貘",
	"折梅刀客","擒风猿","烧山彘","垂帘海月","背雷夜叉","执镜傀",
	"霜角白泽","翠羽明妃","吞炉饕餮","沉舟玄鼍","雷鼓夔牛","逆轮明王"]
const ANSWER=[
	"错开冰刺","让过羊角","绕树","横切竹节","灭引线","穿过飞火",
	"留在莲心","越浪","变向","避开钟口","换边","走出梦圈",
	"踏回刀痕","走到身后","绕开炭火","从缝里穿过","避开落雷","避开镜像",
	"从双角间穿过","穿羽屏","绕炉口","踏过旧浪","抢入鼓心","借旧痕"]
const NOTES=[
	"冰刺会射向正面和两侧。拉开距离，从两根冰刺之间穿过。",
	"它低头就要冲锋。横移躲开，也能让它撞上石柱。",
	"它会斜着滑过来。红线停住后转向，或躲到树后。",
	"脚下会冒出 3 节竹笋，最后一节挡住去路。往侧面躲。",
	"点火后会炸出碎炭。趁引线没烧完，先打碎火瓮。",
	"两翼会撒出火星。从中间的空隙穿过，别迎着火追。",
	"只有莲叶边缘会伤人。站在中间，别急着往外跑。",
	"先横扫，再向前推一道浪。等第二道浪过去再折返。",
	"尾针会瞄准前路。雷线停住后转向，或躲到石柱后。",
	"钟声让小妖加速，钟口会放出音波。绕到背后打。",
	"两条纸袖轮流斜扫。第一刀过去后，沿刀痕退开。",
	"被梦圈打中会给附近的小妖回血。趁圈子合拢前走出去。",
	"两刀先封两侧，再扫脚下。从中间穿过，第二刀前转向。",
	"它会把你拉近，再用双拳砸地。绕到它身后。",
	"冲锋时沿路留下火坑。横移躲开，别原路折返。",
	"先躲开 3 根长须。水珠落进空隙时，走回长须扫过的位置。",
	"雷叉落地后，前方还会再炸一次。听到第一声就折返。",
	"两面镜子分别瞄准脚下和前方。重影消失前往侧面躲。",
	"双角冲过后会横扫。雪花合拢时走回空隙，暴怒后再躲一圈冰。",
	"开屏时从羽根绕后，或借石柱挡飞羽。暴怒后正面会多扫一次。",
	"炉口先吸后喷。绕到背后，避开炭坑。火圈落下时看清内圈。",
	"船桨依次拍下。走回上一道浪痕，避开从外向内收紧的水环。",
	"鼓声从里向外扩散。第一声响过就回到中心，角尖朝你时横移。",
	"法轮连斩时，越靠外空隙越大。先走进旧刀痕，留一次瞬步躲日轮。"]
const TELLS=["走过双角之间","从羽根绕后","绕开炉口","踩回浪痕","抢进鼓心","踏入旧刀痕"]
const SOUNDS=["crystal","wing","fire","impact","gong","draw"]
const TITLES=["霜棘列阵","竹影截路","炉火围猎","潮生两岸","雷鼓催军","纸傀照影"]
# Life, speed, footprint, eye height, recast, trigger distance, family gap.
# Common enemies have a small number of concurrent casters per species.
const BODY=[
	[1.38,2.58,.396,.66,3.35,10.86,1.84],[1.49,3.24,.445,.816,2.97,10.43,1.36],
	[1.16,3.54,.314,1.31,3.42,11.63,1.58],[1.26,2.13,.384,.977,3.96,12.72,2.11],
	[1.34,3.67,.428,.794,3.57,3.34,1.62],[1.13,3.51,.342,1.57,3.28,13.39,1.83],
	[1.24,2.28,.411,.927,4.18,12.26,1.96],[1.32,3.21,.394,1.23,3.84,12.43,2.18],
	[1.43,2.71,.495,.562,3.22,13.41,1.52],[1.16,2.61,.423,1.48,4.39,10.63,2.72],
	[1.17,2.97,.384,1.19,3.36,10.18,1.91],[1.26,2.48,.443,.781,3.88,11.63,1.97],
	[1.32,2.67,.679,1.65,3.11,13.7,1.16],[1.38,2.95,.792,1.48,3.32,10.6,1.42],
	[1.51,2.57,.871,1.084,3.48,12.8,1.38],[1.19,1.91,.792,1.472,3.89,14.4,1.53],
	[1.41,2.59,.761,1.81,3.22,14.6,1.38],[1.26,2.52,.682,1.664,3.28,14.3,1.19]]
const ROYAL_BODY=[[2.31,1.181,2.217],[1.94,1.046,2.54],[1.93,1.342,1.88],[1.613,1.38,1.61],[2.13,1.236,1.95],[1.814,1.141,2.41]]
const SKY=[GLIDER,DRAGONFLY,CARP,OWL]
const GROUPS=[[HEDGEHOG,RAM],[GLIDER,SHOOT],[KILN,DRAGONFLY],[LOTUS,CARP],[SCORPION,OWL],[PUPPET,TAPIR]]

static func creature(b,id:int,at:Vector2):
	assert(id>=FIRST and id<ROYAL)
	var body=BODY[id-FIRST]
	var v=b.create(b.ELITE if id>=CAPTAIN else b.CROW if id in SKY else b.FANG,at)
	v.species=id
	v.size=.961+v.phase*.106
	v.max_hp=maxi(1,roundi(v.max_hp*body[0]))
	v.hp=v.max_hp
	v.speed=body[1]*(.929+.147*v.phase)
	v.radius=body[2]*v.size
	v.eye_level=body[3]*v.size
	v.pos=b.Pacts.shore(b,at,v.radius,1.31+b.world.terrain(at) if v.kind==b.CROW else .0)
	v.cooldown=.147+.621*v.phase
	return v

static func steering(v,distance:float,side:float)->float:
	match v.species:
		HEDGEHOG,SHOOT,LOTUS,TAPIR:
			if distance<6.48:
				v.yaw+=side*1.529
				return .49
		GLIDER,DRAGONFLY,CARP,OWL:
			v.yaw+=side*(1.924 if distance<5.162 else .602)*(.82+.18*sin(v.phase*TAU))
		SCORPION,YAKSHA,MIRROR,JELLY:
			if distance<7.23:
				v.yaw+=side*(2.22 if distance<4.84 else 1.48)
				return .82
		SABER,PUPPET:
			v.yaw+=side*(1.387 if distance<4.68 else .446)
		RAM,BOAR:
			if distance<2.02:v.yaw+=side*1.972
		APE:
			if distance<4.88:return .631
	return 1.

# Probe to the outer rim even when testing a point halfway along the
# ray. Otherwise Valley.cast can divide the same line into two different
# sets of sample points and disagree with its own telegraph near a post.
const RADIAL_WIDTH=.049
const RADIAL_HEIGHT=.887
static func radial_reach(world,origin:Vector2,axis:Vector2,radius:float)->float:
	return radius*world.cast(origin,origin+axis*radius,RADIAL_WIDTH,world.terrain(origin)+RADIAL_HEIGHT)

static func fan(b,v,shape:int,aim:Vector2,spread:float,length:float,delay:float,harm:int,hold:float=.0):
	var a=b._place(v,shape,v.pos,length,delay,harm,hold)
	a.half_arc=spread
	a.heading=v.pos.direction_to(aim).angle()

static func aim_point(b,lead:Vector2,delay:float)->Vector2:
	var raw=b.p+lead*delay
	if b.world.block(raw,.191):return b.p
	return b.Pacts.shore(b,raw,.191)

static func lane(b,v,id:int,start:Vector2,direction:Vector2,width:float,when:float,harm:int,trail:float=.0):
	b._line(v,id,start,start+direction.normalized()*15.3,width,when,harm,trail)

# Fast passes can carry the player clean through an enemy before a
# feather or a sting launches. Face the endpoint that the tell actually
# chose, after its lead time and terrain clip, not a second prediction.
static func cast_angle(b,v,default_dir:Vector2)->float:
	if b.warnings:
		var w=b.warnings.back()
		if w.owner==v and w.kind in [b.BITE,b.RUSH,b.FEATHER]:
			return (w.p-v.pos).angle()
	if v.species in [GLIDER,SCORPION] and b.wild_casts:
		var a=b.wild_casts.back()
		if a.owner==v:return a.heading
	return default_dir.angle()

static func plan(b,v,distance:float,dir:Vector2,side:Vector2,lead:Vector2)->bool:
	var id=v.species
	var sign_side=1. if v.id%2 else -1.
	if dir.length_squared()<.01:
		dir=Vector2.from_angle(v.yaw)
		side=dir.orthogonal()
	if id!=KILN and not b._direct(v,b.p,1.31 if id in SKY else .91):return false
	var toward=lead.normalized() if lead.length_squared()>.64 else dir
	var hunt=smoothstep(78.,1160.,b.time) if v.champion or id>=CAPTAIN else .0
	var aim=aim_point(b,lead,.396+.252*hunt)
	var line=v.pos.direction_to(aim)
	var hand=1. if v.attack_count%2==0 else -1.
	match id:
		HEDGEHOG:
			b._fix_cast(v,.663)
			for j in [-1,0,1]:lane(b,v,id,v.pos,line.rotated(j*.457),.571,.663,7)
		RAM:
			if distance<2.16 or b.world.cast(v.pos,b.p,v.radius)<.999:return false
			b.telegraph(v,aim+dir*1.86,.621,.572,10,b.BITE)
			b._fix_cast(v,.572)
		GLIDER:
			var target=aim_point(b,lead,.648)
			var dst=b.Pacts.shore(b,target+v.pos.direction_to(target)*2.24,v.radius,1.31+b.world.terrain(target))
			if distance<2.14 or b.world.cast(v.pos,dst,v.radius,1.31+b.world.terrain(v.pos))<.999:return false
			b._fix_cast(v,.719)
			b._line(v,id,v.pos,dst,.858,.719,9)
		SHOOT:
			b._fix_cast(v,.634)
			for j in 3:
				var tip=aim_point(b,toward,.93+2.83*j)
				b._place(v,id,tip,1.612,.634+.209*j,8)
			v.lock=1.123
		KILN:
			b._fix_cast(v,.592)
			b._place(v,id,v.pos,4.186,.592,10,1.291)
			v.lock=1.19
		DRAGONFLY:
			b._volley(v,aim_point(b,lead,.876),4,7,.596)
			b._fix_cast(v,.596)
		LOTUS:
			b._fix_cast(v,.817)
			b._ring(v,id,b.p,2.13,6.831,.817,9)
		CARP:
			b._fix_cast(v,.653)
			var across=toward.orthogonal()
			b._cross(v,id,aim,across,5.217,.904,.653,8)
			b._cross(v,id,aim_point(b,lead,1.078),across,4.717,1.025,1.109,9)
			v.lock=1.187
		SCORPION:
			b._fix_cast(v,.707)
			lane(b,v,id,v.pos,aim_point(b,lead,.718)-v.pos,.861,.707,10,.243)
		OWL:
			b._fix_cast(v,.715)
			b._place(v,id,v.pos,6.37,.715,0)
			fan(b,v,id,aim,.399,11.28,.715,8)
		PUPPET:
			b._fix_cast(v,.593)
			b._cross(v,id,aim,toward.rotated(.618*sign_side),5.17,.736,.593,9)
			b._cross(v,id,aim_point(b,lead,.913),toward.rotated(-.964*sign_side),5.17,.898,1.012,9)
			v.lock=1.118
		TAPIR:
			b._fix_cast(v,.81)
			b._place(v,id,aim,2.891,.81,9)
		SABER:
			b._fix_cast(v,.672)
			for j in [-1.,1.]:
				b._cross(v,id,aim+toward.orthogonal()*j*2.52,toward,6.432,1.12,.672,11)
			b._cross(v,id,aim_point(b,lead,.929),toward.orthogonal(),7.61,1.36,1.242,12)
			v.lock=1.347
		APE:
			b._fix_cast(v,.682)
			fan(b,v,id,aim,.72,11.341,.682,9)
			b._place(v,id,v.pos+line*3.66,3.889,1.413,14)
			v.lock=1.506
		BOAR:
			if distance>3.26 and b.world.cast(v.pos,b.p,v.radius)>.999:
				b.telegraph(v,aim+dir*2.12,1.16,.866,14,b.RUSH)
				b._fix_cast(v,.866)
				for j in 3:
					var pt=v.pos.lerp(b.warnings.back().p,.22+.32*j)
					b._place(v,id,pt,1.81,1.033+j*.136,10,1.521)
			else:
				b._fix_cast(v,.674)
				fan(b,v,id,aim,1.051,8.63,.674,11,.677)
		JELLY:
			b._fix_cast(v,.771)
			for j in [-1.,.0,1.]:
				b._cross(v,id,aim+toward.orthogonal()*j*3.86,toward,6.26,.854,.771,11)
			for j in [-1.,1.]:
				b._place(v,id,aim_point(b,lead,1.026)+toward.orthogonal()*j*1.93,1.68,1.375,12)
			v.lock=1.467
		YAKSHA:
			b._fix_cast(v,.624)
			lane(b,v,id,v.pos,line,1.06,.624,13)
			var bolt=aim_point(b,lead,1.236)
			b._place(v,id,bolt,2.674,1.276,13)
			b._cross(v,id,bolt,toward.orthogonal(),8.62,.761,1.276,10)
			v.lock=1.371
		MIRROR:
			b._fix_cast(v,.658)
			var turn=toward.rotated(hand*.711)
			var point=aim_point(b,lead,.964)
			b._place(v,id,b.p,2.32,.658,12)
			b._cross(v,id,point,turn,6.84,.961,1.105,12)
			b._cross(v,id,point,turn.orthogonal(),6.84,.961,1.105,12)
			v.lock=1.272
		_:return false
	# A charge is a commitment. The caster cannot drift on impact, but
	# a heavy strike or a stun still disrupts its footing.
	v.touch_after=maxf(v.touch_after,b.time+v.winding)
	v.yaw=cast_angle(b,v,line)
	return true

static func sounded(b,a):
	var v=a.owner
	# Already thrown needles, waves, sparks and lightning finish their
	# visible paths. Stunning or killing the caster earlier stops all of them.
	if a.shape in [SHOOT,CARP,JELLY,YAKSHA,MIRROR,BOAR]:
		for next in b.wild_casts:
			if next.owner==v and not next.resolved:next.committed=true
	if a.shape==GLIDER:
		v.pos=b.Pacts.shore(b,a.end,v.radius,1.31+b.world.terrain(a.end))
		v.velocity=Vector2.ZERO
		v.touch_after=b.time+.46
		v.yaw=a.heading
	elif a.shape==OWL and not a.damage:
		for ally in b.active:
			if ally.alive and ally!=v and ally.kind<b.ELITE and a.touches(ally.pos):
				ally.vigor_until=maxf(ally.vigor_until,b.time+2.41)
	elif a.shape==KILN:v.velocity=(v.pos-b.p).normalized()*15.
	var district=floori((a.shape-FIRST)/2.) if a.shape<CAPTAIN else posmod(a.shape-CAPTAIN,6)
	var sound="patrol_hit"+str(district) if a.shape>=ROYAL else SOUNDS[district]
	if not b.sounds.has(sound):b.sounds.append(sound)

static func landed(b,a):
	var v=a.owner
	if a.shape in [APE,TAOTIE] and a.half_arc>0. and a.damage<=9:
		b.push=(b.push+b.p.direction_to(v.pos)*15.6).limit_length(16.)
	elif a.shape==TAPIR:
		for ally in b.active:
			if ally.alive and ally.kind<b.ELITE and ally.hp<ally.max_hp and ally.pos.distance_squared_to(v.pos)<35.:
				ally.hp=mini(ally.max_hp,ally.hp+ceili(ally.max_hp*.364))
				ally.vigor_until=maxf(ally.vigor_until,b.time+1.21)
		b.fx("gift",v.pos,.38,.0,2.25,3)

static func allowance(id:int)->int:
	if id>=CAPTAIN:return 1
	return 3 if id in [RAM,GLIDER,KILN,DRAGONFLY] else 2

static func post(b,slot:int,side:float,district:int):
	var id=GROUPS[district][slot]
	var aim=b.travel+side*(1.321 if slot==0 else -.651)
	var distance=3.28 if id==KILN else (8.39 if slot==0 else 9.43)
	var body=BODY[id-FIRST]
	var loc=b.opening(b.p,distance,aim,body[2]+.123)
	if loc.distance_squared_to(b.p)<(6. if id==KILN else 24.):return
	var v=b.special_foe(id,loc)
	if v.species!=id:return
	var rise=smoothstep(44.,1120.,b.time)
	# Two soldiers step out of the horde. They never consume the hunt
	# interrupt privilege or postpone a cast already displayed on the floor.
	v.champion=true
	v.size*=1.18
	v.max_hp=ceili(v.max_hp*(2.39+rise*6.14))
	v.hp=v.max_hp
	v.cooldown=.126-.093*rise
	v.brace=b.time+v.cooldown+.918
	if rise>.17:v.armor_until=b.time+.41+.357*rise
	v.touch_after=v.brace
	b.fx("summon",v.pos,.418,.0,1.386,b.BARE)
