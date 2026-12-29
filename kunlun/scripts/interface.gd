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
var hover=""

func _ready():
	size=Vector2(1600.,900.)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	for n in Gear.BARE:
		items.append(load("res://assets/gear/%d.png"%n))

func draw_label(pos:Vector2,s:String,pt:int,c:Color=INK,center:bool=false,face:Font=FONT,hint:Color=Color.TRANSPARENT,limit:float=.0):
	if s=="":return
	var span=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	if limit>0 and span>limit:
		pt=maxi(16,floori(pt*limit/span))
		span=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	var loc=pos+Vector2(-span*.5 if center else 0.,(face.get_ascent(pt)-face.get_descent(pt))*.5)
	if hint.a>0:draw_string_outline(face,loc.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,5,hint)
	draw_string(face,loc.round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,c)

func stamp(x:float,y:float,s:String,sz:int,c:Color=INK,w:float=0.,face:Font=FONT):
	draw_label(Vector2(x,y),s,sz,c,true,face,Color.TRANSPARENT,w)
func text(x:float,y:float,s:String,sz:int,c:Color=INK,w:float=.0):
	draw_label(Vector2(x,y),s,sz,c,false,FONT,Color.TRANSPARENT,w)
func stroke_line(x1:float,y1:float,x2:float,y2:float,c:Color,width:float=1.):
	draw_line(Vector2(x1,y1),Vector2(x2,y2),c,width)
func solid(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(x,y,w,h),c)
func keybox(r:Rect2,id:String,v:int=-1)->bool:
	actions.append([r,id,v])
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

func option(r:Rect2,id:String,s:String,main:bool=false,v:int=-1,enabled:bool=true,pt:int=30):
	var over=enabled and keybox(r,id,v)
	var col=VERMILION if over else INK if main else Color(INK,.081 if enabled else .026)
	var edge=GOLD if main or over else Color(SLATE,.571 if enabled else .21)
	style_box(r,col,edge,1)
	stamp(r.get_center().x,r.get_center().y,s,pt,SHELL if over or main else (INK if enabled else Color(GRAY,.53)),r.size.x-22.)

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

func title():
	for i in 96:
		var ratio=i/95.
		solid(i*10.,0.,10.,900.,Color(DEEP,.93*(1.-smoothstep(.316,.953,ratio))))
	for x in [103.,389.]:
		stroke_line(x,178,x+84,178,GOLD,1.5)
	stamp(289.,178.,"昆 仑  ·  六 境",29,PALE)
	draw_label(Vector2(71.,332.),"一念斩万妖",153,SHELL,false,LOGO,Color(DEEP,.314),663.)
	style_box(Rect2(744.,273.,46.,86.),VERMILION,PALE,1)
	stamp(767.,300.,"试",28,SHELL,.0,BRUSH)
	stamp(767.,336.,"剑",28,SHELL,.0,BRUSH)
	var r=Rect2(91.,494.,396.,110.)
	var over=keybox(r,"enter")
	ink_band(r,Color("be4727") if over else VERMILION)
	draw_rect(r.grow(-13.),Color(GOLD,.756),false,1.6)
	stamp(266.,550.,"再入山门" if not g.milestone.is_empty() else "拔剑入山",56,Color.WHITE if over else SHELL,0.,BRUSH)
	stroke_line(397,552,440,552,PALE,2.)
	stroke_line(425,542,440,552,PALE,2.)
	stroke_line(425,562,440,552,PALE,2.)
	if g.milestone.is_empty():
		text(108.,645.,"剑枪掌符　·　四十二件法宝　·　约三十分钟",26,Color("ddd9be"),591.)
	else:
		var data=g.milestone.battle
		text(108.,644.,"续闯"+Gear.Road.CHAPTERS[data.chapter]+"　·　"+time_text(data.time)+"　·　法宝 %d 件"%g.milestone.kit.picked.size(),26,PALE,524.)
		var start=Rect2(496.,498.,177.,94.)
		var lit=keybox(start,"newrun")
		ink_band(start,VERMILION if lit else Color(INK,.861))
		stamp(582.,546.,"另起一局",30,SHELL)
	text(110.,696.,"INKBOUND   /   0.1.1",19,Color(DIM,.879))
	var x=89.
	for it in [["guide","招式与操作"],["bestiary","妖谱"],["settings","设置"],["credits","制作"]]:
		var width=186. if it[0]=="guide" else 127.
		var h=keybox(Rect2(x,767.,width,89.),it[0])
		stamp(x+width*.5,810.,it[1],30,GOLD if h else PAPER)
		x+=width
		if it[0]!="credits":stroke_line(x,798,x,823,Color(GOLD,.65),1.)

