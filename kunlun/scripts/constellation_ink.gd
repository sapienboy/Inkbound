extends RefCounted
## Original reliefs for 42–53. No timers live on this layer. Casts own
## travelling objects and wind-ups, traces own the actual point of impact.
## Coordinates are 640 × 360 brush units. The opening pose uses the
## inventory model. Flight, pounce and impacts use articulated pieces.
const ICONS=[
	preload("res://assets/gear/42.png"),
	preload("res://assets/gear/43.png"),
	preload("res://assets/gear/44.png"),
	preload("res://assets/gear/45.png"),
	preload("res://assets/gear/46.png"),
	preload("res://assets/gear/47.png"),
	preload("res://assets/gear/48.png"),
	preload("res://assets/gear/49.png"),
	preload("res://assets/gear/50.png"),
	preload("res://assets/gear/51.png"),
	preload("res://assets/gear/52.png"),
	preload("res://assets/gear/53.png")]
const PIECES=preload("res://assets/gear/constellation_actors.png")
const Silk=preload("res://scripts/relic_ink_silk.gd")
const WING=1
const CLAW=2
const BEE=3
const TIGER=4
const HEAD=5
const JAW=6
const PAW=7
const HAUNCH=8
const GLASS=9
const PINION=10
const FOAM=11
const HAMMER=12
const BLADE=13
const POST=14
const NEEDLE=15
const SWORD=16
const CUP=17
const SURF=18
const JET=19
const SPRAY=20
const THIGH=21
const HOCK=22
# Logical SVG pixels. The bake uses 1.5x resolution. Some source
# rectangles overlap because the hock and haunch meet on the same seam.
const RECT=[
	Rect2(0,0,208,100),Rect2(208,0,184,112),Rect2(400,0,112,56),Rect2(408,60,96,52),
	Rect2(0,116,204,100),Rect2(208,116,124,100),Rect2(340,126,86,64),Rect2(427,120,82,86),
	Rect2(0,218,144,84),Rect2(148,218,90,44),Rect2(148,266,90,40),Rect2(240,218,134,88),
	Rect2(378,216,132,90),Rect2(0,310,208,78),Rect2(216,310,54,100),Rect2(276,310,142,42),
	Rect2(276,352,142,52),Rect2(418,310,94,92),
	Rect2(0,418,264,114),Rect2(264,418,139,166),Rect2(406,418,106,100),
	Rect2(66,218,78,84),Rect2(0,248,82,52)]
const PIVOT=[
	Vector2(120,46),Vector2(164,100),Vector2(21,21),Vector2(55,25),
	Vector2(107,41),Vector2(59,46),Vector2(16,17),Vector2(18,20),
	Vector2(108,32),Vector2(80,36),Vector2(52,22),Vector2(67,75),
	Vector2(17,45),Vector2(18,46),Vector2(27,92),Vector2(113,21),
	Vector2(105,26),Vector2(47,80),
	Vector2(145,94),Vector2(69,149),Vector2(51,90),
	Vector2(42,32),Vector2(75,17)]
const JADE=Color("2cbbb3")
const COPPER=Color("9e603a")
const WASH=[Color("0d1b27"),Color("145767"),Color("9af8de")]
const WET=[Color("145767"),JADE,Color("fffbe3")]
const PEARL=[Color("0d1b27"),Color("8bdfed"),Color("fffbe3")]
const BRASS=[Color("0d1b27"),Color("f6c860"),Color("fffbe3")]
const AMBER=[COPPER,Color("f6c860"),Color("ffe595")]

static func draw_icon(layer,at:Vector2,id:int,size:float,tint:Color=Color.WHITE):
	var i=id-42
	if i<0 or i>=12 or size<.1 or tint.a<.02:return
	layer.draw_texture_rect(ICONS[i],Rect2(at-Vector2.ONE*size*.5,Vector2.ONE*size),false,tint)

static func piece(f,i:int,pt:Vector2,turn:float,scale:float,k:float,face:float=1.,flip:float=1.):
	if k*f.amount<.046 or scale<.001:return
	var tile:Rect2=RECT[i]
	f.draw_set_transform(pt,turn,Vector2(face,flip))
	f.draw_texture_rect_region(PIECES,Rect2(-PIVOT[i]*scale,tile.size*scale),Rect2(tile.position*1.5,tile.size*1.5),f.fade(Color.WHITE,k))
	f.draw_set_transform(Vector2.ZERO)

static func prop(f,at:Vector2,id:int,size:float,k:float,tilt:float=.0,face:float=1.):
	if k*f.amount<.063:return
	f.draw_set_transform(at,tilt,Vector2(face,1.))
	draw_icon(f,Vector2.ZERO,id,size,f.fade(Color.WHITE,k))
	f.draw_set_transform(Vector2.ZERO)

static func axis(f,a:float)->Vector2:
	return Vector2(cos(a),-sin(a)*f.d).normalized()

static func world(f,a:float,r:float)->Vector2:
	return Vector2(cos(a),-sin(a)*f.d)*r

static func anchor(f,q,h:float)->Vector2:
	return f.project(q.prev.lerp(q.p,f.view.motion.weight),h)

static func room(f,at:Vector2,w:float=.0)->float:
	var d=(at-f.project(f.b.p,1.12))*Vector2(1.,.785)
	return lerpf(.18 if f.ink_tense else .31,1.,smoothstep(8.+w,26.+w,d.length()))

static func line(f,a:Vector2,z:Vector2,w:float,palette:Array,k:float,seed:int=0):
	# Split the dry edge and the metal centre. The held position stays fixed
	# under the pigment even when the camera zooms or time is interpolated.
	if a.distance_squared_to(z)<.25 or k*f.amount<.03:return
	f.brush(a,z,w*1.25,f.fade(palette[0],k*.8),seed,2)
	f.brush(a,z,w,f.fade(palette[1],k),seed,0)
	f.splinter(a,z,maxf(.46,w*.32),f.fade(palette[2],k),.71)

static func embers(f,at:Vector2,ray:Vector2,r:float,u:float,pal:Array,n:int,k:float):
	var rise=1.-(1.-u)*(1.-u)
	for j in n:
		var v=ray.rotated((j%2*2-1)*(.18+j*.226))
		var dist=r*(.45+.3*sin(1.87*j)+.2)*(rise+.08)
		var point=at+v*dist+Vector2.DOWN*(u*u*r*.26)
		var L=r*(.086+.058*cos(3.658*j))*maxf(.37,1.-u)
		f.splinter(point,point+v*L,.72+(j%3)*.24,f.fade(pal[1+j%2],k))

# Positive x is the right-hand side of each engraved object. These
# sockets locate the wick, eye, bead, beak, muzzle or blade, never the
# centre of a generic inventory square. One airborne prop follows the
# hand, an installation rises from a short grounded base at cast origin.
const SOCKET=[
	Vector2(185,74),Vector2(95,333),Vector2(177,106),Vector2(317,159),
	Vector2(306,162),Vector2(211,181),Vector2(180,151),Vector2(216,83),
	Vector2(272,130),Vector2(161,195),Vector2(256,79),Vector2(188,211)]
const SIZE=[40.,45.,41.,44.,47.,31.,39.,39.,42.,41.,33.,43.]

