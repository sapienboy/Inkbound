extends Node2D
## Authoring coordinates are in 640 × 360 brush units. The viewport rasterizes
## geometry at 4 pixels per unit in HD, with subpixel world anchoring.
## Large sweeps are timed silhouettes, with uneven brush edges and separate glowing cores.
const INK=Color("0d1b27")
const NIGHT=Color("1f3240")
const WHITE=Color("fffbe3")
const PAPER=Color("e4e0c4")
const GOLD=Color("f6c860")
const PALE=Color("ffe595")
const MINT=Color("9af8de")
const JADE=Color("2cbbb3")
const LAGOON=Color("145767")
const BERRY=Color("662229")
const RED=Color("c33423")
const HOT=Color("f45424")
const ORANGE=Color("fe8a33")
const ICE=Color("8bdfed")
const LILAC=Color("aba0ed")
const SPARKS=[[LAGOON,JADE,MINT],[Color("372d57"),Color("8067c2"),LILAC],[BERRY,RED,HOT],[Color("753e1c"),Color("c98633"),GOLD],[BERRY,HOT,ORANGE],[Color("1a4869"),Color("2586a5"),ICE],[NIGHT,ORANGE,PALE],
	[LAGOON,JADE,ICE],[NIGHT,GOLD,PALE],[INK,ORANGE,PALE],[LAGOON,RED,WHITE],[NIGHT,JADE,MINT],[BERRY,HOT,PALE],[BERRY,ORANGE,GOLD],[NIGHT,LAGOON,WHITE],[INK,JADE,MINT],[BERRY,RED,GOLD],[NIGHT,JADE,MINT],
	[BERRY,ORANGE,PALE],[LAGOON,JADE,ICE],[BERRY,HOT,GOLD],[BERRY,RED,PALE],[NIGHT,GOLD,MINT],[INK,JADE,MINT],
	[LAGOON,ORANGE,PALE],[NIGHT,RED,WHITE],[INK,JADE,GOLD],[BERRY,ORANGE,WHITE],[NIGHT,LILAC,ICE],[INK,LAGOON,LILAC],
	[LAGOON,MINT,WHITE],[NIGHT,JADE,GOLD],[BERRY,HOT,PALE],[NIGHT,LILAC,PALE],[LAGOON,HOT,ICE],[BERRY,RED,GOLD],
	[NIGHT,JADE,MINT],[LAGOON,ICE,WHITE],[NIGHT,ICE,PALE],[INK,GOLD,PALE],[BERRY,LILAC,PALE],[NIGHT,GOLD,MINT],
	[NIGHT,GOLD,WHITE],[INK,LILAC,PALE],[NIGHT,LILAC,MINT],[INK,JADE,WHITE],[BERRY,ORANGE,PALE],[NIGHT,GOLD,PALE],
	[LAGOON,JADE,ICE],[NIGHT,ICE,WHITE],[LAGOON,JADE,MINT],[INK,ORANGE,WHITE],[BERRY,HOT,PALE],[NIGHT,GOLD,WHITE],
	[NIGHT,LAGOON,Color("bcebdc")]]
const STROKE=[
	[.024,.144,.15,.07],[.0,.269,.36,.17],[.0,.483,.67,.34],[.0,.742,.89,.68],
	[.0,.968,1.,.98],[.048,1.036,.973,1.],[.157,1.061,.836,.87],[.26,1.08,.68,.69],
	[.408,1.095,.54,.49],[.517,1.11,.328,.28],[.692,1.122,.154,.14],[.871,1.13,.052,.034]]
const BRISTLE=preload("res://assets/swordplay/sumi_trails.png")
const Ascension=preload("res://scripts/ascension.gd")
const Hand=preload("res://scripts/sword_ink.gd")
const Relief=preload("res://scripts/valley.gd")
var gpu=preload("res://scripts/gpu_brush.gd").new()
var view
var b
var small:=false
const Flourish=preload("res://scripts/weave_ink.gd")
var effect_mode:=0
# Enemy tells keep a neutral primary layer. Only optional ornament follows the style.
var decoration_mode:=0
var secondary:=1.
var urgent:=false
var simple:=false
var lavish:=false
var last_mode=-1
var t:=.0
var pp:=20.
var precision:=1.
var lag:=.0
var origin_eye:=Vector2.ZERO
var screen_height:=.0
var cam_up:=.0
var offset_hero:=Vector2.ZERO
var unfiltered_hero:=Vector2.INF
var snap_scale:=1.
var to_paper:=1.
var deck_in_view:=false
var quad=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
var triangle=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
var one_ink=PackedColorArray([Color.WHITE])
var no_uv=PackedVector2Array()
var straight_uv={}
var strip_uv={}
var cast_events=[]
var mark_events=[]
var ornament_events=[]
var contact_events=[]
var accent_left:=0
var surface_events=[]
var foreground=[]
var selected_hits={}
var cached_frame=-1.
var cached_serial=-1
var cached_battle=0
var cached_total=-1
var last_lead=-1
const FLASH_NAMES={"knot":true,"pierce":true,"wingcut":true,"glow":true,"crosscut":true,"link":true,"tag":true,"bloom":true,"crag":true,"splash":true,"lotus":true,"palm":true}
var d:=.478
var gleam
var count=0
var amount:=1.
var circles_cache={}
var strips_cache={}
var dense:=false
var packed_scene:=false

func _ready():
	gpu.setup(self)
	prepare_strokes()

