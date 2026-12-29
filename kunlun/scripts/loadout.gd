extends RefCounted
## Every discovered relic takes part. Focus only changes the single cast and cascade order.
const BARE=18
const NAMES=["游龙剑匣","惊雷印","掠影刃","摄魂铃","离火葫芦","玄冰镜","穿云弩","定海珠","镇岳碑","开天斧","纸鹤笺","青风扇","血莲灯","缚妖索","天机棋盘","墨龙砚","天罡伞","无弦琴"]
const SHORT=["剑匣","雷印","影刃","魂铃","葫芦","冰镜","云弩","海珠","山碑","巨斧","纸鹤","风扇","莲灯","金索","棋盘","龙砚","天伞","古琴","佩剑"]
const ACT=["剑引长河","九霄劫雷","万影归一","摄魄千山","焚野流火","冰轮照世","天门箭雨","潮打九重","五岳压顶","轮劈八荒","千鹤渡江","三千罡风","红莲业火","金锁连城","天地弈局","泼墨成龙","千机华盖","大音希声","霜开一线"]
const USE=[
 "飞剑逐敌，沿剑路逐个命中","落雷劈入妖群，电光跳向邻敌","剑影交斩，瞬步起落各补一刀","震铃收拢群妖，震碎来袭飞羽","走过之处留火，重劈带出烈焰","冰棱绕身，撞伤并冻缓妖兽",
 "弩箭平射成排，穿透前后数敌","宝珠追逐敌人，撞上后弹向下一只","石碑从天而降，砸晕强敌","双面巨斧掷出，折返时再劈一遍","纸鹤结伴出击，俯冲穿过后排","扇出一道旋风，沿途卷走小妖",
 "种下血莲，妖兽踩中时炸开回血","金索串起群妖，一只受伤其余分摊","落下黑白二子，沿棋子连线截杀","墨龙走蛇形，沿途啃噬妖群","张伞截羽反击，收伞射出飞针","弦音一圈圈外扩，依次震退妖群"]
const SECOND=[
 "每轮多出两柄飞剑","多传两道雷光","每轮多斩一道剑影","摄魂范围扩大两成","火径多留一秒","多绕两枚冰棱",
 "多发两支弩箭","多弹两次","石碑砸得更宽，眩晕更长","回旋多掷一斧","鹤群多一只","旋风多留半秒",
 "一次种下双莲","金索多连两只妖","多落一对棋子","墨龙摆尾更宽","张伞时间延长","多拨一重弦音"]
const LAST=[
 "飞剑穿敌后折返再斩","雷印在原处复响一次","收刀时剑痕一齐迸发","聚妖后再震一次","火径熄灭前再爆一次","撞击炸出碎冰",
 "穿敌时箭头炸开","末次碰撞掀起潮浪","落地后再震一次","收斧护身横扫","纸鹤飞尽时化作飞刃","旋风散时抛开群妖",
 "血莲爆开时多回一点气血","伤害传得更重","连线原路回斩","龙尾扫过，再走一条小龙","反弹飞羽时回气","收音时震碎来袭飞羽"]
const RELEASE=[
 "飞剑绕身蓄势，再分阵贯穿妖群，合剑收尾。","朱印追索妖群，六道落雷连锁，最后一击锁住强敌。","六道分身穿阵，收刀时所有剑痕同时迸发。","先收拢群妖与飞羽，铃声落下再将妖群震开。","举剑蓄力，横斩推出一片火浪，沿途烧出火径。","冰轮随身张开再收回，冻缓群妖，最后震碎冰棱。",
 "锁定几处妖群，三阵弩箭自天而降，在落点爆开。","九次弹击逐次增重，最后一撞掀起巨浪。","五道巨碑追砸，落地再震一次，镇住四周的敌人。","八柄巨斧向外开路，再一齐飞回身边横扫。","纸鹤排成雁阵掠过战场，穿阵后化出飞刃。","三股旋风分头聚妖，风散时向外抛出群妖。",
 "一圈血莲次第开放，不必踩中，朵朵为你回血。","金索束住一片妖群，将你打出的伤害传给其余敌人。","以身为星位，在脚下纵横落子，每道棋路斩两遍。","双龙交错冲过战场，遇强敌反复撕咬。","张开大伞，挡下飞羽反击，再连射三轮飞针。","三道音浪推开群妖，收弦时回震，余音尽碎飞羽。","转身挥剑，四面破围。"]
