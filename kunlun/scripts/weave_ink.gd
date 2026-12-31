extends RefCounted
## Eight silhouettes for the eight physical interactions. All coordinates come
## from the solver. The renderer cannot feed positions, random numbers or hits back.
const Book=preload("res://scripts/lineage.gd")
const Tide=preload("res://scripts/tide_ink.gd")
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
		s.draw_line(a,b,s.fade(s.LAGOON,.71*alpha),1.81)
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
	if e.step>0 and e.q!=e.p:
		var tip=s.project(e.q,.32)
		var dir=p.direction_to(tip)
		var side=dir.orthogonal()
		var mid=p.lerp(tip,.52)-Vector2(0.,12.)+side*(5. if e.step==1 else -5.)
		var start=p.lerp(mid,u)
		var end=mid.lerp(tip,u)
		for j in [0,1]:
			var a=start if j==0 else start.lerp(end,.5)
			var z=start.lerp(end,.5) if j==0 else tip
			s.splinter(a,z,3.61,s.fade(s.BERRY,.94*fade_out))
			s.splinter(a,z,2.48,s.fade(s.ORANGE,fade_out))
			s.splinter(a,z,1.12,s.fade(s.PALE,fade_out))
		if detail:
			s.glint(tip,7.*fade_out,s.GOLD,.98*fade_out,.32)
			for j in 4:
				var at=start.lerp(tip,.15+j*.22)+side*(1. if j%2 else -1.)*(2.+9.*u)
				s.splinter(at,at+dir*7.,1.04,s.fade(s.GOLD,.82*fade_out))
		return
	if e.step>0:
		s.ellipse(p,s.pp*e.r*(.37+.68*u),s.d,s.fade(s.GOLD,fade_out*.695),1.91)
		return
	var r=s.pp*e.r
	var turn=2.21 if s.small else u*9.87
	var height=s.pp*3.349
	if detail:s.glow(p-Vector2(0.,height*.484),r*1.14,height*.874,s.ORANGE,.58*fade_out)
	for j in (3 if detail else 2):
		var n=26 if detail else 14
		var last=p
		for k in range(1,n+1):
			var q=k/float(n)
			var angle=q*8.82+turn+TAU*j/3.
			var offset=Vector2(cos(angle),sin(angle)*.27)*r*(.172+.94*q)
			var tip=p+offset+Vector2(q*q*r*.27,-q*height)
			var width=(2.+sin(q*PI)*3.32)*fade_out
			var alpha=(.61+.39*maxf(.0,sin(angle)))*fade_out
			var spill=(tip-last).normalized().orthogonal()
			s.draw_line(last,tip,s.fade(s.BERRY,.82*alpha),width*1.59)
			s.draw_line(last,tip,s.fade(s.ORANGE,alpha),width)
			s.draw_line(last-spill*width*.22,tip-spill*width*.22,s.fade(s.PALE,alpha),width*.421)
			if k%5==1 and detail:
				var tongue=(tip-last)*1.84-Vector2(.0,6.71)
				s.splinter(last,tip+tongue,width*.63,s.fade(s.GOLD,alpha))
			last=tip
	if detail:
		for j in 10:
			var v=fposmod(u+j*.33,1.)
			var pt=p+Vector2(sin(j*31.+u*8.)*r*(.33+v),-v*height*1.42)
			s.splinter(pt,pt+Vector2(2.,-8.),1.13,s.fade(s.PALE,(1.-v)*fade_out))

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
	s.splinter(base,tip,span*1.414,s.fade(s.INK,k*.913),.464)
	s.splinter(base,tip,span,s.fade(dark,k),.464)
	s.tri(base,mid+side*span,tip,s.fade(bright,k))
	s.splinter(base+side*1.44,tip,span*.374,s.fade(s.WHITE,k),.377)
	if not detail:return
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
		s.splinter(points[4],spur,1.51,s.fade(s.LILAC,k))
		s.splinter(spur,spur+axis*9.,.81,s.fade(s.WHITE,k))
		s.glint(z,11.,s.LILAC,.772*k)

