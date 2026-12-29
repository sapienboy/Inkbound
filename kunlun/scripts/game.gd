extends Node
const Waystone=preload("res://scripts/waystone.gd")
const Gear=preload("res://scripts/loadout.gd")
const PAGESIZE=15
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Ink=preload("res://scripts/ink_view.gd")
const UI=preload("res://scripts/folio.gd")
var world=Land.new()
var battle
var display=Ink.new()
var panel=UI.new()
var frame=Control.new()
var page=""
var prev_map=""
var selected=-1
var quiet=false
var low=false
var touch=false
var rotated=false
var best=0
var best_endless=0
var best_kings=0
var germ=312
var generation=0
var outro=.0
var first_choice=false
var library={}
var milestone={}
var bag_page=0
var book_page=0
var pick_beast=-1
var prev_book=""
var sheet="inventory"
var view_sort=0
var tab_order=[]
var camp_ok=true
var playtime=.0
var last_snapshot=.0
var seen_at_start={}
var menu_time=.0
var active_time=.0
var delay=.0
var keys={}
var taps={}
var held=-1
var anchor=Vector2.ZERO
var cursor=Vector2.ZERO
var touch_drag=false
var ready_for_play=false
var sounds=preload("res://scripts/foley.gd").new()
var force_seed=-1
var automated=false
var orientation_override=false
var need_refresh=true
var setting=ConfigFile.new()

func _ready():
	Engine.max_fps=60
	add_child(sounds)
	touch=DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	if setting.load("user://kunlun.cfg")==OK:
		quiet=setting.get_value("audio","quiet",false)
		low=setting.get_value("display","low",false)
		best=setting.get_value("records","kills",0)
		best_endless=setting.get_value("records","endless",0)
		best_kings=setting.get_value("records","kings",0)
		var entries=setting.get_value("records","bestiary",{})
		if entries is Dictionary:
			for id in entries:
				if id is int and id>=1 and id<=panel.BOOK.size() and entries[id] is int:library[id]=entries[id]
	if not automated:
		var data=Waystone.read_file(Waystone.CAMP)
		if not data.is_empty() and Waystone.restore(world,data):milestone=data
	frame.size=Vector2(1600,900)
	frame.clip_contents=true
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.name="Paper"
	add_child(frame)
	frame.add_child(display)
	display.setup(world,touch or OS.has_feature("web_android") or OS.has_feature("web_ios"))
	frame.add_child(panel)
	panel.g=self
	get_viewport().size_changed.connect(resize)
	resize()
	refresh()
	ready_for_play=true

func save():
	if automated:return
	setting.set_value("audio","quiet",quiet)
	setting.set_value("display","low",low)
	setting.set_value("records","kills",best)
	setting.set_value("records","endless",best_endless)
	setting.set_value("records","kings",best_kings)
	setting.set_value("records","bestiary",library)
	setting.save("user://kunlun.cfg")

func resize():
	reset()
	var dimensions=get_viewport().get_visible_rect().size
	rotated=(touch or orientation_override or OS.has_feature("web")) and dimensions.y>dimensions.x
	if rotated:
		var ratio=minf(dimensions.x/900.,dimensions.y/1600.)
		frame.rotation=PI*.5
		frame.position=Vector2((dimensions.x+900.*ratio)*.5,(dimensions.y-1600.*ratio)*.5)
		frame.scale=Vector2.ONE*ratio
	else:
		var ratio=minf(dimensions.x/1600.,dimensions.y/900.)
		frame.rotation=.0
		frame.position=(dimensions-frame.size*ratio)*.5
		frame.scale=Vector2.ONE*ratio
	need_refresh=true
	panel.queue_redraw()

func local_point(pos:Vector2)->Vector2:
	return frame.get_global_transform_with_canvas().affine_inverse()*pos

func reset():
	keys.clear()
	taps.clear()
	held=-1
	touch_drag=false
	cursor=Vector2.ZERO

func modal(s:String=""):
	page=s
	reset()
	need_refresh=true
	delay=.147 if s in ["upgrade","treasure","crossroad"] else .0
	panel.actions.clear()
	panel.queue_redraw()

func take_notes():
	if not battle:return
	for id in battle.studied_mobs:
		library[id]=maxi(library.get(id,0),int(seen_at_start.get(id,0))+battle.studied_mobs[id])

