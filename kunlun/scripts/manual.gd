extends RefCounted
## Shared by the mouse notes and the touch-friendly, paused manual. All calls
## inspect an existing run. Never roll an offer, cycle a weapon or spend Qi here.
const Gear=preload("res://scripts/loadout.gd")
const Links=preload("res://scripts/lineage.gd")
const Current=preload("res://scripts/current.gd")
const Pack=preload("res://scripts/hunting_pack.gd")
const Patrol=preload("res://scripts/patrol.gd")
const Ridge=preload("res://scripts/ridge.gd")
const Tide=preload("res://scripts/tide.gd")
const Foes=preload("res://scripts/encounter.gd")
const TITLES=["法宝出招","开匣炼宝","走位拆招","修行成长","山中机缘","妖阵交锋","人物属性"]
const PAGES=[
	["合招","绝式","领招","齐鸣","单放","相生","常招","蓄气"],
	["法宝","宝匣","金匣","灵砂","换一批","指定升阶","升阶","五阶","寻宝","查缺件"],
	["兵招","瞬步","反斩","借势","破阵","断招","追剑","连斩"],
	["修为","境界","心法","神通","气血","气血上限加成","护体","灵芝"],
	["地标","驿台","战帖","灵泉","试炼","剑潮","精英","灵宝"],
	["妖王","巡山王","妖潮","天劫","蓄势","双重劫雷","飞羽","破甲","寒气","重招"],
	["全招增伤","受伤减免","招式范围","索敌范围","出招速度","移动速度","脱险回血","冷却"]]
const ALIASES={
	"天劫":"难度","常规":"难度","九霄劫雷":"绝式","绝技":"绝式","合击":"合招","同组增伤":"合招","同组均获增伤":"合招","五阶增伤":"五阶","同组":"合招","三宝齐":"合招","万宝齐鸣":"齐鸣","自动出招":"齐鸣",
	"万宝录":"法宝","选宝":"宝匣","开匣":"宝匣","升至":"升阶","同名":"升阶","直得":"升阶",
	"一阶":"升阶","二阶":"升阶","三阶":"升阶","四阶":"升阶","炼宝":"升阶",
	"回锋":"借势","裂冰":"借势","斩竹":"借势","枫火":"借势","走雷":"借势","返锋":"借势",
	"闪避":"瞬步","再踏":"瞬步","换招":"兵招","随势":"兵招","剑枪掌符":"兵招","破绽":"断招",
	"相生谱":"相生","金印":"精英","金身":"护体","护体挡伤":"护体挡伤","金剑":"剑潮","拔剑":"剑潮",
	"破境":"境界","领悟":"心法","气血上限":"气血上限加成","连击":"连斩","自动断招":"断招",
	"减伤":"受伤减免","增伤":"全招增伤","护甲":"破甲","瞬步剩余":"瞬步","单放消耗":"单放",
	"绝式蓄气":"蓄气","瞬步冷却":"瞬步","巡山":"巡山王","重击":"重招"}
const FORM_USE=["近处用剑或掌，远处用枪或符。","挥剑横扫身前的敌人。","把敌人引成一排，再一枪刺穿。","出掌震退身边的敌人。","远距离投符，炸伤一群敌人。"]
const ZONE_USE=["","留下寒气，让沿路的敌人减速。","沿原路回斩，再向两侧劈开。","沿原路接连引爆三处枫火。","回锋引雷，雷光跳向附近的敌人。","沿原路回斩，震晕小妖。","刀锋扫向两侧，震落身边的飞羽。"]

static func field(g)->String:
	return g.manual_from if g.page=="manual" else g.page

static func relic_id(g,index:int)->int:
	if index>=0:return index
	if field(g) in ["inventory","codex"] and g.selected>=0:return g.selected
	if g.battle and field(g)=="treasure":
		var k=g.battle.kit
		var index_=g.manual_choice if g.page=="manual" else g.choice
		if index_>=0 and index_<k.reserve.size():return k.reserve[index_]
	return g.battle.kit.highlighted if g.battle else Gear.BARE

static func leader(k)->String:
	return "当前领招　"+Gear.NAMES[k.focus] if k and k.focus>=0 else "第一件法宝自动领招"

static func energy(b)->String:
	return "蓄气 %d / 100　·　单放 %d 气"%[floori(b.energy),b.kit.cost] if b else "单放 40 气　·　齐鸣 100 气"

