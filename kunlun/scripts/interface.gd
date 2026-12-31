extends Control
## Text stays at interface resolution. Only the illustrated set goes through the camera.
const FONT=preload("res://assets/type/MountainKai.ttf")
const BRUSH=preload("res://assets/type/JiangBrush.ttf")
const LOGO=preload("res://assets/type/JiangGrass.ttf")
const Gear=preload("res://scripts/loadout.gd")
const INK=Color("122633")
const SLATE=Color("345260")
const GRAY=Color("415c64")
const DEEP=Color("101e28")
const VERMILION=Color("9f3526")
const EMBER=Color("e5653d")
const DARK_GOLD=Color("a9713b")
const GOLD=Color("ebbe73")
const PALE=Color("f9dea4")
const SHELL=Color("f8f3e1")
const PAPER=Color("e5e8da")
const BLUE=Color("88cfcd")
const DIM=Color("acc4c3")
var menu
var items=[]
var actions=[]
var hot=Vector2(-200,-200)
var b
var page=""
var g
var stage
var touch=false
const Manual=preload("res://scripts/manual.gd")
var notes=preload("res://scripts/margin_notes.gd").new()

func _ready():
	size=Vector2(1600.,900.)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	# The display face omits some punctuation and rare item names.
	# Resolve these in the matching Kai subset on all export platforms.
	if BRUSH.fallbacks.is_empty():BRUSH.set_fallbacks([FONT])
	for n in Gear.BARE:
		items.append(load("res://assets/gear/%d.png"%n))

func draw_label(pos:Vector2,s:String,pt:int,c:Color=INK,center:bool=false,face:Font=FONT,hint:Color=Color.TRANSPARENT,limit:float=.0,term:String=""):
	if s=="":return
	var span=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	if limit>0 and span>limit:
		pt=maxi(16,floori(pt*limit/span))
		span=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	var loc=pos+Vector2(-span*.5 if center else 0.,(face.get_ascent(pt)-face.get_descent(pt))*.5)
	if hint.a>0:draw_string_outline(face,loc.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,5,hint)
	draw_string(face,loc.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,c)
	if notes.reading:notes.label(Vector2(loc.x,pos.y),span,s,pt,face,c)
	# Quiet dotted leaders on the first places a new player sees the
	# three core terms. Their width follows the same fitted text size.
	if term and not touch:
		var start=s.find(term)
		if start<0:return
		var offset=face.get_string_size(s.left(start),HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
		var phrase=face.get_string_size(term,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
		var a=Vector2(loc.x+offset+1.,pos.y+pt*.615).round()
		draw_dashed_line(a,a+Vector2(phrase-2.,.0),Color(DARK_GOLD,.746),1.83,3.5)

func stamp(x:float,y:float,s:String,sz:int,c:Color=INK,w:float=0.,face:Font=FONT,term:String=""):
	draw_label(Vector2(x,y),s,sz,c,true,face,Color.TRANSPARENT,w,term)
func text(x:float,y:float,s:String,sz:int,c:Color=INK,w:float=.0,face:Font=FONT):
	draw_label(Vector2(x,y),s,sz,c,false,face,Color.TRANSPARENT,w)
func stroke_line(x1:float,y1:float,x2:float,y2:float,c:Color,width:float=1.):
	draw_line(Vector2(x1,y1),Vector2(x2,y2),c,width)
func solid(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(x,y,w,h),c)
func keybox(r:Rect2,id:String,v:int=-1)->bool:
	actions.append([r,id,v])
	if notes.reading:notes.button(g,r,id,v)
	return not touch and r.has_point(hot)
func hit(p:Vector2):
	for i in range(actions.size()-1,-1,-1):
		var btn=actions[i]
		if btn[0].has_point(p):return btn
	return []
func style_box(r:Rect2,c:Color,border:Color,width:int=3):
	var trim=maxi(5,width+2)
	solid(r.position.x+trim,r.position.y,r.size.x-2*trim,r.size.y,c)
	solid(r.position.x,r.position.y+trim,trim,r.size.y-2*trim,c)
	solid(r.end.x-trim,r.position.y+trim,trim,r.size.y-2*trim,c)
	if border.a>0:draw_rect(r.grow(-trim),border,false,width)

func ink_band(r:Rect2,c:Color):
	var q=r.position
	var v=r.size
	var points=PackedVector2Array()
	for xy in [Vector2(.013,.062),Vector2(.041,.054),Vector2(.036,.019),Vector2(.243,.029),Vector2(.674,.016),Vector2(.953,.0),Vector2(.931,.039),Vector2(.997,.063),Vector2(.965,.528),Vector2(.985,.876),Vector2(.941,.916),Vector2(.991,.934),Vector2(.613,.943),Vector2(.853,.967),Vector2(.328,.959),Vector2(.019,1.),Vector2(.042,.941),Vector2(.0,.955),Vector2(.019,.244)]:
		points.append(q+xy*v)
	draw_colored_polygon(points,c)

func bevel(rect:Rect2,c:Color,border:Color,cut:float=8.,width:float=1.):
	var q=rect.position
	var v=rect.end
	var a=Vector2(cut,.0)
	var z=Vector2(.0,cut)
	var l=Vector2(q.x,v.y)
	var r=Vector2(v.x,q.y)
	var points=PackedVector2Array([q+a,r-a,r+z,v-z,v-a,l+a,l-z,q+z])
	if c.a>.0:draw_colored_polygon(points,c)
	if border.a>.0:
		points.append(q+a)
		draw_polyline(points,border,width,true)

func inlay(p:Vector2,r:float,c:Color):
	draw_primitive(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,r),p+Vector2(r,0),p+Vector2(0,-r)]),PackedColorArray([c]),PackedVector2Array())

func option(r:Rect2,id:String,s:String,main:bool=false,v:int=-1,enabled:bool=true,pt:int=30):
	var over=enabled and keybox(r,id,v)
	if not enabled and notes.reading:notes.button(g,r,id,v)
	var dark=main or over
	var bg=VERMILION if over else INK if main else Color("f6efe0") if enabled else Color(PAPER,.6)
	var edge=GOLD if dark else Color("9e7c51") if enabled else Color(GRAY,.22)
	var center=r.get_center()
	var chamfer=minf(10.,r.size.y*.142)
	if enabled:bevel(Rect2(r.position+Vector2(.0,4.),r.size),Color(DEEP,.185),Color.TRANSPARENT,chamfer)
	bevel(r,bg,INK if dark else Color(edge,.65),chamfer,1.5)
	bevel(r.grow(-5.),Color.TRANSPARENT,Color(edge,.76 if dark else .37),chamfer*.68,1.27)
	if enabled and r.size.x>s.length()*pt+53.:
		for side in [-1,1]:
			var p=center+Vector2(side*(r.size.x*.5-14.),.0)
			inlay(p,5.2 if dark else 4.1,edge)
	stamp(center.x,center.y,s,pt,SHELL if dark else (INK if enabled else Color(GRAY,.53)),r.size.x-24.)

func manual_link(x:float,y:float):
	option(Rect2(x,y,201.,58.),"manual","招式释义",false,-1,true,25)

func row(actions_list:Array,y:float,width:float=209.,height:float=78.):
	var x=800.-(.5*(width+20.)*actions_list.size())+10.
	for a in actions_list:
		option(Rect2(x,y,width,height),a[0],a[1],a.size()>2 and a[2],-1,true,31)
		x+=width+20.

func badge(p:Vector2,id:int,span:float=75.):
	if id<0:
		draw_line(p-Vector2(.156*span,0),p+Vector2(.156*span,0),Color(DIM,.75),2.)
		draw_line(p-Vector2(0,.156*span),p+Vector2(0,.156*span),Color(DIM,.75),2.)
	else:
		draw_texture_rect(items[id],Rect2(p-Vector2.ONE*span*.5,Vector2.ONE*span),false)
func gems(p:Vector2,r:int):
	for j in r:
		var a=p+Vector2((j-(r-1)*.5)*15.,0)
		draw_colored_polygon(PackedVector2Array([a+Vector2(-5.,0.),a+Vector2(0.,5.),a+Vector2(5.,0.),a+Vector2(0.,-5.)]),GOLD)
func time_text(seconds:float)->String:
	return "%02d:%02d"%[floori(seconds/60.),floori(seconds)%60]
func toggle(s:String,active:bool)->String:
	return s+("开" if active else "关")

func flourish(a:Vector2,z:Vector2,c:Color,weight:float):
	var span=z-a
	var m=a+span*.42
	var wide=span.orthogonal().normalized()*weight
	draw_primitive(PackedVector2Array([a,m-wide,z,m+wide]),PackedColorArray([c]),PackedVector2Array())