func keep():
	if not battle or not battle.transit:return
	battle.transit=false
	take_notes()
	if battle.endless:return
	var data=Waystone.snapshot(battle)
	if data.is_empty():return
	data["clock"]=playtime
	data["first"]=first_choice
	data["old_catalog"]=seen_at_start.duplicate()
	milestone=data
	last_snapshot=playtime
	camp_ok=automated or Waystone.write_file(Waystone.CAMP,data)
	if not camp_ok:battle.notify("本次未能写入存档，离开前请留意",3.)
	save()

func forget():
	if milestone.is_empty():return
	milestone.clear()
	if not automated:Waystone.discard(Waystone.CAMP)

func resume():
	var game=Waystone.restore(world,milestone)
	if not game:return false
	battle=game
	germ=game.seed_value
	playtime=milestone.get("clock",game.time)
	last_snapshot=playtime
	first_choice=milestone.get("first",true)
	seen_at_start=milestone.get("old_catalog",library).duplicate()
	enter_play()
	return true

func begin(seed_id:int=-1):
	seed_id=force_seed if force_seed>=0 and seed_id<0 else seed_id
	germ=(randi()&0x7fffffff) if seed_id<0 else seed_id
	forget()
	battle=Battle.new(world,germ)
	seen_at_start=library.duplicate()
	first_choice=false
	playtime=.0
	last_snapshot=.0
	enter_play()

func enter_play():
	generation+=1
	selected=-1
	bag_page=0
	view_sort=0
	outro=.0
	modal()
	refresh()

func home():
	take_notes()
	save()
	battle=null
	outro=.0
	menu_time=.0
	if sounds:sounds.hush()
	modal()
	refresh()

func refresh():
	display.show_frame(battle,menu_time,low,outro)
	panel.queue_redraw()
	need_refresh=false

func arrange():
	var k=battle.kit
	tab_order=k.picked.duplicate()
	if view_sort==1:
		tab_order.sort_custom(func(a,c):return battle.total_damage[a]>battle.total_damage[c] or battle.total_damage[a]==battle.total_damage[c] and a<c)
	elif view_sort==2:
		tab_order.clear()
		for group in Gear.Sets.SETS:
			for id in group:
				if id<Gear.BARE:tab_order.append(id)
	for id in Gear.BARE:
		if not id in tab_order:tab_order.append(id)
	if selected>=0:bag_page=floori(tab_order.find(selected)/float(PAGESIZE))

func bag():
	if not battle or page not in ["","treasure","inventory","pause","codex","statistics","bestiary","ending"]:return
	selected=battle.kit.highlighted if battle.kit.picked else 0
	arrange()
	modal("inventory")

func page_turn(amount:int):
	if page=="inventory":
		bag_page=posmod(bag_page+amount,ceili(Gear.BARE/float(PAGESIZE)))
		selected=tab_order[bag_page*PAGESIZE]
	elif page=="bestiary":
		book_page=posmod(book_page+amount,ceili(panel.BOOK.size()/7.))
		pick_beast=-1
		for j in mini(7,panel.BOOK.size()-7*book_page):
			var id=panel.BOOK[book_page*7+j]
			if library.has(id):
				pick_beast=id
				break
	need_refresh=true
	panel.queue_redraw()

func open_collection():
	take_notes()
	prev_book=page
	book_page=0
	pick_beast=-1
	if battle and battle.first_seen:pick_beast=battle.first_seen[-1]
	elif library:pick_beast=library.keys()[-1]
	if pick_beast>0:book_page=floori(panel.BOOK.find(pick_beast)/7.)
	modal("bestiary")

func open_box():
	if not battle or not battle.kit.draw_items():return
	first_choice=true
	modal("treasure")

func dir()->Vector2:
	var v=Vector2(float(keys.has(KEY_D) or keys.has(KEY_RIGHT))-float(keys.has(KEY_A) or keys.has(KEY_LEFT)),float(keys.has(KEY_W) or keys.has(KEY_UP))-float(keys.has(KEY_S) or keys.has(KEY_DOWN)))
	if held!=-1:
		var diff=cursor-anchor
		if diff.length()>7.:v+=Vector2(diff.x,-diff.y)/77.
	return v.limit_length()

