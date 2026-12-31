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
	"踏回刀痕","走到身后","绕开炭火","循隙穿帘","避开落雷","避开镜像",
	"过角隙","穿羽屏","绕炉口","踏过旧浪","抢入鼓心","借旧痕"]
const NOTES=[
	"背刺会向正前和两侧迸开。离它稍远，走进两根冰刺的空隙。",
	"羊角压低就要冲锋。往侧面让开，石柱能截住它。",
	"张开皮膜，斜穿你的前路。红线定住后换个方向，树干也能挡它。",
	"脚下连生三节尖笋，最后一节长在前路。横着走出竹林。",
	"瓮口的引线点燃后，碎炭会留在地上。趁未炸开先把它打碎。",
	"两翼撒出飞火，中间留一条缝。站稳再走，别迎着火星追。",
	"莲叶只在外沿割人。看准脚下的空心，别急着向外跑。",
	"鱼尾掀起横浪，随后向前再翻一道。等浪扑空再折返。",
	"尾针瞄着你要去的地方。雷线定下再折步，石柱能截断雷光。",
	"一声钟响催快周围的小妖，钟口还会震出一片音浪。绕到背后。",
	"两条纸袖轮番斜扫。第一刀过去后，沿着它的旧痕撤开。",
	"梦圈伤人时，会替身边的小妖补血。趁圈子合上前走出去。",
	"两刀先封左右，再横扫脚下。沿着夹缝走，第二刀落下前转向。",
	"双掌合拢把人往身前拽，随后双拳砸地。贴着它的侧背走。",
	"獠牙向前冲，沿路留下火坑。侧身让开，别踩回余火。",
	"垂下三根长须，水珠随后落进缝里。沿空隙走，再从旧处穿出。",
	"雷叉落地后，前路还会再炸开一次。等第一声响过就折回。",
	"一面镜子照脚下，一面照前路。重影消散前，向两侧走。",
	"双角掠过，随即横扫。雪花合拢时走回空隙，暴怒后提防补上的冰圈。",
	"开屏时贴近羽根转到背后。飞羽能被石柱挡下，暴怒后正面还会再扫一次。",
	"炉口先吸再吐。绕到背面，避开扇面和炭坑，火圈落下时看清内沿。",
	"船桨先后拍下，别一路顺水走。踩回上一道浪痕，避开从外往内收的水环。",
	"鼓声由内向外。第一声响过就抢回鼓心，角尖指来时向侧面闪。",
	"法轮连斩，越靠外两刀之间的空隙越大。先走进旧刀痕，留一次瞬步躲日轮。"]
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
