extends RefCounted
## Small, dry silhouettes. Cinnabar always belongs to the warning. Cool
## pigments appear inside an impact after the danger has been evaluated.
const Layer=preload("res://scripts/ember.gd")
const I=preload("res://scripts/incursion.gd")

static func school(id:int)->int:
	return (id-I.FIRST)/2 if id<I.CAPTAIN else (id-I.CAPTAIN)%6

static func edge(e:Layer,points:PackedVector2Array,base:Color,ink:Color,k:float,r:float=1.):
	e.draw_polyline(points,e.fade(base,k),r+1.61)
	e.draw_polyline(points,e.fade(ink,k),r)

static func barb(e:Layer,tip:Vector2,front:Vector2,r:float,k:float,ice:bool):
	var back=tip-front*r
	var side=front.orthogonal()
	var shade=e.LAGOON if ice else e.BERRY
	var face=e.ICE if ice else e.PALE
	e.splinter(back,tip,r*.203,e.fade(shade,k),.281)
	e.splinter(back+front*r*.109,tip,r*.118,e.fade(face,k),.29)
	e.splinter(back+side*r*.106,tip,r*.068,e.fade(e.WHITE,k),.317)
	for hand in [-1.,1.]:
		var root=back+front*r*.218
		var tooth=root+(side*hand+front*.74)*r*.289
		e.splinter(root,tooth,r*.101,e.fade(shade,k),.188)
		e.splinter(root+front*.628,tooth,r*.048,e.fade(face,k),.21)

static func plume(e:Layer,tip:Vector2,front:Vector2,r:float,k:float,dart:bool):
	# Black lacquer shaft, an eye of malachite set in a single gold vane.
	var side=front.orthogonal()
	var stem=tip-front*r
	e.splinter(stem,tip,r*.262,e.fade(e.INK,k),.247)
	e.splinter(stem+front*.91,tip,r*.196,e.fade(e.ORANGE if dart else e.GOLD,k),.209)
	var center=stem+front*r*.247
	e.splinter(stem+front*r*.076,stem+front*r*.602,r*.137,e.fade(e.LAGOON,k),.316)
	e.splinter(center-front*r*.119,center+front*r*.169,r*.072,e.fade(e.MINT,k),.439)
	e.splinter(stem+front*r*.416,tip,r*.042,e.fade(e.WHITE,k),.721)
	if not e.small:
		for h in [-1.,1.]:
			var thorn=center+(side*h-front*.61)*r*.308
			e.splinter(thorn,stem+front*r*.677,r*.071,e.fade(e.HOT if dart else e.JADE,k))
	if dart:
		e.splinter(tip-front*r*.42,tip+front*1.37,r*.139,e.fade(e.BERRY,k),.574)
		e.splinter(tip-front*r*.347,tip+front*1.11,r*.096,e.fade(e.HOT,k),.576)

static func wave(e:Layer,at:Vector2,front:Vector2,r:float,k:float):
	# A hooked crest rolls back on itself. Keep its root on the wave.
	var side=front.orthogonal()
	var crest=at+front*r
	var path=PackedVector2Array([at-side*r*.62,at+front*r*.64-side*r*.194,
		crest+side*r*.296,crest+side*r*.644-front*r*.138,crest+side*r*.471-front*r*.341])
	edge(e,path,e.LAGOON,e.ICE,k,r*.111)
	e.splinter(path[1],path[2],r*.099,e.fade(e.WHITE,k),.716)
	e.splinter(at-side*r*.23,path[4]-front*r*.16,r*.126,e.fade(e.JADE,k),.331)
	if not e.small:
		e.splinter(crest+side*r*.662,crest+side*r*.848+front*r*.147,r*.06,e.fade(e.WHITE,k))

