extends SceneTree
## Inventory-only fixtures. Opening a marked page, changing the target and
## reading a reaction must not roll a reward, schedule a strike or spend dust.
const Battle=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/loadout.gd")
const Gate=preload("res://scripts/waystone.gd")
const Game=preload("res://scripts/game.gd")
var world=preload("res://scripts/valley.gd").new()
var g
var checked=0
var arrived=0

func _initialize():
	call_deferred("run")

func unique(k):
	assert(k.reserve.size() in [1,2,3])
	for pick in k.reserve:
		assert(pick<k.BARE and k.reserve.count(pick)==1 and k.level[pick]<k.MAX_TIER)

func distribution():
	assert(Gear.BARE==54 and Gear.Sets.SETS.size()==18 and Gear.Links.COUNT==16)
	for marks in [Gear.NAMES,Gear.USE,Gear.ROLES,Gear.SECOND,Gear.LAST]:
		assert(marks.size()==Gear.BARE)
	for marks in [Gear.SHORT,Gear.ACT,Gear.RELEASE]:
		assert(marks.size()==Gear.BARE+1)
	assert(Gear.SHORT[Gear.BARE]=="佩剑" and Gear.NAMES[42]=="七星灯")
	var groups=[]
	for index in Gear.Sets.SETS.size():
		var ids=Gear.Sets.SETS[index]
		assert(ids.size()==3 and Gear.Sets.NAMES[index] and Gear.Sets.TIPS[index])
		for id in ids:
			assert(Gear.Sets.of(id)==index and id not in groups)
			groups.append(id)
	assert(groups.size()==54)
	for target in Gear.BARE:
		for sample in 12:
			var k=Gear.new(211*sample+target)
			var owned=(target+37)%Gear.BARE
			if sample>0:k.learn_item(owned)
			if sample>=4:
				for j in range(1,10):k.learn_item((target+j)%Gear.BARE)
			if sample>=8:
				for j in range(11,43):k.learn_item((target+j)%Gear.BARE)
			k.found()
			k.found()
			var before=k.roll.state
			assert(not k.seek(-1,0) and not k.seek(Gear.BARE,0))
			assert(k.seek(target,0) and not k.seek(target,0))
			assert(k.roll.state==before and k.dust==3 and not k.reserve and not k.level[target])
			if sample>0:assert(not k.seek(owned,0))
			assert(k.draw_items())
			unique(k)
			var current=k.reserve.duplicate()
			var state=k.roll.state
			assert(k.draw_items() and k.reserve==current and k.roll.state==state)
			if target in k.reserve:
				arrived+=1
				assert(k.seek_ready())
			else:
				assert(k.seek_left==1 and not k.seek_ready())
				assert(not k.seek((target+44)%Gear.BARE,0))
				if sample%3==0:
					assert(k.refresh())
					assert(k.seek_ready() or k.seek_left==1)
				if not k.seek_ready():
					assert(k.take(0)>=0 and k.seek_left==1)
					assert(k.draw_items() and k.seek_ready())
			unique(k)
			var slot=k.reserve.find(target)
			assert(slot>=0 and not k.level[target])
			var dust=k.dust
			var boxes=k.boxes
			for i in 2:
				var old=k.reserve.duplicate()
				assert(k.refresh() and k.seek_ready() and k.reserve[slot]==target)
				assert(k.boxes==boxes and k.dust==dust-i-1 and k.reserve!=old)
				unique(k)
			var chosen=slot if sample%2==0 else (slot+1)%k.reserve.size()
			assert(k.take(chosen)>=0 and bool(k.level[target])==(chosen==slot))
			assert(k.seek_id==-1 and k.seek_left==0 and not k.seek(target,0))
			assert(k.seek((target+53)%Gear.BARE,1) or k.level[(target+53)%Gear.BARE]>0)
			checked+=1
	assert(arrived>0 and arrived<checked)

