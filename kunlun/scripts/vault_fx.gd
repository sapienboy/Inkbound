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
	if not spare and leading and ink_ends>0 and w>1.65 and a.distance_squared_to(z)>553.:
		var tag=roundi(w*19.)
		ink_flick(a,z,w*1.44,INK,k*.894,tag,2)
		brush(a.lerp(z,.032),z,w,fade(c,k),tag+1)
		splinter(a.lerp(z,.165),z,w*.356,fade(light,k*.941),.62)
	else:
		splinter(a,z,w*1.39,fade(INK,.76*k),.44)
		splinter(a,z,w,fade(c,k),.448)
		if not spare:splinter(a.lerp(z,.073),z,w*.386,fade(light,k),.53)

func hollow_arc(center:Vector2,r:float,start:float,span:float,w:float,c:Color,edge:Color,k:float,ratio:float=1.):
	# Asymmetric width and a highlight only along the cutting edge.
	if r<2.:return
	if leading and not spare and r>10. and ink_left>0:
		ink_sweep(center,r,ratio,start,span,w*.873,INK,c,edge,k,roundi(span*113.))
		return
	var n=8 if spare else 16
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
		var dial=Vector2(1.,d)*minf(r,72.)
		dab(MaterialMark.SAND,at,dial,1.-u,.372*k)
		dab(MaterialMark.SAND,at+Vector2.UP*17.,Vector2(53.,77.),1.-u,.746*k)
	var angle=.391-u*TAU
	var dir=Vector2(cos(angle),sin(angle)*d)
	if spare:
		for j in 3:
			var a=angle+j*TAU/3.
			ellipse(at,r,d,fade(LILAC,.772*k),1.28,a,a+1.379,14)
		beads(at,r,6,PALE,k)
	else:
		var shiver=sin(u*PI)
		for j in 4:
			var a=TAU*j/4.+.133
			var end=a+1.364
			ink_sweep(at,r,d,end,-1.377,3.87+shiver*1.774,NIGHT,MARINE,LILAC,k,j+26,leading)
			var node=at+Vector2(cos(a),sin(a)*d)*r
			var needle=Vector2.from_angle(a)*Vector2(1.,d)
			splinter(node-needle*7.,node+needle*5.,2.086,fade(NIGHT,k))
			splinter(node-needle*5.,node+needle*3.,.93,fade(PALE,k))
		# The mechanism winds backwards with a fading afterimage.
		ink_sweep(at,r*.883,d,angle+1.763,-1.754,5.617,INK,LILAC,PALE,.917*k,121,leading)
		beads(at,r,12,PALE,k,.133)
	var head=at+dir*r*.935
	burnish(at-dir*7.,head,1.931,LILAC,WHITE,k)
	if not spare:
		glint(head,7.7,GOLD,.824*k,angle)
		draw_circle(at,3.43,fade(INK,k))
		draw_circle(at,1.73,fade(PALE,k))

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
	if q.big and leading or not spare:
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
		if recoil>.12 and leading and not spare:
			for j in [-1.,1.]:
				var root=guide+axis*5.
				ink_flick(root,root-axis*(13.+recoil*11.)+side*14.*j,1.12+recoil*1.7,PALE,recoil,q.id+int(j))
		else:splinter(guide-axis*5.,guide+axis*8.,1.884,fade(MINT,.937))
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
	var age=clampf((q.age-lag)/q.life,.0,1.)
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
		glow(center,size*.4,size*.26,JADE,.351*tint)
		# The hoof and its sweep interpolate on the very same path.
		var prev=project(q.base.lerp(q.end,maxf(.0,age-.239)),.166)
		var heel=foot-axis*6.
		var bend=heel.lerp(prev,.484)+Vector2.UP*(11.+sin(age*TAU*3.)*4.)
		ink_track(prev,bend,heel,3.768,NIGHT,JADE,MINT,.912*tint,29,leading)
		for signum in [-1.,1.]:
			var tail=center-axis*17.+flank*8.*signum
			var end=project(q.base.lerp(view.motion.relic(q),.661),.857)
			splinter(end,tail,1.273,fade(MINT,tint*.714),.724)
		if q.big and age>.094:
			dab(MaterialMark.ICE,foot-axis*17.,Vector2(47.,28.),fposmod(age*4.,1.),.613*tint)
		if f in [0,1,4,5]:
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
		if not spare and absf(right.x-left.x)>8.:
			# A solid rib, an arched crest and two dry highlights. The shield
			# stays translucent where enemy feet or a ground tell can cross it.
			ink_track(left,peak+Vector2.UP*7.,right,2.31,NIGHT,LAGOON,MINT,.816*k,37+i,leading)
			var rim=project(pt,.067)
			var flank=(hi-lo).limit_length(9.)
			splinter(rim-flank,peak,2.97,fade(NIGHT,.574*k))
			splinter(rim+flank,peak,2.41,fade(JADE,.736*k))
			splinter(lo,left,1.545,fade(MINT,.763*k))
			splinter(hi,right,1.294,fade(PALE,.791*k))
		else:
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
		var local=maxf(.0,q.age-lag)
		var grain=randj(i+q.base.x*.381+q.base.y*.841)
		var growth=smoothstep(.0,.141,local-.026*(i%3))
		if growth<.012:continue
		var h=(1.618+grain*1.616)*growth
		var lean=growth*(2.7*grain+3.35*sin(i*7.763+(.0 if small else local*2.471)))
		var base=project(q.points[i])
		var tip=project(q.points[i],h*(1.23 if q.big else 1.))+Vector2(lean,0.)
		var k=gain*lerpf(.211,1.,clear_actor(base.lerp(tip,.5),7.))
		if not spare and q.age<.433 and i%2==0:
			dab(MaterialMark.LEAVES,base.lerp(tip,.619),Vector2(43.,41.),q.age/.433,.893*k)
		var pulse=base.lerp(tip,.729)
		var w=2.51 if q.big else 1.937
		if not spare:
			# Ink-loaded at the root. The same bend drives the upper leaves.
			var foot=base.lerp(tip,.12)
			brush(base,tip,w*1.471,fade(INK,.971*k),i*5,2)
			splinter(base,tip,w*.821,fade(NIGHT,.956*k),.318)
			brush(foot,tip,w*.697,fade(REED,.88*k),i*5+3)
			ink_flick(pulse,tip+Vector2(lean*.57,-6.),w*.614,JADE,k,i*5+3)
		else:
			splinter(base,tip,w,fade(INK,.871*k),.273)
			splinter(base,tip,w*.765,fade(REED,.915*k),.243)
		for j in (1 if spare else 2 if ink_short or grain<.51 else 3):
			# Leaves spring from the nodes. Give the highest twig a split,
			# with small younger leaves near its tip under one shared gust.
			var stem=base.lerp(tip,.813-j*.244+.069*(grain-.51))
			var signum=1. if (j+i)%2==0 else -1.
			var extension=growth*Vector2((5.1+grain*3.)*signum+lean*.37,-3.416)
			var fork=stem+extension
			var leaf=fork+growth*Vector2((5.51+grain*6.)*signum,-4.1+4.*sin(i*3.911+j*5.37))
			if not spare:
				splinter(stem,fork,1.06,fade(INK,k))
				brush(stem.lerp(fork,.627),leaf,2.821,fade(LAGOON,.981*k),5*i+j)
				splinter(fork,leaf,1.111,fade(REED,k),.421)
				if j==0 or j==2:
					var bud=fork+growth*Vector2(3.6*signum,-7.68-3.4*grain)
					brush(stem,bud,2.26,fade(INK,.896*k),i+j,2)
					splinter(fork,bud,.936,fade(JADE,.871*k),.476)
					if not ink_short:
						var drop=fork+growth*Vector2(8.93*signum,4.81)
						brush(fork,drop,1.778,fade(REED,.921*k),i*2+j,1)
				splinter(stem-Vector2(2.,.34),stem+Vector2(2.,.0),.768,fade(PALE,.826*k),.39)
			else:splinter(stem,leaf,1.379,fade(REED,.961*k))
		splinter(pulse,tip+Vector2(lean*.67,-4.)*growth,1.417,fade(JADE,k))

