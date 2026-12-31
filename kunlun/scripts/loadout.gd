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
 "飞剑逐敌，沿剑路逐个命中","落雷劈入妖群，电光跳向邻敌","剑影交斩，瞬步起落各补一刀","震铃收拢群妖，震碎来袭飞羽","走过之处留火，重劈带出烈焰","冰棱绕身，撞伤并冻缓妖兽",
 "弩箭平射成排，穿透前后数敌","宝珠追逐敌人，撞上后弹向下一只","石碑从天而降，砸晕强敌","双面巨斧掷出，折返时再劈一遍","纸鹤结伴出击，俯冲穿过后排","扇出一道旋风，沿途卷走小妖",
 "踏莲炸开，命中回血，间隔六秒","金索串起群妖，一只受伤其余分摊","落下黑白二子，沿棋子连线截杀","墨龙走蛇形，沿途啃噬妖群","张伞截羽反击，收伞射出飞针","弦音一圈圈外扩，依次震退妖群",
 "挑破甲片，截停扑来的妖兽","冻住妖兽向外撞，撞墙时冰碎","炼入各招伤害，蓄得越多炸得越重","连斩越多，震地的鼓点越密","架起弩台，在原地自行转向连射","沿足迹落墨，封笔时重斩来路",
 "优先钩回远处飞妖，拖得越远越痛","寻伤最重者，斩杀小妖后换敌","毒蛊咬入骨肉，分次发作，转染邻敌","聚光灼烧强敌，照得越久越烫","双镰自敌群两侧相向合斩","借新斩的妖魂追敌，斩得多追得多",
 "行走蓄势，放白鹿踏穿敌阵","迎敌立盾，妖兽触盾时遭反震","飞花击敌后飘落，拾花回气","拖慢敌人，砂尽时收回小妖的脚步","冰火交替相击，火鱼遇寒炸开","洒酒挥拳，气血越低拳劲越重",
 "笛声落处生竹，刺伤穿林而过的妖","踢出风刃，瞬步落地时另补一脚","拂去妖群鼓舞，扫落前方飞羽","按敌我间距排下地脉，依次裂开","狐影仿出你刚用过的剑枪掌符","记住上一件出招法宝，借其五行迎敌"]+Stars.USE
# Short verbs on the draft let players compare an opener with a finisher.
static var ROLES=[
 "穿刺追击","连锁清群","瞬步连斩","聚怪拦羽","封路灼烧","近身冻缓",
 "纵列穿透","弹射追击","落碑定身","折返双斩","侧翼穿阵","聚敌移阵",
 "埋莲续命","连伤分摊","交叉截杀","游走穿阵","拦羽反打","震退破围",
 "截冲破甲","撞墙碎冰","蓄力破敌","连斩震地","定点连射","折返封路",
 "牵引飞妖","残血追斩","传毒噬骨","聚光破将","两翼夹击","借魂追敌",
 "步行蓄力","立盾拦冲","拾花回气","迟滞拉回","冰火引爆","残血重拳",
 "布林截路","瞬步追击","驱散反射","列阵裂地","借招分身","五行相生"]+Stars.ROLES
static var SECOND=[
 "每轮多出两柄飞剑","多传两道雷光","每轮多斩一道剑影","摄魂范围扩大两成",
 "火径多留一秒","多绕两枚冰棱","多发两支弩箭","多弹两次",
 "石碑砸得更宽，眩晕更长","回旋多掷一斧","鹤群多一只","旋风多留半秒",
 "一次种下双莲","金索多连两只妖","多落一对棋子","墨龙摆尾更宽",
 "张伞时间延长","多拨一重弦音","双刃连挑两次","撞飞更远，冻得更久",
 "炉中可多蓄一倍伤害","头一鼓震得更远","每座弩台多射两次","留存更长一段足迹",
 "同时抛出两钩，拖出撞伤沿途敌人","残血小妖更易被斩杀","中毒时多发作两次，遇强敌毒更深","多照两息",
 "月镰从更远处起刀","幡里可多藏两缕妖魂","能攒下更远的脚程","盾面加宽，守得更久",
 "每轮多撒两朵花","时砂落点扩大","冰鱼冻住邻敌","左右双拳接续出手",
 "多生两竿青竹","风刃沿途刮得更宽","拂尘多扫半圈","裂隙延到目标身后",
 "再唤一道狐影夹击","再借前一件法宝的五行"]+Stars.SECOND