func dim():
	solid(0.,0.,1600.,900.,Color(DEEP,.59))

func board(label:String,w:float=1204.,h:float=688.):
	dim()
	var q=Vector2(800.-w*.5,450.-h*.5)
	var r=Rect2(q,Vector2(w,h))
	style_box(Rect2(q+Vector2(0.,13.),r.size),Color(DEEP,.438),Color.TRANSPARENT)
	style_box(r,PAPER,INK,2)
	draw_rect(r.grow(-14.),Color(DARK_GOLD,.849),false,1.)
	for dx in [-1.,1.]:
		for dy in [-1.,1.]:
			var at=r.get_center()+Vector2(dx,dy)*(r.size*.5-Vector2.ONE*21.)
			draw_rect(Rect2(at-Vector2.ONE*5.,Vector2.ONE*10.),VERMILION)
	var line_width=clampf(151.-label.length()*10.,64.,124.)
	var start=832.+label.length()*30.
	var cy=q.y+76.
	stroke_line(start,cy,start+line_width,cy,Color(SLATE,.681))
	stroke_line(1600.-start,cy,1600.-start-line_width,cy,Color(SLATE,.681))
	stamp(800.,cy,label,62,INK,0.,BRUSH)
	return q

func corner_button(cx:float,cy:float,id:String,label:String):
	var v=Vector2(cx,cy)
	var focus=keybox(Rect2(v-Vector2(42.,42.),Vector2(84.,84.)),id)
	draw_circle(v,36.,VERMILION if focus else Color(INK,.915))
	draw_arc(v,32.,0,TAU,42,Color(PALE,.792),1.26,true)
	if id=="pause":
		for s in [-1.,1.]:solid(cx+s*7.-2.,cy-12.,5.,24.,SHELL)
	elif id=="map":
		var p=v-Vector2(19.,14.)
		for i in 4:
			var at=p+Vector2(12.*i,5. if i%2==0 else -.0)
			draw_line(at,at+Vector2(0,25),SHELL,2.5)
			if i!=3:
				var d=Vector2(12.,-5. if i%2==0 else 5.)
				for j in [0.,25.]:draw_line(at+Vector2(0,j),at+d+Vector2(0,j),SHELL,2.5)
	else:
		stamp(cx,cy,label,30,SHELL,0.,BRUSH)
		if id=="sound" and g.quiet:stroke_line(cx-16,cy+16,cx+16,cy-16,EMBER,3.)

func action_circle(cx:float,cy:float,r:float,id:String,label:String,note:String,amount:float):
	var v=Vector2(cx,cy)
	var ready=amount>.999
	var over=keybox(Rect2(v-Vector2.ONE*r,Vector2.ONE*r*2.),id)
	var tone=GOLD if id=="burst" else BLUE
	draw_circle(v,r+2.,Color(INK,.599))
	draw_circle(v,r-4.,VERMILION if (ready and id=="burst") or over else Color(INK,.937))
	if amount>.001:draw_arc(v,r,PI*1.5,PI*1.5+TAU*amount,78,tone,5.,true)
	draw_arc(v,r-9.,0,TAU,64,Color(tone,.524),1.,true)
	stamp(cx,cy-10.,label,43 if r>70 else 35,SHELL,0.,BRUSH)
	stamp(cx,cy+25.,note,22,PALE,2.*r-19.)