func prepare_strokes():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var g=Gradient.new()
	g.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,.52),Color(1,1,1,.118),Color(1,1,1,.0)])
	g.offsets=PackedFloat32Array([0.,.21,.545,1.])
	gleam=GradientTexture2D.new()
	gleam.gradient=g
	gleam.fill=GradientTexture2D.FILL_RADIAL
	gleam.fill_from=Vector2(.5,.5)
	gleam.fill_to=Vector2(1.,.5)
	gleam.width=96
	gleam.height=96

func set_frame(hill,game,reduced:bool=false):
	view=hill
	b=game
	t=view.now
	lag=view.motion.delay
	pp=640./view.zoom
	d=view.slope
	# Cache the frame's orthographic basis in physical pixel coordinates.
	# Only the bridge changes the height of the play plane.
	origin_eye=view.eye
	screen_height=view.focus
	cam_up=view.root
	offset_hero=view.motion.hero
	unfiltered_hero=view.motion.raw if view.motion.smooth else Vector2.INF
	deck_in_view=absf(origin_eye.x-Relief.BRIDGE.x)<54. and absf(origin_eye.y-Relief.BRIDGE.y)<54.
	snap_scale=pp*precision
	to_paper=1./precision
	small=reduced
	simple=effect_mode==2
	lavish=effect_mode==1 and not reduced
	urgent=b!=null and b.pack.opportunity>=0
	# Keep the risk cue independent of the number of acquired items.
	# All three settings run the same combat simulation.
	dense=b!=null and (simple or b.events.size()>(102 if lavish else 64) or b.kit.picked.size()>=(21 if lavish else 12) or b.mobs.size()>=(121 if lavish else 92))
	packed_scene=b!=null and (simple or b.kit.picked.size()>=(26 if lavish else 16))
	secondary=.47 if simple else 1.24 if lavish else .87
	if urgent:secondary*=.56 if not lavish else .8
	gpu.frame(self)
	queue_redraw()

func project(at:Vector2,height:float=0.)->Vector2:
	if at==unfiltered_hero:at=offset_hero
	if deck_in_view:height+=Relief.height_at(at)
	var delta:=at-origin_eye
	var loc:=Vector2(delta.x,-delta.y*d-(height-screen_height)*cam_up)
	return Vector2(320.,180.)+(loc*snap_scale).round()*to_paper

func visible_point(v:Vector2,margin:float=32.)->bool:
	return v.x> -margin and v.x<640.+margin and v.y> -margin and v.y<360.+margin

func randj(i:float)->float:
	var n:=sin(i*127.15+7.72)*48122.2367
	return n-floorf(n)

func fade(c:Color,q:float)->Color:
	return Color(c,clampf(q*amount,.0,1.))

func glow(p:Vector2,w:float,h:float,c:Color,k:float):
	if k*amount<.017 or w<1. or p.x< -w or p.x>640.+w or p.y< -h or p.y>360.+h:return
	draw_texture_rect(gleam,Rect2(p-Vector2(w,h),Vector2(w,h)*2.),false,fade(c,k))

func ellipse(p:Vector2,r:float,ratio:float,c:Color,width:float=1.,start:float=0.,end:float=TAU,segments:int=56):
	if r<=1. or c.a<.038:return
	if p.x< -r-4. or p.x>644.+r or p.y< -r*ratio-4. or p.y>364.+r*ratio:return
	# Select enough vertices for the raster resolution, including the
	# small shield around the boots. Reuse full-circle samples by band.
	var sweep=absf(end-start)
	var arc_steps=ceili(sweep*sqrt(r*precision*.224))
	segments=clampi(arc_steps,4,100 if precision>2. else 58)
	if is_equal_approx(sweep,TAU):segments=clampi(ceili(segments*.125)*8,24,104)
	if is_zero_approx(start) and is_equal_approx(end,TAU):
		if not circles_cache.has(segments):
			var spokes=PackedVector2Array()
			for i in range(segments+1):spokes.append(Vector2.from_angle(float(i)*TAU/segments))
			circles_cache[segments]=spokes
		var m=Transform2D(Vector2(r,.0),Vector2(.0,r*ratio),p)
		draw_polyline(m*circles_cache[segments],c,width,false)
	elif is_equal_approx(ratio,1.):
		draw_arc(p,r,start,end,segments+1,c,width,false)
	else:
		draw_set_transform(p,.0,Vector2(1.,ratio))
		draw_arc(Vector2.ZERO,r,start,end,segments+1,c,width*(1.31 if ratio<.67 else 1.),false)
		draw_set_transform(Vector2.ZERO)

func splinter(start:Vector2,end:Vector2,width:float,c:Color,bias:float=.273):
	if c.a<.04:return
	var delta:=end-start
	if delta.length_squared()<.691:return
	var mid:=start+delta*bias
	var edge:=delta.orthogonal().normalized()*maxf(.59,width)
	quad[0]=start
	quad[1]=mid-edge
	quad[2]=end
	quad[3]=mid+edge
	one_ink[0]=c
	draw_primitive(quad,one_ink,no_uv)

# One draw for a complete stroke. Reuse stable atlas coordinates across
# animation frames, including at the point where a slow strike freezes.
func brush(at:Vector2,end:Vector2,half_width:float,ink:Color,seed:int=0,style:int=0):
	if ink.a<.032 or half_width<=.0:return
	var delta:Vector2=end-at
	if delta.length_squared()<.068:return
	var side:Vector2=delta.orthogonal().normalized()*maxf(.36,half_width)
	quad[0]=at-side
	quad[1]=end-side
	quad[2]=end+side
	quad[3]=at+side
	var sheet:=(seed&3)+4*clampi(style,0,2)
	if not straight_uv.has(sheet):
		var top:=sheet/12.
		var bottom:=top+1./12.
		straight_uv[sheet]=PackedVector2Array([Vector2(.0,top),Vector2(1.,top),Vector2(1.,bottom),Vector2(.0,bottom)])
	one_ink[0]=ink
	draw_primitive(quad,one_ink,straight_uv[sheet],BRISTLE)

