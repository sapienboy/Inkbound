extends "res://scripts/vault_marks.gd"
## Physical glyphs are positioned from the simulation. Threat indicators are drawn last.
const Flight=preload("res://scripts/relic_flight.gd")
const Dragon=preload("res://scripts/ink_dragon.gd")
const ConstellationInk=preload("res://scripts/constellation_ink.gd")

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

func dragon(q,pt:Vector2,nose:Vector2,s:float):
	Dragon.paint(self,q,pt,nose,s)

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
	match id:
		6,16:Flight.arrow(self,pt,front,size,id==16,false,1.)
		7:Flight.pearl(self,q,pt,size,u)
		9:Flight.axe(self,q,pt,size)
		10:Flight.crane(self,q,pt,front,size)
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
				Flight.arrow(self,pos,Flight.NEEDLE,1.09 if j==0. else .896,false,true,minf(1.,u*1.67))
		"stone":Flight.stele(self,x,pt,r)
		"board":Flight.stones(self,project(x.p,.39),project(x.end,.39),u)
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
	Flight.canopy(self,at,apex,r,a,k)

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
			Flight.cross(self,e,start,end,u)
		return
	if name not in ["bloom","crag","splash","lotus"]:return
	var at=project(e.p,.38)
	var r=e.r*pp
	var k=1.-u
	match name:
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
		"crag","splash":Flight.landing(self,e,at,r,u)
		_:
			var c=SPARKS[e.id]
			var dist=r*(1.-k*k*k)
			ellipse(at,dist,d,fade(c[0],.887*k),1.78)
			ellipse(at,dist-2.,d,fade(c[2],k),1.391)
			for i in (4 if small else 8):
				var axis=Vector2.from_angle(i*2.4+e.a)*Vector2(1.,d)
				var pos=at+axis*dist*.594
				var dest=at+axis*dist*.973-Vector2(0.,41.8*k*randj(i+e.n))
				splinter(pos,dest,1.653,fade(c[0],k))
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
		var front=e.id==lead or e.id==b.BARE or e.name=="pierce"
		if dense and not front:
			if keep>=(2 if simple else 4 if packed_scene else 6) or e.age>e.life*.771:continue
			keep+=1
		amount=1. if front else secondary*(.462 if dense else .813 if e.big or not busy else .584)
		motif(e,clampf((e.age-lag)/e.life,.0,1.))
	amount=1.
	masters.show(self)
	amount=1.
	ConstellationInk.draw(self)
	amount=1.
	itinerary()
	answers.show(self)