func topbar():
	var k=b.kit
	var busy=b.ultimate>.0
	ink_band(Rect2(16,17,415,104),Color(INK,.949))
	var selected_form=keybox(Rect2(19,20,97,96),"form")
	draw_circle(Vector2(66,69),44.,VERMILION if selected_form else INK)
	draw_arc(Vector2(66,69),40.3,0.,TAU,48,GOLD,2.,true)
	stamp(66,59,Gear.FORMS[b.actual_form if b.form==0 else b.form],37,SHELL,.0,BRUSH)
	stamp(66,88,("随势" if b.form==0 else "换招") if touch else ("自动" if b.form==0 else "Q"),16,GOLD)
	text(127,47,"%s  ·  %d级"%[Gear.REALMS[k.rank-1],k.grade],25,PALE,148.)
	text(287,47,"%d / 100"%ceili(b.hp),24,SHELL,97.)
	solid(127,72,247,12,Color("344554"))
	solid(127,72,b.hp*2.47,12,Color("db543d"))
	solid(127,72,b.hp*2.47,3,Color("f79969"))
	solid(127,92,247,5,Color("344554"))
	solid(127,92,247.*k.xp/k.need,5,BLUE)
	if b.protections>0:gems(Vector2(398.,73.),b.protections)
	draw_label(Vector2(35,137),"斩妖 %d　 探境 %d/7"%[b.kills,k.visits.size()],23,INK,false,FONT,Color(SHELL,.84))
	var pouch=Rect2(28,162,238,99)
	var hover_bag=keybox(pouch,"bag")
	style_box(pouch,Color(VERMILION if k.boxes or hover_bag else INK,.924),GOLD if k.boxes else Color(SLATE,.682),1)
	if k.picked:
		badge(Vector2(75.,205.),k.highlighted,68.)
		gems(Vector2(75.,240.),k.level[k.highlighted])
	else:stamp(75.,210.,"剑",44,SHELL,0.,BRUSH)
	stamp(181.,193.,("开匣 ×%d"%k.boxes if k.boxes else "法宝")+("" if touch else " · B"),24,PALE,133.)
	stamp(181.,229.,"%d 件参战"%k.picked.size() if k.picked else "斩妖拾宝",22,SHELL,135.)
	if b.chain>=7:draw_label(Vector2(42.,295.),str(b.chain)+" 连斩",32,VERMILION,false,FONT,Color(SHELL,.89))
	ink_band(Rect2(581,13,438,91),Color(INK,.893))
	var chapter_num="第"+["一","二","三","四","五","六"][b.chapter]+"关  " if b.chapter<6 else ""
	stamp(800,39,chapter_num+b.chapter_text+"　"+time_text(b.time),29,SHELL,399.)
	var alert="妖潮 %d 重"%b.furor
	if b.boss==null:alert+="　·　妖王将至 "+time_text(ceilf(b.remaining))
	else:alert+="　·　"+b.boss_name+(" 暴怒" if b.boss_enraged else "")
	stamp(800,76,alert,23,PALE,389.)
	if b.boss and b.boss.hp>0:
		solid(556,100,488,16,INK)
		solid(559,103,482.*maxi(0,b.boss.hp)/b.boss.max_hp,10,GOLD if b.boss.ward>0. else EMBER)
		stroke_line(800,102,800,114,INK,2.)
	elif b.chapter<6:
		var progress=1.-b.remaining/Gear.Road.duration(b.chapter)
		for j in 6:
			var fill=GOLD if j<b.chapter else SLATE
			solid(602.+j*66.,98.,61.,4.,fill)
			if j==b.chapter:solid(602.+j*66.,98.,61.*clampf(progress,.0,1.),4.,GOLD)
	corner_button(1243,66,"bestiary","谱")
	corner_button(1338,66,"map","图")
	corner_button(1433,66,"sound","音")
	corner_button(1528,66,"pause","停")
	action_circle(1261,790,59,"dash","再踏" if b.follow_step>0. else "瞬步",("%.1f秒"%b.dash_cd if b.dash_cd>0. else ("闪避" if touch else "Shift")),1.-b.dash_cd/b.max_dash)
	var single_label=Gear.SHORT[k.highlighted]
	var single_note=("点放" if touch else "E")+" · "+str(k.cost)
	var cut=b.terrain_cut
	if cut.ready:
		var can=not busy and b.energy>=k.cost
		var memo=("点放" if touch else "E")+" "+("+"+str(k.cost)+"气" if can else "回锋")
		if can:memo=("点放" if touch else "E")+" · "+str(k.cost)
		action_circle(1377,591,62,"single",cut.TITLES[cut.ready],memo,cut.ready_for/cut.HOLD)
		var info=("回锋 ＋ "+single_label if can else "回锋　不耗气")
		draw_label(Vector2(1377.,496.),info,24,INK,true,FONT,Color(SHELL,.918))
	else:
		action_circle(1377,591,62,"single",single_label,"连放中" if busy and b.volley.size()>1 else "施展中" if busy else single_note,.0 if busy else minf(1.,b.energy/k.cost))
		var terrain=cut.type_of(b.chapter,cut.under)
		if terrain and cut.cool<=.0 and b.dash_cd<=.0:
			draw_label(Vector2(1259.,703.),"可借"+cut.TITLES[terrain],22,INK,true,FONT,Color(SHELL,.876))
	var note=("%d / %d"%[b.chain_index+1,b.volley.size()] if busy else "%d%%"%floori(b.energy) if b.energy<99.99 else ("施放" if touch else "空格"))
	action_circle(1467,754,81,"burst","齐鸣" if k.picked.size()>1 else "绝式",note,((b.chain_index+1.-b.ultimate/1.64)/b.volley.size()) if busy else b.energy*.01)
	if b.time<6.811 and not b.boss:
		var hint="拖动移动　·　点左上角换招　·　满气放绝式" if touch else "WASD 移动　·　Shift 瞬步　·　Q 换招　·　E 单放　·　空格齐鸣"
		draw_label(Vector2(800,855),hint,24,INK,true,FONT,Color(SHELL,.878))
	if k.picked and Gear.Sets.active_members(k.level,k.highlighted).size()>=2:
		var set_name=Gear.Sets.NAMES[Gear.Sets.of(k.highlighted)]
		var ready=b.pair_left>0.
		var status=set_name+"　"+("合击" if ready else "%.1f"%b.pair_charge)
		ink_band(Rect2(27.,332.,221.,49.),Color(VERMILION if ready else INK,.813))
		stamp(137.,356.,status,22,PALE if ready else SHELL,194.)
	if b.breach_live:
		var help=("单放或反斩" if not busy and b.energy>=k.cost else "瞬步反斩")
		ink_band(Rect2(613,123,374,60),Color(INK,.945))
		stamp(800.,149.,"可断招　·　"+help,27,GOLD)
		solid(639.,174.,321.*minf(1.,b.breach_window/1.134),3.,GOLD)
	elif b.staggered:
		ink_band(Rect2(626,126,348,51),Color(VERMILION,.941))
		stamp(800.,149.,"破绽已开　·　追击",26,PALE)
	elif b.message_left>.013:
		var width=minf(888.,b.message.length()*28.+97.)
		ink_band(Rect2(800-width*.5,125,width,55),Color(INK,.91))
		stamp(800,151,b.message,26,PALE,width-42.)
	if b.trial>=0:
		var q=Rect2(1170,130,397,89)
		ink_band(q,Color(DEEP,.893))
		var amount=b.trial_readout()
		stamp(1365.,155.,b.EVENTS[b.trial]+"　"+amount+"　余 %d 秒"%ceili(b.trial_timer),24,PALE,351)
		stamp(1365.,190.,b.EVENT_HELP[b.trial],22,SHELL,351)
	if busy:
		var pts=b.volley
		var ix=b.chain_index
		var cur=b.ultimate_id
		var name=Gear.ACT[cur]
		var chip=Rect2(587,757,426,75)
		ink_band(chip,Color(DEEP,.842))
		if cur!=Gear.BARE:badge(Vector2(636.,795.),cur,56.)
		stamp(800.,789.,name,36,SHELL,228.,BRUSH)
		stamp(950.,792.,"%d / %d"%[ix+1,pts.size()],21,PALE,81.)
		for j in pts.size():
			solid(624.+j*348./pts.size(),817.,maxf(3.,348./pts.size()-3.),3.,GOLD if j<=ix else SLATE)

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
	if not b.boss:
		var trial=b.trial>=0 and b.site<=0
		var next=0 if trial else b.site if b.site>0 else b.aim_site
		if next>=0:
			var point=b.objective() if trial else b.world.sites[next]
			var v=stage_ref.project(point)-hero
			var distance=b.p.distance_to(point)
			var toward=v.normalized()
			if distance>(7.5 if trial else 9.):
				var scale_d=minf(499./maxf(.001,absf(toward.x)),236./maxf(.001,absf(toward.y)))
				var q=Vector2(800,450)+toward*scale_d
				var side=toward.orthogonal()*9.
				draw_colored_polygon(PackedVector2Array([q+toward*15.,q+side-toward*8.,q-toward*4.,q-side-toward*8.]),SLATE)
				draw_label(q-toward*36.+Vector2(0,26),(b.EVENTS[b.trial] if trial else b.world.names[next])+" %d丈"%roundi(distance),22,INK,true,FONT,Color(SHELL,.852))
	for v in b.mobs:
		if not v.alive or (v.kind!=b.ELITE and not v.elite_mark):continue
		var q=stage_ref.project(v.pos,2.68)
		solid(q.x-42,q.y,84.,9.,INK)
		solid(q.x-40,q.y+2,80.*v.hp/v.max_hp,5.,EMBER)
	for e in b.texts:
		if g.low and not e.hero:continue
		var q=stage_ref.project(e.p,e.z)
		q.y-=49.*sqrt(e.age/.58)
		if e.hero:
			var name=["扑咬","飞羽","近袭","冲锋","震地"][e.kind]
			draw_label(q-Vector2(0,16),name+" -"+str(e.num),34,VERMILION,true,FONT,SHELL)
		elif q.y>126 and q.y<812 and q.x>90 and q.x<1530 and q.distance_to(hero)>114. and not(q.x<305 and q.y<321):
			var fade=clampf(2.87-5.*e.age,0.,1.)
			draw_label(q,str(e.num),33 if e.big else 24,Color(PALE if e.big else SHELL,fade),true,FONT,Color(DEEP,.781*fade))
	if g.held>=0 and g.touch_drag:
		draw_circle(g.anchor,73.,Color(DEEP,.25))
		draw_arc(g.anchor,73.,0,TAU,48,Color(SHELL,.61),2.)
		draw_circle(g.anchor+(g.cursor-g.anchor).limit_length(60.),34.,Color(DEEP,.571))

