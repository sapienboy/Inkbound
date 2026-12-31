extends RefCounted
## Sixteen silhouettes for sixteen physical interactions. All coordinates come
## from the solver. The renderer cannot feed positions, random numbers or hits back.
const Silk=preload("res://scripts/relic_ink_silk.gd")
const Book=preload("res://scripts/lineage.gd")
const Tide=preload("res://scripts/tide_ink.gd")
const Cross=preload("res://scripts/star_weave_ink.gd")
const PETAL=Color("fec3a1")
const IRIS=Color("8763b5")
const BRASS=Color("ca8434")
const MOSS=Color("4da988")

static func water(s):
	var w=s.b.weave
	var n=w.sheet.size()
	if not n:return
	var p=s.project(w.frost_at,.044)
	if not s.visible_point(p,74.):return
	var alpha=clampf((w.thaw-s.b.time)*1.46,0.,1.)*(.68 if s.urgent else 1.)
	var points=PackedVector2Array()
	for x in w.sheet:points.append(s.project(x,.044))
	for j in n:
		var a=points[j]
		var b=points[(j+1)%n]
		if a.distance_squared_to(b)<.004:continue
		s.tri(p,a,b,s.fade(s.ICE if j%3 else s.MINT,(.126+.118*s.randj(j*21.))*alpha))
		if not s.simple:
			var ridge=p.lerp(a,.73+.181*s.randj(j*5.))
			var fold=b.lerp(a,.21)
			s.tri(ridge,a,fold,s.fade(s.ICE,.52*alpha))
			s.tri(ridge,fold,p.lerp(b,.63),s.fade(s.LAGOON,.19*alpha))
			if not s.small and j%4==1:
				var spire=a.lerp(b,.731)+Vector2(-2.,-4.-s.randj(j)*6.)
				s.tri(a,spire,fold,s.fade(s.ICE,.91*alpha))
				s.tri(ridge,spire,a,s.fade(s.LAGOON,.78*alpha))
				s.draw_line(spire,fold,s.fade(s.WHITE,.86*alpha),1.04)
		s.brush(a,b,1.85,s.fade(s.LAGOON,.71*alpha),j,2)
		s.draw_line(a,b,s.fade(s.ICE,.925*alpha),.83)
		if j%3==0:
			var pivot=p.lerp(a,.614).lerp(b,.152)
			var start=p.lerp(points[(j+3)%n],.194)
			s.splinter(start,pivot,1.31,s.fade(s.LAGOON,.73*alpha))
			s.splinter(start,pivot,.65,s.fade(s.PALE,.815*alpha))
			s.splinter(pivot,a.lerp(b,.7),.886,s.fade(s.WHITE,.934*alpha))
			if not s.small:s.splinter(pivot,p.lerp(points[(j+n-1)%n],.814),.74,s.fade(s.WHITE,.743*alpha))

