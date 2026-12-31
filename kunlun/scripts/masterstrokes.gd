extends RefCounted
## The 16-pose Blender atlas belongs to the world pass. A cast grows out of
## its own ink bed. No overlays or damage events are created by this pass.
const FILM=preload("res://assets/gear/ancestral.png")
const Silk=preload("res://scripts/relic_ink_silk.gd")
const Roots=preload("res://scripts/relic_ink_origins.gd")
const Relics=preload("res://scripts/relic_ink_heirlooms.gd")
const SIZE=[56.,53.,54.,56.,51.,58.,52.,48.,52.,58.,52.,62.,49.,54.,54.,53.,55.,70.]
const HEIGHT=[27.,48.,29.,42.,32.,50.,33.,34.,38.,28.,35.,33.,28.,35.,34.,28.,47.,32.]
const OFFSET=[44.,31.,46.,41.,44.,29.,42.,44.,40.,45.,41.,47.,40.,43.,44.,43.,22.,48.]

func prop(f,id:int,at:Vector2,diameter:float,view:int,roll:float,k:float):
	if diameter<3. or k*f.amount<.033 or not f.visible_point(at,diameter*.5):return
	# Snap to the final buffer, never to the 640-unit drawing grid.
	f.draw_set_transform((at*f.precision).round()/f.precision,roll)
	var target=Rect2(Vector2.ONE*(-diameter*.5),Vector2.ONE*diameter)
	f.draw_texture_rect_region(FILM,target,Rect2(posmod(view,16)*112,id*112,112,112),f.fade(Color.WHITE,k))
	f.draw_set_transform(Vector2.ZERO)

static func pose(id:int,u:float,age:float,low:bool)->int:
	if low:return 0
	# The mirror turns edge-on only between impacts. The fan opens before
	# the gusts depart. Flipbook poses wrap at the same angle as frame zero.
	match id:
		3:return posmod(roundi((age-.116)*8./.342)+4,16)
		5:return posmod(roundi((age-.116)*16./.572),16)
		11:return posmod(roundi(12.+smoothstep(.0,.26,age)*8.+2.*sin(4.87*age)),16)
		_:return posmod(roundi(u*16.),16)

static func tilt(id:int,cel:int,front:Vector2,side:float,t:float,u:float,dip:float)->float:
	match id:
		0:return side*.16-.17
		1:return side*(.118-.135*dip)
		2:return side*(.78-1.36*u)
		3:return -.22+side*.19*cos((t-.116)*PI/.342)
		4:
			var aim=front
			if t>1.22:aim=aim.rotated(side*PI*smoothstep(1.22,1.434,t))
			return aim.angle()-Roots.SPOUT[cel].angle()
		6:return -.37+side*.108*dip
		9:return side*TAU*u*1.73
		11:return .53*side+.71*side*sin(t*4.82)
		15:return side*.267*sin(t*3.23)
		17:return .36+.113*sin(t*3.55)
	return side*(.12-.19*dip)

static func bed(f,root:Vector2,at:Vector2,pigments:Array,r:float,hand:float,k:float,detail:bool):
	var foot=Vector2(at.x,root.y+2.)
	# One trailing bank bends back into the lower rim. Thin strokes are
	# suppressed before a counter, leaving the silhouette and its socket.
	var pigment=f.fade(f.INK,k*.581)
	f.splinter(foot-Vector2(r*.82,0.),foot+Vector2(r*.81,0.),r*.13,pigment,.64)
	var corner=at+Vector2(hand*r*.17,r*.37)
	var bend=foot+Vector2(hand*r*.807,(at.y-root.y)*.44)
	var start=foot-Vector2(hand*r*.61,.0)
	Silk.ribbon(f,start,bend,corner,r*.219,pigments,k*.874,hand)
	f.brush(start.lerp(foot,.21),foot+Vector2(hand*r*.54,-2.),r*.114,f.fade(pigments[1],k*.78),2,2)
	if detail:
		var seam=Vector2(hand*5.,1.)
		Silk.ribbon(f,start+seam,bend+seam*2.,corner+seam,r*.067,pigments,k*.74,hand)
		f.glow(at,r*1.28,r*1.17,pigments[1],k*.394)