func title():
	for i in 98:
		var ratio=i/97.
		solid(i*10.,0.,10.08,900.,Color(DEEP,.946*(1.-smoothstep(.471,.959,ratio))))
	# Sweep points away from the raised sword. The seal is set below the lettering
	# so that the ends of the red sash can cross the silhouette freely.
	flourish(Vector2(76.,187.),Vector2(184.,181.),GOLD,1.31)
	inlay(Vector2(184.,181.),4.8,GOLD)
	stamp(318.,181.,"昆 仑  ·  六 境",30,PALE)
	inlay(Vector2(451.,181.),4.8,GOLD)
	flourish(Vector2(452.,181.),Vector2(566.,175.),GOLD,1.31)
	var saved_hard=g.milestone.get("tempest",false)
	if saved_hard or g.tempest:
		var mark="天劫"
		if not g.milestone.is_empty() and saved_hard!=g.tempest:mark=("续档" if saved_hard else "新局")+" · 天劫"
		var seal=Rect2(573.,159.,85. if mark=="天劫" else 153.,44.)
		ink_band(seal,Color(VERMILION,.951))
		var center=seal.get_center()
		stamp(center.x,center.y,mark,25,SHELL,seal.size.x-15.,BRUSH)
		notes.area(seal,"难度",-1,12)
	draw_set_transform(Vector2(70.,350.),-.055,Vector2.ONE)
	draw_label(Vector2(-1.,5.),"一念斩万妖",153,INK,false,LOGO,Color(DEEP,.452),652.)
	draw_label(Vector2(.0,.0),"一念斩万妖",153,SHELL,false,LOGO,Color(DEEP,.272),652.)
	draw_set_transform(Vector2.ZERO)
	flourish(Vector2(82.,442.),Vector2(607.,390.),Color(VERMILION,.947),4.17)
	flourish(Vector2(93.,446.),Vector2(546.,403.),Color(EMBER,.924),1.56)
	flourish(Vector2(129.,435.),Vector2(608.,393.),Color(PALE,.683),1.17)
	draw_set_transform(Vector2(647.,399.),.084,Vector2.ONE)
	ink_band(Rect2(-44.,-25.,88.,50.),VERMILION)
	draw_rect(Rect2(-38.,-19.,76.,38.),PALE,false,1.5)
	stamp(-.5,.0,"试剑",30,SHELL,.0,BRUSH)
	draw_set_transform(Vector2.ZERO)
	var r=Rect2(91.,494.,396.,110.)
	var over=keybox(r,"enter")
	ink_band(Rect2(r.position+Vector2(4.,6.),r.size),Color(DEEP,.738))
	ink_band(r,Color("c33f20") if over else VERMILION)
	bevel(r.grow(-12.),Color.TRANSPARENT,Color(GOLD,.885),8.,1.55)
	stamp(249.,550.,"再入山门" if not g.milestone.is_empty() else "拔剑入山",56,Color.WHITE if over else SHELL,0.,BRUSH)
	var cx=393. if over else 386.
	flourish(Vector2(cx,551),Vector2(cx+64.,551),PALE,4.44)
	flourish(Vector2(cx-3.,537),Vector2(cx+10.,564),GOLD,3.12)
	stroke_line(cx-18.,551.,cx+2.,551.,PALE,3.)
	inlay(Vector2(cx-17,551),4.1,GOLD)
	if g.milestone.is_empty():
		var line="剑枪掌符　·　五十四件法宝　·　约三十分钟"
		if g.easy:line="拖动走位　·　点按瞬步　·　自动出招" if touch else "WASD 走位　·　空格瞬步　·　自动出招"
		draw_label(Vector2(108.,645.),line,26,Color("f3e9ca"),false,FONT,Color(DEEP,.68),551.)
	else:
		var data=g.milestone.battle
		text(108.,644.,"续闯"+Gear.Road.CHAPTERS[data.chapter]+"　·　"+time_text(data.time)+"　·　法宝 %d 件"%g.milestone.kit.picked.size(),26,PALE,524.)
		var start=Rect2(496.,498.,177.,94.)
		var lit=keybox(start,"newrun")
		ink_band(start,VERMILION if lit else Color(INK,.861))
		stamp(582.,546.,"另起一局",30,SHELL)
	text(110.,696.,"I N K B O U N D     /     "+str(ProjectSettings.get_setting("application/config/version"))+"  HD    ·    万妖压境",19,Color(DIM,.879))
	var x=89.
	var menu=[["guide","招式与操作"],["bestiary","妖谱"],["settings","设置"],["credits","制作"]]
	if g.native_exit:menu.append(["exit","退出游戏"])
	for it in menu:
		var width=186. if it[0]=="guide" else 172. if it[0]=="exit" else 127.
		var h=keybox(Rect2(x,767.,width,89.),it[0])
		draw_label(Vector2(x+width*.5,810.),it[1],30,GOLD if h else PAPER,true,FONT,Color(DEEP,.9),width-11.)
		x+=width
		if it!=menu.back():stroke_line(x,798,x,823,Color(GOLD,.65),1.)

const LANDSCAPE=preload("res://assets/court/landscape.png")

func dim():
	solid(0.,0.,1600.,900.,Color("091720a8"))

# Ebonised roller with brass ferrules at the ends of the scroll.
func spindle(x:float,y:float,w:float):
	solid(x-8,y-4,w+16,10.,DEEP)
	solid(x-5,y-2,w+10.,2.,SLATE)
	solid(x-3,y+3,w+6,1.,DARK_GOLD)
	for side in [-1.,1.]:
		var ax=x+w*.5+(w*.5+8)*side
		var cap=Rect2(ax-13,y-8,26,16)
		style_box(cap,INK,Color.TRANSPARENT)
		solid(ax-7,y-7,14,14,DEEP)
		solid(ax-9,y-6,4,13,DARK_GOLD)
		solid(ax+5,y-6,4,13,DARK_GOLD)
		solid(ax-8,y-5,2,8,GOLD)
		solid(ax+6,y-5,2,8,GOLD)
		solid(ax-4,y-4,8,3,SLATE)

func board(label:String,w:float=1204.,h:float=688.):
	dim()
	var q=Vector2(800.-w*.5,450.-h*.5)
	var r=Rect2(q,Vector2(w,h))
	solid(q.x-5,q.y+7,w+10,h+10,Color(DEEP,.49))
	solid(q.x-2,q.y+3,w+4,h+4,Color(DEEP,.59))
	draw_texture_rect(LANDSCAPE,r,false,Color("fafbf7"))
	# The inner rice-paper field stays light behind text, including in short panels.
	solid(q.x,q.y,w,h,Color(SHELL,.178 if w>1100 else .288))
	for x in [q.x,r.end.x-6.]:
		solid(x,q.y,6,h,INK)
		solid(x+2,q.y,2,h,DARK_GOLD)
	for y in [q.y,r.end.y]:spindle(q.x,y,w)
	draw_rect(r.grow(-15.),Color(DARK_GOLD,.47),false,1.)
	for dx in [-1.,1.]:
		for dy in [-1.,1.]:
			var sign_v=Vector2(dx,dy)
			var at=r.get_center()+sign_v*(r.size*.5-Vector2.ONE*15.)
			var path=PackedVector2Array()
			for pt in [Vector2(51,0),Vector2(23,0),Vector2(15,8),Vector2(15,15),Vector2(8,15),Vector2(0,23),Vector2(0,51)]:
				path.append(at-pt*sign_v)
			draw_polyline(path,Color(DARK_GOLD,.964),2.07,true)
			inlay(at-sign_v*7.,4.51,VERMILION)
	var half=BRUSH.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,61).x*.5
	var cy=q.y+76.
	for side in [-1.,1.]:
		var start=800.+side*(half+25.)
		var stop=start+side*97.
		stroke_line(start,cy,stop,cy,Color(DARK_GOLD,.73),1.5)
		stroke_line(start+side*11.,cy+4.,stop-side*11.,cy+4.,Color(DARK_GOLD,.46))
		inlay(Vector2(start,cy),5.,VERMILION)
		inlay(Vector2(stop,cy),3.,DARK_GOLD)
	stamp(800.,cy,label,61,INK,0.,BRUSH)
	return q

var streak=preload("res://scripts/streak.gd").new()
const LIGHT_INK=Color("101e28dc")
const CLEAR_SHELL=Color("fff3d9")

func disc(at:Vector2,r:float,c:Color,trim:Color):
	draw_circle(at+Vector2(.0,2.),r+1.,Color(DEEP,.21))
	draw_circle(at,r,c)
	draw_arc(at,r-2.8,-.791,PI*1.616,56,trim,1.28,true)
	draw_arc(at,r-5.9,3.07,4.717,16,Color(trim,.591),1.01,true)

func corner(cx:float,id:String):
	var r=29. if not touch else 34.
	var v=Vector2(cx,49.)
	var focus=keybox(Rect2(v-Vector2(42,43),Vector2(84,86)),id)
	disc(v,r,VERMILION if focus else LIGHT_INK,Color(GOLD,.878))
	if id=="pause":
		for i in [-1.,1.]:
			draw_line(v+Vector2(i*5.,-9.),v+Vector2(i*5.,10.),SHELL,3.37,true)
			draw_circle(v+Vector2(i*5.,-10.),1.7,PALE)
	else:
		var p=v-Vector2(14.,13.)
		for i in 4:
			var a=p+Vector2(9.1*i,4. if i%2==0 else .0)
			draw_line(a,a+Vector2(0.,20.),SHELL,1.84,true)
			if i!=3:
				var d=Vector2(9.1,-4. if i%2==0 else 4.)
				for j in [0.,20.]:draw_line(a+Vector2(0,j),a+Vector2(0,j)+d,SHELL,1.81,true)
		draw_line(p+Vector2(4.,16.),p+Vector2(12.,9.),GOLD,1.4,true)
		draw_circle(p+Vector2(19.,13.),2.4,EMBER)

func touch_move(at:Vector2,r:float,id:String,label:String,note:String,amount:float,lit:bool=false):
	var hit=81. if id=="burst" else 62.
	keybox(Rect2(at-Vector2.ONE*hit,Vector2.ONE*hit*2.),id)
	var col=GOLD if id=="burst" else BLUE
	disc(at,r,Color(VERMILION,.918) if lit else Color(INK,.793),Color(PALE,.508))
	if amount>.003:draw_arc(at,r+.7,-PI*.5,-PI*.5+TAU*minf(1.,amount),54,col,3.77,true)
	stamp(at.x,at.y-8.,label,39 if r>50. else 32,SHELL,1.76*r,BRUSH)
	stamp(at.x,at.y+20.,note,21,PALE,2.*r-11.)

func easy_controls():
	# The only field action moves the player. The blue arc is the dash
	# cooldown. A thin gold band on its left is the automatic volley meter.
	var p=Vector2(1455.,752.) if touch else Vector2(1497.,815.)
	var r=64. if touch else 47.
	var hit=94. if touch else 61.
	var hover_dash=keybox(Rect2(p-Vector2.ONE*hit,Vector2.ONE*(hit*2.)),"dash")
	var ready=b.dash_cd<=.0
	var extra=ready and b.follow_step>.0
	var trim=PALE if ready else BLUE
	var ratio=clampf(1.-b.dash_cd/b.max_dash,.0,1.)
	var counter=ready and b.pack.opportunity>=0
	var caption="破阵" if counter else "再踏" if extra else "瞬步"
	var c=VERMILION if hover_dash or extra or counter else INK
	disc(p,r,Color(c,.954 if ready else .773),Color(trim,.56))
	if ratio>.002:
		draw_arc(p,r-1.,-.5*PI,-.5*PI+ratio*TAU,62,GOLD if ready else BLUE,3.24,true)
	if ready:inlay(p+Vector2(.0,-r+1.),4.6,PALE)
	var sub="%.1f"%maxf(.1,b.dash_cd) if not ready else "" if touch else "空格"
	stamp(p.x,p.y-(.0 if sub=="" else r*.183),caption,43 if touch else 34,SHELL if ready else DIM,r*1.64,BRUSH)
	if sub:stamp(p.x,p.y+r*.419,sub,24 if touch else 20,trim,r*1.5)
	if hover_dash:notes.area(Rect2(p-Vector2.ONE*hit,Vector2.ONE*(hit*2.)),"破阵" if counter else "瞬步")
	if b.ultimate>.0:return
	var end=p-Vector2(r-11.,.0)
	var bar=Rect2(end-Vector2(138.,24.),Vector2(130.,52.))
	ink_band(bar,Color(DEEP,.801))
	var title="自动齐鸣" if b.kit.picked.size()>1 else "自动绝式"
	if b.breach_live:title="自动断招" if b.energy>=b.kit.cost else "蓄气"
	if b.pursuit_ready:title="追剑"
	notes.area(bar,"追剑" if b.pursuit_ready else "断招" if b.breach_live else "齐鸣" if b.kit.picked.size()>1 else "绝式")
	notes.area(Rect2(bar.position.x,p.y+10.,bar.size.x,15.),"蓄气")
	stamp(bar.get_center().x-1.,p.y-2.,title,22,PALE if b.energy>=100. else SHELL,108.)
	solid(bar.position.x+15.,p.y+15.,99.,3.,SLATE)
	solid(bar.position.x+15.,p.y+15.,clampf(b.energy*.99,.0,99.),3.,GOLD)