func deferred():
	var k=Gear.new(77)
	k.learn_item(1)
	k.found()
	k.found()
	assert(k.draw_items())
	var held=k.reserve.duplicate()
	var missing=[]
	for id in Gear.BARE:
		if id not in k.reserve and not k.level[id]:missing.append(id)
	assert(not k.seek(held[0],0))
	assert(k.seek(missing[-1],0) and k.seek(missing[-2],0))
	assert(k.draw_items() and k.seek_left==2 and k.reserve==held)
	assert(k.refine(1)==1 and k.seek_left==2 and not k.reserve and k.dust==1)
	assert(k.award(missing[-2])==missing[-2] and k.seek_id==-1)
	assert(not k.seek(missing[-1],0) and k.seek(missing[-1],1))
	# The second box is deliberately gilded and the first draft has
	# already missed. Refining another relic still resolves the offer.
	for choose in 2:
		k=Gear.new(252)
		k.learn_item(15)
		k.found()
		while not k.golden():k.discovered+=1
		assert(k.seek(53,0))
		k.seek_left=1
		assert(k.draw_items() and k.seek_ready())
		if choose:
			assert(k.take(k.reserve.find(53))==53 and k.level[53]==2)
		else:
			assert(k.refine(15)==15 and k.level[15]==3 and k.level[53]==0)
		assert(k.gold_count==1 and k.seek_id==-1 and not k.boxes)
	# Emptying the entire five-tier pool must leave a legitimate final pick.
	k=Gear.new(112)
	for i in range(Gear.BARE-1):
		for j in k.MAX_TIER:k.learn_item(i)
	k.found()
	assert(k.seek(53,3) and k.draw_items() and k.seek_ready() and k.reserve==[53] and not k.can_refresh())
	assert(k.take(0)==53 and k.capacity()==4)

func preservation():
	var b=Battle.new(world,4213)
	b.chapter=1
	b.victories=1
	b.fastest=12.
	b.kit.boons=[0]
	b.kit.learn_item(42)
	b.kit.learn_item(2)
	b.kit.found()
	b.kit.found()
	b.weave.uses[8]=17
	b.weave.damage[8]=2766
	b.counts[42]=127
	b.counts[54]=345
	b.ultimate_id=42
	b.volley=[0,42,54]
	var k=b.kit
	assert(k.seek(53,0))
	for left in [2,1,0]:
		k.seek_left=left
		k.reserve=[1,3,53] if not left else [1,2,3]
		var fresh=Gate.snapshot(b)
		var previous=fresh.duplicate(true)
		var restored=Gate.restore(world,fresh)
		assert(restored and fresh==previous)
		var other=restored.kit
		assert(other.level==k.level and other.reserve==k.reserve and other.roll.state==k.roll.state)
		assert(other.seek_chapter==0 and other.seek_left==left and other.seek_id==53)
		assert(restored.weave.snapshot()==b.weave.snapshot() and restored.counts==b.counts and restored.volley==b.volley)
		assert(restored.ultimate_id==42 and other.seek_ready()==(left==0))
		assert(other.can_seek(52,1)==(left==2))
		if left==0:
			assert(other.refresh() and other.reserve[2]==53)
			assert(other.take(2)==53 and other.seek(52,1))
		for bad in [[54,1,0],[1,-1,1],[53,3,0],[53,1,2],[42,1,0],[53,1,-1],[53,.5,0],[-1,1,0],[],null]:
			var edited=fresh.duplicate(true)
			edited.seeking=bad
			assert(Gate.restore(world,edited)==null)
		var invalid=fresh.duplicate(true)
		invalid.seeking=[53,0 if left else 1,0]
		assert(not Gate.restore(world,invalid))
		invalid=fresh.duplicate(true)
		invalid.erase("relic_slots")
		assert(not Gate.restore(world,invalid))
		invalid.erase("seeking")
		assert(not Gate.restore(world,invalid))
		invalid=fresh.duplicate(true)
		invalid.resonance.counts.resize(8)
		assert(not Gate.restore(world,invalid))

func key(code:int):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code
		e.physical_keycode=code
		e.pressed=down
		Input.parse_input_event(e)
		Input.flush_buffered_events()

func press(action:String,value:int=-1,finger=false):
	await process_frame
	for a in g.panel.actions:
		if a[1]!=action or a[2]!=value:continue
		var point=a[0].position+Vector2(68.,23.) if action=="recipe" else a[0].get_center()
		var where=g.frame.get_global_transform_with_canvas()*point
		for down in [true,false]:
			var e=InputEventScreenTouch.new() if finger else InputEventMouseButton.new()
			if finger:e.index=1
			else:e.button_index=MOUSE_BUTTON_LEFT
			e.position=where
			e.pressed=down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
		await process_frame
		return
	assert(false,"Missing "+action+" in "+g.page+" value "+str(value))

