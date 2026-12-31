extends RefCounted
## The face and the scale strip are one small cut of the same thirteen inks.
## Follow the exact outbound or returning trail, even when two dragons cross.
const ATLAS=preload("res://assets/swordplay/ink_dragon.png")
const FACE=Rect2(0.,0.,312.,216.)
const LENGTH=28
const PIVOT=Vector2(109.,78.)
const PRINT=48./208.

static func spine(f,q,pt:Vector2)->PackedVector2Array:
	var trail=q.trail
	var n=trail.size()
	var path=PackedVector2Array()
	if n<2:return PackedVector2Array([pt])
	path.resize(n)
	var weight=f.view.motion.weight
	var swing=f.t*12.
	for i in n-1:
		var origin=trail[i]
		if i and weight<1.:origin=trail[i-1].lerp(origin,weight)
		var lift=.964+.318*sin(swing-(n-1-i)*.20)
		path[i]=f.project(origin,lift)
	path[n-1]=pt
	# Round only the interior corners. Never let the smoothing pull the
	# snout away from the interpolated hit or overshoot the recorded trail.
	var old=path[0]
	for i in range(1,n-1):
		var mid=path[i]
		path[i]=mid*.6+(old+path[i+1])*.2
		old=mid
	return path

static func curl(f,a:Vector2,b:Vector2,c:Vector2,z:Vector2,weight:float,edge:Color,ink:Color,k:float):
	if k*f.amount<.082:return
	var spine_line=PackedVector2Array()
	var outer=PackedVector2Array()
	var inner=PackedVector2Array()
	for i in 13:
		var t=i/12.
		var axis=a.bezier_derivative(b,c,z,t).normalized()
		var width=weight*(1.-pow(t,1.36))
		var at=a.bezier_interpolate(b,c,z,t)
		spine_line.append(at)
		outer.append(at+axis.orthogonal()*width)
		inner.append(at-axis.orthogonal()*width)
	f.strip(outer,inner,f.fade(ink,k))
	f.draw_polyline(spine_line,f.fade(edge,k),.83 if f.precision>=2. else .97)

static func body(f,q,path:PackedVector2Array,face:float,scale:float,k:float,detail:bool):
	var n=path.size()
	if n<2:return
	# Two banks share a normal at every joint. The whole body, including
	# the ventral scales and the fading tip, takes a single textured strip.
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	var inks=PackedColorArray()
	points.resize(n*2)
	uv.resize(n*2)
	inks.resize(n*2)
	var dorsal=PackedVector2Array()
	var border=PackedVector2Array()
	if detail:
		dorsal.resize(n)
		border.resize(n)
	var hero=f.project(f.b.p,1.04)
	var normal=Vector2.UP
	for j in n:
		var before=path[maxi(0,j-1)]
		var after=path[mini(n-1,j+1)]
		var axis=before.direction_to(after)
		if axis!=Vector2.ZERO:normal=axis.orthogonal()*face
		var at=path[j]
		var v=float(j)/(n-1)
		var w=(3.32+4.13*v)*smoothstep(.0,.24,v)*scale
		var back=at+normal*w
		points[j]=back
		points[n+j]=at-normal*w
		# Never stretch an entire set of scales onto the first centimetre.
		var u=.994-.988*float(n-1-j)/(LENGTH-1)
		uv[j]=Vector2(u,149./192.)
		uv[n+j]=Vector2(u,187./192.)
		var strength=(.27+.73*smoothstep(.0,.44,v))*lerpf(.23,1.,smoothstep(8.,23.,at.distance_to(hero)))
		inks[j]=f.fade(Color.WHITE,k*strength)
		inks[n+j]=inks[j]
		if detail:
			var fin=.18+.495*pow(.5+.5*sin((n-1-j)*1.614-q.age*4.),2.)
			dorsal[j]=back+normal*w*fin-axis*w*.592
			border[j]=back-normal*w*.128
	if detail:
		f.strip(dorsal,border,f.fade(f.LAGOON,k*.918))
		f.ribbon(dorsal,border,f.fade(f.MINT,k*.944),1,2)
	f.index_strip(n)
	RenderingServer.canvas_item_add_triangle_array(f.get_canvas_item(),f.strips_cache[n],points,inks,uv,PackedInt32Array(),PackedFloat32Array(),ATLAS.get_rid())
	if not detail or n<8:return
	# Split the ebbing ink just behind the tail, never ahead of the head.
	var l=maxi(3,n>>2)
	var tangent=path[0].direction_to(path[l])
	var side=tangent.orthogonal()*face
	var tip=path[0]
	var width=scale*minf(1.,float(n)/15.)
	var twitch=sin(q.age*13.1)
	curl(f,path[l],tip+side*width*(10.+twitch*4.),tip-side*width*6.,tip-tangent*width*14.,1.69*width,f.MINT,f.LAGOON,k*.79)
	f.brush(tip-side*3.,path[l]-side*6.,width*2.16,f.fade(f.LAGOON,k*.616),2,2)

