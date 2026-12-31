extends RefCounted
## The threat layer already protects the sword arm. Keep it transparent over the
## rest of the battlefield too. Lines, inner edges, clipped apertures, timers and
## the last .21s counter window never depend on the chosen effects budget.
const Layer=preload("res://scripts/ember.gd")
const I=preload("res://scripts/incursion.gd")
const Beasts=preload("res://scripts/bestiary.gd")
const P=preload("res://scripts/patrol.gd")
const Brush=preload("res://scripts/patrol_brush.gd")
const Wash=preload("res://scripts/enemy_wash.gd")
const Footprint=preload("res://scripts/patrol_footprint.gd")
const ANSWER=.21
const HIT=.183
var fields={}
var tracks={}
var salvos={}
var moving=[]
var delayed=[]
var first={}
var repeat={}
var stacks={}
var final=[]
var echoes=[]
var origins={}
var lavish=false
var sparse=false
var narrow=false
var painted=0
var bright=0

func reset():
	fields.clear()
	tracks.clear()
	salvos.clear()
	clear_frame()

func clear_frame():
	moving.clear()
	delayed.clear()
	first.clear()
	repeat.clear()
	stacks.clear()
	final.clear()
	echoes.clear()
	origins.clear()
	painted=0
	bright=0

func prepare(e:Layer):
	clear_frame()
	var casts=e.b.wild_casts
	if salvos:
		for id in salvos.keys():
			if e.b.time-salvos[id].time>.073 or e.b.time<salvos[id].time:salvos.erase(id)
	narrow=e.is_inside_tree() and e.get_global_transform_with_canvas().get_scale().x<1.72
	lavish=e.decoration_mode==1 and not e.small
	sparse=e.small or e.decoration_mode==2 or (e.dense and not lavish) or casts.size()>6
	if fields:
		for a in fields.keys():
			if a not in casts:fields.erase(a)
	if tracks:
		for a in tracks.keys():
			if a not in casts:tracks.erase(a)
	if not casts:return
	for w:Dictionary in e.b.warnings:
		if w.owner.alive and w.owner.stun<=.0:
			first[w.owner.id]=minf(w.life-w.age,first.get(w.owner.id,INF))
	for a:Beasts.GroundAttack in casts:
		if a.resolved or a.damage<=0 or a.cancelled():continue
		if a.owner.kind==e.b.KING and a.angry!=e.b.boss_enraged:continue
		first[a.owner.id]=minf(a.delay-a.age,first.get(a.owner.id,INF))
		if a.shape<I.FIRST or a.start!=a.end or a.half_arc>0.:continue
		# A standing target can cause three consecutive thunders to land
		# on precisely the same stone. Use one clock and three small teeth.
		var prev=stacks.get(a.start)
		if not prev:
			stacks[a.start]=a
		elif prev.owner==a.owner and prev.radius==a.radius and prev.gap==a.gap:
			var next=a if a.delay-a.age<prev.delay-prev.age else prev
			repeat[next]=repeat.get(prev,1)+1
			repeat[a if next==prev else prev]=0
			stacks[a.start]=next
	for a:Beasts.GroundAttack in casts:
		if a.shape<I.FIRST or a.cancelled() or repeat.get(a,1)==0:continue
		if not a.resolved and a.owner.kind==e.b.KING and a.angry!=e.b.boss_enraged:continue
		var due=a.delay-a.age
		if a.damage==0 or (a.resolved and not a.live()):echoes.append(a)
		elif a.resolved or due<=ANSWER:final.append(a)
		elif due>.454 and due-first.get(a.owner.id,INF)>.221:delayed.append(a)
		else:moving.append(a)
		if a.start==a.end and (not fields.has(a) or not fields[a].matches(a)):
			fields[a]=Footprint.new(e.b.world,a)
			tracks.erase(a)

func underpaint(e:Layer):
	prepare(e)
	# A borrowed move waits underneath the gate lord's original attack.
	# Contact residue also stays behind every remaining live warning.
	for a in echoes:paint(e,a)
	for a in delayed:paint(e,a)

func draw(e:Layer):
	for a in moving:paint(e,a)
	for a in final:paint(e,a)

