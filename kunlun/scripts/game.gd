extends Node
const Waystone=preload("res://scripts/waystone.gd")
const Gear=preload("res://scripts/loadout.gd")
const PAGESIZE=15
const PAIRS_PER_PAGE=8
const CHOICES={"upgrade":"study","treasure":"take","crossroad":"boon"}
var video=preload("res://scripts/video.gd").new()
var easy=true
var tempest=false
var helper=preload("res://scripts/easy_play.gd").new()
var choice=0
var show_focus=false
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Ink=preload("res://scripts/ink_view.gd")
const UI=preload("res://scripts/folio.gd")
var world=Land.new()
var battle
var display=Ink.new()
var panel=UI.new()
var frame=Control.new()
var hunt_page=false
var hunt_choice=0
var page=""
var prev_map=""
var prev_bag=""
var selected=-1
var quiet=false
var no_music=false
var low=false
var effect_mode=0
var blood_style=0
var touch=false
var rotated=false
var best=0
var best_chain=0
var new_peak=false
var best_endless=0
var best_kings=0
var germ=312
var generation=0
var outro=.0
var exit_from=""
var reward_return=""
var exit_requested=false
var native_exit:bool:
	get:return not OS.has_feature("web") and not OS.has_feature("mobile")
var library={}
var milestone={}
var bag_page=0
var book_page=0
var pick_beast=-1
var prev_book=""
var sheet="inventory"
var prev_attributes=""
var manual_from=""
var manual_group=0
var manual_slot=0
var manual_choice=0
var manual_focus=false
var lineage_page=0
var lineage_return=""
var chest_selection=0
var chest_focus=false
var study_selection=0
var study_focus=false
var lineage_choice=0
var lineage_focus=false
var forging=false
var view_sort=0
var tab_order=[]
var camp_ok=true
var playtime=.0
var last_snapshot=.0
var seen_at_start={}
var menu_time=.0
var delay=.0
const MOVEMENT=[KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]
var keys={}
var web_keys
var suspended_keys=false
var shift_pending=false
var shift_spent=false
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
	Engine.max_fps=0
	if OS.has_feature("web"):
		var browser=JavaScriptBridge.get_interface("window")
		if browser:web_keys=browser.InkboundKeys
	add_child(sounds)
	touch=DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	if setting.load("user://kunlun.cfg")==OK:
		easy=setting.get_value("input","easy",true)
		tempest=setting.get_value("rules","tempest",false)==true
		quiet=setting.get_value("audio","quiet",false)
		no_music=setting.get_value("audio","no_music",quiet)
		low=setting.get_value("display","low",false)
		effect_mode=clampi(int(setting.get_value("display","effect_mode",0)),0,2)
		blood_style=clampi(int(setting.get_value("display","blood_style",0)),0,2)
		best=setting.get_value("records","kills",0)
		best_chain=setting.get_value("records","chain",0)
		best_endless=setting.get_value("records","endless",0)
		best_kings=setting.get_value("records","kings",0)
		var entries=setting.get_value("records","bestiary",{})
		if entries is Dictionary:
			for id in entries:
				if id is int and id>=1 and id<=panel.BOOK.size() and entries[id] is int:library[id]=entries[id]
	if not automated:
		var data=Waystone.read_file(Waystone.CAMP)
		if not data.is_empty() and Waystone.restore(world,data):milestone=data
	video.initialize(get_window(),setting,automated)
	frame.size=video.CANVAS
	frame.clip_contents=true
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.name="Paper"
	add_child(frame)
	frame.add_child(display)
	var bounds=get_viewport().get_visible_rect().size
	video.apply_size(bounds,bounds.y>bounds.x and (touch or OS.has_feature("web")))
	display.setup(world,video.mobile,video.field_size,video.effect_size,true)
	if not video.mobile:
		for face in [UI.FONT,UI.BRUSH,UI.LOGO]:
			if face.oversampling<2.:face.oversampling=2.
	frame.add_child(panel)
	panel.g=self
	get_viewport().size_changed.connect(resize)
	resize()
	refresh()
	ready_for_play=true
	if not automated and OS.get_name()=="Windows":get_tree().auto_accept_quit=false

