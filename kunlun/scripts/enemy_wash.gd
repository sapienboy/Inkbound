extends RefCounted
## Cinnabar washes for attacks on the ground. Only the outside hairline
## touches the collision contour. The loaded part of the brush, its fibres
## and bleed all lie on the dangerous side. A stepped stroke always follows
## the same edge samples, even after a pause or camera movement.
const Layer=preload("res://scripts/ember.gd")
const PRESSURE=[
	.18,.51,.63,.96,.67,.86,.86,.58,.74,.38,.04,.15,.41,.74,.44,.14,
	.21,.38,.57,.27,.62,.89,.98,.76,.86,.44,.49,.16,.25,.79,.24,.07]

# A strip uses at most 129 spokes before obstacle breaks. Keep immutable
# texture coordinates, never CanvasItems, throw state or camera positions.
static var tuft_uv={}

static func quiet(e:Layer)->bool:
	return e.small or e.decoration_mode==2 or (e.dense and e.decoration_mode!=1)

# Form a closed boundary with a corresponding point inside for each
# sample. This keeps a foreshortened diagonal from swelling on screen.
# End caps use the actual projected semicircles from Field.capsule.
static func banks(rim:PackedVector2Array,start:Vector2,end:Vector2,steps:int)->Array:
	var border=PackedVector2Array()
	var toward=PackedVector2Array()
	for h in 2:
		var from=13*h
		var origin=start if h==0 else end
		var dst=end if h==0 else start
		for i in 13:
			border.append(rim[from+i])
			toward.append(origin)
		for j in range(1,steps):
			var u=float(j)/steps
			border.append(rim[from+12].lerp(rim[13-from],u))
			toward.append(origin.lerp(dst,u))
	border.append(border[0])
	toward.append(toward[0])
	return [border,toward]

# Lay the same screen-print as the sword on a curved strip. Coordinates
# depend only on the shape and seed. Do not re-evaluate the grain with
# animation time, or it will crawl when an impact freezes the game.
static func fibre(e:Layer,left:PackedVector2Array,right:PackedVector2Array,ink:Color,seed:int,loose:bool=false):
	var n=left.size()
	if n<2 or n!=right.size() or ink.a<.037:return
	if not e.strips_cache.has(n):
		var indices=PackedInt32Array()
		for j in n-1:indices.append_array(PackedInt32Array([j,j+n,j+1,j+1,j+n,j+1+n]))
		e.strips_cache[n]=indices
	var pts=left.duplicate()
	pts.append_array(right)
	var sheet=(seed&3)+(8 if loose else 0)
	var key=(n<<4)+sheet
	var uv:PackedVector2Array
	if tuft_uv.has(key):
		uv=tuft_uv[key]
	else:
		uv.resize(n*2)
		var top=(sheet+.079)/12.
		var foot=(sheet+.921)/12.
		var repeats=maxi(1,roundi(n/40.)) if loose else 1
		for j in n:
			var f=float(j)/(n-1)
			var t=.09+.82*absf(2.*fposmod(f*repeats+.194,1.)-1.) if loose else f
			uv[j]=Vector2(t,top)
			uv[n+j]=Vector2(t,foot)
		if n<=174:tuft_uv[key]=uv
	RenderingServer.canvas_item_add_triangle_array(e.get_canvas_item(),e.strips_cache[n],pts,
		PackedColorArray([ink]),uv,PackedInt32Array(),PackedFloat32Array(),e.BRISTLE.get_rid())

