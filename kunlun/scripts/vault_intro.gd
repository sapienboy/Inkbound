extends "res://scripts/vault_ink_trails.gd"
## Lens-space Cycles poses of the actual equipment. These never come from HUD icons.
## The camera profile of each object already includes roll, recovery, and moving
## tassels. Flight follows the angle of the simulated stroke.
const FILM=preload("res://assets/gear/vault-cels.png")
# Eight original frames per surface, plus one row of hand-built implements.
# These are nearest-sampled at the world viewport size. The final scene composite
# enlarges them with the player and scenery, leaving HUD text untouched.
const STRIKE=preload("res://assets/gear/strike-ink.png")
enum MaterialMark {FIRE, ICE, DUST, INK, CREST, VENOM, SPARK, PETALS, SEAL, CHIPS,
	STEAM, STONE, LEAVES, SOUL, SILK, SAND, WINE, FROST, BLOSSOM, WIND, METAL,
	BLUE_CARP, RED_CARP, OBJECT}
enum SmallProp {BOLT, YIN, YANG, LANCET, LOT, STUD, FLAME, MOON}
const BREATH=[
	MaterialMark.METAL,MaterialMark.ICE,MaterialMark.FIRE,MaterialMark.DUST,
	MaterialMark.STEAM,MaterialMark.INK,MaterialMark.CREST,MaterialMark.CHIPS,
	MaterialMark.VENOM,MaterialMark.FIRE,MaterialMark.SILK,MaterialMark.SOUL,
	MaterialMark.BLOSSOM,MaterialMark.STONE,MaterialMark.PETALS,MaterialMark.SAND,
	MaterialMark.CREST,MaterialMark.WINE,MaterialMark.LEAVES,MaterialMark.WIND,
	MaterialMark.SILK,MaterialMark.STONE,MaterialMark.SOUL,MaterialMark.SEAL]
var forged={}
var ink_room=0
var lead_room=0
var leading=false
var crowded=false
var actor_chest=Vector2.ZERO
var actor_foot=Vector2.ZERO

func clear_actor(at:Vector2,margin:float=0.)->float:
	var gap=(at-actor_chest)*Vector2(1.,.682)
	var torso=smoothstep(8.+margin,31.+margin,gap.length())
	if not ink_tense:return torso
	# Safety margin for the foot, as well as the silhouette masked in front.gdshader.
	var heel=(at-actor_foot)*Vector2(1.,1.35)
	return minf(torso,smoothstep(11.+margin,36.+margin,heel.length()))

func dab(row:int,at:Vector2,extent:Vector2,u:float,k:float,tilt:float=.0,frame:int=-1)->bool:
	if small or k<.065 or extent.x<6. or extent.y<5.:return false
	if (lead_room if leading else ink_room)<=0:return false
	if not visible_point(at,maxf(extent.x,extent.y)*.562):return false
	k*=lerpf(.119 if crowded else .267,1.,clear_actor(at,minf(13.,extent.x*.167)))
	if k<.065:return false
	if leading:lead_room-=1
	else:ink_room-=1
	var phase=frame if frame>=0 else clampi(floori(u*8.),0,7)
	var src=Rect2(phase*64.,row*64.,64.,64.)
	draw_set_transform(at.round(),tilt)
	draw_texture_rect_region(STRIKE,Rect2(-extent*.5,extent),src,fade(Color.WHITE,k))
	draw_set_transform(Vector2.ZERO)
	return true

func prop(frame:int,at:Vector2,size:float,k:float,tilt:float=.0):
	dab(MaterialMark.OBJECT,at,Vector2.ONE*size,.0,k,tilt,frame)

func still_prop(frame:int,at:Vector2,size:float,k:float,tilt:float):
	# A single frozen silhouette replaces the moving decoration on low motion.
	# No animated material, trail or glow is submitted on this path.
	if not small or not leading:return
	draw_prop(frame,at,size,k,tilt)

func draw_prop(frame:int,at:Vector2,size:float,k:float,tilt:float):
	if not visible_point(at,size*.5):return
	var opacity=k*lerpf(.241,1.,clear_actor(at,3.))
	var src=Rect2(frame*64.,MaterialMark.OBJECT*64.,64.,64.)
	draw_set_transform(at.round(),tilt)
	draw_texture_rect_region(STRIKE,Rect2(Vector2.ONE*(-.5*size),Vector2.ONE*size),src,fade(Color.WHITE,opacity))
	draw_set_transform(Vector2.ZERO)