func save():
	if automated:return
	setting.set_value("input","easy",easy)
	setting.set_value("rules","tempest",tempest)
	setting.set_value("audio","quiet",quiet)
	setting.set_value("audio","no_music",no_music)
	setting.set_value("display","low",low)
	setting.set_value("display","effect_mode",effect_mode)
	setting.set_value("display","blood_style",blood_style)
	setting.set_value("display","fullscreen",video.full)
	setting.set_value("display","lighter_scene",video.light)
	setting.set_value("records","kills",best)
	setting.set_value("records","chain",best_chain)
	setting.set_value("records","endless",best_endless)
	setting.set_value("records","kings",best_kings)
	setting.set_value("records","bestiary",library)
	setting.save("user://kunlun.cfg")

func resize():
	reset()
	var dimensions=get_viewport().get_visible_rect().size
	if dimensions.x<16. or dimensions.y<9.:return
	rotated=(touch or orientation_override or OS.has_feature("web")) and dimensions.y>dimensions.x
	video.apply_size(dimensions,rotated)
	display.fit(video.field_size,video.effect_size)
	if rotated:
		var ratio=minf(dimensions.x/900.,dimensions.y/1600.)
		frame.rotation=PI*.5
		frame.position=Vector2((dimensions.x+900.*ratio)*.5,(dimensions.y-1600.*ratio)*.5)
		frame.scale=Vector2.ONE*ratio
	else:
		var ratio=minf(dimensions.x/1600.,dimensions.y/900.)
		frame.rotation=.0
		frame.position=Vector2((dimensions.x-1600.*ratio)*.5,(dimensions.y-900.*ratio)*.5)
		frame.scale=Vector2.ONE*ratio
	need_refresh=true
	panel.queue_redraw()

func local_point(pos:Vector2)->Vector2:
	return frame.get_global_transform_with_canvas().affine_inverse()*pos

func clear_pointer():
	if not panel.notes.active and panel.hot==panel.notes.OFFSET:return
	panel.notes.cancel()
	panel.hot=panel.notes.OFFSET
	panel.queue_redraw()

func reset():
	clear_pointer()
	shift_pending=false
	shift_spent=false
	keys.clear()
	taps.clear()
	held=-1
	touch_drag=false
	cursor=Vector2.ZERO

func modal(s:String=""):
	if page=="treasure" and s in ["inventory","lineage","attributes","manual"]:
		chest_selection=choice
		chest_focus=show_focus
	if page=="upgrade" and s in ["attributes","manual"]:
		study_selection=choice
		study_focus=show_focus
	var returning=page in ["lineage","manual"] or (page=="inventory" and prev_bag==s) or (page=="attributes" and prev_attributes==s)
	if s not in ["inventory","manual"]:forging=false
	page=s
	if display and display.stage:display.stage.motion.invalidate()
	reset()
	need_refresh=true
	delay=.17 if s in CHOICES else .0
	if returning and s=="treasure":
		choice=chest_selection
		show_focus=chest_focus
	elif returning and s=="upgrade":
		choice=study_selection
		show_focus=study_focus
	else:
		choice=0
		show_focus=easy and not touch
	if s in CHOICES:choice=clampi(choice,0,maxi(0,choice_count()-1))
	panel.actions.clear()
	panel.queue_redraw()

func choice_count()->int:
	if not battle:return 0
	if page=="crossroad":return 3
	if page=="treasure":return battle.kit.reserve.size()
	if page=="upgrade":return battle.kit.insight.size()
	return 0

func choose_key(code:int)->bool:
	if page not in CHOICES:return false
	var count=choice_count()
	if not count:return false
	if page=="treasure" and code in [KEY_R,KEY_F]:
		action("reroll" if code==KEY_R else "forge")
		return true
	if code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		choice=posmod(choice+(-1 if code in [KEY_LEFT,KEY_A] else 1),count)
		show_focus=true
		panel.queue_redraw()
	elif code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		action(CHOICES[page],choice)
	elif code in [KEY_1,KEY_2,KEY_3]:
		if code-KEY_1<count:action(CHOICES[page],code-KEY_1)
	else:return false
	return true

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
	data["first"]=true # Previous clients must not auto-open an already deferred draft.
	data["leader_fixed"]=helper.leader_fixed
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
	seen_at_start=milestone.get("old_catalog",library).duplicate()
	enter_play()
	helper.reset(milestone.get("leader_fixed",true))
	panel.streak.recall(generation,battle)
	return true

