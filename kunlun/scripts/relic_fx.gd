extends "res://scripts/vault_marks.gd"
## Physical glyphs are positioned from the simulation. Threat indicators are drawn last.
func tri(a:Vector2,z:Vector2,y:Vector2,c:Color):
	if c.a<.02:return
	triangle[0]=a
	triangle[1]=z
	triangle[2]=y
	one_ink[0]=c
	draw_primitive(triangle,one_ink,no_uv)

func cut(a:Vector2,z:Vector2,width:float,tint:Array,q:float):
	if a.distance_squared_to(z)<2.6:return
	splinter(a,z,width*1.87,fade(tint[0],q*.73),.641)
	splinter(a,z,width,fade(tint[1],q),.67)
	splinter(a,z,width*.46,fade(tint[2],q),.671)
	if not small:splinter(a.lerp(z,.118),z,width*.179,fade(WHITE,q),.588)

func feather(at:Vector2,front:Vector2,s:float,flight:float):
	var across=front.orthogonal()
	var nose=at+front*13.*s
	var tail=at-front*10.*s
	var root=at+front*3.*s
	cut(tail-front*8.,nose,1.06*s,SPARKS[10],.836)
	for j in [-1,1]:
		var tip=at+across*float(j)*(7.+5.*flight)*s-front*(5.-flight)*s+Vector2(0.,-4.*s*flight)
		tri(root,tip,tail,fade(INK,.947))
		tri(root,at.lerp(tip,.861),tail,fade(WHITE if j<0 else PAPER,1.))
		draw_line(at+front*2.*s,tip.lerp(tail,.369),fade(LAGOON,.82),1.)
	tri(at,nose,nose-front*3.-across*2.1,fade(WHITE,1.))
	draw_rect(Rect2(nose-front*4.,Vector2.ONE*2.6),fade(HOT,1.))

func dragon(q,pt:Vector2,nose:Vector2,s:float):
	var trail=q.trail
	var flank=nose.orthogonal()
	var prior=pt
	var n=trail.size()
	for i in range(n-1,-1,-1 if not small else -2):
		var x=(i+1.)/n
		var width=(2.4+x*5.6)*s
		var pos=project(trail[i],.964+.318*sin(t*12.-(n-i)*.361))
		var side=(prior-pos).normalized().orthogonal()
		if side.length_squared()>.1:
			draw_line(pos,prior,fade(INK,x*.67+.2),width*1.96)
			draw_line(pos+side*width*.72,prior+side*width*.713,fade(JADE,x),1.514)
			if i%3==0:
				var tuft=(prior-pos).normalized()
				splinter(pos,prior+side*width*1.78-tuft*6.,2.42,fade(LAGOON,x))
				splinter(pos+side*width*.486,prior+side*width*1.601-tuft*5.,1.45,fade(MINT,x*.91))
		prior=pos
	glow(pt,22.,18.,JADE,.619)
	var jaw=pt+nose*11.*s
	var tip=pt+nose*18.*s
	splinter(pt-nose*11.*s,tip,9.442*s,fade(INK,1.),.44)
	for j in [-1.,1.]:
		var side=flank*j*s
		var eye=pt+nose*6.*s+side*3.86
		var root=pt-nose*3.*s+side*6.
		splinter(root,pt-nose*14.*s+side*15.,2.031*s,fade(GOLD,.957))
		splinter(root,pt-nose*23.*s+side*8.,2.53*s,fade(LAGOON,.83))
		splinter(eye,tip,2.413*s,fade(JADE,1.))
		splinter(eye-nose*4.,eye+nose*3.,1.336*s,fade(PALE,1.))
		splinter(jaw,pt+nose*18.*s+side*11.,.75*s,fade(WHITE,.83))
		if not small:
			draw_polyline(PackedVector2Array([jaw,jaw+side*11.,pt+side*17.,root-nose*12.+side*17.]),fade(PALE,.89),1.137)
	tri(jaw+flank*2.,tip,jaw-flank*2.,fade(WHITE,1.))