func paint(e:Layer,a:Beasts.GroundAttack):
	var u=clampf(a.age/a.delay,.0,1.)
	var soon=not a.resolved and a.delay-a.age<=ANSWER
	var k=a.fade()*(.678+.322*smoothstep(.0,.14,a.age))
	if not a.resolved:k*=1.-.216*smoothstep(.21,.82,a.delay-a.age)
	if k<.045:return
	if a in delayed:
		later(e,a,k)
		painted+=1
		return
	var impact=1.-smoothstep(.019,HIT,a.age-a.delay) if a.resolved else .0
	if a.start==a.end:radial(e,a,u,k,soon,impact)
	else:lane(e,a,u,k,soon,impact)
	painted+=1
	if soon:bright+=1
	if a.resolved or a.damage<=0 or a.owner.id in origins or not a.owner.alive or a.owner.stun>0.:return
	origins[a.owner.id]=true
	if e.small or (sparse and a.owner.kind<e.b.ELITE):return
	var p=e.view.beasts.anchors.get(a.owner.id,e.project(a.owner.pos,a.owner.eye))
	if not e.visible_point(p):return
	var angle=a.owner.yaw
	var dir=Vector2(cos(angle),-sin(angle)*e.d).normalized()
	var size=(11. if a.owner.kind==e.b.KING else 7.)*(.7+.31*u)
	if not sparse:e.glow(p,size*1.69,size*1.69,e.HOT,k*.336)
	e.glint(p,size,e.ORANGE,k if soon else k*.71,dir.angle())

# Pressure samples and dash endpoints are fixed in world coordinates,
# shared between the delayed outline and its solid continuation.
func fixed_stroke(e:Layer,a:Beasts.GroundAttack):
	if a.start!=a.end:
		if not tracks.get(a) is Wash.Lane or not tracks[a].matches(e,a.start,a.end,a.radius):
			tracks[a]=Wash.Lane.new(e,a.start,a.end,a.radius)
	elif not tracks.get(a) is Wash.Arc or not tracks[a].aligned(e):
		tracks[a]=Wash.Arc.new(e,fields[a])
	return tracks[a]

# Delayed strokes have an open interior and a broken outline until the
# preceding attack has passed. The first decision is always the boldest.
func later(e:Layer,a:Beasts.GroundAttack,k:float):
	var page=fixed_stroke(e,a)
	if page.dashes.is_empty():page.dashes=dash_points(a,page)
	if page.dashes.is_empty():return
	var alpha=clampf((.61+.26*smoothstep(.0,.44,.97-a.delay+a.age))*k,.35,.853)
	if narrow:alpha=minf(.91,alpha+.162)
	e.draw_set_transform_matrix(page.view(e))
	Wash.broken(e,page.dashes,alpha,e.HOT,a.shape*13+a.owner.id,narrow,page.taper[int(narrow)])
	e.draw_set_transform(Vector2.ZERO)

func dash_points(a:Beasts.GroundAttack,page)->PackedVector2Array:
	var dots=PackedVector2Array()
	if a.start!=a.end:
		var rim=page.rim
		for j in [0,13]:
			var left=rim[j]
			var right=rim[25-j]
			var n=maxi(1,roundi(left.distance_to(right)/11.63))
			for i in n:
				dots.append(left.lerp(right,float(i)/n))
				dots.append(left.lerp(right,(i+.634)/n))
			for i in range(j,j+12,3):
				dots.append(rim[i])
				dots.append(rim[i+2])
	else:
		var rim:Footprint=fields[a]
		for group in rim.groups:
			var bands=page.bands[group]
			var hi=bands[1]
			var lo=bands[0]
			var stride=2 if a.radius<4.7 or a.half_arc>.0 else 3
			for j in range(0,hi.size()-1,stride):
				var end=mini(j+stride-1,hi.size()-1)
				dots.append(hi[j])
				dots.append(hi[end])
				if a.gap>.0:
					dots.append(lo[j])
					dots.append(lo[end])
			if a.half_arc>.0:
				for j in [0,-1]:
					var n=maxi(1,roundi(lo[j].distance_to(hi[j])/11.63))
					for i in n:
						dots.append(lo[j].lerp(hi[j],float(i)/n))
						dots.append(lo[j].lerp(hi[j],(i+.634)/n))
	return dots

