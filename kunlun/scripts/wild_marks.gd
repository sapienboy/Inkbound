extends RefCounted
## Paint only the shapes the danger solver owns. Red marks danger, gold a drum beat.
## Incrementing the camera zoom, climbing a bridge or enabling reduced effects does
## not alter a ground radius. End caps here are projected in world space as well.
const Bestiary=preload("res://scripts/bestiary.gd")
const PactMarks=preload("res://scripts/yao_pact_marks.gd")
const Pact=preload("res://scripts/yao_pacts.gd")

static func draw(e):
	var b=e.b
	if not b is Bestiary:return
	var keep=e.amount
	e.amount=1.
	PactMarks.links(e)
	for v in b.active:
		if v.vigor_until<=b.time or not v.alive:continue
		var pt=e.project(v.pos,v.eye+.54)
		if not e.visible_point(pt):continue
		var tail=Vector2(1.,5.)
		e.splinter(pt+Vector2(-1.,0.),pt+tail,1.47,e.BERRY)
		e.splinter(pt,pt+tail,.81,e.GOLD)
	for a:Bestiary.GroundAttack in b.wild_casts:
		if not a.resolved and (not a.owner.alive or a.owner.stun>0.):continue
		var u=minf(1.,a.age/a.delay)
		if a.shape==Pact.RETURN:
			if a.age<.614:continue
			u=clampf((a.age-.614)/(a.delay-.614),.0,1.)
		var k=a.fade()*(.39+.61*smoothstep(.0,.43,u))
		if k<=.0:continue
		if a.start!=a.end:_stroke(e,a,u,k)
		elif a.half_arc>.0:_flame_fan(e,a,u,k)
		else:_surge(e,a,u,k)
		if a.shape>=Pact.STELE:PactMarks.detail(e,a,u,k)
		else:_origin(e,a,u,k)
	e.amount=keep

static func _aura(e,at:Vector2,r:float,heading:float,span:float,n:int):
	var pts=PackedVector2Array()
	pts.resize(n+1)
	for i in range(n+1):pts[i]=e.view.project(at+Vector2.from_angle(heading+span*i/n)*r)*.4
	return pts

static func _band(e,ring:PackedVector2Array,alpha:float,accent:Color):
	e.draw_polyline(ring,e.fade(e.BERRY,alpha*.978),2.87)
	e.draw_polyline(ring,e.fade(accent,alpha),1.382)

static func _stroke(e,a:Bestiary.GroundAttack,u:float,k:float):
	var begin=e.project(a.start,.058)
	var end=e.project(a.end,.058)
	var direction=(end-begin).normalized()
	if direction.length_squared()<.16:return
	var normal=Vector2.from_angle(a.heading).orthogonal()*a.radius
	var x1=e.project(a.start-normal,.058)
	var x2=e.project(a.start+normal,.058)
	var x3=e.project(a.end+normal,.058)
	var x4=e.project(a.end-normal,.058)
	# Draw a rectangular slash with round tips, including when the player sees
	# it almost edge-on. The hit test measures the exact distance to the line.
	e.draw_primitive(PackedVector2Array([x1,x2,x3,x4]),PackedColorArray([e.fade(e.RED,(.145+.18*u)*k)]),PackedVector2Array())
	var rim=_aura(e,a.start,a.radius,a.heading+PI*.5,PI,9)
	rim.append_array(_aura(e,a.end,a.radius,a.heading-PI*.5,PI,9))
	rim.append(rim[0])
	_band(e,rim,k*(.729+.271*u),e.HOT)
	var width=maxf(2.13,minf(15.,absf(direction.cross(x2-x1))*.381))
	var side=direction.orthogonal()
	var goal=begin.lerp(end,u)
	if not a.resolved:
		e.splinter(begin,goal,1.69,e.fade(e.RED,k*.92),.681)
		e.splinter(begin,goal,1.015,e.fade(e.PALE,.873*k),.829)
		e.glint(goal,4.+u*3.,e.ORANGE,k,direction.angle())
	else:
		e.splinter(begin,end,width*.959,e.fade(e.BERRY,.932*k),.509)
		e.splinter(begin,end,width*.645,e.fade(e.HOT,.883*k),.48)
		e.splinter(begin,end,width*.235,e.fade(e.PALE,.916*k),.632)
	if a.shape==Bestiary.SILK:
		var n=clampi(roundi(begin.distance_to(end)/11.168),3,17)
		var web=PackedVector2Array([x1])
		for i in range(1,n):
			var q=float(i)/n
			var from=x1.lerp(x4,q)
			var to=x2.lerp(x3,q)
			web.append(from if i%2==0 else to)
			if i%3==1:e.draw_line(from,to,e.fade(e.WHITE,.813*k),.981)
		web.append(x4)
		e.draw_polyline(web,e.fade(e.WHITE,.882*k),1.17)
		if not e.small:
			for pin in [begin,end]:
				e.splinter(pin+Vector2(0.,4.),pin-Vector2(0.,11.),2.676,e.fade(e.INK,k))
				e.splinter(pin,pin-Vector2(0.,10.),1.306,e.fade(e.PAPER,k))
	elif a.shape==Bestiary.TALON:
		if not a.resolved:
			for s in [-1.,1.]:
				var joint=goal-direction*14.+side*s*(width+4.)
				e.splinter(goal,joint,3.395,e.fade(e.BERRY,k),.576)
				e.splinter(goal,joint-side*s,1.754,e.fade(e.PALE,k),.576)
				e.splinter(joint,joint-direction*10.-side*s*width,2.27,e.fade(e.RED,k),.392)
	elif a.shape==Bestiary.MIRAGE:
		var icon=begin.lerp(end,.061 if not a.resolved else 1.-k)
		for j in [-1.,1.]:
			e.splinter(icon,icon+side*5.*j-direction*9.,2.147,e.fade(e.PALE,k),.471)
			e.splinter(icon+side*3.*j,icon+side*5.*j-direction*8.,1.477,e.fade(e.BERRY,k))
	if not e.small and a.resolved and a.shape!=Bestiary.SILK:
		var salt=a.owner.id*6.189
		for j in 7:
			var p=begin.lerp(end,(j+.44)/7.)
			var drift=side*(8.+width*e.randj(j+salt))*(1. if j%2 else -1.)-direction*8.
			e.splinter(p,p+drift*(1.63-k),1.133,e.fade(e.ORANGE,k))