func shortcuts(busy:bool):
	if g.easy:
		easy_controls()
		return
	var k=b.kit
	var cut=b.terrain_cut
	var raised=cut.ready>0
	var available=not busy and b.energy>=k.cost
	var pay=("%.1f"%b.dash_cd if b.dash_cd>0. else "破阵" if b.pack.opportunity>=0 else "再踏" if b.follow_step>0. else "瞬步")
	var name=cut.TITLES[cut.ready] if raised else Gear.SHORT[k.highlighted]
	var can_pay="免气" if raised and not available else str(k.cost)+"气"
	var single=clampf(cut.ready_for/cut.HOLD if raised else .0 if busy else b.energy/k.cost,.0,1.)
	var ratio=clampf(1.-b.dash_cd/b.max_dash,.0,1.)
	var total=clampf((b.chain_index+1.-b.ultimate/1.64)/b.volley.size() if busy else b.energy*.01,.0,1.)
	var full=total>.999 and not busy
	var word="追剑" if b.pursuit_ready else "齐鸣" if k.picked.size()>1 else "绝式"
	var charge="追剑" if b.pursuit_ready else ("%d/%d"%[b.chain_index+1,b.volley.size()] if busy else word if full else "%d%%"%floori(b.energy))
	if b.pursuit_ready:total=clampf((b.stagger_until-b.time)/(b.STAGGER+.392),.0,1.)
	var terrain=cut.type_of(b.chapter,cut.under)
	var primed=terrain>0 and cut.cool<=.0 and b.dash_cd<=.0
	if touch:
		# Artwork is smaller than the forgiving touch zones.
		touch_move(Vector2(1261,790),44.,"dash","再踏" if b.follow_step>0. else "瞬步",pay if b.dash_cd>0. else cut.TITLES[terrain] if primed else "闪避",ratio)
		touch_move(Vector2(1377,591),47.,"single",name,"施展中" if busy and not raised else can_pay,single,raised)
		touch_move(Vector2(1467,754),59.,"burst",word,"追击" if b.pursuit_ready else "施放" if full else charge,total,b.pursuit_ready or full)
		return
	var tips=[pay,name,charge]
	if primed and terrain!=5:tips[0]=cut.TITLES[terrain]
	var stamps=["Shift","E","空格"]
	var ratios=[ratio,single,total]
	for i in 3:
		var x=1232.+i*112.
		var action=["dash","single","burst"][i]
		var active=keybox(Rect2(x-3.,800.,112.,93.),action)
		var lit=active or (i==2 and (b.pursuit_ready or full)) or i==1 and raised
		var color=GOLD if i==2 else BLUE
		var floor_ = 858.
		var tone=VERMILION if lit else INK
		ink_band(Rect2(x,floor_-22.,108.,47.),Color(tone,.919 if lit else .803))
		var center=x+54.
		var caption=stamps[i]
		draw_label(Vector2(center,floor_-36.),caption,20,CLEAR_SHELL,true,FONT,Color(DEEP,.81))
		stamp(center,floor_-1.,tips[i],24,PALE if lit or ratios[i]>.999 else SHELL,98.)
		solid(x+9.,floor_+17.,90.*ratios[i],2.37,color)
		if active and i==1 and raised:notes.area(Rect2(x-3.,800.,112.,93.),"借势",-1,12)

func vitals():
	var k=b.kit
	var cmd=keybox(Rect2(12.,6.,88.,89.),"form")
	ink_band(Rect2(41.,17.,280.,64.),Color(DEEP,.84))
	disc(Vector2(56.,49.),33.,VERMILION if cmd else INK,GOLD)
	stamp(56.,47.,Gear.FORMS[b.actual_form if b.form==0 else b.form],36,SHELL,.0,BRUSH)
	var vitals_over=keybox(Rect2(102.,13.,213.,70.),"attributes")
	if vitals_over:
		notes.area(Rect2(102.,13.,108.,34.),"境界")
		notes.area(Rect2(102.,61.,190.,21.),"修为")
		if b.protections or b.byway.reserve_hit:notes.area(Rect2(292.,25.,24.,51.),"护体")
	text(102.,36.,Gear.REALMS[k.rank-1]+" "+str(k.grade)+"级",21,PALE,102.)
	stamp(250.,36.,str(ceili(b.hp))+" / "+str(b.max_hp),20,SHELL,93.)
	solid(103.,52.,188.,8.,Color("526267"))
	var size=188.*b.hp/b.max_hp
	solid(103.,52.,size,8.,Color("d44e32" if b.hp>.27*b.max_hp else "fa6438"))
	solid(103.,52.,size,2.,Color("ffb57c"))
	solid(103.,66.,188.,3.,Color(SLATE,.993))
	solid(103.,66.,188.*k.xp/k.need,3.,BLUE)
	if b.protections or b.byway.reserve_hit:
		gems(Vector2(306.,56.),b.protections)
		if b.byway.reserve_hit:draw_circle(Vector2(306.,37.),4.81,BLUE)
	var waiting=k.boxes>0
	var grab=keybox(Rect2(14,93,161,73),"bag")
	var plate=Rect2(24,101,144 if waiting or grab else 111,49)
	ink_band(plate,Color("815022",.96) if waiting and k.golden() else Color(VERMILION,.951) if waiting or grab else Color(DEEP,.786))
	if waiting:
		stamp(96.,125.,("" if touch else "B  ")+("金匣 ×" if k.golden() else "开匣 ×")+str(k.boxes),23,SHELL,132.)
		inlay(Vector2(155.,102.),4.3,GOLD)
	else:
		if k.picked:
			badge(Vector2(52.,125.),k.highlighted,46.)
			notes.area(Rect2(27.,101.,49.,49.),"领招",-1,12)
			stamp(103.,125.,"法宝" if grab else str(k.picked.size()),21,SHELL,59.)
		else:stamp(plate.get_center().x,125.,"万宝录",24,PALE,95.,BRUSH)
	if k.pending>0:
		var over=keybox(Rect2(176.,93.,163.,73.),"insight")
		ink_band(Rect2(182.,101.,144.,49.),Color(INK if over else Color("195760"),.965))
		stamp(254.,125.,("" if touch else "H  ")+"心法 ×"+str(k.pending),23,SHELL,132.)
		inlay(Vector2(314.,102.),4.3,BLUE)
	elif cmd or grab:
		draw_label(Vector2(294.,125.),"%d 斩   探境 %d/7"%[b.kills,k.visits.size()],22,SHELL,true,FONT,INK)
	streak.show(self,Vector2(32.,239.))
	if b.chain>=3 and not b.ended:notes.area(Rect2(15.,178.,streak.script_size(str(b.chain).length())*.548*str(b.chain).length()+91.,102.),"连斩")
	if b.weave.title_time>0. and b.weave.last>=0:
		var idx=b.weave.last
		var age=1.31-b.weave.title_time
		var offset=0. if g.low else 23.*pow(maxf(.0,1.-age*6.6),2.)
		var pos=Vector2(30.-offset,306.)
		notes.area(Rect2(pos-Vector2(6.,19.),Vector2(191.,42.)),"相生",idx)
		var alpha=minf(1.,b.weave.title_time*4.)
		ink_band(Rect2(pos-Vector2(6.,19.),Vector2(191.,42.)),Color(DEEP,.76*alpha))
		inlay(pos+Vector2(12.,1.),5.,Color(GOLD,alpha))
		draw_label(pos+Vector2(28.,0.),Gear.Links.TITLES[idx],27,Color(PALE,alpha),false,BRUSH,Color(DEEP,.74*alpha))
	elif b.pair_left>.0 and k.picked:
		# A fifth-tier follow-up can belong to another trio. Keep the
		# caption and its note together even when the leader changes.
		var idx=Gear.Sets.NAMES.find(b.pair_caption)
		if idx>=0:
			notes.area(Rect2(26.,282.,196.,42.),"合招",Gear.Sets.SETS[idx][0],12)
			draw_label(Vector2(35.,303.),b.pair_caption,25,PALE,false,BRUSH,Color(DEEP,.893))

func clockline():
	var live=b.boss!=null and b.boss.hp>0
	var caption=b.boss_name+(" · 暴怒" if b.boss_enraged else "") if live else b.chapter_text
	var soon=not live and b.remaining<=20.
	var info="王临 "+str(ceili(b.remaining))+"秒" if soon else time_text(b.time)
	if b.patrol_live:
		info="巡山 %d秒"%ceili(b.Patrol.left(b))
		soon=b.Patrol.left(b)<=5.
	var wide=400. if b.patrol_live else 346. if live else 292.
	notes.area(Rect2(800.-wide*.5,11.,wide,62.),"巡山王" if b.patrol_live else "妖王" if live or soon else "妖潮")
	ink_band(Rect2(800.-wide*.5,11.,wide,51.),Color(DEEP,.786))
	stamp(800.-wide*.196,35.,caption,25 if not live else 24,SHELL,wide*.59)
	stamp(800.+wide*.246,35.,info,24,PALE if not soon else Color("ffad71"),wide*.428)
	if live:
		ink_band(Rect2(572.,54.,456.,18.),Color(DEEP,.846))
		solid(585.,59.,430.*maxi(0,b.boss.hp)/b.boss.max_hp,6.,GOLD if b.boss.ward>0. else EMBER)
		stroke_line(800.,56.,800.,68.,INK,2.4)
	elif b.chapter<6:
		for i in 6:
			var x=678.+i*41.
			solid(x,55.,38.,2.81,GOLD if i<b.chapter else SLATE)
			if i==b.chapter:solid(x,55.,38.*clampf(1.-b.remaining/Gear.Road.duration(b.chapter),.0,1.),2.81,GOLD)

