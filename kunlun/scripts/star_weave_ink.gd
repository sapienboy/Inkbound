extends RefCounted
## The second page borrows its geometry from the actual reactions. At rest a
## star is a dash target. A straight hit fills its lane on the very first frame.
## Only a diving bird takes time to reach the point where damage will land.
const Book=preload("res://scripts/lineage.gd")
const Silk=preload("res://scripts/relic_ink_silk.gd")
const SKY=Vector2(.0,-1.)
const FLANKS=[-1.,1.]

static func along(a:Vector2,z:Vector2)->Vector2:
	return a.direction_to(z) if a.distance_squared_to(z)>.25 else Vector2.RIGHT

static func star(s,p:Vector2,r:float,k:float,angle:float):
	var up:Vector2=Vector2.from_angle(angle)*r
	var side:Vector2=up.orthogonal()*.61
	s.splinter(p-up*.73,p+up,1.9,s.fade(s.INK,k),.42)
	s.splinter(p-side,p+side,1.65,s.fade(s.INK,k),.5)
	s.splinter(p-up*.73,p+up,1.14,s.fade(s.GOLD,k),.42)
	s.splinter(p-side,p+side,.82,s.fade(s.PALE,k),.5)
	s.splinter(p-up*.42,p+up*.59,.76,s.fade(s.WHITE,k),.42)

static func primed(s,pressure:bool):
	var w=s.b.weave
	if not w.routes.stars or w.ready[Book.STAR]>s.b.time:return
	s.amount=.47 if pressure else .89
	for mark in w.routes.stars:
		var p:Vector2=s.project(mark.p,.057)
		if not s.visible_point(p,12.):continue
		var age:float=s.b.time-mark.born
		var k:float=clampf((w.routes.STAR_AGE-age)*2.3,.0,1.)
		var near:bool=mark.p.distance_squared_to(s.b.p)<w.routes.STAR_NEAR*w.routes.STAR_NEAR
		var size:float=7.2 if near else 5.84
		if not near:k*=.751
		if not pressure and not s.simple:
			s.glow(p,size*1.85,size*1.34,s.GOLD,.44*k)
			Silk.arc(s,p,size*1.37,s.d,-2.23,3.81,1.89,[s.INK,s.GOLD,s.PALE],k)
		star(s,p,size,k,-1.369)
	s.amount=1.

# Keep the loaded edge and the split edge on the same Bézier. The two rows
# of pressure follow the paper as the entire mark contracts, even on pause.
const INK_LOAD=[.07,.37,.77,.85,.53,1.11,.93,1.12,.88,.49,.51,.22,.0]
const DRY_LOAD=[.0,.13,.27,.78,.86,.92,.29,.73,1.,1.19,.58,.57,.0]
static func stroke(s,a:Vector2,h:Vector2,z:Vector2,r:float,colors:Array,k:float,tag:int,lean:float=1.):
	if k*s.amount<.04 or r<.28 or a.distance_squared_to(z)<1.:return
	# During a warning, keep one dark bank and the paper light. Share
	# the same six pressure landmarks instead of drawing smooth ribbons.
	var spare:bool=s.small or s.simple or s.amount<=.5
	var segments:int=6 if spare else 12
	var body:=PackedVector2Array()
	var dry:=PackedVector2Array()
	var fold:=PackedVector2Array()
	var edge:=PackedVector2Array()
	dry.resize(segments+1)
	fold.resize(segments+1)
	edge.resize(segments+1)
	if not spare:body.resize(segments+1)
	var d0:Vector2=h-a
	var d1:Vector2=z-h
	for j:int in segments+1:
		var offset:int=j*2 if spare else j
		var t:float=offset/12.
		var n:Vector2=d0.lerp(d1,t).orthogonal().normalized()*(lean*r)
		var p:Vector2=a+d0*t*(2.-t)+d1*t*t
		var left:float=INK_LOAD[offset]
		var right:float=DRY_LOAD[offset]
		dry[j]=p-n*(right*1.22+left*.41)
		fold[j]=p+n*left*.19
		edge[j]=p+n*(left*.67+right*.26)
		if not spare:body[j]=p-n*right*.51
	s.ribbon(edge,dry,s.fade(colors[0],.954*k),tag,2)
	if not spare:s.ribbon(edge,body,s.fade(colors[1],k),tag+1)
	s.ribbon(edge,fold,s.fade(colors[2],k),tag+3,1)
	if spare or r<3.:return
	s.brush(dry[4],dry[7],r*.126,s.fade(colors[0],.88*k),tag+1,2)
	s.splinter(fold[7],edge[11],r*.139,s.fade(s.WHITE,.942*k),.61)