static func flame(s,e,u:float,fade_out:float,detail:bool):
	var p=s.project(e.p,.15)
	var fire=[s.BERRY,s.HOT,s.PALE]
	if e.step>0 and e.q!=e.p:
		# The contact is instantaneous along a real, wall-clipped sweep.
		# Keep the leading impact in place and unwind the smoke behind it.
		var tip=s.project(e.q,.32)
		var dir=p.direction_to(tip)
		var side=dir.orthogonal()
		var bridge=p.lerp(tip,.52)-Vector2(0.,9.)+side*(6. if e.step==1 else -6.)
		var start=p.lerp(bridge,u).lerp(bridge.lerp(tip,u),u)
		var mid=bridge.lerp(tip,u)
		Silk.ribbon(s,start,mid,tip,6.*(1.-u*.77),fire,fade_out)
		s.brush(p.lerp(tip,u),tip,1.69,s.fade(s.GOLD,.93*fade_out),e.step,1)
		if detail:
			s.glint(tip,7.*fade_out,s.GOLD,.98*fade_out,.32)
			for j in 3:
				var at=start.lerp(tip,.13+j*.27)+side*(1. if j%2 else -1.)*(2.+9.*u)
				Silk.leaf(s,at,dir,3.1,1.76,s.HOT,s.PALE,fade_out)
		return
	if e.step>0:
		for j in 3:
			Silk.arc(s,p,s.pp*e.r*(.37+.63*u),s.d,j*TAU/3.+u*.6,1.64,4.2,fire,fade_out)
		return
	var r=s.pp*e.r
	var turn=2.21 if s.small else u*8.47
	var height=s.pp*3.349
	if detail:s.glow(p-Vector2(0.,height*.484),r*1.14,height*.874,s.ORANGE,.48*fade_out)
	# Each flame forms a twisting taper, packed as three uninterrupted
	# strips. All strands share the position of the live wind vortex.
	var count=3 if detail else 2
	var n=23 if detail else 13
	for j in count:
		var out=PackedVector2Array()
		var rim=PackedVector2Array()
		var core=PackedVector2Array()
		var inner=PackedVector2Array()
		var last=p
		for i in n+1:
			var q=i/float(n)
			var angle=q*8.82+turn+TAU*j/count
			var offset=Vector2(cos(angle),sin(angle)*.27)*r*(.172+.84*q)
			var tip=p+offset+Vector2(q*q*r*.24,-q*height)
			var width=sin(PI*q)*(4.17+1.434*sin(angle+.56))*(.41+.59*fade_out)
			var spill=last.direction_to(tip).orthogonal()*width
			out.append(tip+spill)
			rim.append(tip+spill*.65)
			core.append(tip-spill*.33)
			inner.append(tip-spill*.86)
			if detail and i%6==3:
				var cut=tip-last
				s.brush(last,tip+cut*1.3-Vector2(0.,5.),width*.74,s.fade(s.GOLD,.9*fade_out),j+i,1)
			last=tip
		s.strip(out,inner,s.fade(s.BERRY,.94*fade_out))
		if detail:s.ribbon(rim,inner,s.fade(s.HOT,fade_out),j,1)
		else:s.strip(rim,inner,s.fade(s.HOT,fade_out))
		s.strip(core,inner,s.fade(s.PALE,fade_out))
		if detail:
			var lead=out[-2]-out[-5]
			s.flame_tip(out[-2],lead*.72,3.16,fade_out,u+j*.3)
	if detail:
		for j in 6:
			var v=fposmod(u+j*.347,1.)
			var pt=p+Vector2(sin(j*31.+u*8.)*r*(.33+v),-v*height*1.42)
			Silk.leaf(s,pt,Vector2(.264,-.964),4.7,1.21,s.ORANGE,s.WHITE,(1.-v)*fade_out)

static func shard(s,e,u:float,k:float,detail:bool):
	var icy=e.kind==Book.SHATTER
	var a=s.project(e.p,.612)
	var z=s.project(e.q,.712)
	var heading=a.direction_to(z)
	if heading==Vector2.ZERO:return
	var side=heading.orthogonal()
	var tip=a.lerp(z,clampf(.359+u*2.91,.0,1.))
	var base=a.lerp(z,.46*u)
	var span=(4.361 if icy else 3.517)*(.6+k*.4)
	var mid=base.lerp(tip,.46)
	var dark=s.LAGOON if icy else s.BERRY
	var bright=s.ICE if icy else s.GOLD
	s.brush(base,tip,span*1.625,s.fade(s.INK,k*.913),e.step,2)
	s.splinter(base,tip,span,s.fade(dark,k),.464)
	s.tri(base,mid+side*span,tip,s.fade(bright,k))
	s.splinter(base+side*1.44,tip,span*.374,s.fade(s.WHITE,k),.377)
	if not detail:return
	if icy:
		var ice_tip=mid.lerp(tip,.63)
		Silk.leaf(s,ice_tip,heading,span*2.76,span*1.21,s.JADE,s.ICE,k)
	else:
		for side_id in [-1.,1.]:
			var tick=tip-heading*11.+side*side_id*6.
			s.splinter(tick,tip,1.36,s.fade(s.GOLD,k))
	var dir=-1. if e.step%2 else 1.
	var hook=mid+side*dir*(7.+15.*u)
	s.splinter(base,hook,1.7,s.fade(bright,k))
	s.splinter(hook,tip,.851,s.fade(s.PALE,k))
	for j in 3:
		var mote=mid.lerp(tip,j*.274)+side*(1. if j%2 else -1.)*(10.*u+5.)
		s.splinter(mote-heading*(6.+j),mote+heading*3.,1.513,s.fade(bright,k),.651)

