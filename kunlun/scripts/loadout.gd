extends RefCounted
## Every discovered relic takes part. Focus only changes the single cast and cascade order.
const Links=preload("res://scripts/lineage.gd")
const Stars=preload("res://scripts/constellation.gd")
const BARE=Stars.END
static var NAMES=[
 "游龙剑匣","惊雷印","掠影刃","摄魂铃","离火葫芦","玄冰镜",
 "穿云弩","定海珠","镇岳碑","开天斧","纸鹤笺","青风扇",
 "血莲灯","缚妖索","天机棋盘","墨龙砚","天罡伞","无弦琴",
 "破军戟","霜棘锥","炼魂炉","撼天鼓","天工弩台","画地笔",
 "伏潮钩","无常签","蚀骨鼎","曜日轮","弦月镰","招魂幡",
 "白鹿佩","玄武盾","散花篮","逆时漏","双鱼玦","醉仙壶",
 "青竹笛","追风靴","洗尘拂","连山尺","千幻狐面","混元盘"]+Stars.NAMES
static var SHORT=[
 "剑匣","雷印","影刃","魂铃","葫芦","冰镜",
 "云弩","海珠","山碑","巨斧","纸鹤","风扇",
 "莲灯","金索","棋盘","龙砚","天伞","古琴",
 "战戟","寒锥","魂炉","战鼓","弩台","仙笔",
 "金钩","命签","毒鼎","日轮","月镰","魂幡",
 "鹿佩","龟盾","花篮","时漏","双鱼","酒壶",
 "竹笛","风靴","拂尘","山尺","狐面","罗盘"]+Stars.SHORT+["佩剑"]
static var ACT=[
 "剑引长河","九霄劫雷","万影归一","摄魄千山","焚野流火","冰轮照世",
 "天门箭雨","潮打九重","五岳压顶","轮劈八荒","千鹤渡江","三千罡风",
 "红莲业火","金锁连城","天地弈局","泼墨成龙","千机华盖","大音希声",
 "一骑当千","撞雪摧城","百炼归炉","十面埋伏","列阵飞星","走笔成阵",
 "蛟龙出渊","生死一线","瘴起千峰","白虹贯日","双月合璧","百鬼夜行",
 "踏雪寻梅","玄武镇门","天女散花","刻漏停云","阴阳逆转","醉里挑灯",
 "万竿听雨","步步生风","一拂千尘","山河一丈","千面化形","五行归一"]+Stars.ACT+["霜开一线"]
static var USE=[
 "飞剑追击目标，刺穿沿路的敌人","落雷击中目标，再跳向附近的敌人","剑影交叉斩击，瞬步起落各加一刀","摇铃聚拢敌人，震碎飞羽","走过的地方留下火焰，重斩也带火","冰棱绕身，撞伤敌人并使其减速",
 "平射一排弩箭，穿透敌人","宝珠撞中目标后，弹向下一只","石碑从天而降，砸晕强敌","掷出巨斧，飞回时再劈一次","纸鹤成群俯冲，直扑后排","扇出旋风，卷走沿路的小妖",
 "近敌引爆血莲，命中回血，6 秒一次","金索连敌，打中一只，其他也受伤","落下黑白棋子，斩伤连线上的敌人","墨龙沿曲线前进，咬伤沿路的敌人","撑伞挡飞羽，收伞射飞针","音波一圈圈向外震退敌人",
 "刺破护甲，打断敌人的冲锋","冻住敌人并推开，撞墙后碎冰","把伤害存进炉里，攒得越多炸得越重","连斩越高，鼓声震地越频繁","架起弩台，自动瞄准并连射","边走边留墨迹，收笔时沿原路斩击",
 "优先钩远处的飞妖，拉得越远伤害越高","优先攻击残血敌人，击杀后追下一个","让目标中毒，毒会传给附近的敌人","聚光灼烧目标，照得越久伤害越高","两把月镰从两侧夹击","收集妖魂追敌，斩妖越多，妖魂越多",
 "走路蓄力，放出白鹿冲过敌群","在身前立盾，震退撞上来的敌人","飞花击中后落地，捡花回气","减慢敌人，沙漏走完后把小妖拉回原位","冰鱼和火鱼轮流出击，火鱼遇寒气爆炸","洒酒出拳，气血越低伤害越高",
 "吹笛长出竹林，刺伤穿过的敌人","踢出风刃，瞬步落地再踢一脚","驱散敌人的鼓舞，扫落前方飞羽","地面沿着目标方向依次裂开","狐影模仿你刚用过的兵招","根据上一件法宝的五行属性出招"]+Stars.USE