static func summon(f,short:bool):
	var b=f.b
	var id=b.ultimate_id
	var i=id-42
	# A chorus already brings up to 54 independent, moving silhouettes.
	# Do not strobe the inventory props on accelerated or linked casts.
	if b.volley.size()>1 or b.in_volley:return
	if id in [47,52] and b.ultimate_tick>0:return
	var age=clampf(1.64-b.ultimate-f.lag,.0,1.64)
	var lift=smoothstep(.0,.116,age)
	var strike=smoothstep(.116,.206,age)*(1.-smoothstep(.206,.41,age))
	var fall=1.-smoothstep(.178,.536 if id in [42,44,50] else .319,age)
	if id in [47,52]:fall=1.-smoothstep(.087,.134,age)
	if fall<.02 or age<.001:return
	var aim=axis(f,b.primary_angle)
	var side=-1. if aim.x>.0 else 1.
	var hand=-side if id!=43 else side
	var held=id in [43,45,50,52]
	var root=f.project(b.p if held else b.origin,.088)
	var scale=clampf(f.pp/20.,.84,1.079)
	var size=SIZE[i]*scale*(.712 if short else .98)
	var pressure=f.ink_tense or f.urgent
	if pressure and b.ultimate_tick>0:return
	var k=smoothstep(.0,.053,age)*fall*(.539 if pressure else .872 if short else .989)
	var shift=(24.17+size*.291)*(-side if id==45 else side)
	var turn=.0
	var offset=.0
	if not short:
		offset=(1.-lift)*4.479+strike*(1.552 if held else .627)
		turn=side*((1.-lift)*.187-strike*.136)
		if id==43:turn-=.593*side
		if id==45:turn-=.267*side
		if id==44:turn+=.146*side*sin(age*11.)
	var foot=root+Vector2(shift+offset*side,1.321)
	var pt=foot-Vector2(0.,size*.434+(9.6 if held else .0))
	if id==52:
		pt=f.project(b.p,.866)+aim*(17.87+8.61*lift)
		turn=(atan2(aim.y,absf(aim.x))+.926)*hand
		if not short:turn+=.234*side*(1.-lift)
	k*=room(f,pt,3.)
	if k<.08:return
	var socket=pt+((SOCKET[i]/384.-Vector2(.5,.5))*Vector2(hand,1.)).rotated(turn)*size
	var pal=BRASS if i in [0,4,5,9,10,11] else WET if i in [3,6,7,8] else PEARL
	var left=foot+Vector2(side*size*.371,1.152)
	var right=foot-Vector2(side*size*.335,1.152)
	if held:
		var wrist=root+Vector2(11.*(-side if id in [45,52] else side),-19.)
		f.brush(wrist,pt,2.613,f.fade(pal[0],k*.814),i,2)
		if not short:Silk.ribbon(f,wrist,wrist.lerp(pt,.5)+Vector2.DOWN*9.,pt,3.664,pal,k*.834,side)
	else:
		f.brush(left,right,3.394,f.fade(f.INK,.873*k),i,2)
		f.splinter(left,right,1.52,f.fade(pal[1],k*.884),.474)
	if not short:
		var rise=Vector2(side*size*.456,-size*(.491+.32*lift))
		Silk.ribbon(f,right,foot+rise*1.264,pt+rise*.612,4.45,pal,k*.813,side)
		f.glow(socket,13.4,15.1,pal[1],k*(.196+.209*lift))
	prop(f,pt,id,size,k,turn,hand)
	if short:return
	if id==44:
		Silk.arc(f,pt,size*.499,.394,-.791+age*6.77,2.641,2.411,BRASS,.807*k)
	elif id in [42,45,46,49]:
		var plume=socket+Vector2(side*5.,-8.81-8.*lift)
		if id==45:
			piece(f,PINION,plume,turn+side*1.207,.178,k,side)
		elif id==46:
			f.splinter(socket,socket+Vector2(side*11.,-1.714),1.374,f.fade(f.PALE,k),.24)
		else:
			Silk.ribbon(f,socket,socket+Vector2(-side*6.,-7.),plume,3.557,pal,k)
	if b.ultimate_tick>0:f.glint(socket,4.317+6.374*strike,pal[1],k*(1.-smoothstep(.244,.492,age)),turn+.743)

static func draw(f):
	var system=f.b.constellation
	var raising=f.b.ultimate>1.046 and f.b.ultimate_id>=42 and f.b.ultimate_id<54
	if not raising and system.casts.is_empty() and system.traces.is_empty() and system.stars.is_empty():return
	var keep=f.amount
	var danger=f.ink_tense or f.urgent
	var lean=f.small or f.simple or danger
	var crowded=f.packed_scene or system.casts.size()>=13
	var lead=f.b.ultimate_id if f.b.ultimate>0. else f.b.kit.highlighted
	if raising:
		f.amount=1.
		summon(f,lean)
	f.amount=.41 if danger else .57 if crowded else .86
	for star in system.stars:
		var at=f.project(star.p,.067)
		if not f.visible_point(at,14.):continue
		var k=(1.-smoothstep(.76,1.,star.age/star.life))*room(f,at)
		var w=3.55+.64*sin(star.age*6.)
		if not lean:
			f.brush(at-Vector2(5.,-1.),at+Vector2(5.,-1.),2.8,f.fade(f.LAGOON,k),1,2)
			f.glow(at,8.,4.,f.JADE,k*.47)
		f.glint(at,w,f.PALE,k,-1.313)
	# Support traces expire first under pressure. Never evict a live wall,
	# a converging star or the blade the player is currently leading.
	var budget=3 if danger else 5 if lean else 8 if crowded else 16
	for j in system.traces.size():
		var q=system.traces[system.traces.size()-1-j]
		if q.age<.0 or q.age>=q.life:continue
		var front=q.id==lead or q.joint
		if budget<=0 and not front:continue
		if budget< -4:break
		var pos=f.project(q.p,.25)
		if not f.visible_point(pos,102.):continue
		budget-=1
		f.amount=(.91 if front else .53 if crowded or f.dense else .84)*(.58 if danger else .85 if f.simple else 1.)
		var u=clampf((q.age-f.lag)/q.life,.0,1.)
		var k=(1.-u*u)*room(f,pos)
		impact(f,q,u,k,lean or (crowded and not front))
	var surplus=0
	var trim=lean and (system.casts.size()>=9 or (f.packed_scene and system.casts.size()>=6))
	for q in system.casts:
		if q.age<.0 or q.age>=q.life:continue
		var front=q.id==lead or q.joint
		var point=f.project(q.p,.547)
		if not f.visible_point(point,132.) and q.type not in ["dipper","fan","orbit","starnet","tidewall"]:continue
		var short=lean or ((crowded or f.dense) and not front)
		if not front:
			surplus+=1
			if surplus>(8 if lean else 13 if crowded else 21) and q.type in ["bee","lamp","tempered"]:continue
		f.amount=(.991 if front else .52 if crowded else .73 if f.dense else .913)*(.62 if danger else .85 if f.simple else 1.)
		if f.small:f.amount*=.88
		var age=maxf(.0,q.age-f.lag)
		var u=clampf(age/q.life,.0,1.)
		if trim and not front and outline(f,q,u):continue
		match q.type:
			"lamp","dipper","needle","starnet","orbit":sky(f,q,age,u,short)
			"eagle":eagle(f,q,u,short)
			"tiger":tiger(f,q,u,short)
			"bee","hive":hive(f,q,age,u,short)
			"tidewall":wall(f,q,age,u,short)
			"spring":spring(f,q,u,short)
			"fan":fan(f,q,u,short)
			"hammer","guillotine","scatter","tempered":forge(f,q,u,short)
	f.amount=keep

