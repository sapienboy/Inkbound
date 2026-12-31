extends SceneTree
## UI fixtures only. Preset gear, stored rewards and a frozen field isolate
## reading from movement and random choice. No player save is loaded or written.
const Game=preload("res://scripts/game.gd")
const Manual=preload("res://scripts/manual.gd")
const Gear=preload("res://scripts/loadout.gd")
const Paper=Rect2(0.,0.,1600.,900.)
var g
var ui
var notes
var actions=0
var labels=0
var entries=0

func _initialize():
	call_deferred("run")

func send(e):
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func screen(pos:Vector2)->Vector2:
	return g.frame.get_global_transform_with_canvas()*pos

func mouse(pos:Vector2):
	var e=InputEventMouseMotion.new()
	e.position=screen(pos)
	e.relative=Vector2(2.,3.)
	send(e)

func key(code:int):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code
		e.physical_keycode=code
		e.pressed=down
		send(e)

func click(pos:Vector2,finger=false,destination:Vector2=Vector2.INF):
	for down in [true,false]:
		var e=InputEventScreenTouch.new() if finger else InputEventMouseButton.new()
		if finger:e.index=1
		else:e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		e.position=screen(pos if down or destination==Vector2.INF else destination)
		send(e)
	await process_frame

func button(name:String,v:int=-1,finger=false):
	for entry in ui.actions:
		if entry[1]!=name or entry[2]!=v:continue
		var pt=entry[0].get_center()
		var before=ui.hit(pt)
		assert(before and before[1]==name and before[2]==v,"undispatchable "+name)
		await click(pt,finger)
		actions+=1
		return
	assert(false,"missing "+name+str(v)+" on "+g.page)

func data()->Array:
	if not g.battle:return [g.page,g.milestone.size()]
	var b=g.battle
	var k=b.kit
	return [g.page,g.selected,g.bag_page,g.forging,b.time,b.p,b.energy,b.dash_cd,b.ultimate,
		k.focus,k.boxes,k.pending,k.dust,k.picked.duplicate(),k.level.duplicate(),k.insight.duplicate(),
		k.reserve.duplicate(),b.rng.state,k.roll.state,k.study.state,b.drops.state]

func linger(x:float,y:float,expected:String,part:String=""):
	ui.queue_redraw()
	await process_frame
	var pos=Vector2(x,y)
	var before=data()
	var count=ui.actions.size()
	var original=ui.hit(pos)
	mouse(pos)
	await process_frame
	assert(notes.word==expected,"wanted "+expected+" got "+notes.word+" @ "+str(pos)+" on "+g.page)
	assert(not notes.visible,"premature "+expected)
	g._process(notes.WAIT*.77)
	await process_frame
	assert(not notes.visible)
	g._process(notes.WAIT*.31)
	await process_frame
	assert(notes.visible and notes.copy.size()==4,"missing "+expected+" @ "+str(pos))
	assert(Paper.encloses(notes.paper) and not notes.paper.intersects(notes.source))
	assert(not notes.paper.has_point(pos) and (part=="" or part in " ".join(notes.copy)),"wrong note "+str(notes.copy))
	assert(data()==before and count==ui.actions.size() and ui.hit(pos)==original,"hover consumed "+expected)
	if g.page in ["inventory","treasure","upgrade","crossroad","settings"]:
		for btn in ui.actions:
			assert(not notes.paper.intersects(btn[0]),"covered "+btn[1]+" with "+expected)
	mouse(Vector2(8.,849.))
	await process_frame
	assert(not notes.visible and notes.word=="","stale hint "+expected)
	labels+=1

func verify_text(record:Array):
	assert(record.size()==4)
	for i in 4:
		var s=record[i]
		assert(s is String and not s.is_empty())
		assert(not s.contains("%s") and not s.contains("%d"),"format "+s)
		if i==1:
			assert(ui.lines_for(s,21,23).size()<=2,"long rule "+s)
			assert(ui.lines_for(s,24,29).size()<=2,"long guide "+s)
		elif i>1:
			var width=ui.FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
			assert(width<=notes.WIDTH-50.,"small type "+s)
	entries+=1