func release(id:int,at:Vector2,axis:Vector2,size:float,age:float,gain:float,turn:float):
	# Draw behind the metal silhouette. Wind up at the heel, then loose from
	# the mouth of the instrument instead of flashing over the player's face.
	var u=clampf(age/.369,.0,1.)
	var end=1.-smoothstep(.671,1.,u)
	var row=BREATH[id-18]
	if row==MaterialMark.SEAL:
		compass_faces(at,size,turn,gain)
		return
	if end<.061:return
	var lift=Vector2.UP*size*.162
	var src=at+axis*size*(u-.417)*.382
	var extent=Vector2.ONE*size*(.65+.478*u)
	var angle=.0
	match id:
		20,26,32,35:src=at+lift+axis*size*.136
		23,28,38:
			angle=axis.angle()
			extent*=Vector2(1.42,.639)
			src=at-axis*size*.276
		21,30,31,36,37,39:
			src=at-lift*1.32
			extent*=Vector2(1.047,.683)
	dab(row,src,extent,u,.903*gain*end,angle)
const WIDTHS=[89.,78.,73.,66.,73.,81.,77.,58.,71.,68.,76.,79.,61.,62.,67.,62.,57.,59.,76.,69.,76.,78.,60.,81.]

# The needle follows the element that has actually landed. Keep its rim
# open rather than placing a magnified pixel seal behind the brass.
func compass_faces(at:Vector2,size:float,turn:float,gain:float):
	var active=-1
	var force=.0
	for mark in mark_events:
		if mark.id==41 and mark.name=="craft" and mark.style=="phase":
			active=mark.mode
			force=1.-smoothstep(.014,.178,mark.age)
			break
	var tone=[PALE,ICE,MINT,ORANGE,GOLD]
	var r=size*.483
	for i in 5:
		var angle=TAU*i/5.-.827+turn*.43
		var ray=Vector2.from_angle(angle)
		var tangent=ray.orthogonal()
		var root=at+ray*r
		var end=at+ray*r*(1.21+(.243*force if active==i else .0))
		splinter(root-ray*2.,end,2.084,fade(NIGHT,gain*.95),.47)
		splinter(root,end,1.121,fade(tone[i],gain*.969),.47)
		if i==active:
			ink_sweep(at,r*.981,1.,angle-.948,1.663,5.866,NIGHT,GOLD,tone[i],gain*(.67+.33*force),41+i)
			if not ink_short:
				glint(root,4.437+6.247*force,tone[i],gain,angle)
				ink_flick(end-ray*2.,end+tangent*(9.+7.*force),2.156,tone[i],gain,66)
		elif not ink_short:
			var arm=root-5.*tangent
			ink_flick(arm,root+5.*tangent,1.623,NIGHT,.894*gain,52+i,2)

func relic_pose(id:int,location:Vector2,size:float,roll:float,age:float,k:float,tint:Color=Color.WHITE):
	if k<.054 or size<6. or not visible_point(location,size*.5):return
	k*=lerpf(.213 if crowded else .447,1.,clear_actor(location,minf(size*.113,11.)))
	var cell=12*(id-18)+(0 if small else posmod(roundi(age*17.),12))
	var src=Rect2(float(cell%16)*112.,floorf(float(cell)/16.)*112.,112.,112.)
	var rect=Rect2(Vector2.ONE*(-size*.5),Vector2.ONE*size)
	draw_set_transform(location.round(),roll)
	draw_texture_rect_region(FILM,rect,src,fade(tint,k))
	draw_set_transform(Vector2.ZERO)