static func conductor(s,e,u:float,k:float,detail:bool):
	var a=s.project(e.p,.887)
	var z=s.project(e.q,.887)
	if e.p==e.q:
		s.glint(a,18.,s.LILAC,k,.66)
		return
	var axis=(z-a).normalized()
	var flank=axis.orthogonal()
	var points=PackedVector2Array([a])
	for i in range(1,8):
		var mid=a.lerp(z,i/8.)
		var spread=(s.randj(e.step*53.+i*7.)-.5)*(8.7+9.58*u)
		points.append(mid+flank*spread)
	points.append(z)
	for pair in [[s.INK,5.2],[IRIS,3.77],[s.LILAC,2.707],[s.WHITE,1.18]]:
		s.draw_polyline(points,s.fade(pair[0],k),pair[1])
	if detail:
		Tide.sword(s,a.lerp(z,clampf(.44+u*1.72,0.,1.)),axis,26.,k,false)
		var spur=points[4]+flank*8.+axis*6.
		s.brush(points[4],spur,2.19,s.fade(s.LILAC,k),e.step,1)
		s.splinter(spur,spur+axis*9.,.81,s.fade(s.WHITE,k))
		s.glint(z,11.,s.LILAC,.772*k)

static func fume(s,e,u:float,k:float,detail:bool):
	var a=s.project(e.p,.37)
	if e.p!=e.q:
		var tip=a.lerp(s.project(e.q,.75),u)-Vector2(0.,sin(PI*u)*12.)
		var end=s.project(e.q,.75)
		var bridge=a.lerp(end,.5)-Vector2(0.,21.)
		Silk.ribbon(s,a,a.lerp(bridge,u),tip,5.,[s.LAGOON,MOSS,s.MINT],k)
		s.flame_tip(tip,(a-tip).limit_length(12.),3.4,k,u)
		s.glint(tip,6.,s.ORANGE,k)
		return
	var radius=s.pp*e.r
	var span=radius*(1.-pow(1.-u,4.))
	var ring=.61*s.d+.21
	if detail:s.glow(a,radius*1.51,radius,s.JADE,.46*k)
	# The blast fans into broken, ink-edged green plumes. Each one
	# splits at its tip. The two delayed bursts reuse the real hit sites.
	for j in 4:
		var start=j*PI*.5+.27*e.step+u*.862
		Silk.arc(s,a,span,ring,start,1.24,4.29,[s.LAGOON,MOSS,s.MINT],k)
	for j in (9 if detail else 5):
		var theta=j*2.39996+e.step*.846
		var dir=Vector2(cos(theta),sin(theta)*s.d)
		var edge=Vector2(-sin(theta),cos(theta)*.72)
		var noise=s.randj(18.+27.7*j)
		var root=a+dir*span*.18
		var waist=a+dir*span*(.39+noise*.19)-Vector2(0.,(6.+noise*6.)*u)
		var crest=a+dir*span*(.78+.28*noise)+edge*(u-.4)*11.-Vector2(0.,u*33.)
		var reach=crest+edge*(8.+noise*10.)-Vector2(0.,9.+u*5.)
		var wing=edge*radius*(.058+.037*noise)*(1.-.41*u)
		s.splinter(root,crest,wing.length()*1.3,s.fade(s.INK,.747*k),.64)
		s.tri(root,waist+wing,crest,s.fade(s.LAGOON,k))
		s.tri(root,waist-wing,crest,s.fade(MOSS,.908*k))
		s.splinter(waist-wing,crest,1.12,s.fade(s.MINT,.914*k))
		if detail:
			var flick=crest.lerp(reach,.34)-edge*3.
			s.tri(waist,crest+wing*.82,reach,s.fade(s.LAGOON,.93*k))
			s.splinter(waist,flick,2.13,s.fade(MOSS,.92*k))
			s.splinter(crest+edge*2.,reach,1.3,s.fade(s.MINT,k))
		var lash=a.lerp(crest,.92-u*.39)-edge*4.
		s.splinter(a,lash+dir*5.,2.92,s.fade(s.ORANGE,.98*k))
		s.splinter(a,lash,1.49,s.fade(s.PALE,k))
		if detail:
			var mote=crest+dir*7.-Vector2(1.,noise*13.)
			s.splinter(mote,mote+dir*5.-Vector2(.0,2.),1.07,s.fade(s.GOLD,k))
	s.glint(a,11.,s.GOLD,k,.56)