static func paint(f,q,pt:Vector2,nose:Vector2,s:float):
	if f.amount<.051 or q.age<.0:return
	var phase=clampf((q.age-f.lag)/q.life,.0,1.)
	var lift=smoothstep(.0,.119,phase)
	var end=1.-smoothstep(.93,1.044,phase)
	var path=spine(f,q,pt)
	# Choose the visible cheek from the whole flight. A local reversal in
	# the neck must not swap sides as the snout crosses the vertical.
	var line=q.end-q.from
	var forward=Vector2(line.x,-line.y*f.d).normalized()
	if forward==Vector2.ZERO:forward=nose
	if forward==Vector2.ZERO:forward=Vector2.RIGHT
	var handed=signf(forward.x) if absf(forward.x)>.14 else (1. if q.bend>=.0 else -1.)
	var axis=nose if nose.length_squared()>.01 else forward
	if path.size()>2:
		var neck=path[maxi(0,path.size()-4)].direction_to(pt)
		if neck!=Vector2.ZERO:axis=axis.lerp(neck,.37).normalized()
	var edge=clampf(forward.angle_to(axis),-1.04,1.04)
	axis=forward.rotated(edge*.842)
	var pressure=f.urgent or f.ink_tense
	var detail=not f.small and not f.simple and not pressure and (not f.dense or f.lavish)
	var k=(.36+.64*lift)*end*(.71 if pressure else .996)
	var scale=s*(.85+.15*lift)*(.861 if f.small or f.simple else 1.)
	body(f,q,path,handed,scale,k,detail)
	var hero=f.project(f.b.p,1.17)
	k*=lerpf(.247,1.,smoothstep(11.,33.,pt.distance_to(hero)))
	var side=-axis.orthogonal()*handed
	var size=scale*PRINT
	var crown=pt+axis*(20.*size)-side*(9.*size)
	if detail:f.glow(crown,20.*scale,15.*scale,f.JADE,k*.325)
	f.draw_set_transform((pt*f.precision).round()/f.precision,axis.angle(),Vector2(1.,handed))
	f.draw_texture_rect_region(ATLAS,Rect2(-PIVOT*size,Vector2(208.,144.)*size),FACE,f.fade(Color.WHITE,k))
	f.draw_set_transform(Vector2.ZERO)
	if not detail:return
	# Nose whisker follows the jaw. The long lock below the chin falls
	# behind the moving head, with a separate phase from the upper crest.
	var muzzle=pt+(axis*65.-side*3.)*size
	var chin=pt+(axis*21.+side*33.)*size
	var pulse=sin(13.74*q.age)
	var sway=sin(9.5*q.age)
	var back=axis*scale
	var down=side*scale
	curl(f,muzzle,muzzle+back*15.+down*(4.+3.*sway),muzzle+back*9.+down*19.,muzzle-back*6.+down*(16.+3.*pulse),1.22*scale,f.PALE,f.INK,k)
	curl(f,chin,chin-back*7.+down*(6.+pulse*4.),chin-back*15.+down*1.,chin-back*22.+down*(7.+3.*sway),2.08*scale,f.MINT,f.LAGOON,k)
	if q.big:f.glint(crown,2.51*scale,f.PALE,k*.89,axis.angle())
