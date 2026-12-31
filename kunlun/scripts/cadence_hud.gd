extends RefCounted
## The game owns all numbers. These marks only travel inside the existing
## plaques. Tooltips remain on the original controls and stay active during a hit.
const Gear=preload("res://scripts/loadout.gd")
const Dragon=preload("res://scripts/ink_dragon.gd")

static func spring(age:float)->float:
	if age<.0 or age>=.264:return .0
	if age<.054:return 1.-pow(1.-age/.054,3.)
	if age<.156:return 1.-1.12*smoothstep(.054,.156,age)
	return -.12*(1.-smoothstep(.156,.264,age))

static func star(ui,p:Vector2,r:float,tint:Color):
	if r<.81 or tint.a<.056:return
	var long=Vector2(.949,-.314)*r
	var side=Vector2(.314,.949)*r*.779
	ui.flourish(p-long,p+long,tint,maxf(.72,.117*r))
	ui.flourish(p-side,p+side,tint,maxf(.72,.117*r))

static func loss(ui):
	var b=ui.b
	var read=ui.g.display.stage.impact
	var ratio=clampf(b.boss.hp/float(b.boss.max_hp),.0,1.)
	var trail=maxf(.0,read.trailing-ratio) if read.leader==b.boss.id else .0
	var end=585.+430.*ratio
	var ward=b.boss.ward>.0
	ui.ink_band(Rect2(572.,54.,456.,18.),Color(ui.DEEP,.92))
	if trail>.0001:
		ui.solid(end-.25,59.,430.*trail+.25,6.,ui.PALE)
	ui.solid(585.,59.,end-585.,6.,ui.GOLD if ward else ui.EMBER)
	ui.solid(585.,59.,end-585.,1.35,ui.SHELL if ward else ui.PALE)
	ui.stroke_line(800.,56.,800.,68.,ui.INK,2.4)
	if ui.g.low or trail<.0008:return
	var power=smoothstep(.001,.062,read.step_loss)
	var light=(1.-smoothstep(.042,.241,b.time-read.boss_blow))*minf(1.,.41+.63*power)
	var tip=Vector2(end,62.)
	ui.flourish(tip+Vector2(-4.,9.),tip+Vector2(4.,-9.),ui.SHELL,2.)
	star(ui,tip,light*(12.+6.*power),Color(ui.SHELL,light))
	if light>.1 and power>.12:
		for j in 3:
			var a=tip+Vector2(2.,.0)+Vector2(1.,j-1.)*(1.-light)*(7.+14.*power)
			ui.flourish(a,a+Vector2(6.+10.*light,(j-1.)*4.),Color(ui.PALE,light),1.6)

static func damage(ui,e,q:Vector2,fade:float,enemy_lord:bool):
	var hit=spring(e.age)
	var gain=maxf(.0,hit)
	var bold=e.big or enemy_lord
	var pt=44 if enemy_lord else 36 if bold else 26
	var amount=str(e.num)
	var front=ui.PALE if bold else ui.SHELL
	if enemy_lord:front=Color("ffd179")
	var thick=Color(ui.DEEP,fade*.941)
	var s=Transform2D.IDENTITY
	s.origin=q.round()
	s.x=Vector2(1.+hit*(.135 if bold else .063),-.061 if bold else .0)
	s.y=Vector2(-.104 if bold else .0,1.+hit*(.194 if bold else .092))
	ui.draw_set_transform_matrix(s)
	var face=ui.BRUSH if bold else ui.FONT
	if bold:
		ui.draw_label(Vector2(-.5,2.7+gain),amount,pt,Color(ui.VERMILION,fade),true,face,thick,138.)
	ui.draw_label(Vector2.ZERO,amount,pt,Color(front.lerp(ui.SHELL,gain*.71),fade),true,face,thick,138.)
	if enemy_lord and gain>.12:
		var edge=minf(69.,ui.BRUSH.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x*.5)
		star(ui,Vector2(edge+3.,-13.),10.*gain,Color(ui.PALE,fade*gain))
	ui.draw_set_transform(Vector2.ZERO)

static func reward(ui,waiting:bool):
	if ui.g.low:return
	var read=ui.g.display.stage.impact
	var age=ui.b.time-(read.boxes_at if waiting and read.boxes_at>read.claimed else read.claimed)
	if age<.0 or age>.623:return
	var x=161. if waiting else 131.
	var pale=ui.PALE
	var amount=1.-smoothstep(.082,.57,age)
	var u=1.-pow(1.-clampf(age/.48,.0,1.),2.)
	var pt=Vector2(28.+(x-28.)*u,146.-3.*u)
	ui.flourish(Vector2(21.,149.),pt+Vector2(12.,-1.),Color(pale,amount),2.)
	star(ui,pt,amount*14.,Color(ui.SHELL,amount))
	for j in 3:
		var v=Vector2.from_angle(-1.285+.473*j)
		var p=Vector2(x-3.,109.)+v*u*(12.+j*4.)
		ui.flourish(p,p+v*(6.+7.*amount),Color(pale,amount),1.86)