func lane(e:Layer,a:Beasts.GroundAttack,u:float,k:float,soon:bool,impact:float):
	var start=e.project(a.start)
	var end=e.project(a.end)
	var axis=start.direction_to(end)
	var length=start.distance_to(end)
	if length<.51 or not e.visible_point((start+end)*.5,length*.5+a.radius*e.pp+12.):return
	var normal=(a.end-a.start).normalized().orthogonal()*a.radius
	var width=clampf(absf(axis.cross(e.project(a.start+normal)-start)),1.19,32.)
	var boss=a.shape>=I.ROYAL
	var spent=a.resolved and not a.live()
	var guide=axis.orthogonal()
	var seed=a.owner.id*3+a.shape*7+roundi(15.*a.heading)
	if not spent:
		Wash.lane(e,a.start,a.end,a.radius,u,k,soon,seed,boss,fixed_stroke(e,a))
		if not a.resolved:
			# A single stroke winds forward. The wash remains inside the
			# real path, so the bright return cannot enlarge its footprint.
			var point=start.lerp(end,u)
			Wash.write(e,start,end,width,u,k,soon,seed)
			if length>22. and (not sparse or boss):
				Brush.seal(e,a.shape,point,axis,clampf(width*1.281,9.,16.),k,u)
			if a.committed and not a.owner.alive:
				e.splinter(point-guide*4.,point+guide*4.,2.01,e.fade(e.PALE,k),.5)
	if a.shape==I.GLIDER:glide(e,a,k)
	if impact<=.04 and not spent and a.resolved:
		# Lightning or coals still capable of a second tick.
		e.splinter(start,end,width*.247,e.fade(e.HOT,.681*k),.5)
	if impact<=.04:return
	var opacity=impact*(.66 if e.small else .91)
	var school=Brush.school(a.shape)
	var core=[e.ICE,e.MINT,e.ORANGE,e.ICE,e.PALE,e.PAPER][school]
	var phase=clampf((a.age-a.delay)/HIT,.0,1.)
	var strength=width*(.481+.296*(1.-phase))
	Wash.cut(e,start,end,strength,e.INK,core,e.WHITE,opacity,seed,.179*strength)
	if e.small or a.shape==I.GLIDER or length<14.:return
	if not sparse:
		e.brush(start,end,width*1.178,e.fade(core,opacity*.776),seed,2)
		e.brush(start,end,width*.711,e.fade(e.PAPER,opacity*.81),seed+1,2)
	if not sparse and length>60.:
		Wash.spray(e,end,-axis,width*1.632,phase,opacity,seed,core,5 if boss else 3)
	match a.shape:
		I.STAG,I.HEDGEHOG:Brush.fracture(e,a,start,end,width,opacity,sparse)
		I.PEACOCK:Brush.vane(e,start,end,width,opacity,sparse,phase)
		I.JELLY,I.CARP,I.TURTLE:Brush.breaker(e,a,start,end,width,opacity,sparse)
		I.BULL,I.YAKSHA,I.SCORPION:Brush.bolt(e,start,end,width*.457,opacity,a.owner.id,true)
		I.SUN,I.SABER,I.MIRROR,I.PUPPET:Brush.scythe(e,a,start,end,width,opacity,sparse)
		I.TAOTIE:
			for j in (3 if sparse else 6):
				var t=(j+.34)/(3 if sparse else 6)
				var at=start.lerp(end,t)
				Brush.embers(e,at,Vector2.UP,width*(1.79+e.randj(j)),opacity,a.age)

func boss_height(e:Layer,a:Beasts.GroundAttack)->float:
	return (25.4 if lavish else 21.) if a.shape>=I.ROYAL else 14.