func action(id:String,value:int=-1):
	if id in ["study","take","boon"] and delay>.0:return
	if sounds and id not in ["burst","dash","single"] and not quiet:sounds.play("ui")
	match id:
		"enter":
			if not milestone.is_empty():resume()
			else:begin()
		"resume":resume()
		"newrun":modal("restart")
		"fresh":begin()
		"bestiary":open_collection()
		"bookback":modal(prev_book)
		"beast":
			if library.has(value):pick_beast=value
		"sort":
			view_sort=(view_sort+1)%3
			arrange()
		"statistics":
			if battle:
				sheet=page
				modal("statistics")
		"summaryback":modal(sheet)
		"turn":page_turn(value)
		"retry":begin(germ)
		"home":home()
		"sound":
			quiet=not quiet
			if sounds and quiet:sounds.hush()
			save()
		"low":
			low=not low
			save()
		"settings","guide","credits","codex":modal(id)
		"close","later":
			if page not in ["crossroad","upgrade","ending"]:modal()
		"pause":
			if battle and not battle.ended:modal("pause")
		"quitrun":modal("retire")
		"map":
			if battle and not battle.ended and page in ["","pause"]:
				prev_map=page
				modal("map")
		"track":
			if page=="map" and value>0 and value not in battle.kit.visits:battle.site=value
		"mapback":modal(prev_map)
		"see":bag()
		"bag":
			if not battle:return
			if page=="inventory":modal()
			elif page=="" and battle.kit.boxes>0:open_box()
			else:bag()
		"box":open_box()
		"select":
			if page=="inventory":
				selected=value
				bag_page=floori(tab_order.find(selected)/float(PAGESIZE))
		"lead":
			if page=="inventory" and battle.kit.lead(selected):
				battle.notify("领招　·　"+battle.Gear.ACT[selected],.98)
				modal()
		"form":
			if battle and page in ["","inventory"]:battle.set_form(value)
		"next":
			if not battle or page!="":return
			battle.kit.cycle(value)
			battle.notify("领招　·　"+battle.Gear.ACT[battle.kit.highlighted],.815)
		"take":
			if page=="treasure" and battle.claim(value)>=0:modal()
		"boon":
			if page=="crossroad" and battle.boon(value):
				outro=.0
				keep()
				modal()
		"endless":
			if page=="ending" and battle.continue_endless():
				outro=.0
				modal()
		"study":
			if page=="upgrade" and battle.study(value):modal()
		"burst","single":
			if battle and page in ["","inventory"]:
				var single=id=="single"
				var cast=battle.burst(single,selected if page=="inventory" and single else -1)
				var used=single and page=="" and battle.terrain_cut.offer(battle)
				if cast:
					if page=="inventory":modal()
					if sounds and not quiet:sounds.play("ult"+str(battle.ultimate_id))
				elif used:pass
				elif battle.ultimate>0.:battle.notify("绝式施展中",.497)
				else:battle.notify("蓄气　%d / %d"%[floori(battle.energy),battle.kit.cost if single else 100],.62)
		"dash":
			if battle and page=="" and battle.step(dir()):
				if sounds and not quiet:sounds.play("dash")
	need_refresh=true
	panel.queue_redraw()

func keyboard(e:InputEventKey):
	var code=e.keycode
	if not e.pressed:
		keys.erase(code)
		return
	if e.echo or e.ctrl_pressed or e.alt_pressed or e.meta_pressed:return
	if code==KEY_V:
		action("sound")
		return
	if code in [KEY_ESCAPE,KEY_P]:
		if page=="map":action("mapback")
		elif page=="bestiary":action("bookback")
		elif page=="statistics":action("summaryback")
		elif page in ["ending","upgrade","crossroad"]:return
		elif page=="":action("pause")
		elif page=="codex":action("see")
		else:action("close")
		return
	if code in [KEY_ENTER,KEY_KP_ENTER]:
		if page=="ending":action("retry")
		elif page=="pause":action("close")
		elif page=="" and not battle:action("enter")
		return
	if code==KEY_J and page in ["","pause","ending","bestiary"]:
		action("bookback" if page=="bestiary" else "bestiary")
		return
	if page in ["bestiary","inventory"] and code in [KEY_PAGEUP,KEY_PAGEDOWN] or page=="bestiary" and code in [KEY_LEFT,KEY_RIGHT]:
		page_turn(-1 if code in [KEY_PAGEUP,KEY_LEFT] else 1)
		return
	if not battle or battle.ended:return
	if code==KEY_I and page in ["","pause","inventory","treasure","codex"]:
		action("close" if page=="inventory" else "see")
		return
	if code==KEY_B and page in ["","pause","inventory","treasure","codex"]:
		action("bag")
		return
	if code in [KEY_M,KEY_G]:
		action("mapback" if page=="map" else "map")
		return
	if code in [KEY_1,KEY_2,KEY_3] and page in ["upgrade","treasure","crossroad"]:
		if page=="upgrade":action("study",code-KEY_1)
		elif page=="treasure":action("take",code-KEY_1)
		elif page=="crossroad":action("boon",code-KEY_1)
		return
	if page=="inventory":
		if code==KEY_E:action("single")
		elif code==KEY_SPACE:action("burst")
		elif code==KEY_Q:action("form")
		elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB]:
			var jump=(-5 if code==KEY_UP else 5 if code==KEY_DOWN else -1 if code==KEY_LEFT else 1)
			var ids=tab_order
			var index=ids.find(selected)
			if not ids.is_empty():selected=ids[posmod(index+jump,ids.size())]
			bag_page=floori(ids.find(selected)/float(PAGESIZE))
			panel.queue_redraw()
	if page!="":return
	keys[code]=true
	if code==KEY_SHIFT:action("dash")
	if code==KEY_SPACE:action("burst")
	if code==KEY_Q:action("form")
	if code in [KEY_1,KEY_2,KEY_3,KEY_4]:action("form",code-KEY_1+1)
	if code==KEY_0:action("form",0)
	if code==KEY_TAB:action("next",-1 if e.shift_pressed else 1)
	if code==KEY_E:action("single")