# The relic turns through the ink. A straight weapon leaves a drawn point,
# a vessel sheds a falling drop, a disc sweeps its own circumference. The
# shoulder keeps its original world anchor throughout the release.
func cast_wash(id:int,loc:Vector2,axis:Vector2,size:float,tilt:float,age:float,gain:float):
	if not leading or small or simple or gain<.085:return
	var u=clampf(age/.413,.0,1.)
	var k=gain*(1.-smoothstep(.59,1.,u))*(.54 if ink_tense else .894)
	if k<.082:return
	var c=SPARKS[id]
	var hand=-1. if axis.x<0. else 1.
	var side=axis.orthogonal()*hand
	var n=tilt+axis.angle()
	var snap=1.-pow(1.-u,3.)
	var r=size*.426
	var seed=id*19
	match id:
		18,19,22,25,39:
			# Long weapons pull back before the point cuts free. Split a
			# narrow secondary stroke across the spine on the return.
			var start=loc-axis*r*(1.21+.51*snap)+side*r*.336
			var tip=loc+axis*r*(.36+.893*snap)
			ink_track(start,loc-side*r*.44,tip,r*.196,c[0],c[1],c[2],k,seed)
			ink_flick(start+side*4.,loc+side*r*.481,r*.079,c[0],.929*k,seed,2)
		20,26,32,35:
			var brim=loc+Vector2(hand*.217,-.556).rotated(tilt)*r
			var tail=brim+Vector2(hand*.94,-.34)*r*snap+Vector2.DOWN*r*u*u*1.418
			ink_track(brim,brim+Vector2(hand*.341,-1.28)*r,tail,r*.112,c[0],c[1],c[2],k,seed)
			if not ink_short:divided_ink(tail,Vector2(hand*.71,-.52),r*.38,c[0],c[2],u,k,seed)
		21,31,36,37,30:
			var heel=loc+Vector2.DOWN*r*.476
			var start=heel-axis*r*1.251
			var stop=heel+axis*r*(.267+.945*snap)
			ink_track(start,heel+Vector2.DOWN*r*.91,stop,r*.177,c[0],c[1],c[2],k,seed)
			ink_flick(heel-axis*r*.8,heel+Vector2(-hand*.784,-.325)*r,r*.09,c[0],k,seed,2)
		27,28,33,34,41:
			var angle=n+hand*(snap*2.16-1.371)
			var shade=ICE if id==34 else c[2]
			ink_sweep(loc,r*(.88+.323*snap),.88,angle,hand*2.897,r*.187,c[0],c[1],c[2],k,seed)
			if not ink_short:ink_sweep(loc,r*1.08,.88,angle+PI,hand*2.34,r*.113,NIGHT,shade,WHITE,k*.927,seed+1)
		_:
			# Silk, hair and spirits curl back around an uneven wake.
			var end=loc+axis*r*.628-side*r*.58
			var margin=loc+side*r*.96-axis*r*.823
			var shade=INK if id==23 else c[1]
			ink_track(margin,loc+side*r*(.754+snap*1.334)+axis*r*1.818,end,r*.125,c[0],shade,c[2],k,seed)
			ink_flick(margin+side*r*.144,margin-axis*r*.432+side*r*.47,r*.079,c[0],k,seed,2)

# The drum already carries two red-tipped beaters in its baked poses.
# Follow their actual rim contact rather than overlaying extra sticks.
const DRUM_RIM=[
	Vector2(54,23),Vector2(56,19),Vector2(90,46),Vector2(91,48),
	Vector2(93,47),Vector2(90,51),Vector2(84,54),Vector2(50,35),
	Vector2(47,34),Vector2(46,29),Vector2(48,24),Vector2(49,22)]

func draw_drum(at:Vector2,size:float,roll:float,age:float,gain:float,beat):
	# The event is emitted by the blast itself, including the faster launch
	# during a volley. No sixth beat while the prop is fading.
	var elapsed=maxf(.0,beat.age-lag) if beat else 1.
	var impulse=1.-smoothstep(.008,.117,elapsed) if not small else .0
	var r=size*(1.+impulse*.076)
	var lean=roll+(.066 if beat and beat.mode%2 else -.066)*impulse
	var rooted=at+Vector2.DOWN*impulse*2.18
	relic_pose(21,rooted,r,lean,age,gain)
	if impulse<.032 or simple:return
	var cell=posmod(roundi(age*17.),12)
	var tip=(DRUM_RIM[cell]-Vector2(56.,56.)).rotated(lean)
	var rim=rooted+tip*(r/112.)
	var axis=tip.normalized()
	var strength=impulse*gain
	glint(rim,5.71+3.77*impulse,GOLD,.969*strength,axis.angle())
	if not ink_short:
		var middle=rooted+Vector2(13.,-21.).rotated(lean)*(r/112.)
		var sweep=middle.direction_to(rim).angle()
		var span=.661+elapsed*13.
		ink_sweep(middle,r*.237,.829,sweep-span*.5,span,2.873,BERRY,ORANGE,PALE,.944*strength,21+beat.mode)
		divided_ink(rim,axis,17.9,GOLD,PALE,clampf(elapsed*7.91,.0,1.),gain,21+beat.mode)