func contents():
	var before=data()
	for page in Manual.PAGES:
		assert(page.size()==(10 if "双重劫雷" in page or "寻宝" in page else 8))
		for topic in page:verify_text(Manual.read(g,topic))
	for alias in Manual.ALIASES:verify_text(Manual.read(g,alias))
	assert("天劫" in Manual.PAGES[5] and "双重劫雷" in Manual.PAGES[5])
	var thunder="".join(Manual.read(g,"双重劫雷"))
	for part in ["三分钟","部分结伴精英","连续引来两道雷","前路","锁定","换方向","打倒精英后雷还会落","沿原路瞬步"]:
		assert(part in thunder)
	assert(Manual.read(g,"绝技")==Manual.read(g,"绝式"))
	assert(Manual.read(g,"合击")==Manual.read(g,"合招"))
	if g.battle:
		for i in Gear.BARE:
			for term in ["宝图","合招","绝技","常招","升阶","冷却"]:
				verify_text(Manual.read(g,term,i))
		for i in Gear.Links.COUNT:verify_text(Manual.read(g,"相生",i))
		for i in Gear.REALMS.size():verify_text(Manual.read(g,"境界",i))
		for i in range(1,8):verify_text(Manual.read(g,"地标",i))
		for i in 3:verify_text(Manual.read(g,"精英",i))
		for i in Gear.INSIGHTS.size():verify_text(Manual.read(g,"心法",i))
		for i in Gear.BOONS.size():verify_text(Manual.read(g,"神通",i))
	assert(before==data())

