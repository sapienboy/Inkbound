extends RefCounted
## Every relic belongs to exactly one trio. The leader selects which joint technique is used.
const Stars=preload("res://scripts/constellation.gd")
const SETS=[
 [0,2,37],[1,8,21],[3,13,24],[4,12,20],[5,19,34],[6,22,28],[7,11,30],
 [9,18,39],[10,23,36],[14,27,41],[15,29,40],[16,31,38],[17,32,33],[25,26,35],
 [42,43,44],[45,46,47],[48,49,50],[51,52,53]]
# Constant-time lookup also used on each relic hit. Cross-checked with SETS by tests.
const GROUP=[0,1,0,2,3,4,5,6,1,7,8,6,3,2,9,10,11,12,7,4,3,1,5,8,2,13,13,9,5,10,6,11,12,12,4,13,8,0,11,7,10,9,
 14,14,14,15,15,15,16,16,16,17,17,17]
static var NAMES=["踏影留锋","雷鼓撼岳","牵星入瓮","焰心渡厄","霜海凝川","穿月连弩","云涌潮生",
 "斧钺开山","竹隐千羽","星罗烛照","墨客分身","借伞听雨","花间迟日","蚀骨回魂"]+Stars.JOINT_NAMES
static var TIPS=[
 "两道剑影从左右连斩前方的敌人","瞄准强敌，先落雷，再震地","把远处的敌人拉到一起，再震开",
 "脚下留火，火焰中心命中可回血，6 秒一次","冻住近敌，碎冰时再伤一次","两排月刃从左右交叉穿过敌群",
 "掀起浪潮，把远处的小妖卷到面前","打碎近敌的护甲，再向前劈一斧","纸鹤从身后飞出，扫落飞羽",
 "棋子连成十字，截击远处的敌人","分身冲向强敌，墨龙回头再咬一次","撑伞挡下飞羽并反击",
 "花雨减速敌人，琴声震开包围","先斩杀残血小妖，再追击强敌"]+Stars.JOINT_TIPS
static func _static_init():
	NAMES.make_read_only()
	TIPS.make_read_only()

static func of(id:int)->int:
	return GROUP[id] if id>=0 and id<GROUP.size() else -1

static func active_members(level:Array,id:int)->Array:
	var idx=of(id)
	var list=[]
	if idx<0 or id>=level.size():return list
	for v in SETS[idx]:
		if v<level.size() and level[v]>0:list.append(v)
	return list

static func names(kit,id:int)->String:
	var idx=of(id)
	if idx==-1:return ""
	var list=PackedStringArray()
	for v in SETS[idx]:
		if v<kit.level.size():list.append(kit.SHORT[v]+("·" if kit.level[v]>0 else ""))
	return "  ".join(list)

static func pair(kit,id:int)->int:
	var group=active_members(kit.level,id)
	return group[(group.find(id)+1)%group.size()] if group.size()>1 else -1

static func compatible(kit,id:int)->Array:
	var idx=of(id)
	if idx<0 or id>=kit.level.size():return []
	var matches=[]
	for v in SETS[idx]:
		if v!=id and v<kit.level.size() and kit.level[v]==0:matches.append(v)
	return matches

static func cast(b,id:int,tier:int):
	if id>=Stars.BASE and id<Stars.END:return b.constellation.joint(b,id,tier)
	var pool=b.shortlist(b.p,13.7)
	if not pool:return false
	var at=b.p
	var aim=pool[0].pos
	var delta=aim-at
	var a=delta.angle()
	var dir=Vector2.from_angle(a)
	var cross=dir.orthogonal()
	var r=minf(b.kit.stat.area,1.33)
	var force=(1.+b.kit.mastery*.14)*(2.02 if tier>=3 else 1.43)
	var index=of(id)
	match index:
		0:
			for signum in [-1.,1.]:
				var mid=at+dir*3.4+cross*signum*1.39
				b.schedule("ghost",mid,.031,51.*force,5.73*r,id,true,a-.37*signum)
		1:
			b.schedule("bolt",aim,.137,41.*force,2.43*r,id,true,a,2)
			var stone=b.rune(8,"stone",aim,.533,65.*force,3.81*r,true,a)
			stone.repeat=tier==3
		2:
			b.impulse(aim,6.3*r,21.*force,3,true,true)
			b.schedule("pulse",aim,.39,56.*force,4.33*r,id,true)
		3:
			b.ignite(at,3.63*r,2.33,1.37)
			b.fx("lotus",at,.51,a,3.681*r,12,true)
			if b.blast(id,at,21.*force,4.2*r,true)>0 and b.time>=b.accord_heal_after and b.hp<b.max_hp:
				b.accord_heal_after=b.time+6.
				b.heal(float(tier-1))
		4:
			b.impulse(at,5.21*r,16.*force,5,false)
			for i in mini(5,pool.size()):
				var unit=pool[i]
				if unit.kind!=b.KING:
					unit.stun=maxf(unit.stun,.466)
					b.frost(unit,1.916)
				b.fx("ice",unit.pos,.41,a,1.751,5)
				b.schedule("pulse",unit.pos,.293+i*.054,18.*force,1.71*r,id,false)
		5:
			for j in [-1.,1.]:
				for i in 4:
					var center=at+dir*(1.75+i*1.88)
					var edge=center+cross*j*5.72
					b.throw_path(6,edge,center-cross*j*5.72,.354,22.*force,.471,true,.0,.055*i)
		6:
			b.throw_path(11,at+dir*9.71,at+dir*1.93,1.13,18.*force,2.76*r,true,1.16)
			b.schedule("pulse",at,.871,36.*force,4.42*r,id,true)
		7:
			for unit in pool:
				if unit.delta<52. and unit.plated:unit.plated=false
			b.schedule("sunder",at+dir*3.616,.019,89.*force,6.1*r,id,true,a)
		8:
			for i in [-2,-1,0,1,2]:
				var edge=at+cross*i*1.341
				b.throw_path(10,edge-dir*3.961,edge+dir*10.73,.681,31.*force,.811,true,.41*i,.0)
			for i in range(b.missiles.size()-1,-1,-1):
				if b.missiles[i].p.distance_squared_to(at)<42.:
					b.fx("block",b.missiles[i].p,.196,a,.71,10,true)
					b.missiles.remove_at(i)
		9:
			for side in [dir,cross]:
				var link=b.rune(14,"board",aim-side*7.4,.173,47.*force,1.17*r,true,side.angle())
				link.end=aim+side*7.4
				link.repeat=tier==3
		10:
			b.schedule("ghost",aim,.052,32.*force,5.74,id,true,a)
			b.throw_path(15,aim,at,.698,36.*force,1.27*r,true,1.632,.14)
		11:
			b.shade=maxf(2.1,b.shade)
			b.shade_big=true
			b.rune(16,"darts",at,.416,28.*force,10.39,true,a)
		12:
			for unit in pool:
				if unit.kind!=b.KING:unit.chill=maxf(unit.chill,2.4)
			b.wave(at,34.*force,9.614*r,true,.0)
			if tier==3:b.wave(at,31.*force,9.614*r,true,.25,true)
		13:
			var num=0
			for unit in pool:
				if num>=5:break
				if unit.kind<b.ELITE and unit.hp<=unit.max_hp*.54:
					b.strike(unit,unit.max_hp*1.9,a,id,true)
					num+=1
			b.blast(id,aim,(27.+num*12.)*force,2.197*r,true)
			b.fx("bloom",aim,.252,a,2.261*r,12,true)
	return true