# Spit and dry droplets share a direction with the impact. Keep these close
# enough to a hit that they cannot be mistaken for enemy ammunition.
static func spray(s,p:Vector2,axis:Vector2,dist:float,c:Color,light:Color,u:float,k:float,tag:int,n:int):
	var side:Vector2=axis.orthogonal()
	var speed:float=1.-pow(1.-u,3.)
	for j:int in n:
		var t:float=s.randj(tag+4.73*j)
		var dir:Vector2=axis*(.37+t*.64)+side*((1. if j%2 else -1.)*(.24+.72*s.randj(j+tag+11.)))
		var at:Vector2=p+dir*dist*(.172+speed*.812)-SKY*dist*u*u*.27
		var ray:Vector2=dir*dist*(.41-.31*u)
		s.brush(at-ray,at,1.36+t*1.94,s.fade(c,k*.91),j,2)
		s.splinter(at-ray*.51,at+dir*3.,.52+.6*t,s.fade(light,k))
		if j%2:
			var fleck:Vector2=at+ray*.86
			s.brush(fleck,fleck+dir*3.4,1.29,s.fade(c,k*.89),tag+j)

# The first cut runs against the dash, the shorter blue return seeks a foe.
static func return_blade(s,e,u:float,k:float,detail:bool):
	var a:Vector2=s.project(e.p,.34)
	var z:Vector2=s.project(e.q,.34)
	var axis:Vector2=along(a,z)
	var n:Vector2=axis.orthogonal()
	var r:float=clampf(e.r*s.pp*.39,3.2,9.5)*(1.-.654*u)
	var colors:Array=[s.NIGHT,s.JADE,s.MINT] if e.step else [s.INK,s.GOLD,s.PALE]
	var h:Vector2=a.lerp(z,.59)+n*r*1.47
	s.brush(a,z,r*1.84,s.fade(colors[0],k*.73),2,2)
	stroke(s,a,h,z,r,colors,k,1+e.step)
	s.brush(a.lerp(z,u*.49),z,1.49,s.fade(s.WHITE,k),1,1)
	if detail:
		var tail:Vector2=z-axis*minf(35.,a.distance_to(z)*.41)
		stroke(s,tail-n*2.,z+axis*7.,z-axis*9.+n*14.,3.26,colors,k,2)
		spray(s,z,-axis,23.,colors[0],colors[2],u,k,e.step*9,4)
		for j:int in 3:
			var p:Vector2=a.lerp(z,.21+j*.235+u*.171)+n*((j%2*2-1)*(4.+7.*u))
			s.glint(p,(4.83-.63*j)*(1.-u*.384),colors[1],k,-1.16)
	s.glow(z,19.,14.,colors[1],k*.73)
	star(s,z,(10.14-4.*u) if e.step else (13.-5.*u),k,-1.28)

static func stone(s,p:Vector2,r:float,black:bool,k:float):
	var top:Color=s.NIGHT if black else s.WHITE
	var foot:Color=s.INK if black else s.PAPER
	s.brush(p+Vector2(-1.67,.731)*r,p+Vector2(2.,.93)*r,r*.53,s.fade(s.INK,.78*k),3,2)
	s.draw_circle(p,r+1.,s.fade(s.INK,.897*k))
	s.draw_circle(p,r,s.fade(foot,k))
	s.draw_circle(p+Vector2(-.13,-.227)*r,r*.719,s.fade(top,k))
	s.brush(p-Vector2(.49,.13)*r,p+Vector2(.16,-.49)*r,.91,s.fade(s.ICE if black else s.GOLD,.92*k),0)