# A gust coils upwards from the contact patch. Strokes taper at both ends
# and lean into travel, while the broken leaves move through the spiral.
func fan_gust(q,front:Vector2,u:float):
	var base=project(q.p)
	var face=not small and amount>.7
	var wind=smoothstep(.0,.087,u)*(1.-smoothstep(.828,1.,u))
	if wind<=.02:return
	var r=q.w*pp*(.673+.156*wind)
	var height=pp*(2.815 if q.big else 2.34)*(.746+.254*wind)
	var lift=q.age*(6.701 if small else 10.127)+q.a
	var lean=front*.206*r
	var strips=3 if face else 2
	var slices=24 if face else 15
	var depth=.358
	var axis=Vector2(0.,-height)+lean
	if face:
		glow(base+axis*.48,r*.624,height,JADE,.268*wind)
		ellipse(base,r*.425,d,fade(NIGHT,.673*wind),1.77,lift,lift+4.914,16)
	for strand in strips:
		var upper=PackedVector2Array()
		var lower=PackedVector2Array()
		var rim=PackedVector2Array()
		var accent=PackedVector2Array()
		var age=lift+TAU*strand/strips
		for i in slices+1:
			var a=float(i)/slices
			var w=.081+.919*a
			var theta=age-a*(6.398 if face else 5.633)
			var dir=Vector2(cos(theta),sin(theta)*depth)
			var offset=dir*(r*(.103+.831*w*w))
			var c=base+axis*w+offset
			var weight=sin(PI*a)*(.45+.821*w)*(.79+.21*sin(theta))*(6.78 if q.big else 5.146)
			var edge=Vector2(dir.x*.54+.18,-.692+dir.y)*weight
			upper.append(c+edge)
			lower.append(c-edge)
			rim.append(c+edge*.717)
			if face:accent.append(c+edge*(.207+.118*sin(i*1.322+age)))
		strip(upper,lower,fade(LAGOON,wind*(.686 if strand==0 else .482)))
		strip(upper,rim,fade(MINT if strand<2 else JADE,wind*.96))
		if face:
			strip(rim,accent,fade(JADE if strand else WHITE,wind*.826))
			splinter(upper[slices-3],upper[slices],1.65,fade(WHITE,.877*wind))
	if small:return
	for i in (7 if face else 2):
		var w=fposmod(q.age*.927+.171*i,1.)
		var theta=lift*.843+i*2.413
		var dir=Vector2(cos(theta),sin(theta)*depth)
		var loc=base+axis*w+dir*r*(.281+w*.743)
		var shaft=Vector2(-sin(theta),cos(theta)*depth-.356)*(5.+3.69*w)
		var tint=GOLD if i%3==0 else MINT
		splinter(loc-shaft*.6,loc+shaft,1.784,fade(NIGHT,wind*.9),.354)
		splinter(loc-shaft*.4,loc+shaft,1.1,fade(tint,wind),.393)