# Short verbs on the draft let players compare an opener with a finisher.
static var ROLES=[
 "穿刺追击","连锁落雷","瞬步连斩","聚怪拦羽","封路灼烧","近身冻缓",
 "纵列穿透","弹射追击","落碑定身","折返双斩","侧翼穿阵","旋风聚敌",
 "血莲回血","连锁伤害","交叉截杀","游走穿阵","拦羽反打","震退破围",
 "截冲破甲","撞墙碎冰","蓄力破敌","连斩震地","定点连射","折返封路",
 "牵引飞妖","残血追斩","连环传毒","聚光破将","两翼夹击","借魂追敌",
 "步行蓄力","立盾拦冲","拾花回气","减速拉回","冰火引爆","残血重拳",
 "竹林拦路","瞬步追击","驱散反射","列阵裂地","借招分身","五行相生"]+Stars.ROLES
static var SECOND=[
 "每轮多出两柄飞剑","多传两道雷光","每轮多斩一道剑影","聚敌范围扩大 20%",
 "火径多留一秒","多绕两枚冰棱","多发两支弩箭","多弹两次",
 "落碑范围更大，眩晕更久","多掷一把斧头","鹤群多一只","旋风多留半秒",
 "一次放两朵血莲","金索多连两只妖","多落一对棋子","墨龙摆尾更宽",
 "张伞时间延长","多放一圈音波","双刃连挑两次","撞飞更远，冻得更久",
 "蓄力上限翻倍","第一声鼓的范围更大","每座弩台多射两次","保留更长的墨迹",
 "同时抛出两钩，拉回时撞伤沿路的敌人","残血小妖更易被斩杀","毒多发作两次，对强敌伤害更高","多灼烧两次",
 "月镰从更远处飞来","多存两缕妖魂","走路蓄力的上限提高","盾面加宽，守得更久",
 "每轮多撒两朵花","减速范围扩大","冰鱼也能冻住附近的敌人","左右拳连续出击",
 "多生两竿青竹","风刃变宽","拂尘多扫半圈","裂缝延伸到目标身后",
 "再唤一道狐影夹击","再借前一件法宝的五行"]+Stars.SECOND
static var LAST=[
 "飞剑穿敌后折返再斩","原地再落一道雷","收刀时剑痕一齐迸发","聚敌后再震一次",
 "火径熄灭前再爆一次","撞击炸出碎冰","弩箭首次穿敌时炸开","最后一撞掀起浪花",
 "落地后再震一次","收斧时横扫身边的敌人","纸鹤飞尽时化作飞刃","旋风散时抛开群妖",
 "常招炸开血莲时多回 1 点气血","其他被连住的敌人受到更多伤害","沿连线再斩一次","摆尾后再放出一条小墨龙",
 "反弹飞羽时回气","最后一圈音波震碎飞羽","破甲或打断冲锋时震伤周围的敌人","碎冰使附近敌人减速",
 "余火再炸一次","最后一声鼓震晕小妖","最后一箭能穿透敌人","收笔把首尾连成一道剑痕",
 "脱钩时砸伤附近的敌人","追击伤害提高，可多追两只","带毒妖兽倒下时喷出毒雾","日光也会穿透前排敌人",
 "双镰合拢时向前补一刀","妖魂消散时向四周射出飞刃","鹿过之处生出冻梅","反震时截停扑咬和冲锋",
 "拾花时震开附近敌人","拉回后困住小妖","火鱼也能引爆地火","半血以下再补一拳",
 "竹梢折断时向外飞刺","反斩后追加两道风刃","每扫落一支飞羽，多射一束银丝","裂缝末端再分两岔",
 "狐影也能打出重招","两种五行属性相生时，再出一招"]+Stars.LAST