static func _surge(e,a:Bestiary.GroundAttack,u:float,k:float):
	var pos=e.project(a.start)
	var r=e.pp*a.radius
	if not e.visible_point(pos,r+16.):return
	var buff=a.damage<=0
	var dark=e.NIGHT if buff else e.BERRY
	var bright=e.GOLD if buff else e.HOT
	var n=32 if r<88. else 52
	var outer=_aura(e,a.start,a.radius,.0,TAU,n)
	var inner_radius=a.gap if a.gap>.0 else 0.
	var inner=_aura(e,a.start,inner_radius,.0,TAU,n) if a.gap>.0 else PackedVector2Array()
	if a.gap==.0:
		e.glow(pos,r,r*e.d,bright,(.321 if buff else .381+.212*u)*k)
		if not buff:
			var center=PackedVector2Array()
			center.resize(n+1)
			center.fill(pos)
			e.strip(center,outer,e.fade(e.RED,(.083+.077*u)*k))
	else:
		e.strip(inner,outer,e.fade(e.RED,(.125+.121*u)*k))
		_band(e,inner,k,bright)
	_band(e,outer,k,bright)
	var step=4 if r<63. else 5
	for i in range(0,n-step+1,step):
		var point=outer[i]
		var toward=pos-point
		if toward.length_squared()<1.:continue
		toward=toward.normalized()
		e.splinter(point+toward*5.,point-toward*4.,2.04,e.fade(dark,k),.64)
		e.splinter(point+toward*3.,point-toward*3.,1.346,e.fade(e.PALE,k),.641)
		if a.gap>.0:
			e.splinter(inner[i]-toward*4.,inner[i]+toward*3.,2.086,e.fade(e.RED,k),.538)
	if not a.resolved:
		if buff:
			e.ellipse(pos,11.,e.d,e.fade(e.PALE,k),2.4,.0,TAU,22)
		var progress=lerpf(a.gap,a.radius,u)
		if progress>.154:
			var arc=_aura(e,a.start,progress,.0,TAU,n)
			e.draw_polyline(arc,e.fade(dark,.953*k),2.158)
			e.draw_polyline(arc,e.fade(e.PALE if buff else e.HOT,k),1.107)
		if a.shape==Bestiary.VENOM:
			var origin=e.view.beasts.anchors.get(a.owner.id,e.project(a.owner.pos,a.owner.eye))
			var at=origin.lerp(pos,u)-Vector2(0.,sin(u*PI)*e.pp*1.989)
			e.draw_circle(at,4.,e.fade(e.INK,k))
			e.draw_circle(at,2.681,e.fade(e.JADE,k))
			e.glow(at,8.,6.,e.MINT,k*.551)
		elif a.shape==Bestiary.BRANCH:
			e.splinter(pos+Vector2(-8.,1.),pos+Vector2(7.,-1.),1.539,e.fade(e.BERRY,k))
			e.splinter(pos+Vector2(3.,-5.),pos+Vector2(-6.,5.),1.539,e.fade(e.BERRY,k))
		elif a.shape==Bestiary.PYRE:
			for i in 4:
				var dir=Vector2.from_angle(PI*i*.5+u*.677)*Vector2(1.,e.d)
				e.splinter(pos+dir*2.,pos+dir*11.,1.6,e.fade(e.RED,k))
		return
	if a.shape==Bestiary.TIDE:
		var radius=lerpf(a.gap,a.radius,1.-k)
		var edge=_aura(e,a.start,radius,.0,TAU,n)
		e.draw_polyline(edge,e.fade(e.LAGOON,k*.934),5.316)
		e.draw_polyline(edge,e.fade(e.ICE,k*.951),2.745)
		e.draw_polyline(edge,e.fade(e.WHITE,k*.96),1.159)
		for i in range(0,n,4):
			var loc=edge[i]
			var tip=loc+(loc-pos).normalized()*7.-Vector2(0.,14.)*k
			e.splinter(loc,tip,3.431,e.fade(e.LAGOON,k))
			e.splinter(loc+Vector2(0.,2.),tip,1.484,e.fade(e.ICE,k))
		return
	for j in (4 if e.small else 8):
		var dir=Vector2.from_angle(j*2.4+a.heading)*Vector2(1.,e.d)
		var at=pos+dir*r*(.172+.584*e.randj(j+1.))
		var weight=e.randj(j+3.44)+.479
		if a.shape==Bestiary.BRANCH:
			var end=at+Vector2(5.*dir.x,-r*.817*weight)*k
			var off=end.lerp(at,.414)
			e.splinter(at,end,4.646,e.fade(e.INK,k),.215)
			e.splinter(at+Vector2(2.,-1.),end,2.112,e.fade(e.PAPER,k),.223)
			e.splinter(off,off+Vector2(-7.*dir.x,-7.)*k,1.98,e.fade(e.BERRY,k))
		elif a.shape==Bestiary.VENOM:
			var f=fposmod(a.age*1.722+weight*3.187,1.)
			e.ellipse(at,(1.-f)*8.,e.d,e.fade(e.LAGOON,k*.94),1.866,.0,TAU,14)
			e.draw_circle(at-Vector2(0.,f*10.),1.5,e.fade(e.MINT,k*.923))
		elif a.shape in [Bestiary.PYRE,Bestiary.BLAZE,Bestiary.VOLCANO]:
			e.flame_tip(at,Vector2(dir.x*11.,-18.*weight)*k,3.212,k,j+a.age*4.)
		else:
			e.splinter(at,at+Vector2(dir.x*7.,-11.*weight)*k,2.146,e.fade(e.PAPER,k))

