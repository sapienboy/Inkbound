extends RefCounted
## One visual accent per group of impacts. Time follows the combat simulation.
## A long burst can change the displayed total every frame without resetting
## the spring or forcing every digit to move in unison.
var serial=-1
var last=0
var last_time=-1.
var pulse=-4.
var accent=-4.
var next_pulse=.0
var last_milestone=-4.
var strength=.0
var emphatic=0
var pending=0
var turns=0
var change_at=[]
var glyph=""
var mark=0
var jump=.0
var prev_pain=-1

func restart(run:int,now:float):
	serial=run
	last=0
	last_time=now
	pulse=-4.
	accent=-4.
	last_milestone=-4.
	next_pulse=.0
	mark=0
	jump=.0
	emphatic=0
	turns=0
	pending=0
	change_at.clear()
	glyph=""
	prev_pain=-1

func recall(run:int,b):
	# The first still after a checkpoint is a record of earlier kills.
	restart(run,b.time)
	prev_pain=b.hurt_frame
	last=b.chain
	mark=last
	glyph=str(last)
	for j in glyph.length():change_at.append(-4.)

func crossed(number:int,previous:int)->int:
	if floori(number/10000.)>floori(previous/10000.):return 4
	if floori(number/1000.)>floori(previous/1000.):return 3
	if floori(number/100.)>floori(previous/100.):return 2
	return int(floori(number/10.)>floori(previous/10.))

func advance(run:int,b,quiet:bool):
	var now=b.time
	var number=b.chain
	if serial!=run or now<last_time or number<last or prev_pain!=b.hurt_frame:
		restart(run,now)
		prev_pain=b.hurt_frame
	last_time=now
	if number>last or pending>0 and now>=next_pulse:
		pending+=number-last
		var rank=crossed(number,mark)
		var text=str(number)
		var n=text.length()
		while change_at.size()<n:change_at.append(-4.)
		# All digits that have changed since this contraction lift together.
		var priority=rank>=2 and (rank>emphatic or now-last_milestone>.35)
		var punch=now>=next_pulse or priority
		if punch:
			var beat=rank
			if beat>0 and now-last_milestone<.35 and beat<=emphatic:beat=0
			if beat>0:
				accent=now
				last_milestone=now
				emphatic=beat
			for j in n:
				if j>=glyph.length() or text[n-1-j]!=glyph[glyph.length()-1-j]:change_at[j]=now
			pulse=now
			strength=minf(1.,.46+.136*sqrt(pending)+.184*beat)
			next_pulse=now+(.224 if beat>=2 else .116 if pending<4 else .157)
			glyph=text
			pending=0
			turns+=1
			mark=number
		last=number
	jump=.0 if quiet else lift(now-pulse)*strength

func lift(age:float)->float:
	if age<.0 or age>.261:return .0
	# Snap upwards, settle through the starting baseline, then ease to rest.
	if age<.051:return 1.-pow(1.-age/.051,3.)
	if age<.149:return 1.-1.17*smoothstep(.051,.149,age)
	return -.17*(1.-smoothstep(.149,.261,age))

func spear(ui,a:Vector2,z:Vector2,w:float,c:Color,mid=.35):
	var v=z-a
	var m=a+v*mid
	var o=v.orthogonal().normalized()*w
	ui.draw_primitive(PackedVector2Array([a,m-o,z,m+o]),PackedColorArray([c]),PackedVector2Array())

func script_size(count:int)->int:
	return 96 if count<=3 else 86 if count==4 else 77 if count==5 else 68 if count==6 else 59