func press(index:int,pos:Vector2,finger:bool):
	var q=local_point(pos)
	if not Rect2(Vector2.ZERO,frame.size).has_point(q):return
	var button=panel.hit(q)
	if button:
		if button[1] in ["burst","dash","single"] and page=="":
			action(button[1])
		else:taps[index]=button
	elif held==-1 and battle and page=="" and not battle.ended:
		held=index
		touch_drag=finger
		anchor=q if finger else display.stage.project(battle.p,.56)
		cursor=q

func release(index:int,pos:Vector2,canceled:bool):
	if held==index:
		held=-1
		touch_drag=false
	var tap=taps.get(index,[])
	taps.erase(index)
	if not tap or canceled:return
	var target=panel.hit(local_point(pos))
	if target and tap[1]==target[1] and tap[2]==target[2]:
		action(tap[1],tap[2])

func _input(e:InputEvent):
	if not ready_for_play:return
	if e is InputEventKey:keyboard(e)
	elif e is InputEventScreenTouch:
		touch=true
		if e.pressed:press(e.index,e.position,true)
		else:release(e.index,e.position,e.canceled)
	elif e is InputEventScreenDrag:
		if e.index==held:cursor=local_point(e.position)
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and not page:action("burst")
		if e.pressed and page in ["inventory","bestiary"] and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:page_turn(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		if e.pressed and battle and not page and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			action("next",-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		if e.button_index==MOUSE_BUTTON_LEFT:
			if e.pressed:press(-2,e.position,false)
			else:release(-2,e.position,e.canceled)
	elif e is InputEventMouseMotion:
		panel.hot=local_point(e.position)
		if held==-2:cursor=panel.hot
		panel.queue_redraw()

func _exit_tree():
	if sounds:sounds.hush()

func _notification(what:int):
	if not ready_for_play or automated:return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		reset()
		if battle and not battle.ended and page=="":modal("pause")

func inspect():
	if battle.ended:return
	if battle.transit:keep()
	if battle.kit.gate>=0:modal("crossroad")
	elif battle.ultimate>.0:return
	elif battle.kit.draw_insight():modal("upgrade")
	elif battle.kit.boxes>0 and not first_choice and battle.ultimate<=.001:open_box()

func _physics_process(delta:float):
	if not ready_for_play or automated:return
	delay=maxf(.0,delay-delta)
	if not battle or page!="":return
	if battle.ended:
		outro+=delta
		battle.fade_ink(delta)
		if outro>(.14 if low else 1.113 if battle.won else .511):
			best=maxi(best,battle.kills)
			best_kings=maxi(best_kings,battle.victories)
			best_endless=maxi(best_endless,maxi(0,battle.victories-6))
			take_notes()
			forget()
			save()
			modal("ending")
		need_refresh=true
		return
	playtime+=delta
	if not low and battle.freeze>0.:
		battle.freeze=maxf(0.,battle.freeze-delta)
		battle.shake*=.857
	else:
		battle.tick(delta,dir())
		if sounds and not quiet:
			for s in battle.sounds:sounds.play(s)
		inspect()
	need_refresh=true

func _process(delta:float):
	if automated:return
	active_time+=delta
	if not battle and page=="" and not low and active_time>=1./30.:
		menu_time+=active_time
		active_time=.0
		need_refresh=true
	if need_refresh:refresh()
