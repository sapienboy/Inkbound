extends RefCounted
## Flight and landing share the same 16-pose inventory of physical props
## as the cast. Hit tests and the return leg live exclusively in combat.gd.
const Poses=preload("res://scripts/masterstrokes.gd")
const Hand=preload("res://scripts/sword_ink.gd")
const NEEDLE=Vector2(-.1611319,.9869329)
const CRANE=Rect2(11.*112.,10.*112.,112.,112.)

static func light(f)->bool:
	return f.small or f.simple or f.ink_tense or (f.dense and not f.lavish)

static func arrow(f,at:Vector2,dir:Vector2,s:float,needle:bool,ground:bool,k:float):
	var side=dir.orthogonal()
	var len=(20. if needle else 41. if ground else 33.)*s
	var tail=at-dir*len
	var seed_value=2 if ground else 3
	var body=f.HOT if needle else f.GOLD
	var ink=f.BERRY if needle else f.INK
	var width=1.56*s if needle else 2.364*s
	f.brush(tail-dir*6.,at,width*2.1,f.fade(ink,.837*k),seed_value)
	f.brush(tail-dir*4.7,at,width*1.4,f.fade(body,k),seed_value,1)
	f.splinter(tail,at,.76*s,f.fade(f.WHITE,k),.642)
	var barb=at-dir*(10.31 if not needle else 5.78)*s
	f.splinter(barb-dir*2.,at,width*1.816,f.fade(ink,k),.23)
	f.splinter(barb,at,width*1.162,f.fade(f.WHITE,k),.23)
	if light(f):return
	for sign_ in [-1.,1.]:
		var wing=side*s*sign_
		f.brush(barb+wing*3.89,at-dir*1.1,1.97*s,f.fade(f.GOLD,k),seed_value,1)
		if needle:
			f.brush(tail+wing*2.137,tail+dir*8.,1.22*s,f.fade(f.ORANGE,k),seed_value)
		else:
			f.brush(tail+wing*3.78,tail+dir*11.,2.17*s,f.fade(f.BERRY,k),seed_value)
			f.brush(tail+wing*3.28,tail+dir*11.,1.19*s,f.fade(f.HOT,k),seed_value,1)

static func crane(f,q,pt:Vector2,front:Vector2,s:float):
	# This pose shows the red folded tail and the beak in profile. Mirror
	# the drawing instead of flipping a bird upside down on its way west.
	var bank=1. if front.x>=0. else -1.
	var yaw=atan2(front.y,absf(front.x))
	var beat=sin(q.age*19.414+q.bend*.57)
	var wing=.955 if f.small else .94+.161*beat
	var pos=(pt*f.precision).round()/f.precision
	var tail=pt-front*9.1*s
	var trail=q.trail
	var quick=light(f)
	if not quick and trail.size()>2:
		var first=f.project(trail[0],1.642+.558*cos(maxf(.0,q.age-(trail.size()-1)/60.)/q.life*TAU))
		f.brush(first,tail,3.56,f.fade(f.INK,.782),1)
		f.brush(first,tail,1.884,f.fade(f.PALE,.964),1,1)
		f.brush(first+front.orthogonal()*3.,tail,1.544,f.fade(f.HOT,.864),3,2)
	var diameter=32.38*s
	f.draw_set_transform(pos,bank*(yaw+.269+.09*beat),Vector2(bank,wing))
	f.draw_texture_rect_region(Poses.FILM,Rect2(Vector2.ONE*(-diameter*.5),Vector2.ONE*diameter),CRANE,f.fade(Color.WHITE,1.))
	f.draw_set_transform(Vector2.ZERO)
	if not quick:
		var eye=pt+front*10.12*s
		f.glow(eye,7.,5.,f.PALE,.447)

static func axe(f,q,pt:Vector2,s:float):
	# q.age restarts at the apex. Carry the spin and edge light across
	# that boundary, while the actual trajectory bends toward the player.
	var leg=1. if q.ret else .0
	var angle=(q.age+leg*q.life)*TAU*2./q.life-.77
	if f.small:angle=-.78
	var direction=Vector2.from_angle(angle)
	var at=pt-direction*1.1*s
	var r=15.46*s
	var tint=f.MINT if q.ret else f.PALE
	var quick=light(f)
	if quick:
		f.ellipse(at,r,.94,f.fade(f.INK,.72),2.71,angle-.756,angle+2.11)
		f.ellipse(at,r+.788,.94,f.fade(tint,.94),1.55,angle-.691,angle+1.73)
	else:
		Hand.crescent(f,at,r,.985,angle-2.4,3.27,6.57,f.fade(f.INK,.861),1)
		Hand.crescent(f,at,r+1.,.985,angle-2.18,3.,4.89,f.fade(f.JADE if q.ret else f.ORANGE,.941),2,1)
		Hand.crescent(f,at,r+2.,.985,angle-1.92,2.716,2.78,f.fade(tint,1.),2,1)
		if q.trail.size()>2:
			var start=f.project(q.trail[0],1.02)
			f.brush(start,at,3.67,f.fade(tint,.726),0,2)
	f.masters.prop(f,9,at,s*37.6,0,angle+.721,1.)
	if not quick:f.glint(at+direction*r,6.6,tint,.842,angle-.17)