const FORMS=["随势","剑","枪","掌","符"]
const FORM_TITLES=["随势变招","霜华剑","破阵枪","撼山掌","追魂符"]
const GRADES=["未得","一阶","二阶","三阶"]
const REALMS=["炼气","筑基","金丹","元婴","化神","渡劫"]
const INSIGHTS=[
 ["分光","法宝出招时，额外分出一道飞光追敌。","extra",1.,2],
 ["叠浪","每件法宝每出三招，追加一次震击。","echo",1.,1],
 ["拂云袖","招式范围扩大两成。","area",.20,2],
 ["听风诀","出招速度提高两成。","rate",.20,2],
 ["破军","所有伤害提高四分之一。","power",.25,2],
 ["吞星","绝式蓄气加快四成。","gain",.40,2],
 ["金缕衣","受到的伤害降低 18%。","guard",.18,2],
 ["生息","每秒回复 2 点气血。","heal",2.,1],
 ["凌波","移动速度提高 18%。","speed",.18,1],
 ["万里游","每探明一处地标，伤害提高 6%。","roam",.06,1],
 ["破阵歌","迎战妖王时，伤害提高 55%。","duel",.55,1],
 ["踏云","连续移动一秒后，出招加快三成。","stride",.3,1],
 ["逐风","每走 30 丈，法宝多发一道飞光，持续 4 秒。","wind",1.,1],
 ["饮魄","每斩 40 妖，法宝多发一道飞光，持续 3 秒。","soul",1.,1],
 ["藏锋","每第三击追加一轮剑气，四种兵招都可触发。","edge",1.,1],
 ["断流","瞬步冷却缩短半秒，每次瞬步震开附近妖兽。","step",1.,1]]
const BOONS=[
 ["借剑","每次瞬步都在落点留下一尊剑影，连斩三次。"],
 ["归元","单放绝式只耗 25 气。可以更频繁地点名出招。"],
 ["金身","每斩 60 妖凝成一层护体金光，可挡一次伤害。最多两层。"],
 ["返照","万宝齐鸣收招时，打头阵的法宝再放一次绝式。"],
 ["惊蛰","每逢兵招第三击，引三道春雷追击强敌。"],
 ["涅槃","濒死时浴火再生一次，回复全部气血，震退周围群妖。"]]
const MILESTONES=[4,7,10,14,18,23,28,33,38,44,51,60]
const DROPS=[9,39,96,182,297,436,594,778,996,1246,1525,1830,2160,2520,2910,3330,3780,4260,4770,5310,5880,6480,7110,7770,8460,9180,9930,10710,11520,12360,13230,14130,15060,16020,17010,18030,19080,20160,21270,22410,23580,24780,26010,27270,28560,29880,31230,32610,34020,35460,36930,38430,39960,41520]
const REWARDS=[["",0.],["rate",.10],["power",.12],["heal",1.],["gain",.20],["guard",.1],["area",.12],["speed",.12]]
const TREASURES=[-1,10,9,12,1,5,0,11]
var level=[]
var picked=[]
var focus=-1
var reserve=[]
var insight=[]
var learned=[]
var boons=[]
var gate=-1
var pending=0
var boxes=0
var discovered=0
var active=0.
var loop_length=0.
var move_time=0.
var slain=0
var xp=0
var need=12
var grade=1
var rank=1
var visits=[]
var boss_at=62.
var stat={"extra":0.,"echo":0.,"speed":1.,"area":1.,"rate":1.,"power":1.,"heal":0.,"gain":1.,"guard":0.,"wind":0.,"soul":0.,"stride":0.,"duel":0.,"roam":0.,"edge":0.,"step":0.}
var roll=RandomNumberGenerator.new()
var study=RandomNumberGenerator.new()
var highlighted:int:
	get:return focus if focus>=0 else BARE
var cost:int:
	get:return 25 if 1 in boons else 40

func _init(seed_value:int):
	level.resize(BARE)
	level.fill(0)
	roll.seed=seed_value^0x4bd755
	study.seed=seed_value^0x476614

func capacity()->int:
	return 3*BARE-int(level.reduce(func(a,b):return a+b,0))

func learn_item(id:int)->bool:
	if id<0 or id>=BARE or level[id]>=3:return false
	if level[id]==0:
		picked.append(id)
		if focus<0:focus=id
	level[id]+=1
	if level[id]==3:reserve.erase(id)
	boxes=mini(boxes,capacity())
	return true

func lead(id:int)->bool:
	if id not in picked:return false
	focus=id
	return true

func cycle(amount:int=1):
	if not picked.is_empty():focus=picked[posmod(picked.find(focus)+amount,picked.size())]

func order()->Array:
	if picked.is_empty():return [BARE]
	var start=picked.find(focus)
	var a=picked.slice(start)+picked.slice(0,start)
	if 3 in boons:a.append(focus)
	return a