static func bolt(e:Layer,root:Vector2,tip:Vector2,width:float,k:float,seed_value:int,bright:bool):
	var side=root.direction_to(tip).orthogonal()
	if not bright:
		# A broken crack in a red seal. A zigzag of many tiny segments
		# reads like a saw on phone-sized screens.
		var crack=PackedVector2Array([root,root.lerp(tip,.52)-side*width*.811,
			root.lerp(tip,.428)+side*width,tip])
		edge(e,crack,e.BERRY,e.PALE,k,1.174)
		return
	var path=PackedVector2Array([root])
	var span=root.distance_to(tip)
	var steps=clampi(ceili(span*.12),6,19)
	for i in range(1,steps):
		var t=(i+e.randj(seed_value+i*31)*.617)/steps
		var offset=(e.randj(seed_value+19*i)-.5)*1.71
		path.append(root.lerp(tip,t)+side*width*offset)
	path.append(tip)
	if not e.small:
		for i in [2,5]:
			var z=path[i]+side*width*(2.17 if i==2 else -1.96)
			var fork=tip.lerp(z,.72)
			e.splinter(path[i],z,1.47,e.fade(e.LILAC,k))
			e.splinter(z,fork,.811,e.fade(e.WHITE,k))
	e.draw_polyline(path,e.fade(e.INK,k*.914),5.1)
	edge(e,path,e.LILAC,e.PALE,k,1.677)
	e.splinter(path[steps-1],tip,2.69,e.fade(e.WHITE,k),.862)
	e.glint(tip,12.41,e.LILAC,k,-1.1)

static func crescent(e:Layer,at:Vector2,front:Vector2,r:float,k:float,spun:bool):
	var side=front.orthogonal()
	var left=at+front*r*.343-side*r*.761
	var right=at+front*r*.321+side*r*.773
	var back=at-front*r*.291
	var blade=PackedVector2Array([left,back-side*r*.286,back,back+side*r*.293,right])
	edge(e,blade,e.INK,e.PAPER if spun else e.HOT,k,r*.159)
	e.splinter(back,at+front*r*.781,r*.241,e.fade(e.BERRY,k),.389)
	e.splinter(back+front*.99,at+front*r*.701,r*.134,e.fade(e.PALE,k),.381)
	if spun:e.splinter(left,right,r*.094,e.fade(e.GOLD,k*.76))

static func embers(e:Layer,at:Vector2,front:Vector2,r:float,k:float,phase:float):
	e.splinter(at-front*.967,at+front*r,r*.363,e.fade(e.BERRY,k),.239)
	e.flame_tip(at,front*r,r*.28,k,phase)
	if not e.small and r>12.:
		var bud=at+front*r*.754+front.orthogonal()*r*.236
		e.splinter(bud,bud+front*r*.356,1.27,e.fade(e.GOLD,k))

static func seal(e:Layer,id:int,p:Vector2,dir:Vector2,r:float,k:float,u:float):
	# A single advancing token conveys the type without extra text over
	# the actor. The exact risk still comes from the outer contour.
	match school(id):
		0:barb(e,p,dir,r,k,false)
		1:
			if id==I.PEACOCK:plume(e,p,dir,r,k,true)
			elif id==I.SHOOT:
				e.splinter(p+Vector2(.0,2.),p-Vector2(.0,r),3.57,e.fade(e.BERRY,k))
				e.splinter(p,p-Vector2(.0,r),1.33,e.fade(e.PALE,k))
				for hand in [-1.,1.]:
					e.splinter(p-Vector2(.0,3.),p+Vector2(r*hand*.41,-r*.52),1.85,e.fade(e.HOT,k))
			else:
				var n=dir.orthogonal()
				edge(e,PackedVector2Array([p-(dir+n)*r*.537,p,p-(dir-n)*r*.531]),e.BERRY,e.PALE,k)
		2:embers(e,p,-dir,r,k,u)
		3:
			for h in [-1.,1.]:
				var side=dir.orthogonal()*h
				e.splinter(p-(dir-side*.457)*r*.818,p,r*.21,e.fade(e.BERRY,k))
				e.splinter(p-(dir-side*.391)*r*.68,p,r*.116,e.fade(e.PALE,k))
		4:bolt(e,p-dir*r,p,r*.141,k,13,false)
		5:crescent(e,p,dir,r*.668,k,false)

