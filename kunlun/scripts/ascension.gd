extends RefCounted
## One red-crowned crane at a real realm change. The short return ribbons
## close into the swordsman's hand. Neither move projects a damaging circle.
const CRANE=preload("res://assets/swordplay/ascension.png")
const HEART=Rect2(0.,0.,116.,248.)
const SHOULDER=Rect2(120.,0.,131.,134.)
const HAND=Rect2(118.,136.,239.,142.)

static func pose(f,pt:Vector2,rot:float,scale:Vector2,cut:Rect2,pivot:Vector2,alpha:float):
	var part=Rect2(cut.position*1.5,(cut.size*1.5).floor())
	f.draw_set_transform((pt*f.precision).round()/f.precision,rot,scale)
	f.draw_texture_rect_region(CRANE,Rect2(cut.position-pivot,cut.size),part,f.fade(Color.WHITE,alpha))
	f.draw_set_transform(Vector2.ZERO)

static func wing(f,at:Vector2,lean:float,z:float,hand:float,u:float,k:float):
	# All coordinates are in the drawing's local space. A joint is shared by
	# two anatomical parts, so the primaries can lag the wrist on the upstroke.
	var phase=TAU*(u*1.31-.178)
	var fold=1.-smoothstep(.0,.269,u)
	var beat=sin(phase)
	var wrist=sin(phase-.751)
	var c=Vector2(1.,.0).rotated(lean)
	var root=at+c*(hand*13.*z)
	var pivot=lean+hand*(.312*beat+.33*fold)
	var along=.913+.081*cos(phase)-.32*fold
	var elbow=root+Vector2(85.*hand*along,-26.).rotated(pivot)*z
	var angle=lean+hand*(.163+.446*wrist+.68*fold-.361*smoothstep(.422,.931,u))
	var open=.964-.36*fold-.248*pow(absf(wrist),4.)
	var tip=elbow+Vector2(hand*197.*open,-49.).rotated(angle)*z
	if not f.dense and not f.urgent:
		var slip=Vector2(-hand*4.,15.)*smoothstep(.0,.15,u)
		f.brush(tip+slip,tip+Vector2(hand*2.7,-4.),2.8,f.fade(f.JADE,k*.47),3)
		f.splinter(tip,tip+slip*1.57,1.11,f.fade(f.GOLD,k*.84))
	pose(f,elbow,angle,Vector2(hand*open,1.-.16*absf(wrist))*z,HAND,Vector2(140.,201.),k)
	pose(f,root,pivot,Vector2(hand*along,1.)*z,SHOULDER,Vector2(134.,69.),k)

static func ascend(f,elapsed:float):
	var u=clampf(elapsed/1.024,.0,1.)
	var still=f.small or f.simple
	var quiet=f.urgent or f.b.breach_live
	var k=smoothstep(.0,.087,u)*(1.-smoothstep(.50,.932,u))
	if k<.02:return
	var at=f.project(f.b.p,2.08)
	var lock=f.project(f.b.p)
	if still:
		f.glow(lock,28.,8.,f.PALE,.19*k)
		return
	var depth=f.pp*.05
	var fly=smoothstep(.0,.755,u)
	var arc=sin(PI*u)
	var tilt=.178*sin(4.*u)-.1
	var h=at+Vector2((34.*u*u-4.)*arc,-17.-37.*fly-u*47.+sin(u*TAU*1.31)*3.)*depth
	var size=(.127+.132*smoothstep(.0,.21,u)-.068*u*u)*depth
	var alpha=k*(.38 if quiet else .68 if f.dense else .96)
	if not quiet:
		f.glow(h,63.*depth,31.*depth,f.GOLD,.264*alpha)
		for side in [-1.,1.]:
			var tip=at+Vector2(side*(24.+fly*34.),-26.-52.*fly)
			var a=lock+Vector2(side*9.,.0)
			var end=a.lerp(tip,clampf(u*3.61,.0,1.))
			f.brush(a,end,3.7*depth,f.fade(f.JADE,.419*alpha),2,2)
			f.splinter(a+Vector2(side*3.,1.),end,1.41,f.fade(f.PALE,.918*alpha))
	wing(f,h,tilt,size,-1.,u,alpha)
	wing(f,h,tilt,size,1.,u,alpha)
	pose(f,h,tilt,Vector2.ONE*size,HEART,Vector2(47.,112.),alpha)
	if quiet:return
	# A few ink feathers left in the updraft, with a split gold shaft.
	for i in (5 if f.dense else 11):
		var dt=u-f.randj(i+6.)*.25
		if dt<.0:continue
		var side=-1. if i%2 else 1.
		var point=h+Vector2((24.+35.*f.randj(i*.37))*side*(.5+.8*dt),8.+dt*(17.+74.*f.randj(i*.28)))*depth
		var rake=Vector2.from_angle(1.7+.631*sin(dt*9.+i*3.))
		var len=(3.71+f.randj(i*1.7)*6.)*depth*arc
		f.brush(point,point+rake*len,1.98,f.fade(f.INK,alpha*.84),i)
		f.splinter(point-rake*len*.34,point+rake*len,1.04,f.fade(f.PALE,alpha))