static func board(s,e,u:float,k:float,detail:bool):
	var a:Vector2=s.project(e.p,.15)
	var z:Vector2=s.project(e.q,.15)
	var axis:Vector2=along(a,z)
	var n:Vector2=axis.orthogonal()
	var g:Color=s.GOLD if e.step else s.JADE
	var r:float=7.13-1.94*u
	var h:Vector2=a.lerp(z,.53)
	var colors:Array=[s.INK,g,s.PALE if e.step else s.MINT]
	s.brush(a,z,r*1.43,s.fade(s.INK,.78*k),1,2)
	stroke(s,a,h+n*3.,z,r*.86,colors,k,2-e.step)
	s.brush(a,z,.97,s.fade(s.PAPER,k),2,0)
	if detail:
		for j:int in 2:
			var p:Vector2=a if j else z
			var hand:float=1. if j else -1.
			Silk.arc(s,p,r*(1.23+u*1.32),.68,axis.angle()-.67,hand*3.74,3.473,colors,k*.91)
			spray(s,p,axis*hand,17.4,s.NIGHT,g,u,k,j+3,3)
	if detail or e.step:s.glint(h,(16.3 if detail else 9.2)*(1.-u),g,k,axis.angle()+.21)
	stone(s,a,r,e.step==0,k)
	stone(s,z,r,e.step!=0,k)

# Wing pressure folds in at the talons. Flight uses the solver's delay. The feathers lift after the impact.
static func eagle(s,e,u:float,k:float,detail:bool):
	var z:Vector2=s.project(e.q,.14)
	var ink:Array=[s.INK,s.PAPER,s.WHITE]
	var flame:Array=[s.BERRY,s.ORANGE,s.GOLD]
	if e.step==0:
		var a:Vector2=s.project(e.p,1.93)
		var t:float=clampf(e.life*u/s.b.weave.routes.EAGLE_DIVE,.0,1.)
		var h:Vector2=a.lerp(z,.52)+SKY*21.
		var head:Vector2=a.lerp(h,t).lerp(h.lerp(z,t),t)
		var axis:Vector2=along(h.lerp(z,t),z) if t<.99 else along(h,z)
		var tip:Vector2=head+axis*3.96
		var tail:Vector2=head-axis*15.
		var spread:float=(21.+14.*sin(t*PI))*(1.-.31*t)
		stroke(s,a,h.lerp(a,1.-t),head,6.77,ink,k*.82,3)
		for sign_:float in FLANKS:
			var n:Vector2=axis.orthogonal()*sign_
			var elbow:Vector2=head+n*spread*.57-axis*10.
			var wing:Vector2=head-axis*spread*.72+n*spread
			stroke(s,wing,elbow+axis*12.,head,7.92,ink,k,0,sign_)
			var blade:Vector2=wing-elbow
			for j:int in (3 if detail else 1):
				var end:Vector2=wing-axis*(5.+j*4.)-blade*(.123*j)-n*(j*3.04)
				s.brush(elbow.lerp(tail,j*.26),end,2.68-.314*j,s.fade(s.INK,k),j)
				s.splinter(elbow.lerp(tail,j*.26),end-.95*n,.73,s.fade(s.PAPER,k))
		Silk.leaf(s,head-axis*5.,axis,10.12,3.94,s.INK,s.NIGHT,k)
		s.splinter(head-axis*4.,tip,1.57,s.fade(s.GOLD,k))
		return
	var r:float=e.r*s.pp
	for sign_:float in FLANKS:
		var n:Vector2=Vector2(sign_,-.151*sign_)
		var outer:Vector2=z+n*r*(.62+.314*(1.-pow(1.-u,3.)))
		var tag:int=2 if sign_>0. else 5
		stroke(s,outer+SKY*r*.264,z+n*r*.47-SKY*r*.253,z+SKY*4.,9.71*(1.-u*.74),ink,k,tag,sign_)
		stroke(s,z,outer+SKY*r*.29,outer+SKY*r*.114,4.24*(1.-u*.71),flame,k,tag+1,sign_)
		if detail:
			for j:int in 3:
				var axis:Vector2=(n+SKY*(.679+u-.323*j)).normalized()
				var p:Vector2=z+axis*r*(.22+.49*u+.129*j)
				s.brush(p-axis*8.,p+axis*3.,3.27,s.fade(s.NIGHT,k),j,2)
				s.splinter(p-axis*8.,p+axis*5.,1.03,s.fade(s.PAPER,k))
			spray(s,z,n,27.,s.INK,s.PAPER,u,k,tag,3)
	if detail:s.dab(s.MaterialMark.INK,z,Vector2(61.,34.),u,.61*k,-.14)
	s.glint(z,15.-u*8.,s.GOLD,k,-1.03)

