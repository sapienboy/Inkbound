extends RefCounted
## All rings, lanes and blades read the same positions as the combat solver.
const Land=preload("res://scripts/valley.gd")
const Book=preload("res://scripts/ridge.gd")
const INK=Color("10212c")
const JADE=Color("39bcae")
const MINT=Color("a0f6e0")
const BRONZE=Color("ae6230")
const GOLD=Color("f5be5f")
const WHITE=Color("fffae4")
const RED=Color("cf3924")
const BLUE=Color("27475a")
const HOT=Color("ff8850")
const ICES=[GOLD,MINT,WHITE]

static func shape(canvas,p:Vector2,r:float,points:Array,ink:Color):
	var vertices=PackedVector2Array()
	for xy in points:vertices.append(p+Vector2(xy[0],xy[1])*r)
	canvas.draw_colored_polygon(vertices,ink)

static func charm(c,p:Vector2,r:float,i:int):
	match i:
		0:
			c.draw_arc(p-Vector2(0,r*.59),r*.19,.0,TAU,21,INK,r*.19,true)
			c.draw_arc(p-Vector2(0,r*.59),r*.19,.0,TAU,21,GOLD,r*.097,true)
			c.draw_circle(p+Vector2(0,r*.612),r*.186,INK)
			c.draw_circle(p+Vector2(0,r*.605),r*.131,RED)
			shape(c,p,r,[[-.736,.59],[-.524,.094],[-.456,-.326],[-.26,-.579],[.246,-.579],[.463,-.321],[.562,.18],[.753,.598]],INK)
			shape(c,p,r,[[-.61,.476],[-.423,.089],[-.357,-.309],[-.2,-.485],[.154,-.485],[.372,-.253],[.451,.133],[.591,.478]],BRONZE)
			shape(c,p,r,[[-.428,.297],[-.306,-.275],[-.171,-.424],[.015,-.424],[-.102,.297]],GOLD)
			for y in [-.21,.22,.426]:
				var a=Vector2(r*(.38 if y<0 else .51),.0)
				var at=p+Vector2(0,r*y)
				c.draw_line(at-a,at+a,GOLD,r*.078)
			c.draw_circle(p,r*.138,INK)
			c.draw_circle(p-Vector2(.024,.021)*r,r*.083,WHITE)
		1:
			shape(c,p,r,[[-.86,.827],[-.475,.107],[-.57,-.421],[-.37,-.23],[-.081,-.547],[.876,-.847],[.652,.109],[.26,.31],[.38,.39],[-.337,.498]],INK)
			shape(c,p,r,[[-.647,.643],[-.324,.084],[-.292,-.083],[-.01,-.414],[.764,-.72],[.535,.021],[.086,.273],[.128,.321],[-.337,.382]],JADE)
			shape(c,p,r,[[-.337,.098],[-.021,-.411],[.748,-.708],[.112,-.022]],MINT)
			for off in [-.18,.148,.445]:
				c.draw_line(p+Vector2(off-.074,.18-off)*r,p+Vector2(off+.221,.047-off)*r,BLUE,r*.068)
			c.draw_line(p+Vector2(-.723,.718)*r,p+Vector2(.649,-.61)*r,WHITE,r*.062)
			c.draw_circle(p+Vector2(-.45,.511)*r,r*.119,GOLD)
		2:
			c.draw_circle(p,r*.768,INK)
			c.draw_arc(p,r*.684,.0,TAU,40,GOLD,r*.063,true)
			for j in [-1,0,1]:
				var dir=Vector2(.42,.0)*r
				var q=p+Vector2(.0,.227*j)*r
				c.draw_line(q-dir,q+dir,BRONZE,r*.045)
				q=p+Vector2(.227*j,.0)*r
				c.draw_line(q-dir.orthogonal(),q+dir.orthogonal(),BRONZE,r*.045)
			for s in [1,-1]:
				var q=p+Vector2(.235,-.212)*r*s
				c.draw_circle(q,r*.349,GOLD if s<0 else INK)
				c.draw_circle(q,r*.298,BLUE if s<0 else WHITE)
				c.draw_circle(q-r*Vector2.ONE*.069,r*.123,MINT if s<0 else Color.WHITE)

static func ground(f,center:Vector2,scale:float,angle:float)->Vector2:
	return center+Vector2(cos(angle),-sin(angle)*f.d)*scale