func phrase(start:float,h:float,sz:int,prefix:String,keyword:String,key_name:String,body:String=""):
	var offset=ui.FONT.get_string_size(prefix,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var width=ui.FONT.get_string_size(keyword,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	await linger(start+offset+width*.5,h,key_name,body)

func title():
	contents()
	await linger(171.,809.,"指引","合招")
	await button("guide")
	await phrase(501.,556.,24,"同组凑两件，把其中一件设为","领招","领招","领招")
	await phrase(501.,556.,24,"同组凑两件，把其中一件设为领招。遇敌时自动","合招","合招","同组")
	await button("manual")
	assert(g.page=="manual")
	for i in Manual.PAGES.size():
		await button("topic",i)
		for j in Manual.PAGES[i].size():
			await button("term",j)
			assert(g.manual_group==i and g.manual_slot==j and not notes.visible)
	key(KEY_DOWN)
	assert(g.manual_slot==1)
	# A second page turn with a stationary mouse must redraw both the
	# active tab and the clickable entries. Only combat redraws continuously.
	for code in [KEY_PAGEUP,KEY_PAGEUP,KEY_TAB,KEY_PAGEDOWN]:
		var step=-1 if code==KEY_PAGEUP else 1
		var group=posmod(g.manual_group+step,Manual.PAGES.size())
		g.need_refresh=false
		key(code)
		assert(g.manual_group==group and g.manual_slot==0)
		assert(g.need_refresh,"manual turn must invalidate the old page")
		await process_frame
		var visible_terms=ui.actions.filter(func(a):return a[1]=="term")
		assert(visible_terms.size()==Manual.PAGES[group].size(),"stale manual hit targets after page turn")
	key(KEY_ESCAPE)
	await process_frame
	assert(g.page=="guide")
	await button("close")
	assert(g.page=="" and not g.battle)

func difficulty():
	assert(not g.tempest and g.easy)
	await button("settings")
	await linger(977.,211.,"难度","侧翼")
	await linger(714.,318.,"双重劫雷","锁定")
	await button("manual")
	assert(g.page=="manual" and Manual.PAGES[g.manual_group][g.manual_slot]=="双重劫雷")
	key(KEY_ESCAPE)
	await process_frame
	assert(g.page=="settings" and not g.tempest)
	await button("tempest")
	assert(g.tempest and g.easy)
	await button("close")
	await linger(617.,180.,"难度","天劫")
	g.begin(401)
	assert(g.battle.tempest)
	# Force a sign on an otherwise frozen field, with no simulated wait.
	# This checks only the actual hint and mouse target, not attack damage.
	var guard=g.battle.create(g.battle.ELITE,Vector2(7.,.0))
	g.battle.time=181.
	g.battle.tempest_plan.lightning(g.battle,guard)
	await linger(800.,104.,"双重劫雷","沿原路瞬步")
	g.action("pause")
	await process_frame
	await button("settings")
	await linger(968.,210.,"难度","本局")
	await linger(1164.,301.,"双重劫雷","打倒精英后雷还会落")
	assert(not ui.hit(Vector2(968.,210.)))
	await click(Vector2(968.,210.))
	g.action("tempest")
	assert(g.battle.tempest and g.tempest)
	await button("close")
	await button("close")
	# Create a real gate save with a known rule, then choose a different
	# default from the title screen. Continue and retry must use the save.
	var b=g.battle
	b.spawn_lord()
	for phase in 2:
		b.boss.ward=.0
		b.strike(b.boss,1e7,.0)
	assert(b.boon(1))
	g.keep()
	assert(g.milestone.tempest)
	var original=g.milestone.duplicate(true)
	g.home()
	await process_frame
	await button("settings")
	await button("tempest")
	await button("close")
	assert(not g.tempest and g.milestone==original)
	await button("enter")
	assert(g.battle.tempest and not g.tempest)
	g.battle.dead=true
	g.modal("ending")
	await process_frame
	await button("retry")
	assert(g.battle.tempest and not g.tempest and g.germ==401)
	g.home()
	g.tempest=true
	original.erase("tempest")
	g.milestone=original
	assert(g.resume() and not g.battle.tempest and g.tempest)
	g.action("fresh")
	assert(g.battle.tempest and g.tempest)
	g.home()
	g.tempest=false
	await process_frame

func setup():
	g.begin(151)
	for id in [0,2,6,11]:g.battle.kit.learn_item(id)
	g.battle.energy=64.
	g.battle.chain=108
	g.battle.chain_duration=1.73
	g.battle.time=45.
	ui.queue_redraw()
	await process_frame

func projected_cooldown():
	# Same chest, same row, no click until after the note has been read.
	# Ordinary III→IV, gilded II→IV, first item with the leader bonus.
	for tier in [3,2,0]:
		g.begin(151)
		var b=g.battle
		var k=b.kit
		k.rank=7
		for j in tier:assert(k.learn_item(0))
		k.boxes=1
		k.discovered=1
		if tier==2:
			while not k.golden():k.discovered+=1
		k.reserve=[0,4,25]
		g.open_box()
		g.delay=.0
		await process_frame
		var expected=b.relic_period(0)*(.8 if tier else .85)
		assert(is_equal_approx(expected,Manual.offered_period(b,0)))
		await linger(412.,613.,"冷却","收下后间隔 %.2f 秒"%expected)
		await button("take",0)
		assert(g.page=="" and k.level[0]==(4 if tier else 1))
		assert(is_equal_approx(expected,b.relic_period(0)))

func field():
	await setup()
	contents()
	await linger(62.,54.,"兵招")
	await linger(131.,36.,"境界")
	await linger(249.,56.,"气血")
	await linger(141.,68.,"修为")
	await linger(50.,128.,"领招","游龙剑匣")
	await linger(98.,231.,"连斩","108")
	g.battle.pair_caption=Gear.Sets.NAMES[1]
	g.battle.pair_left=.873
	await linger(73.,302.,"合招",Gear.Sets.NAMES[1])
	g.battle.pair_left=.0
	await linger(803.,32.,"妖潮")
	await linger(1498.,816.,"瞬步","空格")
	await linger(1398.,830.,"蓄气","64")
	await linger(1398.,815.,"齐鸣","简易")
	g.easy=false
	ui.queue_redraw()
	await process_frame
	await linger(1280.,816.,"瞬步","Shift")
	await linger(1387.,816.,"单放","E")
	await linger(1496.,816.,"齐鸣","空格")
	g.battle.terrain_cut.ready=2
	g.battle.terrain_cut.ready_for=1.5
	await linger(1387.,818.,"借势","斩竹")
	g.battle.terrain_cut.ready=0
	g.battle.trial=0
	g.battle.trial_timer=19.
	await linger(1329.,123.,"试炼","守灯")
	g.battle.trial=-1
	g.easy=true
	g.battle.patrol.start(g.battle)
	await linger(801.,43.,"巡山王","灵砂")
	assert("本关仍可挑战" in ui.ridge_hint(1))
	g.battle.patrol.finish(g.battle,false)
	assert("按 F" in ui.ridge_hint(1))
	g.battle.energy=100.
	assert(g.battle.burst())
	await linger(761.,853.,"绝式","剑引长河")
	await setup()

func inventory():
	key(KEY_I)
	await process_frame
	assert(g.page=="inventory" and g.selected==0)
	await linger(1098.,520.,"合招","32%")
	await linger(1295.,520.,"合招","32%")
	await linger(1169.,405.,"绝式","剑引长河")
	assert(Manual.read(g,"同组增伤")==Manual.read(g,"合招"))
	assert(Manual.read(g,"五阶增伤")==Manual.read(g,"五阶"))
	await button("select",1)
	await linger(1236.,403.,"绝式","九霄劫雷")
	await button("select",0)
	await linger(1027.,732.,"领招","游龙剑匣")
	await linger(1129.,329.,"升阶")
	await linger(191.,263.,"宝图","游龙剑匣")
	await linger(136.,227.,"领招")
	await linger(1311.,716.,"单放","64")
	var before=data()
	await button("manual")
	assert(g.page=="manual" and g.manual_from=="inventory")
	await button("term",1)
	await button("manual_back")
	assert(data()==before)
	await button("select",2)
	assert(g.selected==2 and g.battle.kit.focus==0)
	await linger(1161.,407.,"绝式","万影归一")
	await button("lead")
	assert(g.page=="" and g.battle.kit.focus==2 and g.helper.leader_fixed)
	key(KEY_C)
	await process_frame
	await linger(239.,354.,"受伤减免")
	await linger(759.,394.,"蓄气")
	await linger(1134.,615.,"合招","5.80")
	await linger(806.,482.,"兵招冷却","左边")
	for n in range(1,5):
		var y=528.+(n-1)*47.
		await linger(447.,y,"索敌范围","%.1f 丈"%g.battle.target_range(n))
		await linger(627.,y,"招式范围","重招 %.1f 丈"%g.battle.technique_span(n,true))
		await linger(806.,y,"兵招冷却","常招 %.2f 秒　·　重招 %.2f 秒"%[g.battle.interval(n),g.battle.interval(n,true)])
	await linger(1246.,528.,"冷却","还剩 ")
	await button("realms")
	await linger(313.,244.,"境界","炼气")
	await button("realm_back")
	await button("attributes_back")
	assert(g.page=="")

func choices():
	var b=g.battle
	var k=b.kit
	k.boxes=2
	k.discovered=2
	k.reserve=[37,4,25]
	k.pending=1
	g.action("pause")
	await process_frame
	await button("box")
	assert(g.page=="treasure")
	g.delay=.0
	await linger(412.,503.,"合招","61%")
	await linger(930.,293.,"相生","焚风卷")
	await linger(1188.,503.,"绝式",Gear.ACT[25])
	await linger(1188.,613.,"冷却","收下后间隔 %.2f 秒"%b.relic_period(25))
	await linger(619.,726.,"换一批")
	await linger(891.,720.,"指定升阶")
	var held=data()
	var chosen=g.choice
	await button("manual")
	assert(g.page=="manual")
	await button("term",1)
	await button("manual_back")
	assert(g.choice==chosen and data()==held)
	g.delay=.0
	await button("lineage")
	await linger(220.,256.,"相生","焚风卷")
	await button("lineage_back")
	assert(data()==held)
	await button("forge")
	assert(g.forging and g.page=="inventory")
	await button("manual")
	await button("manual_back")
	assert(g.forging and g.page=="inventory")
	await button("close")
	assert(g.page=="treasure" and g.selected==b.kit.focus and k.boxes==2)
	assert(b.kit.reserve==[37,4,25] and k.dust==3)
	await button("later")
	assert(g.page=="pause" and b.time==45.)
	await button("insight")
	assert(g.page=="upgrade")
	await linger(812.,382.,"心法")
	await button("later")
	await button("manual")
	await button("manual_back")
	assert(g.page=="pause" and b.time==45.)
	await button("map")
	await linger(1181.,117.,"精英")
	await button("huntbook")
	await linger(1149.,213.,"精英",b.ridge.NAMES[0])
	await button("mapback")
	g.library={1:4,2:1}
	await button("bestiary")
	assert(g.page=="bestiary")
	var old_page=g.book_page
	for i in 10:await button("turn",1)
	assert(g.book_page==old_page)
	await button("turn",-1)
	await button("turn",1)
	await button("bookback")
	await button("close")
	assert(g.page=="")
	g.open_box()
	g.delay=.0
	await process_frame
	await click(Vector2(412.,444.),false,Vector2(808.,444.))
	assert(g.page=="treasure" and k.reserve==[37,4,25])
	mouse(Vector2(412.,503.))
	await process_frame
	g._process(.21)
	await process_frame
	assert(notes.visible and notes.word=="合招")
	await button("take",0)
	assert(not notes.visible)
	assert(g.page=="" and k.level[37]==1 and k.boxes==1 and b.energy==64.)
	k.boons=[1]
	key(KEY_I)
	await process_frame
	await linger(1062.,521.,"合招","61%")
	await linger(1304.,721.,"单放","25")
	contents()

func dismiss():
	mouse(Vector2(1075.,521.))
	await process_frame
	g._process(notes.WAIT+.1)
	await process_frame
	assert(notes.visible)
	g._notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	assert(not notes.visible)
	mouse(Vector2(1075.,521.))
	await process_frame
	g._process(notes.WAIT+.1)
	await process_frame
	assert(notes.visible)
	key(KEY_ESCAPE)
	assert(g.page=="" and not notes.visible)
	await process_frame
	assert(not notes.visible)

func learned():
	var b=g.battle
	var k=b.kit
	# Similar spellings must still open the actual learned talent, even
	# when its name contains a common word such as 破阵.
	k.learned=[7,10]
	g.action("pause")
	await process_frame
	var phrase_="心法与神通　"+k.learned_text()
	var x=800.-ui.FONT.get_string_size(phrase_,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x*.5
	await phrase(x,405.,25,"心法与神通　","归元","神通","单放")
	await phrase(x,405.,25,"心法与神通　归元　","生息","心法","4 秒")
	await phrase(x,405.,25,"心法与神通　归元　生息　","破阵歌","心法","迎战妖王")
	await button("close")

func hold_move():
	var stale=data()
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=screen(Vector2(860.,495.))
	e.pressed=true
	send(e)
	assert(g.held==-2)
	mouse(Vector2(145.,37.))
	await process_frame
	g._process(.231)
	await process_frame
	assert(not notes.visible and g.cursor.distance_to(Vector2(145.,37.))<.02)
	assert(g.dir().length()>.9)
	e.position=screen(Vector2(145.,37.))
	e.pressed=false
	send(e)
	assert(g.held==-1 and stale==data())

func touch_layout():
	var before=data()
	g.touch=true
	g.orientation_override=true
	for size in [Vector2i(844,390),Vector2i(390,844)]:
		root.size=size
		await process_frame
		g.resize()
		await process_frame
		var pos=Vector2(1529.,45.)
		assert(g.rotated==(size.y>size.x))
		assert(g.local_point(screen(pos)).distance_to(pos)<.01)
		await button("pause",-1,true)
		await button("settings",-1,true)
		await button("manual",-1,true)
		assert(Manual.PAGES[g.manual_group][g.manual_slot]=="双重劫雷")
		await button("manual_back",-1,true)
		assert(g.page=="settings")
		await button("close",-1,true)
		await button("manual",-1,true)
		await button("topic",2,true)
		await button("term",3,true)
		assert(g.page=="manual" and g.manual_group==2 and g.manual_slot==3 and not notes.active)
		await button("manual_back",-1,true)
		await button("close",-1,true)
		assert(not notes.visible and g.page=="")
	assert(data()==before)

func run():
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.easy=true
	g.tempest=false
	g.quiet=true
	g.no_music=true
	g.touch=false
	ui=g.panel
	notes=ui.notes
	await process_frame
	await title()
	await difficulty()
	await projected_cooldown()
	await field()
	await inventory()
	await choices()
	await dismiss()
	await learned()
	await hold_move()
	await touch_layout()
	g.sounds.retire()
	g.queue_free()
	await process_frame
	assert(labels==73 and entries>950 and actions>=148,"incomplete guide coverage "+str([labels,entries,actions]))
	print("PASS ledger hover ",labels," live targets, ",entries," descriptions, ",actions," clicks")
	quit()