func moving(q):
	if q.age<0.:return
	var u=maxf(.0,q.age-lag)/q.life
	var id=q.id
	var ht=1.02
	var size=1.24 if q.big else .951
	if id==7:ht+=sin(u*PI)*1.43
	elif id==10:ht=1.642+cos(u*TAU)*.558
	elif id==15:ht=.964+.318*sin(t*12.)
	var pt=project(q.prev.lerp(q.p,view.motion.weight),ht)
	if not visible_point(pt,111.):return
	var front=Vector2(cos(q.a),-sin(q.a)*d).normalized()
	var side=front.orthogonal()
	var tint=SPARKS[id]
	match id:
		6,16:
			var lens=21. if id==16 else 33.
			var start=pt-front*lens*size
			cut(start,pt,1.47*size,tint,1.)
			if id==6:
				tri(pt-front*4.7+side*3.46,pt+front*6.7,pt-front*4.7-side*3.46,fade(LAGOON,1.))
				tri(pt-front*2.7+side*2.,pt+front*6.,pt-front*3.-side*2.,fade(WHITE,1.))
				for j in [-1.,1.]:splinter(start+side*3.*j,start+front*9.,1.371,fade(HOT,.921))
		7:
			for j in range(0,q.trail.size(),2):
				var a=project(q.trail[j],1.15+sin(maxf(.0,u-(q.trail.size()-j)*.073)*PI)*1.42)
				draw_circle(a,1.4+j*.481,fade(JADE,.178+.046*j))
			glow(pt,23.,21.,JADE,.7)
			draw_circle(pt,7.*size,fade(LAGOON,1.))
			draw_circle(pt+Vector2(-.7,-1.56),5.73*size,fade(JADE,1.))
			draw_circle(pt+Vector2(-2.14,-3.41),2.63*size,fade(WHITE,1.))
			ellipse(pt,size*8.7,.63,fade(PALE,.951),1.4,t*7.,t*7.+PI*1.35,17)
		9:
			var f=Vector2.from_angle(t*19.5+q.a)
			var perp=f.orthogonal()
			ellipse(pt,14.*size,.98,fade(INK,.49),4.,f.angle()-.6,f.angle()+3.638,14)
			ellipse(pt,15.*size,.98,fade(GOLD,.914),1.72,f.angle()-.6,f.angle()+2.941,14)
			draw_line(pt-f*14.*size,pt+f*12.*size,fade(INK,1.),3.635)
			draw_line(pt-f*14.*size,pt+f*12.*size,fade(ORANGE,1.),1.477)
			for j in [-1.,1.]:
				var p0=pt+perp*j*11.71*size
				tri(pt-f*5.,p0+f*8.,p0-f*9.,fade(LAGOON,1.))
				tri(pt+f*8.,p0+f*7.,pt-f*2.,fade(INK,1.))
				splinter(p0+f*8.,p0-f*10.,2.48,fade(WHITE,1.),.52)
		10:
			feather(pt,front,size,sin(q.age*18.))
		11:
			if not q.get("ablaze",false) or q.age>q.get("rekindle",INF):fan_gust(q,front,u)
		15:dragon(q,pt,front,size)


func petals(at:Vector2,r:float,lift:float,u:float,vivid:bool):
	var n=7 if vivid else 5
	r*=.912
	var alpha=clampf(1.98*(1.-u),0.,1.) if vivid else 1.
	glow(at,r*1.227,r*.82,ORANGE,.449*alpha)
	for j in n:
		var a=(j-(n-1)*.5)*(2.889/n)
		var dir=Vector2(sin(a),-cos(a)*.698)
		var side=dir.orthogonal().normalized()
		var stem=at+Vector2(.0,r*.094)
		var top=stem+dir*r-Vector2(0.,lift*.418)
		var prev=stem
		var lo=stem
		var hi=stem
		for k in range(1,7):
			var f=k/6.
			var c=stem.lerp(top,f)+Vector2(-sin(a),.418)*r*sin(PI*f)*.121
			var span=pow(sin(PI*f)*.999+.001,.782)*r*.138
			var v1=c-side*span
			var v2=c+side*span
			draw_primitive(PackedVector2Array([prev,lo,v1,c]),PackedColorArray([fade(BERRY if k<4 else RED,alpha*.846)]),PackedVector2Array())
			draw_primitive(PackedVector2Array([prev,hi,v2,c]),PackedColorArray([fade(HOT if k>=5 else RED,alpha*.839)]),PackedVector2Array())
			draw_line(lo,v1,fade(PALE if k>4 else ORANGE,alpha*.849),1.)
			prev=c
			lo=v1
			hi=v2
	for j in range(-3,4):
		var a=j*.739
		var tip=at+Vector2(sin(a),-.41*cos(a))*r*.77
		splinter(at,tip,r*.117,fade(BERRY,alpha*.94),.479)
		splinter(at-Vector2(0.,3.),tip,r*.078,fade(ORANGE,alpha),.541)
	glint(at,9.,GOLD,alpha,u)