# A committed slash stays where the telegraph put it. Bake its rounded
# caps, taper and fibres once in local coordinates. Later frames translate
# and scale those coordinates with the camera. Even on the arched bridge
# each point keeps its own height. No enemy or stage is kept here.
class Ground:
	const Land=preload("res://scripts/valley.gd")
	const SCALE=20.
	var origin:Vector2
	var depth:float
	var lift:float
	var height:float
	var dashes=PackedVector2Array()
	var taper=[[],[]]

	func _init(e:Layer,a:Vector2):
		origin=a
		depth=e.d
		lift=e.cam_up
		height=Land.height_at(origin)

	func aligned(e:Layer)->bool:
		return depth==e.d and lift==e.cam_up

	func project(at:Vector2)->Vector2:
		var dif=at-origin
		return Vector2(dif.x,-dif.y*depth-(Land.height_at(at)-height)*lift)*SCALE

	func view(e:Layer)->Transform2D:
		var dif=origin-e.origin_eye
		var anchor=Vector2(320.,180.)+Vector2(dif.x,-dif.y*depth-(height-e.screen_height)*lift)*e.pp
		return Transform2D(Vector2.RIGHT*(e.pp/SCALE),Vector2.DOWN*(e.pp/SCALE),anchor)

class Lane:
	extends Ground
	var end:Vector2
	var radius:float
	var rim=PackedVector2Array()
	var outline=PackedVector2Array()
	var rows=[PackedVector2Array(),PackedVector2Array()]
	var rails=[]
	var grain=[[],[]]

	func _init(e:Layer,a:Vector2,z:Vector2,r:float):
		super(e,a)
		end=z
		radius=r
		rim=e.field.capsule(self,a,z,r)
		for j in 7:
			rows[0].append(rim[6-j])
			rows[1].append(rim[6+j])
		for j in 7:
			rows[0].append(rim[25-j])
			rows[1].append(rim[13+j])

	func matches(e:Layer,a:Vector2,z:Vector2,r:float)->bool:
		return a==origin and z==end and r==radius and aligned(e)

class Arc:
	extends Ground
	var bands={}

	func _init(e:Layer,rim):
		super(e,rim.origin)
		for group in rim.groups:
			var lo=PackedVector2Array()
			var hi=PackedVector2Array()
			for i in range(group.x,group.y):
				lo.append(project(rim.inner[i]))
				hi.append(project(rim.outer[i]))
			bands[group]=[lo,hi,[[],[]],[[],[]]]

# Pull the dry brush back into the wet stroke. A minimum continuous line
# survives light ground, low motion, narrow screens and very thin rings.
static func pressure(edge:PackedVector2Array,inside:PackedVector2Array,seed:int,strong:bool,linear:bool)->Array:
	var n=edge.size()
	var loaded=PackedVector2Array()
	var cut=PackedVector2Array()
	var grain=PackedVector2Array()
	loaded.resize(n)
	cut.resize(n)
	grain.resize(n)
	var shut=edge[0].distance_squared_to(edge[n-1])<.05
	var nib=1.261 if strong else 1.021
	var spread=1.37 if strong else 1.104
	var interval=(n-1)/2
	for j in n:
		var i=0 if j==n-1 and shut else j
		var weight=PRESSURE[(i+seed)&31]
		var dry=PRESSURE[(i*11+seed+7)&31]
		var delta=inside[j]-edge[j]
		var span=maxf(.01,delta.length())
		var dir=delta/span
		# Never paint across the centre hole or the tip of a clipped ring.
		var half=span*.478
		# A calligrapher raises the nib at both ends of the stroke. Keep
		# the exact hairline, but reserve the broad wash for the flanks.
		var pressure=1.
		if linear:
			var u=i%interval
			if u<=12:pressure=.103+.897*absf(u-6.)/6.
		var base=nib*(.391+1.26*weight+.473*dry)*pressure
		loaded[j]=edge[j]+dir*minf(half,base+spread*(2.43+7.63*weight)*pressure)
		cut[j]=edge[j]+dir*minf(half,.34+base)
		grain[j]=edge[j]+dir*minf(half,base+spread*(.36+2.141*dry)*pressure)
	return [loaded,cut,grain]

