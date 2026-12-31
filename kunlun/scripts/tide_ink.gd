extends RefCounted
## Gold marks an invitation. Enemy paths are rendered in a separate pass over it.
const Silk=preload("res://scripts/relic_ink_silk.gd")
const BRONZE=Color("9e532c")
const HILT=Color("175761")
const EDGE=Color("fff5c5")

# A four-faced blade, an upswept guard, a wrapped grip and a trailing knot.
static func sword(s,tip:Vector2,dir:Vector2,length:float,alpha:float,detail:bool):
	if length<3. or alpha<=.03 or not s.visible_point(tip,length+8.):return
	var side=dir.orthogonal()
	var h=tip-dir*length*.73
	var mid=h.lerp(tip,.73)
	var v=side*maxf(1.42,length*.057)
	var end=h-dir*length*.263
	var line=maxf(.67,length*.024)
	s.splinter(end-dir*1.2,tip+dir*2.,length*.087+1.,s.fade(s.INK,alpha),.317)
	s.draw_line(h,end,s.fade(s.INK,alpha),line*3.56)
	s.draw_line(h,end,s.fade(HILT,alpha),line*2.06)
	for k in [-1.,1.]:
		var color=s.GOLD if k<0 else EDGE
		s.tri(h,mid+v*k*.59,tip,s.fade(color,alpha))
		s.tri(h,h+v*k,mid+v*k*.59,s.fade(color,alpha))
		var cross=h+side*k*length*.146+dir*length*.043
		s.splinter(h-dir*line,cross+side*k*line,line*2.57,s.fade(s.INK,alpha),.468)
		s.splinter(h,cross,line*1.443,s.fade(s.GOLD,alpha),.46)
		if detail:
			s.splinter(cross,cross-dir*length*.087,line,s.fade(s.PALE,alpha))
			s.splinter(h+dir*1.6,mid+v*k*.419,line*.7,s.fade(BRONZE,.81*alpha))
	s.draw_circle(end,line*1.63,s.fade(s.GOLD,alpha))
	s.draw_circle(h,line*1.92,s.fade(EDGE,alpha))
	if not detail:return
	for i in 3:
		var knot=h.lerp(end,.26+i*.25)
		s.draw_line(knot-side*line,knot+side*line+dir,s.fade(s.GOLD,alpha),line*.58)
	var tail=end+side*(.193*length)+dir*(length*.035)
	s.splinter(end,tail,1.82,s.fade(BRONZE,alpha))
	s.splinter(tail,tail+dir*length*.237+side*length*.089,1.49,s.fade(s.ORANGE,alpha))
	s.glint(mid,length*.138,s.GOLD,alpha*.729,.32)

static func offer(s,tide):
	var at=s.project(tide.seal,.05)
	var detail=not s.small and not s.simple
	var t=s.t if detail else 0.
	var glow=.87+.12*sin(t*5.)
	var r=tide.REACH*s.pp
	var dir=Vector2(.226,1.).normalized()
	if not s.visible_point(at,12.):
		var axis=(at-Vector2(320.,180.)).normalized()
		var border=minf(267./maxf(.01,absf(axis.x)),128./maxf(.01,absf(axis.y)))
		var tip=Vector2(320.,180.)+axis*border
		sword(s,tip,axis,23.,1.,false)
		return
	var outer=tide.EDGE*s.pp
	var q=clampf(tide.waiting/tide.LINGER,0.,1.)
	# Only the inner disc grants the six-second offer on contact. The wider
	# broken ring states the real distance for the counter.
	for i in 8:
		var angle=TAU*i/8.
		s.ellipse(at,outer,s.d,s.fade(s.INK,.44),1.54,angle,angle+.374,9)
		s.ellipse(at,outer,s.d,s.fade(s.PALE,.79),.72,angle,angle+.374,9)
		var tail=at+Vector2(cos(angle),sin(angle)*s.d)*outer
		if detail:s.splinter(tail-Vector2(0.,2.8),tail+Vector2(0.,2.8),1.27,s.fade(s.GOLD,.84),.5)
	# A short dark incision anchors the invitation in the surface. Keep
	# both actual interaction radii untouched.
	var cross=dir.orthogonal()
	s.brush(at-cross*r*.78,at+cross*r*.96,r*.118,s.fade(s.INK,.82),3,2)
	if detail:
		for hand in [-1.,1.]:
			var tail=at+cross*hand*r*.39
			var peak=at+cross*r*hand*.829-dir*r*.993
			Silk.ribbon(s,tail,peak+dir*r*.71,peak,3.68,[s.NIGHT,BRONZE,s.PALE],.76*glow,hand)
	s.glow(at,r*1.81,r*1.14,s.GOLD,.44*glow)
	s.ellipse(at,r,s.d,s.fade(s.INK,.86),3.46)
	s.ellipse(at,r,s.d,s.fade(BRONZE,.96),2.31)
	s.ellipse(at,r,s.d,s.fade(EDGE,1.),1.86,-PI*.5,-PI*.5+TAU*q,41)
	s.ellipse(at,r*.792,s.d,s.fade(s.GOLD,.88),1.01)
	for i in 6:
		var a=i*TAU/6.+t*.822
		var k=Vector2(cos(a),sin(a)*s.d)
		s.splinter(at+k*r*.719,at+k*r*1.16,1.69,s.fade(s.INK,.86),.55)
		s.splinter(at+k*r*.752,at+k*r*1.13,1.02,s.fade(s.GOLD,.979),.55)
	if detail:
		for i in 9:
			var climb=fposmod(t*.462+i*.735,1.)
			var pos=at-dir*(62.*climb)+Vector2(sin(i*41.+t*2.)*r*.718,0.)
			s.splinter(pos,pos-dir*(2.+climb*7.),.89,s.fade(s.PALE,1.-climb))
		s.glow(at-dir*33.,24.,53.,s.GOLD,.53*glow)
	sword(s,at,dir,52.+2.4*sin(t*4.1),1.,true)
	s.glint(at,11.6*glow,s.GOLD,.871)