func begin(seed_id:int=-1,same_run:bool=false):
	# A resumed run may have different rules from the next-run preference.
	# Retrying repeats the played difficulty without changing that preference.
	var chosen=battle.tempest if same_run and battle else tempest
	seed_id=force_seed if force_seed>=0 and seed_id<0 else seed_id
	germ=(randi()&0x7fffffff) if seed_id<0 else seed_id
	forget()
	battle=Battle.new(world,germ)
	battle.tempest=chosen
	seen_at_start=library.duplicate()
	playtime=.0
	last_snapshot=.0
	enter_play()

func enter_play():
	generation+=1
	reward_return=""
	helper.reset()
	prev_bag=""
	new_peak=false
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

func refresh(alpha:float=1.,redraw:bool=true):
	display.fx.effect_mode=effect_mode
	display.stage.impact.ink.style=blood_style
	display.show_frame(battle,menu_time,low,outro,alpha)
	if redraw:panel.queue_redraw()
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
	if page not in ["inventory","codex"]:prev_bag=page if page in ["pause","treasure"] else ""
	if page!="codex" or selected<0:selected=battle.kit.highlighted if battle.kit.picked else 0
	arrange()
	modal("inventory")

func reaction_context()->int:
	if lineage_return=="treasure" and lineage_choice<battle.kit.reserve.size():return battle.kit.reserve[lineage_choice]
	if lineage_return=="inventory":return selected
	return -1

func reaction_start()->int:
	var k=battle.kit
	var item=reaction_context()
	if item<0:
		return floori(maxi(0,battle.weave.last)/float(PAIRS_PER_PAGE))
	var extra=Gear.Links.gains(k,item)
	if extra:return floori(extra[0]/float(PAIRS_PER_PAGE))
	for i in Gear.Links.COUNT:
		if item in Gear.Links.FIRST[i] or item in Gear.Links.OTHER[i]:return floori(i/float(PAIRS_PER_PAGE))
	return 0

func inspect_pair(index:int):
	if page!="lineage" or not battle or battle.ended or index<0 or index>=Gear.Links.COUNT:return
	var k=battle.kit
	var primary=Gear.Links.FIRST[index]
	var secondary=Gear.Links.OTHER[index]
	var preview=reaction_context()
	var item=primary[0]
	for candidate in primary:
		if k.level[candidate]>k.level[item]:item=candidate
	for side in [primary,secondary]:
		if side and not Gear.Links.has_one(k.level,side):
			item=side[0]
			for candidate in [preview,k.seek_id]+k.reserve:
				if candidate in side:
					item=candidate
					break
			break
	inspect_ingredient(item)

func inspect_ingredient(item:int):
	if page!="lineage" or not battle or battle.ended or item<0 or item>=Gear.BARE:return
	# Opening a recipe from a report must never form a back-button cycle.
	var parent_page=lineage_return
	if parent_page=="statistics":parent_page=sheet
	if parent_page=="attributes":parent_page=prev_attributes
	if parent_page!="inventory":prev_bag=parent_page if parent_page in ["pause","treasure","upgrade"] else ""
	selected=item
	arrange()
	modal("inventory")

func page_turn(amount:int):
	if amount==0:return
	clear_pointer()
	if page=="manual":
		manual_group=posmod(manual_group+amount,UI.Manual.PAGES.size())
		manual_slot=0
	elif page=="lineage":
		lineage_page=posmod(lineage_page+amount,ceili(Gear.Links.COUNT/float(PAIRS_PER_PAGE)))
	elif page=="inventory":
		bag_page=posmod(bag_page+amount,ceili(Gear.BARE/float(PAGESIZE)))
		selected=tab_order[bag_page*PAGESIZE]
	elif page=="bestiary":
		book_page=posmod(book_page+amount,ceili(panel.BOOK.size()/float(panel.BEASTS_PER_PAGE)))
		pick_beast=-1
		for j in mini(panel.BEASTS_PER_PAGE,panel.BOOK.size()-panel.BEASTS_PER_PAGE*book_page):
			var id=panel.BOOK[book_page*panel.BEASTS_PER_PAGE+j]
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
	if pick_beast>0:book_page=floori(panel.BOOK.find(pick_beast)/float(panel.BEASTS_PER_PAGE))
	modal("bestiary")

func ask_exit():
	if not native_exit or exit_requested or page not in ["","ending","pause"]:return
	if battle and page=="":return
	exit_from=page
	modal("exit_game")
	delay=.18

