extends "res://scripts/vault_intro.gd"
## Moving relics. Read only the path used by the combat solver, including shortened
## travel at walls and reversals. Ground geometry and upright symbols use different
## projections. Red enemy marks are composited later by Ember.
const Relic=preload("res://scripts/vault.gd")
const CITRINE=Color("c3d878")
const MULBERRY=Color("d47076")
const SAFFRON=Color("d79542")
const SHELL=Color("719696")
const MARINE=Color("366780")
const REED=Color("57a17a")
const PLUM=Color("f0a999")
var spare=false

func raised(axis:Vector2)->Vector2:
	return Vector2(axis.x,-axis.y*d).normalized()

func shard(a:Vector2,m:Vector2,z:Vector2,c:Color,k:float=1.):
	if k*amount<.021:return
	triangle[0]=a
	triangle[1]=m
	triangle[2]=z
	one_ink[0]=fade(c,k)
	draw_primitive(triangle,one_ink,no_uv)

func facet(a:Vector2,x:Vector2,z:Vector2,y:Vector2,c:Color,k:float):
	if k*amount<.021:return
	quad[0]=a
	quad[1]=x
	quad[2]=z
	quad[3]=y
	one_ink[0]=fade(c,k)
	draw_primitive(quad,one_ink,no_uv)

func burnish(a:Vector2,z:Vector2,w:float,c:Color,light:Color,k:float):
	splinter(a,z,w*1.39,fade(INK,.76*k),.44)
	splinter(a,z,w,fade(c,k),.448)
	if not spare:splinter(a.lerp(z,.073),z,w*.386,fade(light,k),.53)

func hollow_arc(center:Vector2,r:float,start:float,span:float,w:float,c:Color,edge:Color,k:float,ratio:float=1.):
	# Asymmetric width and a highlight only along the cutting edge.
	if r<2.:return
	var n=10 if spare else 18
	var outer=PackedVector2Array()
	var inner=PackedVector2Array()
	for i in range(n+1):
		var f=float(i)/n
		var a=start+span*f
		var axis=Vector2(cos(a),sin(a)*ratio)
		var notch=w*maxf(0.,sin(f*PI))*(.667+.681*f)
		outer.append(center+axis*r)
		inner.append(center+axis*(r-notch))
	strip(outer,inner,fade(c,k))
	draw_polyline(outer,fade(edge,k),1.191)
	if not spare:draw_polyline(inner,fade(INK,k*.79),1.11)

func beads(at:Vector2,r:float,n:int,c:Color,k:float,off:float=.0):
	var y=Vector2(1.,d)
	for i in n:
		var unit=Vector2.from_angle(off+TAU*i/n)*y
		splinter(at+unit*(r-3.),at+unit*(r+3.),1.28,fade(c,k),.5)

func plum(at:Vector2,r:float,k:float,c:Color,angle:float):
	if r<1.5:return
	for j in 5:
		var dir=Vector2.from_angle(angle+j*TAU/5.)
		var side=dir.orthogonal()
		var tip=at+dir*r
		var mid=at.lerp(tip,.691)
		shard(at,mid-side*r*.284,tip,c,k)
		shard(at,mid+side*r*.297,tip,PAPER,.974*k)
	draw_circle(at,maxf(1.,r*.184),fade(GOLD,k))

func clock_face(at:Vector2,r:float,k:float,u:float):
	if not spare:
		# Sand and the hand both reverse, with the ring held on its actual floor.
		var dial=Vector2(1.,d)*minf(r*1.39,91.)
		dab(MaterialMark.SEAL,at,dial,1.-u,.537*k)
		dab(MaterialMark.SAND,at+Vector2.UP*17.,Vector2(53.,77.),1.-u,.746*k)
	ellipse(at,r,d,fade(NIGHT,.762*k),3.1,.0,TAU,36)
	ellipse(at,r,d,fade(LILAC,.932*k),1.33,.0,TAU,36)
	beads(at,r,12,PALE,k)
	var angle=.391-u*TAU
	var dir=Vector2(cos(angle),sin(angle)*d)
	splinter(at-dir*8.,at+dir*r*.928,1.84,fade(PALE,k),.28)
	if not spare:
		ellipse(at,r-4.,d,fade(PALE,.677*k),1.,angle,angle+1.986,16)
		draw_circle(at,4.,fade(INK,k))
		draw_circle(at,2.,fade(WHITE,k))