static var RELEASE=[
 "飞剑先绕身，再穿过敌群，最后合成一剑。","连续落下 6 道连锁雷，最后一击瞄准强敌。","6 道分身冲过敌群，收刀时同时引爆剑痕。","先吸来敌人和飞羽，再把敌人震开。",
 "横斩推出火浪，沿路留下火焰。","冰轮展开再收回，减慢敌人，最后震碎冰棱。","朝敌群射出 3 轮箭雨，落地爆炸。","连续弹射 9 次，越撞越重，最后掀起巨浪。",
 "5 块巨碑追着敌人砸，落地再震一次。","8 柄巨斧向外飞出，再一起飞回身边横扫。","纸鹤排成雁阵，穿过敌群后化成飞刃。","3 股旋风聚拢敌人，风停时把敌人甩出去。",
 "8 朵血莲依次爆炸，命中回血。单放最多回 4 点，齐鸣最多回 2 点。","金索连住一群敌人，打中一只，其他也会受伤。","以你为中心摆下棋阵，每条连线斩两次。","两条墨龙交叉冲锋，反复撕咬强敌。",
 "撑伞拦下飞羽并反击，再连射 3 轮飞针。","3 道音波推开敌人，回震时击碎飞羽。","连斩 3 次，沿路破甲，打断冲锋。","寒锥冲进敌群，撞墙或停下时炸出冰刺。",
 "立刻蓄满炉火，朝强敌连炸 3 次。","鼓声跟着你连震 5 次，最后一次震散敌人。","在两侧和身后架 3 座弩台，轮流射击近敌。","沿原路斩 3 次，再横扫前方的敌人。",
 "甩出 4 只钩子拉近小妖。拉不动妖王。","追斩残血小妖，遇到精英和妖王则改用重击。","放出毒蛊，让敌人身上的毒立刻发作。","3 束日光追击目标，目标消失后转向附近的敌人。",
 "3 对月镰依次合拢，在交点再斩一次。","9 缕妖魂分头追敌。附近没敌人时会等一会儿。","放出鹿群冲锋，用尽走路积攒的力量。","四面立盾挡住近敌，收盾时向外推开敌人。",
 "朝敌群撒下花雨，没捡的花稍后自动飞回。","先减速，再把小妖拉回原位。妖王只受伤。","双鱼轮流出击。冰鱼先留寒气，火鱼随后引爆。","连打 6 拳，气血越低伤害越高。",
 "依次长出 3 排竹子，刺伤追兵。","立刻重置瞬步冷却，向 8 个方向踢出风刃。","向四周挥动拂尘，驱散鼓舞，把飞羽化成银丝。","前方 3 条地脉依次隆起、裂开。",
 "4 道狐影分别用剑、枪、掌、符攻击。","依次刺敌、生根、推浪、点火、落石。"]+Stars.RELEASE+["转身挥剑，四面破围。"]
const Sets=preload("res://scripts/accord.gd")
const Road=preload("res://scripts/campaign.gd")
const FORMS=["随势","剑","枪","掌","符"]
const FORM_TITLES=["随势变招","霜华剑","破阵枪","撼山掌","追魂符"]
const MAX_TIER=5
const GRADES=["未得","一阶","二阶","三阶","四阶","五阶"]
const REFRESH_COST=1
const REFINE_COST=2
const LATE=["常招冷却缩短 20%","伤害 +30%，同组两件时每四次常招可多合招一次"]
static func benefit(id:int,tier:int,short_form:bool=false)->String:
	match tier:
		1:return USE[id]
		2:return SECOND[id]
		3:return LAST[id]
		4:return LATE[0]
		5:return "伤害 +30%，每 4 次常招可追加合招" if short_form else LATE[1]
	return ""

const TIER_FORCE=[1.,.68,.76,.83,.90,1.17]
const LINK_FORCE=[1.,1.,1.32,1.61]
const REALMS=["炼气","筑基","金丹","元婴","化神","炼虚","合体","大乘","渡劫","真仙","玄仙","金仙","太乙","大罗","混元"]
const THRESHOLDS=[1,5,11,18,25,32,39,46,52,57,62,67,72,77,82]
const GIFTS=[
 "根据敌人位置自动换招",
 "兵招第三下多攒 2 气",
 "每出 6 次兵招，飞剑追击强敌",
 "反斩后追加一次交叉斩",
 "合招时落雷，优先劈强敌",
 "瞬步落地时震开近敌",
 "领招法宝的常招冷却缩短 15%",
 "重招击碎前方 3 丈内的飞羽",
 "反斩后落下 3 道雷",
 "齐鸣结束时再放一轮飞剑",
 "领招法宝的合招间隔缩短 20%",
 "反斩后重置领招法宝的常招冷却",
 "每出 9 次兵招，剑影从两侧夹击",
 "齐鸣开始时先劈一剑",
 "每斩 200 只妖，剑气横扫前方"]