func fox_mask(q:Relic.Cast):
	var p=project(q.base,1.37)
	var k=minf(1.,(q.life-q.age)*3.419)
	if q.big and leading or not spare:
		if not spare:
			glow(p,26.,26.,LILAC,k*.469)
			var wind=raised(q.direction)
			var age=maxf(.0,q.age-lag)
			# The mask lunges at the actual imitation beat, then the tassels
			# unfurl in the opposite direction of the copied weapon.
			var snap=sin(PI*clampf((age-.044)/.19,.0,1.))
			p+=wind*(6.*snap)
			for hand in [-1.,1.]:
				var axis=wind.orthogonal()*hand
				var tail=p-wind*(22.+12.*snap)+axis*(8.+4.*q.mode)
				var bend=p-wind*5.+axis*(25.+sin(age*10.+q.mode)*5.)
				ink_track(tail,bend,p,4.74,NIGHT,LILAC,PLUM,k*.879,25+int(hand),leading)
			for j in [-1.,1.]:
				var drift=sin(q.age*7.37+j*1.87)
				var wisp=p+Vector2(j*(12.+drift*3.65),17.+j*4.17)
				prop(SmallProp.FLAME,wisp,46.,.881*k,-PI*.5+j*.381+drift*.231)
		if spare:
			burnish(p,p+Vector2(.0,21.),3.752,LILAC,MULBERRY,k*.68)
		relic_pose(q.id,p,45. if q.big else 34.,.0 if small else .127*sin((q.age-lag)*11.),q.age,k)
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