static func thread(f,a:Vector2,m:Vector2,n:Vector2,z:Vector2,progress:float,core:Color,rim:Color,width:float,k:float,seed:int):
	if progress<=.0 or progress>=1.21 or k<.052:return
	var tip=clampf(progress,.0,1.)
	var base=clampf((progress-.29)*1.096,.0,1.)
	if tip-base<.018:return
	var l=PackedVector2Array()
	var r=PackedVector2Array()
	var edge=PackedVector2Array()
	var outer=PackedVector2Array()
	for j in 9:
		var u=j*.125
		var t=lerpf(base,tip,u)
		var center=a.bezier_interpolate(m,n,z,t)
		var normal=a.bezier_derivative(m,n,z,t).normalized().orthogonal()
		var thick=width*(.083+pow(maxf(.0,sin(PI*u)),.696))
		l.append(center+normal*thick)
		r.append(center-normal*thick)
		edge.append(center+normal*thick*.526)
		outer.append(center-normal*thick*.901)
	f.ribbon(l,r,f.fade(f.INK,k*.82),seed)
	f.ribbon(edge,outer,f.fade(rim,k),seed+1,1)
	f.draw_polyline(outer,f.fade(core,k*.931),1.02)
	if progress<1.:f.glint(l[-1],6.7,core,k*.723,(l[-1]-l[-2]).angle())

static func sheath(f,read,age:float):
	if age<.0 or age>.441 or f.small or f.simple or f.urgent:return
	var b=f.b
	var k=1.-smoothstep(.14,.394,age)
	var hand=f.project(b.p,1.16)
	var east=1. if cos(b.facing)>=0. else -1.
	var home=hand+Vector2(17.*east,4.)
	var count=mini(4,b.volley.size())
	var zoom=f.pp*.05
	if f.dense or b.breach_live:count=mini(2,count)
	var hue=clampf(read.score/110.,.0,1.)
	for j in count:
		var side=east*(-1. if j%2 else 1.)
		var spin=-1. if j<2 else 1.
		var pos=hand+Vector2(side*(57.+18.*hue),spin*(3.+12.*j))*zoom
		var point=hand+Vector2(-side*58.,spin*35.-17.)*zoom
		var m=pos+Vector2(-side*8.,spin*54.)*zoom
		var id=b.volley[b.volley.size()-1-j]
		var rim=f.SPARKS[id][1]
		var travel=(age+.014-j*.009)/.131
		thread(f,pos,m,point,home,travel,f.PALE if j%2 else f.WHITE,rim,4.1*zoom,k*.86,j)
	var spark=(1.-smoothstep(.123,.352,age))*smoothstep(.047,.116,age)
	if spark>.0:
		var along=Vector2(.936*east,-.353)
		f.brush(home-along*26.,home+along*22.,6.52*spark,f.fade(f.INK,spark*.81),1)
		f.splinter(home-along*36.,home+along*29.,1.93*spark,f.fade(f.PALE,spark))
		f.glint(home,17.7*spark,f.GOLD,spark,along.angle())

# A narrow crest kicks up behind the player's heel on the accepted counter.
# A pursuit instead sends the paper fragments away from the fallen sword,
# following the actual boss and never extending its damaging radius.
static func counter(f,read,u:float):
	if f.small or f.simple or f.urgent or u<.0 or u>.317:return
	var pursuit=read.answer==read.down
	var v=Vector2(cos(read.facing),-sin(read.facing)*f.d).normalized()
	var cross=v.orthogonal()
	var origin=f.project(read.focus,.13)
	if not f.visible_point(origin,33.):return
	var progress=clampf(u/.294,.0,1.)
	var launch=1.-pow(1.-progress,2.5)
	var k=1.-smoothstep(.08,.31,u)
	var hue=f.GOLD if pursuit else f.MINT
	if pursuit:
		if u<.086:return
		launch=1.-pow(1.-clampf((u-.086)/.221,.0,1.),3.2)
	# Kick debris off the same projected foot as the animation. Sparks on
	# the rim point back towards the counter, away from the danger pass.
	for side in [-1.,1.]:
		var root=origin+v*(-7. if not pursuit else 3.)+cross*side*11.
		var key=read.follow if pursuit else read.ripostes
		var shadow=v*(19. if pursuit else -22.)+cross*side*7.
		var end=root+shadow*launch
		f.brush(root,end,3.9*k,f.fade(f.INK,k*.914),key)
		f.splinter(root,end,1.64*k,f.fade(hue,k*.94))
		for j in (2 if f.dense else 4):
			var noise=f.randj(j+key+side*12.)
			var distance=shadow*(.41+noise*1.068)*launch
			var ink=root+distance+cross*(noise-.4)*11.
			ink.y-=(7.+13.*noise)*sin(PI*launch)
			var tip=ink+shadow.normalized()*(4.+7.*noise)*k
			f.splinter(ink,tip,2.17*k,f.fade(f.INK,k))
			f.splinter(ink-Vector2.UP,tip+Vector2.UP,1.1*k,f.fade(hue,k))

static func draw(f):
	var record=f.view.impact
	counter(f,record,f.t-record.answer)
	var age=f.t-record.rise
	if age>=.0 and age<1.024:
		ascend(f,age)
		return
	sheath(f,record,f.t-record.finish)