const REPEAT_STEPS=6
const INSIGHTS=[
 ["分光","法宝出招时，多射一道追敌的飞光。","extra",1.,2],
 ["叠浪","同一件法宝每出 3 次常招，追加一次震击。","echo",1.,1],
 ["拂云袖","招式范围扩大 20%。","area",.20,2],
 ["听风诀","出招速度提高 20%。","rate",.20,2],
 ["破军","所有伤害提高 25%。","power",.25,2],
 ["吞星","蓄气速度提高 40%。","gain",.40,2],
 ["金缕衣","受到的伤害降低 12%。","guard",.12,2],
 ["生息","连续 6 秒没受伤，每 4 秒回复 1 点气血。","heal",.25,1],
 ["凌波","移动速度提高 18%。","speed",.18,1],
 ["万里游","每到一处新地标，伤害提高 5%。","roam",.05,1],
 ["破阵歌","迎战妖王时，伤害提高 40%。","duel",.40,1],
 ["踏云","连续移动 1 秒后，出招速度提高 30%。","stride",.3,1],
 ["逐风","每走 30 丈，接下来 4 秒内法宝多射一道飞光。","wind",1.,1],
 ["饮魄","每斩 40 只妖，接下来 3 秒内法宝多射一道飞光。","soul",1.,1],
 ["藏锋","兵招打到第三下时，追加一轮剑气。","edge",1.,1],
 ["断流","瞬步冷却缩短 0.5 秒，还能震开近敌。","step",1.,1],
 ["挽澜","兵招第三下击碎近处的飞羽，反击射手。","repel",1.,1],
 ["踏雪","反斩命中时，回复 4 点气血。","leech",1.,1],
 ["纸人","每次受伤，纸人都会横扫身边的敌人。","counter",1.,1],
 ["背水","气血低于 40% 时，伤害提高 40%。","risk",.4,1],
 ["折梅","击杀被冰冻减速的敌人，向四周射出冰刺。","rime",1.,1],
 ["长虹","兵招第三下多攒 3 气。","river",1.,1],
 ["悬灯","完成试炼后回满气血，获得一层护体。","pilgrim",1.,1],
 ["飞霜","枪和符命中后，敌人会减速。","frost",1.,1],
 ["横江","出掌或挥剑时，向身后再扫一次。","sweep",1.,1],
 ["不屈","站定 1 秒后，受到的伤害降低 20%。","still",.2,1],
 ["绕指","每次单放绝式，所有法宝的剩余冷却减少 0.5 秒。","recall",1.,1],
 ["留影","瞬步时留下飞剑，追击附近的强敌。","chase",1.,1]]
const BOONS=[
 ["借剑","瞬步落地时，剑影在脚下连斩三次。"],
 ["归元","单放绝式从 40 气降到 25 气。"],
 ["金身","每斩 360 只妖得一层金身，至少间隔 21 秒。每层挡一次伤，最多两层。"],
 ["返照","齐鸣结束时，领招法宝再放一次绝式。"],
 ["惊蛰","兵招第三下引来 3 道雷，追击强敌。"],
 ["涅槃","气血归零时复活一次，回满气血并震退敌人。"],
 ["飞白","瞬步 0.5 秒后，剑气沿原路斩击。"],
 ["寒魄","受伤时冻住身边的小妖，震散飞羽。"],
 ["流霞","放绝式时，脚下留下持续 2 秒的火焰。"],
 ["御风","瞬步可连用两次，用完才进入冷却。"],
 ["神行","反斩后再向远处的强敌连刺两次。"],
 ["天衡","单放绝式时，同组下一件法宝也会放绝式。"],
 ["照夜","齐鸣结束时，剑、枪、掌、符同时出手。"],
 ["守心","兵招第三下让瞬步的剩余冷却减半。"],
 ["追魂","对气血低于 30% 的精英和妖王造成双倍伤害。"]]