func crossbow(q:Relic.Cast):
	var origin=project(q.base,.07)
	var axis=raised(q.direction)
	var side=axis.orthogonal()
	var recoil=clampf((q.next-q.age-1.724/q.mode+.097)*10.,0.,1.)
	var top=project(q.base,.867)-axis*(3.*recoil)
	ellipse(origin,10.24,d,fade(NIGHT,.863),5.8,0.,TAU,14)
	ellipse(origin,8.7,d,fade(SAFFRON,.91),1.67,0.,TAU,14)
	draw_line(origin,top,fade(INK,1.),6.1)
	draw_line(origin,top,fade(GOLD,.89),2.)
	if q.big or not spare:
		var size=(63. if crowded else 72.) if q.big else 42.
		var look=clampf(axis.x,-1.,1.)
		var roll=axis.angle()-PI*.5
		var at=top+Vector2.UP*7.
		# The fork and firing arm turn to the target. The heavy base remains planted.
		if q.big and not spare:glow(top,27.,16.,GOLD,.39)
		relic_pose(q.id,at,size,-.067+look*.076,look*.048,1. if q.big else .874)
		var guide=at+axis*15.
		draw_line(at,guide,fade(NIGHT,.963),4.62)
		draw_line(at,guide,fade(PALE,.961),2.21)
		draw_line(guide-side*10.,guide+side*10.,fade(INK,.931),3.164)
		burnish(guide-side*11.,guide+side*11.,1.49,SAFFRON,PALE,.946)
		shard(guide+axis*8.,guide-side*3.,guide+side*3.,MINT)
		if not spare:
			var draw=clampf(1.-(q.next-q.age)*6.,.0,1.)
			var latch=at-axis*(5.+draw*9.)
			draw_polyline(PackedVector2Array([guide-side*10.,latch,guide+side*10.]),fade(PALE,.87),1.)
			if draw>.009:
				prop(SmallProp.BOLT,guide-axis*(6.+9.*draw),35.,1.,axis.angle())
			if q.ticks>0 and recoil>.077:
				dab(MaterialMark.STEAM,guide+axis*9.,Vector2.ONE*47.,1.-recoil,.817)
		if recoil>.27 and not small:glint(guide+axis*6.,recoil*13.,GOLD,recoil,roll)
		return
	var front=top+axis*5.
	var heel=top-axis*7.
	for signum in [-1.,1.]:
		var tip=top+side*signum*14.-axis*2.
		var mid=top+side*signum*6.+axis*4.
		var points=PackedVector2Array([front,mid,tip])
		draw_polyline(points,fade(INK,1.),4.)
		draw_polyline(points,fade(JADE,1.),2.)
		draw_line(tip,heel,fade(PALE,.91))
		draw_circle(mid,1.758,fade(GOLD,1.))
	burnish(heel,top+axis*14.,2.021,ORANGE,WHITE,1.)
	if recoil>.18 and not small:glint(front+axis*6.,recoil*11.,MINT,recoil,axis.angle())