func strip(left:PackedVector2Array,right:PackedVector2Array,col:Color):
	if col.a<.032:return
	var n=left.size()
	if n<2 or n!=right.size():return
	index_strip(n)
	var points=left.duplicate()
	points.append_array(right)
	one_ink[0]=col
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),strips_cache[n],points,one_ink)

func index_strip(n:int):
	if strips_cache.has(n):return
	var indices=PackedInt32Array()
	for j in n-1:indices.append_array(PackedInt32Array([j,j+n,j+1,j+1,j+n,j+1+n]))
	strips_cache[n]=indices

# Conform the same brush to a curved edge. Each pair of points is sampled
# at the same instant on the two banks, so the bristles cannot swim.
func ribbon(left:PackedVector2Array,right:PackedVector2Array,ink:Color,seed:int=0,style:int=0):
	if ink.a<.032:return
	var n=left.size()
	if n<2 or n!=right.size():return
	index_strip(n)
	var row=(seed&3)+4*clampi(style,0,2)
	var key=n*12+row
	if not strip_uv.has(key):
		var uv=PackedVector2Array()
		uv.resize(n*2)
		for j in n:
			var x=float(j)/(n-1)
			uv[j]=Vector2(x,row/12.)
			uv[j+n]=Vector2(x,(row+1.)/12.)
		strip_uv[key]=uv
	var points=left.duplicate()
	points.append_array(right)
	one_ink[0]=ink
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),strips_cache[n],points,one_ink,strip_uv[key],PackedInt32Array(),PackedFloat32Array(),BRISTLE.get_rid())

func glint(p:Vector2,weight:float,col:Color,q:float,ang:float=.15):
	if weight<.51 or q<.041:return
	var dir=Vector2.from_angle(ang)*weight
	var cross=dir.orthogonal()*.612
	glow(p,weight*1.5,weight*1.44,col,.571*q)
	splinter(p-dir,p+dir,weight*.069+.572,fade(WHITE,q),.5)
	splinter(p-cross,p+cross,weight*.077+.511,fade(WHITE,q),.5)

func flame_tip(p:Vector2,tail:Vector2,r:float,k:float,phase:float):
	# The hook breaks away from the main mass on the last two beats.
	if k<.04 or tail.length_squared()<1.2:return
	var n=tail.orthogonal().normalized()*r
	var curl=sin(phase*6.28)
	var end=p+tail+n*.47*curl
	var shape=[
		p+n*.09,p+tail*.18+n*(.66+.18*curl),p+tail*.61+n*(.14+.61*curl),
		p+tail*.64+n*(.12+.34*curl),p+tail*.859+n*(.257+.377*curl),end]
	var reverse=[p-n*.214,p+tail*.18-n*.58,p+tail*.435-n*(.431-.113*curl),
		p+tail*.56+n*(.175*curl-.198),p+tail*.79+n*(.43*curl-.136),end]
	strip(PackedVector2Array(shape),PackedVector2Array(reverse),fade(HOT,k))
	splinter(p+tail*.011,p+tail*.671+n*.182*curl,r*.331,fade(GOLD,k),.31)
	if k>.47:splinter(p,p+tail*.379,r*.204,fade(WHITE,k*.943))