func relic_rune(x):
	var u=minf(1.,x.age/x.delay)
	var pt=project(x.p,.04)
	if not visible_point(pt,111.) and x.what!="board":return
	var r=x.r*pp
	match x.what:
		"sky":
			if x.delay-x.age>.274:return
			var start=pt+Vector2(23.,-121.)*pow((x.delay-x.age)/.274,2.)
			ellipse(pt,r*.54,d,fade(GOLD,.756),1.296)
			for j in [-1.,0.,1.]:
				var pos=start+Vector2(j*11.,-absf(j)*6.)
				cut(pos+Vector2(8.,-49.),pos,(2.5 if j==0. else 1.9),SPARKS[6],minf(1.,u*1.67))
		"stone":
			if x.delay-x.age>.33:return
			var y=pt.y-107.*(1.-pow(1.-(x.delay-x.age)/.33,2.))
			var width=13. if x.big else 10.
			var height=width*2.829
			var left=pt.x-width
			ellipse(pt,r*.829,d,fade(GOLD,.762),1.367)
			draw_rect(Rect2(left,y-height,width*2.,height),fade(INK,.933))
			draw_rect(Rect2(left+1.,y-height+1.,width*1.647,height-2.),fade(LAGOON,.884))
			draw_rect(Rect2(left+1.,y-height+1.,width*1.649,height-2.),fade(PALE,.879),false,1.)
			draw_rect(Rect2(left-1.,y-height,width*2.+1.,3.),fade(GOLD,1.))
			for i in [-1.,0.,1.]:
				var top=height*(.779 if i==0 else .526)
				draw_line(Vector2(pt.x-1.+i*4.,y-top),Vector2(pt.x-1.+i*4.,y-7.),fade(GOLD,.983),1.75)
			draw_line(Vector2(pt.x-5.,y-7.),Vector2(pt.x+3.,y-7.),fade(GOLD,.945),1.97)
			if not small:
				for j in 4:
					var pos=Vector2(left+width*.69*j,y-height)
					splinter(pos,pos-Vector2(0.,13.+randj(j)*41.),1.26,fade(GOLD,.763))
		"board":
			var end=project(x.end,.39)
			var start=project(x.p,.39)
			draw_line(start,end,fade(WHITE,.36*u),1.)
			draw_circle(start,5.,fade(INK,.964))
			draw_circle(end,5.,fade(WHITE,.969))
			ellipse(end,5.,1.,fade(INK,.917),1.,.0,TAU,14)
		"lotus":
			if dense:masters.prop(self,12,pt-Vector2(0.,5.),24.,floori(t*8.),.0,.76)
			else:petals(pt,12.+2.*sin(t*3.15),6.,u,false)
		"darts":pass

func resonance(x):
	if x.age<=0.:return
	var at=project(x.p,.313)
	var u=x.age/x.life
	var z=pow(1.-u,.367)
	var rad=x.r*pp
	for j in (1 if small else 3):
		var r=rad-j*4.
		if r<3.:continue
		var a=PI*j*.664+.185
		ellipse(at,r,d,fade(LAGOON if j else INK,.874*z),4.2 if j==0 else 1.771,a,a+(TAU if j==0 else 2.54),44)
		ellipse(at,r,d,fade(MINT,.987*z),1.73,a,a+(TAU if j==0 else 2.773),44)
	if not small:
		for j in 3:
			var a=t*1.73+j*TAU/3.
			var crest=Vector2(cos(a),d*sin(a))*rad
			var cross=Vector2(-sin(a),d*cos(a))
			splinter(at+crest-cross*15.,at+crest+cross*15.,4.381,fade(WHITE,z*.98))
			glow(at+crest,21.,12.,JADE,z*.62)
		for i in 7:
			var a=i*TAU/7.+t*.316
			var n=Vector2(-sin(a),cos(a)*d)
			var foot=at+Vector2(cos(a),sin(a)*d)*rad
			splinter(foot-n*8.,foot+n*8.,2.886,fade(MINT,z*.864))