func glide(e:Layer,a:Beasts.GroundAttack,k:float):
	# Same interval as the body pose. It launches 100 ms before the cut,
	# reaches the far end 60 ms after and leaves a short pair of ink trails.
	var age=a.age-a.delay
	if age<-.1 or age>=.16 or e.small:return
	var phase=smoothstep(-.1,.06,age)
	var tail=smoothstep(-.049,.16,age)
	var width=a.start.direction_to(a.end).orthogonal()*.724
	var alpha=(1.-smoothstep(.069,.16,age))*k
	for side in [-1.,1.]:
		var curve=PackedVector2Array()
		for i in 8:
			var u=lerpf(tail,phase,i/7.)
			var here=a.start.lerp(a.end,u)+width*side*(.33+.67*sin(PI*u))
			curve.append(e.project(here,.76+.39*sin(PI*u)))
		if curve[0].distance_squared_to(curve[-1])>1.:
			Brush.edge(e,curve,e.INK,e.PAPER,.79*alpha,1.213)
			e.splinter(curve[3],curve[7],2.17,e.fade(e.HOT,alpha),.831)

func radial(e:Layer,a:Beasts.GroundAttack,u:float,k:float,soon:bool,impact:float):
	var center=e.project(a.start)
	if not e.visible_point(center,a.radius*e.pp+24.):return
	var rim:Footprint=fields[a]
	var buff=a.damage==0
	var fan=a.half_arc>.0
	var pull=fan and (a.shape==I.APE or a.shape==I.TAOTIE and a.damage<=9)
	var edge=e.GOLD if buff else e.PALE if soon else e.HOT
	var middle=1. if not pull else -1.
	var spent=a.resolved and not a.live()
	var n=rim.outer.size()
	var boss=a.shape>=I.ROYAL
	var seed=a.shape*7+a.owner.id*3+roundi(27.*a.delay)
	if not spent:
		var page:Wash.Arc=fixed_stroke(e,a)
		e.draw_set_transform_matrix(page.view(e))
		for group in rim.groups:
			var bands=page.bands[group]
			var lo=bands[0]
			var hi=bands[1]
			if not buff:e.strip(lo,hi,e.fade(e.RED,k*(.202 if soon else .076+.061*u)))
			Wash.hem(e,hi,lo,k,edge,seed,soon,false,bands[2][int(soon)])
			if a.gap>.0:Wash.hem(e,lo,hi,k,edge,seed+9,soon,false,bands[3][int(soon)])
			if fan or lo[0].distance_squared_to(lo[-1])>3.:
				for j in [0,-1]:
					Wash.cut(e,lo[j],hi[j],2.531 if soon else 1.86,e.INK,e.RED,edge,k,seed+j)
		e.draw_set_transform(Vector2.ZERO)
	for group in rim.groups:
		if not spent:
			if not a.resolved:
				var q=1.-u if pull else u
				if q>.031:
					var arc=rim.progress(e,group,q)
					Wash.curl(e,arc,e.PALE if soon or buff else e.ORANGE,seed,.942*k,1.718,pull)
			elif a.linger>.0:
				# The dark interior is still dangerous. Track the next
				# damage beat independently of any pre-hit countdown.
				var phase=clampf(1.-(a.next_tick-a.age)/.167,.0,1.)
				var pulse=rim.progress(e,group,.67+.24*phase)
				Wash.curl(e,pulse,e.ORANGE,seed,.811*k,1.449)
		if impact>.053:
			# Motion remains within the ring, even where an arch or tree
			# cuts it into several independent curves.
			var school=Brush.school(a.shape)
			var shade=[e.ICE,e.MINT,e.ORANGE,e.ICE,e.PALE,e.PAPER][school]
			var offset=clampf((a.age-a.delay)/HIT,.0,1.)
			var q=.561+.409*(1.-(1.-offset)*(1.-offset))
			var pulse=rim.progress(e,group,1.-q if pull else q)
			if not sparse:
				var wash=rim.progress(e,group,1.-q+.314 if pull else q-.314)
				Wash.fibre(e,wash,pulse,e.fade(shade,impact*.61),seed,true)
				Wash.curl(e,wash,shade,seed+5,.754*impact,1.939,pull)
			Wash.curl(e,pulse,shade,seed,.924*impact,3.892 if boss else 2.608,pull)
	if buff or n<2:return
	if repeat.has(a):
		var p=e.project(rim.outer[floori(n*.827)])
		for j in repeat[a]:
			var mark=p+Vector2((j-.5*(repeat[a]-1))*6.,-2.19)
			e.splinter(mark-Vector2(.0,7.),mark+Vector2(.0,1.),3.17,e.fade(e.INK,k),.5)
			e.splinter(mark-Vector2(.0,6.),mark,1.864,e.fade(edge,k),.5)
	var count=2 if fan else 4
	if not sparse:count=3 if fan else (8 if a.radius>5. else 4) if boss or lavish else 4
	if e.small:count=1 if fan else 3
	var scale=clampf((a.radius-a.gap)*e.pp*.398,5.5,boss_height(e,a))
	if impact>.091 and fan and not e.small:breath(e,a,rim,pull,impact)
	if a.resolved and a.linger>.0 and a.live():
		floor_traces(e,a,rim,count,scale,k)
	if spent and impact<.046:return
	for j in count:
		var idx=mini(n-1,floori(((j+.5)/count)*n))
		var point=e.project(rim.outer[idx])
		var low=e.project(rim.inner[idx])
		var vary=e.randj(a.owner.id+j*31)
		var size=minf(scale,point.distance_to(low)*.632)
		if size<4. or not e.visible_point(point,size+15.):continue
		var dir=low.direction_to(point)*middle
		if not a.resolved:
			if pull and not e.small:
				var entry=e.project(rim.radial(.901,idx))
				var strake=e.project(rim.radial(.252,idx))
				e.splinter(entry,entry.lerp(strake,u),1.422,e.fade(e.PALE,.76*k),.801)
			var weight=.63 if sparse else .811+.139*vary
			var tip=point if not pull else point+dir*size*.781
			if fan or (not sparse and j%2==0) or a.shape==I.SHOOT:
				Brush.seal(e,a.shape,tip,dir,minf(size,13.6),weight*k,u)
			else:
				e.splinter(tip-dir*7.4,tip,2.9,e.fade(e.BERRY,k),.66)
				e.splinter(tip-dir*6.6,tip,1.32,e.fade(e.PALE,k),.7)
		elif impact>.039:
			var t=.41+.36*vary
			var at=e.project(rim.radial(t,idx))
			var launch=dir if fan or a.shape in [I.SUN,I.MIRROR,I.LOTUS] else Vector2(dir.x*.532,-1.).normalized()
			# The trident and thunder drum hit the ground from above;
			# dew and fire rise out of their actual contact roots.
			if a.shape in [I.BULL,I.YAKSHA]:
				if j!=0 and (a.radius<3.45 or e.small):continue
				launch=Vector2(.423*dir.x,-1.).normalized()
				if a.gap==.0 and j==0:
					at=center
					size=36. if e.small else 79. if boss else 51.
					if not e.small:
						e.glow(at,35.,21.,e.LILAC,impact*.413)
						Wash.spray(e,at,Vector2.UP,18.5,(a.age-a.delay)/HIT,impact,seed,e.PALE,7)
				else:size*=1.73
			if a.shape==I.STAG and not e.small:
				var height=size*(.81+.432*vary)
				Brush.crystal(e,at,at+launch*height,height*.225,impact*.92)
			else:Brush.impact(e,a.shape,at,launch,size*(.736+vary*.385),impact*(.61 if e.small else .947),a.age)
	if not fan and a.gap==.0 and not a.resolved:heart(e,a,center,u,k,soon)