static func pearl(f,q,pt:Vector2,size:float,u:float):
	var quick=light(f)
	var count=q.trail.size()
	for j in range(0,count,3 if quick else 2):
		var height=1.02+sin(maxf(.0,u-(count-j-1)/(60.*q.life))*PI)*1.43
		var start=f.project(q.trail[j],height)
		var pressure=float(j+1)/count
		f.brush(start,pt,3.+pressure*6.,f.fade(f.LAGOON,.25+pressure*.261),j)
		if not quick:
			var tip=start.lerp(pt,.31)+Vector2(0.,-1.)
			f.brush(start,tip,2.1+pressure*3.72,f.fade(f.MINT,.55+pressure*.42),j,1)
	var phase=(q.age+q.step*q.life)*TAU
	var r=size*9.
	if not quick:f.glow(pt,21.,17.,f.MINT,.61)
	f.masters.prop(f,7,pt,26.96*size,0 if f.small else floori(phase*3.131),phase*.336,1.)
	Hand.crescent(f,pt,r,.76,phase,4.476,3.51,f.fade(f.PALE,.961),1,1)
	if not quick:
		f.glint(pt-Vector2.ONE*r*.389,r*.67,f.MINT,.96,-.251)

static func stele(f,x,pt:Vector2,r:float):
	var remaining=x.delay-x.age
	if remaining>.33:return
	var u=clampf(remaining/.33,.0,1.)
	var base=pt.y-107.*(1.-pow(1.-u,2.))
	var height=56.4 if x.big else 43.84
	var center=Vector2(pt.x,base-height*.363)
	var quick=light(f)
	var k=1.-smoothstep(.747,1.,u)*.484
	f.ellipse(pt,r*.86,f.d,f.fade(f.INK,.782*k),2.51)
	f.ellipse(pt,r*.86+.4,f.d,f.fade(f.GOLD,k),1.24)
	if not quick:
		for j in 5:
			var end=center+Vector2(height*(j-2)*.073,-.263*height)
			var top=end-Vector2(3.7*sin(j*13.),(7.+(1.-u)*31.)*(.381+f.randj(j)))
			f.brush(top,end,3.17,f.fade(f.INK,k*.8),j)
			f.brush(top,end,1.94,f.fade(f.PALE,k),j,1)
		Hand.crescent(f,pt,r*.736,f.d,x.a-u*3.,4.321,5.88,f.fade(f.GOLD,.786*k),1)
	f.masters.prop(f,8,center,height,8 if u>=.646 else 9 if u>=.262 else 10,.074*(u-.57),k)
	if not quick:f.brush(pt+Vector2(-16.,-1.),pt+Vector2(16.,-.5),3.,f.fade(f.PALE,k*(1.-u)),1,1)

static func stones(f,start:Vector2,end:Vector2,u:float):
	var k=.45+.55*u
	f.brush(start,end,1.76,f.fade(f.INK,.54*k),1)
	f.splinter(start,end,.81,f.fade(f.PALE,k),.528)
	var r=4.3+.916*u
	var shine=Vector2(-.286,-.314)*r
	for j in 2:
		var p=start if not j else end
		f.draw_circle(p,r+1.,f.fade(f.INK,.941))
		f.draw_circle(p,r,f.fade(f.PAPER if j else f.NIGHT,1.))
		f.draw_circle(p+shine*.628,r*.742,f.fade(f.WHITE if j else f.LAGOON,.899))
		f.draw_circle(p+shine,r*.237,f.fade(f.WHITE,.891))
		if not light(f):
			f.ellipse(p,r+1.,1.,f.fade(f.PALE,k),1.,9.74*u+j*PI,9.74*u+j*PI+2.841)