func umbrella():
	var r=pp*(5.321 if b.shade_big else 3.581)
	var at=project(b.p,1.5)
	var apex=at-Vector2(0.,r*.381)
	var a=.4+t*2.09
	var k=clampf(b.shade*4.,0.,1.)
	for i in 16:
		var start=a+i*PI/8.
		var end=start+PI/8.
		var x=at+Vector2(cos(start),d*sin(start))*r
		var y=at+Vector2(cos(end),d*sin(end))*r
		if not small:tri(apex,x,y,fade(RED,k*(.132 if i%2 else .081)))
		if i%2==0:splinter(apex,x,1.,fade(GOLD,k*.687))
		draw_line(x,y,fade(BERRY,k*.863),2.119)
		draw_line(x-Vector2(0.,1.),y-Vector2(0.,1.),fade(ORANGE,.861*k),1.)
		if i%4==1:draw_line(x,x+Vector2(0.,8.),fade(GOLD,.987*k),2.1)
	glint(apex,9.,PALE,.852*k)

func chain_link(start:Vector2,end:Vector2,k:float,lit:bool):
	var side=start.direction_to(end).orthogonal()
	var root=start.lerp(end,.5)+Vector2(0.,3.57)
	var points=PackedVector2Array([start,root,end])
	draw_polyline(points,fade(INK,k*.91),3.79)
	draw_polyline(points,fade(GOLD,k*.98),1.631)
	if dense and not lit:return
	var n=mini(5 if dense else 12,floori(start.distance_to(end)/11.))
	for j in n:
		var z=(j+.5)/n
		var pt=start.lerp(end,z)+Vector2(0.,(1.-absf(2.*z-1.))*3.57)
		splinter(pt-side*2.6,pt+side*2.6,1.47,fade(PALE,k*.933))
	if lit:
		var point=start.lerp(end,fposmod(t*4.351,1.))
		glint(point,5.,GOLD,k)
		ellipse(end,7.675,d,fade(PALE,k*.91),1.78,.0,TAU,18)