func interaction(finger:bool):
	g.touch=finger
	g.begin(17)
	var b=g.battle
	var k=b.kit
	k.learn_item(10)
	k.found()
	k.reserve=[13,14,52]
	var state=k.roll.state
	var old_energy=b.energy
	g.open_box()
	g.delay=.0
	g.choice=2
	g.show_focus=true
	await press("lineage",-1,finger)
	assert(g.page=="lineage" and g.lineage_page==1)
	key(KEY_LEFT)
	assert(g.lineage_page==0)
	await press("turn",1,finger)
	await press("recipe",Gear.Links.EAGLE,finger)
	assert(g.page=="inventory" and g.selected==45 and g.bag_page==3)
	if finger:await press("seek",-1,true)
	else:key(KEY_F)
	assert(k.seek_id==45 and k.seek_left==2 and k.roll.state==state and k.dust==3 and k.boxes==1)
	await press("manual",-1,finger)
	await press("topic",1,finger)
	await press("term",8,finger)
	assert(g.page=="manual" and Game.UI.Manual.PAGES[g.manual_group][g.manual_slot]=="寻宝")
	await press("manual_back",-1,finger)
	await press("close",-1,finger)
	assert(g.page=="treasure" and g.choice==2 and g.show_focus and k.reserve==[13,14,52])
	g.delay=.0
	await press("take",2,finger)
	assert(k.level[52]==1 and k.seek_id==45 and k.seek_left==2)
	g.action("see")
	assert(g.tab_order.size()==54)
	for i in range(1,4):
		var difference=i-g.bag_page
		await press("turn",difference,finger)
		assert(g.bag_page==i)
	await press("select",53,finger)
	assert(g.selected==53)
	await press("find_mark",-1,finger)
	assert(g.selected==45 and k.seek_left==2)
	assert(g.panel.items.size()==54)
	for i in 54:
		assert(g.panel.items[i] and g.panel.items[i].get_size()==Vector2(384,384))
	for via in ["attributes","statistics"]:
		g.action(via)
		g.action("lineage")
		g.action("recipe",Gear.Links.EAGLE)
		assert(g.page=="inventory" and g.selected==45 and g.prev_bag=="")
	g.action("close")
	assert(g.page=="" and b.time==.0 and b.energy==old_energy)

func follow_choices():
	g.touch=false
	g.begin(9)
	var b=g.battle
	var k=b.kit
	k.learn_item(53)
	k.found()
	k.reserve=[18,5,52]
	k.seek_id=52
	k.seek_left=0
	k.seek_chapter=0
	g.action("pause")
	g.action("see")
	g.action("select",52)
	await press("box",52)
	assert(g.choice==2 and g.show_focus and k.reserve[g.choice]==52)
	key(KEY_R)
	assert(g.choice==2 and k.reserve[g.choice]==52)
	g.delay=.0
	key(KEY_F)
	assert(g.page=="inventory" and g.forging)
	assert(Gear.NAMES[52] in Game.UI.Manual.read(g,"指定升阶")[2])
	g.action("close")
	assert(g.page=="treasure" and g.choice==2 and k.seek_ready())
	g.delay=.0
	key(KEY_SPACE)
	assert(k.level[52]==1 and not k.level[18] and k.seek_id==-1 and g.page=="pause")
	g.action("see")
	g.action("select",52)
	g.action("lead")
	assert(g.page=="pause" and k.focus==52)
	k.pending=1
	g.open_study()
	g.choice=1
	g.action("attributes")
	g.action("lineage")
	g.action("recipe",Gear.Links.STAR)
	g.action("close")
	assert(g.page=="upgrade" and g.choice==1)
	g.action("close")
	assert(g.page=="pause")
	# A completed terrain reaction must find the owned alternative.
	k.learn_item(19)
	g.action("lineage")
	g.action("recipe",Gear.Links.FROST)
	assert(g.page=="inventory" and g.selected==19)
	g.action("close")
	g.begin(91)
	k=g.battle.kit
	k.learn_item(1)
	k.found()
	k.reserve=[19,5,34]
	g.open_box()
	g.choice=0
	g.action("lineage")
	g.action("recipe",Gear.Links.SHATTER)
	assert(g.selected==19)
	g.action("close")
	g.action("lineage")
	await press("ingredient",34)
	assert(g.selected==34 and g.page=="inventory")
	g.action("close")
	assert(g.page=="treasure" and g.choice==0 and k.boxes==1)
	await press("offer_reactions",2,true)
	assert(g.page=="lineage" and g.lineage_choice==2 and g.reaction_context()==34 and not k.level[34])
	g.action("lineage_back")
	assert(g.page=="treasure" and g.choice==2 and k.boxes==1)
	g.delay=.0
	g.action("take",2)
	k.found()
	g.action("pause")
	g.action("see")
	g.action("box")
	assert(g.page=="treasure" and g.choice==0)
	k.reserve=[13,14,21]
	assert(k.seek(45,0))
	k.resolve_seek(true)
	assert(k.seek_left==1 and "唤鹰哨" in Game.UI.Manual.read(g,"寻宝")[3])

func run():
	distribution()
	deferred()
	preservation()
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.easy=false
	g.quiet=true
	g.no_music=true
	await process_frame
	await interaction(false)
	await interaction(true)
	await follow_choices()
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS seeking ",checked," draws, first ",arrived,", locked offers, inventory, saves, pointer and touch")
	quit()