# The same point that draws the lacquer underline releases a sword at a
# century. Its tip travels outwards while the counter keeps receiving hits.
func sword_echo(ui,heel:Vector2,edge:Vector2,age:float,fade:float):
	if age<.0 or age>.66 or fade<=.0:return
	var rank=emphatic
	var fadeout=1.-smoothstep(.187,.644,age)
	var stroke=1.-pow(1.-clampf((age+.017)/.195,.0,1.),3.)
	var after=1.-smoothstep(.048,.33,age)
	var c=Color("ffb647",fadeout*fade)
	var light=Color("fff4cd",fadeout*fade)
	var dark=Color("141e25",fadeout*fade)
	var fill=Color("a62119",fadeout*fade)
	var v=Vector2(.935,-.355) if rank==2 else Vector2(.919,-.395)
	var w=Vector2(-v.y,v.x)
	var root=edge+Vector2(9.,-3.)
	var length=(81. if rank==2 else 115.)*stroke
	var tip=root+v*length
	var ctr=root+v*length*.636
	if after>.0:
		spear(ui,heel+Vector2(3.,1.),tip+v*12.,9.7*after,Color(c,.7*fade*after))
		spear(ui,heel+Vector2(11.,4.),tip+v*19.,3.4*after,Color(ui.SHELL,.965*fade*after))
	if stroke<.2:return
	var thick=6.+after*4.+(1.54 if rank>=3 else .0)
	spear(ui,root-v*18.,tip+v*7.,thick+3.8,dark,.29)
	spear(ui,root-v*11.,tip+v*1.,thick,fill,.24)
	spear(ui,root-v*3.,tip,thick*.79,c,.33)
	spear(ui,root-w*3.,tip,thick*.42,light,.24)
	# A curved split guard, two crisp facets and a moving point of light.
	for side in [-1.,1.]:
		var wing=root+w*(side*(14.+4.*after))+v*8.
		spear(ui,root-v*3.,wing,5.4,dark,.594)
		spear(ui,root-v*1.,wing,3.03,c,.591)
		spear(ui,root+v*3.,wing+v*1.2,1.2,light)
		var a=root+w*side*(thick+5.)+v*14.
		spear(ui,a,tip+w*side*9.+v*(5. if side==-1 else -8.),1.25,c)
	ui.inlay(root,5.92,dark)
	ui.inlay(root,4.28,c)
	ui.inlay(root,2.41,light)
	var hot=ctr.lerp(tip,clampf(age/.274,.0,1.))
	var size=15.*after+3.8
	spear(ui,hot-w*size,hot+w*size,2.1,light,.5)
	spear(ui,hot-v*size*1.23,hot+v*size*1.23,2.2,light,.5)
	if rank>=3:
		for side in [-1.,1.]:
			var a=root+v*51.
			var z=a+w*32.*side+v*34.
			spear(ui,a,z,2.34,dark)
			spear(ui,a,z+v*5.,1.68,c)

func show(ui,at:Vector2):
	var b=ui.b
	var still=ui.g.low
	advance(ui.g.generation,b,still)
	if b.chain<3 or b.ended:return
	letter(ui,at,b.chain,b.time,b.chain_duration,still)
	if not still and ui.g.effect_mode!=2:release(ui,at,b)

func release(ui,at:Vector2,b):
	var logbook=ui.g.display.stage.impact
	var n=str(b.chain).length()
	var edge=at+Vector2(n*script_size(n)*.548+54.,5.)
	var first=at+Vector2(-13.,42.)
	var age=b.time-logbook.wave_at
	var echo=b.time-logbook.callout
	if age>=.0 and age<.352 and logbook.wave_count>0:
		var scale=smoothstep(4.,18.,float(logbook.wave_count))
		var u=1.-pow(1.-clampf(age/.274,.0,1.),2.36)
		var k=(1.-smoothstep(.117,.35,age))*(.719+.281*scale)
		var to=edge+Vector2(15.+scale*35.,-9.)
		var tip=first.lerp(to,u)
		var from=first.lerp(to,maxf(.0,u-.56))
		spear(ui,from,tip,3.26,Color(ui.GOLD,k))
		spear(ui,from+Vector2(2.,-2.),tip+Vector2(6.,-2.),1.63,Color(ui.SHELL,k))
		ui.Cadence.star(ui,tip,11.+scale*7.,Color(ui.SHELL,k))
	# The sword that leaves the seal at every hundred carries the jade
	# dragon engraving at five hundred. It travels in the HUD margin only.
	if echo<.0 or echo>.811 or logbook.peak<500 or logbook.peak%500!=0 or b.chain<logbook.peak:return
	var high=logbook.peak%1000==0
	var u=clampf(echo/.771,.0,1.)
	var k=(1.-smoothstep(.56,1.,u))*smoothstep(.0,.063,u)
	var fly=1.-pow(1.-u,4.)
	var mouth=edge+Vector2(34.+fly*(53. if high else 41.),-11.-fly*32.+11.*sin(u*PI))
	var size=(.383 if high else .305)*(.78+.22*fly+.094*lift(echo))
	var angle=-.32+.28*sin(u*PI)
	for i in 3:
		var tail=edge+Vector2(-4.+i*7.,-6.-i*4.)
		var neck=mouth+Vector2(-20.,-3.+i*5.)
		var front=Color(ui.BLUE if i!=1 else ui.PALE,k*.95)
		spear(ui,tail,neck,6.2,Color(ui.DEEP,.863*k))
		spear(ui,tail+Vector2(.0,-2.),neck,2.18,front)
	ui.draw_set_transform(mouth,angle,Vector2.ONE*size)
	ui.draw_texture_rect_region(ui.Cadence.Dragon.ATLAS,Rect2(-170.,-111.,312.,216.),ui.Cadence.Dragon.FACE,Color(Color.WHITE,k))
	ui.draw_set_transform(Vector2.ZERO)
	if high:ui.Cadence.star(ui,mouth+Vector2(8.,-13.),11.*(1.-u),Color(ui.SHELL,k))