static func hem(e:Layer,edge:PackedVector2Array,inside:PackedVector2Array,k:float,bright:Color,seed:int,strong:bool,linear:bool=false,saved=null):
	var n=edge.size()
	if n<2 or k<.031:return
	if e.small or e.decoration_mode==2:
		e.draw_polyline(edge,e.fade(e.INK,k*.941),2.514 if strong else 2.147)
		e.draw_polyline(edge,e.fade(bright,k*.958),1.671 if strong else 1.26)
		return
	if n!=inside.size():return
	if saved==null:saved=pressure(edge,inside,seed,strong,linear)
	elif saved.is_empty():saved.append_array(pressure(edge,inside,seed,strong,linear))
	var loaded:PackedVector2Array=saved[0]
	var cut:PackedVector2Array=saved[1]
	var grain:PackedVector2Array=saved[2]
	var thin=quiet(e) and e.b.wild_casts.size()+e.b.warnings.size()>6
	e.strip(edge,grain,e.fade(e.BERRY,k*.642))
	e.draw_polyline(edge,e.fade(e.INK,k*.921),1.073 if strong else .91)
	e.strip(edge,cut,e.fade(bright,k*(.957 if strong else .779)))
	if thin:
		e.draw_polyline(edge,e.fade(bright,k*.695),.832)
	elif n>6:
		fibre(e,edge,loaded,e.fade(e.HOT if strong else e.RED,.712*k),seed,true)
		if strong:fibre(e,edge,grain,e.fade(e.PALE,k*.672),seed+1,true)

static func lane(e:Layer,a:Vector2,z:Vector2,r:float,u:float,k:float,hot:bool,seed:int,hand:bool=false,stored:Lane=null):
	var data=stored if stored else Lane.new(e,a,z,r)
	var start=Vector2.ZERO
	var end=data.project(z)
	var rim:PackedVector2Array=data.rim
	e.draw_set_transform_matrix(data.view(e))
	var strength=.183 if hot else (.096+.06*u if hand else .071+.052*u)
	e.strip(data.rows[0],data.rows[1],e.fade(e.RED,k*strength))
	if e.small or e.decoration_mode==2:
		if data.outline.is_empty():
			data.outline=rim.duplicate()
			data.outline.append(rim[0])
		hem(e,data.outline,data.outline,k,e.PALE if hot else e.HOT,seed,hot)
		e.draw_set_transform(Vector2.ZERO)
		return
	if data.rails.is_empty():
		data.rails=banks(rim,start,end,clampi(ceili(a.distance_to(z)*1.39),7,30))
	if not quiet(e) and start.distance_squared_to(end)>900.:
		var axis=start.direction_to(end)
		var w=absf(axis.cross(rim[0]-start))
		for j in [0,12]:
			var depth=.355 if j==0 else .496
			var edge0=rim[j].lerp(start,depth)
			var edge1=rim[25-j].lerp(end,depth)
			var run=.43+.57*u if j==0 else .584+.416*u
			e.brush(edge0,edge0.lerp(edge1,run),w*.289,e.fade(e.HOT if hot else e.BERRY,k*(.474 if hot else .307)),seed+j/4,2)
	hem(e,data.rails[0],data.rails[1],k,e.PALE if hot else e.HOT,seed,hot,true,data.grain[int(hot)])
	e.draw_set_transform(Vector2.ZERO)