# The gold eye is on the shank, not at the centre of the hook. The
# coordinates follow the eye through the existing twelve 112px poses.
const HOOK_EYES=[
	Vector2(54.,23.),Vector2(59.,22.),Vector2(59.,22.),Vector2(57.,20.),
	Vector2(53.,20.),Vector2(52.,21.),Vector2(54.,20.),Vector2(57.,20.),
	Vector2(57.,20.),Vector2(54.,20.),Vector2(51.,21.),Vector2(51.,23.)]

func flying_hook(q:Relic.Cast):
	var age=maxf(.0,q.age-lag)
	var body=view.motion.relic(q)
	var hand=project(q.base,.948)
	var hook=project(body,.987)
	var axis=hand.direction_to(hook)
	if hand.distance_squared_to(hook)<.01:axis=raised(q.direction)
	var drawn=smoothstep(.0,.138,age)
	var haul=clampf((age-.156)/.309,.0,1.)
	var roll=axis.angle()-PI*.5
	if not small:roll+=.237*(1.-drawn)-.146*sin(haul*PI)
	var rig=leading or not spare
	var size=(54. if q.big else 42.)*(.661+.339*drawn)
	var cell=0 if small else posmod(roundi(age*17.),12)
	var eye=hook+(HOOK_EYES[cell]-Vector2(56.,56.)).rotated(roll)*(size/112.) if rig else hook
	var edge=hand.distance_to(eye)
	if edge>3. and (eye-hand).dot(axis)>0.:
		var pull=hand.direction_to(eye)
		var slack=minf(17.,edge*.166)*(1.-.73*drawn+.56*sin(PI*haul))
		var bend=hand.lerp(eye,.5)+Vector2.DOWN*(.0 if small else slack)
		if spare:
			splinter(hand,eye,1.378,fade(NIGHT,.931),.512)
			splinter(hand,eye,.638,fade(PALE,.957),.519)
		else:
			# Wind a thin, flexible gilded line back onto the hand. Sparse
			# touches follow the tangent and are clipped at the actual eye.
			var n=clampi(ceili(edge/19.),3,12)
			var cord=PackedVector2Array()
			cord.resize(n+1)
			for i in range(n+1):
				var f=float(i)/n
				cord[i]=hand.lerp(bend,f).lerp(bend.lerp(eye,f),f)
			draw_polyline(cord,fade(INK,.894),2.143)
			draw_polyline(cord,fade(SAFFRON,.938),1.174)
			var glimmer=fposmod(edge*.044+age*2.715,1.)
			for i in n:
				var p=cord[i].lerp(cord[i+1],glimmer*.41+.047)
				var tip=cord[i].lerp(cord[i+1],glimmer*.41+.481)
				splinter(p+pull.orthogonal()*.329,tip,.794,fade(PALE,.912),.413)
	if q.phase and not spare:
		var foot=project(body,.056)
		var splash=project(q.end,.056)
		var distance=splash.distance_to(foot)
		var direction=foot.direction_to(splash) if distance>.25 else axis
		var strength=.583+.397*sin(PI*haul)
		if distance>3.:
			# Water trails the victim along the actual return sweep. Even
			# a shortened pull reads as a short wake, not another projectile.
			var side=direction.orthogonal()
			var tail=foot.lerp(splash,minf(1.,63./distance))
			var wave=clampf(distance*.164,2.,9.)
			for j in [-1.,1.]:
				var point=tail+side*wave*j*.846
				var curl=foot.lerp(point,.374)+side*wave*1.439*j
				ink_track(point,curl,foot,3.048,LAGOON,JADE,ICE,strength,24+int(j),leading)
		if haul<.527:
			var foam=foot+Vector2.UP*6.+direction*minf(9.,distance*.31)
			dab(MaterialMark.CREST,foam,Vector2(49.,33.),haul/.527,.713*(1.-haul),direction.angle())
		if leading:glint(eye,4.876,PALE,.876*strength,roll)
	if rig:
		relic_pose(q.id,hook,size,roll,age,1.)
	else:
		hollow_arc(hook-axis*3.,7.931,roll+.471,3.842,2.72,LAGOON,ICE,.936)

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
			if leading and not spare:
				# Frost splinters point away from the body only after the
				# hit. Before impact the wake ends on the moving point.
				var behind=project(q.base,.95).lerp(pt,.483)
				ink_flick(behind,pt,4.281,MARINE,.821,48,2)
				ink_flick(behind+side*2.,pt,2.413,ICE,.993,49)
				if q.phase:
					var thaw=clampf((q.age-.156)/.32,.0,1.)
					divided_ink(pt-dir*5.,-dir,34.*s,JADE,WHITE,thaw,.962,43)
			var core=pt-dir*9.
			var tip=pt+dir*11.
			for j in [-1.,1.]:
				var edge=core+side*5.*j
				shard(pt-dir*15.,edge,tip,MARINE if j<0 else ICE)
				splinter(edge,tip,1.16,fade(WHITE,1.))
				shard(edge,edge-dir*7.+side*j*6.,pt,JADE)
			splinter(core,tip,1.736,fade(WHITE,.959))
			if q.big and leading or featured:relic_pose(q.id,pt,59. if q.big else 42.,dir.angle()-1.067,q.age-lag,.934)
			if q.phase and not spare:
				ink_sweep(project(view.motion.relic(q)),q.radius*pp*.627,d,a+1.327,-2.456,3.99,NIGHT,JADE,ICE,.861,91,leading)
		Relic.HOOK:flying_hook(q)
		Relic.KILN:
			var size=6.137+q.charge*.044
			var start=project(q.base,1.11)
			pt=project(view.motion.relic(q),1.11+sin(u*PI)*2.356)
			if not spare:
				# Backtrack the rising and falling halves of the same lob.
				# Never substitute an endpoint beyond the active projectile.
				var lift=forged[q.id]-start if q.big and forged.has(q.id) else Vector2.ZERO
				pt+=lift*(1.-u)
				var old=maxf(.0,u-.536)
				var f=(old+u)*.5
				var last=project(q.base.lerp(q.end,old),1.11+sin(old*PI)*2.356)+lift*(1.-old)
				var mid=project(q.base.lerp(q.end,f),1.11+sin(f*PI)*2.356)+lift*(1.-f)
				var bend=2.*mid-last.lerp(pt,.5)
				ink_track(last,bend,pt,size*.576,BERRY,HOT,PALE,.936,71,leading)
				dab(MaterialMark.FIRE,mid,Vector2.ONE*size*5.17,u*.72,.961)
			draw_circle(pt,size,fade(BERRY,.932))
			if not spare:flame_tip(pt,-dir*13.+Vector2.UP*17.,size*.936,.923,u)
			draw_circle(pt,size*.763,fade(ORANGE,1.))
			draw_circle(pt+dir*2.,size*.468,fade(PALE,1.))
		Relic.BALLISTA:crossbow(q)
		Relic.BRUSH:
			var idx=clampi(q.phase,0,q.points.size()-1)
			var nib=project(q.points[idx],.018)
			var lean=.0
			if not spare and idx>0:
				var prev=project(q.points[idx-1],.018)
				# Combat sweeps each completed span. Set the brush down on its
				# wet edge and follow it throughout the span instead of jumping
				# the nib immediately between the two endpoints.
				var local=clampf(u*(q.points.size()-1)-(idx-1),.0,1.)
				var bias=smoothstep(.0,1.,local)
				var edge=prev.direction_to(nib)
				var bow=edge.orthogonal()*minf(8.,prev.distance_to(nib)*.097)
				nib=prev.lerp(nib,bias)+bow*sin(PI*bias)
				lean=.247*edge.x*sin(PI*bias)
				ink_flick(prev,nib,s*4.473,INK,.991,idx,2)
			burnish(nib-Vector2(1.,-1.),nib+Vector2(9.,-17.),2.698,MINT,WHITE,1.)
			burnish(nib+Vector2(7.,-15.),nib+Vector2(13.,-27.),1.397,SAFFRON,GOLD,1.)
			draw_circle(nib,3.,fade(INK,.92))
			if q.big and leading or featured:
				var tilt=.0 if small else -.433+u*.58+lean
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
			if not spare and leading:
				var bite=clampf(1.-(q.next-q.age)/.308,.0,1.)
				var angle=(q.age-lag)*4.13
				ink_sweep(pt,12.31*(1.19-bite*.548),.812,angle,3.33,2.77,INK,REED,CITRINE,.872,63+q.ticks)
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
			var heat=(1.28+.149*q.ticks)*(.727 if spare else 1.)
			if not spare and leading:
				var pulse=clampf(1.-(q.next-q.age)/.166,.0,1.)
				var flight=from.lerp(to,pulse)
				var streak=from.lerp(to,maxf(.0,pulse-.413))
				var glimmer=side*(3.772+q.ticks*.365)
				# Each lane swells at its own solver beat, then narrows.
				var flare=side*(q.charge*.86+1.)*heat
				ink_flick(from+flare,to,heat*3.874,BERRY,.728,67,2)
				ink_flick(from-flare,to,heat*1.135,ORANGE,.87,66,2)
				ink_flick(from,to,heat*1.884,ORANGE,.957,67,1)
				var tilt=1. if q.charge>=.0 else -1.
				ink_track(streak,streak.lerp(flight,.5)+glimmer*tilt,flight,heat*.782,HOT,GOLD,WHITE,.926,68)
				splinter(from,to,heat*.331,fade(WHITE,.957),.642)
			else:splinter(from,to,heat*.673,fade(ORANGE,.932),.544)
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
					var bow=face.orthogonal()*(6.+17.*u)*f
					ink_track(last,last.lerp(body,.5)+bow,body,s*(1.886+2.53*u),NIGHT,LILAC,ICE,.916,57+int(f),leading)
		Relic.BANNER:
			var fly=raised(q.pos.direction_to(q.end))
			if fly==Vector2.ZERO:fly=Vector2.UP
			pt=project(view.motion.relic(q),1.136+.246*sin(u*6.28))
			var tail=pt-fly*26.+fly.orthogonal()*sin(q.mode+u*13.)*8.213
			if q.big and forged.has(q.id) and not spare:
				var base=forged[q.id]
				var middle=base.lerp(tail,.49)+Vector2(0.,sin(u*9.+q.mode)*13.)
				ink_track(base,middle,tail,3.718,NIGHT,LAGOON,LILAC,.778,63+q.mode,leading)
			if not spare:
				dab(MaterialMark.SILK,pt-fly*13.,Vector2(48.,28.),fposmod(u*2.,1.),.926,fly.angle())
				dab(MaterialMark.SOUL,pt,Vector2.ONE*31.,u,.91)
			if not spare:
				var spirit=tail.lerp(pt,.513)+fly.orthogonal()*7.43*sin(q.mode-u*9.)
				ink_track(tail,spirit,pt+fly*5.,3.951,LAGOON,LILAC,MINT,.916,q.mode,leading)
			else:splinter(tail,pt,3.141,fade(MINT,.743),.728)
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
					var tail=forged[q.id]
					ink_track(tail,tail.lerp(pt,.588)+Vector2.UP*throw_age*19.,pt,2.476,BERRY,PLUM,PALE,.831,83,leading)
			if q.phase:
				var base=project(view.motion.relic(q))
				splinter(base-Vector2.RIGHT*9.4,base+Vector2.RIGHT*9.4,2.731,fade(INK,.752),.5)
				splinter(base-Vector2.RIGHT*8.6,base+Vector2.RIGHT*8.6,1.26,fade(GOLD,.991),.5)
				if not spare and q.big and q.age>1.066:
					# Recalled flowers leave short petals along the path already
					# travelled. The pickup itself always sits at its true anchor.
					var forward=q.end.direction_to(view.motion.relic(q))
					var back=project(view.motion.relic(q)-forward*minf(2.53,q.end.distance_to(q.pos)),.416)
					var across=raised(forward).orthogonal()
					ink_track(back,back.lerp(pt,.6)+across*5.1,pt,2.318,BERRY,PLUM,PALE,.839,16,leading)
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
			var curve=q.direction.orthogonal()*(1.164 if cold else -1.164)
			var turn=raised(q.end-q.base+curve*(PI*cos(u*PI)))
			if turn==Vector2.ZERO:turn=dir
			var normal=turn.orthogonal()
			pt=project(view.motion.relic(q),1.113+sin(u*PI)*.647)
			if small and leading:
				still_prop(SmallProp.YIN if cold else SmallProp.YANG,pt,41.*s,1.,turn.angle())
				return
			if not spare:
				# Match the hot and cold solver arcs, including the opposite
				# lateral acceleration. Split the wake only behind the head.
				var start=maxf(.0,u-.79)
				var mid=(start+u)*.5
				var old=project(q.base.lerp(q.end,start)+curve*sin(PI*start),1.113+sin(start*PI)*.647)
				var spine=project(q.base.lerp(q.end,mid)+curve*sin(PI*mid),1.113+sin(mid*PI)*.647)
				var bend=2.*spine-old.lerp(pt,.5)
				ink_track(old,bend,pt,5.832*s,INK,upper,c,.946,95+q.mode,leading)
				if leading and not ink_short:
					var flap=normal*(3.3+sin(u*PI)*4.618)
					ink_track(old+flap,bend+flap*1.47,pt,1.793,upper,c,WHITE,.912,82+q.mode)
					ink_flick(spine-flap*.62,pt,2.27,c,.89,22+q.mode)
				glow(pt,19.,13.,c,.446)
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
			if not spare:
				# Two dry wind tails separate as the forward crescent lands.
				ink_track(base,base.lerp(pt,.54)+side*(10.+u*17.),pt,4.41,LAGOON,JADE,WHITE,.941,62,leading)
				ink_flick(base+side*6.,pt-dir*10.-side*4.,2.746,ICE,.916,63,1)
			else:splinter(base,pt,1.795,fade(ICE,.84),.687)
		Relic.FOX:fox_mask(q)