func record(ui,at:Vector2,number:int):
	var n=str(number).length()
	letter(ui,at-Vector2((n*script_size(n)*.548+55.)*.5,-6.),number,.0,2.28,true)

func letter(ui,at:Vector2,number:int,now:float,left:float,still:bool):
	var word=str(number)
	var count=word.length()
	var alpha=clampf(left*3.21,.0,1.)
	var age=now-accent
	var glow=.0 if still else 1.-smoothstep(.052,.424,age)
	var hit=.0 if still else 1.-smoothstep(.032,.182,now-pulse)
	var scarlet=Color("e04225")
	var dark=Color("101b22")
	var gold=Color("ffcd55")
	var pale=Color("fff4cd")
	var ink=Color(dark,alpha)
	var pt=script_size(count)
	var cell=pt*.548
	var width=count*cell
	var spot=at+Vector2(2.,.0 if still else -jump*3.1)
	var base=spot+Vector2(-18.,19.)
	var head=base+Vector2(width+64.,-19.)
	var end=head+Vector2(16.,-43.)
	var c=Color(dark,.935*alpha)
	# Brushed mass, split bristles and a sliver of exposed lacquer.
	var path=PackedVector2Array([base+Vector2(-3,16),base+Vector2(3,2),base+Vector2(-6,5),base+Vector2(9,-19),base+Vector2(9,-38),base+Vector2(28,-50),end-Vector2(11.,6.),end-Vector2(25.,-7.),end,head+Vector2(5.,3.),head+Vector2(18.,-2.),head+Vector2(-5.,10.),head+Vector2(1.,13.),base+Vector2(28.,12.)])
	ui.draw_colored_polygon(path,c)
	for j in 5:
		var a=base+Vector2(8.+j*2.,-39.-j*3.)
		var z=end-Vector2(23.+(j*37)%41,6.+2.*j)
		spear(ui,a,z,2.2 if j%2 else 1.,Color(dark,alpha*(.95-j*.128)),.3)
	spear(ui,base+Vector2(-12.,24.),head+Vector2(50.,-4.),6.73,Color(ui.VERMILION,alpha),.28)
	spear(ui,base+Vector2(-7.,24.),head+Vector2(22.,5.),3.81,Color(scarlet,alpha),.37)
	spear(ui,base+Vector2(1.,21.),head+Vector2(29.,1.),1.64,Color(gold if count>=3 else pale,alpha),.53)
	spear(ui,base+Vector2(4.,28.),base+Vector2(width+24.,13.),1.13,Color(dark,.87*alpha))
	if not still and emphatic>=2:sword_echo(ui,base+Vector2(-5.,24.),head+Vector2(9.,5.),age,alpha)
	# Fine ink spatter stays at the far side of the brush, away from numerals.
	for i in 6:
		var pt_ink=head+Vector2(16.+i*4.76,-24.+sin(i*37.774)*11.-i*1.433)
		ui.draw_circle(pt_ink,1.1+float(i%3)*.737,Color(dark,.79*alpha))
	if glow>.0:
		var tint=gold if emphatic>1 else scarlet
		var gain=glow*alpha
		var line=base+Vector2(width+68.+(1.-glow)*34.,-57.)
		spear(ui,base+Vector2(-4.,12.),line,6.*glow,Color(tint,.855*gain))
		spear(ui,base+Vector2(5.,14.),line+Vector2(17.,-6.),1.68,Color(ui.SHELL,gain))
		for i in (3 if emphatic==1 else 8 if emphatic==2 else 11):
			var v=Vector2.from_angle(-1.41+.236*i)
			var p=head+Vector2(-5.,-8.)+v*(19.+(1.-glow)*(22.+i*2.))
			spear(ui,p,p+v*(7.+glow*14.),2.02,Color(pale if i%2 else tint,gain))
	# Taller leading digits, a heavy ink keyline and a registration shadow.
	for j in count:
		var changed=.0 if still else lift(now-change_at[count-j-1])*strength
		var pos=spot+Vector2(j*cell+cell*.5,-changed*10.5-2.85*j)
		var t=Transform2D.IDENTITY
		t.x=Vector2(1.+.069*changed+.04*glow,-.099)
		t.y=Vector2(-.185,1.+changed*.196+glow*.14)
		t.origin=pos.round()
		ui.draw_set_transform_matrix(t)
		var ch=word.substr(j,1)
		var amt=.0 if count<2 else float(j)/(count-1)
		var light=Color("fff8dd") if number<30 else pale.lerp(gold,amt*.41)
		if number>=100:light=Color("ffe999").lerp(gold,.73*amt)
		if number>=1000:light=Color("fff0ae").lerp(Color("ffae43"),.89*amt)
		if number>=10000:light=Color("fff0ab").lerp(Color("ffb431"),.37+.55*amt)
		var depth=5.2+hit*1.75
		ui.draw_label(Vector2(-1.,depth),ch,pt,Color(ui.VERMILION,alpha),true,ui.BRUSH,ink)
		ui.draw_label(Vector2(.0,1.),ch,pt,Color(ui.VERMILION,alpha),true,ui.BRUSH,ink)
		ui.stamp(.0,-2.,ch,pt,Color(light.lerp(Color.WHITE,glow*.865),alpha),.0,ui.BRUSH)
	ui.draw_set_transform(Vector2.ZERO)
	var seal=spot+Vector2(width+29.,-4.-count*1.84)
	var slap=.0 if still else lift(age-.041)
	ui.draw_set_transform(seal+Vector2(0.,-4.*slap),.082-.079*slap,Vector2.ONE*(1.074+maxf(.0,slap)*.238))
	if number>=10000:ui.ink_band(Rect2(-24.,-38.,48.,76.),Color(gold,alpha))
	ui.ink_band(Rect2(-22.,-36.,44.,72.),Color(dark,alpha))
	ui.ink_band(Rect2(-20.,-34.,40.,68.),Color(Color("b72516").lerp(scarlet,glow),alpha))
	ui.draw_rect(Rect2(-16.,-29.,32.,58.),Color(pale,alpha*.941),false,1.26)
	ui.stamp(.0,-14.,"连",29,Color(ui.SHELL,alpha),.0,ui.BRUSH)
	ui.stamp(.0,14.,"斩",29,Color(ui.SHELL,alpha),.0,ui.BRUSH)
	ui.draw_set_transform(Vector2.ZERO)
	if glow>.0 and emphatic>=2:
		var f=clampf(age/.268,.0,1.)
		var tip=base.lerp(head+Vector2(43.,-22.),f)
		ui.draw_line(tip+Vector2(-18.,5.),tip+Vector2(18.,-5.),Color(pale,alpha*glow),2.3,true)
		ui.draw_line(tip+Vector2(-2.,-12.),tip+Vector2(2.,12.),Color(pale,alpha*glow),1.92,true)
	var t=clampf(left/2.28,.0,1.)
	if t<.833:
		var begin=base+Vector2(17.,24.)
		var span=Vector2(width+24.,-12.)
		spear(ui,begin,begin+span,3.,Color(dark,.88*alpha))
		spear(ui,begin,begin+span*t,2.1,Color(gold,.981*alpha))
