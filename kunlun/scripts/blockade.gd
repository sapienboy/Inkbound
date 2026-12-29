extends RefCounted
## A cast is a union of red strips or discs. The split lane is always reachable from
## the activation point. Inner and outer edges are also the geometry used for damage.
const KINDS=["断竹","横江","火雨","落星","惊雷","十面"]
const TIPS=["走进青色缺口","移出两道赤浪","离开落火的圆圈","顺着星光避开交点","离开落雷点","从青色缺口突围"]
const TICKS=[.0,49.,52.,32.,28.,26.]
var mode=-1
var due=INF
var wait=.0
var life=.0
var tail=.0
var gaps=[]
var lines=[]
var circles=[]
var cycle=0
var triggered=0
var evaded=0
var hurt=0
var center=Vector2.ZERO

func restart(b):
	mode=-1
	due=b.time+17.8 if b.chapter>0 else INF
	wait=.0
	tail=.0
	cycle=0
	lines.clear()
	gaps.clear()
	circles.clear()

func pack_line(a:Vector2,end:Vector2,r:float):
	lines.append([a,end,r])

func place_break(at:Vector2,axis:Vector2,along:Vector2,half:float,depth:float):
	# The capsule tips project depth metres into the gap on each side.
	var clearance=maxf(half,depth+1.52)
	var l=at-axis*clearance
	var right=at+axis*clearance
	pack_line(l-axis*11.,l,depth)
	pack_line(right,right+axis*11.,depth)
	gaps.append([l+axis*depth,right-axis*depth,along,depth])

func begin(b,id:int):
	mode=id
	center=b.p
	var angle=b.travel+(.684 if cycle%2 else -.684)
	var axis=Vector2.from_angle(angle)
	var mid=b.opening(center,4.481,angle,.915)
	axis=center.direction_to(mid)
	if axis.length_squared()<.001:axis=Vector2.RIGHT
	var along=axis.orthogonal()
	gaps.clear()
	lines.clear()
	circles.clear()
	life=1.934 if id in [0,3,5] else 1.586
	match id:
		0:place_break(mid,axis,along,2.4,2.36)
		1:
			for s in [-1.,1.]:
				var q=center+along*(.735+s*1.441)
				pack_line(q-axis*11.,q+axis*11.,1.15)
		2:
			circles.append([center,2.46])
			for i in 5:
				var dir=axis.rotated(.968+i*1.113)
				circles.append([center+dir*5.884,1.866])
		3:
			place_break(mid,axis,along,2.713,1.671)
			pack_line(mid-along*3.,mid-along*12.,1.27)
			pack_line(mid+along*3.,mid+along*12.,1.27)
		4:
			circles.append([center,2.81])
			for i in [-1.,1.]:
				var q=center+along*i*4.39
				for j in range(-2,3):circles.append([q+axis*j*4.39,1.619])
		5:
			place_break(mid,axis,along,2.679,2.22)
			for j in [-1.,1.]:
				var q=center+along*j*5.185
				pack_line(q-axis*8.,q+axis*8.,1.048)
			circles.append([center-axis*4.5,2.11])
	# From the ferry onwards, cut across a straight run. Cover shortens
	# the warning itself. Never paint a new hit across the marked refuge.
	if b.chapter>=3:
		var look=Vector2.from_angle(b.travel)
		var bar=center+look*5.71
		var side=look.orthogonal()*8.23
		if absf((mid-bar).dot(look))>1.766 and not danger(mid) and not b.world.block(bar,.051,.7):
			var left=bar.lerp(bar-side,b.world.cast(bar,bar-side,.061,.731))
			var right=bar.lerp(bar+side,b.world.cast(bar,bar+side,.061,.731))
			var clear=left.distance_to(right)>3.14
			for g in gaps:
				var near=Geometry2D.get_closest_points_between_segments(left,right,g[0],g[1])
				if near[0].distance_squared_to(near[1])<1.82:clear=false
			if clear:pack_line(left,right,1.237)
	cycle+=1
	triggered+=1
	wait=life
	tail=.0
	b.sounds.append("alarm")
	b.notify(KINDS[id]+"　·　"+TIPS[id],1.4)

func danger(pos:Vector2)->bool:
	for item in lines:
		if Geometry2D.get_closest_point_to_segment(pos,item[0],item[1]).distance_squared_to(pos)<=item[2]*item[2]:return true
	for c in circles:
		if pos.distance_squared_to(c[0])<=c[1]*c[1]:return true
	return false

func step(b,dt:float):
	if wait>0.:
		wait=maxf(.0,wait-dt)
		if wait<=0.:
			var hp=b.hp
			if danger(b.p):b.hit_player(9 if b.chapter<4 else 11,(b.p-center).angle(),b.SLAM)
			if hp>b.hp:hurt+=1
			else:evaded+=1
			tail=.243
			b.sounds.append("quake")
			b.pause_hit(.174)
	elif tail>0.:
		tail=maxf(.0,tail-dt)
		if tail<=0.:mode=-1
	elif b.time>=due and b.chapter>0 and not b.boss and b.trial<0 and b.remaining>7.:
		if b.Road.next_event(b.chapter,b.trial_slot)-b.chap_time<5. and not b.event_seen:
			due=b.time+6.
			return
		# No overlapping trial or boss hazards. Late gates rotate through prior patterns.
		var section=mini(5,b.chapter)
		var index=section-1 if cycle%2==0 else (section+cycle)%6
		if b.chapter>=5 and cycle%3==0:index=5
		begin(b,index)
		due=b.time+TICKS[section]
