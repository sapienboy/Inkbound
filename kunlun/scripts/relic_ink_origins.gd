extends RefCounted
## Six founding weapons. The item is a source for the gesture. The real
## projectile, contact and hazard passes remain responsible for hit positions.
const Silk=preload("res://scripts/relic_ink_silk.gd")
const GAP=[.176,.207,.185,.342,.22,.286]
# Measured offsets from the centre of a 112 px Blender cel to its open end.
const SPOUT=[Vector2(24,-34),Vector2(29,-31),Vector2(34,-27),Vector2(36,-23),
	Vector2(37,-22),Vector2(36,-23),Vector2(34,-27),Vector2(30,-31),
	Vector2(23,-34),Vector2(17,-37),Vector2(12,-39),Vector2(8,-40),
	Vector2(7,-40),Vector2(8,-40),Vector2(12,-39),Vector2(17,-37)]
const CLAPPER=[Vector2(-4,32),Vector2(-7,32),Vector2(-12,30),Vector2(-14,29),
	Vector2(-14,29),Vector2(-14,29),Vector2(-12,30),Vector2(-8,32),
	Vector2(-4,32),Vector2(-1,34),Vector2(3,34),Vector2(6,33),
	Vector2(6,33),Vector2(6,33),Vector2(3,34),Vector2(0,33)]

static func case_blades(f,mouth:Vector2,axis:Vector2,stage:int,age:float,k:float,detail:bool):
	# Two beats to draw. The real swarm launches on beats three through
	# eight and the ninth folds the swords into the finishing cut.
	var draw=smoothstep(.0,.46,age)
	var fold=smoothstep(1.31,1.53,age)
	var split=(1.-fold)*(.08+.37*draw)
	var force=1.-smoothstep(.0,.177,age-(.116+maxi(0,stage-1)*GAP[0])) if stage>=3 else .0
	var front=axis.rotated(.118*(1.-draw))
	for i in range(-1,2):
		var dir=front.rotated(i*split)
		var side=dir.orthogonal()
		var hilt=mouth-side*float(i)*4.4
		var length=(18.+23.*draw+9.*force)*(1.-absf(i)*.22)
		if stage>=9:length=54. if i==0 else 9.
		var tip=hilt+dir*length
		var guard=hilt+dir*2.1
		var edge=hilt.lerp(tip,.3)+side*2.6
		f.splinter(hilt-dir,tip+dir*1.6,3.81,f.fade(f.INK,k),.32)
		f.tri(hilt,edge,tip,f.fade(f.MINT,k))
		f.tri(hilt,edge-side*5.2,tip,f.fade(f.JADE,k))
		f.splinter(hilt,tip,.9,f.fade(f.WHITE,k),.54)
		f.splinter(guard-side*5.8,guard+side*5.8,1.44,f.fade(f.GOLD,k),.5)
		if detail and i!=0:
			Silk.ribbon(f,hilt-dir*6.,guard+side*i*19.,tip+dir*(8.+force*11.),2.3,f.SPARKS[0],k*.83,i)
	if stage>=3:f.glint(mouth,5.+9.*force,f.MINT,k,axis.angle())

static func bolt(f,a:Vector2,z:Vector2,power:float,k:float,seed:int):
	# The sign changes with the stroke, not with display refresh. Secondary
	# forks branch from actual vertices and taper in the same direction.
	var axis=a.direction_to(z)
	if axis==Vector2.ZERO:return
	var side=axis.orthogonal()
	var points=PackedVector2Array([a])
	for j in range(1,7):
		var v=(f.randj(seed*31.+j*5.73)-.5)*15.*power
		points.append(a.lerp(z,j/7.)+side*v)
	points.append(z)
	f.draw_polyline(points,f.fade(f.SPARKS[1][0],k),5.24*power)
	f.draw_polyline(points,f.fade(f.LILAC,k),3.32*power)
	f.draw_polyline(points,f.fade(f.WHITE,k),1.26*power)
	if f.simple or f.small:return
	var end=points[4]+side*11.*power+axis*4.
	f.splinter(points[4],end,1.31,f.fade(f.LILAC,k))
	f.splinter(end,end+axis*11.-side*3.,.76,f.fade(f.WHITE,k))