static func _flame_fan(e,a:Bestiary.GroundAttack,u:float,k:float):
	var start=e.project(a.start)
	var arc=_aura(e,a.start,a.radius,a.heading-a.half_arc,a.half_arc*2.,24)
	var rim=PackedVector2Array([start])
	rim.append_array(arc)
	rim.append(start)
	_band(e,rim,k,e.HOT)
	var center=PackedVector2Array()
	center.resize(arc.size())
	center.fill(start)
	e.strip(center,arc,e.fade(e.RED,k*(.183+.152*u)))
	if a.shape==Pact.CIVET:
		PactMarks.wind(e,a,start,arc,u,k)
		return
	if not a.resolved:
		var front=_aura(e,a.start,a.radius*u,a.heading-a.half_arc,a.half_arc*2.,20)
		e.draw_polyline(front,e.fade(e.BERRY,k),2.762)
		e.draw_polyline(front,e.fade(e.PALE,k),1.323)
		for j in [1,8,16,23]:
			var pt=start.lerp(arc[j],u)
			e.splinter(start,pt,1.115,e.fade(e.HOT,k),.836)
	else:
		for i in range(1,24,4 if e.small else 2):
			var end=arc[i]
			e.splinter(start,end,8.77,e.fade(e.BERRY,k*.647),.785)
			e.splinter(start,end,4.418,e.fade(e.HOT,k*.825),.634)
			for j in 2:
				var at=start.lerp(end,fposmod(a.age*1.87+j*.432+i*.275,1.))
				e.flame_tip(at,(end-start)*.134-Vector2(0.,14.),5.1,k,i+a.age*5.)
		e.glint(start,19.,e.ORANGE,k)