static func emblem(ui,word:String,slot:int,reaction:bool,left:float):
	var age=clampf((1.31 if reaction else 1.42)-left,.0,1.42)
	var quiet=ui.g.low
	var fade=clampf(left*5.,.0,1.)
	var glow=.0 if quiet else 1.-smoothstep(.033,.374,age)
	var arrive=.0 if quiet else pow(1.-clampf(age/.153,.0,1.),3.)
	var size=194. if reaction else 233.
	var home=Rect2(21.,285.,size,45.)
	if reaction:ui.notes.area(home,"相生",slot)
	else:ui.notes.area(home,"合招",Gear.Sets.SETS[slot][0],12)
	var band=home
	band.position.x-=arrive*19.
	var mid=band.get_center().y
	var tone=ui.BLUE if reaction else ui.GOLD
	var ink=Color("153743") if reaction else Color("382226")
	var tag=Color("196267") if reaction else ui.VERMILION
	var edge=band.position.x+3.
	ui.ink_band(band,Color(ui.DEEP,fade*.918))
	ui.flourish(Vector2(edge-10.,band.end.y+3.),band.end+Vector2(11.,-12.),Color(ink,fade),4.)
	ui.flourish(Vector2(edge-7.,band.end.y+1.),band.end+Vector2(8.,-7.),Color(tone,fade*.937),1.5)
	ui.ink_band(Rect2(edge+4.,mid-17.,50.,34.),Color(tag.lerp(tone,glow*.22),fade))
	ui.stamp(edge+29.,mid,"相生" if reaction else "合招",21,Color(ui.SHELL,fade),45.)
	var rise=.0 if quiet else spring(age)
	var name_x=edge+115.
	ui.draw_label(Vector2(name_x,mid-1.-rise*3.),word,28,Color(ui.PALE.lerp(ui.SHELL,glow),fade),true,ui.BRUSH,Color(ui.DEEP,fade*.74),115.)
	# Only the relics actually held are stamped. A two-piece joint never
	# paints the third mark or claims the full-set bonus.
	if not reaction:
		var owned=0
		for id in Gear.Sets.SETS[slot]:
			var active=ui.b.kit.level[id]>0
			var p=Vector2(edge+186.+13.*owned,mid+3.-2.63*owned)
			if active and not quiet:p.y-=maxf(.0,spring(age-.047*owned))*5.2
			ui.inlay(p,5.84,Color(ui.SLATE,fade))
			ui.inlay(p,4.32,Color(tone if active else ui.DEEP,fade))
			owned+=1
	if glow>.01:
		var tip=Vector2(edge+home.size.x*(1.-glow),band.end.y-5.)
		star(ui,tip,11.*glow,Color(ui.SHELL,fade*glow))

static func technique(ui):
	var b=ui.b
	var current=b.ultimate_id
	var n=b.volley.size()
	var many=n>1
	var pop=.0 if ui.g.low else spring(minf(1.,(1.64-b.ultimate)/clampf(1.17+.22*n,1.,6.77)))
	var r=Rect2(800.-(151. if many else 113.),822.,302. if many else 226.,56.)
	ui.notes.area(r,"绝式",current,12)
	ui.ink_band(r,Color(ui.DEEP,.855))
	var x=r.position.x+18.
	var mark=Vector2(r.position.x+34.,849.)
	var end=Vector2(r.end.x-12.,871.)
	ui.flourish(Vector2(x-39.,877.),end+Vector2(24.,-8.),ui.DEEP,5.31)
	ui.flourish(Vector2(x-34.,877.),end+Vector2(13.,-6.),ui.VERMILION,2.14)
	if current!=Gear.BARE:
		ui.badge(mark+Vector2(0.,-3.*pop),current,49.+7.6*pop)
		star(ui,mark+Vector2(17.,-13.),9.*pop,ui.PALE)
	var text_at=800.+(-9. if many else 17.)
	ui.draw_label(Vector2(text_at,848.-2.8*pop),Gear.ACT[current],33,ui.SHELL,true,ui.BRUSH,ui.DEEP,153.)
	if many:
		ui.stamp(r.end.x-48.,849.,str(b.chain_index+1)+"/"+str(n),21,ui.PALE,76.)
	var now=clampf((b.chain_index+1.-b.ultimate/1.64)/maxi(n,1),.0,1.)
	var tip=Vector2(lerpf(x,r.end.x-21.,now),872.)
	ui.solid(x,871.,tip.x-x,2.,ui.GOLD)
	if not ui.g.low:
		star(ui,tip,6.+4.*pop,ui.SHELL)

static func end_mark(ui)->bool:
	var read=ui.g.display.stage.impact
	var t=ui.b.time-read.finish
	if t<.0 or t>1.17 or read.score<1:return false
	var fade=1.-smoothstep(.876,1.17,t)
	var pop=.0 if ui.g.low else spring(t)
	var pos=Vector2(800.,849.-pop*3.)
	ui.ink_band(Rect2(pos-Vector2(141.,29.),Vector2(282.,58.)),Color(ui.DEEP,.889*fade))
	ui.stamp(pos.x-72.,pos.y,"齐鸣期间",24,Color(ui.PALE,fade),109.)
	ui.stamp(pos.x+37.,pos.y,str(read.score),46+roundi(8.*pop),Color(ui.SHELL,fade),97.,ui.BRUSH)
	ui.ink_band(Rect2(pos.x+86.,pos.y-20.,37.,40.),Color(ui.VERMILION,fade))
	ui.stamp(pos.x+104.,pos.y,"斩",29,Color(ui.SHELL,fade),34.,ui.BRUSH)
	ui.flourish(pos+Vector2(-148.,27.),pos+Vector2(151.,21.),Color(ui.GOLD,fade),2.)
	return true