const HERD=preload("res://assets/gear/stag-cels.png")
func stag(q:Relic.Cast):
	# Two strides per dash. Orthographic framing matches the asset camera.
	var age=q.age/q.life
	var direction=posmod(roundi(q.direction.angle()*8./TAU),8)
	var f=posmod(floori(20.*age),10)
	var source=Rect2(128.*f,128.*direction,128.,128.)
	var size=(3.391 if crowded and not leading else 3.741)*pp
	var foot=project(view.motion.relic(q))
	var center=project(view.motion.relic(q),1.147)
	var tint=clampf(8.*(1.-age),.0,1.)
	var axis=raised(q.direction)
	var flank=axis.orthogonal()
	ellipse(foot,size*.172,.268,fade(INK,.531*tint),3.1,0.,TAU,12)
	if not spare:
		glow(center,size*.46,size*.33,JADE,.471*tint)
		for signum in [-1.,1.]:
			var tail=center-axis*17.+flank*8.*signum
			var end=project(q.base.lerp(view.motion.relic(q),.661),.857)
			burnish(end,tail,1.468,JADE,MINT,tint*.88)
		if q.big and age>.094:
			dab(MaterialMark.ICE,foot-axis*17.,Vector2(47.,28.),fposmod(age*4.,1.),.613*tint)
		if f in [0,1,4,5]:
			var heel=foot-axis*6.
			for j in 3:
				var kick=heel-axis*(8.+3.*j)-Vector2(0.,1.+j*4.)
				splinter(heel,kick,1.656,fade(WHITE,.817*tint))
	var rect=Rect2(center-Vector2.ONE*(size*.5),Vector2.ONE*size)
	draw_texture_rect_region(HERD,rect,source,fade(Color.WHITE,tint))

func screen_shield(q:Relic.Cast):
	var r=q.radius
	var side=q.direction.orthogonal()
	var top=1.614
	var gain=minf(1.,(q.life-q.age)*7.)
	if not small:
		top*=.43+.57*smoothstep(.0,.092,q.age)+.144*sin(clampf((q.age-.075)*19.,.0,PI))
	if spare and crowded and not leading:
		var a=q.base-side*r*.956
		var z=q.base+side*r*.956
		var heel=project(a)
		var toe=project(z)
		var left=project(a,top*.881)
		var right=project(z,top*.881)
		var crown=project(q.base,top+.197)
		facet(heel,left,right,toe,LAGOON,.307*gain)
		var edge=PackedVector2Array([heel,left,crown,right,toe])
		draw_polyline(edge,fade(NIGHT,.899*gain),2.73)
		draw_polyline(edge,fade(MINT,.978*gain),1.44)
		draw_prop(SmallProp.STUD,project(q.base,top*.682),26.,gain,0.)
		return
	for i in 3:
		var pt=q.base+side*r*(float(i)*.666-.666)
		var k=gain*lerpf(.218,1.,clear_actor(project(pt,.871),6.))
		var posts=side*r*.303
		var lo=project(pt-posts,.034)
		var hi=project(pt+posts,.034)
		var left=project(pt-posts,top)
		var right=project(pt+posts,top)
		var peak=project(pt,top+.263)
		facet(lo,left,right,hi,LAGOON,(.137 if crowded else .231)*k)
		shard(left,peak,right,NIGHT,.458*k)
		draw_polyline(PackedVector2Array([lo,left,peak,right,hi]),fade(NIGHT,.778*k),2.31)
		draw_polyline(PackedVector2Array([lo,left,peak,right,hi]),fade(MINT,.723*k),1.11)
		var gem=project(pt,.99)
		splinter(gem-Vector2(0.,5.),gem+Vector2(0.,5.),3.2,fade(GOLD,.896*k),.5)
		if not spare and i!=1:
			draw_line(gem,peak,fade(GOLD,k))
			var width=clampf(absf(left.x-right.x)*.72,10.,24.)
			dab(MaterialMark.OBJECT,gem,Vector2(width,24.),.0,.814*k,.0,SmallProp.STUD)
			if q.age<.268:
				dab(MaterialMark.DUST,project(pt),Vector2(40.,23.),q.age/.268,.739*k)

