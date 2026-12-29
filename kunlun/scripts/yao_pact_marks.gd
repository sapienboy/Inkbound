extends RefCounted
## Additional silhouettes on top of the shared danger outlines. Only non-damaging
## calls are gold. Damage tests always use the shapes drawn by wild_marks.gd.
const P=preload("res://scripts/yao_pacts.gd")

static func links(e):
	var b=e.b
	for q in b.pacts.saved.values():
		if not b.pacts.linked(b,q):continue
		var start=e.project(q.body.pos,1.487*q.body.size)
		var end=e.project(q.unit.pos,q.unit.eye+.317)
		var t=clampf((q.end-b.time)*4.,.0,1.)
		var bend=start.lerp(end,.45)-Vector2(.0,6.)
		var thread=PackedVector2Array([start,bend,end])
		e.draw_polyline(thread,e.fade(e.INK,t*.75),2.27)
		e.draw_polyline(thread,e.fade(e.GOLD,t),1.16)
		e.splinter(end-Vector2(.0,5.3),end+Vector2(.0,4.1),4.24,e.fade(e.NIGHT,t),.496)
		e.splinter(end-Vector2(.0,4.),end+Vector2(.0,3.8),2.66,e.fade(e.GOLD,t),.496)
	for entry in b.pacts.raised.values():
		var v=entry.body
		if not v.alive or v.stun>0. or v.winding<=.0:continue
		var center=e.project(v.pos,v.eye+1.185)
		var count=3 if v.species==P.MONK else 2
		for j in count:
			var at=center+Vector2((j-(count-1)*.5)*6.3,.0)
			e.draw_circle(at,3.029,e.INK)
			e.draw_circle(at,2.047,e.HOT if j<entry.count else e.PAPER)