# An ink stroke with one laden shoulder, two lifting edges and a sharp
# return. Static noise is keyed to the attack, never the camera or FPS.
static func cut(e:Layer,start:Vector2,end:Vector2,r:float,dark:Color,body:Color,light:Color,k:float,seed:int,bend:float=.0):
	var gap=end-start
	var length=gap.length()
	if length<1. or k<.026:return
	var n=10 if quiet(e) else 21
	var axis=gap/length
	var side=axis.orthogonal()
	var low=PackedVector2Array()
	var high=PackedVector2Array()
	var wet=PackedVector2Array()
	var gold=PackedVector2Array()
	var wash=PackedVector2Array()
	var thickness=minf(r,length*.257)
	for i in n+1:
		var t=float(i)/n
		var h=4.*t*(1.-t)
		var stain=PRESSURE[(seed+i)&31]
		var skip=PRESSURE[(seed+13*i)&31]
		var w=thickness*h*(1.411-.812*t)
		var center=start+gap*t+side*(bend*h*(.71+.46*t))
		low.append(center-side*w*(.511+.59*skip))
		high.append(center+side*w*(.633+.443*stain))
		wet.append(center-side*w*(.437-.236*stain))
		gold.append(center+side*w*(.166+.317*skip))
		wash.append(center+side*w*(.831+.079*stain))
	e.strip(low,high,e.fade(dark,.674*k))
	e.strip(wet,wash,e.fade(body,.796*k))
	e.strip(wet,gold,e.fade(light,.853*k))
	if n>10 and length>26.:
		fibre(e,low,high,e.fade(light,.589*k),seed,true)
	if n==10 or length<17.:return
	var accents=PackedVector2Array()
	for j in range(1,n-1,3):
		accents.append(low[j].lerp(wet[j],.43))
		accents.append(low[j+1].lerp(wet[j+1],.44))
		if j%2==0:
			accents.append(high[j])
			accents.append(high[j+1].lerp(high[j+2],.672))
	e.draw_multiline(accents,e.fade(light,.783*k),.836)

# Forward stroke keyed to the simulation's wind-up. It ends at the exact
# progress sample. Its smaller companion flick turns back at the tip.
static func write(e:Layer,start:Vector2,end:Vector2,width:float,u:float,k:float,hot:bool,seed:int):
	var nib=start.lerp(end,u)
	var axis=start.direction_to(end)
	var size=minf(width*.469,7.381 if hot else 6.153)
	var hand=-1. if seed%2 else 1.
	var turn=axis.orthogonal()*hand
	e.brush(start,nib,size,e.fade(e.BERRY,.781*k),seed,0)
	e.brush(start,nib,size*.815,e.fade(e.HOT if hot else e.RED,.994*k),seed+1,2)
	e.brush(start,nib,size*.537,e.fade(e.PALE if hot else e.ORANGE,.91*k),seed+2,2)
	if nib.distance_squared_to(start)<256. or quiet(e):return
	var length=minf(53.,nib.distance_to(start)*.372)
	size*=.493
	var tail=nib-axis*length+turn*size*1.615
	e.brush(tail,nib,size*.683,e.fade(e.PALE,k*.94),seed,0)
	if hot:
		var root=nib-axis*size*.4
		var back=nib-axis*size*1.96-turn*minf(size*1.77,width*.659)
		e.splinter(root,back,size*.543,e.fade(e.BERRY,k),.361)
		e.splinter(root,back,size*.306,e.fade(e.PALE,k),.392)

# Dry nib skips. Pair endpoints stay where the delayed strike was drawn.
# Degenerate joins between pairs allow the individual, tapered marks to
# share one draw call. They must never connect two sectors across a gap.
static func broken(e:Layer,dots:PackedVector2Array,alpha:float,shade:Color,seed:int,narrow:bool,saved=null):
	if dots.size()<2 or alpha<.034:return
	if quiet(e):
		e.draw_multiline(dots,e.fade(e.INK,.927*alpha),2.57 if narrow else 2.17)
		e.draw_multiline(dots,e.fade(shade,alpha),1.439 if narrow else 1.14)
		return
	var width=1.468 if narrow else 1.179
	if saved==null:saved=points_for_dashes(dots,seed,width)
	elif saved.is_empty():saved.append_array(points_for_dashes(dots,seed,width))
	e.draw_multiline(dots,e.fade(e.INK,.863*alpha),width*1.942)
	e.strip(saved[0],saved[1],e.fade(shade,alpha))