const MILESTONES=[4,9,14,19,24,29,34,39,44,49,54,59,64,69,74,79,84,89,94,99]
const REWARDS=[["",0.],["rate",.10],["power",.12],["heal",.25],["gain",.20],["guard",.1],["area",.12],["speed",.12]]
const TREASURES=[-1,10,9,12,1,5,0,11]
var level=[]
var picked=[]
var focus=-1
var reserve=[]
const SEEK_SPAN=2
var seek_id=-1
var seek_left=0
var seek_chapter=-1
var insight=[]
var learned=[]
var boons=[]
var gate=-1
var pending=0
var dust=3
var boxes=0
var discovered=0
var active=0.
var loop_length=0.
var move_time=0.
var slain=0
var xp=0
var need=xp_for(1)
var grade=1
var rank=1
# Numeric scaling has six bands. Unlocking a new technique does not also
# multiply the projectile count of the legacy spells every few levels.
var mastery:int:
	get:return 1+int(rank>=2)+int(rank>=3)+int(rank>=5)+int(rank>=7)+int(rank>=9)
var realm_title:String:
	get:
		if rank<REALMS.size():return REALMS[rank-1]
		return REALMS[-1]+"·"+str(1+extra_realms())+"重"
func extra_realms()->int:
	return maxi(0,floori((grade-THRESHOLDS[-1])/float(REPEAT_STEPS)))

func next_level()->int:
	return THRESHOLDS[rank] if rank<REALMS.size() else THRESHOLDS[-1]+(1+extra_realms())*REPEAT_STEPS

func advance_text()->String:
	if rank==REALMS.size():return "%d 级再破一重　·　全招增伤 +5%%"%next_level()
	return "%d 级入%s　·　%s"%[next_level(),REALMS[rank],GIFTS[rank]]

static func rank_at(lv:int)->int:
	return THRESHOLDS.bsearch(lv,false)

static func xp_for(lv:int)->int:
	return 112+22*maxi(0,lv-1)+maxi(0,lv-12)

var bonds=0
var box_seed=0
var gold_count=0
var extra_dust=false
var visits=[]
var boss_at=Road.LENGTHS[0]
var still_time=.0
var taken=0
var stat={"extra":0.,"echo":0.,"speed":1.,"area":1.,"rate":1.,"power":1.,"heal":0.,"gain":1.,"guard":0.,"wind":0.,"soul":0.,"stride":0.,"duel":0.,"roam":0.,"edge":0.,"step":0.,"repel":0.,"leech":0.,"counter":0.,"risk":0.,"rime":0.,"river":0.,"pilgrim":0.,"frost":0.,"sweep":0.,"still":0.,"recall":0.,"chase":0.}
var roll=RandomNumberGenerator.new()
var study=RandomNumberGenerator.new()
var highlighted:int:
	get:return focus if focus>=0 else BARE
var cost:int:
	get:return 25 if 1 in boons else 40

# Godot folds literals, but not concatenated arrays. Share the joined
# catalog across runs and give it the same immutability as the base rows.
static func _static_init():
	for column in [NAMES,SHORT,ACT,USE,ROLES,SECOND,LAST,RELEASE]:
		column.make_read_only()

func _init(seed_value:int):
	level.resize(BARE)
	level.fill(0)
	roll.seed=seed_value^0x4bd755
	study.seed=seed_value^0x476614
	box_seed=posmod(seed_value,1000003)

func capacity()->int:
	return MAX_TIER*BARE-taken

# A chapter funds one search. Opening a new draft advances the search.
# Reopening or rerolling the same draft never spends a second step.
func can_seek(id:int,chapter:int)->bool:
	if chapter<0 or id<0 or id>=BARE or level[id] or id in reserve or id==seek_id:return false
	if seek_id>=0:return seek_left==SEEK_SPAN
	return seek_chapter<chapter

func seek(id:int,chapter:int)->bool:
	if not can_seek(id,chapter):return false
	# A mark brought across a gate still belongs to its original chapter.
	if seek_id<0:seek_chapter=chapter
	seek_id=id
	seek_left=SEEK_SPAN
	return true

func seek_ready()->bool:
	return seek_id>=0 and seek_left==0 and seek_id in reserve

func finish_seek():
	seek_id=-1
	seek_left=0