func topbar():
	var k=b.kit
	var busy=b.ultimate>.0
	vitals()
	clockline()
	corner(1442.,"map")
	corner(1530.,"pause")
	shortcuts(busy)
	var action=""
	var width=315.
	var pct=.0
	if b.breach_live:
		action="断招  ·  "+("单放或反斩" if not busy and b.energy>=k.cost else "瞬步反斩")
		if g.easy:action="迎招瞬步　·　反斩"
		pct=b.breach_window/1.134
	elif b.pursuit_ready:
		action="断招　·　追剑" if g.easy else "点追剑" if touch else "空格  ·  追剑"
		pct=(b.stagger_until-b.time)/(b.STAGGER+.392)
	elif b.staggered:action="破绽已开"
	elif b.pack.opportunity>=0:
		action="点瞬步破阵" if touch else "空格瞬步　·　破阵反斩" if g.easy else "Shift 瞬步　·　破阵反斩"
	elif b.pack.reward_left>.0:
		action="破阵反斩　·　灵砂 +1" if b.pack.counters%b.pack.PAY==0 else "破阵反斩　·　%d / %d"%[b.pack.counters%b.pack.PAY,b.pack.PAY]
	elif b.pack.caption>.0 and b.pack.mode>=0:
		action=b.pack.NAMES[b.pack.mode]+"　·　"+b.pack.HINT[b.pack.mode]
	elif b.tide.waiting>.0:
		action="入内圈拔剑　·　圈内反斩多两秒，得灵砂"
		pct=b.tide.waiting/b.tide.LINGER
	elif b.tide.active>.0:
		action="剑潮 · "+b.tide.TITLES[b.tide.mode]+("　灵砂 +1" if b.tide.perfect and b.tide.elapsed<1.6 else "")+"　%d 秒"%ceili(b.tide.active)
		pct=b.tide.active/b.tide.full
	elif b.realm_flash>.0:
		action=k.realm_title+"　·　"+(Gear.GIFTS[k.rank-1] if k.extra_realms()==0 else "全招增伤 +5%")
	elif b.message_left>.013:
		var dup=b.trial>=0 and b.message.begins_with(b.EVENTS[b.trial])
		dup=dup or b.byway.active and (b.message.begins_with("接战帖") or b.message.begins_with("守灵泉"))
		if not dup and (not busy or not b.message.begins_with("万宝齐鸣")):action=b.message
	if action:
		width=clampf(action.length()*24.+52.,208.,685.)
		ink_band(Rect2(800.-width*.5,83.,width,45.),Color(VERMILION if b.staggered else DEEP,.855))
		stamp(800.,104.,action,23,PALE,width-32.)
		if pct>.0:solid(816.-width*.5,124.,(width-32.)*minf(1.,pct),2.3,GOLD)
		var hint_area=Rect2(800.-width*.5,83.,width,45.)
		if b.breach_live or b.staggered:notes.area(hint_area,"追剑" if b.pursuit_ready else "断招")
		elif b.pack.opportunity>=0 or b.pack.reward_left>.0 or b.pack.caption>.0:notes.area(hint_area,"破阵")
		elif b.tide.waiting>.0 or b.tide.active>.0:notes.area(hint_area,"剑潮")
		elif b.realm_flash>.0:notes.area(hint_area,"境界")
		elif action.begins_with("双重劫雷"):notes.area(hint_area,"双重劫雷")
	var detour=b.byway
	if detour.active or b.trial>=0:
		var top=detour.message() if detour.active else b.EVENTS[b.trial]+"    "+b.trial_readout()+"   "+str(ceili(b.trial_timer))+"秒"
		var bottom=(("圈内斩将" if detour.proof else "圈内斩将并借势或反斩一次") if detour.selection==0 else "受伤退一秒，离开暂停") if detour.active else b.EVENT_HELP[b.trial]
		notes.area(Rect2(1215.,108.,366.,80.),("战帖" if detour.selection==0 else "灵泉") if detour.active else "试炼")
		ink_band(Rect2(1215.,108.,366.,80.),Color(DEEP,.801))
		stamp(1399.,132.,top,23,PALE,328.)
		stamp(1399.,162.,bottom,21,SHELL,327.)
	if busy:
		var cur=b.ultimate_id
		var cap=Gear.ACT[cur]
		var n=b.volley.size()
		var progress=str(b.chain_index+1)+"/"+str(n) if n>1 else ""
		var r=Rect2(800.-(151. if n>1 else 113.),822.,302. if n>1 else 226.,56.)
		ink_band(r,Color(DEEP,.773))
		notes.area(r,"绝式",cur,12)
		if cur!=Gear.BARE:badge(Vector2(r.position.x+33.,849.),cur,46.)
		stamp(800.+(-9. if n>1 else 17.),849.,cap,31,SHELL,155.,BRUSH)
		if n>1:
			stamp(r.end.x-49.,850.,progress,20,PALE,76.)
			solid(r.position.x+20.,871.,262.*(b.chain_index+1.-b.ultimate/1.64)/n,2.,GOLD)
	elif k.boxes>0 and k.discovered==1 and b.time<17.:
		draw_label(Vector2(800,855),"点左上角开匣　·　稍后再选也会保留" if touch else "按 B 开匣　·　按 H 选心法　·　可稍后再选",24,PALE,true,FONT,INK)
	elif b.time<4.68:
		var hint="拖动移动　点左上角换招　满气放绝式" if touch else "WASD 移动　Shift 瞬步　Q 换招　E 单放　空格齐鸣"
		if g.easy:hint="拖动走位　·　右下瞬步" if touch else "WASD 或方向键走位　·　空格瞬步"
		if not touch:hint+="　·　悬停看招式"
		draw_label(Vector2(800,864),hint,23,SHELL,true,FONT,Color(DEEP,.939))

const Hunts=preload("res://scripts/ridge.gd")
const Charm=preload("res://scripts/ridge_art.gd")

var seal_since=-1.
var seal_below=false

func seal_caption(anchor:Vector2,feet:Vector2,planted:float)->Vector2:
	# The hilt faces the player when approaching from the north. Leave
	# room for the hat, hands and foot marker even while the player turns.
	var offset=anchor.y-feet.y
	if planted!=seal_since:
		seal_since=planted
		seal_below=offset>26.
	elif offset>52.:seal_below=true
	elif offset< -9.:seal_below=false
	if seal_below:return anchor+Vector2(.0,83.)
	var tip=anchor-Vector2(30.,157.)
	var room=1.-smoothstep(158.,221.,absf(tip.x-feet.x))
	tip.y-=maxf(.0,tip.y-feet.y+198.)*room
	return tip

func ridge_hud():
	var h=b.ridge
	var stage_ref=g.display.stage
	if b.tide.waiting<=0.:seal_since=-1.
	else:
		var tip=seal_caption(stage_ref.project(b.tide.seal,.05),stage_ref.project(b.p),b.tide.planted)
		if Rect2(155.,145.,1290.,598.).has_point(tip):
			var face=Color(DEEP,.918)
			var box=Rect2(tip-Vector2(63.,18.),Vector2(126.,36.))
			notes.area(box,"剑潮")
			ink_band(box,face)
			stamp(tip.x,tip.y-1.,"拔剑 "+str(ceili(b.tide.waiting))+" 秒",22,PALE,110.)
			solid(box.position.x+6.,box.end.y-2.,114.*b.tide.waiting/b.tide.LINGER,2.,GOLD)
			var sign_y=-1. if seal_below else 1.
			draw_colored_polygon(PackedVector2Array([tip+Vector2(-6.,21.*sign_y),tip+Vector2(6.,21.*sign_y),tip+Vector2(0.,27.*sign_y)]),GOLD)
	if absf(maxf(absf(b.p.x),absf(b.p.y))-Hunts.Land.OUTER_ROAD)<10.:
		for i in Hunts.Land.RINGS.size():
			var site=Hunts.Land.RINGS[i]
			if not h.stocked(i) or site.distance_squared_to(b.p)>70.:continue
			var mark=stage_ref.project(site,2.58)
			if Rect2(157.,143.,1286.,582.).has_point(mark):draw_label(mark,Hunts.Land.FIELDS[i]+" · 灵砂 ×2",24,PALE,true,FONT,INK)
	for i in h.fallen:
		var at=stage_ref.project(h.fallen[i],1.35+.18*sin(stage_ref.now*4.621))
		if not Rect2(26.,122.,1548.,726.).has_point(at):continue
		disc(at,28.,INK,GOLD)
		Charm.charm(self,at,27.,i)
		at.y-=53.
		at.x=clampf(at.x,180.,1420.)
		draw_label(at,Hunts.TREASURES[i]+" · 靠近拾取",24,PALE,true,FONT,INK)
	if h.choice>=0 and h.champion and h.champion.alive:
		var v=h.champion
		var i=h.choice
		var r=Rect2(581.,137.,438.,62.)
		notes.area(r,"精英",i,12)
		ink_band(r,Color(DEEP,.817))
		Charm.charm(self,Vector2(616.,167.),26.,i)
		text(651.,158.,Hunts.NAMES[i],25,PALE,145.)
		var edge=Hunts.FENCE-b.p.distance_to(h.shrine)
		var move="离圈撤离  %d丈"%ceili(edge) if edge<4. else Hunts.MOVES[i] if h.warning else "蓄势"
		stamp(888.,159.,move,22,Color("ff9971") if h.warning or edge<4. else DIM,185.)
		solid(651.,179.,335.,6.,SLATE)
		solid(651.,179.,335.*clampf(float(v.hp)/v.max_hp,.0,1.),6.,GOLD)
		return
	var id=h.near(b)
	if id<0:return
	option(Rect2(605.,693.,390.,70.),"challenge",("" if touch else "F  ")+"挑战 · "+Hunts.NAMES[id],true,-1,true,28)
	draw_label(Vector2(800.,792.),"可绕行　·　离开金圈即可撤退",23,SHELL,true,FONT,INK)

func ridge_pins(pins:Array):
	var h=b.ridge
	for i in 3:
		var p=pins[i]
		var at=MapLabels.RECT.get_center()+h.destination(i)*MapLabels.SCALE
		var over=keybox(Rect2(p-Vector2.ONE*31.,Vector2.ONE*62.),"hunt",i)
		var lit=h.focus==i or over
		if p!=at:draw_line(at,p,INK,1.6,true)
		disc(p,25.,VERMILION if lit else SLATE if h.owns(i) else INK,GOLD)
		Charm.charm(self,p,23.,i)
		if h.owns(i):inlay(p+Vector2(18.,17.),7.,BLUE)
		elif h.won(i):inlay(p+Vector2(18.,17.),7.,GOLD)
		if lit:draw_arc(p,29.,.0,TAU,36,VERMILION,2.41,true)

func ridge_hint(j:int)->String:
	var h=b.ridge
	if h.owns(j):return "已装备，本局一直生效"
	if h.won(j):return "靠近宝物即可拾取"
	if h.choice==j:return "正在交手，离开金圈可撤"
	if b.patrol_live:return "巡山战结束后，本关仍可挑战"
	if b.boss or b.remaining<15.:return "守关王将至，下一关可再来" if not b.boss else "先过守关王，下一关可再来"
	return "自行挑战，离开金圈可撤" if touch else "到场按 F 挑战，离开金圈可撤"