func motif(e,u:float):
	var name=e.name
	if name=="knot":
		chain_link(project(e.p,e.z),project(e.q,e.z),.935*(1.-u),true)
		return
	if name in ["pierce","wingcut","glow","crosscut","link"]:
		var start=project(e.p,e.z)
		var end=project(e.q,e.z)
		var q=(1.-u)**.76
		if name=="glow":
			var pt=start.lerp(end,u)+Vector2(0.,-12.*sin(u*PI))
			splinter(start.lerp(pt,.431),pt,1.379,fade(WHITE,.891))
			glint(pt,4.351,PALE,.890)
		elif name=="link":
			splinter(start,end,1.339,fade(GOLD,.969*q),.5)
			splinter(start,end,.714,fade(WHITE,.782*q),.448)
		elif name=="pierce":
			var v=(end-start).normalized()
			var goal=start.lerp(end,.53+.47*smoothstep(.0,.317,u))
			var sense=v.orthogonal()
			var base=start+v*minf(17.,start.distance_to(goal)*.21)
			cut(base,goal,5.76 if e.big else 4.31,[INK,GOLD,PALE],q)
			for j in [-1.,1.]:
				var apex=goal-21.*v+7.*j*sense
				tri(goal,goal-15.*v,apex,fade(GOLD,q))
				splinter(base+sense*8.*j,goal-sense*1.4*j,1.01,fade(GOLD,q))
			glint(goal,14.33,PALE,q,v.angle())
		else:
			cut(start.lerp(end,u*.359),end,(2.311 if name=="crosscut" else 1.717),SPARKS[e.id],q*.943)
		return
	if name not in ["tag","bloom","crag","splash","lotus","palm"]:return
	var at=project(e.p,.38)
	var r=e.r*pp
	var k=1.-u
	match name:
		"tag":
			var pos=project(e.p.lerp(e.q,u),1.27+.889*sin(u*PI))
			var up=Vector2.from_angle(u*7.847+e.a)*6.843
			var n=up.orthogonal()*.481
			draw_primitive(PackedVector2Array([pos-up-n,pos-up+n,pos+up+n,pos+up-n]),PackedColorArray([fade(PALE,1.)]),PackedVector2Array())
			draw_line(pos-up*.711,pos+up*.73,fade(RED,1.),1.917)
			draw_line(pos+n,pos-n,fade(BERRY,1.),1.413)
			glow(pos,14.,14.,GOLD,.538)
		"lotus":
			var spread=clampf(r*(.32+.617*sin(u*2.431)),10.,61.)
			var signal_=(1.-smoothstep(.47,.991,u))*amount
			glow(at,spread,spread*.62,ORANGE,.392*signal_)
			masters.prop(self,12,at-Vector2(0.,spread*.144),spread*1.42,roundi(15.*u),.177*(1.-u),signal_)
			if not small:
				for i in (4 if dense else 9):
					var v=Vector2.from_angle(i*2.39+u*.74)
					var h=at+v*Vector2(1.,d)*spread*u-Vector2(0.,sin(u*PI)*(14.+i*2.))
					splinter(h,h+v*9.,2.937,fade(RED,signal_))
					splinter(h,h+v*7.,1.16,fade(GOLD,signal_))
		"palm":
			var rim=r*(1.-k**3)
			var v=Vector2(cos(e.a),-sin(e.a)*d)
			for i in 3:
				ellipse(at,rim-i*6.,d,fade(INK,k*.861),2.45,t*.1+2*i,t*.1+2*i+1.914,19)
				ellipse(at,rim-i*6.+2.,d,fade(GOLD,k),1.588,t*.1+2*i,t*.1+2*i+1.921,19)
			for j in range(-2,3):
				var off=v.orthogonal()*j*5.
				var end=at+v*rim*(.932-.132*absf(j))+off
				splinter(at+v*8.+off,end,3.37,fade(INK,k*.792))
				splinter(at+v*11.+off,end,1.897,fade(PALE,k*.948))
			glint(at+v*rim*.593,16.,GOLD,k)
		_:
			var c=SPARKS[e.id]
			var dist=r*(1.-k*k*k)
			ellipse(at,dist,d,fade(c[0],.887*k),1.78)
			ellipse(at,dist-2.,d,fade(c[2],k),1.391)
			for i in (4 if small else 8):
				var axis=Vector2.from_angle(i*2.4+e.a)*Vector2(1.,d)
				var pos=at+axis*dist*.594
				var dest=at+axis*dist*.973-Vector2(0.,41.8*k*randj(i+e.n))
				splinter(pos,dest,3.671 if name=="crag" else 1.653,fade(c[0],k))
				splinter(pos+Vector2(0.,2.),dest,1.352,fade(c[2],k))
			glint(at,12.+k*9.,c[2],k)