func resolve_seek(new_box:bool,held_slot:int=-1):
	if seek_id<0 or reserve.is_empty():return
	var found_at=reserve.find(seek_id)
	if found_at>=0:
		if held_slot>=0 and held_slot<reserve.size() and held_slot!=found_at:
			reserve[found_at]=reserve[held_slot]
			reserve[held_slot]=seek_id
		seek_left=0
		return
	if new_box:seek_left=maxi(0,seek_left-1)
	if seek_left>0:return
	if held_slot>=0 and held_slot<reserve.size():
		# Preserve the first fresh alternative even when the locked relic
		# occupied slot zero before the reroll.
		if held_slot==0 and reserve.size()>1:reserve[-1]=reserve[0]
		reserve[held_slot]=seek_id
		return
	# Keep at least one chance to promote an owned item. Prefer to replace
	# a new relic that does not complete a trio or reaction.
	var slot=reserve.size()-1
	for i in range(slot,-1,-1):
		var other=reserve[i]
		if level[other]:continue
		slot=i
		if not links(other) and Links.gains(self,other).is_empty():break
	reserve[slot]=seek_id

func learn_item(id:int)->bool:
	if id<0 or id>=BARE or level[id]>=MAX_TIER:return false
	if level[id]==0:
		if seek_id==id:finish_seek()
		picked.append(id)
		if focus<0:focus=id
	level[id]+=1
	if level[id]==1:bonds=Links.mask(level)
	taken+=1
	if level[id]==MAX_TIER:reserve.erase(id)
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
		if level[i]>=MAX_TIER:continue
		if i in reserve:other.append(i)
		elif not level[i]:fresh.append(i)
		else:improve.append(i)
	var candidates=improve if (prefer_upgrade and improve) or not fresh else fresh
	if candidates.is_empty():candidates=other
	if candidates.is_empty():return -2
	var id=request if request>=0 and request<BARE and level[request]<MAX_TIER and request not in reserve else candidates[roll.randi_range(0,candidates.size()-1)]
	learn_item(id)
	return id

static func life_at(lv:int)->int:
	return 100+mini(25,floori(lv/4.))*4

func links(id:int)->int:
	if id<0 or id>=BARE:return 0
	var n=0
	for member in Sets.SETS[Sets.GROUP[id]]:
		if level[member]>0:n+=1
	return n

func force(id:int)->float:
	if id<0 or id>=BARE or not level[id]:return 1.
	return TIER_FORCE[level[id]]*LINK_FORCE[links(id)]

func delay_scale(id:int)->float:
	return (.8 if level[id]>=4 else 1.)*(.85 if rank>=7 and id==highlighted else 1.)/rate()

func can_refine(id:int)->bool:
	return boxes>0 and dust>=REFINE_COST and id>=0 and id<BARE and level[id]>0 and level[id]<MAX_TIER

func ready_to_refine()->bool:
	if boxes<=0 or dust<REFINE_COST:return false
	for id in picked:
		if level[id]<MAX_TIER:return true
	return false

# Each run puts one gilded seal in each twelve-box group. Its position is
# independent of rerolls, frame rate and how long the player banks the offer.
func golden()->bool:
	if boxes<=0 or discovered<boxes:return false
	var index=discovered-boxes
	var group=floori(index/12.)
	var key=posmod(box_seed*19+group*17+floori(box_seed/7.)+group*group,997)
	return index%12==6+key%5

func next_tier(id:int)->int:
	var bonus=1 if golden() and capacity()>boxes and level[id]<MAX_TIER-1 else 0
	return mini(MAX_TIER,level[id]+1+bonus)

func grant(id:int)->int:
	if id<0 or id>=BARE or level[id]>=MAX_TIER or boxes<=0:return -1
	var gold=golden()
	var next=next_tier(id)
	extra_dust=gold and next==level[id]+1
	boxes-=1
	if seek_ready():finish_seek()
	reserve.clear()
	while level[id]<next:
		if not learn_item(id):return -1
	if gold:gold_count+=1
	if extra_dust:dust+=1
	return id

func refine(id:int)->int:
	if reserve.is_empty() or not can_refine(id):return -1
	# The player trades this entire offer for a chosen, already owned item.
	# Do not advance the draw generator or consume anything on preview.
	dust-=REFINE_COST
	return grant(id)