func ridge_panel():
	var h=b.ridge
	var x=1173.
	var j=g.hunt_choice
	for i in 3:
		var zone=Rect2(947.,189.+i*73.,452.,65.)
		var over=keybox(zone,"hunt",i)
		var lit=i==j or over
		bevel(zone,INK if lit else Color(SHELL,.88),DARK_GOLD,7.,1.36)
		var y=zone.get_center().y
		Charm.charm(self,Vector2(986.,y),26.,i)
		text(1026.,y,Hunts.NAMES[i],26,SHELL if lit else INK,158.)
		var status="已入手" if h.owns(i) else "待拾取" if h.won(i) else "交手中" if h.choice==i else Hunts.Land.WATCH[i]
		stamp(1271.,y,status,22,PALE if lit else SLATE,120.)
		if h.focus==i:inlay(Vector2(1364.,y),8.,VERMILION if not lit else GOLD)
	notes.area(Rect2(943.,414.,474.,125.),"精英",j)
	stamp(x,436.,Hunts.TREASURES[j],38,VERMILION,387.,BRUSH)
	wrap_text(x,489.,Hunts.POWERS[j],17,24,INK,34.)
	stroke_line(975.,554.,1370.,554.,Color(SLATE,.31))
	stamp(x,588.,Hunts.HINTS[j],23,SLATE,441.)
	stamp(x,631.,ridge_hint(j),22,INK,416.)
	var where="点精英或金印指路"
	if h.focus==j:where="已指路  ·  %d 丈  ·  再点取消"%roundi(b.p.distance_to(h.destination(j)))
	if h.choice>=0:where="战斗暂停"
	ink_band(Rect2(952.,660.,448.,46.),Color("fff4da",.74))
	stamp(x,683.,where,23,VERMILION,421.)

func battlefield():
	var stage_ref=g.display.stage
	var hero=stage_ref.project(b.p)
	for j in range(1,b.world.sites.size()):
		if j in b.kit.visits:continue
		var at=stage_ref.project(b.world.sites[j])
		if Rect2(-108,-100,1800,1100).has_point(at):
			var r=Vector2(3.6,3.6*stage_ref.slope)*(1600./stage_ref.zoom)
			var pts=PackedVector2Array()
			for i in 61:pts.append(at+r*Vector2.from_angle(i*TAU/60.))
			draw_polyline(pts,Color("2d8275"),2.56,true)
			draw_label(at-Vector2(0.,36.),b.world.names[j],32,INK,true,FONT,Color(SHELL,.84))
			draw_label(at+Vector2(0.,4.),b.world.GIFTS[j],24,SLATE,true,FONT,Color(SHELL,.879))
	var trip=b.byway
	if trip.available(b):
		for i in 2:
			if trip.spots[i].distance_to(b.p)>12.:continue
			var spot=stage_ref.project(trip.spots[i])
			if not Rect2(142.,244.,1296.,524.).has_point(spot):continue
			var cap="战帖 · 斩三将补宝" if i==0 else "灵泉 · 守六秒护体"
			if trip.hover==i:cap=trip.offer_text(b)
			draw_label(spot-Vector2(0.,87.),cap,23,INK,true,FONT,Color(SHELL,.953))
	if not b.boss and b.ridge.choice<0:
		var hunt=b.ridge.focus
		var trial=b.trial>=0 and b.site<=0 and hunt<0
		var path=not trial and trip.track>=0 and trip.available(b)
		var next=0 if trial or path or hunt>=0 else b.site if b.site>0 else b.aim_site
		if next>=0 and not trip.active:
			var point=b.ridge.destination(hunt) if hunt>=0 else b.objective() if trial else trip.spots[trip.track] if path else b.world.sites[next]
			var v=stage_ref.project(point)-hero
			var distance=b.p.distance_to(point)
			var toward=v.normalized()
			var visible_drop=hunt in [0,1,2] and b.ridge.won(hunt) and Rect2(26.,170.,1548.,680.).has_point(stage_ref.project(point,1.4))
			if not visible_drop and distance>(8.27 if hunt>=Hunts.SAND else 6.4 if hunt>=0 else 7.5 if trial else 9.):
				var scale_d=minf(499./maxf(.001,absf(toward.x)),236./maxf(.001,absf(toward.y)))
				var q=Vector2(800,450)+toward*scale_d
				var side=toward.orthogonal()*9.
				draw_colored_polygon(PackedVector2Array([q+toward*15.,q+side-toward*8.,q-toward*4.,q-side-toward*8.]),SLATE)
				draw_label(q-toward*36.+Vector2(0,26),(b.ridge.title(hunt) if hunt>=0 else b.EVENTS[b.trial] if trial else trip.NAMES[trip.track] if path else b.world.names[next])+" %d丈"%roundi(distance),22,INK,true,FONT,Color(SHELL,.852))
	for v in b.mobs:
		if v.ridge>=0 or not v.alive or (v.kind!=b.ELITE and not v.elite_mark):continue
		var q=stage_ref.project(v.pos,2.68)
		solid(q.x-42,q.y,84.,9.,INK)
		solid(q.x-40,q.y+2,80.*v.hp/v.max_hp,5.,GOLD if v.armor_until>b.time else EMBER)
		if v.armor_until>b.time:solid(q.x-36.,q.y+11.,72.*(v.armor_until-b.time)/1.367,3.,PALE)
	var occupied=[]
	var labels=0
	var limit=3 if g.effect_mode==2 or b.pack.opportunity>=0 else 7
	# Keep the player's wounds at full size. A dense mob gets one number
	# per small screen region, so overlapping kills stay readable.
	for i in range(b.texts.size()-1,-1,-1):
		var e=b.texts[i]
		if not e.hero and (g.low or labels>=limit or (not e.big and labels>=4)):continue
		var q=stage_ref.project(e.p,e.z)
		q.y-=49.*sqrt(e.age/.58)
		if e.hero:
			var name=["扑咬","飞羽","近袭","冲锋","震地"][e.kind]
			draw_label(q-Vector2(0,16),name+" -"+str(e.num),34,VERMILION,true,FONT,SHELL)
		elif q.y>126 and q.y<812 and q.x>90 and q.x<1530 and q.distance_to(hero)>114. and not(q.x<305 and q.y<321):
			var rect=Rect2(q-Vector2(51.,22.),Vector2(102.,44.))
			var crowded=false
			for another in occupied:
				if rect.intersects(another):
					crowded=true
					break
			if crowded:continue
			occupied.append(rect)
			labels+=1
			var fade=clampf(2.87-5.*e.age,0.,1.)
			draw_label(q,str(e.num),33 if e.big else 24,Color(PALE if e.big else SHELL,fade),true,FONT,Color(DEEP,.781*fade))
	if g.held>=0 and g.touch_drag:
		draw_circle(g.anchor,73.,Color(DEEP,.25))
		draw_arc(g.anchor,73.,0,TAU,48,Color(SHELL,.61),2.)
		draw_circle(g.anchor+(g.cursor-g.anchor).limit_length(60.),34.,Color(DEEP,.571))

const INSIGHT_CELS=preload("res://assets/court/insights.png")
const BOON_CELS=preload("res://assets/court/boons.png")

var lines_cache={}
func lines_for(s:String,n:int,pt:int)->PackedStringArray:
	# Measure Chinese glyphs and Western numerals at the actual print size.
	# Favor punctuation over a ragged last line and keep numbers intact.
	var key=str(n)+"/"+str(pt)+"/"+s
	if key in lines_cache:return lines_cache[key]
	var span=n*pt+9
	var length=s.length()
	var widths=PackedFloat32Array([.0])
	for ch in s:widths.append(widths[-1]+FONT.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x)
	var cost=PackedFloat32Array()
	var stops=PackedInt32Array()
	cost.resize(length+1)
	stops.resize(length+1)
	for j in range(length-1,-1,-1):
		cost[j]=INF
		for end in range(j+1,length+1):
			var w=widths[end]-widths[j]
			if w>span+.01:break
			if end<length and s[end] in ["，","。","！","、","%","）","？","…","」"]:continue
			var unused=(span-w)/span
			var price=cost[end]+2.7+unused*unused
			if end<length:
				if s[end-1].is_valid_int() and s[end].is_valid_int():price+=5.
				if s[end-1] in ["，","。","！","？","、"]:price-=.39
				if s[end-1]==" " or s[end]==" ":price+=.175
			if price<cost[j]:
				cost[j]=price
				stops[j]=end
	var lines=PackedStringArray()
	var start=0
	while start<length:
		var stop=maxi(start+1,stops[start])
		lines.append(s.substr(start,stop-start).strip_edges())
		start=stop
	lines_cache[key]=lines
	return lines

func wrap_text(x:float,y:float,s:String,n:int,pt:int=28,c:Color=INK,line:float=44.):
	var lines=lines_for(s,n,pt)
	for i in lines.size():stamp(x,y+i*line,lines[i],pt,c,n*pt+9.)

func choice_frame(r:Rect2,index:int,over:bool,accent:Color):
	var top=r.position
	var mid=r.get_center().x
	var edge=VERMILION if over else Color("926a45")
	var paper=Color("fff9e9") if over else Color("fbf3e1f6")
	bevel(Rect2(top+Vector2(2.,7.),r.size),Color(DEEP,.23 if over else .14),Color.TRANSPARENT,13.)
	bevel(r,paper,edge,13.,2.5 if over else 1.)
	bevel(r.grow(-7.),Color.TRANSPARENT,Color(edge,.8 if over else .35),9.,1.37)
	var at=Vector2(mid,top.y+95.)
	draw_circle(at,74.,Color(accent,.085 if not over else .145))
	for j in 3:
		var start=-2.8+j*.32
		draw_arc(at,72.+j*5.,start,2.667-j*.32,64,Color(edge,.55-.141*j),1.95-.371*j,true)
	var tab=Vector2(top.x+40.,top.y+33.)
	bevel(Rect2(tab-Vector2(19.,31.),Vector2(38.,62.)),VERMILION if over else INK,GOLD,5.,1.16)
	stamp(tab.x,tab.y-1.,str(index+1),32,SHELL,.0,BRUSH)
	for side in [-1.,1.]:
		var dot=Vector2(mid+side*91.,r.end.y-13.)
		inlay(dot,3.7,edge)
		flourish(dot,Vector2(mid,r.end.y-13.),edge,1.)
	if over:
		for side in [-1.,1.]:
			var p=Vector2(mid+side*137.,top.y+98.)
			var tip=p-Vector2(side*18.,.0)
			flourish(p-Vector2(0.,15.),tip,VERMILION,2.75)
			flourish(p+Vector2(0.,15.),tip,VERMILION,2.75)

func talent(at:Vector2,k:int,boon:bool,span:float):
	var tex=BOON_CELS if boon else INSIGHT_CELS
	var cols=5 if boon else 7
	var region=Rect2(k%cols*128,floori(float(k)/cols)*128,128.,128.)
	draw_texture_rect_region(tex,Rect2((at-Vector2.ONE*span*.5).round(),Vector2.ONE*span),region)