func weapon_arc(e,u:float):
	if e.id==b.BARE:
		Hand.sword(self,e,u)
		return
	var fire:bool=e.id==4 or e.get("fire_edge",false)
	# Continuous travel between the hand-painted key profiles.
	var stamp=clampf(u*(STROKE.size()-1),.0,STROKE.size()-1.)
	var head=mini(int(stamp),STROKE.size()-2)
	var key0=STROKE[head]
	var key1=STROKE[head+1]
	var key=Vector4(lerpf(key0[0],key1[0],stamp-head),lerpf(key0[1],key1[1],stamp-head),lerpf(key0[2],key1[2],stamp-head),lerpf(key0[3],key1[3],stamp-head))
	var alpha=clampf((1.-u)*1.82,.0,1.)
	var side:float=e.get("side",1)
	var base:Vector2=project(e.p,e.z)
	var radius:float=e.r*pp
	var span:float=3.55 if e.big else 2.81
	var strength:float=(.115 if not e.big else .162)*radius*key[2]
	if fire:strength*=1.247
	var path:=PackedVector2Array()
	var inner:=PackedVector2Array()
	var outer:=PackedVector2Array()
	var core:=PackedVector2Array()
	var width:=PackedVector2Array()
	var warm:=PackedVector2Array()
	var fibers:=PackedVector2Array()
	var luxury:bool=not small and not simple and not dense and (e.big or fire)
	var phase=u*9.
	var steps:int=24 if small else 32 if dense and not luxury else 52
	var tint=SPARKS[4] if fire else SPARKS[e.id]
	var first_angle:float=e.a
	var tag:int=e.n
	var heavy:bool=e.big
	path.resize(steps+1)
	inner.resize(steps+1)
	outer.resize(steps+1)
	core.resize(steps+1)
	width.resize(steps+1)
	warm.resize(steps+1)
	for i:int in range(steps+1):
		var f:float=float(i)/steps
		var frac:float=lerpf(key[0],key[1],f)
		var ang:float=first_angle+side*(frac-.485)*span
		var h:float=pow(maxf(0.,sin(f*PI)),.738)
		var drag:float=sin(8.*frac+u*3.)*(.031 if heavy else .014)
		var ca:=cos(ang)
		var sa:=sin(ang)
		var dir:Vector2=Vector2(ca,-sa*d)
		var normal:Vector2=Vector2(ca*d,-sa).normalized()
		var v:Vector2=base+dir*(radius*(.853+.095*frac+drag))
		v.y+=(frac-.44)*strength*.822*side
		var width_at:float=h*(.24+.83*f)*strength
		var scar:float=(.214*randj(i+tag*7.)-.09)*width_at
		var broken:float=sin(36.*frac+u*8.)*.35+.31*randj(21.*f+tag)
		var cutoff:float=broken*width_at if fire else scar+(.11*width_at*sin(27.*frac+2.*u))
		path[i]=v
		outer[i]=v+normal*(width_at*.238+scar*.3)
		warm[i]=v-normal*width_at*(.49+broken*.23)
		inner[i]=v-normal*(width_at*1.07+cutoff)
		core[i]=v-normal*(width_at*.197+scar*.661)
		width[i]=v+normal*(width_at*.521+scar)
		if luxury:
			var wind:float=sin(15.2*f-2.7*u)*.084
			fibers.append(v-normal*(width_at*(1.28+wind)+h*2.15))
		if fire and i%4==0 and i>2 and i<steps-1 and not small:
			var tail:Vector2= -normal*width_at*(.611+1.019*randj(i))+dir.orthogonal()*side*width_at*2.08
			flame_tip(inner[i],tail,width_at*.506,key[3],phase*.181+f*2.)
	if not small:
		draw_polyline(inner,fade(INK,.66*alpha),2.14)
		draw_polyline(width,fade(tint[0],.76*alpha),1.52)
	strip(inner,outer,fade(tint[0],.939*alpha))
	strip(warm,outer,fade(tint[1],alpha))
	strip(core,width,fade(GOLD if fire else tint[2],alpha))
	strip(core,outer,fade(WHITE,alpha))
	if not small:
		draw_polyline(path,fade(WHITE,alpha),1.25)
		for i in range(2,steps-4,3):
			var start=width[i]+(width[i]-inner[i])*.311
			splinter(start,start+width[i+3]-width[i],.68,fade(ORANGE if fire else tint[2],alpha*.826))
		if e.big:glint(path[steps-5],strength*.811,GOLD if fire else tint[2],alpha)
	if luxury:
		# Dry brush filaments taper away from the cutting edge. The white
		# seam leads, then breaks into drifting flecks on the recovery.
		var rim=PALE if fire else tint[2]
		ribbon(inner,width,fade(rim,alpha*.79),e.n,2)
		for piece in [[4,12],[16,31],[33,43]]:
			var brush=fibers.slice(piece[0],piece[1])
			draw_polyline(brush,fade(tint[0],alpha*.75),1.19,false)
			draw_polyline(brush,fade(rim,alpha*.93),.48,false)
		var fin=clampi(roundi(steps*(.9-u*.31)),2,steps-1)
		var along=(path[fin+1]-path[fin-1]).normalized()
		var k=smoothstep(.0,.136,u)*(1.-smoothstep(.287,.814,u))
		var spark=path[fin]
		glint(spark,(13.5 if e.big else 9.7)*k,rim,k,along.angle())
		for j in 5:
			var slot=mini(steps-2,7+j*9)
			var axis=(path[slot+1]-path[slot-1]).normalized()
			var normal:Vector2=(width[slot]-inner[slot]).normalized()
			var peel=width[slot]+normal*((1.-pow(1.-u,2.))*randj(slot)*13.+1.78)
			var fleck=axis*(3.77+5.*randj(slot+e.n))
			splinter(peel-fleck*.48,peel+fleck,.586,fade(WHITE,alpha*.875))

# Profile constants depend only on how many swords the current tier draws.
# Packed doubles preserve the previous per-frame angle and random offsets.
var sword_profiles={}
func sword_profile(n:int)->PackedFloat64Array:
	if sword_profiles.has(n):return sword_profiles[n]
	var data=PackedFloat64Array()
	for i:int in n:
		var f:=float(i)/n
		var spread:=randj(i+138.)-.5
		data.append_array(PackedFloat64Array([f*2.364,.152*spread,5.91*spread,
			spread*48.*sin(f*4.),7.3*cos(f*3.73),7.3*cos(f*3.73+1.),
			10.+(1.-f)*14.36+randj(22.+i)*7.,(1.-f)*1.85+.417,.646+.345*randj(i)]))
	sword_profiles[n]=data
	return data