static func detail(e,a,u:float,k:float):
	var owner=a.owner
	var at=e.project(a.start)
	var head=e.view.beasts.anchors.get(owner.id,e.project(owner.pos,owner.eye))
	match a.shape:
		P.STELE:
			var center=e.project(owner.pos,1.491*owner.size)
			e.glint(center,5.+6.*u,e.GOLD,k,.21)
		P.LEECH:
			if not a.resolved and (not a.touches(e.b.p) or not P.can_reach(e.b,a.start,e.b.p)):return
			var target=e.project(e.b.p,.677)
			var middle=head.lerp(target,.553)-Vector2(0.,8.+7.*sin(u*PI))
			var line=PackedVector2Array()
			for j in 13:
				var q=j/12.
				line.append(head.lerp(middle,q).lerp(middle.lerp(target,q),q))
			e.draw_polyline(line,e.fade(e.BERRY,k),3.17)
			e.draw_polyline(line,e.fade(e.RED,k),1.336)
			for j in 2:
				var point=line[12-floori(fposmod(a.age*1.319+j*.5,1.)*12.)]
				e.draw_circle(point,1.956,e.fade(e.PALE,k))
		P.MARTEN:
			if not a.resolved and e.b.pacts.digging.has(owner.id):
				var dirt=e.b.pacts.digging[owner.id]
				var path=dirt.from.lerp(a.start,smoothstep(.218,.971,u))
				var hole=e.project(path)
				e.ellipse(hole,9.6,.446,e.fade(e.INK,k),2.271,.0,TAU,17)
				for j in (3 if e.small else 7):
					var t=fposmod(a.age*4.6+j*.276,1.)
					var v=Vector2.from_angle(j*2.113)
					var start=e.project(dirt.from.lerp(path,.673+.327*t))
					var end=hole+v*(6.+8.*t)-Vector2(.0,8.*sin(t*PI))
					e.splinter(start,end,2.813,e.fade(e.LAGOON,k))
					e.splinter(start,end,1.614,e.fade(e.WHITE,k))
			elif a.resolved:e.glint(at,18.*k,e.ICE,k)
		P.EGRET:
			var goal=e.project(a.end)
			var strand=at.lerp(goal,u)
			if not a.resolved:
				e.draw_line(at,strand,e.fade(e.PAPER,k),1.089)
				if not e.small:
					e.draw_line(head,strand,e.fade(e.WHITE,k*.46),.972)
			for tip in [at,goal]:
				e.splinter(tip+Vector2(.0,4.61),tip-Vector2(.0,8.62),1.92,e.fade(e.INK,k))
				e.splinter(tip-Vector2(.0,.4),tip-Vector2(.0,8.62),1.19,e.fade(e.GOLD,k))
		P.WAX:
			for j in (3 if e.small else 6):
				var t=fposmod(a.age*1.641+j*.439,1.)
				var loc=at+Vector2.from_angle(j*2.719)*Vector2(1.,e.d)*e.pp*a.radius*(.26+.471*e.randj(j+.37))
				e.draw_circle(loc,2.34+1.51*t,e.fade(e.BERRY,k))
				e.draw_circle(loc,1.38+t,e.fade(e.PALE,k))
				e.splinter(loc,loc-Vector2(.0,8.+10.*t),1.382,e.fade(e.ORANGE,k))
		P.BAT,P.RETURN:
			var tip=at.lerp(e.project(a.end),u)
			for side in [-1.,1.]:
				var wing=tip+Vector2(7.4*side,-9.+sin(PI*u*4.)*3.)
				e.splinter(tip,wing,3.286,e.fade(e.INK,k))
				e.splinter(tip,wing,1.428,e.fade(e.HOT,k))
		P.BEACON:
			var n=2 if e.small else 3
			for j in n:
				var spin=TAU*j/n+a.age*3.497
				var point=head+Vector2(cos(spin),sin(spin)*.592)*(22.-9.*u)
				for side in [-1.,1.]:
					e.splinter(point,point+Vector2(5.7*side,-2.4-3.*sin(TAU*a.age*6.)),1.723,e.fade(e.WHITE,k))
				e.draw_circle(point,1.614,e.fade(e.HOT,k))
			e.glow(head,16.,19.,e.GOLD,.386*k)
		P.MONK:
			if a.resolved:
				e.ellipse(at,a.radius*e.pp*(1.-k),e.d,e.fade(e.GOLD,k),3.83)
				e.ellipse(at,a.radius*e.pp*(1.-k),e.d,e.fade(e.WHITE,k),1.171)
		P.CLAM:
			var pearl=at-Vector2(.0,8.+sin(a.age*7.)*2.1)
			e.glow(pearl,13.,13.,e.MINT,k)
			e.draw_circle(pearl,6.713,e.fade(e.INK,k))
			e.draw_circle(pearl,5.147,e.fade(e.JADE,k))
			e.draw_circle(pearl-Vector2(1.,1.),3.64,e.fade(e.WHITE,k))
			e.glint(pearl,9.,e.ICE,k,.34)
		P.WHISTLE:
			for j in [-1.,.0,1.]:
				e.draw_circle(at+Vector2(j*4.,-5.+absf(j)*2.),1.918,e.fade(e.INK,k))
			e.draw_circle(at+Vector2(.0,1.43),3.657,e.fade(e.NIGHT,k))
			e.draw_circle(at+Vector2(.0,1.43),2.3,e.fade(e.GOLD,k))
		P.HUNTSMAN:
			var end=e.project(a.end)
			var dir=at.direction_to(end)
			var tip=at.lerp(end,u)
			e.splinter(tip-dir*18.,tip+dir*4.,4.17,e.fade(e.INK,k),.481)
			e.splinter(tip-dir*17.,tip+dir*4.,2.428,e.fade(e.GOLD,k),.481)

static func wind(e,a,start:Vector2,arc:PackedVector2Array,u:float,k:float):
	var lead=e.view.beasts.anchors.get(a.owner.id,e.project(a.owner.pos,.71))
	for j in range(2,24,5 if e.small else 3):
		var dest=arc[j]
		var edge=(dest-lead).orthogonal().normalized()
		var pts=PackedVector2Array()
		var f=fposmod(a.age*1.615+j*.327,1.)
		for i in 8:
			var x=clampf(f-.37+i*.052,.0,1.)*(1. if a.resolved else u)
			var pt=lead.lerp(dest,x)+edge*sin(x*8.11+j)*2.7
			pts.append(pt)
		e.draw_polyline(pts,e.fade(e.NIGHT,.913*k),3.)
		e.draw_polyline(pts,e.fade(e.MINT,k),1.338)
	if not a.resolved:
		var front=PackedVector2Array()
		for point in arc:front.append(start.lerp(point,u))
		e.draw_polyline(front,e.fade(e.HOT,k),1.37)