func confirm_exit():
	if page!="exit_game" or delay>.0 or not native_exit or exit_requested:return
	exit_requested=true
	close_desktop()

func reward_panel(target:String):
	# Switching between two saved drafts must not unpause a fight that
	# was already paused when the player started browsing.
	if page=="pause" or (page=="inventory" and prev_bag=="pause"):
		reward_return="pause"
	elif page=="" or (page=="inventory" and prev_bag==""):
		reward_return=""
	modal(target)

func open_study():
	if battle and not battle.ended and page in ["","pause","treasure"] and battle.kit.gate<0 and battle.kit.draw_insight():
		reward_panel("upgrade")

func open_box():
	if not battle or battle.ended or battle.kit.gate>=0 or page not in ["","pause","upgrade","inventory"] or not battle.kit.draw_items():return
	reward_panel("treasure")

func pressed(code:int)->bool:
	# Sample every physics tick. OS auto-repeat, panel teardown and the keyboard
	# layout may change between button events, and no second keydown is guaranteed.
	return Input.is_physical_key_pressed(code) or Input.is_key_pressed(code) or keys.has(code)

func dir()->Vector2:
	if page!="" or suspended_keys:return Vector2.ZERO
	var v=Vector2.ZERO
	if web_keys!=null:
		var mask=int(web_keys.mask)
		v.x=float(bool(mask&8))-float(bool(mask&2))
		v.y=float(bool(mask&1))-float(bool(mask&4))
	elif not Input.is_key_pressed(KEY_CTRL) and not Input.is_key_pressed(KEY_ALT) and not Input.is_key_pressed(KEY_META):
		v.x=float(pressed(KEY_D) or pressed(KEY_RIGHT))-float(pressed(KEY_A) or pressed(KEY_LEFT))
		v.y=float(pressed(KEY_W) or pressed(KEY_UP))-float(pressed(KEY_S) or pressed(KEY_DOWN))
	# Pointer movement is a second source, never an equal and opposite vector.
	if v!=Vector2.ZERO:return v.normalized()
	if held!=-1:
		var diff=cursor-anchor
		if diff.length()>7.:v=Vector2(diff.x,-diff.y)/77.
	return v.limit_length()

func open_manual():
	if page not in ["guide","pause","codex","inventory","treasure","upgrade","attributes","lineage","crossroad","realms","settings"]:return
	manual_from=page
	manual_choice=choice
	manual_focus=show_focus
	manual_group=0
	manual_slot=0
	if page in ["upgrade","realms","crossroad"]:
		manual_group=3
		manual_slot=2 if page=="upgrade" else 3 if page=="crossroad" else 1
	elif page=="lineage":manual_slot=5
	elif page=="inventory" and forging:
		manual_group=1
		manual_slot=5
	elif page=="settings":
		manual_group=5
		manual_slot=UI.Manual.PAGES[manual_group].find("双重劫雷")
	elif page=="attributes":manual_group=6
	modal("manual")

func leave_manual():
	if page!="manual":return
	modal(manual_from)
	choice=manual_choice
	show_focus=manual_focus