func easy_guide():
	var q=board("简易操作",1168.,716.)
	manual_link(1103.,q.y+47.)
	stamp(800.,q.y+146.,"走位躲招，满气自动放绝式。",32,VERMILION)
	var cards=[
		["走位","在战场空白处拖动。" if touch else "WASD、方向键或按住左键移动。","剑、枪、掌、符随敌变招。"],
		["瞬步","点右下角瞬步。" if touch else "按空格或点右键，向前闪避。","掠过冰面、竹林和水面会自动回锋。"],
		["选宝","点左上角开匣或选心法。宝匣可换一批或指定升阶。" if touch else "B 开匣，H 选心法。开匣时 R 换一批，F 指定升阶。","同组凑两件，把其中一件设为领招，便会自动合招。"]]
	for i in 3:
		var y=q.y+235.+i*104.
		var x=415.
		disc(Vector2(x,y),42.,INK,GOLD)
		stamp(x,y,cards[i][0],29,SHELL,73.,BRUSH)
		text(501.,y-20.,cards[i][1],29,INK,777.)
		text(501.,y+21.,cards[i][2],24,SLATE,779.)
		if i!=2:stroke_line(339.,y+52.,1261.,y+52.,Color(DARK_GOLD,.329))
	stamp(800.,q.y+510.,"靠近金剑可引六秒剑潮。在金色虚圈内反斩，可引八秒剑潮，另得一粒灵砂。",24,GRAY,958.)
	var hint="点血条查属性。地图上点金印找精英，靠近后可自行挑战。" if touch else "C 查属性　·　K 看相生谱　·　M 看图　·　到金印处按 F 挑战精英"
	stamp(800.,q.y+550.,hint,24,VERMILION,1012.)
	row([["see" if b else "close","返回法宝" if b else "返回",true]],q.y+585.,225.)

func choice_hover(rect:Rect2,id:String,i:int)->bool:
	var over=keybox(rect,id,i)
	if touch:return false
	if g.show_focus:return g.choice==i
	return over

func choice_tip()->String:
	return "左右选择　·　空格确认" if g.easy else "点选或按 1 至 3"

# Leave the main pause controls in place as the two counters empty.
# The two seals share their colours and shortcuts with the live HUD.
func paused_reward(x:float,chest:bool,count:int):
	if count<=0:return
	var rect=Rect2(x-118.,147.,236.,74.)
	var over=keybox(rect,"box" if chest else "insight")
	var paint=VERMILION if chest else Color("195760")
	var shortcut="" if touch else "B  " if chest else "H  "
	var label=shortcut+("金匣" if chest and b.kit.golden() else "开匣" if chest else "心法")+" ×"+str(count)
	bevel(Rect2(rect.position+Vector2(0,4),rect.size),Color(DEEP,.16),Color.TRANSPARENT,9.)
	bevel(rect,INK if over else paint,INK,9.,1.4)
	bevel(rect.grow(-5.),Color.TRANSPARENT,Color(GOLD,.85 if over else .57),6.,1.35)
	stamp(x,184.,label,28,SHELL,202.)

func tiles(gear:bool):
	var k=b.kit
	var gold=gear and k.golden()
	var q=board("金匣" if gold else "开匣" if gear else "领悟",1264,732)
	manual_link(265.,q.y+46.)
	var setlist=k.reserve if gear else k.insight
	var back="返回暂停" if g.reward_return=="pause" else "稍后再选"
	var summary="%s · 第 %d 级　　待选心法 × %d　　选一门，立即生效"%[k.realm_title,k.grade,k.pending]
	if gear:
		summary="宝匣 × %d　　灵砂 × %d　　同名升阶，最高五阶"%[k.boxes,k.dust]
		if gold:
			summary="本匣升两阶，至多五阶　·　只升一阶时另得 1 灵砂　　灵砂 × %d"%k.dust
			for side in [-1.,1.]:
				var x=800.+side*202.
				inlay(Vector2(x,q.y+75.),9.2,GOLD)
				inlay(Vector2(x,q.y+75.),4.7,VERMILION)
		elif not touch and k.seek_id<0:summary+="　　← → 选择　空格确认"
		if k.seek_id>=0:
			summary+="　　寻宝 · "+Gear.SHORT[k.seek_id]+(" 已在匣中，换批保留" if k.seek_ready() else " · 余 %d 匣"%k.seek_left)
		option(Rect2(1128.,q.y+46.,199.,58.),"lineage","相生谱" if touch else "相生谱 K",false,-1,true,25)
	stamp(800.,q.y+139.,summary,26,SLATE,1140.)
	for i in setlist.size():
		var id=setlist[i]
		notes.item_id=id if gear else -1
		var cx=800.+(i-(setlist.size()-1)*.5)*388.
		var r=Rect2(cx-181.,q.y+178.,362.,396.)
		var over=choice_hover(r,"take" if gear else "study",i)
		var up= -8. if over and not g.low else .0
		r.position.y+=up
		choice_frame(r,i,over,VERMILION if gear else Color("247478"))
		var p=Vector2(cx,r.position.y+95.)
		if gear:
			badge(p,id,147. if over else 138.)
			if k.seek_ready() and id==k.seek_id:
				var found=Rect2(cx-158.,r.position.y+94.,51.,71.)
				bevel(found,VERMILION,GOLD,6.,1.5)
				stamp(found.get_center().x,found.position.y+21.,"寻",26,SHELL,40.,BRUSH)
				stamp(found.get_center().x,found.position.y+51.,"得",26,SHELL,40.,BRUSH)
				notes.area(found,"寻宝",id,13)
			var level=k.level[id]
			var desc=Gear.benefit(id,level+1)
			stamp(cx,p.y+107.,Gear.NAMES[id],43,INK,297.,BRUSH)
			var final_tier=k.next_tier(id)
			var period=Manual.offered_period(b,id)
			notes.area(Rect2(cx-166.,r.position.y+339.,332.,40.),"冷却",id)
			stamp(cx,r.position.y+359.,Gear.ROLES[id]+"　·　冷却 %.2f 秒"%period,20,SLATE,289.)
			var near=k.links(id)
			var next="升至"+Gear.GRADES[level+1] if level>0 else (("三宝齐 · " if near==2 else "合招 · ")+Gear.Sets.NAMES[Gear.Sets.of(id)] if near>=1 else "绝式 · "+Gear.ACT[id])
			var linked=k.Links.gains(k,id)
			if linked:
				var mark=Rect2(cx+70.,r.position.y+15.,102.,38.)
				# This small seal is a separate inspect target on touch. It
				# never consumes the chest or steals a press from the next card.
				var inspect=keybox(Rect2(cx+63.,q.y+179.,116.,60.),"offer_reactions",i)
				ink_band(mark,VERMILION if inspect else Color("195760"))
				stamp(mark.get_center().x,mark.get_center().y,"相生" if linked.size()==1 else "相生 ×%d"%linked.size(),21,SHELL,91.)
				next=k.Links.TITLES[linked[0]]+"　·　"+k.Links.QUICK[linked[0]]
			if gold:
				var gift="　·　灵砂 +1" if final_tier==level+1 else ""
				next=("直得" if level==0 else "升至")+Gear.GRADES[final_tier]+gift+("　·　"+k.Links.TITLES[linked[0]] if linked else "")
				flourish(Vector2(cx-129.,r.position.y+5.),Vector2(cx+129.,r.position.y+5.),GOLD,3.4)
			var teach=next.left(2) if next.begins_with("绝式") or next.begins_with("合招") else "三宝齐" if next.begins_with("三宝齐") else ""
			stamp(cx,p.y+157.,next,25,VERMILION,308.,FONT,teach)
			var next_area=Rect2(cx-162.,p.y+136.,324.,40.)
			if linked:
				notes.area(Rect2(cx+70.,r.position.y+15.,102.,38.),"相生",linked[0],12)
				notes.area(next_area,"相生",linked[0])
			elif level==0 and near>0:notes.area(next_area,"合招",id)
			elif not gold and level==0:notes.area(next_area,"绝式",id)
			else:notes.area(next_area,"升阶",id)
			if final_tier==level+2:
				# Every gilded pick shows both benefits before selection.
				stamp(cx,p.y+197.,desc,24,INK,319.)
				stamp(cx,p.y+229.,Gear.benefit(id,final_tier,true),24,INK,319.)
			else:wrap_text(cx,p.y+201.,desc,11,25,INK,31.)
		else:
			var entry=Gear.INSIGHTS[id]
			talent(p,id,false,146. if over else 136.)
			stamp(cx,p.y+108.,entry[0],45,VERMILION if over else INK,277.,BRUSH)
			notes.area(Rect2(cx-159.,r.position.y+11.,318.,216.),"心法",id,12)
			var tier=k.learned.count(id)+1
			if entry[4]>1:
				stamp(cx,p.y+156.,"领悟第二重" if tier==2 else "可叠两重",24,VERMILION,264.)
			else:
				inlay(p+Vector2(0,154),5.,VERMILION)
				for side in [-1.,1.]:flourish(p+Vector2(side*11.,154.),p+Vector2(side*99.,154.),DARK_GOLD,1.44)
			wrap_text(cx,p.y+200.,entry[1],11,26,INK,34.)
	notes.item_id=-1
	if gear:
		var y=q.y+605.
		option(Rect2(233.,y,202.,71.),"later",back,false,-1,true,25)
		option(Rect2(453.,y,315.,71.),"reroll",("R  " if not touch else "")+"换一批 · 1 灵砂",true,-1,k.can_refresh(),25)
		option(Rect2(785.,y,342.,71.),"forge",("F  " if not touch else "")+"指定升阶 · 2 灵砂",false,-1,k.ready_to_refine(),25)
		option(Rect2(1146.,y,216.,71.),"see","查看法宝" if k.seek_id>=0 or k.seek_chapter==b.chapter else "法宝 · 寻宝",false,-1,true,25)
	else:
		var controls=[["later",back]]
		if k.boxes:controls.append(["box",("" if touch else "B  ")+("金匣" if k.golden() else "开匣")+" ×%d"%k.boxes])
		row(controls,q.y+608.,226.,69.)
		# Leave a clear gap beyond the second button on narrow letterboxed views.
		if not touch:
			var hint_x=1200. if k.boxes else 1092.
			ink_band(Rect2(hint_x-139.,q.y+618.,278.,47.),Color("fff4da",.78))
			stamp(hint_x,q.y+641.,choice_tip(),22,INK,244.)

func bag():
	pass

func boon_page():
	var k=b.kit
	var q=board("破境",1298.,730.)
	manual_link(255.,q.y+46.)
	stamp(800.,q.y+138.,b.boss_name+"已伏诛　·　选一门神通带入下一关，回复 18 点气血",27,SLATE,1090)
	var section=k.gate
	for i in 3:
		var id=Gear.Road.BOON_ORDER[section]*3+i
		var data=Gear.BOONS[id]
		var x=800.+(i-1)*391.
		var r=Rect2(x-183.,q.y+179.,366.,404.)
		var over=choice_hover(r,"boon",i)
		if over and not g.low:r.position.y-=8.
		choice_frame(r,i,over,Color("a9713b"))
		var pt=Vector2(x,r.position.y+95.)
		notes.area(Rect2(x-157.,r.position.y+10.,314.,228.),"神通",id,12)
		talent(pt,id,true,153. if over else 143.)
		stamp(x,pt.y+111.,data[0],48,VERMILION if over else INK,0.,BRUSH)
		inlay(pt+Vector2(0,154),5.,VERMILION)
		for side in [-1.,1.]:flourish(pt+Vector2(side*11.,154.),pt+Vector2(side*100.,154.),DARK_GOLD,1.5)
		wrap_text(x,pt.y+196.,data[1],12,25,INK,34.)
	stamp(800,q.y+641.,("点选一门神通" if touch else choice_tip())+"　·　进入"+b.JOURNEY[section+1],28,VERMILION)