static func crest(s,tide):
	var low=s.small or s.simple
	var sec=0. if s.small else s.t
	var center=s.project(s.b.p,1.23)
	var n=clampi(ceili(tide.active),1,8)
	var full=clampi(roundi(tide.full),1,8)
	var alpha=(.47 if s.urgent or s.b.ultimate>.0 else .81)
	var spread=smoothstep(.0,.23,tide.elapsed) if not low else 1.
	# Consume the outer swords in pairs. Retain the angular spacing of all
	# the other slots across the second boundary, avoiding a visible jump.
	for i in n:
		var index=(full>>1)-1-(i>>1) if i%2==0 else (full>>1)+(i>>1)
		var a=PI*(.87+(index+1.)/(full+1.)*1.26)+sin(sec*.386)*.09
		var side=Vector2(cos(a),sin(a)*s.d)
		var loc=center+side*(37.8 if not low else 31.)-Vector2(0.,13.+1.8*sin(a*5.+sec*3.))
		var dir=Vector2(-cos(a)*.76,.92).normalized()
		var visible=smoothstep(.0,.32,tide.active-i)*spread
		sword(s,loc-dir*(1.-visible)*6.,dir,14.3+2.07*cos(a*4.+sec),alpha*visible,false)
	if not low:Silk.arc(s,center-Vector2(0.,13.),41.,s.d,PI*1.017,PI*.964,2.7,[s.NIGHT,s.GOLD,s.PALE],alpha*spread)

# A blade lands exactly at the point used by the queued hit. The tip closes
# the last few pixels before the flash, even on the shortest (136 ms) drop.
static func star(s,e,u:float,gain:float,detail:bool):
	var pos=s.project(e.a,.27)
	var dir=Vector2(-.28+.24*e.n,1.).normalized()
	var side=dir.orthogonal()
	var scale=e.r*s.pp
	if not s.visible_point(pos,scale+63.):return
	if e.fall:
		var tip=pos-dir*(1.-u*(.38+.62*u))*105.
		var weight=.409+.591*u
		for j in 2:
			Silk.arc(s,pos,scale*(.72-.41*u),s.d,PI*j+u*1.5,2.35,3.49,[s.NIGHT,BRONZE,s.GOLD],weight)
		s.brush(tip-dir*87.,tip,5.32,s.fade(s.GOLD,.81*weight),e.n,1)
		if detail:
			for hand in [-1.,1.]:
				var tail=tip-dir*62.+side*hand*9.
				Silk.ribbon(s,tail,tail+dir*42.-side*hand*4.,tip,3.32,[BRONZE,s.GOLD,EDGE],weight,hand)
		sword(s,tip,dir,44.,.96,detail)
		return
	var rise=1.-pow(1.-u,3.)
	var palette=[s.INK,BRONZE,EDGE]
	# The pommel leans back an instant after impact, without drifting
	# from the strike. Gold leaf peels away along the motion of the blade.
	dir=dir.rotated((.11 if e.n%2 else -.11)*sin(u*PI))
	s.brush(pos-dir*84.,pos,7.1*gain,s.fade(s.GOLD,.83*gain),e.n,1)
	for i in 3:
		var angle=i*TAU/3.+rise*.71
		Silk.arc(s,pos,scale*(.18+.813*rise),s.d,angle,1.79,6.31,palette,gain)
	sword(s,pos,dir,46.+3.*rise,gain,detail)
	s.glint(pos,22.*(1.-u),s.GOLD,gain)
	if detail:
		for i in 7:
			var a=i*2.41+e.n
			var v=Vector2(cos(a),sin(a)*s.d)
			var p=pos+v*scale*(.17+.72*rise)-Vector2(0.,sin(PI*u)*(9.+i*1.7))
			var hand=1. if i%2 else -1.
			Silk.leaf(s,p,v.normalized().rotated(hand*u),5.-u*3.,2.06,BRONZE,EDGE,gain)