func award(request:int=-1,prefer_upgrade:bool=false)->int:
	if capacity()<=boxes:return -2
	var fresh=[]
	var improve=[]
	var other=[]
	for i in BARE:
		if level[i]>=3:continue
		if i in reserve:other.append(i)
		elif not level[i]:fresh.append(i)
		else:improve.append(i)
	var candidates=improve if (prefer_upgrade and improve) or not fresh else fresh
	if candidates.is_empty():candidates=other
	if candidates.is_empty():return -2
	var id=request if request>=0 and level[request]<3 and request not in reserve else candidates[roll.randi_range(0,candidates.size()-1)]
	learn_item(id)
	return id

func found()->int:
	discovered+=1
	if capacity()<=boxes:return -2
	if picked and (discovered==2 or discovered%4==0) and boxes<2:
		boxes+=1
		return -1
	return award(-1,discovered%3==0 and picked.size()>=3)

func sample(pool:Array,items:Array,rnd:RandomNumberGenerator):
	var possible=[]
	for item in pool:
		if not items.has(item):possible.append(item)
	if possible.size()>0:items.append(possible[rnd.randi_range(0,possible.size()-1)])

func draw_items()->bool:
	if not reserve.is_empty():return true
	if boxes<=0:return false
	var fresh=[]
	var owned=[]
	for i in BARE:
		if level[i]==0:fresh.append(i)
		elif level[i]<3:owned.append(i)
	sample(fresh,reserve,roll)
	sample(fresh,reserve,roll)
	if picked.size()>=3:sample(owned,reserve,roll)
	else:sample(fresh,reserve,roll)
	var all=fresh+owned
	while reserve.size()<mini(3,all.size()):sample(all,reserve,roll)
	return not reserve.is_empty()

func take(index:int)->int:
	if index<0 or index>=reserve.size() or boxes<=0:return -1
	var id=reserve[index]
	if level[id]>=3:return -1
	boxes-=1
	reserve.clear()
	return id if learn_item(id) else -1

func add_xp(n:int,remaining:float):
	xp+=n
	while xp>=need:
		xp-=need
		grade+=1
		need=12+(grade-1)*7+maxi(0,grade-5)*6
		stat.power+=.025
		rank=6 if grade>=35 else 5 if grade>=25 else 4 if grade>=17 else 3 if grade>=10 else 2 if grade>=3 else 1
		if MILESTONES.has(grade) and remaining>5.:pending+=1
	if stat.soul>0:
		slain+=1
		if slain>=40:
			slain-=40
			active=3.

func tick(dt:float,distance:float):
	active=maxf(0.,active-dt)
	move_time=move_time+dt if distance>.003 else .0
	if stat.wind>0:
		loop_length+=distance
		if loop_length>=30.:
			loop_length-=30.
			active=4.

func reach(i:int,boss:bool)->int:
	if i<=0 or visits.has(i):return -2
	visits.append(i)
	if not boss:boss_at-=2.
	var reward=REWARDS[i]
	stat[reward[0]]+=reward[1]
	return award(TREASURES[i] if i in [1,3,5,7] else -1,i in [2,4,6])

func draw_insight()->bool:
	if not insight.is_empty():return true
	if not pending:return false
	var ids=[]
	for i in INSIGHTS.size():
		if learned.count(i)<INSIGHTS[i][4]:ids.append(i)
	if not ids:
		pending=0
		return false
	sample(ids.filter(func(i):return i in [0,1,2,12,13,14,15]),insight,study)
	sample(ids.filter(func(i):return i in [3,4,5,9,10,11]),insight,study)
	sample(ids.filter(func(i):return i in [6,7,8]),insight,study)
	while insight.size()<mini(3,ids.size()):sample(ids,insight,study)
	return true

func choose(i:int)->bool:
	if i<0 or i>=insight.size():return false
	var k=insight[i]
	learned.append(k)
	var entry=INSIGHTS[k]
	stat[entry[2]]+=entry[3]
	pending-=1
	insight.clear()
	return true

func rate()->float:
	return stat.rate+(stat.stride if move_time>=1. else .0)
func power(boss:bool)->float:
	return stat.power+visits.size()*stat.roam+(stat.duel if boss else .0)
func extra()->int:
	return int(stat.extra)+(1 if active>0. else 0)
func learned_text()->String:
	var words=PackedStringArray()
	for k in boons:words.append(BOONS[k][0])
	for k in learned:words.append(INSIGHTS[k][0])
	return "　".join(words) if not words.is_empty() else "尚未领悟"
func worn_text()->String:
	if picked.is_empty():return "佩剑"
	return "法宝 %d / 18　·　三阶 %d　·　领招 %s"%[picked.size(),level.count(3),ACT[highlighted]]