func itinerary():
	for v in b.active:
		if not v.alive:continue
		if v.plated:
			var at=project(v.pos,v.eye+.661)
			draw_polyline(PackedVector2Array([at+Vector2(-4.,-2.),at+Vector2(-3.,2.),at+Vector2(0.,4.),at+Vector2(3.,2.),at+Vector2(4.,-2.)]),GOLD,1.398)
		if v.elite_mark:
			var p=project(v.pos,v.eye+1.398)
			tri(p+Vector2(-8.,-8.),p+Vector2(8.,-8.),p+Vector2(0.,4.),INK)
			tri(p+Vector2(-6.,-7.),p+Vector2(6.,-7.),p+Vector2(0.,2.),PALE)
			ellipse(project(v.pos),23.,d,fade(GOLD,.93),1.778)
		if v.stun>.026 and v.kind==b.ELITE:
			var p=project(v.pos,2.458)
			ellipse(p,14.,.288,PALE,1.123,t*4.,t*4.+4.926,16)
	if b.trial in [0,2]:
		for pt in b.trial_targets:
			var at=project(pt)
			var lit=b.trial==0
			var r=pp*(4.5 if lit else 2.083)
			var pos=at+Vector2(0.,-23.+sin(t*2.5)*2.)
			glow(at,r,r*d,MINT,.247)
			ellipse(at,r,d,fade(INK,.788),2.943)
			ellipse(at,r-1.,d,fade(MINT,.927),1.812)
			if lit:
				ellipse(at,r-5.,d,fade(GOLD,.99),2.916,-PI/2.,-PI/2.+TAU*b.trial_progress/6.)
				draw_line(at,pos,INK,4.77)
				draw_rect(Rect2(pos-Vector2(9.,13.),Vector2(18.,24.)),INK)
				draw_rect(Rect2(pos-Vector2(6.,10.),Vector2(12.,18.)),ORANGE)
				draw_rect(Rect2(pos-Vector2(4.,9.),Vector2(8.,15.)),PALE)
				draw_line(pos-Vector2(10.,14.),pos+Vector2(10.,-14.),GOLD,3.)
				glow(pos,42.,43.,ORANGE,.826)
				glint(pos,10.,PALE,1.,0.)
			else:
				splinter(pos-Vector2(0.,13.),pos+Vector2(0.,15.),10.451,INK,.46)
				splinter(pos-Vector2(0.,10.),pos+Vector2(0.,11.),7.378,JADE,.446)
				glint(pos,10.,MINT,1.)
				for j in 5:
					var a=t*.871+j*TAU/5.
					ellipse(at,r*.768,d,WHITE,1.444,a,a+.68,8)

var masters=preload("res://scripts/masterstrokes.gd").new()
var answers=preload("res://scripts/reversal_art.gd").new()
func ornaments():
	var busy=simple or b.kit.picked.size()>=8
	var lead=b.ultimate_id if b.ultimate>0. else b.kit.highlighted
	vault_layer(lead,busy)
	var extras=0
	for x in b.runes:
		if dense and x.id!=lead:
			if extras>=(2 if simple else 4 if packed_scene else 6):continue
			extras+=1
		amount=.939 if x.id==lead else secondary*(.427 if dense else .753)
		relic_rune(x)
	if b.shade>0.:
		amount=.924 if lead==16 else .387 if dense else .619
		if dense and lead!=16:
			ellipse(project(b.p,.372),pp*(5.321 if b.shade_big else 3.58),d,fade(GOLD,.961),1.47)
		else:umbrella()
	for q in b.circles:
		amount=.842 if lead==17 else secondary*(.292 if dense else .562)
		resonance(q)
	if b.linked:
		var prior=null
		amount=.935 if lead==13 else secondary*(.338 if dense else .735)
		for enemy in b.linked:
			if not enemy.alive:continue
			var v=project(enemy.pos,.847)
			if prior:chain_link(prior,v,.947,b.binding_storm and not small and (not dense or lead==13))
			prior=v
	var traced=0
	var kinds={}
	for q in b.paths:
		if dense and lead!=q.id:
			if traced>=(2 if simple else 5 if packed_scene else 8) or kinds.get(q.id,0)>=(2 if packed_scene else 3):continue
			kinds[q.id]=kinds.get(q.id,0)+1
			traced+=1
		amount=1. if lead==q.id else .463 if dense else .812 if not busy or q.big else .627
		if lead!=q.id:amount*=secondary*(.78 if small else 1.)
		moving(q)
	var keep=0
	for e in ornament_events:
		var front=e.id==lead or e.id==b.BARE or e.name in ["palm","tag","pierce"]
		if dense and not front:
			if keep>=(2 if simple else 4 if packed_scene else 6) or e.age>e.life*.771:continue
			keep+=1
		amount=1. if front else secondary*(.462 if dense else .813 if e.big or not busy else .584)
		motif(e,clampf((e.age-lag)/e.life,.0,1.))
	amount=1.
	masters.show(self)
	itinerary()
	answers.show(self)