func swarm(at:Vector2,age:float):
	var radius:=pp*(2.461+2.119*sin(minf(age*4.785,1.57))+2.544*smoothstep(.41,1.16,age))
	var center:=project(at,1.442)
	var alpha:=(1.-smoothstep(1.08,1.489,age))*smoothstep(.0,.153,age)
	var n:=14 if small else 29 if dense else 47
	var data:=sword_profile(n)
	for side:int in 2:
		var spin:=age*5.725+side*PI
		for i:int in n:
			var s:=9*i
			var q:=spin-data[s]+data[s+1]
			var ca:=cos(q)
			var sa:=sin(q)
			var dx:=Vector2(ca,-sa*d)
			var tip:=center+dx*(radius+data[s+3]+data[s+4+side])
			tip.y-=13.11*sin(q+age*2.201)+data[s+2]
			var dir:=Vector2(-sa,-ca*d).normalized()
			var end:=tip-dir*data[s+6]
			var width:=data[s+7]
			var k:=alpha*data[s+8]
			glow(tip,11.,7.,MINT,k*.415)
			splinter(end,tip,width+.845,fade(LAGOON,k),.27)
			splinter(end+dir*1.12,tip,width,fade(JADE,k),.422)
			splinter(end+dir*4.1,tip,width*.464,fade(WHITE,k),.56)
			if i%6==0:
				draw_line(end+dir*3.,end-dir*14.5,fade(MINT,k*.648),1.)
		var focus=center+Vector2(cos(spin),-sin(spin)*d)*(radius+7.3*cos(side))
		glint(focus,15.2,MINT,alpha)
	if age<.63:
		var r=radius*(1.-age*.832)
		ellipse(center,r,.48,fade(MINT,.68*alpha),1.,age*4.,age*4.+4.53)

func electric(e,u:float):
	Hand.bolt(self,e,u)

func dash_line(e,u:float):
	Hand.footwork(self,e,u)

func break_seal(e,u:float):
	# Two halves of a broken seal shear apart from the landing point.
	var at=project(e.p,.52)
	var k=1.-smoothstep(.21,.97,u)
	var span=pp*e.r*(.31+.86*(1.-pow(1.-u,3.)))
	for side in [-1.,1.]:
		var a= -e.a+PI*.5*side
		var az=a+u*.49
		var start=az-.92
		var end=az+1.34-.61*u
		Hand.crescent(self,at,span,d,start,end-start,10.6,fade(INK,.94*k),e.n)
		Hand.crescent(self,at,span,d,start,end-start,6.96,fade(GOLD,k),e.n,1)
		Hand.crescent(self,at,span,d,start,end-start,3.53,fade(WHITE,k),e.n,1)
		if not small and not simple:
			Hand.crescent(self,at,span-7.1,d,start-.17,end-start+.16,6.,fade(MINT,k),e.n,2)
		if small:continue
		for i in 7:
			var dir=Vector2(cos(start+.27*i),sin(start+.27*i)*d)
			var root=at+dir*(span+2.+3.*randj(i))
			var tip=root+dir*(3.+u*(13.+11.*randj(e.n+i)))
			splinter(root,tip,2.63,fade(INK,k))
			splinter(root,tip,1.29,fade(MINT,k))
		var lead=at+Vector2(cos(end),sin(end)*d)*span
		glint(lead,9.5,PALE,k,az)

func pulse(e,u:float):
	var p=project(e.p)
	var color=SPARKS[e.id]
	var ring=e.name=="ring"
	var inward=e.get("inward",false)
	var width=e.r*pp
	var r=width*((1.-u)**.729 if inward else (1.-(1.-u)**3))
	var k=1.-u**1.37
	if e.name=="charge":
		r=width*(1.2-.42*u)
		k=.53+.41*u
	if e.name=="find":p.y-=21.
	ellipse(p,r,d,fade(color[0],k*.762),2.2)
	ellipse(p,r*.986,d,fade(color[2],k),1.42)
	if not small:
		ellipse(p,r*.857,d,fade(WHITE,k*.912),1.,u*2.35,u*2.35+4.03)
		var n=(6 if not e.big else 10) if dense else 12 if not e.big else 24
		for i in n:
			var q=TAU*i/n+u*.69
			var pt=p+Vector2(cos(q),sin(q)*d)*r
			if e.id==3:
				var to=p+Vector2(cos(q+.34),sin(q+.34)*d)*r*(.7 if inward else 1.032)
				splinter(pt,to-Vector2(0.,4.),2.121,fade(color[1],k))
				splinter(pt,to-Vector2(0.,6.),.872,fade(PALE,k))
			elif e.id==5:
				if (pt-project(b.p,1.)).length()<28. or i%3==2:continue
				var end=pt+Vector2(cos(q)*14.,-38.)*(.43+randj(i*2.66))
				splinter(pt,end,4.37,fade(LAGOON,k))
				splinter(pt+Vector2(0.,-1.),end,2.37,fade(ICE,k))
				splinter(pt+Vector2(-2.,-2.),end,.922,fade(WHITE,k))
			else:
				splinter(pt,pt+Vector2(5.*cos(q),-13.-8.*randj(i)),1.12,fade(color[2],k))