static func thunder(f,at:Vector2,stage:int,phase:float,k:float,detail:bool):
	var blow=1.-smoothstep(.07,.88,phase)
	var rise=20.+blow*(35. if stage<7 else 69.)
	var edge=at-Vector2(0.,12.)
	for i in [-1.,1.]:
		var z=edge+Vector2(i*(21.+9.*phase),-rise*.46)
		bolt(f,edge,z,.81,k*(.52+blow*.48),stage*3+int(i))
	if detail and stage<8:
		bolt(f,edge-Vector2(5.,rise),edge,1.18,k*blow,stage*23)
		# Each charge already carries the target selected by blade.gd.
		# Never draw a chain to a dead target or connect across the hero.
		var left=2
		for e in f.surface_events:
			if e.id!=1 or e.name!="charge" or not e.big:continue
			var loc=f.project(e.p,.18)
			if not f.visible_point(loc,43.) or loc.distance_squared_to(f.project(f.b.p,1.))<841.:continue
			var p=clampf((e.age-f.lag)/e.life,.0,1.)
			var w=9.+p*6.
			for j in [-1.,1.]:
				var stem=loc+Vector2(j*w,-3.)
				f.brush(stem,stem+Vector2(-j*6.,-11.*p-8.),2.1,f.fade(f.LILAC,k),int(j+stage))
				f.splinter(stem,stem+Vector2(-j*4.,-11.*p-7.),.78,f.fade(f.WHITE,k))
			left-=1
			if left==0:break
	f.glint(at+Vector2(.0,7.),7.+blow*9.,f.LILAC,k,.0)

static func scythes(f,at:Vector2,axis:Vector2,stage:int,phase:float,k:float,detail:bool):
	var a=axis.angle()
	var stroke=smoothstep(.0,.75,phase)
	var end=stage>=8
	var palette=[f.BERRY,f.HOT,f.PALE]
	for hand in [-1.,1.]:
		var angle=a+PI+hand*(.42+stroke*.81)
		var radius=23.+8.*stroke
		Silk.arc(f,at,radius,.934,angle,hand*2.17,4.5,palette,k)
	if f.b.echo_marks.is_empty():return
	# Scars can have their own facing. Keep the curved accent short and
	# aligned with that individual lash, even when the hero has turned.
	var shown=0
	var marks=f.b.echo_marks
	for i in range(marks.size()-1,-1,-1):
		if shown>=(3 if end and detail else 1):break
		var point=f.project(marks[i][0],.876)
		if point.distance_squared_to(f.project(f.b.p,1.))<665.:continue
		var angle=marks[i][1]
		var dir=Vector2(cos(angle),-sin(angle)*f.d).normalized()
		var hand=1. if i%2 else -1.
		var v=dir.orthogonal()*hand
		var len=24.+16.*stroke
		var left=point-v*len
		var right=point+v*len
		var lift=dir*(27. if end else 20.)
		Silk.ribbon(f,left,point+lift,right,4.4 if end else 3.6,palette,k*(1.-phase*.68),hand)
		if end and detail:f.brush(point-dir*14.,point+dir*19.,1.41,f.fade(f.WHITE,k),i,1)
		shown+=1