# A tiger brow and a pair of ragged waves. The airborne dust stays
# outside the brow. The short centre leaves the player's feet visible.
static func roar(s,e,u:float,k:float,detail:bool):
	var p:Vector2=s.project(e.p,.24)
	var r:float=e.r*s.pp
	var ink:Array=[s.INK,s.ORANGE,s.PALE]
	var out:float=1.-pow(1.-u,3.)
	var brow:Vector2=p+SKY*7.
	s.glow(brow,27.,19.,s.ORANGE,.523*k*(1.-u))
	if detail and e.p.distance_squared_to(e.q)>1.:
		var a:Vector2=s.project(e.q,.21)
		s.brush(a,p,4.17,s.fade(s.NIGHT,.59*k),2,2)
		s.brush(a,p,1.56,s.fade(s.GOLD,.79*k),3)
	# Keep the brow readable on a busy field, but clear it for a warning.
	if detail or (s.amount>.5 and not s.simple and not s.small):
		var head:Vector2=brow+Vector2(-2.59,-17.9)
		s.brush(head,brow,2.26,s.fade(s.INK,.96*k),3)
		for j:int in 3:
			var bar:Vector2=Vector2(7.33-3.39*(j%2)+j*.57,-.82)
			var at:Vector2=brow+Vector2(-1.77+.634*j,-14.67+j*6.04)
			s.brush(at-bar,at+bar,1.91,s.fade(s.INK,k),j)
			if detail:s.splinter(at-bar+SKY,at+bar+SKY,.724,s.fade(s.GOLD,.89*k))
	for sign_:float in FLANKS:
		var side:Vector2=Vector2(sign_,.0)
		var tag:int=7 if sign_>.0 else 21
		var eye:Vector2=p+side*4.
		var point:Vector2=brow+side*(19.+4.*out)
		s.brush(eye-SKY*2.,point+side*4.,4.79,s.fade(s.INK,k),tag)
		s.splinter(eye,point,1.48,s.fade(s.GOLD,k),.34)
		for j:int in (3 if detail else 2):
			var radius:float=r*(.523+out*.49-j*.156)
			var end:Vector2=p+side*radius*(.314+.38*s.randj(tag+j))+SKY*radius*(.423+.156*s.randj(j*8.+tag))
			var tail:Vector2=p+side*radius*(.45-.127*j)-SKY*radius*.41
			var cheek:Vector2=p+side*radius*1.3-SKY*(j*2.-5.)
			var w:float=(12.1-1.74*j)*(1.-.69*u)
			stroke(s,tail,cheek,end,w,ink,k,tag+j,sign_)
		if detail:
			var tip:Vector2=p+side*r*(.428+out*.32)+SKY*4.
			s.dab(s.MaterialMark.DUST,tip,Vector2(39.,33.),u,.62*k,sign_*.28)
			spray(s,tip,side,28.,s.INK,s.GOLD,u,k,tag,5)