func wrap_text(x:float,y:float,s:String,n:int,pt:int=28,c:Color=INK,line:float=44.):
	var msg=s
	var i=0
	while not msg.is_empty():
		var count=mini(n,msg.length())
		if msg.length()>n and msg.length()<n*2-2:count=ceili(msg.length()*.5)
		if count<msg.length() and msg[count] in ["，","。","！","。","、","%"]:count+=1
		var q=msg.left(count)
		stamp(x,y+i*line,q,pt,c)
		msg=msg.substr(count)
		i+=1

func tiles(gear:bool):
	var k=b.kit
	var q=board("开匣" if gear else "领悟",1264,732)
	var setlist=k.reserve if gear else k.insight
	var summary="选一件，立即参战。同名升阶，三阶招式再变。" if gear else "%s · 第 %d 级　　选一门心法，立即生效"%[Gear.REALMS[k.rank-1],k.grade]
	stamp(800.,q.y+142.,summary,27,GRAY)
	for i in setlist.size():
		var id=setlist[i]
		var cx=800.+(i-(setlist.size()-1)*.5)*387.
		var r=Rect2(cx-179.,q.y+188,358,376)
		var over=keybox(r,"take" if gear else "study",i)
		style_box(r,SHELL if over else Color("eef0e3"),VERMILION if over else Color(GRAY,.336),2 if over else 1)
		text(r.position.x+19.,r.position.y+32.,"0%d"%(i+1),24,VERMILION)
		if gear:
			badge(Vector2(cx,q.y+275.),id,142.)
			var level=k.level[id]
			var desc=Gear.USE[id] if level==0 else (Gear.SECOND[id] if level==1 else Gear.LAST[id])
			stamp(cx,q.y+382.,Gear.NAMES[id],42,INK,297.,BRUSH)
			var near=Gear.Sets.active_members(k.level,id).size()
			var next="升至"+Gear.GRADES[level+1] if level>0 else ("合招 · "+Gear.Sets.NAMES[Gear.Sets.of(id)] if near>=1 else "新得 · 立即出招")
			stamp(cx,q.y+432.,next,25,VERMILION,308.)
			wrap_text(cx,q.y+482,desc,10,27,INK,39.)
		else:
			var entry=Gear.INSIGHTS[id]
			var p=Vector2(cx,q.y+266)
			var shape=PackedVector2Array([p+Vector2(0,-39),p+Vector2(39,0),p+Vector2(0,39),p+Vector2(-39,0),p+Vector2(0,-39)])
			draw_colored_polygon(shape,VERMILION)
			draw_polyline(shape,Color(GOLD,.625),3)
			stamp(cx,p.y,entry[0].left(1),38,SHELL,.0,BRUSH)
			stamp(cx,q.y+352.,entry[0],43,INK,277.,BRUSH)
			stroke_line(cx-61,q.y+391,cx+61,q.y+391,DARK_GOLD)
			wrap_text(cx,q.y+437,entry[1],10,27,INK,38.)
	if gear:
		row([["later","稍后再选"],["see","查看法宝"]],q.y+597,224.)
	else:stamp(800,q.y+631,"点选一项" if touch else "点选或按 1 至 3 领悟",27,GRAY)

