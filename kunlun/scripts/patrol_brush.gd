extends RefCounted
## Small, dry silhouettes. Cinnabar always belongs to the warning. Cool
## pigments appear inside an impact after the danger has been evaluated.
const Layer=preload("res://scripts/ember.gd")
const Wash=preload("res://scripts/enemy_wash.gd")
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
	if r<.96:return
	# The curling lip and its pocket of dark water share the same root.
	var side=front.orthogonal()
	var plume=PackedVector2Array()
	var well=PackedVector2Array()
	var crest=PackedVector2Array()
	var n=7 if Wash.quiet(e) else 12
	for i in n+1:
		var u=float(i)/n
		var span=u*u*3.751
		var h=sin(span)
		var run=1.-cos(span)
		var crown=at+front*(r*(.44+.403*h-.47*(1.-u)*(1.-u)))+side*(r*(.57*run-.64+.052*h))
		var contour=front*sin(span)-side*cos(span)
		var wet=r*(1.-u)*(.316+.191*h)
		var trace=crown+contour*wet*(.39+.297*Wash.PRESSURE[(i*3)&31])
		plume.append(trace)
		well.append(crown-contour*wet)
		crest.append(crown+contour*wet*.19)
	e.strip(well,plume,e.fade(e.LAGOON,k*.927))
	e.strip(crest,plume,e.fade(e.JADE,k))
	Wash.curl(e,plume,e.WHITE,1,k,1.535)
	if not Wash.quiet(e):
		var foam=plume[roundi(n*.667)]
		e.splinter(foam,foam+side*r*.467+front*r*.193,r*.074,e.fade(e.ICE,k))
		e.draw_circle(foam+side*r*.549+front*r*.261,r*.066,e.fade(e.WHITE,k))

# Lightning occupies one fixed fracture for one beat. All forks issue
# from its nodes, including after the owner has been interrupted.
static func bolt(e:Layer,root:Vector2,tip:Vector2,width:float,k:float,seed_value:int,bright:bool):
	var axis=root.direction_to(tip)
	var side=axis.orthogonal()
	if not bright:
		var crack=PackedVector2Array([root,root.lerp(tip,.582)-side*width*1.061,
			root.lerp(tip,.396)+side*width,tip])
		e.draw_polyline(crack,e.fade(e.BERRY,.904*k),2.277)
		Wash.curl(e,crack,e.PALE,seed_value,k,2.)
		return
	var span=root.distance_to(tip)
	var path=PackedVector2Array([root])
	var steps=clampi(ceili(span*.219),9,26)
	var taper=minf(width*.523,3.38)
	for i in range(1,steps):
		var t=(i+e.randj(seed_value+i*31)*.483)/steps
		var offset=(e.randj(seed_value+19*i)-.5)*1.417
		var spine=sin(14.51*t)*.412+sin(27.18*t)*.317
		path.append(root.lerp(tip,t)+side*width*(offset+spine))
	path.append(tip)
	var scarce=Wash.quiet(e)
	if not scarce and span>31.:
		var branches=3 if span>48. else 2
		for i in branches:
			var j=clampi(roundi(steps*(.272+.256*i)),1,steps-1)
			var scale=width*(1.314+.932*e.randj(j+seed_value))
			var twig=side*scale*(-1. if i%2 else 1.)
			var run=axis*scale*1.62
			var start=path[j]
			var angle=start+twig*.532+run*.461
			var tip2=start+twig+run
			var branch=PackedVector2Array([start,start+twig*.51+run*.09,angle,
				angle+twig*.42-run*.062,tip2])
			e.draw_polyline(branch,e.fade(e.LAGOON,.649*k),2.737)
			Wash.curl(e,branch,e.LILAC,seed_value+i,.908*k,2.317)
			e.splinter(start,angle,1.123,e.fade(e.WHITE,.796*k))
		# A local chromatic afterimage along the hot part of the bolt.
		e.draw_polyline(path,e.fade(e.LILAC,.169*k),taper*3.9)
	e.draw_polyline(path,e.fade(e.INK,k*.545),taper+1.667)
	e.draw_polyline(path,e.fade(e.LILAC,k*.938),taper+.816)
	if not scarce:
		e.brush(root,tip,width*.837,e.fade(e.LILAC,k*.585),seed_value,2)
		e.brush(tip-side*width*1.41,tip+side*width*1.76,2.32,e.fade(e.PALE,k),seed_value,0)
	Wash.curl(e,path,e.WHITE,seed_value,k,2.192)
	e.splinter(path[steps-1],tip,2.391,e.fade(e.WHITE,k),.812)
	e.glint(tip,9.771,e.LILAC,k,-1.1)

