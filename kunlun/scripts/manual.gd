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
	["修为","境界","心法","神通","气血","血上限成长","护体","灵芝"],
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
	"破境":"境界","领悟":"心法","气血上限":"血上限成长","连击":"连斩","自动断招":"断招",
	"减伤":"受伤减免","增伤":"全招增伤","护甲":"破甲","瞬步剩余":"瞬步","单放消耗":"单放",
	"绝式蓄气":"蓄气","瞬步冷却":"瞬步","巡山":"巡山王","重击":"重招"}
const FORM_USE=["近处挥剑或出掌，遇到远敌换枪符。","向身前横扫，适合斩开一大片近敌。","直刺穿过一列妖，先把敌人引成行。","近身出掌，向四周推开包围你的敌人。","远处落符，引爆目标周围的妖群。"]
const ZONE_USE=["","寒气掠过来路，冻缓命中的敌人。","回锋劈开来路，再分向两侧。","沿来路连爆三处枫火。","回锋引雷，雷光跳向附近的敌人。","宽刃掠过来路，震晕挡路的小妖。","刀锋扫向两侧，震落身边的飞羽。"]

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
	return "当前领招　"+Gear.NAMES[k.focus] if k and k.focus>=0 else "首件法宝会自动领招"

static func energy(b)->String:
	return "蓄气 %d / 100　·　单放 %d 气"%[floori(b.energy),b.kit.cost] if b else "单放 40 气　·　齐鸣 100 气"

static func stock(k)->String:
	return "宝匣 %d 个　·　灵砂 %d 粒"%[k.boxes,k.dust] if k else "开匣时可换一批，也可指定升阶"

static func search_line(b,id:int=-1)->String:
	if not b:return "万宝录里选一件未得法宝，点寻宝"
	var k=b.kit
	if k.seek_ready():return Gear.NAMES[k.seek_id]+"在匣中　·　换批保留，选别的就放弃"
	if id in k.reserve:return "这件法宝已在匣中，可以直接选"
	if k.seek_id>=0:
		var hint="　·　未开新匣前可改寻" if k.seek_left==k.SEEK_SPAN else "　·　下个新匣必出"
		return "寻宝　"+Gear.NAMES[k.seek_id]+hint
	if k.seek_chapter>=b.chapter:return "本关已用过寻宝，下关可再寻"
	return "每关免费寻宝一次，至多开两个新匣就能选到"

static func cast_key(g)->String:
	return "点瞬步" if g.touch else "按空格" if g.easy else "按 Shift"