static var LAST=[
 "飞剑穿敌后折返再斩","雷印在原处复响一次","收刀时剑痕一齐迸发","聚妖后再震一次",
 "火径熄灭前再爆一次","撞击炸出碎冰","弩箭首次穿敌时炸开","末次碰撞掀起潮浪",
 "落地后再震一次","收斧护身横扫","纸鹤飞尽时化作飞刃","旋风散时抛开群妖",
 "常招血莲爆开时多回一点气血","伤害传得更重","连线原路回斩","龙尾扫过，再走一条小龙",
 "反弹飞羽时回气","收音时震碎来袭飞羽","破甲或截冲时震裂周围","碎冰可冻缓附近妖兽",
 "开炉留下余火再炸一次","末鼓震晕小妖","末发穿透一列妖兽","收笔把首尾连成一道剑痕",
 "脱钩时砸伤邻敌","斩杀后追击更重，可多追两只","带毒妖兽倒下时喷出毒雾","灼光同时穿伤前排妖兽",
 "合锋时再向前劈出一刀","妖魂耗尽时四散成刃","鹿过之处生出冻梅","反震时截停扑咬和冲锋",
 "拾花时震开附近敌人","收回脚步时困住小妖","火鱼也能引爆地火","半血以下追一记回身拳",
 "竹梢折断时向外飞刺","反斩后追两道回风","每扫落一羽多出一簇银丝","末端分出两条支脉",
 "仿招可以打出重击","两行相生时另出一招"]+Stars.LAST
static var RELEASE=[
 "飞剑绕身蓄势，再分阵贯穿妖群，合剑收尾。","朱印追索妖群，六道落雷连锁，最后一击锁住强敌。","六道分身穿阵，收刀时所有剑痕同时迸发。","先收拢群妖与飞羽，铃声落下再将妖群震开。",
 "举剑蓄力，横斩推出一片火浪，沿途烧出火径。","冰轮随身张开再收回，冻缓群妖，最后震碎冰棱。","锁定几处妖群，三阵弩箭自天而降，在落点爆开。","九次弹击逐次增重，最后一撞掀起巨浪。",
 "五道巨碑追砸，落地再震一次，镇住四周的敌人。","八柄巨斧向外开路，再一齐飞回身边横扫。","纸鹤排成雁阵掠过战场，穿阵后化出飞刃。","三股旋风分头聚妖，风散时向外抛出群妖。",
 "八朵血莲次第开放，命中回血。单放最多回 4 点，齐鸣最多回 2 点。","金索束住一片妖群，将你打出的伤害传给其余敌人。","以身为星位，在脚下纵横落子，每道棋路斩两遍。","双龙交错冲过战场，遇强敌反复撕咬。",
 "张开大伞，挡下飞羽反击，再连射三轮飞针。","三道音浪推开群妖，收弦时回震，余音尽碎飞羽。","戟锋追斩三次，破开沿途护甲，截停冲锋。","寒锥分头撞进妖群，触壁或力尽时炸开冰刺。",
 "立刻添满炉火，分三次向强敌倾倒。","连擂五鼓，随你的脚步起落，最后一声震散围兵。","三台分据两翼和身后，轮番瞄准靠近的敌人。","墨笔复写来路三遍，再挥出一道横贯妖群的浓墨。",
 "四钩齐出，把四散的小妖拽到近前。妖王无法拖动。","依伤势点名追斩。对妖王和精英改为重击。","同时放出一群毒蛊，催动旧毒立刻发作。","三束日光追着目标移动，失去目标后转向邻敌。",
 "三双月镰依次合拢，交汇处再裂开一道月芒。","引九缕妖魂分头索敌，在近处无妖时守候片刻。","鹿群踏雪并肩奔过，奔走蓄下的力道尽数用上。","四面立盾拦截近敌，收盾时向外推出盾墙。",
 "一阵花雨落向群妖，稍后余花自行归来。","放慢一片妖群，再把小妖拉回原位。妖王只受伤。","双鱼轮番游击，冰鱼先行，火鱼引爆寒气。","洒出烈酒，六记醉拳轮番寻敌，气血越低越重。",
 "三排竹林相继拔地而起，拦住追来的妖群。","立刻收回瞬步冷却，脚下向八方各踢出一刃。","四面拂尘，驱散鼓舞，周身来袭飞羽化成银丝。","三条地脉向前延伸，交替隆起，依次向前崩裂。",
 "四道狐影从四方扑来，各仿一种兵招。","金木水火土依次流转，挑刺、生根、推浪、点火、落石。"]+Stars.RELEASE+["转身挥剑，四面破围。"]
const Sets=preload("res://scripts/accord.gd")
const Road=preload("res://scripts/campaign.gd")
const FORMS=["随势","剑","枪","掌","符"]
const FORM_TITLES=["随势变招","霜华剑","破阵枪","撼山掌","追魂符"]
const MAX_TIER=5
const GRADES=["未得","一阶","二阶","三阶","四阶","五阶"]
const REFRESH_COST=1
const REFINE_COST=2
const LATE=["常招冷却缩短两成","增伤三成，四次常招可合击。同组间隔三秒"]
static func benefit(id:int,tier:int,short_form:bool=false)->String:
	match tier:
		1:return USE[id]
		2:return SECOND[id]
		3:return LAST[id]
		4:return LATE[0]
		5:return "增伤三成，四招合击，同组隔三秒" if short_form else LATE[1]
	return ""