static func stock(k)->String:
	return "宝匣 %d 个　·　灵砂 %d 粒"%[k.boxes,k.dust] if k else "开匣时可换一批，也可指定升阶"

static func search_line(b,id:int=-1)->String:
	if not b:return "选一件未获得的法宝，点「寻宝」"
	var k=b.kit
	if k.seek_ready():return Gear.NAMES[k.seek_id]+"已在匣中，换一批也会保留"
	if id in k.reserve:return "已在匣中，直接选就行"
	if k.seek_id>=0:
		var hint="　·　开下个新匣前可换目标" if k.seek_left==k.SEEK_SPAN else "　·　下个新匣一定有"
		return "寻宝　"+Gear.NAMES[k.seek_id]+hint
	if k.seek_chapter>=b.chapter:return "本关已寻宝，下关可再用"
	return "每关免费一次，最多开两个新匣"

static func cast_key(g)->String:
	return "点瞬步" if g.touch else "按空格" if g.easy else "按 Shift"

static func joint(g,id:int)->Array:
	var b=g.battle
	if not b or id>=Gear.BARE:
		return ["合招","同组凑两件，把其中一件设为领招。","遇敌自动合招。三件齐，出招更快、伤害更高。","游龙剑匣和掠影刃可合出「踏影留锋」"]
	var k=b.kit
	var group=Gear.Sets.of(id)
	var members=PackedStringArray()
	var missing=PackedStringArray()
	for v in Gear.Sets.SETS[group]:
		if k.level[v]>0:members.append(Gear.SHORT[v])
		else:missing.append(Gear.SHORT[v])
	var have=members.size()
	var result=have+int(k.level[id]==0 and field(g)=="treasure")
	var badge=Gear.Sets.NAMES[group]
	var tip="同组凑两件，把其中一件设为领招。"
	var status="同组　"+"、".join(members+missing)
	if result>=2:
		var preview=result>have
		var active=Gear.Sets.of(k.highlighted)==group
		var rate=b.joint_period(result)
		if preview:tip="收下后同组有 %d 件，任一件领招即可合招。"%result
		elif active:tip="已设好领招，遇敌时自动合招。"
		else:tip="已凑够两件，选本组任一件领招即可合招。"
		status=("收下后 " if preview else "")+"%d / 3　·　同组增伤 %d%%　·　间隔 %.2f 秒"%[result,roundi((Gear.LINK_FORCE[result]-1.)*100.),rate]
	elif have:
		status="已有"+members[0]+"，再收"+"或".join(missing)
	var detail=Gear.Sets.TIPS[group]+"。"
	if field(g) in ["inventory","attributes"] and have==2:
		detail="补齐"+missing[0]+"，间隔缩至 %.2f 秒，增伤 %d%%。"%[b.joint_period(3),roundi((Gear.LINK_FORCE[3]-1.)*100.)]
	elif field(g)=="inventory" and have==3:
		detail="三件已齐。五阶每出四次常招，可再合招。"
	return ["合招 · "+badge,tip,detail,status]

# The same projection is used by the chest card and its hover note.
# No grant, reroll, mastery or current timer is consumed in a preview.
static func offered_period(b,id:int)->float:
	var k=b.kit
	var period=b.relic_period(id)
	if k.level[id]<4 and k.next_tier(id)>=4:period*=.8
	if not k.picked and k.rank>=7:period*=.85
	return period

static func art(g,id:int)->Array:
	var b=g.battle
	if id>=Gear.BARE:
		var word="没有法宝时，佩剑的绝式是「霜开一线」。" if b else "绝式是消耗气的大招。"
		return ["绝式",word,"单放用一件法宝，齐鸣用全部法宝。",energy(b)]
	var info="点「单放」只用这一招。满气可齐鸣。"
	if b and not b.kit.level[id]:info="收下后可单放，满气时也会参加齐鸣。"
	elif g.easy:info="简易模式自动出招，也能点「单放」。"
	elif not g.touch:info="按 E 单放领招法宝的绝式，按空格齐鸣。"
	var effect=Gear.RELEASE[id]
	var now=energy(b)
	if field(g)=="inventory":
		effect="每件法宝都有一招绝式。"
		if id==11:effect="旋风碰到妖王才能断招。离得远就提前放。"
		if id==31:effect="玄武盾在身前架起，靠近妖王再断招。"
	elif b and field(g)=="" and b.ultimate>0. and id==b.ultimate_id:
		info="此时可瞬步，打完这轮才能再放绝式。"
		var slot=b.chain_index+1
		if b.volley.size()>1:
			now="第 %d / %d 式　·　"%[slot,b.volley.size()]
			now+="下式「"+Gear.ACT[b.volley[slot]]+"」" if slot<b.volley.size() else "最后一式"
	return ["绝式 · "+Gear.ACT[id],effect,info,now]