func bag():
	pass

func boon_page():
	var k=b.kit
	var q=board("破境",1298.,730.)
	stamp(800.,q.y+139.,b.boss_name+"已伏诛　·　选一门神通带入下一关，回复 30 点气血",27,GRAY,1090)
	var stage=k.gate
	for i in 3:
		var data=Gear.BOONS[Gear.Road.BOON_ORDER[stage]*3+i]
		var x=800.+(i-1)*388.
		var r=Rect2(x-183,q.y+194.,366.,374.)
		var over=keybox(r,"boon",i)
		style_box(r,INK if over else SHELL,DARK_GOLD if over else Color(INK,.32),2)
		var pt=Vector2(x,q.y+275.)
		draw_circle(pt,51.,VERMILION)
		draw_arc(pt,45.,.0,TAU,64,PALE,1.7,true)
		stamp(x,pt.y,data[0].left(1),54,SHELL,0.,BRUSH)
		stamp(x,q.y+367.,data[0],46,PALE if over else INK,0.,BRUSH)
		wrap_text(x,q.y+426.,data[1],12,24,SHELL if over else GRAY,35.)
	stamp(800,q.y+638.,("点选一门神通" if touch else "点选或按 1 至 3 领悟")+"　·　进入"+b.JOURNEY[stage+1],28,VERMILION)