func action(id:String,value:int=-1):
	sounds.score.entered=true
	if id in ["study","take","boon"] and delay>.0:return
	if sounds and id not in ["burst","dash","single"] and not quiet:
		sounds.play("stamp" if id in ["enter","study","take","boon","resume","lead","seek"] else "unfold" if id in ["bestiary","map","turn","see","bag","box"] else "ui")
	match id:
		"manual":open_manual()
		"manual_back":leave_manual()
		"topic":
			if page=="manual" and value>=0 and value<UI.Manual.PAGES.size():
				manual_group=value
				manual_slot=0
		"term":
			if page=="manual" and value>=0 and value<UI.Manual.PAGES[manual_group].size():
				manual_slot=value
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
		"attributes":
			if battle and page in ["","pause","inventory","treasure","upgrade","ending"] and not forging:
				prev_attributes=page
				modal("attributes")
		"attributes_back":
			if page=="attributes":modal(prev_attributes)
		"statistics":
			if battle:
				sheet=page
				modal("statistics")
		"summaryback":modal(sheet)
		"turn":page_turn(value)
		"retry":begin(germ,true)
		"home":home()
		"sound":
			quiet=not quiet
			if sounds and quiet:sounds.hush()
			save()
		"music":
			no_music=not no_music
			if no_music:sounds.score.hush(sounds.score.songs)
			save()
		"tempest":
			if not battle and page=="settings":
				tempest=not tempest
				save()
		"controls":
			easy=not easy
			reset()
			helper.follow_at=-1.
			helper.next_target_check=.0
			if easy and battle:
				battle.set_form(0)
				helper.seen=-1
			save()
		"fullscreen":
			if video.available:
				video.toggle(get_window())
				resize()
				save()
		"quality":
			video.light=not video.light
			resize()
			save()
		"effects":
			effect_mode=(effect_mode+1)%3
			save()
		"blood":
			blood_style=(blood_style+1)%3
			if blood_style==2:display.stage.impact.ink.reset()
			save()
		"low":
			low=not low
			save()
		"settings","guide","credits","codex":modal(id)
		"close","later":
			if page=="manual":leave_manual()
			elif page=="inventory":modal(prev_bag)
			elif page=="settings" and battle:modal("pause")
			elif page=="exit_game":modal(exit_from)
			elif page in ["treasure","upgrade"]:modal(reward_return)
			elif page not in ["crossroad","ending"]:modal()
		"pause":
			if battle and not battle.ended:modal("pause")
		"quitrun":modal("retire")
		"exit":ask_exit()
		"cancel_exit":
			if page=="exit_game":modal(exit_from)
		"confirm_exit":confirm_exit()
		"insight":open_study()
		"realms":
			if page=="attributes":modal("realms")
		"realm_back":
			if page=="realms":modal("attributes")
		"lineage","offer_reactions":
			if id=="offer_reactions":
				if page!="treasure" or value<0 or value>=choice_count():return
				choice=value
				show_focus=true
			if battle and not forging and page in ["","pause","inventory","treasure","statistics","attributes","ending"]:
				lineage_return=page
				lineage_choice=choice
				lineage_focus=show_focus
				lineage_page=reaction_start()
				modal("lineage")
		"recipe":inspect_pair(value)
		"ingredient":inspect_ingredient(value)
		"lineage_back":
			if page=="lineage":
				modal(lineage_return)
				choice=lineage_choice
				show_focus=lineage_focus
		"map":
			if battle and not battle.ended and page in ["","pause"]:
				prev_map=page
				hunt_page=battle.ridge.focus in [0,1,2]
				hunt_choice=battle.ridge.focus if hunt_page else 0
				modal("map")
		"challenge":
			if battle and not page:battle.ridge.invite(battle)
		"sand":
			if page=="map" and value in range(world.RINGS.size()) and battle.ridge.stocked(value) and battle.ridge.choice<0:
				hunt_page=false
				var goal=value+battle.ridge.SAND
				battle.ridge.focus=goal if battle.ridge.focus!=goal else -1
				battle.site=-1
				battle.byway.track=-1
		"huntbook":
			if page=="map":hunt_page=not hunt_page
		"hunt":
			if page=="map" and value in [0,1,2]:
				hunt_page=true
				hunt_choice=value
				if not battle.ridge.owns(value) and battle.ridge.choice<0:
					battle.ridge.focus=-1 if battle.ridge.focus==value else value
					battle.site=-1
					battle.byway.track=-1
		"track":
			if page=="map" and value>0 and value not in battle.kit.visits:
				hunt_page=false
				battle.ridge.focus=-1
				battle.site=value
				battle.byway.track=-1
		"byway":
			if page=="map" and value in [0,1] and battle.byway.available(battle):
				hunt_page=false
				battle.ridge.focus=-1
				battle.byway.track=value
				battle.site=-1
		"mapback":modal(prev_map)
		"see":bag()
		"bag":
			if not battle:return
			if page=="inventory":modal(prev_bag)
			elif page in ["","pause"] and battle.kit.boxes>0:open_box()
			else:bag()
		"box":
			open_box()
			if page=="treasure" and value>=0 and value in battle.kit.reserve:
				choice=battle.kit.reserve.find(value)
				show_focus=true
		"select":
			if page=="inventory":
				selected=value
				bag_page=floori(tab_order.find(selected)/float(PAGESIZE))
		"find_mark":
			if page=="inventory" and not forging and battle.kit.seek_id>=0:
				selected=battle.kit.seek_id
				arrange()
		"seek":
			if page=="inventory" and battle and not battle.ended and not forging and battle.kit.seek(selected,battle.chapter):
				battle.notify("寻宝　·　"+Gear.NAMES[selected]+"　两匣内可见",1.45)
		"lead":
			if page=="inventory" and battle.kit.lead(selected):
				helper.leader_fixed=true
				battle.notify("领招　·　"+battle.Gear.ACT[selected],.98)
				modal(prev_bag)
		"form":
			if battle and page in ["","inventory"]:battle.set_form(value)
		"next":
			if not battle or page!="":return
			if battle.kit.picked.size()<2:return
			helper.leader_fixed=true
			battle.kit.cycle(value)
			battle.notify("领招　·　"+battle.Gear.ACT[battle.kit.highlighted],.815)
		"reroll":
			if page!="treasure":return
			var locked=battle.kit.seek_ready() and choice==battle.kit.reserve.find(battle.kit.seek_id)
			if battle.kit.refresh():
				if not locked:choice=0
				show_focus=not touch
				delay=.147
				taps.clear()
				panel.actions.clear()
		"forge":
			if page=="treasure" and battle.kit.ready_to_refine():
				bag()
				forging=true
				if not battle.kit.can_refine(selected):
					for id_ in tab_order:
						if battle.kit.can_refine(id_):
							selected=id_
							break
					arrange()
		"take","refine":
			var manual=id=="refine"
			if manual and (not forging or page!="inventory"):return
			if not manual and page!="treasure":return
			if battle.claim(selected if manual else value,manual)>=0:
				if easy:helper.align(battle.kit)
				modal(reward_return)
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
			if page=="upgrade" and battle.study(value):
				modal(reward_return)
		"burst","single":
			if battle and not forging and page in ["","inventory"]:
				var single=id=="single"
				if single and page=="inventory" and selected not in battle.kit.picked:return
				var answer=not single and page=="" and battle.pursue()
				var cast=not answer and battle.burst(single,selected if page=="inventory" and single else -1)
				var used=single and page=="" and battle.terrain_cut.offer(battle)
				if cast:
					if page=="inventory":
						if single:helper.leader_fixed=true
						modal()
					if sounds and not quiet:sounds.play("ult"+str(battle.ultimate_id))
				elif answer:
					if sounds and not quiet:sounds.play("counteredge")
				elif used:pass
				elif battle.ultimate>0.:battle.notify("绝式施展中",.497)
				else:battle.notify("蓄气　%d / %d"%[floori(battle.energy),battle.kit.cost if single else 100],.62)
		"dash":
			if battle and page=="" and battle.step(dir()):
				if sounds and not quiet:sounds.play("dash")
	need_refresh=true
	panel.queue_redraw()