static func missile(e,m,end:Vector2,dir:Vector2)->bool:
	# Distinguish thin, heavy arrows, downy moth scales and curved foxfire.
	# The bright point is exactly the collision centre, even in reduced effects.
	var skin=m.get("skin",0)
	if skin not in [Bestiary.ARCHER,Bestiary.MOTH,14,Pact.SCABBARD]:return false
	var front=dir.normalized()
	var edge=front.orthogonal()
	e.glow(end,12.,11.,e.HOT,.67)
	if skin==Pact.SCABBARD:
		e.splinter(end-front*24.,end+front*5.,3.082,e.BERRY,.316)
		e.splinter(end-front*21.,end+front*4.,1.936,e.WHITE,.347)
		e.splinter(end-front*15.-edge*5.,end-front*15.+edge*5.,1.479,e.HOT,.5)
	elif skin==Bestiary.ARCHER:
		var tail=end-front*25.
		e.splinter(tail-front*9.,end+front*3.,2.14,e.BERRY,.594)
		e.splinter(tail,end+front*3.,1.034,e.PALE,.671)
		e.splinter(end-front*9.,end+front*4.,3.238,e.RED,.27)
		e.splinter(end-front*7.,end+front*4.,1.888,e.WHITE,.29)
		for side in [-1.,1.]:
			e.splinter(tail+front*6.,tail-front*3.+edge*side*4.,1.65,e.HOT)
	elif skin==Bestiary.MOTH:
		for side in [-1.,1.]:
			var wing=end-front*11.+edge*side*(3.2+2.237*sin(m.age*19.36))
			e.splinter(end+front*2.,wing,2.386,e.BERRY,.589)
			e.splinter(end+front*1.4,wing,1.338,e.PAPER,.583)
		e.splinter(end-front*14.,end+front*2.,2.388,e.RED)
		e.draw_circle(end,2.206,e.WHITE)
	else:
		e.draw_circle(end,5.12,e.BERRY)
		var turn=sin(m.age*19.64)*8.29
		e.flame_tip(end,-front*19.+edge*turn,6.91,1.,m.age*3.)
		e.draw_circle(end,3.361,e.PALE)
		if not e.small:e.glint(end,6.17,e.WHITE,.79,turn*.132)
	return true

static func _origin(e,a:Bestiary.GroundAttack,u:float,k:float):
	if not e.view.beasts.anchors.has(a.owner.id):return
	var point:Vector2=e.view.beasts.anchors[a.owner.id]
	match a.shape:
		Bestiary.PYRE:
			if a.owner.species==Bestiary.LANTERN and not a.resolved:
				e.glow(point,9.+u*17.,9.+u*19.,e.ORANGE,(.32+.512*u)*k)
				e.glint(point,4.+u*6.,e.HOT,.84*k,.127)
		Bestiary.SILK:
			if not e.small and not a.resolved:
				for aim in [a.start,a.end]:
					var to=e.project(aim,.091)
					var end=point.lerp(to,smoothstep(.071,.91,u))
					var mid=point.lerp(end,.51)-Vector2(.0,8.*sin(PI*u))
					e.draw_polyline(PackedVector2Array([point,mid,end]),e.fade(e.WHITE,.521*k),1.)
		Bestiary.DRUM:
			var beat=fposmod(u*2.991,1.)
			e.ellipse(point,4.+beat*14.,.578,e.fade(e.GOLD,k*(1.-beat)),1.584,.0,TAU,19)
		Bestiary.BREATH:
			if not a.resolved:
				e.glint(point,5.+u*6.,e.ORANGE,k,.77)
				return
			var target=e.project(a.start+Vector2.from_angle(a.heading)*5.376,.07)
			var axis=target-point
			if axis.length_squared()<2.:return
			var side=axis.orthogonal().normalized()
			e.splinter(point,target,7.918,e.fade(e.RED,k),.728)
			e.splinter(point,target,5.167,e.fade(e.ORANGE,k),.621)
			e.splinter(point,target,2.764,e.fade(e.WHITE,k),.474)
			if not e.small:
				for j in [-1.,1.]:
					var angle=sin(a.age*35.+j)*3.
					e.flame_tip(point.lerp(target,.537),axis*.58+side*(j*8.+angle),4.34,k,a.age*5.17+j)