# Only the numbers used by the contact painter are positive.
# Negative values identify contacts without testing five string patterns.
const EVENT_CODES={"hit":-1,"kill":-2,"block":-3,"hurt":-4,"ice":-5,"slash":1,"pierce":2,"palm":3,"bloom":4}
const FOREGROUND_NAMES={"dash":true,"palm":true,"tag":true}
const SWORD_NAMES={"slash":true,"sunder":true,"ghost":true,"counter":true}
func choose_impacts()->Dictionary:
	# Traverse in creation order to associate the cut with its contact.
	# Only project hits that can still win a slot, starting with the hero.
	var crowded=b.events.size()>46 or b.mobs.size()>75 or b.kit.picked.size()>7
	var scale_px:=28. if crowded or small else 19.
	var limit:=5 if small or simple else 14 if lavish else 9 if crowded else 16
	var selected={}
	var cells={}
	var order=[[],[],[],[],[]]
	var forms={}
	var mode:=0
	var age:=-1.
	var lead:int=b.ultimate_id if b.ultimate>.0 else b.kit.highlighted
	cast_events.clear()
	mark_events.clear()
	surface_events.clear()
	foreground.clear()
	ornament_events.clear()
	contact_events.clear()
	var bare:int=b.BARE
	for e:Dictionary in b.events:
		var next_age:float=e.age
		if absf(next_age-age)>.00001:
			mode=0
			age=next_age
		var key:String=e.name
		var kind:int=EVENT_CODES.get(key,0)
		var id:int=e.id
		if kind<0:
			var form:=mode if id==bare or (mode==1 and id==4) else 0
			if form>0:forms[e.n]=form
			var priority:=4 if kind==-4 else 3 if kind==-3 and e.big else 2 if form>0 or id==lead and e.big else 1 if kind==-2 or id==lead else 0
			order[priority].append(e)
			if kind==-1 and id==lead:mark_events.append(e)
			continue
		mode=kind
		if key=="craft":mark_events.append(e)
		elif key=="ultimate":cast_events.append(e)
		elif FOREGROUND_NAMES.has(key) or (kind==2 and id==6) or (kind==4 and id==17) or (id==bare and SWORD_NAMES.has(key)):
			foreground.append(e)
		elif FLASH_NAMES.has(key):ornament_events.append(e)
		else:surface_events.append(e)
	mark_events.reverse()
	surface_events.reverse()
	ornament_events.reverse()
	for j in range(4,-1,-1):
		var list:Array=order[j]
		for i in range(list.size()-1,-1,-1):
			var hit:Dictionary=list[i]
			var p:=project(hit.p,hit.z)
			if not visible_point(p,16.):continue
			var cell:=Vector2i((p/scale_px).floor())
			if cells.has(cell):continue
			cells[cell]=true
			selected[hit.n]=forms.get(hit.n,0)
			contact_events.append(hit)
			if selected.size()>=limit:break
		if selected.size()>=limit:break
	contact_events.sort_custom(func(a,q):return a.n>q.n)
	return selected

func strike_mark(p:Vector2,dir:Vector2,form:int,k:float,r:float,u:float,heavy:bool):
	var side=dir.orthogonal()
	var main=p+dir*(r*.109)
	var span=r*(.62+.37*(1.-u))
	match form:
		1:
			# Sword. The inner nick cuts across the direction of knockback.
			var cut=(side*.88+dir*.533).normalized()*span
			splinter(main-cut,main+cut,2.71,fade(LAGOON,k),.428)
			splinter(main-cut*.748,main+cut*.968,1.021,fade(WHITE,k),.421)
			if not small and not dense and u<.387:
				var pulse=1.-smoothstep(.073,.387,u)
				glint(main,(11.84 if heavy else 7.45)*pulse,MINT,pulse,cut.angle())
			if not small and heavy:
				draw_line(main+dir*3.-cut*.446,main+dir*3.+cut*.742,fade(MINT,k*.92),1.)
		2:
			# Spear. Two short barbs continue along the thrust axis.
			var tip=main+dir*span*1.19
			splinter(main-dir*span*.746,tip,2.733,fade(INK,k))
			splinter(main-dir*span*.711,tip,1.097,fade(PALE,k))
			for s in [-1.,1.]:
				var barb=main-dir*span*.319+side*span*.482*s
				splinter(barb,main+dir*span*.361,1.84,fade(BERRY,k))
				splinter(barb,main+dir*span*.361,.956,fade(PALE,k))
		3:
			# Palm. A compression front rolls out of the contact point.
			var a=dir.angle()
			var radius=span*(.352+u*.821)
			ellipse(main,radius,.81,fade(INK,k*.93),2.62,a-1.143,a+1.143,12)
			ellipse(main,radius,.81,fade(PALE,k),1.16,a-1.143,a+1.143,12)
			if not small:ellipse(main,radius*.694,.81,fade(GOLD,k),1.,a-.67,a+.807,9)
		4:
			# Seal. Red and unbleached paper split into two curled scraps.
			for s in [-1.,1.]:
				var tip=main+side*s*span*(.391+u*.816)-Vector2(0.,u*9.)
				var flap=Vector2.from_angle(dir.angle()+s*(.73+u*3.13))*span*.247
				splinter(tip-flap,tip+flap,2.94,fade(BERRY,k),.51)
				splinter(tip-flap*.874,tip+flap*.78,1.334,fade(PALE,k),.52)
				draw_line(tip,tip+flap*.564,fade(RED,k),1.)
		_:
			splinter(main-dir*span*.61,main+dir*span*.77,1.389,fade(PALE,k),.41)

func contact(e,u:float,form:int=0):
	var p=project(e.p,e.z)
	var dir=Vector2(cos(e.a),-sin(e.a)*d).normalized()
	var side=dir.orthogonal()
	var crowd=b.events.size()>46 or b.mobs.size()>75
	var k=1.-smoothstep(.067,.871,u)
	if k*amount<.034 and e.name!="hurt":return
	var travel=1.-pow(1.-u,2.718)
	var radius=(19.4 if e.big else 12.9)*(.78 if crowd and not form else 1.)*(.771 if small else 1.)
	var count=2 if small else 3 if crowd else 7 if e.big else 5
	if accent_left>0 and u<(.37 if e.name=="kill" else .722) and (form>0 or e.name=="block" or e.name=="kill" and e.big):
		Hand.impact(self,e,p,dir,form,u,radius)
		accent_left-=1
	if e.name=="hit" or (e.name=="kill" and form>0 and u<.57):
		strike_mark(p,dir,form,k if e.name=="hit" else k*(1.-smoothstep(.19,.57,u)),radius,u,e.big)
		if e.name=="hit" and (small or crowd):return
	if e.name=="hurt":
		# Chip the rim of the guard towards the incoming blow. The clear
		# central strip remains open through the entire response.
		var at=p-dir*17.
		var a=(-dir).angle()
		ellipse(p,18.+travel*6.,.965,fade(BERRY,k),3.14,a-.879,a+.879,13)
		ellipse(p,17.+travel*6.,.965,fade(ORANGE,k),1.21,a-.835,a+.835,13)
		splinter(at-side*14.,at+side*11.,1.836,fade(WHITE,k))
		p=at
	# Keep the central contact, deflection and weapon marks in this layer.
	# One instance gives the GPU the trajectory of all outgoing fragments.
	var kind:=0
	match e.name:
		"kill":kind=1
		"block":kind=2 if e.big else 3
		"ice":kind=4
		"hurt":kind=5
	gpu.add(p,kind,radius,u,dir.angle(),k*amount,e.n,count)
	if kind==1:splinter(p-dir*4.,p+dir*9.,1.69,fade(INK,k))