const MapLabels=preload("res://scripts/map_labels.gd")
var charts={}
func map_page():
	var q=board(b.Road.CHAPTERS[b.chapter%6]+"　山河图",1356.,809.)
	var rect=MapLabels.RECT
	var center=rect.get_center()
	var section=posmod(b.chapter,6)
	if not section in charts:charts[section]=load("res://assets/seasons/chart%d.png"%section)
	draw_texture_rect(charts[section],rect,false)
	draw_rect(rect,Color(SLATE,.73),false,2.)
	draw_rect(rect.grow(-6.),Color(SHELL,.48),false,1.)
	var scale_m=MapLabels.SCALE
	var point=center+b.p*scale_m
	var pin=b.site if b.site>0 else b.aim_site
	var path=b.byway
	var show=path.available(b) or path.active
	var h_focus=b.ridge.focus
	var pins=MapLabels.medallions(b.p,[b.ridge.destination(0),b.ridge.destination(1),b.ridge.destination(2)])
	var marks=[]
	for j in Hunts.Land.RINGS:marks.append(center+j*scale_m)
	var labels=MapLabels.compose(b.p,b.world.sites,path.spots if show else [],pins,marks)
	option(Rect2(1084.,88.,294.,64.),"huntbook","查看地标" if g.hunt_page else "精英与灵宝",g.hunt_page,-1,true,26)
	var aim=path.selection if path.active else path.track if show else -1
	var destination=path.spots[aim] if aim>=0 else b.world.sites[pin] if pin>0 else b.p
	if h_focus>=0:draw_dashed_line(point,center+b.ridge.destination(h_focus)*scale_m,VERMILION,3.,9.)
	elif pin>0 or aim>=0:draw_dashed_line(point,center+destination*scale_m,VERMILION,3.,9.)
	for i in b.world.sites.size():
		var loc=center+b.world.sites[i]*scale_m
		var done=i==0 or i in b.kit.visits
		var chosen=pin==i and aim<0 and h_focus<0
		var box=labels[i]
		var p=box.get_center()
		var tip=loc.clamp(box.position,box.end)
		draw_line(loc,tip,Color(SHELL,.94),3.,true)
		draw_line(loc,tip,Color(SLATE,.91),1.26,true)
		var h=(not done and keybox(box,"track",i)) or chosen
		if i>0:notes.area(box,"地标",i)
		if done:draw_label(p,b.world.names[i] if i else "起点",22,SLATE,true,FONT,Color(SHELL,.89))
		else:
			style_box(box,VERMILION if h else Color(SHELL,.932),Color(INK,.245),1)
			stamp(p.x,p.y,b.world.names[i],26,SHELL if h else INK)
		draw_circle(loc,7.,SHELL)
		draw_circle(loc,5.,VERMILION if h else GRAY if done else DARK_GOLD)
	if show:
		for i in 2:
			if path.active and path.selection!=i:continue
			var pt=center+path.spots[i]*scale_m
			var box=labels[b.world.sites.size()+i]
			var tip=pt.clamp(box.position,box.end)
			var color=VERMILION if i==0 else Color("1c696b")
			draw_line(pt,tip,SHELL,4.,true)
			draw_line(pt,tip,color,1.8,true)
			inlay(pt,9.,SHELL)
			inlay(pt,6.,color)
			pt=box.get_center()
			var held=keybox(box,"byway",i)
			if held or aim==i:draw_rect(box.grow(4.),GOLD,false,2.)
			ink_band(box,color)
			stamp(pt.x,pt.y,path.NAMES[i],25,SHELL)
	var north=rect.position+Vector2(27.,29.)
	stamp(north.x,north.y,"北",21,INK)
	for i in marks.size():
		if not b.ridge.stocked(i):continue
		var at=marks[i]
		var over=keybox(Rect2(at-Vector2.ONE*21.,Vector2.ONE*42.),"sand",i)
		if at.distance_to(point)<22.:continue
		var link=h_focus==Hunts.SAND+i
		if link or over:draw_circle(at,18.5,VERMILION)
		draw_circle(at,14.45,INK)
		Charm.grain(self,at,13.)
	ink_band(Rect2(206.,742.,334.,61.),Color("fff4da",.84))
	Charm.grain(self,Vector2(241.,772.),19.)
	text(269.,772.,"驿台　·　灵砂 ×2",23,INK,324.)
	ridge_pins(pins)
	draw_circle(point,12.,SHELL)
	draw_circle(point,8.,VERMILION)
	draw_circle(point,17.,VERMILION,false,1.54)
	if g.hunt_page:
		ridge_panel()
		row([["mapback","收起地图",true]],q.y+687.,232.)
		return
	var x=1173.
	if h_focus>=Hunts.SAND:
		var name_=b.ridge.title(h_focus)
		stamp(x,263.,name_+"　·　%d 丈"%roundi(b.p.distance_to(b.ridge.destination(h_focus))),38,INK,431.,BRUSH)
		Charm.grain(self,Vector2(x,369.),63.)
		stamp(x,473.,"靠近驿台，拾取两粒灵砂",26,VERMILION,440.)
		stamp(x,533.,"开匣时，花一粒灵砂可换一批",24,SLATE,428.)
		stamp(x,581.,"花两粒可指定已有法宝升阶",24,SLATE,428.)
		stamp(x,664.,"已指路　·　再点取消",24,VERMILION,428.)
		row([["mapback","收起地图",true]],q.y+687.,232.)
		return
	var cap=path.NAMES[aim] if aim>=0 else b.world.names[pin] if pin>0 else "七处已探明"
	stamp(x,221.,cap+(" · %d 丈"%roundi(b.p.distance_to(destination)) if destination!=b.p else ""),37,INK,423.)
	if aim>=0:
		stamp(x,283.,"金圈内连斩三将" if aim==0 else "守泉六秒，受伤倒退一秒",25,VERMILION,422.)
		stamp(x,324.,"还须在圈中借势或反斩一次" if aim==0 else "气血 +16，无金身时护体一次",23,SLATE,422.)
		stamp(x,362.,"补领招同组法宝，优先补缺件" if aim==0 else "护体仅在本关有效",22,SLATE,417.)
	elif pin>0:
		stamp(x,284.,b.world.GIFTS[pin],26,VERMILION,421.)
		stamp(x,324.,"可得"+Gear.NAMES[Gear.TREASURES[pin]] if pin in [1,3,5,7] else "随机炼宝一阶",24,SLATE,415.)
		stamp(x,363.,"妖王提前两秒现身" if not b.boss else b.boss_name+"已现身",23,SLATE,396.)
	else:
		stamp(x,291.,"桥面可借镇山，林间可借斩竹",24,SLATE,420.)
		stamp(x,339.,"瞬步掠过，自动回锋" if g.easy else "瞬步掠过，按 E 回锋",24,VERMILION,410.)
	stroke_line(958.,397.,1387.,397.,Color(SLATE,.285))
	if show:
		stamp(x,432.,path.offer_text(b),23,VERMILION,435.)
		for i in 2:
			var r=Rect2(955.+i*223.,466.,207.,65.)
			var label=["战帖 · 补宝","灵泉 · 护体"][i]
			if path.active:
				if i==aim:stamp(r.get_center().x,r.get_center().y,"已接下",24,VERMILION)
			else:
				var hit=keybox(r,"byway",i)
				style_box(r,INK if hit or i==aim else SHELL,SLATE,1)
				stamp(r.get_center().x,r.get_center().y,label,24,SHELL if hit or i==aim else INK)
		stamp(x,571.,"战帖追敌，灵泉挡羽",24,SLATE,416.)
		stamp(x,611.,"事成后，强化本关两次回锋",23,SLATE,422.)
	elif path.over:
		stamp(x,456.,path.result,25,VERMILION,412.)
		stamp(x,523.,("回锋追敌" if path.selection==0 else "回锋挡羽")+" · 剩余 %d 次"%path.bonuses if path.won else "此地山路已闭",25,SLATE,422.)
		if path.reserve_hit:stamp(x,589.,"灵泉护体尚在",24,SLATE,421.)
	else:
		stamp(x,458.,"点地名指路，点金印看精英",25,SLATE,411.)
		var echo=["冰面裂冰，林间斩竹","林中斩竹，水中走雷","林间枫火，水中走雷","步入水面，借水走雷","台上镇山，水中走雷","山道返锋，冰面裂冰"][section]
		stamp(x,520.,echo,26,VERMILION,411.)
		stamp(x,579.,"瞬步穿过后自动回锋" if g.easy else "瞬步穿过后按 E 回锋",23,SLATE,425.)
	stamp(x,666.,"地标 %d / 7　·　战斗暂停"%b.kit.visits.size(),25,GRAY)
	row([["mapback","收起地图",true]],q.y+687.,232.)

