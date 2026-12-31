extends RefCounted
## A presentation-only layer. Drawn text registers its actual measured glyph
## bounds next to the normal click regions. Notes never join the action list.
const Manual=preload("res://scripts/manual.gd")
const Gear=preload("res://scripts/loadout.gd")
const WAIT=.16
const OFFSET=Vector2(-200.,-200.)
const WIDTH=548.
const HEIGHT=178.
const CARD_PAGES=["treasure","upgrade","crossroad"]
const SUBTITLE={"简易":"走位拆招","妖物":"妖阵交锋","指引":"招式释义","地图":"山中机缘","妖谱":"妖阵交锋","战绩":"人物属性","兵招冷却":"人物属性","护体挡伤":"人物属性","小笺":"随时查阅","难度":"妖阵交锋","暂停":"随时查阅","整理":"法宝出招","宝图":"法宝出招"}

var lexicon=RegEx.new()
var categories={}
var known_arts={}
var listing=false
var pointer=OFFSET
var active=false
var visible=false
var clock=.0
var word=""
var value=-1
var source=Rect2()
var paper=Rect2()
var copy=[]
var reading=false
var item_id=-1
var next_word=""
var next_id=-1
var next_region=Rect2()
var priority=-1
var under=Rect2()
var accent=Color.TRANSPARENT

func _init():
	for i in Gear.INSIGHTS.size():known_arts[Gear.INSIGHTS[i][0]]=["心法",i]
	for i in Gear.BOONS.size():known_arts[Gear.BOONS[i][0]]=["神通",i]
	var all=PackedStringArray()
	for i in Manual.PAGES.size():
		for label in Manual.PAGES[i]:
			all.append(label)
			categories[label]=Manual.TITLES[i]
	for alias in Manual.ALIASES:
		if not alias in all:all.append(alias)
	# Longest match first, so 绝式蓄气 and 领招合击 each name one property.
	var patterns=Array(all)
	patterns.sort_custom(func(a,z):return a.length()>z.length())
	lexicon.compile("|".join(patterns))

func forget():
	visible=false
	clock=.0
	word=""
	value=-1
	source=Rect2()
	paper=Rect2()
	if not copy.is_empty():copy=[]

func cancel():
	active=false
	pointer=OFFSET
	reading=false
	forget()

func move(at:Vector2):
	pointer=at
	active=Rect2(.0,.0,1600.,900.).has_point(at)
	if not active or not source.has_point(at):forget()

func tick(delta:float)->bool:
	# Menus do not refresh continually. Queue exactly one redraw when the
	# pointer has lingered long enough. This clock never advances gameplay.
	if not active or word.is_empty() or clock>=WAIT:return false
	clock+=delta
	return clock>=WAIT

func begin(g):
	listing=false
	reading=active and g.page!="manual" and g.held==-1 and g.taps.is_empty() and not g.suspended_keys
	item_id=-1
	priority=-1
	next_word=""
	next_id=-1
	next_region=Rect2()
	under=Rect2()
	if not reading:forget()

func area(zone:Rect2,key:String,index:int=-1,rank:int=2):
	if not reading or rank<priority or not zone.has_point(pointer):return
	next_word=key
	next_id=index
	next_region=zone
	priority=rank

func button(g,zone:Rect2,id:String,v:int):
	if not reading or not zone.has_point(pointer):return
	match id:
		"pause":area(zone,"暂停")
		"sort":area(zone,"整理")
		"manual":area(zone,"双重劫雷" if g.page=="settings" else "小笺",-1,12)
		"guide","codex":area(zone,"指引")
		"controls":area(zone,"简易")
		"tempest":area(zone,"难度",-1,12)
		"bestiary":area(zone,"妖谱")
		"beast":area(zone,"妖物",v,12)
		"statistics":area(zone,"战绩")
		"map":area(zone,"地图")
		"attributes":area(zone,"气血")
		"realms":area(zone,"境界")
		"lineage":area(zone,"相生")
		"box","bag":
			if g.battle.kit.boxes:area(zone,"金匣" if g.battle.kit.golden() else "宝匣")
			else:area(zone,"法宝")
		"see":area(zone,"法宝")
		"insight":area(zone,"心法")
		"form":area(zone,"兵招",v,12)
		"lead":area(zone,"领招")
		"seek","find_mark":area(zone,"寻宝",-1,13)
		"single":area(zone,"单放")
		"dash":area(zone,"破阵" if g.battle.pack.opportunity>=0 else "瞬步")
		"burst":
			area(zone,"追剑" if g.page=="" and g.battle.pursuit_ready else "齐鸣")
		"reroll":area(zone,"换一批",-1,12)
		"forge","refine":area(zone,"指定升阶",-1,12)
		"select":area(zone,"宝图",v)
		"take":area(zone,"宝图",g.battle.kit.reserve[v])
		"study":area(zone,"心法",g.battle.kit.insight[v])
		"boon":area(zone,"神通",Gear.Road.BOON_ORDER[g.battle.kit.gate]*3+v)
		"hunt":area(zone,"精英",v)
		"challenge","huntbook":area(zone,"精英")
		"track":area(zone,"地标",v,12)
		"sand":area(zone,"驿台")
		"byway":area(zone,"战帖" if v==0 else "灵泉",-1,12)