func rising(e,lead:int):
	var id=e.id
	if id<18 or id>41:return
	var cascade=e.life<1.
	if cascade and lead!=id:return
	# Contact effects use their own points. Only the opening/release comes from
	# the player's casting shoulder. Retire quickly when the prop is in flight.
	var moving=id in [18,19,22,23,24,31,38,40]
	var life=.272 if moving else 1.394
	if cascade:life=.286
	if e.age>=life:return
	var age=maxf(.0,e.age-lag)
	var u=age/life
	var turn=minf(1.,u*4.24)
	var gain=smoothstep(.0,.151,u)*(1.-smoothstep(.717,1.,u))
	var first=Vector2(cos(e.a),-sin(e.a)*d).normalized()
	var side=1. if first.x<0. else -1.
	var origin=project(e.p,1.052)
	var c=SPARKS[id]
	var size=WIDTHS[id-18]*(.674 if small and cascade else .78 if small else .801 if cascade else 1.017)
	var spin=.0 if small else sin(u*PI)
	var shift=Vector2(side*(31.+size*.21),-41.)
	var tilt=.0
	var volley=sin(clampf((age-.11)*4.,.0,1.)*PI)
	match id:
		18,19,23,24,38:shift=Vector2(side*33.,-46.)
		20:
			shift=Vector2(side*45.,-39.-11.*spin)
			tilt=-side*.422*volley
		21:
			origin=project(b.p,1.)
			shift=Vector2(side*55.,-31.)
		22,31:shift=Vector2(side*36.,-29.)
		25:tilt=-side*(.27+.921*spin)
		26:tilt=side*.228*spin
		27:
			origin=project(b.p,1.052)
			shift=Vector2(side*44.,-46.-4.*spin)
			tilt=age*1.462
		28:
			tilt=-side*.773*spin
			size*=.836
			gain*=1.-smoothstep(.48,.84,age)
		29:shift=Vector2(side*57.,-32.)
		30:shift=Vector2(side*37.,-51.)
		32:tilt=-.519*side*spin
		33:
			tilt=PI*smoothstep(.11,.701,u)
			shift=Vector2(side*36.,-51.)
		34:tilt=TAU*u
		35:tilt=1.01*spin if side<0 else -2.977*spin
		36:tilt=.273*spin
		37:shift=Vector2(side*48.,4.-spin*26.)
		39:tilt=-side*(.395+.51*spin)
		40:shift=Vector2(.0,-58.)
		41:
			shift=Vector2(side*43.,-41.)
			tilt=.643*spin
	if small:
		tilt=.0
		age=.0
		shift*=.863
	var arc=(1.-turn)**2
	var loc=origin+shift*(1.-arc*.432)
	if not small:
		var timing=age*(1.73 if cascade else 1.)
		var lift=sin(PI*clampf(timing/.132,.0,1.))
		var snap=sin(PI*clampf((timing-.126)/.243,.0,1.))
		loc+=first*(snap*5.84-lift*7.14)
		tilt+=side*(lift*.171-snap*.131)
		if not cascade or leading:
			cast_wash(id,loc,first,size,tilt,timing,gain)
			if not ink_tense and not simple:release(id,loc,first,size,timing,gain,tilt)
	forged[id]=loc
	var factor=(1.-arc*.479)*(.83+.17*gain)
	if not small:
		if not ink_tense and not simple:
			glow(loc,size*.434,size*.392,c[1],.244*gain)
			if not cascade and not moving and not crowded:
				# Constrain wisps to the outside of the shoulder.
				var heel=origin+shift*.578
				var crest=heel.lerp(loc,.445)+Vector2(side*7.,9.*spin)
				ink_track(heel,crest,loc,1.43,c[0],c[1],c[2],gain*.664,id,leading)
		if id in [20,26,32,35] and not cascade and not ink_short:
			for j in 4:
				var phase=fposmod(age*2.381+j*.281,1.)
				var top=loc+Vector2(-side*size*.13,-size*.109)
				var bead=top+Vector2(-side*phase*28.,-sin(phase*PI)*17.+phase*16.)
				draw_circle(bead,1.+randj(j+14)*2.,fade(c[2],gain*(1.-phase)))
	if id==21:
		var beat=null
		for mark in mark_events:
			if mark.id==21 and mark.name=="craft" and mark.style=="beat" and mark.big:
				beat=mark
				break
		draw_drum(loc,size*factor,tilt,age,gain*.984,beat)
	else:relic_pose(id,loc,size*factor,tilt,age,gain*.984)
	if not small and turn<1.:glint(loc,15.*gain,c[2],gain,turn*2.38)