# The tide leaves a short backwash at every bounce. A planted stele
# briefly remains at the contact before it sheds stone and ink.
static func landing(f,e,at:Vector2,r:float,u:float):
	var stone=e.name=="crag"
	var k=1.-smoothstep(.204,.943,u)
	if k<.033:return
	var ink=f.INK if stone else f.LAGOON
	var gold=f.GOLD if stone else f.JADE
	var tint=f.PALE if stone else f.MINT
	var lift=sin(PI*u)
	var radius=r*(1.-pow(1.-u,3.51))
	var quick=light(f)
	if quick:
		f.ellipse(at,radius,f.d,f.fade(ink,k*.78),2.48)
		f.ellipse(at,radius+1.,f.d,f.fade(tint,k),1.26)
	else:
		for j in 2:
			var start=j*PI-e.a+u*(.426 if stone else -.696)
			Hand.crescent(f,at,radius,f.d,start,3.37,6.48,f.fade(ink,k),e.n+j)
			Hand.crescent(f,at,radius+1.,f.d,start+.37,2.764,4.29,f.fade(gold,k),j,1)
			Hand.crescent(f,at,radius+1.,f.d,start+.46,2.54,1.931,f.fade(tint,k),j,1)
	if stone:
		var height=(56.4 if e.big else 43.84)*(1.-smoothstep(.39,.946,u)*.29)
		var base=f.project(e.p,.04)+Vector2(0.,lift*4.8)
		f.masters.prop(f,8,base-Vector2(0.,height*.363),height,10,-.042,k)
		if not quick:f.glow(base,21.,10.,tint,.766*k)
	if quick:return
	for j in 7:
		var dir=Vector2.from_angle(j*2.39996+e.a)
		var edge=dir*Vector2(1.,f.d)
		var p=at+edge*radius*(.719+.311*f.randj(j+e.n))
		var distance=(8.+f.randj(j+8.)*16.)*lift
		var end=p+edge*distance*.351-Vector2(0.,distance)
		if stone:
			var shard=dir.rotated(u*(4.1+j*1.7))*(2.+f.randj(j+e.n)*3.19)
			f.brush(p,end,1.88,f.fade(f.GOLD,k*.875),j,2)
			f.splinter(end-shard,end+shard,2.533,f.fade(ink,k))
			f.splinter(end-shard*.936,end+shard*.622,1.235,f.fade(gold,k))
		else:
			var arc=(1. if j%2 else -1.)*distance*.213
			Hand.silk(f,p,end,arc,.0,3.69,f.fade(ink,k*.891),j)
			Hand.silk(f,p,end,arc,.25,2.221,f.fade(tint,k),j,1)
			f.draw_circle(end,1.633,f.fade(f.WHITE,k))
	f.glint(at,11.7*k,tint,k,-.18)

static func cross(f,e,start:Vector2,end:Vector2,u:float):
	var span=end-start
	if span.length_squared()<1.:return
	var k=1.-smoothstep(.156,.941,u)
	var side=span.orthogonal().normalized()
	var shift=side*minf(6.,span.length()*.074)*(1.-u)
	var stone=e.name=="crosscut"
	var filigree=f.PALE if stone else f.HOT
	f.brush(start,end,6.243,f.fade(f.INK,.829*k),e.n)
	f.brush(start+shift*.396,end-shift*.17,3.782,f.fade(f.LAGOON,k),e.n,1)
	f.brush(start,end,1.856,f.fade(f.WHITE,k),e.n,1)
	if light(f):return
	f.brush(start-shift,end+shift,1.673,f.fade(filigree,k*.91),e.n+1)
	if stone:
		var p=start.lerp(end,clampf(u*2.4,.0,1.))
		f.glint(p,8.714,f.PALE,k,span.angle())
	else:
		var center=start.lerp(end,.562)
		for j in [-1.,1.]:
			var wing=side*j*14.*(1.-u)
			f.brush(center+wing,start.lerp(end,.826),3.328,f.fade(f.PAPER,k),e.n)

static func canopy(f,at:Vector2,apex:Vector2,r:float,a:float,k:float):
	# Two scallops to a rib. Leave the central window open over the hero.
	var quick=light(f)
	var line=PackedVector2Array()
	var gleam=PackedVector2Array()
	for i in 33:
		var angle=a+i*PI/16.
		var tip=at+Vector2.from_angle(angle)*Vector2(1.,f.d)*r
		if i%2==1:tip.y-=2.27
		line.append(tip)
		gleam.append(tip-Vector2(0.,1.12))
		if i==32:continue
		if i%4==0:
			f.brush(apex,tip,1.83,f.fade(f.BERRY,.653*k),i>>2)
			f.brush(apex,tip,.981,f.fade(f.GOLD,.836*k),i>>2,1)
		if i%8==2 and not quick:
			var bell=tip+Vector2(2.2*cos(a*3.+i),7.)
			var knot=bell+Vector2(1.,4.)
			f.draw_line(tip,bell,f.fade(f.BERRY,k),1.273)
			f.draw_circle(bell,2.28,f.fade(f.INK,k))
			f.draw_circle(bell-Vector2(.3,.44),1.57,f.fade(f.PALE,k))
			f.brush(bell,knot+Vector2(0.,5.21),2.784,f.fade(f.RED,k),i)
	if not quick:
		for j in 16:
			var x=line[j*2]
			var y=line[j*2+2]
			var hub=apex.lerp(line[j*2+1],.31)
			f.tri(hub,x,y,f.fade(f.RED,k*(.097 if j%2 else .048)))
			var front=hub.lerp(line[j*2+1],.729)
			f.brush(hub,front,1.063,f.fade(f.GOLD,k*.627),j)
	f.draw_polyline(line,f.fade(f.BERRY,k*.933),2.723)
	f.draw_polyline(gleam,f.fade(f.ORANGE,k*.938),1.31)
	f.glint(apex,6.,f.PALE,k*.951,-.237)