func label(at:Vector2,span:float,s:String,pt:int,face:Font,c:Color):
	# Test the line first. Numbers, off-pointer labels and all combat
	# frames without a mouse do no dictionary searches or shaping here.
	if not reading or s.length()<2 or pt>46 or absf(pointer.y-at.y)>pt*.64+2.:return
	if pointer.x<at.x-3. or pointer.x>at.x+span+3.:return
	if listing:
		# Only match standalone names on the learned list. A spear called
		# 破军戟, for example, must never open the 破军 insight by mistake.
		var pos=0
		for part in s.split("　"):
			if part in known_arts:
				var start=face.get_string_size(s.left(pos),HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
				var width=face.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
				var box=Rect2(at.x+start,at.y-.6*pt,width,pt*1.2)
				if box.grow(3.).has_point(pointer):
					var entry=known_arts[part]
					area(box.grow(3.),entry[0],entry[1],12)
					under=box
					accent=c
					return
			pos+=part.length()+1
	for token in lexicon.search_all(s):
		var start=face.get_string_size(s.left(token.get_start()),HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
		var finish=face.get_string_size(s.left(token.get_end()),HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
		var box=Rect2(at.x+start,at.y-.6*pt,finish-start,pt*1.2)
		if not box.grow(3.).has_point(pointer):continue
		var key=token.get_string()
		key=Manual.ALIASES.get(key,key)
		var relic=item_id if key in ["绝式","合招","领招","常招","冷却","升阶"] else next_id if key==next_word else -1
		area(box.grow(3.),key,relic,10)
		if key!=next_word:return
		under=box
		accent=c
		return

func choose(g,buttons:Array,dims:Vector2)->Rect2:
	var canvas=Vector2(1600.,900.)
	var margin=Vector2(19.,18.)
	var mid=source.get_center()
	var left_top=mid-dims*.5
	var edge=canvas-margin-dims
	var gap=16.
	var south=Vector2(left_top.x,source.end.y+gap)
	var north=Vector2(left_top.x,source.position.y-dims.y-gap)
	var east=Vector2(source.end.x+gap,left_top.y)
	var west=Vector2(source.position.x-dims.x-gap,left_top.y)
	var places=[south,north,east,west]
	if g.page in CARD_PAGES and mid.y>251.:
		# Keep every offer, its name and its buttons visible.
		places.push_front(Vector2(800.-dims.x*.5,248.-dims.y))
	elif g.page=="inventory":
		# Float on the printed description. Preserve the whole selection
		# grid, related relics, top tabs and the bottom cast controls.
		var y=560.-dims.y
		if mid.x>=852. and mid.y<577.:
			if mid.y<375.:y=385.
			elif mid.y<489.:y=370.-dims.y
			else:y=485.-dims.y
		places.push_front(Vector2(1175.-dims.x*.5,y))
	elif g.page=="settings" and word=="双重劫雷":
		places.push_front(Vector2(1151.,35.))
	elif g.page=="settings" and word=="难度":
		places.push_front(Vector2(1104.,340.))
	elif g.page=="settings" and mid.y<303.:
		places.push_front(Vector2(1104. if mid.x>800. else 22.,257.))
	elif g.page=="lineage":
		places.push_front(Vector2(873. if mid.x<800. else 181.,clampf(left_top.y,163.,481.)))
	elif g.page=="" and g.battle:
		# Keep the battle centre readable. Side notes stay close to their
		# source and clear of the combo seal or the thumb buttons.
		if mid.x<465.:places.push_front(Vector2(22.,maxf(337.,south.y)))
		elif mid.x>1135.:
			places.push_front(Vector2(1578.-dims.x,clampf(north.y,203.,554.)))
		else:places.push_front(Vector2(800.-dims.x*.5,south.y if mid.y<440. else north.y))
	elif g.page=="" and mid.y>740.:
		places.push_front(Vector2(508. if not g.milestone else 692.,748.-dims.y))
	elif g.page=="attributes" and mid.y<446.:
		places.push_front(Vector2(896. if mid.x<706. else 155.,472.))
	# Include corners even for a wide label or an extremely short letterbox.
	places.append_array([margin,edge,Vector2(margin.x,edge.y),Vector2(edge.x,margin.y)])
	var best=INF
	var chosen=Rect2()
	for spot in places:
		var rect=Rect2(spot.clamp(margin,edge).round(),dims)
		if rect.grow(7.).intersects(source):continue
		var score=.0
		for button in buttons:score+=rect.intersection(button[0]).get_area()
		if g.page=="" and g.battle:
			score+=8.*rect.intersection(Rect2(589.,316.,422.,338.)).get_area()
		if score<best:
			chosen=rect
			best=score
			if score==.0:break
	return chosen

func finish(ui):
	if not reading or next_word.is_empty():
		reading=false
		forget()
		return
	reading=false
	if word!=next_word or value!=next_id or not source.intersects(next_region):
		forget()
		word=next_word
		value=next_id
	source=next_region
	if under.has_area():
		var y=under.end.y+1.
		var dye=ui.GOLD if accent.get_luminance()>.48 else ui.VERMILION
		ui.draw_dashed_line(Vector2(under.position.x,y),Vector2(under.end.x,y),Color(dye,.9),1.6,4.2)
	if clock<WAIT:return
	copy=Manual.read(ui.g,word,value)
	if copy.is_empty():return
	# A very long attack note gets a second line. The line beneath it
	# always remains a live value or a concrete next step.
	var width=606. if ui.page=="inventory" else 474. if ui.page=="settings" else WIDTH
	if ui.page=="settings" and word=="双重劫雷":width=427.
	var split=ui.FONT.get_string_size(copy[1],HORIZONTAL_ALIGNMENT_LEFT,-1,23).x>width-47.
	var line_size=floori((width-56.)/23.)
	var lines=ui.lines_for(copy[1],line_size,23) if split else PackedStringArray([copy[1]])
	var extra=31.*(lines.size()-1)
	paper=choose(ui.g,ui.actions,Vector2(width,HEIGHT+extra))
	if not paper.has_area():return
	visible=true
	draw(ui,lines)

func draw(ui,lines:PackedStringArray):
	var origin=paper.position
	var x=origin.x
	var y=origin.y
	var edge=paper.end
	var width=paper.size.x
	var cat=categories.get(word,SUBTITLE.get(word,"招式释义"))
	ui.bevel(Rect2(origin+Vector2(2.,6.),paper.size),Color(ui.DEEP,.29),Color.TRANSPARENT,12.)
	ui.bevel(paper,ui.DEEP,ui.GOLD,12.,1.66)
	ui.bevel(paper.grow(-6.),Color.TRANSPARENT,Color(ui.GOLD,.41),9.,1.)
	ui.ink_band(Rect2(x+19.,y+13.,37.,36.),ui.VERMILION)
	ui.stamp(x+37.,y+31.,"诀",26,ui.SHELL,30.,ui.BRUSH)
	ui.text(x+68.,y+30.,copy[0],30,ui.PALE,width-222.,ui.BRUSH)
	ui.stamp(edge.x-81.,y+31.,cat,19,ui.DIM,113.)
	ui.inlay(Vector2(edge.x-24.,y+31.),3.54,ui.GOLD)
	ui.stroke_line(x+22.,y+55.,edge.x-22.,y+55.,Color(ui.GOLD,.33),1.)
	var row=y+78.
	for phrase in lines:
		ui.text(x+24.,row,phrase,23,ui.SHELL,width-47.)
		row+=31.
	ui.text(x+24.,row,copy[2],23,ui.SHELL,width-47.)
	ui.solid(x+21.,edge.y-47.,width-42.,32.,Color(ui.BLUE,.097))
	ui.text(x+29.,edge.y-31.,copy[3],21,ui.BLUE,width-58.)