# Resolve a modifier chord before the next combat step. A standalone shift
# is flushed at key-up or at the next physics tick, whichever comes first.
func commit_shift():
	if not shift_pending:return
	shift_pending=false
	if not suspended_keys and battle and page=="" and not battle.ended:
		shift_spent=true
		action("dash")

func keyboard(e:InputEventKey):
	var code=e.keycode
	if e.physical_keycode in MOVEMENT or code==KEY_NONE or code==KEY_UNKNOWN:code=e.physical_keycode
	if (code==KEY_NONE or code==KEY_UNKNOWN) and e.key_label:code=e.key_label
	if (code==KEY_NONE or code==KEY_UNKNOWN) and e.unicode>0 and e.unicode<128:code=String.chr(e.unicode).to_upper().unicode_at(0)
	if not e.pressed:
		if code==KEY_SHIFT:
			commit_shift()
			shift_spent=false
		keys.erase(code)
		return
	if not e.echo and not e.ctrl_pressed and not e.meta_pressed and not suspended_keys and video.available:
		if code==KEY_F11 or e.alt_pressed and code in [KEY_ENTER,KEY_KP_ENTER]:
			action("fullscreen")
			return
	if suspended_keys or e.ctrl_pressed or e.alt_pressed or e.meta_pressed:return
	if not suspended_keys and code in MOVEMENT and battle and not battle.ended and page=="":keys[code]=true
	if e.echo:return
	if page!="" or code not in MOVEMENT:clear_pointer()
	if page=="manual":
		if code in [KEY_ESCAPE,KEY_P,KEY_ENTER,KEY_KP_ENTER]:leave_manual()
		elif code in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_TAB]:
			page_turn(-1 if code==KEY_PAGEUP or code==KEY_TAB and e.shift_pressed else 1)
		elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			var shift=-1 if code==KEY_LEFT else 1 if code==KEY_RIGHT else -2 if code==KEY_UP else 2
			manual_slot=posmod(manual_slot+shift,UI.Manual.PAGES[manual_group].size())
			panel.queue_redraw()
		return
	if page=="exit_game":
		if code in [KEY_ESCAPE,KEY_P]:action("cancel_exit")
		elif code in [KEY_ENTER,KEY_KP_ENTER]:action("confirm_exit")
		return
	if page=="lineage":
		if code in [KEY_K,KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_P]:action("lineage_back")
		elif code in [KEY_LEFT,KEY_RIGHT,KEY_PAGEUP,KEY_PAGEDOWN,KEY_TAB]:
			page_turn(-1 if code in [KEY_LEFT,KEY_PAGEUP] or code==KEY_TAB and e.shift_pressed else 1)
		return
	if code==KEY_K and battle:
		action("lineage")
		return
	if native_exit and code==KEY_Q and page in ["pause","ending"]:
		action("exit")
		return
	if choose_key(code):return
	if code==KEY_V:
		action("sound")
		return
	if code in [KEY_ESCAPE,KEY_P]:
		if page=="map":action("mapback")
		elif page=="bestiary":action("bookback")
		elif page=="statistics":action("summaryback")
		elif page=="attributes":action("attributes_back")
		elif page=="realms":action("realm_back")
		elif page=="" and not battle:action("exit")
		elif page in ["ending","crossroad"]:return
		elif page=="":action("pause")
		elif page=="codex":action("see")
		else:action("close")
		return
	if code in [KEY_ENTER,KEY_KP_ENTER]:
		if page=="realms":action("realm_back")
		elif page=="inventory" and forging:action("refine")
		elif page=="attributes":action("attributes_back")
		elif page=="ending":action("retry")
		elif page=="pause":action("close")
		elif page=="" and not battle:action("enter")
		return
	if page=="" and not battle and code==KEY_SPACE:
		action("enter")
		return
	if code==KEY_H and page in ["","pause","treasure","upgrade"]:
		action("close" if page=="upgrade" else "insight")
		return
	if code==KEY_B and page=="upgrade" and battle.kit.boxes:
		action("box")
		return
	if code==KEY_C:
		if page=="realms":
			action("realm_back")
			return
		action("attributes_back" if page=="attributes" else "attributes")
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
	if page=="inventory":
		if forging and code in [KEY_E,KEY_Q,KEY_SPACE,KEY_F]:return
		if code==KEY_F:action("seek")
		elif code==KEY_E:action("single")
		elif code==KEY_SPACE:action("burst")
		elif code==KEY_Q:action("form")
		elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB]:
			var jump=(-5 if code==KEY_UP else 5 if code==KEY_DOWN else -1 if code==KEY_LEFT else 1)
			var ids=tab_order
			var index=ids.find(selected)
			if not ids.is_empty():selected=ids[posmod(index+jump,ids.size())]
			bag_page=floori(ids.find(selected)/float(PAGESIZE))
			panel.queue_redraw()
		# Casting can close the inventory. Consume this input on the page
		# where it began so the same event cannot spend a pursuit or echo.
		return
	if page!="":return
	if code==KEY_SHIFT:
		if not shift_spent:shift_pending=true
		return
	if code==KEY_TAB and (shift_pending or e.shift_pressed):
		shift_pending=false
		if not shift_spent:action("next",-1)
		return
	if code==KEY_F and battle.ridge.near(battle)>=0:action("challenge")
	if code==KEY_R:action("next",-1)
	if code==KEY_SPACE:action("dash" if easy else "burst")
	if code==KEY_Q:action("form")
	if code in [KEY_1,KEY_2,KEY_3,KEY_4]:action("form",code-KEY_1+1)
	if code==KEY_0:action("form",0)
	if code==KEY_TAB:action("next",1)
	if code==KEY_E:action("single")