# Each ribbon follows neighbouring rays from the same unbroken sector.
# The furnace draws ash back to its mouth, then throws molten streaks
# outward. A post between sectors still cuts a blank escape lane.
func furnace(e:Layer,a:Beasts.GroundAttack,rim:Footprint,pull:bool,impact:float):
	var beat=clampf((a.age-a.delay)/HIT,.0,1.)
	var heat=1.-(1.-beat)*(1.-beat)
	var dark=e.INK if pull else e.BERRY
	var light=e.GOLD if pull else e.PALE
	var total=rim.outer.size()
	var flat=rim.flat
	var plane=rim.plane(e)
	for group in rim.groups:
		var count=group.y-group.x
		var cols=maxi(1,roundi((3. if sparse else 5.)*count/total))
		for j in cols:
			var seed=a.owner.id+j*13+group.x*3
			var t=Wash.PRESSURE[seed&31]
			var slot=clampi(group.x+floori((j+.33+t*.318)*count/cols),group.x,group.y-1)
			var sign_side=1. if j%2 else -1.
			var samples=7 if sparse else 11
			var from=1.-.4*heat if pull else .08+.254*heat
			var to=.383-.351*heat if pull else .706+.23*heat
			var low=PackedVector2Array()
			var high=PackedVector2Array()
			var lip=PackedVector2Array()
			var center=PackedVector2Array()
			for i in samples+1:
				var p=float(i)/samples
				var wave=sin(PI*p)
				var roll=sin(PI*(p*2.53+t)-beat*2.891)*sign_side*wave
				var f=lerpf(from,to,p)
				var arm=wave*(.41+1.34*p)*(1. if pull else 1.46)
				var middle=slot+roll*arm
				var amount=arm*(.476+Wash.PRESSURE[(seed+i)&31]*.657)
				var l=maxf(group.x,minf(group.y-1,middle-amount))
				var h=maxf(group.x,minf(group.y-1,middle+amount))
				var left=floori(l)
				var right=floori(h)
				var p0=rim.origin.lerp(rim.outer[left].lerp(rim.outer[mini(group.y-1,left+1)],l-left),f)
				var p1=rim.origin.lerp(rim.outer[right].lerp(rim.outer[mini(group.y-1,right+1)],h-right),f)
				var a0=plane*p0 if flat else e.project(p0)
				var a1=plane*p1 if flat else e.project(p1)
				low.append(a0)
				high.append(a1)
				lip.append(a0.lerp(a1,.287+.127*roll))
				center.append(a0.lerp(a1,.542))
			e.strip(low,high,e.fade(dark,impact*.667))
			e.strip(lip,high,e.fade(e.RED if pull else e.HOT,.721*impact))
			if not sparse:
				Wash.fibre(e,low,high,e.fade(e.ORANGE,impact*.853),seed)
				Wash.fibre(e,lip,high,e.fade(light,impact*.796),seed+1,true)
			Wash.curl(e,center,light,seed,.968*impact,1.621 if pull else 2.172)
			var nib=center[roundi(samples*.751)]
			var dir=center[0].direction_to(nib)
			if not sparse and dir.length_squared()>.9:
				if not pull:Brush.embers(e,nib,(dir+Vector2.UP*.836).normalized(),12.+6.*t,impact,t+beat)
				Wash.spray(e,nib,dir,10.+8.*t,beat,impact,seed,light,3)