# During incoming attacks, overlapping supporting moves retain a single
# readable silhouette. Never turn a held gate into a fake glowing circle.
static func outline(f,q,u:float)->bool:
	match q.type:
		"tidewall":
			var a=f.project(q.base,.09)
			var z=f.project(q.end,.09)
			f.brush(a,z,2.369,f.fade(f.MINT,.89),1,2)
			for pt in [a,z]:
				piece(f,POST if not q.phase else FOAM,pt,.0,.181 if not q.phase else .131,room(f,pt))
		"lamp","needle","tempered","bee":
			var at=anchor(f,q,.831)
			var dir=axis(f,q.a)
			var k=room(f,at)
			f.brush(at-dir*15.,at,1.79,f.fade(f.PALE if q.type in ["bee","lamp"] else f.ICE,k),0,2)
			if q.type=="lamp":f.glint(at,4.9,f.PALE,k)
			else:piece(f,BEE if q.type=="bee" else NEEDLE if q.type=="needle" else SWORD,at,dir.angle(),.148,k)
		"hive":
			var at=f.project(q.p,1.16)
			prop(f,at,47,18.67,room(f,at))
		"spring":
			var at=f.project(q.p,.056)
			f.brush(at-Vector2(11.,.0),at+Vector2(11.,.0),2.652,f.fade(f.ICE,room(f,at)),0,2)
			f.splinter(at,at+Vector2.UP*(5.+12.*u),1.484,f.fade(f.MINT,room(f,at)))
		"orbit":
			for j in q.points.size():
				var a=q.a+j*TAU/q.points.size()
				var at=f.project(q.points[j],.735)
				var tangent=axis(f,a+PI*.5)*(-1. if q.phase else 1.)
				f.brush(at-tangent*16.,at,1.932,f.fade(f.ICE,room(f,at)),1,0)
				f.draw_circle(at,3.4,f.fade(f.GOLD if q.phase else f.MINT,room(f,at)))
		"dipper":
			for j in q.points.size():
				if j<q.phase-1:continue
				var at=f.project(q.points[j],.104)
				piece(f,CUP,at,.0,.17,room(f,at))
				if j==q.phase:f.glint(at-Vector2(0.,6.),4.58,f.GOLD,room(f,at))
		"scatter":
			var a=f.project(q.base,.866)
			for i in range(0,q.points.size(),2):
				var z=f.project(q.points[i],.765)
				f.brush(a.lerp(z,.21),z,1.557,f.fade(f.PALE,.78*(1.-u)),i,1)
		_:return false
	return true

# 星宿 · individual wicks, a threaded eye, and two counter-rotating armillary tracks.
static func wick(f,spot:Vector2,scale:float,k:float,phase:float,lit:bool,short:bool):
	piece(f,CUP,spot,.0,.218*scale,k)
	if not lit:return
	var flame=spot+Vector2.UP*6.45*scale
	var tip=flame+Vector2(1.77*cos(phase),-12.-sin(phase)*1.67)*scale
	if not short:
		f.glow(flame,13.*scale,18.*scale,f.GOLD,k*.51)
		Silk.ribbon(f,flame+Vector2.RIGHT*3.,flame+Vector2(-5.,-5.)*scale,tip,5.2*scale,AMBER,k)
	f.splinter(flame+Vector2.DOWN,tip,2.4*scale,f.fade(f.PALE,k))
	f.glint(flame-Vector2(0.,3.7)*scale,4.*scale,f.GOLD,k,-1.456)

static func sky(f,q,age:float,u:float,short:bool):
	if q.type=="lamp":
		var at=anchor(f,q,.39+.58*u+.64*sin(u*PI))
		var k=room(f,at)
		var foot=f.project(q.base,.187)
		var start=foot.lerp(at,maxf(.0,u-.55))
		if not short:
			var bend=start.lerp(at,.5)+Vector2(0.,-9.*sin(u*PI))
			Silk.ribbon(f,start,bend,at,4.1,BRASS,k)
			f.glow(at,15.,13.,f.GOLD,.49*k)
		else:line(f,start,at,1.55,BRASS,k)
		f.glint(at,(8.2 if q.big else 6.8)*(1.+.27*sin(PI*u)),f.GOLD,k,-1.082+u*.93)
		if q.big and not short:wick(f,foot,.77,(1.-u)*room(f,foot),age*20.,true,short)
		return
	if q.type=="needle":
		var at=anchor(f,q,.81)
		var k=room(f,at)
		var returning=q.phase==2
		var hold=smoothstep(.2,.286,age)
		var source=f.project(q.points[0] if q.phase else q.base,.74)
		var turn=axis(f,q.a).angle()
		if q.phase==1:
			turn+=hold*axis(f,q.a).angle_to(at.direction_to(source))
		var size=.262 if q.big else .212
		# Tie the thread to the actual eye of the turning needle. Let
		# the silk go slack before the return ends on its chosen star.
		var eye=at-Vector2.from_angle(turn)*(82.*size)
		var normal=source.direction_to(eye).orthogonal()
		var slack=sin(u*PI)*(1.-hold*.94)
		var distance=source.distance_to(eye)
		var depth=minf(28.,distance*.242)*slack
		var bend=source.lerp(eye,.523)+normal*(depth*sin(5.*q.a+2.*age))+Vector2.DOWN*depth*.663
		var rope=WET if returning else PEARL
		if short:
			f.brush(source,eye,1.5,f.fade(f.MINT if returning else f.ICE,k*.7),1,2)
		else:
			Silk.ribbon(f,source,bend,eye,1.84 if not returning else 2.83,rope,.87*k)
			var t=1.-smoothstep(.286,.61,age) if returning else fposmod(age*4.,1.)
			var shuttle=source.lerp(bend,t).lerp(bend.lerp(eye,t),t)
			f.glint(shuttle,2.937,f.MINT,k)
			if distance>27. and not returning:
				var p=source.lerp(bend,.61).lerp(bend.lerp(eye,.61),.61)
				Silk.ribbon(f,p,bend.lerp(eye,.7)+normal*(7.*slack),eye,1.048,BRASS,k*.79)
		if returning:
			var z=f.project(q.end,.85)
			line(f,z.lerp(at,.54),at,2.19 if short else 3.1,WET,k,2)
		piece(f,NEEDLE,at,turn,size,k)
		if not short:
			if q.phase==1:f.glint(eye,6.478,f.PALE,k,turn+.621)
			else:f.glint(at+Vector2.from_angle(turn)*5.,4.2,f.WHITE,k,turn)
		return
	if q.type=="dipper":
		var prev=Vector2.ZERO
		for i in q.points.size():
			var at=f.project(q.points[i],.104)
			var distance=float(i-q.phase)
			var lit=distance<=.0
			var k=room(f,at)*(maxf(.166,1.+distance*.176) if lit else .538)
			if i>0:
				if distance==.0 and not short:
					var spark=prev.lerp(at,fposmod(age*8.547,.988))
					f.glint(spark,4.712,f.PALE,k,-1.248)
				f.brush(prev,at,1.76,f.fade(f.LAGOON,k*.77),i,2)
				f.splinter(prev,at,.731,f.fade(f.PALE if lit else f.ICE,k*.863),.52)
			var scale=.74 if distance>0. else 1.158 if distance==0. else .888
			wick(f,at,scale,k,age*17.+i*3.157,lit,short)
			prev=at
		return
	if q.type=="orbit":
		if q.points.is_empty():return
		var origin=f.project(q.base,.735)
		var turn=-1. if q.phase else 1.
		var k=(.61+.39*smoothstep(.0,.086,u))*(1.-smoothstep(.91,1.,u))
		var pal=BRASS if q.phase else WET
		for i in q.points.size():
			var at=f.project(q.points[i],.735)
			var alpha=k*room(f,at)
			var behind=q.a+TAU*i/q.points.size()
			var radius=minf(q.r,q.points[i].distance_to(q.base))*f.pp
			var sweep=turn*(.61 if short else 1.138)
			Silk.arc(f,origin,radius,f.d,-behind+sweep,-sweep,2.14 if short else 3.74,pal,alpha)
			var tilt=axis(f,behind+turn*PI*.5).angle()
			var s=3.65 if short else 5.61
			f.draw_circle(at,s+.66,f.fade(f.INK,alpha))
			f.draw_circle(at,s,f.fade(COPPER if q.phase else f.LAGOON,alpha))
			if not short:
				f.draw_circle(at-Vector2(.86,.881),s*.753,f.fade(pal[1],alpha))
				f.splinter(at-Vector2(3.37,.351),at+Vector2(.29,-3.641),.81,f.fade(f.WHITE,alpha))
			f.glint(at-Vector2(1.,1.),s+.82,pal[2],alpha,tilt)
			if not short:
				# Tiny tilted brass colures around each moving, solid bead.
				var pole=Vector2.from_angle(tilt-.55+.31*sin(4.13*age+i))
				for j in [-1.,1.]:
					Silk.ribbon(f,at-pole*9.,at+pole.orthogonal()*j*6.,at+pole*9.,1.67,BRASS,alpha)
		return
	# The three lamps move with the triangle. Thread trails remain
	# visible as they converge on the actual point of detonation.
	if q.points.size()<3:return
	var center=f.project(q.p,.327)
	for i in 3:
		var at=f.project(q.points[i],.327)
		var z=f.project(q.points[(i+1)%3],.327)
		var k=room(f,at)
		line(f,at,z,2.25 if short else 3.728,WET,k,i)
		if not short:
			var normal=at.direction_to(z).orthogonal()
			Silk.ribbon(f,at,at.lerp(z,.5)+normal*(12.*sin(PI*u)),z,2.749,BRASS,k)
			f.glint(at.lerp(z,.19+.62*u),4.499,f.PALE,k)
		var dist=at.distance_to(center)
		if not short and u>.287:
			var origin=f.project(q.start[i],.327)
			var trail=origin.lerp(at,.237*u)
			var bend=trail.lerp(at,.5)+trail.direction_to(at).orthogonal()*(11.*u)
			var gain=k*smoothstep(.287,.652,u)
			Silk.ribbon(f,trail,bend,at,3.722,WET,gain*.822)
			f.brush(trail,at,1.743,f.fade(f.GOLD,gain*.681),i,2)
			f.glint(trail,4.184,f.GOLD,gain,-.659)
		if i==0 or dist>9.:
			var opacity=1. if i==0 else smoothstep(9.,23.,dist)
			wick(f,at,.99,k*opacity,age*18.+i,true,short)
	f.glint(center,4.+9.*u*u,f.MINT,room(f,center),u*.7)

