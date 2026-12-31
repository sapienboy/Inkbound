extends RefCounted
## Gold marks an invitation. Enemy paths are rendered in a separate pass over it.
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
	var alpha=minf(1.,tide.active*3.)*(.48 if s.urgent else .89)
	for i in n:
		var a=PI*(.87+(i+1.)/(n+1.)*1.26)+sin(sec*.386)*.09
		var side=Vector2(cos(a),sin(a)*s.d)
		var loc=center+side*(37.8 if not low else 31.)-Vector2(0.,12.+1.8*sin(a*5.+sec*3.))
		var dir=Vector2(-cos(a)*.76,.92).normalized()
		sword(s,loc,dir,15.3+3.07*cos(a*4.+sec),alpha,false)
	if not low:s.ellipse(center-Vector2(0.,13.),41.,s.d,s.fade(s.PALE,.495*alpha),.93,PI*1.017,TAU-.061,26)

static func stroke(s,e):
	var u=clampf((e.age-s.lag)/e.life,0.,1.)
	var gain=1.-smoothstep(.36,1.,u)
	var detail=not s.small and not s.simple
	if e.n<0:
		var pivot=s.project(e.a,.12)
		var ring=e.r*s.pp*(1.-pow(1.-u,3.))
		for i in 3:
			var a=i*TAU/3.+.68*u
			s.ellipse(pivot,ring,s.d,s.fade(s.INK,.71*gain),3.16,a,a+1.87,25)
			s.ellipse(pivot,ring,s.d,s.fade(EDGE,gain),1.47,a+.14,a+1.87,24)
			if detail:s.ellipse(pivot,ring*.925,s.d,s.fade(s.GOLD,.787*gain),1.36,a-.37,a+1.22,16)
		return
	if e.style==1:
		var pos=s.project(e.a,.27)
		var dir=Vector2(-.28+.24*e.n,1.).normalized()
		var scale=e.r*s.pp
		if e.fall:
			var height=19.+(1.-u)*87.
			var tip=pos-dir*height
			s.ellipse(pos,scale*.66,s.d,s.fade(s.GOLD,.65),1.)
			s.splinter(tip-dir*61.,tip,4.41,s.fade(s.GOLD,.59))
			sword(s,tip,dir,44.,.96,detail)
		else:
			s.ellipse(pos,scale*(.4+.64*u),s.d,s.fade(s.GOLD,.75*gain),2.03)
			s.splinter(pos-dir*79.,pos,7.1*gain,s.fade(s.GOLD,.77*gain),.69)
			sword(s,pos,dir,49.,gain,detail)
			s.glint(pos,22.*(1.-u),s.GOLD,gain)
			if detail:
				for i in 7:
					var a=i*2.41
					var k=Vector2(cos(a),sin(a)*s.d)
					s.splinter(pos+k*scale*u*.53,pos+k*scale*(.51+.522*u)-Vector2(0.,12.*gain),1.59,s.fade(EDGE,gain))
		return
	var start=s.project(e.a,.716)
	var end=s.project(e.z,.716)
	var dir=start.direction_to(end)
	if dir==Vector2.ZERO:return
	var cross=dir.orthogonal()
	var front=start.lerp(end,clampf(.26+u*2.34,.0,1.))
	var width=(4.84 if e.style==0 else 3.28)*(.36+gain*.64)
	s.splinter(start,end,width*1.96,s.fade(s.INK,.84*gain),.694)
	s.splinter(start,end,width*1.57,s.fade(BRONZE,.93*gain),.693)
	s.splinter(start,front,width*1.16,s.fade(s.GOLD,gain),.51)
	s.splinter(start,front,width*.626,s.fade(s.WHITE,gain),.62)
	sword(s,front,dir,37. if e.style==0 else 29.,gain,detail)
	if not detail:return
	for j in 7:
		var x=fposmod(j*.217+u*.279,1.)
		var n=-1. if j%2 else 1.
		var base=start.lerp(end,x)+cross*n*width*(1.17+.57*sin(x*3.))
		var len=minf(28.,start.distance_to(end)*.23)
		s.splinter(base-dir*len,base+dir*len*.478+cross*n*(u*10.+1.),1.14,s.fade(s.PALE,.819*gain))
	if e.style==0 or e.n==0:s.glint(front,18.9,s.GOLD,gain*.95,dir.angle()+.69)

static func draw(s):
	var state=s.b.tide
	if state.waiting>0.:
		s.amount=1.
		offer(s,state)
	if state.active>.0:
		s.amount=.926
		crest(s,state)
	s.amount=.482 if s.urgent else .627 if s.simple else .97 if s.lavish else .891
	for cut in state.strokes:stroke(s,cut)
	s.amount=1.