static func grain(c,at:Vector2,r:float):
	shape(c,at,r,[[.0,-1.],[-.694,-.06],[-.37,.611],[.0,1.],[.593,.385],[.744,-.24]],INK)
	shape(c,at,r,[[.0,-.806],[-.542,-.048],[.0,.798],[.579,-.212]],BRONZE)
	shape(c,at,r,[[.0,-.806],[-.542,-.048],[.0,.092],[.579,-.212]],GOLD)
	shape(c,at,r,[[-.03,-.774],[-.49,-.072],[-.041,.008],[.183,-.196]],WHITE)
	shape(c,at,r,[[.0,.085],[.579,-.212],[.0,.798]],Color("e89c41"))

static func sand(f,h):
	for i in Land.RINGS.size():
		if not h.stocked(i):continue
		var p=f.project(Land.RINGS[i])
		if not f.visible_point(p,47.):continue
		var jewel=f.project(Land.RINGS[i],1.03+.13*sin(f.t*3.5))
		f.ellipse(p,14.,f.d,INK,2.)
		f.ellipse(p,13.7,f.d,GOLD,1.)
		f.glow(jewel,22.,27.,GOLD,.688)
		for side in [-1.,1.]:
			grain(f,jewel+Vector2(7.2*side,3.),6.62)
		grain(f,jewel-Vector2(0.,3.),10.38)
		f.glint(jewel+Vector2(-2.,-8.),6.,WHITE,.611+.389*sin(f.t*4.))
		for j in 5:
			var t=fposmod(f.t*.623+j/5.,1.)
			var a=p+Vector2(sin(t*5.41+j)*14.,-30.*t)
			f.draw_circle(a,1.34,Color(GOLD,sin(t*PI)))

static func site(f):
	var b=f.b
	var h=b.ridge
	if absf(maxf(absf(b.p.x),absf(b.p.y))-Land.OUTER_ROAD)<34.:sand(f,h)
	for i in 3:
		if h.owns(i):continue
		var goal=h.destination(i)
		if b.p.distance_squared_to(goal)>1167.:continue
		var p=f.project(goal,.01)
		if not f.visible_point(p,332.):continue
		if h.won(i):
			var lift=.18*sin(f.t*4.621)
			var drop=f.project(goal,1.35+lift)
			var paint=ICES[i]
			f.ellipse(p,22.,f.d,Color(INK,.789),2.52)
			f.ellipse(p,22.,f.d,paint,1.13)
			f.glow(drop,23.,41.,paint,.476)
			f.draw_line(p,drop-Vector2(0,38.),Color(paint,.625),1.31)
			for k in 8:
				var y=fposmod(f.t*18.+k*17.,61.)
				var at=p+Vector2(14.*sin(k*2.11+y*.044),-y)
				f.splinter(at+Vector2.UP*3.,at,.593,Color(WHITE,1.-y/61.))
			continue
		var active=h.choice==i
		var r=(Book.FENCE if active else 5.4)*f.pp
		f.ellipse(p,r,f.d,Color(INK,.671),1.36)
		f.ellipse(p,r,f.d,Color(GOLD,.9),.723)
		if active:continue
		f.ellipse(p,r*.929,f.d,Color(INK,.582),1.42)
		f.ellipse(p,r*.928,f.d,Color(ICES[i],.871),.802)
		for n in 12:
			var a=n*TAU/12.
			var mid=ground(f,p,r*.975,a)
			var end=ground(f,p,r*1.078,a)
			f.splinter(mid,end,1.428,GOLD)
			f.ellipse(p,r*.787,f.d,Color(BLUE,.349),1.73,a+.18,a+.406)
		f.glow(p,47.,17.,ICES[i],.487)

static func extras(f):
	var h=f.b.ridge
	for q in h.flock:
		var end=f.project(Book.feather(q,f.t),1.)
		var tail=f.project(Book.feather(q,f.t-.057),1.)
		var axis=(end-tail).normalized()
		if axis==Vector2.ZERO:continue
		var side=axis.orthogonal()
		f.splinter(tail,end+axis*9.,4.15,INK)
		f.splinter(tail,end+axis*8.,3.34,JADE)
		f.splinter(tail,end+axis*8.,1.32,WHITE)
		for sign_ in [-1.,1.]:
			f.splinter(end+side*5.*sign_-axis*7.,end+axis*6.,1.14,MINT)
	for pair in h.constellation:
		var u=clampf((f.t-pair[0])/.38,.0,1.)
		var mid=f.project(pair[1],.58)
		f.ellipse(mid,4.5*f.pp,f.d,Color(MINT,.71),1.42)
		for s in [-1.,1.]:
			var q=ground(f,mid,77.*(1.-u*u),u*3.57+(PI if s<0 else .0))
			f.glow(q,18.,18.,GOLD,.597)
			f.draw_circle(q,8.,GOLD)
			f.draw_circle(q,6.85,INK if s>0 else WHITE)

