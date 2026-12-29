extends "res://scripts/ember.gd"
## Lens-space Cycles poses of the actual equipment. These never come from HUD icons.
## The camera profile of each object already includes roll, recovery, and moving
## tassels. Flight follows the angle of the simulated stroke.
const FILM=preload("res://assets/gear/vault-cels.png")
var forged={}
const WIDTHS=[89.,78.,73.,66.,73.,81.,77.,58.,71.,68.,76.,79.,61.,62.,67.,62.,57.,59.,76.,69.,76.,78.,60.,81.]

func relic_pose(id:int,location:Vector2,size:float,roll:float,age:float,k:float,tint:Color=Color.WHITE):
	if k<.054 or size<6. or not visible_point(location,size*.5):return
	var cell=12*(id-18)+(0 if small else posmod(roundi(age*17.),12))
	var src=Rect2(float(cell%16)*112.,floorf(float(cell)/16.)*112.,112.,112.)
	var rect=Rect2(Vector2.ONE*(-size*.5),Vector2.ONE*size)
	draw_set_transform(location.round(),roll)
	draw_texture_rect_region(FILM,rect,src,fade(tint,k))
	draw_set_transform(Vector2.ZERO)

func rising(e,lead:int):
	var id=e.id
	if id<18 or id>41:return
	var cascade=e.life<1.
	if cascade and lead!=id:return
	# Contact effects use their own points. Only the opening/release comes from
	# the player's casting shoulder. Retire quickly when the prop is in flight.
	var moving=id in [18,19,22,23,24,31,38,40]
	var life=.272 if moving else 1.394
	if cascade:life=.237
	if e.age>=life:
		if not moving and not small and not cascade:
			var left=(e.age-life)/maxf(.01,e.life-life)
			var source=project(e.p,1.31)
			var end=project(b.p,1.398)
			for j in 5:
				var a=TAU*j/5.+left*1.817
				var offset=Vector2(cos(a),d*sin(a))*(1.-left)*53.
				var loc=source.lerp(end,left)+offset
				splinter(loc,loc+offset.orthogonal()*.31,1.875,fade(SPARKS[id][2],1.-left))
		return
	var u=e.age/life
	var turn=minf(1.,u*4.24)
	var gain=smoothstep(.0,.151,u)*(1.-smoothstep(.717,1.,u))
	var first=Vector2(cos(e.a),-sin(e.a)*d).normalized()
	var side=1. if first.x<0. else -1.
	var origin=project(e.p,1.052)
	var c=SPARKS[id]
	var size=WIDTHS[id-18]*(.653 if cascade else .78 if small else 1.)
	var age=e.age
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
			shift=Vector2(side*51.,-26.)
			size+=.0 if small else 7.*pow(absf(sin((age-.184)*PI/.217)),4.)
		22,31:shift=Vector2(side*36.,-29.)
		25:tilt=-side*(.27+.921*spin)
		26:tilt=side*.228*spin
		27:
			shift=Vector2(-first.x*17.,-59.-4.*spin)
			tilt=age*1.462
		28:tilt=-side*.773*spin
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
	forged[id]=loc
	if id==21 and not small:
		var phase=fposmod(e.age-.182,.217)/.217
		var distance=sin(PI*phase)*18.
		for j in [-1.,1.]:
			var head=loc+Vector2(12.*j,-14.-distance)
			var grip=loc+Vector2(32.*j,11.)
			draw_line(grip,head,fade(INK,gain*.972),4.)
			draw_line(grip,head,fade(GOLD,gain*.966),2.)
			draw_circle(head,4.982,fade(BERRY,gain))
			draw_circle(head-Vector2(1.,2.),2.67,fade(ORANGE,gain))
	var factor=(1.-arc*.479)*(.83+.17*gain)
	if not small:
		glow(loc,size*.612,size*.562,c[1],.368*gain)
		for j in (3 if cascade else 6):
			var a=TAU*j/6.+u*1.193
			var dir=Vector2(cos(a),sin(a))
			var p=loc+dir*size*(.483+.036*randj(j+id)-.082*arc)
			splinter(p,p+dir.orthogonal()*(8.+11.*randj(id+j+3)),1.16,fade(c[2],gain*.853))
		if not cascade and not moving:
			var joint=origin+shift*.322
			for j in [-1.,1.]:
				var strand=PackedVector2Array()
				for m in 10:
					var f=m/9.
					strand.append(joint.lerp(loc,f)+Vector2((4.+2.*spin)*j*sin(f*PI),sin(f*PI+u*.34)*9.))
				draw_polyline(strand,fade(c[1],gain*.68),1.03)
		if id in [20,26,32,35] and not cascade:
			for j in 4:
				var phase=fposmod(age*2.381+j*.281,1.)
				var top=loc+Vector2(-side*size*.13,-size*.109)
				var bead=top+Vector2(-side*phase*28.,-sin(phase*PI)*17.+phase*16.)
				draw_circle(bead,1.+randj(j+14)*2.,fade(c[2],gain*(1.-phase)))
	relic_pose(id,loc,size*factor,tilt,age,gain*.984)
	if not small and turn<1.:glint(loc,15.*gain,c[2],gain,turn*2.38)