static func sting(s,e,u:float,k:float,detail:bool):
	var a:Vector2=s.project(e.p,.51)
	var z:Vector2=s.project(e.q,.51)
	var axis:Vector2=along(a,z)
	var n:Vector2=axis.orthogonal()*(1. if e.step%2 else -1.)
	var h:Vector2=a.lerp(z,.53)+n*minf(31.,a.distance_to(z)*.35)
	var mix:Array=[s.LAGOON,s.JADE,s.MINT]
	var span:float=clampf(u*.828,.0,1.)
	var mid:Vector2=h.lerp(z,span)
	var tail:Vector2=a.lerp(h,span).lerp(mid,span)
	stroke(s,tail,mid,z,5.8*(1.-u*.72),mix,k,e.step+1)
	var dir:Vector2=along(h,z)
	var point:Vector2=z-dir*8.
	if detail:s.dab(s.MaterialMark.VENOM,z,Vector2(31.,26.),u,.78*k,dir.angle())
	for side:float in FLANKS:
		var whisk:Vector2=dir.orthogonal()*side
		var far:Vector2=point+whisk*(7.15+2.*u)-dir*(8.+2.*side)
		s.brush(point,far,3.55,s.fade(s.INK,k),0)
		s.splinter(point,far,2.21,s.fade(s.PALE,k),.59)
		s.splinter(point-whisk*2.,far-dir*1.6,.776,s.fade(s.PAPER,k))
	Silk.leaf(s,z-dir*5.,dir,6.72,3.14,s.NIGHT,s.GOLD,k)
	s.brush(point-dir.orthogonal()*3.,point+dir.orthogonal()*3.,1.4,s.fade(s.INK,k))
	s.glint(z,5.71-u*2.,s.JADE,k,-1.12)
	if not detail:return
	spray(s,z,dir,17.,s.LAGOON,s.MINT,u,k,e.step*3,3)
	for j:int in 3:
		var t:float=.21+j*.26+u*.217
		var p:Vector2=a.lerp(h,t).lerp(h.lerp(z,t),t)+n*(3.+j*2.13+6.*u)
		Silk.leaf(s,p,dir,3.-j*.53,1.12,s.LAGOON,s.MINT,k)

# Ripples originate from the blocked projectile. The real ray is straight.
# Spray curves out from either side without lengthening the reflected arrow.
static func salvo(s,e,u:float,k:float,detail:bool):
	var a:Vector2=s.project(e.p,.54)
	var z:Vector2=s.project(e.q,.54)
	var axis:Vector2=along(a,z)
	var n:Vector2=axis.orthogonal()
	var h:float=minf(25.,.21*a.distance_to(z))
	var foam:Array=[s.INK,s.JADE,s.MINT]
	var trail:Vector2=a.lerp(z,u*.57)
	s.brush(trail,z,7.37-u*3.,s.fade(s.NIGHT,k),e.step,2)
	stroke(s,trail,trail.lerp(z,.47)+n*4.67,z,5.91-u*2.4,foam,k,1)
	s.splinter(trail,z,.943,s.fade(s.WHITE,k),.71)
	for sign_:float in FLANKS:
		var bank:Vector2=n*sign_
		var barb:Vector2=z-axis*h+bank*h*.343
		var shoulder:Vector2=z-axis*h*.46+bank*h*.18
		var tag:int=4 if sign_>0. else 7
		stroke(s,barb,shoulder,z,6.21,foam,k,tag,sign_)
		if detail:
			var pluck:Vector2=a+axis*h*.22
			var wave:Vector2=a+bank*h*(.77+u*.51)+axis*h
			stroke(s,pluck,wave,a+axis*h*3.,7.06,foam,k,tag+e.step,sign_)
			spray(s,wave.lerp(pluck,.38),axis+bank*.61,22.,s.LAGOON,s.MINT,u,k,tag,3)
		else:
			s.brush(a+bank*2.,a+axis*h+bank*h*.61,2.24,s.fade(s.MINT,k),e.step,2)
	s.splinter(z-axis*h*.63,z,1.22,s.fade(s.PALE,k))
	if detail and not e.step:s.dab(s.MaterialMark.CREST,a,Vector2(49.,43.),u,.87*k,axis.angle()+1.45)
	s.glint(a,8.37*(1.-.64*u),s.ICE,k,axis.angle())
	s.glint(z-axis*h*.09,9.27*(1.-.53*u),s.MINT,k,axis.angle())