static func points_for_dashes(dots:PackedVector2Array,seed:int,width:float)->Array:
	var a=PackedVector2Array()
	var z=PackedVector2Array()
	for j in range(0,dots.size()-1,2):
		var from=dots[j]
		var to=dots[j+1]
		var delta=to-from
		var v=delta.orthogonal().normalized()
		var tip=from+delta*(.31+PRESSURE[(j*3+seed)&31]*.357)
		var grip=width*(.712+.427*PRESSURE[(j+seed)&31])
		a.append(from)
		z.append(from)
		a.append(tip+v*grip)
		z.append(tip-v*grip*.735)
		a.append(to)
		z.append(to)
	return [a,z]

static func flight(e:Layer,root:Vector2,end:Vector2,shade:Color,seed:int,narrow:bool):
	var strokes=PackedVector2Array()
	var n=maxi(1,roundi(root.distance_to(end)/13.42))
	for j in n:
		strokes.append(root.lerp(end,float(j)/n))
		strokes.append(root.lerp(end,(j+.487+.271*PRESSURE[(j+seed)&31])/n))
	broken(e,strokes,.947,shade,seed,narrow)

# The countdown is finer than the real boundary. Keep coincident points
# intact at the seam of a full circle and lift the brush at open ends.
static func curl(e:Layer,path:PackedVector2Array,ink:Color,seed:int,k:float,r:float,reverse:bool=false):
	var n=path.size()
	if n<2 or k<.039:return
	if quiet(e) or k<.247 or n>59:
		e.draw_polyline(path,e.fade(e.INK,.61*k),r*1.18)
		e.draw_polyline(path,e.fade(ink,k),r*.808)
		return
	var left=PackedVector2Array()
	var right=PackedVector2Array()
	left.resize(n)
	right.resize(n)
	var closed=path[0].distance_squared_to(path[n-1])<.045
	var twist=-1. if reverse else 1.
	for j in n:
		var i=j if not closed or j<n-1 else 0
		var v0=path[n-2] if closed and i==0 else path[maxi(i-1,0)]
		var v1=path[mini(n-1,i+1)]
		var across=v0.direction_to(v1).orthogonal()*twist*r
		var t=float(i)/(n-1)
		var tail=.19+3.46*t*(1.-t) if not closed else .71+.298*cos(10.*PI*t)
		var width=tail*(.36+.85*PRESSURE[(i+seed)&31])
		left[j]=path[j]-across*width*.53
		right[j]=path[j]+across*width
	e.draw_polyline(path,e.fade(e.INK,.617*k),r*1.266)
	e.strip(left,right,e.fade(ink,k))

# Frangible droplets. Use the contact clock, not wall time. In a hit stop
# their exact shape and displacement remain motionless.
static func spray(e:Layer,at:Vector2,front:Vector2,r:float,age:float,k:float,seed:int,ink:Color,n:int=5):
	if k<.07 or quiet(e) or not e.visible_point(at,r*2.):return
	var phase=clampf(age,.0,1.)
	var launch=phase*(2.-phase)
	var skew=front.orthogonal()
	for j in n:
		var f=PRESSURE[(j*3+seed)&31]
		var a=PRESSURE[(j*11+seed+5)&31]
		var slope=1. if j%2 else -1.
		var dir=(front*(.07+1.7*a)+skew*slope*(.29+f)).normalized()
		var p=at+dir*r*(.147+(.46+.872*f)*launch)+Vector2.DOWN*r*.36*phase*phase
		var s=r*(.041+.058*a)*(1.-.66*phase)
		var reach=dir*(1.719+2.31*f)*s
		var tint=e.INK if j%3==0 else ink
		if s>1.09:e.brush(p-reach,p+dir*s,1.42*s,e.fade(tint,k),seed+j,1)
		else:e.splinter(p-reach,p+dir*s,maxf(.61,s),e.fade(tint,k),.779)
		if f>.68:
			var dot=p+dir*s*2.461-skew*s*.481
			e.draw_circle(dot,maxf(.53,.486*s),e.fade(tint,.867*k),true,-1.,false)