# The Sun Lord's edge is a hook turned into a rotating, serrated wheel.
static func crescent(e:Layer,at:Vector2,front:Vector2,r:float,k:float,spun:bool):
	var side=front.orthogonal()
	var lip=PackedVector2Array()
	var core=PackedVector2Array()
	var gilt=PackedVector2Array()
	var n=13 if spun else 9
	for j in n+1:
		var t=float(j)/n
		var sweep=t*2.61-1.267
		var radial=side*sin(sweep)-front*cos(sweep)
		var blade=at+front*r*.744+radial*r*(1.123-.186*t)
		var grip=4.*t*(1.-t)*r
		lip.append(blade)
		core.append(blade-radial*grip*(.498+.123*t))
		gilt.append(blade-radial*grip*.245)
	e.strip(lip,core,e.fade(e.INK,.919*k))
	e.strip(gilt,core,e.fade(e.GOLD if spun else e.HOT,k))
	Wash.curl(e,lip,e.WHITE if spun else e.PALE,19,k,1.728)
	e.splinter(at-front*.91,at+front*r*.821,r*.184,e.fade(e.BERRY,k),.34)
	e.splinter(at+front*.59,at+front*r*.783,r*.094,e.fade(e.PALE,k),.371)

static func embers(e:Layer,at:Vector2,front:Vector2,r:float,k:float,phase:float):
	if r<.76:return
	var side=front.orthogonal()
	var axis=front*r
	var shift=sin(phase*4.037)
	var upper=at+axis+side*r*.196*shift
	e.splinter(at-front*.911,upper,r*.322,e.fade(e.BERRY,k),.267)
	e.flame_tip(at,upper-at,r*.269,k,phase)
	if not Wash.quiet(e) and r>10.:
		var fork=at+axis*.263-side*r*.137
		e.flame_tip(fork,axis*.562-side*r*(.254+.12*shift),r*.137,.859*k,phase+.23)
		var bud=at+axis*.831+side*r*(.166+.119*shift)
		e.splinter(bud,bud+axis*.317,1.151,e.fade(e.GOLD,k))
		e.draw_circle(upper+axis*.187,maxf(.631,r*.055),e.fade(e.PALE,k))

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
	# Frozen sap forms a bent stem, wider on the windward side. Retain
	# a sliver of dark stone at the root instead of outlining every face.
	var v=tip-root
	var side=v.orthogonal().normalized()*r
	var heel=root+v*.171
	var split=root+v*.369
	var crown=root+v*.71
	var dark=PackedVector2Array([root-side*.796,heel-side,split-side*.513,crown-side*.641,tip])
	var blue=PackedVector2Array([root+side*.661,heel+side*.861,split+side*.87,crown+side*.321,tip])
	var fault=PackedVector2Array([root+side*.152,heel+side*.362,split-side*.18,crown+side*.083,tip])
	e.strip(dark,blue,e.fade(e.LAGOON,k))
	e.strip(fault,blue,e.fade(e.ICE,k))
	e.splinter(heel-side*.894,crown-side*.43,r*.246,e.fade(e.INK,k),.348)
	e.splinter(split+side*.452,tip,r*.233,e.fade(e.WHITE,k),.242)
	if r>2.37 and not Wash.quiet(e):
		# The off-axis splinter grows from the same crack.
		var spur=root+v*.564+side*1.698
		e.splinter(heel,spur,r*.491,e.fade(e.LAGOON,k),.238)
		e.splinter(heel+side*.147,spur,r*.284,e.fade(e.MINT,k),.369)
		e.splinter(heel+side*.481,spur,r*.17,e.fade(e.WHITE,k),.275)
		e.draw_polyline(PackedVector2Array([split-side*.487,split+side*.642,crown-side*.06]),e.fade(e.WHITE,.76*k),.82)