static func joint(g,id:int)->Array:
	var b=g.battle
	if not b or id>=Gear.BARE:
		return ["合招","收齐同组任意两件，选其中一件领招。","附近有敌时自动合击，三件更快更强。","例　游龙剑匣与掠影刃合出踏影留锋"]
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
	var tip="同组至少两件，设其中一件领招后自动合击。"
	var status="同组　"+"、".join(members+missing)
	if result>=2:
		var preview=result>have
		var active=Gear.Sets.of(k.highlighted)==group
		var rate=b.joint_period(result)
		if preview:tip="收下后同组有 %d 件，选其一领招即可合击。"%result
		elif active:tip="同组两件起，选其一领招，遇敌自动合击。"
		else:tip="已凑齐两件以上，选同组任一件领招。"
		status=("入手后 " if preview else "")+"%d / 3　·　同组增伤 %d%%　·　间隔 %.2f 秒"%[result,roundi((Gear.LINK_FORCE[result]-1.)*100.),rate]
	elif have:
		status="已有"+members[0]+"，再收"+"或".join(missing)
	var detail=Gear.Sets.TIPS[group]+"。"
	if field(g) in ["inventory","attributes"] and have==2:
		detail="补齐"+missing[0]+"，间隔缩至 %.2f 秒，增伤 %d%%。"%[b.joint_period(3),roundi((Gear.LINK_FORCE[3]-1.)*100.)]
	elif field(g)=="inventory" and have==3:
		detail="本组已齐，五阶法宝每四次常招还能尝试合击。"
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
		var word="还没收宝时，佩剑也能放出「霜开一线」。" if b else "每件法宝都有一招消耗蓄气的大招。"
		return ["绝式 · 绝技",word,"可以单独施展，也可攒满百气依次齐鸣。",energy(b)]
	var info="单放这门绝技，或用齐鸣接连放出各件绝技。"
	if b and not b.kit.level[id]:info="收下后可单放这门绝技，也能攒满气齐鸣。"
	elif g.easy:info="简易自动放绝技，也可在万宝录点「单放」。"
	elif not g.touch:info="按 E 单放领招的绝技，空格让法宝齐鸣。"
	var effect=Gear.RELEASE[id]
	var now=energy(b)
	if field(g)=="inventory":
		effect="每件法宝各有一门绝式，耗气发动。"
		if id==11:effect="旋风飞到妖王身边才能断招，远处要提前出手。"
		if id==31:effect="玄武盾先在身前架起。想要断招，先靠近妖王。"
	elif b and field(g)=="" and b.ultimate>0. and id==b.ultimate_id:
		info="出招时仍可瞬步，收招后才能再放绝式。"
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
			line="可添相生　"+"、".join(names)
		elif tier==0 and k.links(id)>0:line="收下可合招　"+Gear.Sets.NAMES[group]
	elif k.focus==id:line="正在领招　·　"+line
	var level=Gear.GRADES[tier] if tier else "尚未收取"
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
			var how="在万宝录点选法宝，再点「设为领招」。" if t else "万宝录可指定，战斗中按 Tab 或滚轮切换。"
			var rule="领招法宝先放绝式，也决定哪组定时合招。"
			return ["领招",rule,how,leader(k)+"　·　其余法宝照常出招" if k and k.focus>=0 else leader(k)]
		"齐鸣":
			var line="简易在满气且有近敌时自动施展。" if g.easy else "蓄满 100 气后，点右侧齐鸣。" if t else "蓄满 100 气后，按空格或点右键。"
			var status=energy(b)
			if k and k.picked:status="%d / 100 气　·　%s起手　·　共 %d 式"%[floori(b.energy),Gear.SHORT[k.highlighted],k.order().size()]
			if b and b.breach_live and g.easy:status="破绽将至，简易会先留气尝试断招"
			return ["万宝齐鸣","从领招开始，全部法宝依次施展绝式。",line,status]
		"单放":
			var rule="用 %d 气立即施展一件法宝的绝式。"%(k.cost if k else 40)
			var move="在万宝录单放，会将选中法宝设为领招。"
			var now="战斗中按 E 单放领招　·　"+energy(b) if not t else energy(b)
			if field(g)=="inventory" and k and id<Gear.BARE:
				if not k.level[id]:now="尚未收取"+Gear.NAMES[id]
				elif b.ultimate>0.:now="正在施展绝式，收招后可单放"
				else:now="单放「"+Gear.ACT[id]+"」　·　现有 %d 气"%floori(b.energy)
			return ["单放",rule,move,now]
		"相生":
			if value>=0:return reaction(g,value)
			var line="风扇卷入葫芦留下的地火，可甩出余焰。"
			return ["相生","备齐法宝，再让招式或地形相遇。",line,"无需领招　·　在万宝录打开相生谱" if t else "无需领招　·　按 K 查组合与触发条件"]
		"常招":
			var note="敌人进入范围后，法宝按各自的冷却出招。"
			if k and id<Gear.BARE and k.level[id]:note="%s　·　间隔 %.2f 秒"%[Gear.NAMES[id],b.relic_period(id)]
			return ["常招","法宝收下就参战，各自运转，无需蓄气。","升到四阶，常招冷却缩短两成。",note]
		"蓄气":return ["蓄气","金条蓄满 100 气，就能发动万宝齐鸣。","出招、斩妖能蓄气，反斩回 18 气。",energy(b)]
		"法宝":
			var status="本局收了 %d / %d 种"%[k.picked.size(),Gear.BARE] if k else "共 %d 种法宝，分为 %d 组"%[Gear.BARE,Gear.Sets.SETS.size()]
			return ["法宝 · 万宝录","收下的法宝都会自动出招，各有一门绝式。","点万宝录，查看同组伙伴、升阶和领招。" if t else "按 I 打开万宝录，选中一件看同组伙伴。",status]
		"宝匣":
			return ["宝匣","斩妖掉落，打开后选一件新宝或升阶。","可以稍后再选，候选法宝不会重抽。",stock(k) if t else "按 B 开匣　·　"+stock(k) if k else "按 B 开匣　·　按 I 查法宝"]
		"金匣":return ["金匣","这类宝匣一次可升两阶，最高五阶。","只能升一阶时，补一粒灵砂。指定升阶也算。",stock(k)]
		"灵砂":return ["灵砂","开匣时可花灵砂换一批，或指定升阶。","每四级得一粒，外圈驿台也有灵砂。",stock(k)]
		"查缺件":
			return ["查缺件","打开相生谱，点一组招式可查看所缺法宝。","斜线隔开的法宝任选一件，点名字可单独查看。","点卷一、卷二翻页" if t else "按 K 看相生谱　·　左右键翻卷"]
		"寻宝":
			return ["寻宝","万宝录里指定一件未得法宝，每关一次。","最多两个新匣。寻得后换批保留，另选才放弃。",search_line(b,value)]
		"换一批":
			var detail=stock(k)
			if k and k.reserve and not k.can_refresh():
				detail="灵砂不足　·　"+detail if k.dust<Gear.REFRESH_COST else "没有其他可选法宝"
			return ["换一批","花 %d 粒灵砂重抽本匣的候选。"%Gear.REFRESH_COST,"已寻得的法宝留在原位，只换其余候选。" if k and k.seek_ready() else "不消耗宝匣，原来这一批会被换掉。",detail]
		"指定升阶":
			var now=stock(k)
			if k and k.boxes and not k.ready_to_refine():now="灵砂不足　·　"+now if k.dust<Gear.REFINE_COST else "需先收一件还没满阶的法宝"
			var lost="确认会放弃寻得的"+Gear.NAMES[k.seek_id]+"。" if k and k.seek_ready() else "不用等它再出现。点选目标后确认才扣。"
			return ["指定升阶","花本匣和 %d 粒灵砂，升一件已有法宝。"%Gear.REFINE_COST,lost,now]
		"升阶":
			var now="金匣一次可升两阶，最高五阶"
			if k and id<Gear.BARE:
				now=Gear.NAMES[id]+"　·　"+Gear.GRADES[k.level[id]]
				if k.boxes and k.level[id]<Gear.MAX_TIER:now+="　·　本匣可到"+Gear.GRADES[k.next_tier(id)]
			return ["升阶","再收同一件法宝就能升阶，常招也会变强。","开匣时可用灵砂指定已有法宝。",now]
		"五阶":
			return ["五阶","比四阶增伤三成。每四次常招尝试合击。","同组仍要有两件，这一击无需领招。","同组额外合击之间至少相隔 3 秒"]
		"兵招":
			var form=value if value>=0 else b.form if b else 0
			var name=Gear.FORM_TITLES[form]
			var how="点左上角印章换招，可切回随势变招。" if t else "按 Q 切换，1 至 4 固定招式，0 恢复随势。"
			var out="兵招自动出手，每第三击是重招"
			if b:
				var active=form if form else b.actual_form
				out="%s　·　索敌 %.1f 丈　·　常招 %.2f 秒"%[Gear.FORM_TITLES[active],b.target_range(active),b.interval(active)]
			return ["兵招 · "+name,FORM_USE[form],how,out]
		"瞬步":
			var status="瞬步时短暂避伤　·　遇到石柱会停下"
			if b:status="冷却 %.2f 秒　·　"%(b.max_dash)+("再踏可用" if b.follow_step>.0 and b.dash_cd<=.0 else "已就绪" if b.dash_cd<=.0 else "剩 %.1f 秒"%b.dash_cd)
			return ["瞬步",cast_key(g)+"向移动方向闪出，站定时沿上次方向。","红光将至时再闪，可反斩。石柱会拦路。",status]
		"反斩":
			return ["反斩","等红线或圆印快要命中你时，"+cast_key(g)+"。","擦过险招，落地后自动回身斩敌。","反斩回 18 气　·　已发 %d 次"%b.ripostes if b else "反斩回 18 气　·　瞬步太早只会闪避"]
		"借势":
			var note="获势后 %.1f 秒内可用，回锋冷却 %.1f 秒"%[Current.HOLD,Current.RECOVER]
			var line="瞬步掠过水面、林间或桥面，可借势回斩。"
			var name="借势 · 回锋"
			if b:
				var cut=b.terrain_cut
				if cut.ready:
					name+=" · "+Current.TITLES[cut.ready]
					note=ZONE_USE[cut.ready]
				elif cut.cool>0.:note="回锋冷却中　·　还剩 %.1f 秒"%cut.cool
			var how="简易会自动回锋，不耗气。" if g.easy else "点单放回锋，气足时也会放绝式。" if t else "落地按 E 免气回锋，气足时也会单放绝式。"
			return [name,line,how,note]
		"破阵":
			return ["破阵","猎阵夹击时，等「破阵」亮起再瞬步。","反斩会打断这队妖物，飞剑追击余敌。","每破 %d 阵得 1 灵砂"%Pack.PAY+("　·　本局 %d 阵"%b.pack.counters if b else "")]
		"断招":
			var input="简易会伺机单放，也可亲自瞬步反斩。" if g.easy else "单放绝式重击命中，或迎招瞬步反斩。"
			return ["断招","妖王露出破绽时，可截断这一招。",input,"近身两次兵器重击也可打断，但不能追剑"]
		"追剑":
			var input="简易会自动追剑。" if g.easy else "破绽消失前点右侧追剑。" if t else "破绽消失前按空格或点右键。"
			return ["追剑","用反斩或单放打断妖王，立刻补一剑。",input,"每次断招限一剑　·　追剑回 18 气"]
		"连斩":
			var note="连斩越多，撼天鼓鼓点越密"
			if b:note="当前 %d 斩　·　本局最高 %d 斩"%[b.chain,b.max_chain]
			return ["连斩","接连斩妖能续上连斩，数字下的墨痕会缩短。","约两秒没再斩妖或受了伤，连斩中断。",note]
		"修为":
			return ["修为","斩妖得修为，青条满了自动升一级。","每级给全招增伤，达到境界等级自动破境。","第 %d 级　·　再得 %d 修为升级"%[k.grade,k.need-k.xp] if k else "每四级得一粒灵砂"]
		"境界":
			if value>=0:
				var now="第 %d 级生效"%Gear.THRESHOLDS[value]
				if k and k.rank>value:now+="　·　已习得"
				return ["境界 · "+Gear.REALMS[value],Gear.GIFTS[value]+"。","修为达到这一境时自动习得，旧招保留。",now]
			var note="从炼气到混元，混元后每六级再破一重"
			if k:note=k.realm_title+"　·　"+k.advance_text()
			return ["境界","等级达标便自动破境，每一境添一门本领。","破境时补满气，护身一秒。",note]
		"心法":
			if value>=0 and k:
				var entry=Gear.INSIGHTS[value]
				var learned=k.learned.count(value)
				var times=entry[4]
				var tip="每重都加上这份效果，本局最多两重。" if times>1 else "领悟后整局生效，同局只能选一次。"
				var now="已领悟 %d / %d 重"%[learned,times]
				if g.page=="upgrade":now+="　·　收下可达 %d 重"%(learned+1)
				return ["心法 · "+entry[0],entry[1],tip,now]
			var note="从第 4 级起，每升五级可领悟一次"
			if k:note="已学 %d 重　·　还可领悟 %d 次"%[k.learned.size(),k.pending]
			return ["心法","选一门，整局生效。有些选两次还能再强。","点心法领取，可留到暂停时再选。" if t else "按 H 领取。不急着选，心法会替你留着。",note]
		"神通":
			if value>=0 and k:
				var gift=Gear.BOONS[value]
				var time="已习得，余下各关都能用" if value in k.boons else "选择后进入下一关，回复 18 点气血"
				return ["神通 · "+gift[0],gift[1],"每过一关选一门神通，前五关各一次。",time]
			return ["神通","前五关击败守关妖王后，三选一。","带往后面的战斗，已选的神通仍然生效。","可在战绩中回看　·　已习得 %d 门"%k.boons.size() if k else "选好神通进入下一关，回复 18 点气血"]
		"气血":
			return ["气血","红条是气血，降到零就会倒下。","受伤后找灵芝，或完成试炼回血。","气血 %d / %d　·　点血条可查属性"%[ceili(b.hp),b.max_hp] if b else "有「涅槃」时可重生一次"]
		"血上限成长":
			return ["气血上限","每到四的倍数级，气血上限加 4，至多 200。","同时补上这 4 点，之前的伤仍在。","初始 100　·　成长 +%d　·　上限 %d"%[b.max_hp-100,b.max_hp] if b else "初始 100 点　·　每四级另得一粒灵砂"]
		"护体挡伤":
			return ["护体挡伤","记下灵宝、灵泉和金身替你挡下的攻击。","瞬步、绝式等招式避开的伤害另计。","本局挡伤 %d 次"%b.blocks[2] if b else "在战绩中查看"]
		"护体":
			return ["护体","金色菱纹每枚替你挡一次伤，最多存两枚。","施展绝式或瞬步时也能短暂避伤。","护体 %d 层　·　灵泉护体 %d 次"%[b.protections,int(b.byway.reserve_hit)] if b else "灵泉护体另计，仅当关有效"]
		"灵芝":
			return ["灵芝","妖物偶尔掉落灵芝，受伤后靠近拾取。","气血已满时，先留在原地。","回复 %d 点　·　约 %d 秒后消失"%[int(Foes.HERB_HEAL),int(Foes.HERB_LIFE)]]
		"地标":
			if b and value>0:
				var status="此地已探明，本局不能重复领取" if value in k.visits else "点地名指路　·　靠近后自动领取"
				var relic="有机会收下"+Gear.NAMES[Gear.TREASURES[value]] if value in [1,3,5,7] else "另有机会强化一件法宝"
				return ["地标 · "+b.world.names[value],b.world.GIFTS[value],relic,status]
			return ["地标","点地图上的地名指路，到达后收宝并得加成。","妖王未出场时，每访一处让守关王早到两秒。","全程七处，每处一次　·　已到 %d 处"%k.visits.size() if k else "全程七处，各有不同的加成，每处只领一次"]
		"驿台":
			return ["驿台","地图外圈有灵砂，点金色砂粒指路。","抵达驿台自动拾取，每处只能领一次。","每处 %d 粒　·　可用于换一批或指定升阶"%Ridge.SAND_VALUE]
		"战帖":
			return ["战帖","在金圈里斩三将，再借势或反斩一次。","这两件事顺序不限，事成补领招同组宝物。","与灵泉二选一　·　强化本关两次回锋"]
		"灵泉":
			return ["灵泉","进入泉中累计守六秒，受伤退一秒。","事成回血 16，强化本关两次回锋。","与战帖二选一　·　无金身时另护体一次"]
		"试炼":
			var now="完成后回复 8 点气血、补满气，还有机会炼宝"
			if b and b.trial>=0:
				var i=b.trial
				return ["试炼 · "+b.EVENTS[i],b.EVENT_HELP[i]+"。",now+"。","余 %d 秒　·　错过也能继续"%ceili(b.trial_timer)]
			return ["试炼","各关限时出现，照右上角提示行事。",now+"。","错过仍可继续　·　已完成 %d / %d"%[b.optional,b.attempted] if b else "每关有三次机会，错过也能继续"]
		"剑潮":
			return ["剑潮","金剑出现时，靠近内圈引出 %d 秒剑潮。"%int(Tide.LENGTH),"在金色虚圈内反斩拔剑，多两秒、得一灵砂。","本局拔剑 %d 次　·　其中反斩 %d 次"%[b.tide.taken,b.tide.answered] if b else "不消耗蓄气　·　错过仍能继续赶路"]
		"精英":
			if value in [0,1,2]:return ["精英 · "+Ridge.NAMES[value],Ridge.HINTS[value],"击败后靠近拾取「"+Ridge.TREASURES[value]+"」。",Ridge.POWERS[value]]
			return ["精英","妖潮里有精英，地图外圈另有三位可挑战。","点金印指路，靠近再点挑战。" if t else "点金印指路，到了跟前按 F 挑战。","可绕行　·　离开金圈撤退　·　获胜拾灵宝"]
		"灵宝":
			return ["灵宝","击败地图外圈的精英，靠近拾取专属宝物。","收下就生效，无需领招，也不占法宝名额。","地图上点「精英与灵宝」看招式与掉落"]
		"妖王":
			if b and b.patrol_live:return read(g,"巡山王")
			if b and b.boss and b.boss.alive:
				var beast=g.panel.clue_of(b.beast_id(b.boss))
				return ["妖王 · "+b.boss_name,beast,"暴怒时会变招。等破绽出现再断招。","气血 %d / %d　·　已破 %d 关"%[b.boss.hp,b.boss.max_hp,b.victories]]
			return ["守关妖王","守到每关末尾，打倒妖王才能过关。","气血降到一半时暴怒。看准破绽，反斩断招。","前五关收神通，过第六关可续闯无尽"]
		"巡山王":
			var status="限时 %d 秒　·　胜得 %d 灵砂"%[int(Patrol.LIMIT),Patrol.REWARD]
			if b and b.patrol_live:
				return ["巡山 · "+b.boss_name,g.panel.clue_of(b.beast_id(b.boss)),"剩 %d 秒　·　逾时退去，不计过关"%ceili(Patrol.left(b)),status]
			return ["巡山妖王","限时交手，时辰一到便退去。仍需打守关王。","地纹实线先落，虚线随后，亮边时瞬步。",status]
		"妖潮":
			return ["妖潮","战斗越久，敌人越快、越能扛，也更伤人。","留意左右两翼，沿着空隙走，别贴墙停。","第 %d 重　·　%s"%[b.furor,b.wave_name] if b else "暂停、开匣和查阅卷册时，妖潮不会推进"]
		"飞羽":
			return ["飞羽","敌人远射的羽箭，遇到挡路的高墙就会断。","见到红线先转向，再从羽箭间的空隙穿过。","天罡伞能拦截　·　大乘后重招也能碎羽"]
		"破甲":
			return ["破甲","有甲的敌人会挡下部分远处打来的招式。","靠近使出兵招，或用破甲法宝破开甲片。","开天斧、破军戟与连山尺同组，可合招"]
		"寒气":
			return ["寒气","寒气能使冰系招式和雷印相生。","只让妖物慢下来，未必能留下寒气。","玄冰镜、霜棘锥、双鱼玦　·　任选其一"]
		"蓄势":
			return ["蓄势","朱红地印是敌招的落点，印满后才出手。","巡山王地纹实线先落，虚线随后。亮边时闪。","金色血条提示精英起手有护甲"]
		"重招":
			return ["重招","兵招连续打出三击，第三击就是重招。","这一下更重，收招到下一击的时间也更长。","停手太久后，下一次从第一击算起"]
		"全招增伤":
			var note="每升一级，增伤再加 1.8 个百分点"
			if b:note="当前全招增伤 %.1f%%"%((b.power-1.)*100.)
			return ["全招增伤","加强出手的威力，升级和心法都能提高。","同组增伤和法宝阶数另算。",note]
		"受伤减免":
			return ["受伤减免","敌招命中时先减去这一部分伤害。","金缕衣提高减免，不屈需站定一秒。","当前减免 %.1f%%"%(100.*b.defense) if b else "护体能完整挡下一次伤害"]
		"招式范围":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 范围","枪看刺出的长度，剑、掌、符看半径。","第三击是重招，能打得更远。","常招 %.1f 丈　·　重招 %.1f 丈"%[b.technique_span(value),b.technique_span(value,true)]]
			return ["招式范围","这一招能扫到多远。学拂云袖可扩大范围。","剑、掌、符看半径，枪看刺出的长度。","人物属性中的两列数值分别对应常招、重招"]
		"索敌范围":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 索敌","兵招会在这段距离内寻找目标。","命中还要看招式的走向和敌人的位置。","索敌范围 %.1f 丈"%b.target_range(value)]
			return ["索敌范围","兵招会在这段距离内寻找能打到的敌人。","切为随势时，会按敌人的远近、阵形换招。","固定某一招时，索敌范围也随之改变"]
		"出招速度":
			return ["出招速度","速度越高，兵招和法宝常招等得越短。","听风诀直接提速，踏云需连续走一秒。","人物属性与万宝录的冷却已经计入加成"]
		"移动速度":
			return ["移动速度","正常走位时，每秒能走多远。","加快走位不会延长瞬步。","当前 %.2f 丈 / 秒"%(5.861*k.stat.speed) if k else "方向键或拖动均可走位"]
		"脱险回血":
			var status="尚未习得　·　起初不会自动回血"
			if k and k.stat.heal>0.:status="每秒 %.2f 点　·　%.1f 秒后恢复"%[k.stat.heal,maxf(.0,6.-(b.time-b.wounds_at))]
			return ["脱险回血","学「生息」或找到相应地标后生效。","连续六秒不受伤后，慢慢回复气血。",status]
		"兵招冷却":
			if b and value in [1,2,3,4]:
				return [Gear.FORM_TITLES[value]+" · 冷却","这一招打出后，到下次出手要等多久。","第三击是重招，收招更慢。出招速度已计入。","常招 %.2f 秒　·　重招 %.2f 秒"%[b.interval(value),b.interval(value,true)]]
			return ["兵招冷却","每行左边是常招冷却，右边是重招冷却。","第三击是重招，收招后才能再次出手。","指向任一行的冷却，查看这招的间隔"]
		"冷却":
			var note="冷却结束时若无合适目标，会等待出手机会"
			if b and field(g)=="treasure" and id in k.reserve:
				note="收下后间隔 %.2f 秒"%offered_period(b,id)
				if k.level[id]>0:note="原先 %.2f 秒　·　"%b.relic_period(id)+note
				return [Gear.NAMES[id]+" · 冷却","卡上是收下这件法宝后，两次常招之间的间隔。","四阶起冷却缩短两成。已有的出招加成也算在内。",note]
			if k and id<Gear.BARE and k.level[id]:
				note="%s　·　间隔 %.2f 秒　·　余 %.2f 秒"%[Gear.SHORT[id],b.relic_period(id),maxf(.0,b.reloads[id])]
			return ["冷却","一次出招后，到下次可以出手的时间。","每件法宝单独计算。四阶起常招缩短两成。",note]
		"难度":
			var current="天劫" if (b.tempest if b else g.tempest) else "常规"
			var desc="本局 "+current+"　·　仅能在山门为新局选难度" if b else "新局 "+current+"　·　续档沿用原难度"
			if not b and g.milestone:
				desc="续档 "+("天劫" if g.milestone.get("tempest",false) else "常规")+"　·　新局 "+current+"　·　仅影响新局"
			return ["妖潮 · 难度","天劫中，侧翼袭击更频繁，精英会结伴。","三分钟后防双重劫雷。守关王暴怒后多借一招。",desc]
		"双重劫雷":
			return ["天劫 · 双重劫雷","三分钟后，部分结伴精英会接连引下两道雷。","雷印一亮，落点就锁定。第二道截前路，换向躲。","斩将不消雷　·　沿原路瞬步仍可能中招"]
		"暂停":
			return ["暂停","歇一歇，查阅法宝、属性、战绩和妖谱。","在「招式释义」查看合招、绝式与领招。","按 Esc 或 P 暂停　·　再按一次继续"]
		"整理":
			return ["整理法宝","按拾取顺序、伤害或合招分组查看。","合招伤害归入发动合招的法宝。","只改变排列，领招和齐鸣的顺序保留"]
		"简易":
			return ["简易操作","你来走位、瞬步和选宝，满气自动施展绝式。","借势回锋、断招与断招后的追剑也会代劳。","可在暂停里换成手动　·　当前"+("简易" if g.easy else "手动")]
		"指引":
			return ["招式与操作","想知道合招、领招、绝式怎么用？","打开「招式释义」可按类别查阅。","鼠标放在招式名上，稍候也能看说明"]
		"小笺":
			return ["招式释义","随时查合招、绝式、领招等用法。","打开后点选词条，查看本局的招式与数值。","退回原页时，已选的法宝和候选都还在"]
		"妖谱":
			return ["山海妖谱","见过的妖物会记进谱里，点名字看拆招。","两边翻卷可查看山野、凶兽和妖王。","已见 %d / %d　·　按 J 可在战斗中查阅"%[g.library.size(),g.panel.BOOK.size()]]
		"妖物":return [g.panel.name_of(value),g.panel.clue_of(value),"拆招　·　"+g.panel.answer_of(value),"已斩 %d 只"%g.library.get(value,0)]
		"地图":
			return ["山河图","点地名或图标指路，关图后可跟着方位走。","金印标精英，金色砂粒标驿台。","按 M 或 G 查看　·　查看时战斗暂停"]
		"战绩":
			return ["此行战绩","查看伤害占比、斩妖数和绝式次数。","合招伤害记在发动合招的法宝名下。","查阅时战斗暂停"]
	return []