# 驭兽 · poses use the live flight path. Kinematics are evaluated from
# elapsed time every frame. A turn or a pause never accumulates an offset.
static func eagle(f,q,u:float,short:bool):
	var direction=axis(f,q.a)
	var face=1. if direction.x>=.0 else -1.
	var foot=anchor(f,q,.028)
	var leg=clampf(q.base.distance_to(q.points[0])/maxf(.001,q.base.distance_to(q.end)),.0,1.) if not q.points.is_empty() else .72
	var release=clampf((sqrt(.3136+1.76*leg)-.56)/.88,.2,.941)
	var grip=1.-smoothstep(.0,.321,absf(u-release))
	var fly=.0 if f.small else .4*sin(u*PI*2.1)
	var s=(.245 if q.big else .235)*(.841 if short else 1.)
	var lift=1.91-.833*grip+.779*(1.-u)+fly if not f.small else 1.38
	var at=anchor(f,q,lift)-direction*(11.4*grip)
	var head=at+direction*17.
	var gap=(head-f.project(f.b.p,1.594))*Vector2(1.,.667)
	var wing_clear=(1.-smoothstep(7.,46.,gap.length()))*(1.-smoothstep(.19,.591,u))
	at+=Vector2.UP*wing_clear*(13.784 if f.small else 29.443)
	var k=room(f,at,6.)*(.59+.41*smoothstep(.0,.125,u))*(1.-smoothstep(.913,1.081,u))
	var pitch=atan2(direction.y,absf(direction.x))*face
	var turn=pitch+face*(.097+.139*grip-.426*smoothstep(release,.999,u))
	var stroke=.317 if f.small else .212+.484*sin(PI*u)-.28*grip
	var shoulder=at+Vector2(13.*face,-3.).rotated(turn)*s
	var root=at+Vector2(19.*face,10.).rotated(turn)*s
	var claw_size=s*(.477+.313*grip)
	var gunmetal=BRASS if q.joint else WASH
	var start=f.project(q.base,2.523)
	if not short:
		f.brush(foot-direction*13.,foot+direction*17.,3.74,f.fade(f.INK,k*.326),3,2)
		var wake=start.lerp(at,maxf(.0,u-.49))
		Silk.ribbon(f,wake,wake.lerp(at,.5)-Vector2.DOWN*12.,at,6.39,gunmetal,.687*k)
		if q.joint:f.glint(shoulder-direction*5.,7.7,f.GOLD,k,pitch)
	for side in [1.,-1.]:
		var upper=side>0.
		var wing_turn=turn+side*face*stroke
		var width=s*(1.144 if upper else .948)
		var spread=Vector2(-136.*face,-86.*side).rotated(wing_turn)*width
		var tip=shoulder+spread
		if not short:
			# Dry flying white just past the long primaries. Stop at
			# the wing itself during the dive, before the claws open.
			var feather=tip-direction*(16.+18.*(1.-grip))
			f.brush(feather,tip,2.344,f.fade(f.ICE,k*.821),1,2)
			f.splinter(tip-direction*22.,tip+direction*6.,.931,f.fade(f.WHITE,k*.758),.81)
		piece(f,WING,shoulder,wing_turn,width,k*(1. if upper else .827),face,side)
	if not short:
		piece(f,CLAW,root,turn+face*(.47-.29*grip),claw_size*.914,k*.887,face)
	piece(f,0,at,turn,s,k,face)
	piece(f,CLAW,root+Vector2(1.46*face,2.49),turn+face*(.198-.307*grip),claw_size,k,face)
	if not short and grip>.377:
		f.glint(at+Vector2(51.*face,-8.).rotated(turn)*s,3.16,f.PALE,k*grip,turn+.286)

static func tail(f,at:Vector2,s:float,face:float,spring:float,k:float,short:bool):
	var curl=sin(spring*PI)
	var end=at+Vector2(-(113.+curl*28.)*face,-31.+57.*curl)*s
	var a=at+Vector2(-71.*face,(-7.+curl*33.))*s
	var z=end+Vector2(-3.*face,-88.+94.*curl)*s
	var upper=PackedVector2Array()
	var lower=PackedVector2Array()
	var core=PackedVector2Array()
	var steps=12 if short else 19
	for i in steps+1:
		var t=float(i)/steps
		var point=at.bezier_interpolate(a,z,end,t)
		var w=at.bezier_derivative(a,z,end,t).normalized().orthogonal()*s*(7.8-4.55*t)
		upper.append(point+w)
		lower.append(point-w)
		core.append(point-w*.61)
	f.strip(upper,lower,f.fade(f.INK,k))
	f.strip(upper,core,f.fade(Color("cf9460"),k*.931))
	if not short:
		for i in [3,7,10,13,16]:
			f.splinter(upper[i],lower[i-1],1.431,f.fade(f.INK,k),.37)
		f.splinter(upper[-3],end+(end-core[-2])*.83,s*5.1,f.fade(f.INK,k))

# The haunch and hock share the same painted seam. Bend the ankle
# independently at the crouch, then open it after the hip launches.
static func hind(f,hip:Vector2,thigh:float,hock:float,s:float,k:float,face:float):
	var joint=hip+Vector2(-33.*face,15.).rotated(thigh)*s
	piece(f,HOCK,joint,hock,s,k,face)
	piece(f,THIGH,hip,thigh,s,k,face)

