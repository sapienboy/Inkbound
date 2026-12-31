extends RefCounted
## The first eight slots remain compatible with 0.2. Stable indices are used in the field notebook and gate save.
## A pair only enables the reaction. The second condition is always a real hit,
## a pickup, a contact with a field, or standing on the indicated ground.
enum { WIND, SHATTER, CONDUIT, MIASMA, FROST, SPLIT, PETALS, CHIME,
	STAR, BOARD, EAGLE, HOWL, VENOM, SALVO, SLEET, FORGE }
const TITLES=["焚风卷","冰魄惊雷","御剑引雷","丹火焚瘴","踏浪凝霜","裂甲飞星","落花逐影","回音壁",
	"踏星回锋","星罗棋布","鹤引苍鹰","虎啸惊山","群蜂酿毒","潮返千矢","寒潮封川","百炼成锋"]
const ICES=[5,19,34]
const FIRST=[[11],[1],[0],[26],ICES,[6,22],[32],[17],
	[42,43],[44],[45],[46],[47],[48],[49,50],[51,52,53]]
const OTHER=[[4],ICES,[1],[4,27],[],[8,18,39],[2,37],[16,31],
	[2,37],[14],[10],[21],[26],[6,22],ICES,[8,18,39]]
const HINT=[
 "旋风卷入地火，向近敌甩出两簇余焰",
 "落雷击中寒气缠身的妖，碎冰向外贯穿",
 "惊雷印落雷后，剑匣首击牵雷穿过群妖",
 "蛊毒遇火或日光炸开，向近敌再传两次",
 "脚下浅水或河面结冰，冻住途经的走兽",
 "重兵先开裂痕，弩箭击中再迸出三道碎片",
 "拾花时剑影追向近敌，最多三剑",
 "伞截飞羽或盾撞妖物时，琴波向外震开",
 "灯落星或星针命中，五秒内贴星瞬步回斩",
 "星轨与棋子三秒内先后命中，连线再横切",
 "纸鹤命中后三秒内鹰击，俯冲重创飞敌",
 "虎扑与战鼓三秒内先后命中，震退群妖",
 "蜂刺击中带蛊毒的妖，最多再传毒三只",
 "潮闸截下飞羽，连发三弩追击近敌",
 "泉涌或螺浪击中带寒气的妖，冰浪横封地面",
 "铡、筒或砧击中带裂痕的妖，重剑追斩残敌"]
const QUICK=["旋风卷火","落雷碎冰","飞剑引雷","毒火连爆","入水结冰","弩箭碎甲","拾花追剑","格挡震波",
	"踏星回斩","星棋连线","鹤引鹰扑","鼓应虎啸","蜂刺传毒","截羽连弩","寒潮横封","裂甲追斩"]
const GAPS=[3.2,2.2,2.8,3.8,6.4,2.6,3.1,3.2,2.7,3.6,3.1,3.8,3.3,3.6,3.4,4.2]
const STARTERS=[0,1,2,4,5,6,8,10,11,14,16,17,18,19,21,22,26,27,31,32,34,37,39,42,43,44,45,46,47,48,49,50,51,52,53]
const COUNT=16

static func has_one(level:Array,options:Array,extra:int=-1)->bool:
	for id in options:
		if id==extra or (id<level.size() and level[id]>0):return true
	return false

static func enabled(level:Array,index:int,extra:int=-1)->bool:
	return has_one(level,FIRST[index],extra) and (index==FROST or has_one(level,OTHER[index],extra))

static func mask(level:Array)->int:
	var bits=0
	for i in COUNT:
		if enabled(level,i):bits|=1<<i
	return bits

static func gains(k,id:int)->Array:
	var list=[]
	if id<0 or id>=k.BARE or k.level[id] or id not in STARTERS:return list
	for i in COUNT:
		if (k.bonds&(1<<i))==0 and enabled(k.level,i,id):list.append(i)
	return list

static func partners(k,avoid:Array)->Array:
	var matches=[]
	for i in COUNT:
		if i==FROST or k.bonds&(1<<i):continue
		var a=has_one(k.level,FIRST[i])
		var z=has_one(k.level,OTHER[i])
		if a==z:continue
		for id in (OTHER[i] if a else FIRST[i]):
			if id<k.BARE and id not in matches and id not in avoid:matches.append(id)
	return matches

static func shape_offer(k,choices:Array,avoid:Array):
	# An early offer can teach one connection. Preserve the first slot,
	# a new item and the chance to refine. Do not consume extra combat RNG.
	if choices.size()!=3:return
	var pool=[]
	if not k.picked:
		for id in choices:
			if id in STARTERS:return
		for id in STARTERS:
			if id<k.BARE and id not in avoid:pool.append(id)
	elif k.taken<5 or k.discovered%3==1:
		pool=partners(k,avoid)
	else:return
	if not pool:return
	for id in choices:
		if id in pool:return
	var slot=2 if not k.level[choices[2]] else 1 if not k.level[choices[1]] else -1
	if slot<0:return
	var pick=posmod(choices[slot]+k.taken*5+choices[0]*3,pool.size())
	choices[slot]=pool[pick]

static func labels(k,options:Array)->String:
	var names=PackedStringArray()
	for id in options:names.append(k.SHORT[id])
	return " / ".join(names)

static func ingredients(k,i:int)->String:
	return labels(k,FIRST[i])+" ＋ "+("水面" if i==FROST else labels(k,OTHER[i]))