static func item(g,id:int)->Array:
	var b=g.battle
	var k=b.kit
	var tier=k.level[id]
	var group=Gear.Sets.of(id)
	var line="同组　"+Gear.Sets.NAMES[group]+"　·　%d / 3"%k.links(id)
	if field(g)=="treasure":
		var extra=Links.gains(k,id)
		if extra:
			var names=PackedStringArray()
			for n in extra:names.append(Links.TITLES[n])
			line="可触发相生　"+"、".join(names)
		elif tier==0 and k.links(id)>0:line="收下可合招　"+Gear.Sets.NAMES[group]
	elif k.focus==id:line="当前领招　·　"+line
	var level=Gear.GRADES[tier] if tier else "尚未获得"
	return [Gear.NAMES[id]+" · "+level,Gear.USE[id]+"。","绝式「"+Gear.ACT[id]+"」　·　"+Gear.ROLES[id],line]

static func reaction(g,i:int)->Array:
	var k=g.battle.kit
	var status=g.battle.weave.guidance(g.battle,i)
	return ["相生 · "+Links.TITLES[i],Links.ingredients(k,i)+"　·　间隔 %.1f 秒"%Links.GAPS[i],Links.HINT[i]+"。",status]

# The first two lines teach, the last line gives current values or a next action.
static func read(g,term:String,value:int=-1)->Array:
	var b=g.battle
	var k=b.kit if b else null
	var t=g.touch
	var id=relic_id(g,value)
	var topic=ALIASES.get(term,term)
	match topic:
		"宝图":return item(g,value)
		"合招":return joint(g,id)
		"绝式":return art(g,id)
		"领招":
			var how="在万宝录选一件法宝，点「设为领招」。" if t else "在万宝录点「设为领招」。战斗中用 Tab 或滚轮切换。"
			var rule="齐鸣时它先出手，同组有两件就能自动合招。"
			return ["领招",rule,how,leader(k)+"　·　其余法宝照常出招" if k and k.focus>=0 else leader(k)]
		"齐鸣":
			var line="简易模式下，满气后遇敌自动齐鸣。" if g.easy else "蓄满 100 气后，点右侧齐鸣。" if t else "蓄满 100 气后，按空格或点右键。"
			var status=energy(b)
			if k and k.picked:status="%d / 100 气　·　%s起手　·　共 %d 式"%[floori(b.energy),Gear.SHORT[k.highlighted],k.order().size()]
			if b and b.breach_live and g.easy:status="妖王露出破绽，简易模式会留气断招"
			return ["万宝齐鸣","从领招开始，所有法宝轮流放绝式。",line,status]
		"单放":
			var rule="花 %d 气，只放一件法宝的绝式。"%(k.cost if k else 40)
			var move="在万宝录单放，还会把这件法宝设为领招。"
			var now="战斗中按 E 单放领招　·　"+energy(b) if not t else energy(b)
			if field(g)=="inventory" and k and id<Gear.BARE:
				if not k.level[id]:now="尚未获得"+Gear.NAMES[id]
				elif b.ultimate>0.:now="等这轮绝式打完再单放"
				else:now="单放「"+Gear.ACT[id]+"」　·　现有 %d 气"%floori(b.energy)
			return ["单放",rule,move,now]
		"相生":
			if value>=0:return reaction(g,value)
			var line="比如青风扇能卷起葫芦的地火，甩向敌人。"
			return ["相生","招式碰到另一招或特定地形，能打出额外效果。",line,"无需领招　·　在万宝录打开相生谱" if t else "无需领招　·　按 K 查组合与触发条件"]
		"常招":
			var note="每件法宝单独算冷却。"
			if k and id<Gear.BARE and k.level[id]:note="%s　·　间隔 %.2f 秒"%[Gear.NAMES[id],b.relic_period(id)]
			return ["常招","常招是法宝的普通攻击，自动释放，不耗气。","升到四阶，常招冷却缩短 20%。",note]
		"蓄气":return ["蓄气","攒满 100 气就能齐鸣。","出招和斩妖都能攒气，反斩回 18 气。",energy(b)]
		"法宝":
			var status="本局已有 %d / %d 种"%[k.picked.size(),Gear.BARE] if k else "共 %d 种法宝，分为 %d 组"%[Gear.BARE,Gear.Sets.SETS.size()]
			return ["法宝 · 万宝录","法宝自动攻击，每件还有一招绝式。","点「万宝录」查同组法宝，也能换领招。" if t else "按 I 打开万宝录，选中法宝查看同组搭配。",status]
		"宝匣":
			return ["宝匣","斩妖掉宝匣，三选一。选重复的就升阶。","点「稍后再选」可保留当前选项。",stock(k) if t else "按 B 开匣　·　"+stock(k) if k else "按 B 开匣　·　按 I 查法宝"]
		"金匣":return ["金匣","金匣一次升两阶，最高五阶。","只升一阶就补 1 粒灵砂，指定升阶也算。",stock(k)]
		"灵砂":return ["灵砂","开匣时，花 1 粒换一批，花 2 粒指定升阶。","每 4 级得 1 粒，驿台也有灵砂。",stock(k)]
		"查缺件":
			return ["查缺件","点相生谱中的招式，看还缺哪件法宝。","斜线两边的法宝任选一件。点名字查看详情。","点卷一、卷二翻页" if t else "按 K 看相生谱　·　左右键翻卷"]
		"寻宝":
			var status=search_line(b,value)
			if not b or k.seek_id<0 and k.seek_chapter<b.chapter:
				status="在万宝录选好法宝，点「寻宝」" if t else "按 I 打开万宝录，选好法宝后按 F"
			return ["寻宝","每关可免费选一件未获得的法宝，最迟第二个新匣就有。","换一批会保留它，选别的或指定升阶会放弃它。",status]
		"换一批":
			var detail=stock(k)
			if k and k.reserve and not k.can_refresh():
				detail="灵砂不足　·　"+detail if k.dust<Gear.REFRESH_COST else "没有其他可选法宝"
			return ["换一批","花 %d 粒灵砂，换掉匣里的法宝。"%Gear.REFRESH_COST,"寻到的法宝留在原位，只换另外两件。" if k and k.seek_ready() else "不消耗宝匣，换完不能反悔。",detail]
		"指定升阶":
			var now=stock(k)
			if k and k.boxes and not k.ready_to_refine():now="灵砂不足　·　"+now if k.dust<Gear.REFINE_COST else "要先有一件未满五阶的法宝"
			var lost="确认后会放弃这次寻到的"+Gear.NAMES[k.seek_id]+"。" if k and k.seek_ready() else "不必等这件法宝出现在匣里。"
			return ["指定升阶","花 1 个宝匣和 %d 粒灵砂，给已有法宝升阶。"%Gear.REFINE_COST,lost,now]
		"升阶":
			var now="金匣一次可升两阶，最高五阶"
			if k and id<Gear.BARE:
				now=Gear.NAMES[id]+"　·　"+Gear.GRADES[k.level[id]]
				if k.boxes and k.level[id]<Gear.MAX_TIER:now+="　·　本匣可到"+Gear.GRADES[k.next_tier(id)]
			return ["升阶","再选同一件法宝就能升阶，常招更强。","也能花灵砂指定升阶。",now]
		"五阶":
			return ["五阶","比四阶多 30% 伤害。每四次常招可多合招一次。","同组要有两件，额外合招不用领招。","同组额外合招的冷却是 3 秒"]
		"兵招":
			var form=value if value>=0 else b.form if b else 0
			var name=Gear.FORM_TITLES[form]
			var how="点左上角换招，选「随势」自动换招。" if t else "Q 换招，1 到 4 固定招式，0 自动换招。"
			var out="自动攻击，连打三下，第三下是重招"
			if b:
				var active=form if form else b.actual_form
				out="%s　·　索敌 %.1f 丈　·　常招 %.2f 秒"%[Gear.FORM_TITLES[active],b.target_range(active),b.interval(active)]
			return ["兵招 · "+name,FORM_USE[form],how,out]
		"瞬步":
			var status="瞬步时短暂避伤　·　遇到石柱会停下"
			if b:status="冷却 %.2f 秒　·　"%(b.max_dash)+("再踏可用" if b.follow_step>.0 and b.dash_cd<=.0 else "已就绪" if b.dash_cd<=.0 else "剩 %.1f 秒"%b.dash_cd)
			return ["瞬步",cast_key(g)+"朝移动方向闪避。站着时沿上次的方向闪。","快被打中时闪避可反斩，遇到石柱会停下。",status]
		"反斩":
			return ["反斩","红线或圆印快填满时，"+cast_key(g)+"。","躲过这一下，落地时会自动回身反击。","反斩回 18 气　·　本局 %d 次"%b.ripostes if b else "反斩回 18 气　·　瞬步太早只会闪避"]
		"借势":
			var note="落地后 %.1f 秒内可用，冷却 %.1f 秒"%[Current.HOLD,Current.RECOVER]
			var line="瞬步穿过水面、林地或桥面，能沿路回斩。"
			var name="借势 · 回锋"
			if b:
				var cut=b.terrain_cut
				if cut.ready:
					name+=" · "+Current.TITLES[cut.ready]
					note=ZONE_USE[cut.ready]
				elif cut.cool>0.:note="回锋冷却中　·　还剩 %.1f 秒"%cut.cool
			var how="简易模式自动回锋，不耗气。" if g.easy else "点「单放」回锋。气够时也会放出绝式。" if t else "落地按 E 回锋，不耗气。气够时会同时放绝式。"
			return [name,line,how,note]
		"破阵":
			return ["破阵","被夹击时，等「破阵」亮起再瞬步。","反斩会打断围攻，飞剑会追击剩下的敌人。","每破 %d 阵得 1 粒灵砂"%Pack.PAY+("　·　本局 %d 阵"%b.pack.counters if b else "")]
		"断招":
			var input="简易模式会自动单放绝式，也可手动反斩。" if g.easy else "单放绝式打出重击，或用瞬步反斩。"
			return ["断招","妖王露出破绽时，可以打断攻击。",input,"近身打中两次重招也能断招，但不能追剑"]
		"追剑":
			var input="简易模式会自动追剑。" if g.easy else "破绽消失前点右侧追剑。" if t else "破绽消失前按空格或点右键。"
			return ["追剑","用反斩或单放绝式断招后，能再补一剑。",input,"每次断招限一剑　·　追剑回 18 气"]
		"连斩":
			var note="连斩越多，撼天鼓鼓点越密"
			if b:note="当前 %d 斩　·　本局最高 %d 斩"%[b.chain,b.max_chain]
			return ["连斩","每斩一只妖，连斩加一，墨条回满。","约两秒没斩妖，或是掉血了，就会断连。",note]
		"修为":
			return ["修为","斩妖得修为，青条满了自动升一级。","升级能提高所有招式的伤害，等级到了自动破境。","第 %d 级　·　再得 %d 修为升级"%[k.grade,k.need-k.xp] if k else "每四级得一粒灵砂"]
		"境界":
			if value>=0:
				var now="第 %d 级生效"%Gear.THRESHOLDS[value]
				if k and k.rank>value:now+="　·　已习得"
				return ["境界 · "+Gear.REALMS[value],Gear.GIFTS[value]+"。","破境自动学会，原有招式保留。",now]
			var note="混元以后，每升 6 级再进一重"
			if k:note=k.realm_title+"　·　"+k.advance_text()
			return ["境界","等级到了自动破境，学会一门新本领。","破境时气回满，1 秒内免伤。",note]
		"心法":
			if value>=0 and k:
				var entry=Gear.INSIGHTS[value]
				var learned=k.learned.count(value)
				var times=entry[4]
				var tip="最多选两次，效果叠加。" if times>1 else "只能选一次，整局有效。"
				var now="已领悟 %d / %d 重"%[learned,times]
				if g.page=="upgrade":now+="　·　收下可达 %d 重"%(learned+1)
				return ["心法 · "+entry[0],entry[1],tip,now]
			var note="从 4 级开始，每升 5 级可选一次"
			if k:note="已学 %d 重　·　还可领悟 %d 次"%[k.learned.size(),k.pending]
			return ["心法","心法整局有效，有些能选两次。","点「心法」选择，也能留到暂停时再选。" if t else "按 H 选心法。没选的次数会保留。",note]
		"神通":
			if value>=0 and k:
				var gift=Gear.BOONS[value]
				var time="已习得，余下各关都能用" if value in k.boons else "选择后进入下一关，回复 18 点气血"
				return ["神通 · "+gift[0],gift[1],"前五关过关后，各选一门神通。",time]
			return ["神通","前五关打败守关王后，三选一。","选过的神通一直有效。","可在战绩中回看　·　已习得 %d 门"%k.boons.size() if k else "选好神通进入下一关，回复 18 点气血"]
		"气血":
			return ["气血","红条代表气血，归零就会倒下。","受伤后找灵芝，或完成试炼回血。","气血 %d / %d　·　点血条可查属性"%[ceili(b.hp),b.max_hp] if b else "有「涅槃」时可重生一次"]
		"气血上限加成":
			return ["气血上限","从 4 级起，每 4 级上限加 4，最高 200。","同时只回复新加的 4 点气血。","初始 100　·　成长 +%d　·　上限 %d"%[b.max_hp-100,b.max_hp] if b else "初始 100 点　·　每四级另得一粒灵砂"]
		"护体挡伤":
			return ["护体挡伤","灵宝、灵泉和金身替你挡下的攻击次数。","用瞬步或绝式躲开的攻击不算。","本局挡伤 %d 次"%b.blocks[2] if b else "在战绩中查看"]
		"护体":
			return ["护体","血条旁的金色菱形能挡一次伤，最多存两个。","施展绝式或瞬步时也能短暂避伤。","护体 %d 层　·　灵泉护体 %d 次"%[b.protections,int(b.byway.reserve_hit)] if b else "灵泉护体另计，仅当关有效"]
		"灵芝":
			return ["灵芝","斩妖偶尔掉灵芝，走近就能捡。","满血时不会捡走灵芝。","回复 %d 点　·　约 %d 秒后消失"%[int(Foes.HERB_HEAL),int(Foes.HERB_LIFE)]]
		"地标":
			if b and value>0:
				var status="此地已探明，本局不能重复领取" if value in k.visits else "点地名指路　·　靠近后自动领取"
				var relic="有机会收下"+Gear.NAMES[Gear.TREASURES[value]] if value in [1,3,5,7] else "另有机会强化一件法宝"
				return ["地标 · "+b.world.names[value],b.world.GIFTS[value],relic,status]
			return ["地标","点地名指路。到达后拿法宝和加成。","每到一处新地标，守关王提前 2 秒出现。","全程七处，每处一次　·　已到 %d 处"%k.visits.size() if k else "全程七处，各有不同的加成，每处只领一次"]
		"驿台":
			return ["驿台","地图外圈有灵砂，点金色砂粒指路。","走近自动拾取，每处只能领一次。","每处 %d 粒　·　可用于换一批或指定升阶"%Ridge.SAND_VALUE]
		"战帖":
			return ["战帖","在金圈内斩三将，并借势或反斩一次。","顺序不限。完成后优先给领招同组的法宝。","与灵泉二选一　·　本关下两次回锋更强"]
		"灵泉":
			return ["灵泉","在泉里累计守满 6 秒，受伤扣 1 秒。","守住后回复 16 点气血，本关下两次回锋更强。","与战帖二选一　·　没有金身时，额外挡一次伤"]
		"试炼":
			var now="回复 8 点气血、回满气，还有机会升阶"
			if b and b.trial>=0:
				var i=b.trial
				return ["试炼 · "+b.EVENTS[i],b.EVENT_HELP[i]+"。",now+"。","余 %d 秒　·　错过也能继续"%ceili(b.trial_timer)]
			return ["试炼","在倒计时结束前，完成右上角的目标。",now+"。","错过仍可继续　·　已完成 %d / %d"%[b.optional,b.attempted] if b else "每关有三次机会，错过也能继续"]
		"剑潮":
			return ["剑潮","走进金剑的内圈，触发 %d 秒剑潮。"%int(Tide.LENGTH),"在金色虚线圈内反斩，多 2 秒剑潮和 1 粒灵砂。","本局拔剑 %d 次　·　其中反斩 %d 次"%[b.tide.taken,b.tide.answered] if b else "不耗气　·　错过也能继续"]
		"精英":
			if value in [0,1,2]:return ["精英 · "+Ridge.NAMES[value],Ridge.HINTS[value],"击败后靠近拾取「"+Ridge.TREASURES[value]+"」。",Ridge.POWERS[value]]
			return ["精英","地图外圈有三位守擂精英，可以绕过。","点金印指路，走近后点「挑战」。" if t else "点金印指路，走近后按 F 挑战。","可以绕过　·　出圈撤退　·　打赢后捡灵宝"]
		"灵宝":
			return ["灵宝","打败守擂精英，走近拾取专属灵宝。","捡到就生效，不用设为领招。","地图上点「精英与灵宝」看招式与掉落"]
		"妖王":
			if b and b.patrol_live:return read(g,"巡山王")
			if b and b.boss and b.boss.alive:
				var beast=g.panel.clue_of(b.beast_id(b.boss))
				return ["妖王 · "+b.boss_name,beast,"暴怒时会变招。等破绽出现再断招。","气血 %d / %d　·　已破 %d 关"%[b.boss.hp,b.boss.max_hp,b.victories]]
			return ["守关妖王","打败关底的守关王才能过关。","半血时会暴怒。看准破绽，用反斩断招。","前五关选神通，过第六关后可挑战无尽"]
		"巡山王":
			var status="限时 %d 秒　·　打赢得 %d 粒灵砂"%[int(Patrol.LIMIT),Patrol.REWARD]
			if b and b.patrol_live:
				return ["巡山 · "+b.boss_name,g.panel.clue_of(b.beast_id(b.boss)),"剩 %d 秒　·　时间到就离开，不影响过关"%ceili(Patrol.left(b)),status]
			return ["巡山妖王","巡山王到时就走。关底仍要打守关王。","先躲实线，再躲虚线。边缘亮起时瞬步。",status]
		"妖潮":
			return ["妖潮","时间越久，敌人越快、血越厚、伤害越高。","留意两侧来敌，从空隙穿过，别停在墙边。","第 %d 重　·　%s"%[b.furor,b.wave_name] if b else "暂停、开匣或查阅图鉴时，战斗停止"]
		"飞羽":
			return ["飞羽","敌人射出的羽箭，躲到高墙后就能避开。","看到红线先转向，再从箭雨的空隙穿过。","天罡伞能拦截　·　大乘后重招也能碎羽"]
		"破甲":
			return ["破甲","敌人的护甲能减少远程伤害。","靠近用兵招，或用破甲法宝打碎护甲。","开天斧、破军戟与连山尺同组，可合招"]
		"寒气":
			return ["寒气","先让敌人沾上寒气，再用惊雷印劈中它。","减速不一定会留下寒气。","玄冰镜、霜棘锥、双鱼玦　·　任选其一"]
		"蓄势":
			return ["蓄势","红印标出攻击范围，填满时出招。","先躲实线，再躲虚线。亮边时瞬步。","精英血条变金时有护甲"]
		"重招":
			return ["重招","兵招连打三下，第三下就是重招。","重招伤害更高，冷却也更长。","停手太久后，下一次从第一击算起"]
		"全招增伤":
			var note="每升一级，增伤再加 1.8 个百分点"
			if b:note="当前全招增伤 %.1f%%"%((b.power-1.)*100.)
			return ["全招增伤","升级、学心法都能提高所有招式的伤害。","同组加成和升阶加成另算。",note]
		"受伤减免":
			return ["受伤减免","被打中时，按这个比例少掉气血。","金缕衣直接减伤，不屈要站定 1 秒。","当前减免 %.1f%%"%(100.*b.defense) if b else "护体能完整挡下一次伤害"]
		"招式范围":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 范围","枪看刺多远，剑、掌、符看攻击半径。","第三下是重招，范围更大。","常招 %.1f 丈　·　重招 %.1f 丈"%[b.technique_span(value),b.technique_span(value,true)]]
			return ["招式范围","招式能打多远。学「拂云袖」可以扩大范围。","剑、掌、符看半径，枪看刺出的长度。","属性页左边是普通攻击，右边是重招"]
		"索敌范围":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 索敌","角色会在这个范围内自动找敌人。","敌人走出攻击范围，招式就可能打空。","索敌范围 %.1f 丈"%b.target_range(value)]
			return ["索敌范围","角色会在这个范围内自动找攻击目标。","选「随势」后，会根据敌人的位置自动换招。","固定招式后，按这招的范围找敌人"]
		"出招速度":
			return ["出招速度","速度越高，兵招和法宝常招的冷却越短。","听风诀直接提速，踏云要连续走 1 秒。","属性页和万宝录显示的冷却已算上加成"]
		"移动速度":
			return ["移动速度","走路时，每秒能走多少丈。","跑得更快，瞬步的距离不变。","当前 %.2f 丈 / 秒"%(5.861*k.stat.speed) if k else "方向键或拖动均可走位"]
		"脱险回血":
			var status="尚未获得　·　开局不会自动回血"
			if k and k.stat.heal>0.:status="每秒 %.2f 点　·　%.1f 秒后恢复"%[k.stat.heal,maxf(.0,6.-(b.time-b.wounds_at))]
			return ["脱险回血","学会「生息」或找到回血地标后生效。","连续 6 秒没受伤，就会开始回血。",status]
		"兵招冷却":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 冷却","打完这一招，要等多久才能再出手。","第三下是重招，冷却更长。已算上速度加成。","常招 %.2f 秒　·　重招 %.2f 秒"%[b.interval(value),b.interval(value,true)]]
			return ["兵招冷却","左边是普通攻击的冷却，右边是重招的冷却。","每三下出一次重招，打完才能接下一招。","指向任一行的冷却，查看这招的间隔"]
		"冷却":
			var note="冷却结束后，有合适的目标才会出招"
			if b and field(g)=="treasure" and id in k.reserve:
				note="收下后间隔 %.2f 秒"%offered_period(b,id)
				if k.level[id]>0:note="原先 %.2f 秒　·　"%b.relic_period(id)+note
				return [Gear.NAMES[id]+" · 冷却","卡上显示的是收下这件法宝后的常招冷却。","四阶起冷却缩短 20%，也已算上速度加成。",note]
			if k and id<Gear.BARE and k.level[id]:
				note="%s　·　间隔 %.2f 秒　·　还剩 %.2f 秒"%[Gear.SHORT[id],b.relic_period(id),maxf(.0,b.reloads[id])]
			return ["冷却","两次出招之间，至少要等这么久。","每件法宝单独计算。四阶起常招冷却缩短 20%。",note]
		"难度":
			var current="天劫" if (b.tempest if b else g.tempest) else "常规"
			var desc="本局 "+current+"　·　回到山门才能给新局换难度" if b else "新局 "+current+"　·　读档不改难度"
			if not b and g.milestone:
				desc="续档 "+("天劫" if g.milestone.get("tempest",false) else "常规")+"　·　新局 "+current+"　·　仅影响新局"
			return ["妖潮 · 难度","天劫的侧翼夹击更频繁，精英会结伴。","三分钟后留意双重劫雷。守关王暴怒后多一招。",desc]
		"双重劫雷":
			return ["天劫 · 双重劫雷","三分钟后，部分结伴精英会连续引来两道雷。","雷印亮起就锁定落点。第二道会挡住前路，换方向躲。","打倒精英后雷还会落，沿原路瞬步也可能被劈中"]
		"暂停":
			return ["暂停","暂停后可以查法宝、属性、战绩和妖谱。","在「招式释义」查看合招、绝式与领招。","按 Esc 或 P 暂停　·　再按一次继续"]
		"整理":
			return ["整理法宝","按拾取顺序、伤害或合招分组查看。","合招的伤害算在发起合招的法宝上。","只改显示顺序，不影响领招和齐鸣"]
		"简易":
			return ["简易操作","你负责走位、瞬步和选宝，角色自动放绝式。","角色还会自动回锋，找机会断招和追剑。","可在暂停里换成手动　·　当前"+("简易" if g.easy else "手动")]
		"指引":
			return ["招式与操作","查按键、选宝和合招方法。","打开「招式释义」可按类别查阅。","鼠标停在招式名上也能看说明"]
		"小笺":
			return ["招式释义","想学合招、绝式或领招，点对应的词条。","战斗中还能查当前数值。","返回后，选中的法宝和宝匣里的选项都保留"]
		"妖谱":
			return ["山海妖谱","点见过的妖物，看怎么躲招。","翻页查看小妖、精英和妖王。","已见 %d / %d　·　按 J 可在战斗中查阅"%[g.library.size(),g.panel.BOOK.size()]]
		"妖物":return [g.panel.name_of(value),g.panel.clue_of(value),"拆招　·　"+g.panel.answer_of(value),"已斩 %d 只"%g.library.get(value,0)]
		"地图":
			return ["山河图","点地名或图标，关掉地图后跟着箭头走。","金印标精英，金色砂粒标驿台。","按 M 或 G 查看　·　查看时战斗暂停"]
		"战绩":
			return ["本局战绩","查看伤害占比、斩妖数和绝式次数。","合招的伤害算在发起合招的法宝上。","查阅时战斗暂停"]
	return []