static func tiger_pose(f,at:Vector2,angle:float,s:float,phase:float,fold:float,roar:float,k:float,short:bool):
	var aim=axis(f,angle)
	var face=1. if aim.x>=.0 else -1.
	var stretch=sin(phase*PI)
	var tilt=atan2(aim.y,absf(aim.x))*.276*face
	var turn=tilt+(.17*fold-.313*sin(phase*TAU)-.077*roar)*face
	var back=at+Vector2(-69.*face,2.).rotated(turn)*s
	var shoulder=at+Vector2((58.+10.*stretch)*face,9.+12.*stretch).rotated(turn)*s
	var nape=at+Vector2(81.*face,-9.-12.*roar).rotated(turn)*s
	var chin_turn=tilt+(.064*fold-.272*roar-.163*stretch)*face
	var jaw=nape+Vector2(-8.*face,14.).rotated(chin_turn)*s*.784
	tail(f,back-Vector2(5.*face,1.),s,face,phase,k,short)
	var rump=-(1.075+.619*fold-1.218*stretch)*face
	var hock=(-.574-.164*fold+.849*stretch)*face
	var reach=(.58+.211*fold-1.183*stretch)*face
	var paw_size=s*(.951+.197*stretch)
	if not short:
		hind(f,back,turn+rump+.41*face,turn+hock+.315*face,s*.939,k*.684,face)
		piece(f,PAW,shoulder+Vector2(2.611*face,-.714),turn+reach-.133*face,paw_size*.967,k*.776,face)
	piece(f,TIGER,at,turn,s,k,face)
	if short:piece(f,HAUNCH,back,turn+rump,s,k,face)
	else:hind(f,back,turn+rump,turn+hock,s,k,face)
	piece(f,PAW,shoulder,turn+reach+.126*stretch*face,paw_size,k,face)
	piece(f,JAW,jaw,chin_turn+face*(.204+.337*roar),s*.684,k,face)
	piece(f,HEAD,nape,chin_turn,s*.784,k,face)
	if not short:
		var eye=nape+Vector2(9.*face,-1.).rotated(chin_turn)*s*.784
		f.splinter(eye-Vector2(face*7.,1.1),eye+Vector2(face*3.,.17),.86,f.fade(f.PALE,k*.82))
		if roar>.0:f.glint(eye,4.63,f.GOLD,roar*k,tilt-.41)
		var cheek=nape+Vector2(10.*face,9.)*s
		for j in 2:
			f.splinter(cheek-Vector2(14.*face,1.3-j*4.),cheek+Vector2(2.*face,.0),.534,f.fade(f.PALE,k*.847),.887)

static func tiger(f,q,u:float,short:bool):
	var moving=q.phase==1
	var load=smoothstep(.0,.45,u)*(1.-smoothstep(.41,.57,u))
	var phase=clampf((u-.5)*2.,.0,1.) if moving else .0
	var stream=sin(PI*phase)
	var dir=axis(f,q.a)
	var pos=anchor(f,q,.043)
	var scale=(.276 if q.big else .244)*(.81 if short else 1.)
	var height=scale*(63.-13.*load+(11. if f.small else 53.)*stream)
	var at=pos-Vector2.DOWN*height-dir*(6.*load+7.*stream)
	var actor=f.project(f.b.p,1.5)
	var face=1. if dir.x>.0 else -1.
	var jaw=at+Vector2(face*22.,.0)
	# Project the crouch clear of the foreground mask, then ease
	# this offset to zero before the landing and the actual roar.
	var clear=1.-smoothstep(6.,31.,((jaw-actor)*Vector2(1.,.451)).length())
	var torso=1.-smoothstep(5.,32.,((at-actor)*Vector2(1.,.601)).length())
	var up=-1. if pos.y<=actor.y+15. else 1.
	var bank=clampf((pos.x-actor.x)/9.+face,-1.,1.)
	var settle=Vector2(bank*33.,up*13.)*maxf(clear,torso*.896)*(1.-smoothstep(.0,.719,phase))
	at+=settle
	pos+=settle
	var k=room(f,at,6.)*(.261+.689*smoothstep(.0,.14,u))
	f.brush(pos-Vector2(21.,.0),pos+Vector2(24.,.0),4.63,f.fade(f.INK,k*.408),0,2)
	if moving:
		var a=f.project(q.base,.508)
		var z=at-dir*12.
		if not short:
			var heel=at-Vector2(15.*face,-3.)
			Silk.ribbon(f,heel-Vector2(41.*face,6.88),heel-Vector2(18.*face,-13.3),heel,4.99,BRASS,k*.626,face)
			f.brush(heel-Vector2(35.*face,-6.),heel+Vector2(5.*face,2.),3.427,f.fade(f.GOLD,k*.48),2,2)
		Silk.ribbon(f,a,a.lerp(z,.55)+Vector2.UP*20.,z,5.331,BRASS,k*.773)
		if not short:
			f.brush(z-dir*36.,z,4.2,f.fade(f.GOLD,k*.763),2,2)
			f.brush(z-dir*42.+Vector2.DOWN*4.,z+Vector2.DOWN*4.,1.7,f.fade(f.PALE,k*.782),0,1)
	elif not short and not f.small:
		# Compressed rear limbs. Three flecks draw inward before launch.
		for j in 3:
			var end=at-dir*(14.+j*4.)+Vector2(0.,j*3.67)
			f.splinter(end-dir*(4.+load*(16.+5.*j)),end,.61+j*.334,f.fade(f.GOLD,k*load),.84)
	tiger_pose(f,at,q.a,scale,phase,load,.0,k,short)

static func hive(f,q,age:float,u:float,short:bool):
	if q.type=="hive":
		var at=f.project(q.p,1.204)
		var k=room(f,at)*(.43+.57*smoothstep(.0,.12,u))
		var cell=q.phase%6
		var v=Vector2.from_angle(.392+cell*TAU/6.)
		var beat=sin(age*TAU/.145) if not f.small else .0
		var w=(24.3 if q.big else 20.3)+1.27*beat
		if not short:
			var at_base=f.project(q.p,.066)
			f.brush(at_base-Vector2(9.,1.),at_base+Vector2(12.,.0),3.21,f.fade(f.INK,k*.45),1,2)
			f.brush(at_base,at,2.35,f.fade(f.GOLD,k*.62),1,0)
			f.glow(at,w*.761,w*.65,f.GOLD,k*.461)
		prop(f,at,47,w,k,.056*beat)
		f.glint(at+v*w*.236,3.87+1.17*beat,f.PALE,k,.817)
		return
	var dir=axis(f,q.a)
	var at=anchor(f,q,1.19+.216*sin(PI*u))
	var k=room(f,at)
	var face=1. if dir.x>=.0 else -1.
	var turn=atan2(dir.y,absf(dir.x))*face
	var s=.182 if q.big else .157
	if short:s*=.835
	var tail_pt=f.project(q.base,1.17).lerp(at,maxf(.0,u-.483))
	var bend=tail_pt.lerp(at,.5)+dir.orthogonal()*(8.47 if q.phase else -5.12)
	if short:f.brush(tail_pt,at,1.5,f.fade(f.GOLD,k),3,2)
	else:Silk.ribbon(f,tail_pt,bend,at,3.28 if q.phase else 2.14,WET if q.phase else BRASS,k*.916)
	var flap=.661*sin(age*47.4) if not f.small else .104
	piece(f,GLASS,at,turn+face*(.686+flap),s*.928,k,face)
	piece(f,BEE,at,turn,s,k,face)
	piece(f,GLASS,at,turn+face*(.247+.417*flap),s*.678,k,face,-1.)
	if q.phase:f.glint(at+dir*4.,4.59,f.MINT,k,turn+.52)