func verdict():
	var k=b.kit
	board(("踏破六境" if b.won else "劫尽" if b.endless else "身陨"),1288.,754.)
	var lead=Gear.BARE
	for i in k.picked:
		if b.total_damage[i]>b.total_damage[lead]:lead=i
	var top=Vector2(800.,317.)
	stamp(800.,223.,"连斩新高" if g.new_peak else "本局最高连斩",27,VERMILION)
	streak.record(self,top,b.max_chain)
	for side in [-1.,1.]:
		var x=800.+side*356.
		for y in [244.,356.]:
			flourish(Vector2(x-106.,y),Vector2(x+106.,y),Color(DARK_GOLD,.571),1.3)
		stamp(x,275.,"斩　妖" if side<0 else "战斗时间",25,GRAY)
		stamp(x,322.,str(b.kills) if side<0 else time_text(b.time),45,INK,268.)
	stamp(800.,406.,"本局%s　·　历次最高 %d 连斩　·　斩妖纪录 %d"%["天劫" if b.tempest else "常规",maxi(g.best_chain,b.max_chain),maxi(g.best,b.kills)],24,GRAY,962.)
	stamp(800.,464.,"%s · 第 %d 级　　降伏妖王 %d　　试炼 %d / %d　　反斩 %d 次　　追剑 %d 次"%[k.realm_title,k.grade,b.kings_slain,b.optional,b.attempted,b.ripostes,b.pursuits],28,INK,1020.)
	var r=Rect2(437.,505.,726.,86.)
	bevel(r,Color("f1e2c6c7"),Color(DARK_GOLD,.443),13.)
	if lead<Gear.BARE:badge(Vector2(493.,549.),lead,73.)
	else:stamp(493.,548.,"武",44,VERMILION,.0,BRUSH)
	var champ=Gear.NAMES[lead] if lead<Gear.BARE else "兵招"
	stamp(661.,549.,champ,37,INK,219.,BRUSH)
	stroke_line(787.,527.,787.,572.,Color(DARK_GOLD,.637),1.3)
	stamp(959.,548.,"伤害居首　·　斩妖 %d"%b.downed_by[lead],25,VERMILION,320.)
	var msg="法宝与心法随身，下一劫等你拔剑。" if b.won else ("无尽 %d 劫　·　最高 %d 劫"%[maxi(0,b.victories-6),g.best_endless] if b.endless else b.chapter_text+"　·　看准朱红预警，变向或瞬步避开。")
	if not b.won and not b.endless:
		var king=b.boss!=null and b.boss.hp>0
		var fraction=1.-float(b.boss.hp)/b.boss.max_hp if king else b.chap_time/maxf(.01,b.kit.boss_at-b.origin_time)
		var title="%s 还剩 %d%% 气血"%[b.boss_name,ceili(100.*b.boss.hp/b.boss.max_hp)] if king else b.chapter_text+"　·　再守 %d 秒，妖王现身"%ceili(b.remaining)
		stamp(800.,621.,title,25,INK,760.)
		var stop=clampf(fraction,0.,1.)
		solid(491.,647.,618.,5.,Color(INK,.19))
		solid(491.,647.,618.*stop,5.,VERMILION)
		inlay(Vector2(491.+618.*stop,649.5),6.4,DARK_GOLD)
	else:stamp(800,632,msg,27,SLATE,840.)
	var buttons=[["statistics","本局战绩"],["retry","同局再战",not b.won],["fresh","另起一局"],["home","回到山门"]]
	if b.won:buttons.push_front(["endless","再战无尽",true])
	if g.native_exit:buttons.append(["exit","退出游戏"])
	row(buttons,683.,181. if buttons.size()>5 else 195.)

func draw_page():
	var q
	match page:
		"treasure","upgrade":tiles(page=="treasure")
		"inventory":bag()
		"crossroad":boon_page()
		"map":map_page()
		"guide","codex":
			if g.easy:
				easy_guide()
				return
			q=board("招式与操作",1226,752)
			manual_link(1127.,q.y+46.)
			bevel(Rect2(237.,q.y+116.,1125.,465.),Color(SHELL,.48),Color(DARK_GOLD,.18))
			var entries=[
				["移动 · 瞬步","WASD、方向键或拖动走位。Shift 瞬步，迎招闪避可反斩，回 18 气。"],
				["换招 · Q","自动随敌变招。按 1 剑、2 枪、3 掌、4 符，或按 0 恢复随势。"],
				["万宝录 · I","B 开匣，H 选心法，K 查相生。开匣时 R 换一批，F 指定升阶。"],
				["单放 · E","按 E 施展领招绝式。Tab 切到下一件，R 切回上一件，也可滚轮换宝。"],
				["借势 · E","瞬步掠过水面、林地、桥面后按 E 回锋。气够时同时单放。"],
				["齐鸣 · 空格","满气按空格或右键，所有法宝接力放绝式。瞬步与换招照常可用。"],
				["闯关 · M","单放命中或反斩可断招，再按空格追剑。J 看妖谱，C 查属性。"]]
			for i in entries.size():
				var y=q.y+153+i*65
				text(259,y,entries[i][0],29,VERMILION,206.)
				text(473,y,entries[i][1],26,INK,866.)
				stroke_line(253,y+31,1348,y+31,Color(GRAY,.128))
			stamp(800.,q.y+600.,"靠近金剑引剑潮，圈内反斩多两秒并得灵砂　·　到地图金印处按 F 挑战精英",23,VERMILION,1050.)
			row([["see" if b else "close","返回法宝" if b else "返回",true]],q.y+636.)
		"settings":
			q=board("设置",1056.,768.)
			var hard=b.tempest if b else g.tempest
			option(Rect2(460.,176.,326.,70.),"controls","简易操作　开" if g.easy else "简易操作　关",true)
			var label="妖潮　"+("天劫" if hard else "常规")
			var rules=Rect2(814.,176.,326.,70.)
			if b:
				bevel(rules,Color(SHELL,.76),Color(DARK_GOLD,.61),9.,1.3)
				stamp(977.,211.,label+" · 本局",28,VERMILION if hard else SLATE,302.)
				notes.area(rules,"难度",-1,12)
			else:option(rules,"tempest",label,hard)
			var controls="走位和瞬步由你掌控，绝式、回锋和追剑自动施展。" if g.easy else "手动出招。Shift 瞬步，E 单放或回锋，空格齐鸣或追剑。"
			if not g.easy and touch:controls="手动出招。右侧分别点按瞬步、单放和齐鸣。"
			stamp(800.,265.,controls,23,SLATE,881.)
			var challenge="天劫中侧翼袭击更频繁，精英结伴，守关王暴怒后多借一招。"
			challenge+="本局已定。" if b else "仅限新局。"
			stamp(710.,292.,challenge,21,SLATE,694.)
			stamp(710.,318.,"三分钟后，部分结伴精英引双重劫雷。第二道截前路，见印换向。",21,VERMILION if hard else GRAY,694.,FONT,"双重劫雷")
			notes.area(Rect2(366.,305.,688.,27.),"双重劫雷",-1,12)
			option(Rect2(1077.,275.,172.,53.),"manual","劫雷拆招",false,-1,true,24)
			stroke_line(437.,335.,1163.,335.,Color(DARK_GOLD,.376))
			var screen=g.video
			var dims=screen.field_size
			var spell=screen.effect_size
			if screen.mobile:
				stamp(800.,388.,"横屏游玩，画面随屏幕旋转。",30,INK)
			else:
				var buttons=[["quality","场景　流畅" if screen.light else "场景　原生"]]
				if screen.available:buttons.push_front(["fullscreen","退出全屏　F11" if screen.is_full(get_window()) else "进入全屏　F11"])
				row(buttons,360.,279.,69.)
			stamp(800.,454.,"战场 %d × %d　 ·　 特效 %d × %d"%[dims.x,dims.y,spell.x,spell.y],24,SLATE,826.)
			var driver="GPU　"+screen.adapter
			if not OS.has_feature("web") and Engine.max_fps==0:driver+="　·　帧率不限"
			stamp(800.,485.,driver,21,GRAY,790.)
			stroke_line(437.,508.,1163.,508.,Color(DARK_GOLD,.376))
			var style=["清晰","华丽","精简"][g.effect_mode]
			row([["sound",toggle("音效",not g.quiet)],["music",toggle("音乐",not g.no_music)],["effects","特效　"+style,true],["low",toggle("低动效",g.low)]],535.,211.,71.)
			var tip=["突出兵招和当前绝式，遇险时淡去旁侧刀光","保留更多法宝轨迹和火花，敌招预警仍在最前","收起多余的剑影与碎光，保留出招、命中和预警"][g.effect_mode]
			stamp(800.,633.,tip,24,SLATE,893.)
			stamp(800.,668.,"低动效另可减轻震动、闪光和飘雪。",21,GRAY,807.)
			row([["close","返回暂停" if b else "返回",true]],697.,242.,70.)
		"credits":
			q=board("制作",1035,592)
			stamp(800,324,"一念斩万妖　·　Inkbound  "+str(ProjectSettings.get_setting("application/config/version"))+"  HD",36,VERMILION)
			stamp(800,391,"Godot 4.5.1　·　Blender 4.4.3",31)
			stamp(800,453,"原创像素美术与招式　·　音效 Earshot 与自制采样　·　配乐 Sound",25,GRAY,956.)
			stamp(800,511,"字体使用霞鹜文楷、马善政与志莽行书子集　·　SIL OFL 1.1",25,GRAY)
			row([["close","返回",true]],606.)
		"ending":verdict()
		"pause":
			q=board("暂停",1176.,684.)
			var k=b.kit
			paused_reward(466.,true,k.boxes)
			paused_reward(1134.,false,k.pending)
			stamp(800,274,"%s · 第 %d 级　　%s　　斩妖 %d　　最高连斩 %d"%[k.realm_title,k.grade,time_text(b.time),b.kills,b.max_chain],34)
			stamp(800,348,k.worn_text(),32,VERMILION,1049.)
			var words=k.learned_text()
			if words.length()>36:words=words.left(36).rsplit("　",true,1)[0]+"…"
			notes.listing=true
			stamp(800,405,("心法与神通　" if k.boons else "心法　")+words,25,GRAY,1065.)
			notes.listing=false
			stamp(800,457,"%s　·　%s　·　妖潮 %d 重　·　已降伏 %d 王　·　试炼 %d / %d"%[b.chapter_text,"天劫" if b.tempest else "常规",b.furor,b.kings_slain,b.optional,b.attempted],25,SLATE,1056.)
			row([["close","继续",true],["see","万宝录"],["attributes","属性" if touch else "属性 C"],["statistics","战绩"],["bestiary","妖谱"],["map","地图"]],504.,158.)
			var items=[["controls","简易操作　开" if g.easy else "简易操作　关"],["settings","设置"],["quitrun","回到山门"]]
			if g.native_exit:items.append(["exit","退出游戏" if touch else "退出游戏  Q"])
			row(items,619.,224.,73.)
			if touch:manual_link(699.,704.)
			else:
				stamp(676.,734.,"鼠标停在招式名上，可看用法",23,GRAY,351.)
				manual_link(879.,704.)
		"exit_game":
			board("退出游戏",964.,478.)
			var line="确认关闭游戏？"
			if b and not b.ended:
				if g.milestone.is_empty():line="尚无关间存档，关闭后本局结束。"
				elif not g.camp_ok:line="本关存档写入失败，关闭后可能失去进度。"
				else:line="下次可从"+b.chapter_text+"的关口继续，本关进度会重置。"
			stamp(800.,429.,line,30,INK,814.)
			row([["cancel_exit","返回" if touch else "返回  Esc",true],["confirm_exit","确认退出" if touch else "确认退出  回车"]],525.,269.,74.)
		"retire":
			q=board("退出本局",856.,494.)
			stamp(800,436,("离开后可从"+b.chapter_text+"的关口继续，本关进度会重置。") if not g.milestone.is_empty() else "尚无关间存档，退出后本局结束。",29,INK,733.)
			row([["close","继续战斗",true],["home","回到山门"]],551.,242.)

func _draw():
	if not g:return
	b=g.battle
	touch=g.touch
	page=g.page
	actions.clear()
	if not b:
		if page=="":notes.begin(g)
		title()
	elif page=="":
		battlefield()
		notes.begin(g)
		topbar()
		ridge_hud()
	if page!="":
		actions.clear()
		notes.begin(g)
		draw_page()
	notes.finish(self)