static func pass_edge(s,start:Vector2,end:Vector2,hand:float,width:float,u:float,gain:float,seed:int,detail:bool):
	var length=start.distance_to(end)
	if length<2.4 or gain<.047:return
	var dir=start.direction_to(end)
	var side=dir.orthogonal()*hand
	var pressure=minf(1.,length/41.)
	var w=width*pressure
	var span=side*w
	# A dark run along the swept line fixes the exact contact. The gold
	# paint clears out of the centre and trails the passing sword.
	s.brush(start,end,w*1.77,s.fade(s.INK,.9*gain),seed,2)
	s.brush(start,end,w*1.17,s.fade(BRONZE,.88*gain),seed,1)
	var bank=start.lerp(end,.621)+span*(1.56-u*.89)
	Silk.ribbon(s,start,bank,end,1.494*w,[BRONZE,s.GOLD,s.WHITE],gain,hand)
	s.splinter(start+span*.13,end,w*.436,s.fade(EDGE,gain),.61)
	if not detail or length<24.:return
	# Leave a broken second bank. Vary the toothy dry edge while the arm
	# moves, but keep each individual stroke stable through hit stop.
	var lift=(1.27+.81*u)
	s.brush(start.lerp(end,.16)-span*lift,end-span*.32,.73*w,s.fade(s.GOLD,.76*gain),seed)
	for j in 3:
		var offset=clampf(.21+.279*j+u*.13,.0,1.)
		var value=1. if j%2 else -1.
		var tip=start.lerp(end,offset)+span*value*(1.17+u*1.32)
		var len=minf(19.,length*.124)
		s.splinter(tip-dir*len,tip+dir*len*.764+side*u*3.,1.05,s.fade(EDGE,.91*gain))

static func sweep(s,e,u:float,gain:float,detail:bool):
	var start=s.project(e.a,.716)
	var end=s.project(e.z,.716)
	var axis=end-start
	var length=axis.length()
	if length<1.2:return
	var dir=axis/length
	var wide=e.style==0
	var hand=-1. if e.n%2==0 else 1.
	var width=(4.59 if wide else 3.24)*(.417+gain*.583)
	var q=clampf(u/(.412 if wide else .349),.0,1.)
	var flight=1.-pow(1.-q,1.844)
	var front=start.lerp(end,.178+.822*flight)
	var hero=s.project(s.b.p,1.17)
	var along=(hero-start).dot(dir)
	var across=absf((hero-start).dot(dir.orthogonal()))
	# The cut can run straight through the hero. Remove the opaque bank
	# only there, preserving the ink on both sides and the real endpoints.
	var keep=clampf(s.pp*.83,12.,19.)
	if across<keep and along> -keep and along<length+keep:
		var delta=sqrt(maxf(.0,keep*keep-across*across))
		var a=start+dir*clampf(along-delta,.0,length)
		var z=start+dir*clampf(along+delta,.0,length)
		pass_edge(s,start,a,hand,width,u,gain,e.n,detail)
		pass_edge(s,z,end,hand,width,u,gain,e.n,detail)
		s.splinter(a,z,.64,s.fade(EDGE,.24*gain))
	else:pass_edge(s,start,end,hand,width,u,gain,e.n,detail)
	var mass=smoothstep(7.,keep+2.,hero.distance_to(front))
	sword(s,front,dir,35. if wide else 27.,gain*mass,detail)
	if detail and (wide or e.n==0):s.glint(front,16.9,s.GOLD,gain*.95*mass,dir.angle()+.69)
	if not wide and e.n==0 and flight>.7:
		# The four converging lines share one finishing bloom.
		var bloom=(flight-.7)*3.333
		s.glint(end,(12.+7.*bloom),EDGE,gain*mass,dir.angle()-.731)
		if detail:
			for j in 4:
				var turn=dir.rotated(j*PI*.5+.757)
				var tip=end+turn*(8.+bloom*17.)
				Silk.leaf(s,tip,turn,5.1,2.05,BRONZE,EDGE,gain*mass)

static func stroke(s,e,pressure:bool):
	var u=clampf((e.age-s.lag)/e.life,.0,1.)
	var gain=1.-smoothstep(.36,1.,u)
	var detail=not s.small and not s.simple and not pressure and (s.lavish or not s.dense)
	if e.n<0:
		var pivot=s.project(e.a,.12)
		var ring=e.r*s.pp*(1.-pow(1.-u,3.))
		if ring<14.:return
		for i in 3:
			var a=i*TAU/3.+.68*u
			Silk.arc(s,pivot,ring,s.d,a,1.93,7.92,[s.INK,BRONZE,EDGE],gain)
			if detail:Silk.arc(s,pivot,ring*.91,s.d,a-.37,1.51,3.44,[BRONZE,s.GOLD,EDGE],gain*.85)
	elif e.style==1:star(s,e,u,gain,detail)
	else:sweep(s,e,u,gain,detail)

static func draw(s,pressure:bool=false):
	var state=s.b.tide
	if state.waiting>0.:
		s.amount=1.
		offer(s,state)
	if state.active>.0:
		s.amount=.926
		crest(s,state)
	s.amount=.482 if pressure else .627 if s.simple else .97 if s.lavish else .891
	for cut in state.strokes:stroke(s,cut,pressure)
	s.amount=1.