# 沧溟 · the sluice stops feathers. Its low centre stays open to the player.
# An early counter can launch one of the four fronts before the others.
static func wall(f,q,age:float,u:float,short:bool):
	var left=f.project(q.base,.056)
	var right=f.project(q.end,.056)
	var direction=axis(f,q.a)
	var step=smoothstep(.0,.157,age)
	var closing=q.phase==1
	var takeoff=clampf((age-q.hold)/maxf(.001,q.life-q.hold),.0,1.)
	var k=(.48+.52*step)*(1.-smoothstep(.907,1.06,u))
	var wave=sin(PI*takeoff)
	var n=11 if short else 26
	var crest=PackedVector2Array()
	var hem=PackedVector2Array()
	var froth=PackedVector2Array()
	var low=PackedVector2Array()
	var clock=.0 if f.small else age
	var h=(8.27*step+13.17*wave)*(.71 if short else 1.)
	for i in n+1:
		var t=float(i)/n
		var lip=left.lerp(right,t)
		var gap=room(f,lip,1.)
		var m=sin(t*PI)
		var swell=pow(.5+.5*sin(t*17.76-clock*6.421+q.a),2.)
		var swirl=sin(t*21.27-clock*8.41+q.a)+.38*cos(t*47.+clock*6.)
		var base=lip-direction*(1.42*sin(23.*t+clock*7.)+3.*wave)*m
		var back=base+Vector2.UP*h*(.627+.761*swell-.361*m+.222*swirl)*gap
		back+=Vector2(direction.x*6.4,-2.)*(step*swell)
		if closing:back+=direction*wave*7.
		crest.append(back)
		hem.append(base)
		froth.append(back.lerp(base,.161+.052*swirl))
		low.append(lip-direction*(3.+12.*wave+2.*swirl)*gap)
	if left.distance_squared_to(right)>5.:
		f.strip(crest,hem,f.fade(f.LAGOON,k*.419))
		f.ribbon(crest,hem,f.fade(f.JADE,k*.679),1,2)
		f.ribbon(crest,froth,f.fade(f.WHITE,k*.617),2,1)
		f.ribbon(hem,low,f.fade(f.ICE,k*.611),3,0)
	var sign_=1. if direction.x>=.0 else -1.
	if not closing:
		for pt in [left,right]:
			var alpha=k*room(f,pt,1.)
			var scale=(.152 if short else .2)*(.71+.29*step)
			f.brush(pt-Vector2(8.8,-1.),pt+Vector2(10.1,.0),2.821,f.fade(f.INK,alpha*.713),0,2)
			piece(f,POST,pt,.0,scale,alpha)
			if not short:
				piece(f,FOAM,pt+Vector2(1.,.0),.0,.093,alpha*.716,sign_)
				f.glint(pt+Vector2.UP*scale*69.,2.686,f.PALE,alpha*.821,.617)
		if not short:
			for i in 2:
				var t=(.182 if i==0 else .787)+.044*sin(4.61*clock+q.a+i*2.478)
				var pos=left.lerp(right,t)
				var bright=.723+.141*sin(4.32*clock+i+q.a)
				piece(f,SURF,pos,-.021*direction.x,.192*bright,k*room(f,pos)*bright,sign_ if i else -sign_)
	else:
		var count=2 if short else 3
		for i in count:
			var t=(.473+i+.063*sin(3.42*i+u*11.))/count
			var pt=left.lerp(right,t)
			var width=(.11+.19*wave)*(.756 if short else 1.)
			piece(f,SURF,pt,direction.y*.174,width,k*room(f,pt),sign_)
			if not short:
				f.brush(pt-direction*(8.+33.*wave),pt,4.264,f.fade(f.ICE,k*.617),i,2)

static func spring(f,q,u:float,short:bool):
	var at=f.project(q.p,.106)
	var r=f.pp*q.r
	var k=(.59+.41*u)*room(f,at)
	var swell=pow(u,2.3)
	var side=1. if sin(q.p.x+q.p.y*1.33)>=.0 else -1.
	f.brush(at-Vector2(.364*r,1.32),at+Vector2(.364*r,3.2),4.89,f.fade(f.LAGOON,k*.65),2,2)
	piece(f,SPRAY,at,.042*sin(q.a),.097+.142*swell,k,side)
	if not short:
		for j in 3:
			var a=q.a+j*TAU/3.
			var start=at+world(f,a,r*.556)
			var bend=at+world(f,a-.842,r*.326)
			var end=at+world(f,a-1.47,r*.132)
			Silk.ribbon(f,start,bend,end,2.476,WET,k*.721)
	f.glint(at,3.11+3.821*swell,f.ICE,k,.679)

static func shaft(f,q,u:float,k:float,short:bool):
	var at=f.project(q.p,.048)
	var r=q.r*f.pp
	var rise=1.-pow(1.-u,5.1)
	var seed=sin(q.p.x*4.409+q.p.y*1.12)
	var spread=clampf(r/54.,.816,1.113)
	var h=(.152+.327*rise)*spread*(1.-.387*u*u)
	var top=at-Vector2(.0,136.*h)
	var swell=(1.-pow(1.-u,2.2))*r
	var sign_=1. if seed>.0 else -1.
	var tilt=seed*(.121+.116*u)
	f.brush(at-Vector2(.5*swell,1.49),at+Vector2(.636*swell,1.21),4.866,f.fade(f.LAGOON,k*.62),2,2)
	if not short:
		piece(f,JET,at+Vector2(3.*sign_,.0),-.292*sign_,h*.646,k*.637,-sign_)
		f.glow(at.lerp(top,.428),25.,24.,f.JADE,k*.47)
	piece(f,JET,at,tilt,h,k,sign_)
	for side in [-1.,1.]:
		var base=at+Vector2(swell*side*.434,3.8)
		piece(f,SPRAY,base,.473*side,h*(.662+.132*side*seed),k,side)
		if short:continue
		var tip=at+Vector2(swell*side*.931,.528)
		Silk.ribbon(f,at,at.lerp(tip,.453)+Vector2.DOWN*(8.+seed*2.),tip,3.74,WET,k*.78,side)
		for j in 4:
			var t=swell*(j+1)*.208
			var bead=top+Vector2(side*t,(-6.+u*u*(12.+j*9.81))*(j+1)*.48+seed*3.)
			f.splinter(bead-Vector2(side*1.413,u*5.28),bead+Vector2(side*1.62,j),1.709-j*.248,f.fade(f.ICE,k),.74)
			if j==1:f.glint(bead,3.46,f.MINT,k,.658)

static func fan(f,q,u:float,short:bool):
	# Each billow travels on the arc actually tested by combat. Its high
	# side throws a secondary white peak. A blocked ray breaks the brush.
	var origin=f.project(q.base,.098)
	var r=f.pp*q.r
	if r<1.:return
	var current=1. if not q.phase else -1.
	var k=(.32+.68*smoothstep(8.,45.,r))*(1.-smoothstep(.941,1.031,u))
	var n=12 if short else 32 if q.big else 26
	var edge=PackedVector2Array()
	var ink=PackedVector2Array()
	var froth=PackedVector2Array()
	var wake=PackedVector2Array()
	var z=f.b.world.terrain(q.base)+.992
	var flow=smoothstep(3.,46.,r)
	var clock=.0 if f.small else u
	var open=true
	for i in n+1:
		var t=float(i)/n
		var a=q.a+(2.*t-1.)*q.width
		var aim=q.base+Vector2.from_angle(a)*q.r
		if i%2==0:open=f.b.world.cast(q.base,aim,.067,z)>=.999
		if open:
			var pt=f.project(aim,.098)
			var normal=origin.direction_to(pt)*current
			var tangent=normal.orthogonal()
			var phase=t*28.72+q.a-clock*3.917
			var pulse=pow(.5+.5*sin(phase),1.493)
			var foam=cos(phase*1.871+clock*5.429)
			var taper=smoothstep(.0,.073,t)*(1.-smoothstep(.927,1.,t))
			var w=(2.042+7.84*pulse+1.194*foam)*flow*room(f,pt)*taper
			var sweep=normal*w
			var bank=pt+sweep*.22+tangent*(w*.159)+Vector2.UP*absf(w)*.273
			edge.append(bank)
			froth.append(bank-sweep*(.238+.077*foam))
			ink.append(pt-sweep*1.264)
			wake.append(pt-sweep*1.721-normal*(5.428+3.72*foam)*flow*taper)
			var previous=sin(phase-28.72/n)
			var after=sin(phase+28.72/n)
			if r>21. and pulse>.317 and sin(phase)>=maxf(previous,after) and taper>.48:
				var height=(.161+.129*sin(t*PI))*(.842+.278*sin(phase*.331))*flow
				var face=-1. if normal.x<.0 else 1.
				var roll=normal.y*.381*face
				var alpha=k*room(f,pt)*(.69+.24*absf(foam))
				piece(f,FOAM if short else SURF,pt-normal*2.843,roll,height,alpha,face)
				if not short:
					var spray=pt+tangent*12.+normal*7.637
					piece(f,SPRAY,spray,roll+.321*face,height*.468,alpha*.839,face)
					f.splinter(spray-tangent*12.,spray,1.42,f.fade(f.WHITE,alpha),.778)
		if not open or i==n:
			if edge.size()>1:
				f.strip(edge,ink,f.fade(f.LAGOON,k*.521))
				f.ribbon(ink,wake,f.fade(f.ICE,k*.58),3,2)
				f.ribbon(edge,ink,f.fade(f.JADE if q.phase else f.ICE,k*.88),q.phase,2)
				f.ribbon(edge,froth,f.fade(f.WHITE,k*.86),2,1)
			edge.clear()
			froth.clear()
			ink.clear()
			wake.clear()