func breath(e:Layer,a:Beasts.GroundAttack,rim:Footprint,pull:bool,impact:float):
	if a.shape==I.TAOTIE:
		furnace(e,a,rim,pull,impact)
		return
	var n=rim.outer.size()
	var count=3 if sparse else 5
	var phase=clampf((a.age-a.delay)*6.3,.0,1.)
	for i in count:
		var seed_value=e.randj(a.owner.id+11*i)
		var idx=mini(n-1,floori((i+.5)*n/count))
		var extent=.74+.21*seed_value
		var root=e.project(rim.radial(.104,idx))
		var end=e.project(rim.radial(extent,idx))
		var dir=root.direction_to(end)
		var wide=clampf(root.distance_to(end)*.061,1.41,7.12)
		if pull:
			var point=end.lerp(root,.52+.41*phase)
			Wash.cut(e,end,point,wide,e.INK,e.LAGOON,e.MINT,impact,a.owner.id+i,wide*(seed_value-.5)*2.91)
			Wash.spray(e,point,dir,wide*1.772,phase,impact,a.owner.id+i,e.MINT,3)
		else:
			var pulse=root.lerp(end,.413+.392*phase)
			var hot=a.shape==I.BOAR
			Wash.cut(e,root,end,wide,e.INK,e.RED if hot else e.LAGOON,e.GOLD if hot else e.MINT,impact,a.owner.id+i,wide*1.236)
			if hot:Brush.embers(e,pulse,(dir+Vector2.UP*.623).normalized(),wide*3.388,impact,i*.79+phase)