func found()->int:
	# Box collection and ownership are separate operations. Even if the
	# player postpones every choice, every unopened box survives the gate.
	if capacity()<=boxes:return -2
	discovered+=1
	boxes+=1
	return -1

func sample(pool:Array,items:Array,rnd:RandomNumberGenerator):
	var possible=[]
	for item in pool:
		if not items.has(item):possible.append(item)
	if possible.size()>0:items.append(possible[rnd.randi_range(0,possible.size()-1)])

func offer(avoid:Array)->Array:
	var fresh=[]
	var owned=[]
	var partners=[]
	var any=[]
	for id in BARE:
		if level[id]>=MAX_TIER:continue
		any.append(id)
		if id in avoid:continue
		if level[id]>0:owned.append(id)
		else:
			fresh.append(id)
			if links(id)>0:partners.append(id)
	# When there is room for a choice, show both a new technique and a
	# refinement. Only some draws target a set. Rerolls use the same rule.
	var offer_list=[]
	var focus_links=Sets.compatible(self,highlighted) if picked else []
	for id in avoid:focus_links.erase(id)
	var set_draw=roll.randf()<(.42 if picked.size()<3 else .63)
	var match_pool=focus_links if focus_links else partners
	var new_pool=match_pool if set_draw and match_pool else fresh
	var promote=picked.size()>=3 and owned and roll.randf()<.62
	var close=[]
	for id in owned:
		if level[id]>=3 or links(id)>=2:close.append(id)
	var old_pool=close if close and roll.randf()<.65 else owned
	sample(old_pool if promote else new_pool,offer_list,roll)
	sample(new_pool if promote else old_pool,offer_list,roll)
	sample(owned if picked.size()>=4 and roll.randf()<.63 else fresh,offer_list,roll)
	var pool=fresh+owned
	while offer_list.size()<mini(3,pool.size()):sample(pool,offer_list,roll)
	while offer_list.size()<mini(3,any.size()):sample(any,offer_list,roll)
	Links.shape_offer(self,offer_list,avoid)
	return offer_list

func draw_items()->bool:
	if boxes<=0:return false
	if reserve.is_empty():
		reserve=offer([])
		resolve_seek(true)
	return not reserve.is_empty()

func can_refresh()->bool:
	if not reserve or not boxes or dust<REFRESH_COST:return false
	for id in BARE:
		if level[id]<MAX_TIER and id not in reserve:return true
	return false

func refresh()->bool:
	if not can_refresh():return false
	var held_slot=reserve.find(seek_id) if seek_ready() else -1
	reserve=offer(reserve)
	resolve_seek(false,held_slot)
	dust-=REFRESH_COST
	return true

func take(index:int)->int:
	if index<0 or index>=reserve.size() or boxes<=0:return -1
	return grant(reserve[index])

func add_xp(n:int,_remaining:float):
	xp+=n
	while xp>=need:
		xp-=need
		grade+=1
		if grade%4==0:dust+=1
		need=xp_for(grade)
		stat.power+=.018
		rank=rank_at(grade)
		if MILESTONES.has(grade):pending+=1
	if stat.soul>0:
		slain+=1
		if slain>=40:
			slain-=40
			active=3.

func tick(dt:float,distance:float):
	active=maxf(0.,active-dt)
	move_time=move_time+dt if distance>.003 else .0
	still_time=still_time+dt if distance<=.003 else .0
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
	sample(ids.filter(func(i):return i in [0,1,2,12,13,14,15,16,20,23,24,27]),insight,study)
	sample(ids.filter(func(i):return i in [3,4,5,9,10,11,19,21,26]),insight,study)
	sample(ids.filter(func(i):return i in [6,7,8,17,18,22,25]),insight,study)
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
	return stat.power+visits.size()*stat.roam+(stat.duel if boss else .0)+extra_realms()*.05
func extra()->int:
	return int(stat.extra)+(1 if active>0. else 0)
func learned_text()->String:
	var words=PackedStringArray()
	for k in boons:words.append(BOONS[k][0])
	for k in learned:words.append(INSIGHTS[k][0])
	return "　".join(words) if not words.is_empty() else "尚未领悟"
func worn_text()->String:
	if picked.is_empty():return "佩剑"
	return "法宝 %d / %d　·　五阶 %d　·　领招 %s"%[picked.size(),BARE,level.count(MAX_TIER),ACT[highlighted]]