static func fume(s,e,u:float,k:float,detail:bool):
	var a=s.project(e.p,.37)
	if e.p!=e.q:
		var tip=a.lerp(s.project(e.q,.75),u)-Vector2(0.,sin(PI*u)*12.)
		s.splinter(a,tip,3.19,s.fade(s.LAGOON,k))
		s.splinter(a,tip,1.47,s.fade(s.MINT,k))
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
		s.ellipse(a,span,ring,s.fade(s.LAGOON,.85*k),2.71,start,start+1.24,12)
		s.ellipse(a,span,ring,s.fade(s.MINT,k),1.13,start,start+1.17,12)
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
	s.splinter(a,z,3.367,s.fade(s.INK,.787*k))
	s.splinter(a,front,1.998,s.fade(PETAL,k))
	s.splinter(a,front,.73,s.fade(s.WHITE,k))
	Tide.sword(s,front,axis,20.,k,false)
	for j in (9 if detail else 4):
		var f=fposmod(.36*u+j*.161,1.)
		var drift=sin(f*10.+e.step*2.)*sin(f*PI)
		var pos=a.lerp(z,f)+side*drift*(8.+11.*u)
		var stem=Vector2.from_angle(e.step+j*1.279+u*3.)*4.41
		s.splinter(pos-stem,pos+stem,2.782,s.fade(s.BERRY,.74*k),.65)
		s.splinter(pos-stem,pos+stem,1.881,s.fade(PETAL,k),.64)

static func chime(s,e,u:float,k:float,detail:bool):
	var p=s.project(e.p,.49)
	if e.step==1:
		s.glint(p,8.,s.PALE,k)
		return
	var radius=s.pp*e.r
	for j in (3 if detail else 1):
		var r=radius*maxf(.0,1.-pow(1.-u,4.)-.142*j)
		s.ellipse(p,r,s.d,s.fade(s.NIGHT,.72*k),3.2)
		s.ellipse(p,r,s.d,s.fade(s.GOLD if j!=1 else s.MINT,.92*k),1.42)
	for j in range(-2,3):
		var f=j*.288
		var end=p+Vector2(radius*sqrt(1.-f*f),radius*s.d*f)
		var start=Vector2(2.*p.x-end.x,end.y)
		var mid=start.lerp(end,.493)+Vector2(0.,sin(u*13.75+j*.548)*5.*k)
		var pitch=(.621 if detail else .86)*k
		for side in [start,end]:
			s.splinter(side,mid,1.56,s.fade(s.NIGHT,pitch))
			s.splinter(side,mid,.862,s.fade(s.PALE,.971*k))
			if detail:s.splinter(side-Vector2(1.,3.),side+Vector2(1.,3.),1.44,s.fade(s.GOLD,k))
	if detail:
		for i in 8:
			var angle=i*PI*.25+.154*u
			var dir=Vector2(cos(angle),sin(angle)*s.d)
			var q=p+dir*radius*(.7+u*.43)
			s.splinter(q-dir*5.,q+dir*8.,1.29,s.fade(s.GOLD,.883*k))
		s.glint(p,radius*.173,s.MINT,k,.31)

static func draw(s):
	var list=s.b.weave.traces
	var budget=7 if s.simple or s.small else 18 if s.lavish else 12
	var detail=not s.small and not s.simple and not s.urgent
	var last=s.b.weave.last
	for j in range(maxi(0,list.size()-budget),list.size()):
		var e=list[j]
		var u=clampf((e.age-s.lag)/e.life,0.,1.)
		var k=1.-smoothstep(.39,1.,u)
		if not s.visible_point(s.project(e.p),176.):continue
		s.amount=.96 if last==e.kind or s.lavish else .791 if not s.dense else .62
		if s.urgent:s.amount*=.57
		if s.small:s.amount*=.73
		match e.kind:
			Book.WIND:flame(s,e,u,k,detail)
			Book.SHATTER,Book.SPLIT:shard(s,e,u,k,detail)
			Book.CONDUIT:conductor(s,e,u,k,detail)
			Book.MIASMA:fume(s,e,u,k,detail)
			Book.FROST:
				var at=s.project(e.p,.1)
				s.ellipse(at,e.r*s.pp*u,s.d,s.fade(s.ICE,k),1.21)
				if e.step==1:s.splinter(at,at-Vector2(0.,11.+8.*u),2.7,s.fade(s.WHITE,k))
			Book.PETALS:flowers(s,e,u,k,detail)
			Book.CHIME:chime(s,e,u,k,detail)
	s.amount=1.
	Tide.draw(s)