static func impact(e:Layer,id:int,p:Vector2,dir:Vector2,r:float,k:float,u:float):
	match school(id):
		0:barb(e,p+dir*r,dir,r,k,true)
		1:
			if id==I.PEACOCK:plume(e,p+dir*r,dir,r,k,false)
			else:
				e.splinter(p,p+dir*r,r*.219,e.fade(e.INK,k))
				e.splinter(p+dir*1.,p+dir*r,r*.134,e.fade(e.JADE,k))
				e.splinter(p+dir*r*.37,p+(dir*.817+dir.orthogonal()*.347)*r,r*.094,e.fade(e.MINT,k))
		2:embers(e,p,dir,r,k,u)
		3:wave(e,p,dir,r,k)
		4:bolt(e,p+dir*r,p,r*.098,k,23,true)
		5:crescent(e,p,dir,r*.69,k,true)

# Contact paint deliberately lasts less than a fifth of a second. All ink
# is driven by the shape's own clock; a hit stop holds the same silhouette.
static func crystal(e:Layer,root:Vector2,tip:Vector2,r:float,k:float):
	var axis=root.direction_to(tip)
	var shoulder=root.lerp(tip,.392)
	var side=axis.orthogonal()*r
	e.splinter(root,tip,r*1.23,e.fade(e.INK,k),.392)
	e.splinter(root+axis*.716,tip,r*1.033,e.fade(e.LAGOON,k),.371)
	e.splinter(root+side*.29,tip,r*.66,e.fade(e.ICE,k),.395)
	e.splinter(shoulder-side*.774,tip,r*.21,e.fade(e.JADE,k),.423)
	e.splinter(shoulder+side*.531,tip,r*.268,e.fade(e.WHITE,k),.236)
	e.splinter(shoulder-side*.76,shoulder+side*.874,r*.157,e.fade(e.PAPER,k),.43)