# 锻兵 · the knife falls diagonally. The hammer swings into the same
# target from the other side in a joint attack. The shot uses hit endpoints.
static func tool(f,at:Vector2,a:float,axe:bool,step:float,s:float,k:float,short:bool,joint:bool=false):
	var dir=axis(f,a)
	var face=1. if dir.x>.0 else -1.
	if joint and not axe:face=-1.
	var pitch=atan2(dir.y,absf(dir.x))*.224*face
	var drag=sin(PI*smoothstep(.0,.58,step))
	var drop=pow(smoothstep(.268,1.,step),2.)
	if axe:
		# Each heavy blade follows the same line of fall. No circular
		# pivot or attachment to the floor until it actually strikes.
		var turn=-.563-.337*(1.-drop)-drag*.117
		var lift=Vector2(27.+4.*cos(a),maxf(-44.-6.*sin(a),minf(-12.,119.-at.y)))*(1.-drop)
		var edge=at+lift
		var heel=edge-Vector2(89.,63.).rotated(turn)*s
		var glimmer=step*(1.-step)*4.
		if not short:
			var margin=Vector2(-.638,.77)
			var grain=Vector2.from_angle(turn)
			for i in 3:
				var swerve=grain*(i-1.)*14.672
				var p=edge+swerve-margin*(5.+2.54*i)
				f.brush(p-margin*(9.+29.*step),p,2.847+.454*i,f.fade(f.ICE,k*glimmer*.652),i,2)
			var upper=edge+Vector2(22.,-31.)
			var shave=edge+grain*(13.21+7.*drop)
			Silk.ribbon(f,upper,edge-grain*27.433+margin*8.623,shave,11.4*step,PEARL,k*.762)
		piece(f,BLADE,heel,turn,s,k*.899)
		if not short:
			var eye=edge+Vector2.from_angle(turn)*(-12.728+23.193*step)
			f.glint(eye,6.3*glimmer,f.ICE,k*.958,turn)
		return
	var angle=pitch-face*(1.-drop)*(1.112+.213*drag)
	var point=Vector2(77.*face,37.)
	var origin=at-point.rotated(pitch)*s
	if joint:origin+=Vector2(19.492,-6.735)*(1.-drop)
	var upper=origin+point.rotated(angle)*s
	if not short:
		# A short afterimage only follows the broad hammerhead.
		var contour=Vector2(91.*face,39.).rotated(angle)*s
		var old=contour.rotated(-face*(.148+drop*.875))
		Silk.ribbon(f,origin+old,origin+old.lerp(contour,.5)*1.28,origin+contour,7.413,BRASS,k*.872,face)
		f.brush(upper-Vector2(9.*face,23.+12.*drop),upper,3.481,f.fade(f.GOLD,k*(.486+.31*drop)),1,2)
		f.glow(upper,9.,6.,f.GOLD,k*.636)
	piece(f,HAMMER,origin,angle,s,k*.971,face)
	if not short:f.glint(upper,4.386+3.141*drag,f.PALE,k*.893,angle)

static func forge(f,q,u:float,short:bool):
	if q.type in ["hammer","guillotine"]:
		var at=anchor(f,q,.254)
		var heavy=q.type=="guillotine"
		var rise=smoothstep(.0,.229,u)
		var s=(.381 if heavy else .361)*(.773 if short else 1.)*(1.117 if q.big else .945)
		var k=(.394+.606*rise)*room(f,at,3.)
		tool(f,at,q.a,heavy,u,s,k,short,q.joint)
		return
	if q.type=="tempered":
		var pt=anchor(f,q,1.)
		var foot=f.project(q.base,.951)
		var k=room(f,pt)
		line(f,foot.lerp(pt,.274),pt,3.552,BRASS,k,2)
		piece(f,SWORD,pt,axis(f,q.a).angle(),.246 if q.big else .203,k)
		return
	var dir=axis(f,q.a)
	var face=1. if dir.x>.0 else -1.
	var origin=f.project(q.base,.866)
	var offset=26.48-4.29*sin(PI*u)
	var kick=origin+dir*offset
	var k=(1.-u*u)*(.827+.173*smoothstep(.0,.042,u))
	var bore=kick+dir*11.682
	for j in q.points.size():
		var hit=f.project(q.points[j],.765)
		var ray=origin.direction_to(hit)
		var total=origin.distance_to(hit)
		var start=origin+ray*minf(total*.57,offset+6.84)
		var s=1.286+.44*cos(3.52*j)
		if q.big and q.phase==2 and j==(q.points.size()>>1):s*=1.834
		var alpha=k*room(f,start.lerp(hit,.581))
		if short:
			f.brush(start,hit,s,f.fade(f.PALE,alpha),j,1)
		else:
			var head=start.lerp(hit,.841+.159*smoothstep(.0,.286,u))
			var travel=.197+.53*u+.09*cos(j*3.788)
			var core=start.lerp(head,travel)
			var end=core.lerp(head,.374+.223*sin(2.174*j))
			f.brush(start,head,s*1.294,f.fade(COPPER,alpha*.381),j,2)
			f.brush(start,core,s*2.407,f.fade(f.GOLD,alpha*.716),j,2)
			f.splinter(core-ray*11.,end,.789,f.fade(f.WHITE,alpha),.812)
			f.brush(end,head,s*1.779,f.fade(f.PALE,alpha*.867),j,1)
			f.splinter(head-ray*9.07,head+ray,s*1.3,f.fade(f.WHITE,alpha),.786)
			if total<217.:
				f.glint(hit,3.669,f.GOLD,alpha,ray.angle())
				embers(f,hit,ray,27.,u,BRASS,3,alpha)
	if not short:
		var twist=(atan2(dir.y,absf(dir.x))+.926-.129*sin(PI*u))*face
		prop(f,kick,52,34.6,(1.-smoothstep(.72,1.,u))*room(f,kick),twist,face)
		f.brush(bore-dir*12.,bore+dir*37.,9.87,f.fade(f.GOLD,k*.861),3,2)
		f.brush(bore,bore+dir*21.,4.867,f.fade(f.WHITE,k),0,1)
		embers(f,bore,dir,34.,u,BRASS,6,k)
		f.glow(bore,19.8,14.7,f.GOLD,k*.684)
	f.glint(bore,13.282 if q.big else 10.429,f.PALE,k*room(f,bore),dir.angle())