func press(index:int,pos:Vector2,finger:bool):
	clear_pointer()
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
	if target and tap[1]==target[1] and tap[2]==target[2] and tap[0].is_equal_approx(target[0]):
		action(tap[1],tap[2])

func _input(e:InputEvent):
	if not ready_for_play:return
	if e is InputEventKey:keyboard(e)
	elif e is InputEventScreenTouch:
		clear_pointer()
		touch=true
		if e.pressed:press(e.index,e.position,true)
		else:release(e.index,e.position,e.canceled)
	elif e is InputEventScreenDrag:
		clear_pointer()
		if e.index==held:cursor=local_point(e.position)
	elif e is InputEventMouseButton:
		if e.pressed:clear_pointer()
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and not page:action("dash" if easy else "burst")
		if e.pressed and page in ["inventory","bestiary","manual","lineage"] and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:page_turn(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		if e.pressed and battle and not page and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			action("next",-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		if e.button_index==MOUSE_BUTTON_LEFT:
			if e.pressed:press(-2,e.position,false)
			else:release(-2,e.position,e.canceled)
	elif e is InputEventMouseMotion:
		panel.hot=local_point(e.position)
		if held==-1 and taps.is_empty() and not e.button_mask and e.device!=InputEvent.DEVICE_ID_EMULATION:
			panel.notes.move(panel.hot)
		else:panel.notes.cancel()
		if page in CHOICES and not touch:
			var entry=panel.hit(panel.hot)
			if entry and entry[1] in [CHOICES[page],"offer_reactions"]:
				choice=entry[2]
				show_focus=true
		if held==-2:cursor=panel.hot
		panel.queue_redraw()

func close_desktop():
	if not ready_for_play:return
	take_notes()
	save()
	ready_for_play=false
	set_process(false)
	set_physics_process(false)
	sounds.retire()
	finish_shutdown(Time.get_ticks_msec()+150)

func finish_shutdown(deadline:int):
	# On a frame that has just stalled, a SceneTree timer can consume
	# time from before the final audio buffer was released.
	var ms=deadline-Time.get_ticks_msec()
	if ms<=0:
		get_tree().quit()
		return
	get_tree().create_timer(ms*.001,true,false,true).timeout.connect(finish_shutdown.bind(deadline))

func _exit_tree():
	if sounds:sounds.hush()

func _notification(what:int):
	if not ready_for_play:return
	if what in [NOTIFICATION_WM_MOUSE_EXIT,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		clear_pointer()
	if automated:return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and OS.get_name()=="Windows":
		close_desktop()
		return
	if what==NOTIFICATION_APPLICATION_FOCUS_IN:
		suspended_keys=false
		sounds.score.switch_focus(false)
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		suspended_keys=true
		sounds.hush()
		sounds.score.switch_focus(true)
		reset()
		if battle and not battle.ended and page=="":modal("pause")

func inspect():
	if battle.ended:return
	if battle.transit:keep()
	if battle.kit.gate>=0:modal("crossroad")
	# Boxes and insights live in the HUD. Only the guardian can stop combat.

func advance(delta:float,motion:Vector2):
	battle.tick(delta,motion)
	if easy:
		var command=helper.next_action(battle)
		if command:action(command)
	var strike_sound=display.stage.impact.read(display.stage,battle)
	if sounds and not quiet:sounds.events(battle,strike_sound)
	inspect()

func _physics_process(delta:float):
	if not ready_for_play or automated:return
	commit_shift()
	delay=maxf(.0,delay-delta)
	if not battle or page!="":return
	if battle.ended:
		outro+=delta
		battle.fade_ink(delta)
		if outro>(.14 if low else 1.113 if battle.won else .511):
			best=maxi(best,battle.kills)
			new_peak=battle.max_chain>best_chain
			best_chain=maxi(best_chain,battle.max_chain)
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
		display.stage.motion.invalidate()
		battle.freeze=maxf(0.,battle.freeze-delta)
		battle.shake*=.857
	else:
		display.stage.motion.capture(battle)
		advance(delta,dir())
	need_refresh=true

func _process(delta:float):
	if ready_for_play and panel.notes.tick(delta):panel.queue_redraw()
	if automated:return
	if ready_for_play:sounds.score.mix(delta,battle,page,not no_music,not quiet)
	if not ready_for_play:return
	if not battle and page=="" and not low:
		menu_time+=delta
		refresh(1.,need_refresh)
	elif battle and page=="" and not battle.ended:
		# Smooth the camera and bodies on every display frame. Never run
		# gameplay, loot or collision checks in this presentation loop.
		if need_refresh or battle.freeze<=0.:
			refresh(Engine.get_physics_interpolation_fraction(),need_refresh)
	elif need_refresh:refresh()