static func flowers(s,e,u:float,k:float,detail:bool):
	var a=s.project(e.p,1.)
	var z=s.project(e.q,.762)
	var axis=(z-a).normalized()
	var side=axis.orthogonal()
	var front=a.lerp(z,minf(1.,u*2.38))
	s.brush(a,z,3.41,s.fade(s.INK,.787*k),e.step)
	Silk.ribbon(s,a,a.lerp(front,.5)+side*sin(PI*u)*9.,front,4.,[s.BERRY,PETAL,s.PALE],k)
	s.splinter(a,front,.73,s.fade(s.WHITE,k))
	Tide.sword(s,front,axis,20.,k,false)
	for j in (9 if detail else 4):
		var f=fposmod(.36*u+j*.161,1.)
		var drift=sin(f*10.+e.step*2.)*sin(f*PI)
		var pos=a.lerp(z,f)+side*drift*(8.+11.*u)
		var stem=Vector2.from_angle(e.step+j*1.279+u*3.)*4.41
		var tilt=stem.normalized()
		var leaf_k=k*sin(PI*f)
		Silk.leaf(s,pos,tilt,4.4,2.46,s.BERRY,PETAL,leaf_k)
		if detail and j%3==0:Silk.leaf(s,pos+stem,tilt.rotated(1.23),4.2,2.21,s.HOT,PETAL,leaf_k)

static func chime(s,e,u:float,k:float,detail:bool):
	var p=s.project(e.p,.49)
	if e.step==1:
		s.glint(p,8.,s.PALE,k)
		return
	var radius=s.pp*e.r
	var advance=1.-pow(1.-u,4.)
	var palette=[s.NIGHT,s.JADE,s.PALE]
	for j in 3:
		var a=TAU*j/3.+u*.72
		Silk.arc(s,p,radius*advance,s.d,a,1.941,4.6,palette,k)
		if detail:Silk.arc(s,p,radius*maxf(.0,advance-.14),s.d,a-.46,1.42,2.53,s.SPARKS[17],k)
	# The struck string begins with one visible kink. Its echo splits into
	# two receding crests. Keep the middle open for the hero and numbers.
	var lift=2 if detail else 1
	for j in range(-lift,lift+1):
		var band=j*.27
		var half=radius*sqrt(1.-band*band)*advance
		var n=Vector2(1.,.081)
		var mid=p+Vector2(.0,radius*s.d*band)
		var pluck=sin(u*TAU*1.81+j*.6)*9.*k
		var gap=minf(half,12.*(1.-absf(band)))
		for sign_ in [-1.,1.]:
			var a=mid+n*gap*sign_
			var end=mid+n*half*sign_
			var control=a.lerp(end,.47)+Vector2(.0,pluck*sign_)
			Silk.ribbon(s,a,control,end,1.924,palette,k*.89,sign_)
			if detail:
				Silk.leaf(s,end,Vector2.UP,3.2,1.21,s.GOLD,s.WHITE,k)
	if detail:s.glint(p,radius*.12,s.MINT,k,.31)

static func draw(s):
	var list=s.b.weave.traces
	var budget=7 if s.simple or s.small else 18 if s.lavish else 12
	var pressure=s.urgent or s.b.breach_live or (s.b.patrol_live and s.b.wild_casts.size()>0)
	if s.has_method("begin_tracks") and s.ink_tense:pressure=true
	var detail=not s.small and not s.simple and not pressure
	if pressure:budget=mini(6,budget)
	Cross.primed(s,pressure)
	var last=s.b.weave.last
	for j in range(maxi(0,list.size()-budget),list.size()):
		var e=list[j]
		var u=clampf((e.age-s.lag)/e.life,0.,1.)
		var k=1.-smoothstep(.39,1.,u)
		if not s.visible_point(s.project(e.p),176.) and (e.kind<Book.STAR or not s.visible_point(s.project(e.q),176.)):continue
		s.amount=.96 if last==e.kind or s.lavish else .791 if not s.dense else .62
		if pressure:s.amount*=.52
		if s.small:s.amount*=.73
		var focus=detail and (s.lavish or not s.dense or (last==e.kind and list.size()-j<=4))
		match e.kind:
			Book.WIND:flame(s,e,u,k,focus)
			Book.SHATTER,Book.SPLIT:shard(s,e,u,k,focus)
			Book.CONDUIT:conductor(s,e,u,k,focus)
			Book.MIASMA:fume(s,e,u,k,focus)
			Book.FROST:
				var at=s.project(e.p,.1)
				s.ellipse(at,e.r*s.pp*u,s.d,s.fade(s.ICE,k),1.21)
				if e.step==1:s.splinter(at,at-Vector2(0.,11.+8.*u),2.7,s.fade(s.WHITE,k))
			Book.PETALS:flowers(s,e,u,k,focus)
			Book.CHIME:chime(s,e,u,k,focus)
			_:Cross.draw(s,e,u,k,focus)
	s.amount=1.
	Tide.draw(s,pressure)