# 命中 · the solver supplies each contact point, kill mark, intercepted
# feather, terminal blade path and the radius of a redirected sting.
static func echo(f,q,u:float,k:float,short:bool):
	var a=f.project(q.base,.78)
	var z=f.project(q.end,.78)
	var dir=a.direction_to(z)
	if dir==Vector2.ZERO:return
	var wake=a.lerp(z,u*.587)
	match q.type:
		"thread":
			var pal=WET if q.phase else PEARL
			Silk.ribbon(f,wake,wake.lerp(z,.5)-dir.orthogonal()*u*12.,z,1.974*(1.-u),pal,k)
		"stoop":
			for s in [-1.,1.]:
				var tip=z+dir.orthogonal()*s*9.2
				Silk.ribbon(f,wake,wake.lerp(tip,.5)+dir.orthogonal()*s*13.,tip,2.1,PEARL,k,s)
				if not short:
					var pos=tip-dir*21.+Vector2(4.*s,19.*u)
					piece(f,PINION,pos,dir.angle()+s*u*1.783,.209,k)
		"surge":
			a=f.project(q.base,.104)
			z=f.project(q.end,.104)
			Silk.ribbon(f,a,a.lerp(z,.5)-dir.orthogonal()*u*21.,z,6.86,WASH,k)
			if not short:
				for i in 3:
					var at=a.lerp(z,.15+.35*i)-dir.orthogonal()*u*12.
					piece(f,FOAM,at,.0,.187*(1.-.467*u),k,1. if i%2 else -1.)
		"temper":
			var edge=dir.orthogonal()
			Silk.ribbon(f,wake,wake.lerp(z,.5)+edge*5.,z,4.135*(1.-u),BRASS,k)
			f.splinter(z-edge*13.,z+edge*19.,1.897,f.fade(f.WHITE,k),.42)
			if not short:embers(f,z,dir,32.,u,BRASS,6,k)

static func impact(f,q,u:float,k:float,short:bool):
	if q.type in ["thread","stoop","surge","temper"]:
		echo(f,q,u,k,short)
		return
	var dir=axis(f,q.a)
	var at=f.project(q.p,.385)
	var r=f.pp*q.r
	var wave=1.-pow(1.-u,3.)
	var surge=r*(.24+.76*wave)
	match q.type:
		"star","spark","nova","close":
			var burst=q.type=="nova"
			var closing=q.type=="close"
			var star=q.type=="star" or burst
			var pal=BRASS if star else WET
			var y=at-Vector2(0.,4.74)
			f.glint(y,minf(19.,r*.611)*(1.-u*.482),pal[1],k,.937+q.phase*.377+u*.312)
			if closing:
				for i in 3:
					var a=q.a+i*TAU/3.
					var edge=at+world(f,a,surge)
					Silk.ribbon(f,edge,at+world(f,a+.97,surge),at,5.61*(1.-u),WET,k)
				return
			if not short or burst:
				var spokes=7 if burst else 4 if star else 2
				var alpha=k*(1.-.327*u)
				for i in spokes:
					var a=q.a+.274+TAU*i/spokes
					var tip=at+world(f,a,surge)
					var base=at+world(f,a,surge*(.23+.48*u))
					f.brush(base,tip,2.518,f.fade(pal[1],alpha),i,2)
					f.splinter(base,tip,1.132,f.fade(pal[2],alpha),.517)
					if burst and not short:
						piece(f,NEEDLE,tip,axis(f,a).angle(),.16,k)
						f.glint(tip,6.811,pal[1],alpha,a)
			if not short and star:
				var spot=at-Vector2(0.,1.)
				Silk.ribbon(f,spot+Vector2(0.,12.),spot+Vector2(-7.,-6.),spot-Vector2(0.,surge*.77),3.82,BRASS,k)
		"feather":
			var count=3 if short else 6
			for i in count:
				var a=q.a+TAU*i/count
				var tip=at+world(f,a,surge)
				piece(f,PINION,tip,axis(f,a).angle()+u*.86,.228,k)
				if short:continue
				Silk.ribbon(f,at.lerp(tip,.25),at.lerp(tip,.61)+world(f,a+.887,8.),tip,2.719,PEARL,k)
			f.glint(at,8.851,f.ICE,k,q.a)
		"roar":
			var foot=f.project(q.p,.043)
			var s=(.276 if q.big else .244)*(.81 if short else 1.)
			var base=foot-Vector2(0.,63.*s)+dir*(1.352*wave)
			var shout=sin(PI*(.169+.774*u))
			if u<.782:
				var end=.782
				for next in f.b.constellation.casts:
					if next.type=="tiger" and next.age>.0 and next.p.distance_squared_to(q.p)<9.:
						end=.448
						break
				tiger_pose(f,base,q.a,s,1.,.0,shout,.788*k*(1.-smoothstep(.0,end,u)),short)
			var face=1. if dir.x>=.0 else -1.
			var maw=base+Vector2(face*111.,-6.)*s
			f.glint(maw,7.873*shout,f.GOLD,k,dir.angle())
			for j in (2 if short else 4):
				var a=q.a+TAU*j/(2. if short else 4.)
				var tip=at+world(f,a,surge)
				var left=at+world(f,a-.699,surge*.733)
				var right=at+world(f,a+.821,surge*.713)
				Silk.ribbon(f,left,at.lerp(tip,1.371),right,5.839*(1.-u*.682),BRASS,k)
				if not short:
					var space=world(f,a,11.232)
					f.splinter(tip-space,tip+space,1.828,f.fade(f.PALE,k),.727)
			if not short:embers(f,maw,dir,r*.687,u,BRASS,9,k)
		"sting":
			var side=dir.orthogonal()
			var color=f.MINT if q.phase else f.PALE
			f.splinter(at-dir*5.,at+dir*(5.+11.*wave),1.683,f.fade(color,k))
			f.splinter(at-side*6.,at+side*6.,1.168,f.fade(f.WHITE,k),.482)
			if q.phase and q.r>1.:
				for j in 3:
					var tip=at+world(f,q.a+TAU*j/3.,surge)
					f.splinter(at.lerp(tip,.18),tip,1.509,f.fade(f.MINT,k),.71)
			if not short:embers(f,at,dir,21.,u,WET if q.phase else BRASS,4,k)
		"breakwater":
			var side=dir.orthogonal()
			f.glint(at,10.142,f.ICE,k,dir.angle())
			for i in [-1.,1.]:
				var edge=at+side*i*(5.+surge*.58)
				Silk.ribbon(f,at,at.lerp(edge,.5)-Vector2(0.,14.),edge,4.74,WET,k,i)
				if not short:
					piece(f,PINION,edge+Vector2(0.,u*9.),dir.angle()+i*(.677+u),.189,k)
		"geyser":shaft(f,q,u,k,short)
		"cleave","strike":
			var kill=q.type=="cleave" and q.phase
			var axe=q.type=="cleave"
			var point=f.project(q.p,.254)
			var s=(.381 if axe else .361)*(.773 if short else 1.)*(1.117 if q.big else .945)
			if u<.493:tool(f,point,q.a,axe,1.,s,k*(1.-smoothstep(.18,.49,u)),true,q.joint)
			var split=dir if not axe else Vector2(.608,-.794)
			var reach=minf(56.,r*.86)
			line(f,point-split*reach*.43,point+split*reach,4.872 if kill else 3.113,PEARL if axe else BRASS,k)
			if axe and not short:
				var high=point+split*reach*1.17
				var low=point-split*reach*.637
				Silk.ribbon(f,high,point+Vector2(-23.,-5.)*wave,low,9.15*(1.-u),PEARL,k)
				f.brush(high+Vector2(7.,4.),low,4.747,f.fade(f.ICE,k*.857),2,2)
			f.glint(point,19.471 if kill else 13.868,f.PALE,k,.439 if axe else -.337)
			var n=3 if short else 5 if axe else 7
			for j in n:
				var a=q.a+TAU*j/n
				var start=point+world(f,a,.135*surge)
				var mid=point+world(f,a+.213,surge*.562)
				var end=point+world(f,a,surge)
				f.brush(start,mid,2.519,f.fade(f.INK,k*.81),j,2)
				f.splinter(mid,end,1.145,f.fade(f.PALE,k),.34)
				if not short and not axe and j%2:
					var sp=mid.lerp(end,.387)-Vector2(0.,13.*(1.-u))
					f.splinter(mid,sp,1.377,f.fade(f.GOLD,k))
			if kill:
				var left=split.orthogonal()
				for side in [-1.,1.]:
					var p=point+left*side*(5.7+8.13*wave)
					f.splinter(p-split*reach*.31,p+split*reach*.683,1.576,f.fade(f.PALE,k))
			if not short:
				embers(f,point,-Vector2.DOWN,r*1.08,u,BRASS,8 if axe else 11,k)