static func danger(f):
	var h=f.b.ridge
	if h.choice<0 or not h.warning or not h.champion or not h.champion.alive:return
	var center=f.project(h.anchor)
	var age=h.clock-h.WARM[h.choice]
	match h.choice:
		0:
			for part in 2:
				var phase=age-.87*part
				if phase< -1.165 or phase>1.618:continue
				var radius=h.wave_radius(part,h.clock)
				var r=(radius if phase>=0. else 1.18+3.7*(-phase))*f.pp
				var gap=h.wave_angle(part)
				var start= -gap+.644
				var end= -gap+TAU-.644
				var flood=phase>=0.
				if flood:
					for j in [-1.,1.]:
						f.ellipse(center,r+f.pp*.54*j,f.d,RED,1.18,start,end)
				var orange=GOLD if part==0 else HOT
				f.ellipse(center,r,f.d,Color(RED,.417 if flood else .314),f.pp*1.07 if flood else 3.61,start,end)
				f.ellipse(center,r,f.d,INK,2.62,start,end)
				f.ellipse(center,r,f.d,orange,1.293,start,end)
				for a in [gap-.644,gap+.644]:
					var v=ground(f,center,r,a)
					f.glint(v,9.,MINT,1.,-a)
					f.splinter(ground(f,center,r+13.,a),v,1.287,MINT)
				if not flood:f.ellipse(center,r,f.d,Color(MINT,.914),1.392,-gap-.613,-gap+.613)
		1:
			var back=age>.805
			if age>1.88:return
			var u=clampf((age-(.973 if back else .0))/.806,.0,1.)
			for s in [-1,1]:
				var path=PackedVector2Array()
				for k in 32:path.append(f.project(h.blade_point(s,k/31.,back),.05))
				f.draw_polyline(path,Color(RED,.29),1.83*f.pp*f.d,true)
				f.draw_polyline(path,INK,2.137,true)
				f.draw_polyline(path,HOT if back else GOLD,1.061,true)
				if age<.0:continue
				var dir=Vector2(cos(h.aim),-sin(h.aim)*f.d).normalized()
				if back:dir=-dir
				var a=h.blade_point(s,1.-u if back else u,back)
				var q=f.project(a,.864)
				var blade=dir.orthogonal()
				f.ellipse(f.project(a),f.pp*.951,f.d,RED,1.386)
				f.glow(q,24.,24.,HOT,.731)
				f.splinter(q+dir*7.+blade*16.,q+dir*7.-blade*16.,7.,INK,.5)
				f.splinter(q+dir*7.+blade*15.,q+dir*7.-blade*15.,5.3,WHITE,.5)
				for side in [-1.,1.]:
					var tip=q-dir*11.+side*blade*23.
					f.splinter(q+dir*6.,tip,3.215,JADE,.28)
					f.splinter(q+dir*7.,tip,1.059,WHITE,.29)
		2:
			for part in 2:
				var phase=age-part*.816
				if phase< -1.168 or phase>.298:continue
				var v=Vector2.from_angle(h.aim+PI*.5*part)
				var side=v.orthogonal()*.585
				var ink=INK if part==0 else WHITE
				for j in [-1,0,1]:
					var p=h.grid_line(part,j)
					var a=p-v*8.51
					var z=p+v*8.51
					var shape=PackedVector2Array([f.project(a+side),f.project(a-side),f.project(z-side),f.project(z+side)])
					f.draw_colored_polygon(shape,Color(RED,.283 if phase<.0 else .778))
					shape.append(shape[0])
					f.draw_polyline(shape,INK,2.14,true)
					f.draw_polyline(shape,HOT,1.08,true)
					var pressure=clampf(phase/1.17+1.,.0,1.)
					f.draw_line(f.project(a),f.project(a.lerp(z,pressure)),ink,1.35 if phase<.0 else 3.447)
					for x in [f.project(a),f.project(z)]:
						f.draw_circle(x,6.,RED)
						f.draw_circle(x,4.73,ink)
						f.draw_circle(x+Vector2(-1.,-1.),1.37,GOLD)