func scarlet(e,u:float):
	var p=project(e.p,.06)
	var a=e.a
	var c=u*1.27
	var edge=Vector2(cos(a),-sin(a)*d)
	var k=(1.-u)**.952
	var shift=p+edge*(c*9.)
	var r=pp*e.r
	glow(shift,r*1.25,r*.72,ORANGE,.462*k)
	var torso:=project(b.p,1.316)
	for i in (1 if small else 4):
		var offset=(randj(i+e.n)-.5)*r
		var base=shift+Vector2(offset,-absf(offset)*.27)
		if (base-torso).length()<34.:continue
		var dir=edge*(16.+6.*randj(i))-Vector2(0.,15.+16.*randj(e.n-i))
		flame_tip(base,dir*(.36+.911*sqrt(u)),(5.+randj(e.n+i*17.)*7.)*k,k,c+float(i)/5.)

func fire_field():
	var n=b.fire.size()
	var many=n>12
	var hbudget=4 if simple else 10 if dense and b.ultimate_id!=4 else 25
	for i in range(n-1,-1,-1):
		if hbudget<=0:break
		var f=b.fire[i]
		var base=project(f.p,.04)
		if not visible_point(base,77.):continue
		hbudget-=1
		var w=f.r*pp
		var k=clampf(minf(f.age*8.,(f.life-f.age)*3.),0.,1.)
		var phase=fposmod(f.age+f.a,1./1.721)
		var nfire=1 if small or simple or (packed_scene and b.ultimate_id!=4) or dense and many else 2 if dense else (3 if many else 6)
		if not many and not dense:
			glow(base,w*1.34,w*.691,ORANGE,k*.197)
		# The field radius and age come from the same patch as the damage.
		gpu.add(base,6,w,phase,fposmod(f.a,TAU),k*amount*(.72 if many else 1.),roundi(f.a*119.),nfire*2)

func blades():
	var shown=0
	for proj in b.swords:
		var primary=proj.credit==b.BARE or b.ultimate>.0 and proj.credit==b.ultimate_id
		if not primary:
			if shown>=(3 if simple else 6 if urgent else 12 if packed_scene and not lavish else 24):continue
			shown+=1
		amount=1. if primary else minf(1.,secondary)
		var pos:Vector2=proj.prev.lerp(proj.pos,view.motion.weight)
		var delta:Vector2=proj.pos-proj.prev
		var y=project(pos,proj.z-b.world.terrain(pos))
		var dir=Vector2(delta.x,-delta.y*d).normalized()
		var tip=y+dir*(11. if proj.big else 5.)
		var trail=project(proj.p,proj.start_z-b.world.terrain(proj.p))
		var v=y-trail
		trail=y-v.limit_length(66.)
		var w=3.24 if proj.big else 1.92
		splinter(trail,tip,w+.96,fade(LAGOON,.643),.613)
		splinter(trail,tip,w,fade(JADE,.91),.637)
		splinter(trail,tip,w*.61,fade(WHITE,.966),.748)
		if not small:glow(tip,9.,9.,MINT,.67 if dense else .81)
	amount=1. if b.ultimate>.0 and b.ultimate_id==5 else minf(1.,secondary)
	for s in b.shards:
		var tip=project(s.p,s.z)
		if not visible_point(tip,22.):continue
		var v=Vector2(cos(s.a),-sin(s.a)*d)*(9.6 if dense and b.ultimate_id!=5 else 13.54)
		splinter(tip-v,tip+v,4.391,fade(LAGOON,.883))
		splinter(tip-v*.862,tip+v,3.054,fade(ICE,1.))
		splinter(tip-v*.621,tip+v,1.352,fade(WHITE,1.))
		splinter(tip-v*.42,tip+v.orthogonal()*1.31,1.352,fade(ICE,.81))
		if not small and not simple:glow(tip,12.,12.,ICE,.383)
	amount=1.

var winds=preload("res://scripts/four_winds.gd").new()
func climate():
	winds.show(self)

func chest(c):
	var pos=project(c.p,.688+.151*sin(c.age*5.316))
	ellipse(pos+Vector2(0,13.),16.,.435,PALE,1.217)
	glow(pos,29.,33.,GOLD,.905)
	var r=Rect2(pos-Vector2(9,7),Vector2(18,14))
	draw_rect(r,INK)
	draw_rect(r.grow(-1.),Color("713124"))
	draw_rect(r.grow(-2.),GOLD,false,1.)
	draw_line(pos+Vector2(-8,-2),pos+Vector2(8,-2),GOLD,2.)
	for i in [-1,1]:draw_line(pos+Vector2(5.*i,-6.),pos+Vector2(5.*i,6.),ORANGE,1.56)
	draw_rect(Rect2(pos-Vector2(1.5,3.),Vector2(3,5)),WHITE)
	glint(pos+Vector2(7,-6),8.,PALE,.86,0.)