const TIER_FORCE=[1.,.68,.76,.83,.90,1.17]
const LINK_FORCE=[1.,1.,1.32,1.61]
const REALMS=["炼气","筑基","金丹","元婴","化神","炼虚","合体","大乘","渡劫","真仙","玄仙","金仙","太乙","大罗","混元"]
const THRESHOLDS=[1,5,11,18,25,32,39,46,52,57,62,67,72,77,82]
const GIFTS=[
 "剑、枪、掌、符随敌变招",
 "兵招每第三击多蓄 2 气",
 "每六次兵招放飞剑追刺强敌",
 "反斩再添一记交叉剑痕",
 "合招引雷，优先劈向强敌",
 "瞬步落地时震开近敌",
 "领招法宝的常招冷却缩短 15%",
 "重招击碎身前三丈内的飞羽",
 "反斩引来三道落雷",
 "齐鸣收招时再放一阵飞剑",
 "领招合击的间隔缩短两成",
 "反斩使领招法宝立刻回转",
 "每九次兵招唤出剑影夹击",
 "齐鸣起手劈出开天一剑",
 "每斩二百妖，剑气横贯身前"]
const REPEAT_STEPS=6
const INSIGHTS=[
 ["分光","法宝出招时，多发一道飞光追敌。","extra",1.,2],
 ["叠浪","每件法宝每出三招，追加一次震击。","echo",1.,1],
 ["拂云袖","招式范围扩大两成。","area",.20,2],
 ["听风诀","出招速度提高两成。","rate",.20,2],
 ["破军","所有伤害提高四分之一。","power",.25,2],
 ["吞星","绝式蓄气加快四成。","gain",.40,2],
 ["金缕衣","受到的伤害降低 12%。","guard",.12,2],
 ["生息","脱险六秒后，每四秒回 1 点气血。","heal",.25,1],
 ["凌波","移动速度提高 18%。","speed",.18,1],
 ["万里游","每探明一处地标，伤害提高 5%。","roam",.05,1],
 ["破阵歌","迎战妖王时，伤害提高四成。","duel",.40,1],
 ["踏云","连续移动一秒后，出招加快三成。","stride",.3,1],
 ["逐风","每走 30 丈后的四秒内，法宝多发一道飞光。","wind",1.,1],
 ["饮魄","每斩 40 妖后的三秒内，法宝多发一道飞光。","soul",1.,1],
 ["藏锋","四式兵招的第三击，都会追加一轮剑气。","edge",1.,1],
 ["断流","瞬步冷却缩短半秒，每次瞬步震开附近妖兽。","step",1.,1],
 ["挽澜","第三击震碎近身飞羽，碎羽回敬射手。","repel",1.,1],
 ["踏雪","反斩命中时，回复 4 点气血。","leech",1.,1],
 ["纸人","每受一次伤，纸人替你横扫身边的妖。","counter",1.,1],
 ["背水","低于四成气血时，所有招式伤害提高四成。","risk",.4,1],
 ["折梅","击杀冻缓的敌人时，向外迸发一蓬冰刺。","rime",1.,1],
 ["长虹","兵招每第三击多蓄 3 气。","river",1.,1],
 ["悬灯","试炼完成时气血回满，获得一层护体金光。","pilgrim",1.,1],
 ["飞霜","长枪和符咒命中时，冻缓敌人。","frost",1.,1],
 ["横江","出掌或挥剑时，再向身后扫一击。","sweep",1.,1],
 ["不屈","双脚站稳一秒，受到的伤害降低两成。","still",.2,1],
 ["绕指","每次单放绝式，法宝皆提前半秒出招。","recall",1.,1],
 ["留影","瞬步在原地留下飞剑，追击附近强敌。","chase",1.,1]]
const BOONS=[
 ["借剑","瞬步落地时，剑影在脚下连斩三次。"],
 ["归元","单放绝式消耗的气从 40 降至 25。"],
 ["金身","每斩 360 妖得一层金身。每层挡一次伤，至多两层。两次结印相隔 21 秒。"],
 ["返照","万宝齐鸣收招时，领招法宝再放一次绝式。"],
 ["惊蛰","每逢兵招第三击，引三道春雷追击强敌。"],
 ["涅槃","濒死时浴火重生一次，回满气血并震退群妖。"],
 ["飞白","瞬步半秒后，剑气沿途劈开追兵。"],
 ["寒魄","每次受伤时，冻住近身小妖并震散飞羽。"],
 ["流霞","每次施展绝式，在施放处留下两秒火池。"],
 ["御风","瞬步可连用两次，两次用完才开始调息。"],
 ["神行","反斩时回身连刺两次，直取远处强敌。"],
 ["天衡","每次单放绝式，同组下一件法宝也放绝式。"],
 ["照夜","万宝齐鸣收招时，剑枪掌符四式齐发。"],
 ["守心","兵招打出第三击，瞬步剩余冷却减半。"],
 ["追魂","精英或妖王气血低于三成，便会受到双倍伤害。"]]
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