# A broken shelf of ice. Each splinter is wider at the shoulder than its
# root and catches a separate fleck of light. The dark base keeps every
# cluster planted on the wall-clipped trace as the shelf melts.
static func floe(s,p:Vector2,lean:float,height:float,width:float,k:float,tag:int):
	var rim:Vector2=Vector2(width,-.24*width)
	var stem:Vector2=Vector2(lean,-height)
	var tip:Vector2=p+stem
	var face:Vector2=p+stem*.71+rim*.72
	var back:Vector2=p+stem*.44-rim*.88
	var foot:Vector2=p+Vector2(width*.59,-.7)
	s.tri(p,back,tip,s.fade(s.LAGOON,k))
	s.tri(p,tip,face,s.fade(s.ICE,k))
	s.tri(p,face,foot,s.fade(s.JADE,k))
	if width>6.:s.brush(back,tip,1.27,s.fade(s.NIGHT,k),tag,2)
	s.splinter(p,tip,1.08,s.fade(s.WHITE,k),.69)
	if width>6.:s.splinter(tip,face,.67,s.fade(s.PAPER,k),.27)

static func sleet(s,e,u:float,k:float,detail:bool):
	var a:Vector2=s.project(e.p,.062)
	var z:Vector2=s.project(e.q,.062)
	var axis:Vector2=along(a,z)
	var n:Vector2=axis.orthogonal()
	var radius:float=minf(17.4,s.pp*e.r*.657)
	var count:int=clampi(roundi(a.distance_to(z)/(36. if detail else 58.)),2,6 if detail else 4)
	var colors:Array=[s.NIGHT,s.LAGOON,s.ICE]
	s.brush(a,z,radius*1.34,s.fade(s.NIGHT,.83*k),3,2)
	stroke(s,a,a.lerp(z,.5)+n*radius*.71,z,radius*.96,colors,k,2)
	for j:int in count:
		var t:float=(j+.331+s.randj(13.*j)*.26)/float(count)
		var shape:float=s.randj(j*4.+2.)
		var root:Vector2=a.lerp(z,t)+n*((shape-.5)*radius*.57)
		var rise:float=1.-pow(1.-clampf(u*3.9-.42*absf(2.*t-1.),.0,1.),3.)
		var h:float=radius*(.36+1.18*rise)*(.59+.52*shape+.18*sin(t*PI))
		var lean:float=(t-.52)*14.+(shape-.31)*15.
		if detail:
			s.dab(s.MaterialMark.ICE,root,Vector2(53.,41.),u,.86*k,lean*.013)
			floe(s,root+Vector2(-5.,.0),lean-8.,h*.653,5.64,k,j+3)
		floe(s,root,lean,h,6.89+2.*shape,k,j)
		if detail:
			var q:Vector2=root+Vector2(lean,-h)
			s.glint(q+SKY*(8.*u),4.18*(1.-u*.39),s.ICE,k,.21)
			s.brush(root+Vector2(3.,-.67),root+Vector2(11.+shape*9.,-4.-h*.37),3.74,s.fade(s.ICE,k),j,2)
	stroke(s,a,a.lerp(z,.38)-n*radius*.63,z,radius*.467,[s.LAGOON,s.JADE,s.PAPER],k,0)