static func knell(f,pivot:Vector2,root:Vector2,stage:int,phase:float,k:float,detail:bool):
	if stage==0:return
	# Three copper waves compress. The fourth travels outwards.
	var outward=stage>=4
	var p=smoothstep(.0,1.,phase)
	var reach=18.+(p if outward else 1.-p)*(83. if outward else 45.)
	var center=root.lerp(pivot,.73*p if not outward else .31*(1.-p))
	var pulse=k*(1.-smoothstep(.58,1.,phase))
	var palette=f.SPARKS[3]
	for i in 3:
		var angle=TAU*i/3.+(.29 if outward else -.72)*p
		Silk.arc(f,center,reach,.42,angle,1.77,6.7 if outward else 4.7,palette,pulse)
		if not detail:continue
		var n=angle+1.32
		var edge=Vector2(cos(n),sin(n)*.42)
		var at=center+edge*reach
		Silk.leaf(f,at,Vector2.UP,4.5+3.*(1.-p),2.14,palette[1],f.PALE,pulse)
		f.splinter(at,at-Vector2(1.,11.+5.*p),.74,f.fade(f.PALE,pulse))
	if detail and outward:
		Silk.arc(f,center,reach*.78,.42,phase*.43,4.83,2.838,palette,pulse)
	f.glint(pivot,4.+8.*(1.-phase),f.GOLD,k,.0)

static func gourd(f,mouth:Vector2,dir:Vector2,stage:int,phase:float,k:float,detail:bool):
	var palette=[f.BERRY,f.HOT,f.GOLD]
	var phase_start=stage<2
	var warm=(.29 if phase_start else 1.-smoothstep(.27,.97,phase)*.57)
	var reach=(18. if phase_start else 39.+16.*phase)
	var n=5 if detail else 3
	for i in n:
		var j=i-(n-1.)*.5
		var angle=j*(.23 if detail else .26)
		var leg=dir.rotated(angle)
		var offset=leg.orthogonal()*(sin(phase*TAU+j*2.1)*4.+j*3.)
		var flicker=1.+.11*sin(phase*TAU+j*1.79)+(.12 if i==1 else .0)
		var end=mouth+leg*reach*(1.-.176*absf(j))*flicker+offset
		var bridge=mouth.lerp(end,.57)-offset*1.31
		if i==1:f.brush(mouth-Vector2(.0,1.),end+leg*3.,4.361,f.fade(f.HOT,k*warm),stage,1)
		Silk.ribbon(f,mouth,bridge,end,9.6-2.17*absf(j),palette,k*warm)
		if detail and i%2==0:
			f.flame_tip(end,-leg*18.,3.8,k*warm,j*.313+phase)
			Silk.leaf(f,end+leg*(2.+14.*phase),leg,4.9,1.42,f.HOT,f.PALE,k*warm)
	f.glint(mouth,7.+5.*warm,f.GOLD,k,dir.angle())

static func mirror(f,root:Vector2,stage:int,age:float,k:float,detail:bool):
	var remaining=age-(.116+floorf(maxi(0,stage-1)*.5)*.572)
	var phase=clampf(remaining/.572,.0,1.)
	var breakage=smoothstep(1.54,1.64,age)
	var lift=smoothstep(.0,.23,age)
	var base=1.-smoothstep(.18,.83,phase)
	var reach=(32.+phase*24.+34.*breakage)*lift
	var palette=f.SPARKS[5]
	var count=8 if detail else 5
	for j in count:
		var a=j*TAU/count+.19*age
		var axis=Vector2(cos(a),sin(a)*f.d)
		var foot=root+axis*reach
		var weight=sin(1.28+j*2.61)*.21+.74
		var direction=(axis*.42+Vector2.UP).normalized()
		var rise=(8.+14.*base)*weight*lift
		var pos=foot+direction*(rise*.57+breakage*20.)
		# The open front rim leaves the player's feet visible.
		if foot.distance_squared_to(root)<294. or axis.y>.31 and absf(axis.x)<.49:continue
		Silk.leaf(f,pos,direction,rise*.73,4.6*weight,palette[1],f.ICE,k)
		if detail:
			var side=direction.orthogonal()
			Silk.leaf(f,foot+side*5.,(direction+side*.81).normalized(),rise*.41,2.51,f.LAGOON,f.WHITE,k)
			f.splinter(foot-side*6.,foot+side*9.,1.07,f.fade(f.WHITE,k))
			if j%3==0:f.glint(pos+direction*rise*.59,6.*base,f.ICE,k)