func bamboo(q:Relic.Cast):
	var gain=minf(1.,(q.life-q.age)*3.2)
	for i in q.points.size():
		var growth=clampf(q.age*7.197-.179*(i%3),.0,1.)
		var h=(1.618+randj(i+4)*1.616)*growth
		var lean=4.38*sin(i*7.763+(.0 if small else q.age*2.471))
		var base=project(q.points[i])
		var tip=project(q.points[i],h*(1.23 if q.big else 1.))+Vector2(lean,0.)
		var k=gain*lerpf(.211,1.,clear_actor(base.lerp(tip,.5),7.))
		if not spare and q.age<.433 and i%2==0:
			dab(MaterialMark.LEAVES,base.lerp(tip,.619),Vector2(43.,41.),q.age/.433,.893*k)
		var pulse=base.lerp(tip,.729)
		draw_line(base,tip,fade(INK,.967*k),6.2 if q.big else 4.1)
		draw_line(base,tip,fade(REED,.945*k),4.1 if q.big else 2.3)
		for j in (1 if spare else 3):
			var stem=base.lerp(tip,.795-j*.239)
			var signum=1. if (j+i)%2==0 else -1.
			var leaf=stem+Vector2((9.+j)*signum,-6.-i%3)
			if not spare and j!=1:
				var crown=leaf+Vector2(4.*signum,-1.68)
				shard(stem,leaf+Vector2(0.,2.47),crown,REED,.881*k)
				shard(stem,leaf-Vector2(4.*signum,2.),crown,MINT,.727*k)
			splinter(stem,leaf,2.061,fade(MINT if not j else JADE,k))
			draw_line(stem-Vector2(2.,0.),stem+Vector2(2.,0.),fade(PALE,.927*k))
		splinter(pulse,tip+Vector2(lean*.67,-4.),1.896,fade(MINT,k))

func fox_mask(q:Relic.Cast):
	var p=project(q.base,1.37)
	var k=minf(1.,(q.life-q.age)*3.419)
	if q.big or not spare:
		if not spare:
			glow(p,32.,32.,LILAC,k*.76)
			for j in [-1.,1.]:
				var drift=sin(q.age*7.37+j*1.87)
				var wisp=p+Vector2(j*(12.+drift*3.65),17.+j*4.17)
				prop(SmallProp.FLAME,wisp,46.,.881*k,-PI*.5+j*.381+drift*.231)
		for j in [-1.,0.,1.]:
			var tail=p+Vector2(j*13.,23.+5.*j)
			burnish(p,tail,4.426,LILAC,MULBERRY,k*.714)
		relic_pose(q.id,p,45. if q.big else 34.,.127*sin(q.age*11.),q.age,k)
		return
	var w=8.
	var chin=p+Vector2(0.,w*.828)
	for s in [-1.,1.]:
		var cheek=p+Vector2(s*w,-.191*w)
		var ear=p+Vector2(s*w*.882,-w*1.283)
		var brow=p+Vector2(.0,-w*.639)
		shard(chin,brow,cheek,PAPER,k)
		shard(ear,cheek,brow,WHITE,k)
		shard(ear.lerp(p,.187),cheek.lerp(p,.324),brow.lerp(ear,.437),PLUM,k)
		splinter(cheek.lerp(ear,.036),p+Vector2(.0,2.),1.617,fade(INK,k),.634)
		splinter(cheek,chin,1.021,fade(LILAC,k))
		if not spare:
			var tail=chin+Vector2(s*w*(.832+q.age),1.868*w)
			splinter(cheek,tail,3.391,fade(LILAC,.728*k))
	draw_circle(p-Vector2(0.,4.),1.537,fade(RED,k))


