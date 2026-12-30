extends RefCounted
## Place stable callouts in chart coordinates. The player, marked locations,
## side trails and the compass all own space, including when sharing a point.
const SCALE=Vector2(2.39,-1.681)
const RECT=Rect2(175.,191.5,740.,520.)
const TAG=Vector2(97.,47.)
const ROUTE=Vector2(87.,46.)
const OPTIONS=[Vector2(0,-1),Vector2(0,1),Vector2(-1,0),Vector2(1,0),Vector2(1,-1),Vector2(-1,-1),Vector2(-1,1),Vector2(1,1)]
static func placement(center:Vector2,dim:Vector2,avoid:Array)->Rect2:
	var safe=RECT.grow(-9.)
	var pick=Rect2(center-dim*.5,dim)
	var best=INF
	for step in [0.,22.,48.,74.,101.,146.,197.]:
		for dir in OPTIONS:
			var at=center+(dim*.5+Vector2.ONE*(11.+step))*dir
			var r=Rect2((at-dim*.5).clamp(safe.position,safe.end-dim),dim)
			var score=.0
			for protected in avoid:
				if r.intersects(protected):score+=protected.intersection(r).get_area()+20.
			if score==.0:return r
			if score<best:
				pick=r
				best=score
	return pick

static func medallions(person:Vector2,points:Array)->Array:
	var pins=[]
	var dot=RECT.get_center()+person*SCALE
	for point in points:
		var at=RECT.get_center()+point*SCALE
		if dot.distance_squared_to(at)<54.*54.:
			# Keep the red player marker and the entire hit area separate.
			# Shift inward along the open side of the chart.
			var to_center=(RECT.get_center()-at).normalized()
			var d=dot.direction_to(at)
			if d.dot(to_center)<.15:
				d=to_center.orthogonal()*(-1. if d.dot(to_center.orthogonal())<0. else 1.)
			at=dot+d*56.
			if not RECT.grow(-31.).has_point(at):at=dot+to_center*56.
		pins.append(at)
	return pins

static func compose(person:Vector2,sites:Array,routes:Array,pins:Array=[],sand:Array=[])->Array:
	var origin=RECT.get_center()
	var dot=origin+person*SCALE
	var avoid=[Rect2(dot-Vector2.ONE*22.,Vector2.ONE*44.),Rect2(RECT.position,Vector2(52.,53.))]
	for pin in pins:avoid.append(Rect2(pin-Vector2.ONE*32.,Vector2.ONE*64.))
	for mark in sand:avoid.append(Rect2(mark-Vector2.ONE*21.,Vector2.ONE*42.))
	var anchors=[]
	for point in sites+routes:
		var at=origin+point*SCALE
		anchors.append(at)
		avoid.append(Rect2(at-Vector2.ONE*8.,Vector2.ONE*16.))
	var boxes=[]
	for i in anchors.size():
		var size=TAG if i<sites.size() else ROUTE
		if i==0:size=Vector2(75.,34.)
		var box=placement(anchors[i],size,avoid)
		avoid.append(box.grow(5.))
		boxes.append(box)
	return boxes