func show(f):
	var b=f.b
	var id=b.ultimate_id
	if b.ultimate<=.0 or id<0 or id>=18:return
	# Read the same accelerated cast clock and strike index as Battle.
	# Never let an interpolation sample on the previous beat reset a pulse.
	var rate=1. if b.volley.size()==1 else clampf(1.17+.22*b.volley.size(),1.,5.26)
	if not b.in_volley and b.chain_index==0 and b.volley.size()==2 and b.second_break_id>=0 and b.time-b.respond_at<=.92:rate=3.81
	var t=clampf(1.64-b.ultimate-f.lag*rate,.0,1.64)
	var stage=b.ultimate_tick
	var gap=Roots.GAP[id] if id<6 else .218
	var phase=clampf((t-.116-gap*maxi(0,stage-1))/gap,.0,1.)
	var u=t/1.64
	var begin=smoothstep(.0,.119,t)
	var end=smoothstep(1.468,1.64,t)
	var alpha=begin*(1.-end)
	if alpha<.037:return
	var pressure=f.urgent or f.ink_tense or b.breach_live or (b.patrol_live and b.wild_casts.size()>0)
	var cascade=b.volley.size()>2
	var reduced=f.small or f.simple
	var detail=not reduced and not pressure and (f.lavish or (not f.dense and not cascade))
	var dip=smoothstep(.0,.19,phase)*(1.-smoothstep(.19,.882,phase)) if stage>0 else .0
	if reduced or cascade:dip=.0
	var cel=pose(id,u,t,f.small)
	var front=Vector2(cos(b.primary_angle),-sin(b.primary_angle)*f.d).normalized()
	var side=1. if front.x<.0 else -1.
	var pivot=b.p if id in [5,16] else b.origin
	var root=f.project(pivot,.14)
	var height=HEIGHT[id]
	var offset=OFFSET[id]*side
	var roll=tilt(id,cel,front,side,t,u,dip) if not f.small or id==4 else .0
	var zoom=clampf(f.pp/20.,.81,1.06)
	var scale=(.79 if reduced else .81 if cascade else 1.)*zoom
	var reveal=.77+.23*begin-.17*end
	var rise=.0 if reduced else sin(PI*u)
	var size=SIZE[id]*scale*reveal
	var at=root+Vector2(offset+side*(rise*4.+dip*2.),-height-rise*4.+dip*3.)*zoom
	if id==1:at.y+=dip*5.
	if id==4:
		# Keep the raised spout outside the wielder's head, then move it
		# around the shoulder with the actual returning slash on beat seven.
		var turn=smoothstep(1.22,1.434,t)
		var aim=front.rotated(side*PI*turn)
		var guard=aim.orthogonal()*side*lerpf(-27.,27.,turn)
		at=root+((aim*(35.-dip*3.)+guard)-Vector2(0.,21.))*zoom
	if id==12:at.y+=7.
	if id==16:at=root-Vector2(0.,height+rise*7.)*zoom
	if id==9 and not reduced:at+=Vector2(side*6.*sin(TAU*u),-10.*cos(TAU*u))
	if not f.visible_point(at,148.):return
	# The hero can walk through the original casting spot. Wash the crest
	# out before it crosses the actual head, but leave all hits untouched.
	var head=f.project(b.p,1.12)
	var room=smoothstep(10.,size*.44+13.,head.distance_to(at))
	var weight=alpha*(.57 if pressure else .78 if cascade else .89 if reduced else .987)
	var before=f.amount
	f.amount=before*weight
	var opacity=.17+.83*room
	var palette=f.SPARKS[id]
	if id!=16:
		var bank=at.x-root.x
		var gate=smoothstep(6.,22.,absf(bank))
		if gate>.03:bed(f,root,at,palette,size*.516,signf(bank),opacity*gate,detail)
	var axis=Vector2.from_angle(roll-.991)
	match id:
		0:Roots.case_blades(f,at+axis*size*.154,axis,stage,t,opacity,detail)
		1:Roots.thunder(f,at,stage,phase,opacity,detail)
		2:Roots.scythes(f,at,front,stage,phase,opacity,detail)
		3:
			var clapper=at+Roots.CLAPPER[cel].rotated(roll)*size/112.
			Roots.knell(f,clapper,root,stage,phase,opacity,detail)
		4:
			var mouth=Roots.SPOUT[cel].rotated(roll)
			Roots.gourd(f,at+mouth*size/112.,mouth.normalized(),stage,phase,opacity,detail)
		5:Roots.mirror(f,root,stage,t,1.,detail)
		6:Relics.crossbow(f,at+axis*size*.14,axis,t,opacity,detail)
		7:Relics.pearl(f,at,size,t,opacity,detail)
		8:Relics.mountain(f,at,size,t,opacity,detail)
		9:Relics.axe(f,at,roll,size,opacity,detail)
		10:Relics.crane(f,at,t,opacity,detail)
		11:Relics.fan(f,at,roll,size,t,opacity,detail)
		12:Relics.blossom(f,at,size,t,opacity,detail)
		13:Relics.clasp(f,at,size,t,opacity,detail)
		14:Relics.stones(f,at,size,t,opacity,detail)
		15:Relics.ink_dragon(f,at,roll,size,t,opacity,detail)
		16:Relics.silk_canopy(f,at,size,t,opacity,detail)
	prop(f,id,at,size,cel,roll,opacity)
	if id==17:
		# The lute's model turns around its long axis in the source atlas.
		var incline=roll-.758+.148*sin(cel*TAU/16.)
		Relics.zither(f,at,Vector2.from_angle(incline),size,t,opacity,detail)
	if detail and t<.41:
		f.glint(at-Vector2(size*.13,size*.21),7.4,palette[2],opacity*(1.-t/.41),roll)
	f.amount=before