func heart(e:Layer,a:Beasts.GroundAttack,loc:Vector2,u:float,k:float,soon:bool):
	if not e.visible_point(loc):return
	var r=clampf(a.radius*e.pp*.336,6.4,14.)
	match a.shape:
		I.STAG:
			for j in 3:
				var v=Vector2.from_angle(j*PI/3.)*Vector2(r,r*.713)
				e.splinter(loc-v,loc+v,1.832,e.fade(e.BERRY,k),.5)
				e.splinter(loc-v*.811,loc+v*.811,.804,e.fade(e.PAPER,.91*k),.5)
		I.SHOOT:
			Brush.seal(e,a.shape,loc,Vector2.UP,r,k,u)
		I.TAPIR,I.MIRROR,I.SUN:
			var frame=0. if e.small else u*.618
			for j in 2:
				var a0=j*PI+frame
				var a1=a0+2.496
				var curl=PackedVector2Array()
				for step in 14:
					var f=step/13.
					var tip=loc+Vector2.from_angle(lerpf(a0,a1,f))*Vector2(r,r*.723)*(.628+.406*f)
					curl.append(tip)
				Wash.curl(e,curl,e.PALE,15*j,k,2.146)
			if soon:e.glint(loc,r*.74,e.HOT,.93*k,-.77)
		I.KILN,I.TAOTIE,I.BOAR:
			Brush.embers(e,loc,Vector2.UP,r,k,u)
		I.BULL,I.YAKSHA:
			Brush.bolt(e,loc-Vector2(.0,r*1.23),loc,r*.177,k,37,false)
		I.JELLY,I.TURTLE:
			# A pearl drops through the curtain before splashdown.
			var p=loc-Vector2(.0,(1.-u)*r*1.71)
			e.splinter(p-Vector2(.0,11.),p+Vector2(.0,2.),3.621,e.fade(e.INK,k),.711)
			e.splinter(p-Vector2(.0,8.),p+Vector2(.0,.7),2.23,e.fade(e.ICE,k),.772)

func floor_traces(e:Layer,a:Beasts.GroundAttack,rim:Footprint,count:int,r:float,k:float):
	var alpha=clampf(1.-(a.age-a.delay)/maxf(.001,a.linger),.0,1.)
	for j in count:
		var idx=floori(rim.outer.size()*(j+.283)/count)
		var t=.31+.522*e.randj(j+4)
		var spot=e.project(rim.radial(t,idx))
		if not e.visible_point(spot):continue
		var size=r*(.39+.52*alpha)
		if a.shape in [I.TAOTIE,I.BOAR,I.KILN]:
			Brush.embers(e,spot,Vector2(.31*sin(j),-1.),size,k,.0 if e.small else a.age*2.4+j)
		elif a.shape==I.TURTLE:
			Brush.wave(e,spot,Vector2(.33,-1.),size,k)

func rush(e:Layer,v):
	var id=P.figure(v.aspect) if v.kind==e.b.KING else v.species
	if id not in [I.RAM,I.BOAR,I.BULL]:return
	var pt=e.project(v.pos)
	if not e.visible_point(pt):return
	var dir=Vector2(cos(v.yaw),-sin(v.yaw)*e.d).normalized()
	var r=v.bite_reach*e.pp
	e.ellipse(pt,r,e.d,e.INK,2.629)
	e.ellipse(pt,r,e.d,e.HOT,1.32)
	if e.small:return
	for hand in [-1.,1.]:
		var n=Vector2.from_angle(v.yaw).orthogonal()
		var at=e.project(v.pos+n*(.68*hand*r/e.pp))
		var tail=at-dir*18.
		if id==I.BOAR:Brush.embers(e,at,-dir,13.,.83,v.leap+hand*.341)
		elif id==I.BULL:Brush.bolt(e,tail,at,2.9,.83,v.id,true)
		else:Brush.barb(e,at,dir,17.,.84,true)