const RidgeArt=preload("res://scripts/ridge_art.gd")
var field=preload("res://scripts/field_paint.gd").new()
func ornaments():
	pass

# Five painters used to rescan hundreds of hit events every redraw. Keep
# the order, and prepare only the visible contacts once per simulation tick.
func index_events():
	var lead=b.ultimate_id if b.ultimate>.0 else b.kit.highlighted
	if cached_frame==b.time and cached_battle==b.get_instance_id() and cached_serial==b.fx_serial and cached_total==b.events.size() and last_lead==lead and last_mode==effect_mode:return
	cached_battle=b.get_instance_id()
	cached_frame=b.time
	cached_serial=b.fx_serial
	cached_total=b.events.size()
	last_lead=lead
	last_mode=effect_mode
	selected_hits=choose_impacts()

func _draw():
	if not view:return
	amount=1.
	gpu.begin()
	climate()
	if not b:
		gpu.finish()
		return
	RidgeArt.site(self)
	Flourish.water(self)
	var at=project(b.p)
	if b.shield>.0:
		ellipse(at,.93*pp,d,fade(WHITE,clampf(b.shield*4.,0.,1.)),1.42)
	amount=.83 if b.ultimate_id==4 and b.ultimate>0. else secondary*(.64 if b.kit.picked.size()<7 else .44)
	fire_field()
	amount=1.
	if b.ultimate>.0:
		match b.ultimate_id:
			0:swarm(b.origin,1.64-b.ultimate)
			4:
				var phase=1.64-b.ultimate
				if phase<.369:
					var p=project(b.p,1.38)
					glint(p,8.+27.*phase,GOLD,1.)
					for i in 6:
						var a=i*TAU/6.+phase*9.38
						var pt=p+Vector2(cos(a),sin(a)*.67)*(1.-phase*2.71)*37.
						splinter(pt,pt+Vector2.from_angle(a+1.6)*7.,1.72,BERRY)
	view.impact.ink.spray(self)
	blades()
	index_events()
	var impacts=selected_hits
	var rings=0
	var busy=simple or b.kit.picked.size()>7
	var embers=0
	var sparks=0
	var support_sweeps=0
	var trail_count=0
	var prominent=b.ultimate_id if b.ultimate>0. else b.kit.highlighted
	var main_sparks=0
	var main_rings=0
	var main_trails=0
	for e in surface_events:
		var u=clampf((e.age-lag)/e.life,.0,1.)
		var id=e.id
		var main=id==b.BARE or id==prominent
		amount=1. if main else secondary*((.48 if e.big else .319) if dense else .713 if e.big or not busy else .492)
		match e.name:
			"slash":
				if dense and not main:
					if support_sweeps>=1 or u>.74:continue
					support_sweeps+=1
				weapon_arc(e,u)
			"bolt","arc":
				if main:
					if main_sparks>=(3 if small or simple else 5 if urgent else 10):continue
					main_sparks+=1
				else:
					if sparks>=(1 if simple else 2 if small or dense else 6) or u>.77:continue
					sparks+=1
				electric(e,u)
			"ring","gift","summon","charge","quake","vanish":
				if e.name in ["ring","charge"]:
					if main:
						if main_rings>=(2 if small else 4):continue
						main_rings+=1
					else:
						if rings>=(1 if small else 2 if busy else 5):continue
						rings+=1
				pulse(e,u)
			"dash","ghost","scar","sunder":
				if main:
					if main_trails>=(2 if simple else 3 if urgent and not lavish else 6 if not lavish else 10):continue
					main_trails+=1
					if urgent and not lavish:amount=.76
				if dense and not main and e.name!="dash":
					if u>.648 or trail_count>=(1 if simple or urgent else 3):continue
					trail_count+=1
				dash_line(e,u)
			"flame":
				if embers<(2 if simple else 3 if small else 4 if dense and not main else 10):scarlet(e,u)
				embers+=1
	amount=1.
	ornaments()
	Flourish.draw(self)
	Ascension.draw(self)
	# Silhouettes of the actual hero's hand and counter come last. Never
	# spend this budget on a secondary shadow from the relic pool.
	amount=1.
	Hand.gather(self)
	for e in foreground:
		var phase=clampf((e.age-lag)/e.life,.0,1.)
		match e.name:
			"slash":weapon_arc(e,phase)
			"counter":break_seal(e,phase)
			"pierce":Hand.spear(self,e,phase)
			"palm":Hand.palm(self,e,phase)
			"tag":Hand.seal(self,e,phase)
			"bloom":Hand.stamp(self,e,phase)
			_:dash_line(e,phase)
	# A spear or seal can cross the target in the same frame. Keep the
	# contact scar above the stroke but below the danger indicators.
	accent_left=0 if small or simple else 1 if urgent else 4 if lavish else 2 if dense else 3
	for e in contact_events:
		var main=e.id==b.BARE or e.id==prominent
		amount=1. if main else secondary*((.48 if e.big else .319) if dense else .713 if e.big or not busy else .492)
		contact(e,clampf((e.age-lag)/e.life,.0,1.),impacts[e.n])
	amount=1.
	for pickup in b.chests:chest(pickup)
	field.trail(self)
	RidgeArt.extras(self)
	gpu.finish()