func map_page():
	var q=board("昆仑",1280.,780.)
	var rect=Rect2(219.,q.y+141.,678.,482.)
	style_box(rect,Color("d4dfd9"),Color("849b97"),1)
	for j in 19:
		var base=rect.position+Vector2(67.+fposmod(j*147.36,533.),82.+fposmod(j*79.713,374.))
		var w=44.+fposmod(j*7.42,41.)
		var pts=PackedVector2Array()
		for i in 33:
			var t=i/32.
			pts.append(base+Vector2((t-.5)*2.*w,-w*(1.-absf(2.*t-1.))*(.72+.087*sin(t*24.+j)+.068*sin(t*57.22))))
		draw_colored_polygon(pts,Color(SLATE,.068+.021*(j%4)))
	var scale_m=Vector2(4.163,-2.941)
	var point=rect.get_center()+b.p*scale_m
	var pin=b.site if b.site>0 else b.aim_site
	if pin>0:
		draw_dashed_line(point,rect.get_center()+b.world.sites[pin]*scale_m,Color(VERMILION,.791),2.,9.)
	for i in b.world.sites.size():
		var p=rect.get_center()+b.world.sites[i]*scale_m
		if p.distance_to(point)<54.:p.y-=38. if point.y>p.y else -38.
		var done=i==0 or i in b.kit.visits
		var box=Rect2(p-Vector2(61.,32.),Vector2(122.,64.))
		var h=(not done and keybox(box,"track",i)) or pin==i
		style_box(box,VERMILION if h else Color(SHELL,.675),Color(INK,.126),1)
		stamp(p.x,p.y,b.world.names[i],28,SHELL if h else Color(GRAY,.668) if done else INK)
	draw_circle(point,13.,SHELL)
	draw_circle(point,9.,VERMILION)
	if pin>0:
		stamp(1129,288,b.world.names[pin]+" · %d 丈"%roundi(b.p.distance_to(b.world.sites[pin])),39,INK)
		stamp(1129,357,b.world.GIFTS[pin],29,VERMILION)
	else:stamp(1129,315,"七处地标已探明",34,INK)
	if pin>0:stamp(1129,407,"可得"+Gear.NAMES[Gear.TREASURES[pin]] if pin in [1,3,5,7] else "随机炼宝一阶",26,SLATE)
	stamp(1129,474,"朱点是你，点地名可指路。",26,GRAY)
	stamp(1129,533,"每处地标各有一份奖励。",25,SLATE,392)
	stamp(1129,578,"妖王提前 2 秒现身。" if not b.boss else b.boss_name+"已现身。",25,SLATE)
	stamp(1129,644,"已探明 %d / 7　·　战斗暂停"%b.kit.visits.size(),25,GRAY)
	row([["mapback","收起地图",true]],q.y+655,239.)