func live_craft(q:Relic.Cast):
	var u=clampf((q.age-lag)/maxf(.001,q.life),.0,1.)
	var pt=project(view.motion.relic(q),.987)
	var dir=raised(q.direction)
	var side=dir.orthogonal()
	var s=1.159 if q.big else .941
	var a=dir.angle()
	var featured=leading and not q.big and not crowded and not small
	match q.id:
		Relic.SPIKE:
			if not spare:
				if q.phase:
					dab(MaterialMark.ICE,project(view.motion.relic(q))+Vector2.UP*14.,Vector2.ONE*(45.+21.*u),u,.984)
				else:
					dab(MaterialMark.SILK,pt-dir*18.,Vector2(44.,17.),u,.81,a)
			var core=pt-dir*9.
			var tip=pt+dir*11.
			for j in [-1.,1.]:
				var edge=core+side*5.*j
				shard(pt-dir*15.,edge,tip,MARINE if j<0 else ICE)
				splinter(edge,tip,1.16,fade(WHITE,1.))
				shard(edge,edge-dir*7.+side*j*6.,pt,JADE)
			splinter(core,tip,1.736,fade(WHITE,.959))
			if q.big or featured:relic_pose(q.id,pt,55. if q.big else 42.,dir.angle()-1.067,q.age,.904)
			if q.phase:ellipse(project(view.motion.relic(q)),q.radius*pp*.7,d,fade(ICE,.67),1.12,.0,TAU,17)
		Relic.HOOK:
			var anchor=project(q.base,.948)
			var rim=pt+dir*2.
			draw_line(anchor,pt,fade(NIGHT,1.),6.114 if q.big else 3.968)
			draw_line(anchor,pt,fade(SAFFRON,.977),3.261 if q.big else 1.935)
			if not spare:
				var n=mini(12,ceili(anchor.distance_to(pt)*.077))
				for i in n:
					var link=anchor.lerp(pt,(i+.58)/n)
					if q.big:
						draw_line(link-side*4.,link+side*4.,fade(NIGHT,.907),3.381)
						draw_line(link-side*3.,link+side*3.,fade(PALE,.986),1.409)
					else:splinter(link+side*3.,link-side*3.,1.166,fade(PALE,.941))
			hollow_arc(rim,8.*s,a-1.164,3.897,4.314,LAGOON,PALE,1.)
			shard(rim+dir*4.-side*8.,rim+dir*7.-side*3.,rim-side*3.,GOLD)
			if q.big or featured:relic_pose(q.id,pt,62. if q.big else 44.,a-1.492,q.age,1.)
			if q.phase and not small:
				if not spare:
					var fall=project(view.motion.relic(q))+Vector2.UP*11.
					dab(MaterialMark.CREST,fall,Vector2(82.,65.),clampf((u-.4)*1.61,.0,1.),.961)
				glint(rim,8.,PALE,1.,a)
				var front=project(view.motion.relic(q))
				for j in [-1.,1.]:
					var crest=front+side*j*18.+dir*18.
					burnish(front,crest,4.177,JADE,ICE,.912)
					shard(crest,crest+side*j*9.,crest+side*j*6.-dir*8.,MINT,.963)
		Relic.KILN:
			var size=6.137+q.charge*.044
			var start=project(q.base,1.11)
			pt=project(view.motion.relic(q),1.11+sin(u*PI)*2.356)
			if q.big and forged.has(q.id):
				pt+=(forged[q.id]-start)*(1.-u)
				if not spare:
					var last=pt
					# Backtrack the same parabola instead of drawing a straight fuse.
					for n in range(1,5):
						var f=maxf(.0,u-.053*n)
						var next=project(q.base.lerp(q.end,f),1.11+sin(f*PI)*2.356)+(forged[q.id]-start)*(1.-f)
						burnish(next,last,size*(.69-.091*n),HOT,GOLD,.971-.121*n)
						last=next
					dab(MaterialMark.FIRE,pt.lerp(last,.512),Vector2.ONE*size*5.17,u*.72,.963)
			draw_circle(pt,size,fade(BERRY,.932))
			if not spare:flame_tip(pt,-dir*13.+Vector2.UP*17.,size*.936,.923,u)
			draw_circle(pt,size*.763,fade(ORANGE,1.))
			draw_circle(pt+dir*2.,size*.468,fade(PALE,1.))
		Relic.BALLISTA:crossbow(q)
		Relic.BRUSH:
			var idx=clampi(q.phase,0,q.points.size()-1)
			var nib=project(q.points[idx],.018)
			burnish(nib-Vector2(1.,-1.),nib+Vector2(9.,-17.),2.698,MINT,WHITE,1.)
			burnish(nib+Vector2(7.,-15.),nib+Vector2(13.,-27.),1.397,SAFFRON,GOLD,1.)
			draw_circle(nib,3.,fade(INK,.92))
			if q.big or featured:
				var tilt=-.433+u*.58
				var size=63. if not q.big else 83. if crowded else 92.
				# Keep the tip pinned to the written line as the shaft inclines.
				var heel=Vector2(.194,-.331).rotated(tilt)*size
				relic_pose(q.id,nib+heel,size,tilt,q.age,1.)
		Relic.VENOM:
			if not q.target or not q.target.alive:return
			pt=project(q.target.pos,q.target.eye+.426)
			var cup=forged.get(q.id,null) if q.big else null
			if featured and q.age<.389 and not q.linked:
				cup=project(q.base,1.74)+Vector2(-37. if dir.x>=.0 else 37.,-16.)
				relic_pose(q.id,cup,52.,-dir.x*.189*sin(q.age*8.),q.age,1.-smoothstep(.231,.389,q.age))
				cup+=Vector2.UP*12.
			if cup!=null and q.age<.15:
				var v=q.age/.15
				var node=cup.lerp(pt,v)-Vector2(0.,sin(v*PI)*17.)
				burnish(cup.lerp(node,.639),node,4.67,LAGOON,CITRINE,.928)
				draw_circle(node,3.114,fade(CITRINE,.97))
				return
			if not spare:
				dab(MaterialMark.VENOM,pt+Vector2.DOWN*4.,Vector2.ONE*36.,u*.86,.776)
			var n=3 if not spare else 2
			for j in n:
				var f=j*TAU/n+(.0 if small else q.age*5.26)
				var node=pt+Vector2(cos(f),.74*sin(f))*7.38
				draw_circle(node,2.678,fade(INK,.937))
				draw_circle(node,1.587,fade(CITRINE,1.))
			shard(pt+Vector2(-3.,-2.),pt+Vector2(3.,-2.),pt+Vector2(.0,5.),REED)
		Relic.SOLAR:
			if not q.target or not q.target.alive:return
			var from=project(q.base,1.941)
			if featured:
				from=project(q.base,2.931)+Vector2(-dir.x*23.,-12.)
				relic_pose(q.id,from,44.,q.age*1.047,q.age,.964)
			elif q.big and forged.has(q.id):
				from=forged[q.id]+side*7.*q.charge
				if not spare:
					var tangent=from.direction_to(project(q.end,.924)).orthogonal()
					splinter(from+tangent*8.,project(q.end,.924),1.381,fade(GOLD,.73))
			var to=project(q.end,.924)
			var heat=(1.49+.166*q.ticks)*(.727 if spare else 1.)
			var offset=.0 if small else q.age*2.676
			ellipse(from,7.83,1.,fade(GOLD,.917),1.372,offset,TAU+offset,10)
			if not spare:
				for j in 7:
					var ray=Vector2.from_angle(offset+TAU*j/7.)
					splinter(from+ray*5.,from+ray*12.,1.039,fade(GOLD,.93))
			draw_line(from,to,fade(BERRY,.596),heat*2.17)
			draw_line(from,to,fade(ORANGE,.851),heat*1.713)
			draw_line(from,to,fade(WHITE,.919),heat*.751)
			if not spare:
				var pulse=clampf(1.-(q.next-q.age)/.166,.0,1.)
				dab(MaterialMark.FIRE,to,Vector2.ONE*(29.+heat*4.61),pulse,.837)
				var spark=from.lerp(to,pulse)
				draw_circle(spark,heat*1.27,fade(PALE,.971))
				glint(to,5.672+heat*2.26,GOLD,.894,a)
		Relic.LUNES:
			for f in [-1.,1.]:
				var start=q.base+q.direction*f*q.charge*(1.-u*u)
				var body=project(start,.913)
				var face=raised(-q.direction*f)
				var bend=face.angle()-1.414
				if small and leading:
					still_prop(SmallProp.MOON,body,49.*s,1.,face.angle())
					continue
				hollow_arc(body-face*7.,s*24.,bend,2.828,s*8.976,LILAC,WHITE,.95)
				if not spare:hollow_arc(body-face*12.,s*29.,bend+.21,2.16,3.844,MARINE,ICE,.758)
				splinter(body-face*11.,body+face*9.,2.231,fade(PALE,.943))
				if not spare:
					prop(SmallProp.MOON,body,51.*s,.978,face.angle())
					var last=project(q.base.lerp(start,.43)+q.direction*f*q.charge*.57,.952)
					splinter(last,body,s*2.93,fade(ICE,.782),.68)
		Relic.BANNER:
			var fly=raised(q.pos.direction_to(q.end))
			if fly==Vector2.ZERO:fly=Vector2.UP
			pt=project(view.motion.relic(q),1.136+.246*sin(u*6.28))
			var tail=pt-fly*26.+fly.orthogonal()*sin(q.mode+u*13.)*8.213
			if q.big and forged.has(q.id) and not spare:
				var base=forged[q.id]
				var middle=base.lerp(tail,.49)+Vector2(0.,sin(u*9.+q.mode)*13.)
				burnish(base,middle,1.92,LAGOON,LILAC,.683)
				burnish(middle,tail,2.782,LAGOON,MINT,.786)
			if not spare:
				dab(MaterialMark.SILK,pt-fly*13.,Vector2(48.,28.),fposmod(u*2.,1.),.926,fly.angle())
				dab(MaterialMark.SOUL,pt,Vector2.ONE*31.,u,.91)
			burnish(tail,pt+fly*6.,4.116,LILAC,MINT,.899)
			draw_circle(pt,5.,fade(LAGOON,.987))
			for j in [-1.,1.]:
				var eye=pt+fly*1.43+fly.orthogonal()*j*2.154
				draw_circle(eye,1.128,fade(WHITE,1.))
		Relic.DEER:stag(q)
		Relic.SHIELD:
			screen_shield(q)
			if not spare or q.big and leading:
				var k=minf(1.,(q.life-q.age)*5.)
				var size=(39. if crowded else 45.) if q.big else 32.
				var rise=smoothstep(.0,.108,q.age) if not small else 1.
				relic_pose(q.id,project(q.base,.592+.411*rise),size,q.direction.x*.198,q.age,k)
		Relic.BASKET:
			var lift=.264 if small else .396+.137*sin(t*5.11+q.base.y)
			pt=project(view.motion.relic(q),.816+sin(q.age/.285*PI)*2.48 if q.phase==0 else lift)
			if q.big and not q.phase and forged.has(q.id):
				var throw_age=clampf(q.age/.285,.0,1.)
				pt+=(forged[q.id]-project(q.base,.816))*(1.-throw_age)
				if not spare:
					var tail=pt.lerp(forged[q.id],.353)
					splinter(tail,pt,2.346,fade(PLUM,.769))
			if q.phase:
				var base=project(view.motion.relic(q))
				ellipse(base,8.,d,fade(INK,.813),2.39,.0,TAU,14)
				ellipse(base,8.,d,fade(GOLD,.994),1.18,.0,TAU,14)
				draw_line(pt,base,fade(MINT,.786))
				if not spare:glow(pt,14.,14.,GOLD,.624)
			if q.phase:
				var span=Vector2.ONE*28.
				if not small:span*=1.+.093*sin(q.age*6.832)
				var tile=Rect2(64.,MaterialMark.PETALS*64.,64.,64.)
				draw_texture_rect_region(STRIKE,Rect2((pt-span*.5).round(),span.round()),tile,fade(WHITE,1.))
			else:plum(pt,8.774,1.,MULBERRY,.3 if small else q.age*1.89)
		Relic.GLASS:
			clock_face(project(q.base),q.radius*pp,1.,u)
			if not spare:
				var base=project(q.base)
				for j in 10:
					var mot=fposmod(u*2.+.131*j,1.)
					var sand=Vector2(cos(j*7.),d*sin(j*7.))*q.radius*pp*(1.-mot*.879)
					var drop=base+sand-Vector2(0.,mot*23.)
					splinter(drop,drop+Vector2(2.,4.),1.346,fade(PALE,.927))
			if not spare:
				for i in mini(7,q.points.size()):
					var start=project(q.points[i])
					ellipse(start,5.96,d,fade(LILAC,.76),1.03,0.,TAU,12)
		Relic.FISH:
			var cold=q.mode==0
			var c=ICE if cold else ORANGE
			var upper=MARINE if cold else MULBERRY
			var turn=raised(q.direction+q.direction.orthogonal()*cos(u*PI)*(-.638 if not cold else .638))
			var normal=turn.orthogonal()
			pt=project(view.motion.relic(q),1.113+sin(u*PI)*.647)
			if small and leading:
				still_prop(SmallProp.YIN if cold else SmallProp.YANG,pt,41.*s,1.,turn.angle())
				return
			if not spare:
				var origin=forged[q.id] if q.big and forged.has(q.id) else project(q.base,1.117)
				var last=origin
				pt+=(origin-project(q.base,1.117))*(1.-u)
				glow(pt,23.,16.,c,.478)
				for j in range(1,6):
					var f=j/5.
					var wave=side*11.*sin(f*PI)*(-1. if cold else 1.)
					var spot=origin.lerp(pt,f)+wave
					burnish(last,spot,1.3+2.17*f,upper,c,.594+.287*f)
					last=spot
				var swim=fposmod(q.age*4.437,1.)
				if dab(MaterialMark.BLUE_CARP if cold else MaterialMark.RED_CARP,pt,Vector2.ONE*51.*s,swim,.992,turn.angle()):return
			var head=pt+turn*14.
			var tail=pt-turn*15.
			var upper_fin=pt+normal*7.
			draw_polyline(PackedVector2Array([tail,upper_fin,head,pt-normal*6.,tail]),fade(INK,.952),3.741)
			shard(tail,upper_fin,head,upper)
			shard(tail,pt-normal*6.,head,c)
			for j in [-1.,1.]:
				shard(tail+turn*3.,tail-turn*7.+normal*6.*j,tail,c)
			draw_circle(head-turn*5.,2.02,fade(WHITE,1.))
			draw_circle(head-turn*4.,1.131,fade(INK,1.))
		Relic.BAMBOO:bamboo(q)
		Relic.BOOTS:
			var base=project(q.base.lerp(view.motion.relic(q),.374),.761)
			if not spare:
				dab(MaterialMark.STEAM,project(view.motion.relic(q))-dir*9.,Vector2(54.,31.),u,.88)
				dab(MaterialMark.WIND,pt-dir*11.,Vector2(56.,51.),u,.932,a)
			hollow_arc(pt-dir*16.,26.776,a-1.224,2.45,5.11 if spare else 2.34,LAGOON,MINT,.839)
			burnish(base,pt,2.43,ICE,WHITE,.846)
			if not spare:
				for j in [-1.,1.]:
					splinter(base,pt-dir*9.+side*14.*j,1.24,fade(ICE,.869))
		Relic.FOX:fox_mask(q)