# Draw the same dark spine and swept bronze quillons in the lift and plunge.
# Only the second phase deals damage. Sparks fly away from the actual impact.
static func sword(s,point:Vector2,axis:Vector2,length:float,w:float,k:float,detail:bool):
	var n:Vector2=axis.orthogonal()
	var hilt:Vector2=point+axis*length
	var heel:Vector2=point.lerp(hilt,.269)
	var tip:Vector2=hilt+axis*w*2.36
	var left:Vector2=hilt+n*w*.73
	var right:Vector2=hilt-n*w*.73
	var edge:Vector2=heel+n*w*.48
	var far:Vector2=heel-n*w*.48
	s.brush(point,hilt,1.61*w,s.fade(s.BERRY,k),3,2)
	s.tri(left,right,point,s.fade(s.NIGHT,k))
	s.tri(left,edge,point,s.fade(s.NIGHT,k))
	s.tri(right,far,point,s.fade(s.HOT,k))
	s.brush(left,edge,.91,s.fade(s.GOLD,k),3)
	s.brush(right,far,1.54,s.fade(s.PALE,k),2)
	s.splinter(hilt,point,w*.216,s.fade(s.GOLD,k),.38)
	s.splinter(hilt,point,.69,s.fade(s.WHITE,k),.69)
	s.brush(tip,hilt,2.73,s.fade(s.NIGHT,k),2)
	for sign_:float in FLANKS:
		var hook:Vector2=hilt+n*sign_*w*1.78+axis*w*.38
		s.brush(hilt,hook,3.17,s.fade(s.INK,k),1)
		s.splinter(hilt+axis*.92,hook,1.51,s.fade(s.GOLD,k),.39)
		s.splinter(hook-axis*w*.09,hook-axis*w*.76,1.25,s.fade(s.ORANGE,k),.28)
	Silk.leaf(s,hilt,axis,5.12,2.81,s.HOT,s.GOLD,k)
	if detail:
		s.brush(tip+n*2.,tip-n*2.,1.48,s.fade(s.GOLD,k),0)
		s.splinter(tip-axis*3.,hilt+axis*3.,.73,s.fade(s.PALE,k))
		stroke(s,tip,tip+n*w*1.34,tip+n*w*2.32+axis*w*.814,2.44,[s.BERRY,s.HOT,s.GOLD],k,3)

static func forge(s,e,u:float,k:float,detail:bool):
	var p:Vector2=s.project(e.p,.12)
	var z:Vector2=s.project(e.q,.12)
	var impact:bool=e.step!=0
	var fire:Array=[s.BERRY,s.ORANGE,s.PALE]
	var r:float=e.r*s.pp
	var axis:Vector2=Vector2.from_angle(-1.82 if z.x>p.x else -1.32)
	var length:float=(53.-u*16.) if impact else (25.+15.*u)
	var point:Vector2=z if impact else p+SKY*(6.+u*17.)
	var w:float=6.92 if impact else 5.17
	if impact and p!=z:
		var mid:Vector2=p.lerp(z,.53)+SKY*42.
		stroke(s,p+SKY*19.,mid,z,5.52,fire,.7*k,1)
	s.glow(point,w*2.75,length*.72,s.ORANGE,.56*k)
	sword(s,point,axis,length,w,k,detail)
	var center:Vector2=z if impact else p
	if detail:s.dab(s.MaterialMark.METAL,center,Vector2(65.,51.)*(1.24 if impact else .68),u,.88*k,-.17)
	if impact:
		var reach:float=r*(.65+.34*(1.-pow(1.-u,3.)))
		for sign_:float in FLANKS:
			var side:Vector2=Vector2(sign_,.0)
			var edge:Vector2=z+side*reach+SKY*sign_*7.
			var tag:int=11 if sign_>0. else 6
			stroke(s,edge,z+side*reach*.43+SKY*reach*.26,z,9.81*(1.-.66*u),fire,k,tag,sign_)
			if detail:spray(s,edge.lerp(z,.46),side+SKY*.36,31.,s.BERRY,s.PALE,u,k,tag,4)
	spray(s,center,SKY,r*.76,s.HOT,s.PALE,u,k,37,7 if detail else 3)
	if impact:s.glint(z,16.5*(1.-.78*u),s.GOLD,k,-.1)

static func draw(s,e,u:float,k:float,detail:bool):
	if k*s.amount<.031:return
	match e.kind:
		Book.STAR:return_blade(s,e,u,k,detail)
		Book.BOARD:board(s,e,u,k,detail)
		Book.EAGLE:eagle(s,e,u,k,detail)
		Book.HOWL:roar(s,e,u,k,detail)
		Book.VENOM:sting(s,e,u,k,detail)
		Book.SALVO:salvo(s,e,u,k,detail)
		Book.SLEET:sleet(s,e,u,k,detail)
		Book.FORGE:forge(s,e,u,k,detail)