static func fracture(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	var boss=a.shape==I.STAG
	var n=(4 if boss else 3) if thin else (7 if boss else 4)
	var axis=start.direction_to(end)
	var phase=clampf((a.age-a.delay)*5.47,.0,1.)
	var skew=.263*axis.x
	for j in n:
		var seed_value=a.owner.id+j*17+int(a.start.x*41.)
		var f=e.randj(seed_value)
		var q=(j+.21+f*.593)/n
		var here=start.lerp(end,q)
		var angle=skew+1.141*(e.randj(seed_value+17.71)-.5)
		var stem=Vector2(angle,-1.).normalized()
		var height=(.697+.648*f)*(1. if j%3==1 else .727)
		var rise=.188+.812*smoothstep(.0,.33,phase-.12*q)
		var size=clampf(r*2.763,13.,32. if boss else 18.)*height*rise
		var tip=here+stem*size
		crystal(e,here,tip,size*.226,k)
		if not thin:e.brush(here,tip,r*.367,e.fade(e.WHITE,k*.664),seed_value,2)
		if thin:continue
		Wash.spray(e,here,stem,size*1.08,phase,k,seed_value,e.ICE,3)
		if boss and j%3==1:
			var root=here+axis*size*.123
			var arm=stem.rotated(.613 if j%2 else -.562)
			var spark=root+arm*size*.722
			crystal(e,root,spark,size*.129,k)
			e.glint(spark,4.33,e.ICE,k*.718,.55)

# Each eye of the peacock tail sits in a black, gold edged teardrop.
# Separate the shaft from the lifting, downy edges so the direction still
# reads when the vanes of all five attacks are open at the same time.
static func vane(e:Layer,start:Vector2,end:Vector2,r:float,k:float,thin:bool,phase:float):
	var axis=start.direction_to(end)
	var side=axis.orthogonal()
	var n=9 if thin else 17
	var bend=r*(.14+.31*phase)
	var rachis=PackedVector2Array()
	var lip=PackedVector2Array()
	var eye=start.lerp(end,.838)+side*bend*.588
	for h in [-1.,1.]:
		rachis.clear()
		lip.clear()
		for j in n+1:
			var t=float(j)/n
			var w=4.*t*(1.-t)
			var foot=start.lerp(end,t)+side*(w*bend)
			var plume=side*(h*r*w*(.55+.314*phase))
			var lift=Wash.PRESSURE[(j*5+11)&31]
			rachis.append(foot)
			lip.append(foot+plume*(.655+.451*lift)-axis*r*w*(1.023+.437*lift))
		e.strip(rachis,lip,e.fade(e.LAGOON,.739*k))
		if not thin:Wash.fibre(e,rachis,lip,e.fade(e.MINT,k*.86),int(h)+31,true)
		Wash.curl(e,lip,e.JADE,13,k,1.568)
		for i in range(2,n-1,3 if thin else 2):
			var tint=e.GOLD if i%3==0 else e.MINT
			e.splinter(lip[i],rachis[i+1],.929,e.fade(tint,k*.871),.173)
	Wash.curl(e,rachis,e.PALE,7,k,1.389)
	var size=minf(r*(.79+.36*phase),17.)
	if size<4.:return
	Wash.cut(e,eye-axis*size*1.7,eye+axis*size,size*.942,e.INK,e.GOLD,e.JADE,k,3)
	var pupil=eye-axis*size*.43
	e.draw_circle(pupil,size*.471,e.fade(e.INK,k))
	e.draw_circle(pupil+side*size*.092,size*.309,e.fade(e.LAGOON,k))
	e.draw_circle(pupil-axis*size*.124+side*size*.26,size*.145,e.fade(e.MINT,k))

static func breaker(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	# A single asymmetric brush of foam instead of evenly spaced droplets.
	var dir=start.direction_to(end)
	var side=dir.orthogonal()
	if side.y>.0:side=-side
	var crest=PackedVector2Array()
	var trough=PackedVector2Array()
	var lip=PackedVector2Array()
	var n=17 if thin else 31
	var age=clampf((a.age-a.delay)*6.,.0,1.)
	for i in n+1:
		var q=float(i)/n
		var foot=start.lerp(end,q)
		var envelope=pow(maxf(.0,sin(PI*q)),.425)*r
		var curl=.38+.211*sin(q*17.138-2.62*age)+.278*e.randj(i*.382+a.owner.id)
		var burst=side*(curl+.213)*envelope*(.78+.39*age)
		crest.append(foot+burst)
		lip.append(foot+burst*(.457+.319*e.randj(i*31+.21)))
		trough.append(foot-side*(.17+.206*e.randj(i+9.))*envelope)
	e.strip(trough,crest,e.fade(e.LAGOON,k*.692))
	e.strip(lip,crest,e.fade(e.JADE,k*.769))
	if not thin:
		Wash.fibre(e,trough,crest,e.fade(e.ICE,k*.691),a.owner.id)
		Wash.fibre(e,lip,crest,e.fade(e.WHITE,k*.857),a.owner.id+1,true)
	Wash.curl(e,crest,e.WHITE,a.owner.id,.964*k,2.481)
	Wash.curl(e,trough,e.ICE,a.owner.id*3,.732*k,1.391)
	var n_spray=2 if thin else 4
	for i in n_spray:
		var q=floori((float(i)+.484+.214*e.randj(i+12.))*n/n_spray)
		var tip=crest[q]
		var s=clampf(r*(.67+.66*e.randj(i+24.)),6.1,21.)*(.623+.77*age)
		var front=(side+dir*(.24+.417*e.randj(i))).normalized()
		wave(e,tip,front,s,k)
		if not thin:Wash.spray(e,tip,front,s*1.368,age,k,a.owner.id+i*3,e.WHITE,4)

static func scythe(e:Layer,a,start:Vector2,end:Vector2,r:float,k:float,thin:bool):
	var axis=start.direction_to(end)
	var side=axis.orthogonal()*(1. if a.heading>.0 else -1.)
	var t=clampf((a.age-a.delay)*6.6,.0,1.)
	var steel=a.shape==I.SABER
	var warm=a.shape==I.SUN
	var high=e.ICE if steel else e.GOLD if warm else e.PAPER
	var shade=e.LAGOON if steel else e.INK if warm else e.BERRY
	var n=11 if thin else 27
	var trail=PackedVector2Array()
	var edge_points=PackedVector2Array()
	var sun=PackedVector2Array()
	var sliver=PackedVector2Array()
	var seed=a.owner.id+roundi(a.heading*13.)
	for i in n+1:
		var u=float(i)/n
		var stroke=sin(PI*u)
		var pivot=start.lerp(end,u)
		var tooth=Wash.PRESSURE[(i*7+seed)&31]
		var arc=side*r*stroke
		trail.append(pivot-arc*(.683-.477*u+.201*tooth))
		edge_points.append(pivot+arc*(.525+.413*u)*(.619+t*.361))
		sun.append(pivot+arc*(.351+.169*u)*(.64+t*.247))
		sliver.append(pivot+arc*(.218-.492*tooth-.235*t))
	e.strip(trail,edge_points,e.fade(shade,k*.694))
	e.strip(sliver,edge_points,e.fade(e.HOT if warm else e.JADE if steel else e.RED,k*.755))
	e.strip(sun,edge_points,e.fade(high,k*.921))
	if not thin:
		Wash.fibre(e,trail,edge_points,e.fade(high,k*.889),seed)
		Wash.fibre(e,sliver,edge_points,e.fade(e.WHITE,k*.779),seed+3,true)
	Wash.curl(e,edge_points,e.WHITE,seed,.96*k,2.004)
	if thin:return
	Wash.curl(e,trail,high,seed+6,.726*k,1.54)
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
		var point=start.lerp(end,.122+.768*t)
		crescent(e,point,axis.rotated(-.438+t*.884),r*1.314,k,true)
		Wash.spray(e,point,-axis,r*1.672,t,k,seed,e.GOLD,5)
		e.glint(point,r*.724,e.ORANGE,k,axis.angle())