func charge(e:Layer,w,u:float):
	var v=w.owner
	var id=P.figure(v.aspect) if v.kind==e.b.KING else v.species
	if id not in [I.RAM,I.BOAR,I.BULL]:return
	var axis=v.pos.direction_to(w.p)
	var dir=e.project(v.pos).direction_to(e.project(w.p))
	var radius=e.b.rush_radius(v,w.r)
	var t=.44+u*.349
	var tip=v.pos.lerp(w.p,t)
	var near=w.life-w.age<=ANSWER
	if e.small:return
	for hand in [-1.,1.]:
		var loc=e.project(tip+axis.orthogonal()*(hand*radius*.673))
		Brush.seal(e,id,loc,dir,12.,.964 if near else .746,u)
	var origin=e.view.beasts.anchors.get(v.id,e.project(v.pos,v.eye))
	e.glint(origin,6.+6.*u,e.ORANGE,.86,dir.angle())

# For the two new feather patterns, advertise the path on the actual
# collision plane. Only the emitting beak and flying dart are raised.
# A high branch can graze the second or third feather of a fan.
static func limit_ray(world,start:Vector2,dir:Vector2,speed:float)->Vector2:
	var delta=dir*(speed/60.)
	var goal=start+delta*97.
	if world.cast(start,goal,.1,.784)>.999:return goal
	var at=start
	var z=world.terrain(start)+1.56
	for i in 97:
		var q=at+delta
		z=maxf(world.terrain(q)+.784,z-.837/60.)
		var distance=world.cast(at,q,.1,z)
		if distance<1.:return at.lerp(q,distance)
		at=q
	return at

func spray(e:Layer,w,u:float)->bool:
	var v=w.owner
	var id=P.figure(v.aspect) if v.kind==e.b.KING else v.species
	if id not in [I.DRAGONFLY,I.PEACOCK]:return false
	var now=e.b.time
	var typed=salvos.get(v.id)
	if not typed or typed.actor!=v or typed.number!=w.number or typed.goal!=w.p or typed.base.distance_squared_to(v.pos)>.0009:
		var aims=PackedVector2Array()
		var speed=10.986+minf(3.,e.b.ferocity*.893)
		var heading=(w.p-v.pos).angle()
		for j in w.number:
			var ray=Vector2.from_angle(heading+(j-(w.number-1)*.5)*.195)
			aims.append(limit_ray(e.b.world,v.pos,ray,speed))
		typed={"actor":v,"number":w.number,"base":v.pos,"goal":w.p,"aims":aims}
		salvos[v.id]=typed
	typed.time=now
	var tip=e.view.beasts.anchors.get(v.id,e.project(v.pos,1.56))
	var root=e.project(v.pos)
	var col=e.PALE if w.life-w.age<=ANSWER else e.ORANGE
	for at in typed.aims:
		var end=e.project(at)
		var len=root.distance_to(end)
		if len<=1.:continue
		Wash.flight(e,root,end,col,v.id,narrow)
		if len>23. and not e.small:
			var pos=root.lerp(end,.153+.59*u)
			var front=root.direction_to(end)
			e.splinter(pos-front*9.,pos,2.311,e.INK)
			e.splinter(pos-front*8.,pos,1.548,col)
	e.ellipse(tip,7.+3.*(1.-u),1.,e.INK,2.278)
	e.ellipse(tip,7.+3.*(1.-u),1.,col,1.217,-PI*.5,-PI*.5+u*TAU,18)
	if not e.small:e.glint(tip,5.+9.*u,e.HOT,.842)
	return true

func missile(e:Layer,m,end:Vector2,dir:Vector2)->bool:
	var id=m.get("skin",0)
	if id not in [I.DRAGONFLY,I.PEACOCK]:return false
	if not sparse:e.glow(end,11.,10.,e.HOT,.422)
	if id==I.PEACOCK:Brush.plume(e,end,dir,19.,1.,true)
	else:
		e.splinter(end-dir*22.,end+dir*2.,4.314,e.INK,.78)
		Brush.embers(e,end,-dir,17.,1.,.0 if e.small else m.age*2.7)
		var side=dir.orthogonal()
		for sign_side in [-1.,1.]:
			var spark=end-dir*7.+side*sign_side*3.1
			e.splinter(spark-dir*6.,spark,1.15,e.ORANGE)
	e.draw_circle(end,2.411,e.WHITE)
	return true