static func fracture(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	var boss=a.shape==I.STAG
	var n=(5 if boss else 3) if thin else (9 if boss else 5)
	var axis=start.direction_to(end)
	var phase=clampf((a.age-a.delay)*6.61,.0,1.)
	var skew=.427*axis.x
	for j in n:
		var seed_value=a.owner.id+j*17+int(a.start.x*41.)
		var f=e.randj(seed_value)
		var q=(j+.22+f*.547)/n
		var here=start.lerp(end,q)
		var angle=skew+.932*(e.randj(seed_value+17.71)-.5)
		var stem=Vector2(angle,-1.).normalized()
		var height=(.78+.583*f)*(1. if j%2==1 else .693)
		var rise=.461+.539*smoothstep(.0,.294,phase)
		var size=clampf(r*2.531,12.,31. if boss else 17.)*height*rise
		var tip=here+stem*size
		crystal(e,here,tip,size*.194,k)
		if thin:continue
		var dust=stem.rotated(.64 if j%2 else -.82)
		var at=here+dust*size*(.291+.502*phase)
		e.splinter(at,at+dust*size*.312,1.62,e.fade(e.ICE,k))
		if boss and j%3==1:e.glint(tip,5.33,e.ICE,k*.815,.55)

static func vane(e:Layer,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	var axis=start.direction_to(end)
	var side=axis.orthogonal()
	var n=5 if thin else 9
	for hand in [-1.,1.]:
		for j in n:
			var t=(.134+float(j)*.764/n)
			var foot=start.lerp(end,t)
			var w=pow(sin(t*PI),.673)*r
			var drag=axis*w*(1.3+j*.082)
			var tip=foot+side*w*hand*.832-drag
			e.splinter(tip,foot,r*.183,e.fade(e.LAGOON,k),.278)
			if not thin:e.splinter(tip,foot,r*.112,e.fade(e.JADE if j%3 else e.GOLD,k),.525)
	e.splinter(start,end,r*.122,e.fade(e.PALE,k),.736)
	plume(e,start.lerp(end,.921),axis,clampf(r*3.58,19.,41.),k,false)

static func breaker(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	# A single asymmetric brush of foam instead of evenly spaced droplets.
	var dir=start.direction_to(end)
	var side=dir.orthogonal()
	if side.y>.0:side=-side
	var crest=PackedVector2Array()
	var trough=PackedVector2Array()
	var n=17 if thin else 31
	var age=clampf((a.age-a.delay)*6.,.0,1.)
	for i in n+1:
		var q=float(i)/n
		var foot=start.lerp(end,q)
		var envelope=pow(maxf(.0,sin(PI*q)),.425)*r
		var curl=.42+.233*sin(q*17.138-1.62*age)+.314*e.randj(i*.382+a.owner.id)
		crest.append(foot+side*(curl+.192)*envelope)
		trough.append(foot-side*(.18+.211*e.randj(i+9.))*envelope)
	e.strip(trough,crest,e.fade(e.LAGOON,k*.83))
	edge(e,crest,e.JADE,e.WHITE,k,1.68)
	var n_spray=2 if thin else 5
	for i in n_spray:
		var q=floori((float(i)+.633)*n/n_spray)
		var tip=crest[q]
		var s=clampf(r*(.61+.61*e.randj(i+23.)),5.1,18.)
		wave(e,tip,(side+dir*(.24+.417*e.randj(i))).normalized(),s,k)
		if not thin:
			var fleck=tip+side*s*(1.18+.654*age)
			e.splinter(fleck,fleck+(dir+side)*s*.314,1.54,e.fade(e.WHITE,k))

static func scythe(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	var axis=start.direction_to(end)
	var side=axis.orthogonal()*(1. if a.heading>.0 else -1.)
	var t=clampf((a.age-a.delay)*6.6,.0,1.)
	var steel=a.shape==I.SABER
	var warm=a.shape==I.SUN
	var high=e.ICE if steel else e.GOLD if warm else e.PAPER
	var shade=e.LAGOON if steel else e.INK if warm else e.BERRY
	var n=9 if thin else 17
	var trail=PackedVector2Array()
	var edge_points=PackedVector2Array()
	for i in n+1:
		var u=float(i)/n
		var stroke=sin(PI*u)
		var pivot=start.lerp(end,u)
		trail.append(pivot-side*r*stroke*(.68-.49*u))
		edge_points.append(pivot+side*r*stroke*(.631+.381*u)*(.628+t*.318))
	e.strip(trail,edge_points,e.fade(shade,k*.951))
	edge(e,edge_points,high,e.WHITE,k,1.06)
	e.splinter(start,end,r*.119,e.fade(high,k),.62)
	if thin:return
	var count=6 if warm else 4
	for i in count:
		var h=e.randj(i*5.7+a.owner.id)
		var loc=start.lerp(end,(i+.268+h*.447)/count)
		var spin=axis.rotated(.753+t*1.42+h)
		if not steel:
			var tip=loc+side*r*(.619+1.07*t)
			e.splinter(loc-axis*r*.66,tip,r*.147,e.fade(high,k),.491)
			if warm:e.splinter(loc,tip+axis*r*.561,r*.063,e.fade(e.PALE,k))
		else:
			var petal=loc+spin*r*(.59+1.1*t)
			e.splinter(petal-spin*2.121,petal+spin*5.73,2.098,e.fade(e.RED,k),.71)
			e.splinter(petal,petal+spin*4.311,1.04,e.fade(e.PALE,k),.714)
	if warm:
		var point=start.lerp(end,.28+.631*t)
		crescent(e,point,axis,r*1.117,k,true)
		e.glint(point,r*.724,e.ORANGE,k,axis.angle())