func draw_page():
	var q
	match page:
		"treasure","upgrade":tiles(page=="treasure")
		"inventory":bag()
		"crossroad":boon_page()
		"map":map_page()
		"guide","codex":
			q=board("招式与操作",1226,752)
			var entries=[
				["移动 · 瞬步","WASD 或拖动移动。Shift 瞬步，临近命中时躲开可反斩，回 18 气。"],
				["换招 · Q","自动随敌变招。按 1 剑、2 枪、3 掌、4 符，或按 0 恢复随势。"],
				["万宝录 · I","法宝全自动出招。两件同组，选为领招便有合击。按 B 开匣。"],
				["单放 · E","选领招法宝，按 E 施展它的绝式。按 Tab 或滚动鼠标换领招。"],
				["借势 · E","瞬步掠过水面、林地、桥面后按 E 回锋。气够时同时单放。"],
				["齐鸣 · 空格","满气按空格或右键，所有法宝接力放绝式。瞬步与换招照常可用。"],
				["闯关 · M","M 看图，J 查妖谱。妖王亮出金环时可单放或反斩断招。破境自动存档。"]]
			for i in entries.size():
				var y=q.y+153+i*65
				text(259,y,entries[i][0],29,VERMILION,206.)
				text(473,y,entries[i][1],26,INK,866.)
				stroke_line(253,y+31,1348,y+31,Color(GRAY,.128))
			row([["see" if b else "close","返回法宝" if b else "返回",true]],q.y+625.)
		"settings":
			q=board("设置",851,562)
			stamp(800,328,"低动效会减轻震动、闪光和飘雪。",29)
			row([["sound",toggle("音效",not g.quiet)],["low",toggle("低动效",g.low)]],401,243.)
			row([["close","返回",true]],557.)
		"credits":
			q=board("制作",1035,592)
			stamp(800,324,"一念斩万妖　·　Inkbound  0.1.1",36,VERMILION)
			stamp(800,391,"Godot 4.5.1　·　Blender 4.4.3",31)
			stamp(800,453,"原创像素画、三维模型与战斗音效，制作使用了人工智能辅助。",26,GRAY)
			stamp(800,511,"字体使用霞鹜文楷、马善政与志莽行书子集　·　SIL OFL 1.1",25,GRAY)
			row([["close","返回",true]],606.)
		"pause","ending":
			var over=page=="ending"
			q=board(("破关" if b.won else "身陨") if over else "暂停",1176.,684.)
			var k=b.kit
			stamp(800,274,"%s · 第 %d 级　　%s　　斩妖 %d　　最高连斩 %d"%[Gear.REALMS[k.rank-1],k.grade,time_text(b.time),b.kills,b.max_chain],34)
			stamp(800,348,k.worn_text(),32,VERMILION,1049.)
			var words=k.learned_text()
			if words.length()>41:words=words.left(40)+"…"
			stamp(800,405,"心法　"+words,25,GRAY,1065.)
			if over:
				stamp(800,474,"降伏妖王 %d　·　完成试炼 %d　·　反斩 %d 次　·　最高斩妖 %d"%[b.victories,b.optional,b.ripostes,g.best],29)
				stamp(800,538,("六关已过　·　可携带全部法宝继续挑战" if b.won else "无尽 %d 劫　·　最高 %d 劫"%[maxi(0,b.victories-6),g.best_endless] if b.endless else "看准朱红预警，变向或瞬步避开。"),26,SLATE)
				var buttons=[["statistics","本局战绩"],["retry","同局再战",not b.won],["fresh","另起一局"],["home","回到山门"]]
				if b.won:buttons.push_front(["endless","再战无尽",true])
				row(buttons,625.,189.)
			else:
				stamp(800,457,b.chapter_text+"　·　妖潮 %d 重　·　已降伏 %d 王　·　试炼 %d / %d"%[b.furor,b.victories,b.optional,b.attempted],25,SLATE)
				row([["close","继续",true],["see","万宝录"],["statistics","战绩"],["bestiary","妖谱"],["map","地图"]],504.,181.)
				row([["low",toggle("低动效",g.low)],["sound",toggle("音效",not g.quiet)],["quitrun","退出本局"]],615.,232.)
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
	if not b:title()
	else:
		battlefield()
		topbar()
	if page!="":
		actions.clear()
		draw_page()
