extends RefCounted
## Sword, spear, palm and seal share the same bristles, with a different
## pressure curve and direction for each technique. This layer reads the
## current simulation frame only. It cannot delay a hit or enqueue a spell.

const PALM=preload("res://assets/swordplay/mountain_hand.png")
const PAPER=preload("res://assets/swordplay/soul_talisman.png")
const ORDER=preload("res://assets/swordplay/soul_stamp.png")
static var tex_uv=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])

# A bowed or double-bent stroke. Keep the width in the projected plane.
static func silk(f,start:Vector2,end:Vector2,bow:float,return_bow:float,width:float,ink:Color,seed:int,style:int=0):
	if ink.a<.04 or width<.23:return
	var span=end-start
	if span.length_squared()<2.:return
	var side:Vector2=span.orthogonal().normalized()
	var n:int=8 if f.small or f.simple else 14
	var l=PackedVector2Array()
	var r=PackedVector2Array()
	l.resize(n+1)
	r.resize(n+1)
	for i:int in n+1:
		var v:float=float(i)/n
		var p:Vector2=start+span*v+side*(sin(v*PI)*bow+sin(v*TAU)*return_bow)
		l[i]=p+side*width
		r[i]=p-side*width
	f.ribbon(l,r,ink,seed,style)

# A pressure wave or a split curl, measured on the ground ellipse.
static func crescent(f,p:Vector2,radius:float,ratio:float,start:float,span:float,w:float,ink:Color,seed:int,style:int=0):
	if radius<.65 or ink.a<.036:return
	var n:int=clampi(ceili(absf(span)*sqrt(radius)*1.08),7,35 if f.small or f.simple else 57)
	var l=PackedVector2Array()
	var r=PackedVector2Array()
	l.resize(n+1)
	r.resize(n+1)
	for i:int in n+1:
		var v:float=float(i)/n
		var a:float=start+span*v
		var axis:Vector2=Vector2.from_angle(a)*Vector2(1.,ratio)
		var at:Vector2=p+axis*(radius-w*.18*(1.-v))
		var cross:Vector2=axis*w
		l[i]=at-cross
		r[i]=at+cross
	f.ribbon(l,r,ink,seed,style)

# A quick breath at the hand, never a preview of a target that might
# disappear or be replaced during the wind-up.
static func gather(f):
	var a=f.b.swing
	if not a or f.b.dash>.0 or f.small or f.simple:return
	var length=f.b.gesture_end-f.b.gesture_at
	if length<=0. or f.b.accent!=1:return
	var phase=1.-(a.left+f.lag)/(length*(.456 if a.big else .379))
	if phase<=.04:return
	var k=smoothstep(.05,.89,phase)
	var axis=Vector2(cos(a.a),-sin(a.a)*f.d).normalized()
	var side=axis.orthogonal()*a.side
	var at=f.project(f.b.p,1.13)
	var reach=clampf(f.pp,14.,26.)
	var tint=[f.MINT,f.MINT,f.PALE,f.GOLD,f.ORANGE][a.mode]
	var edge=at+axis*(reach*.8)
	match a.mode:
		1:edge=at+(axis*.32-side*.95)*reach*(1.2-.38*k)
		2:edge=at+axis*reach*(1.18-.32*k)
		3:edge=at+axis*reach*.63+side*reach*.29
		4:edge=at+Vector2(0.,-reach*.87)+axis*reach*.84
	var size=12.4 if a.big else 6.2
	f.glow(edge,size*2.2,size*1.58,tint,.44*k)
	f.glint(edge,size*k,tint,k,axis.angle()-.369)
	if not a.big or f.urgent:return
	for j in 3:
		var delta=Vector2.from_angle(TAU*j/3.+phase*.97+a.a)
		var root=edge+delta*(5.+22.*(1.-phase))
		f.brush(root+delta*13.,root,2.68,f.fade(f.INK,.73*k),j)
		f.brush(root+delta*11.,root,1.43,f.fade(tint,k),j,1)

# Draw a cut in the direction of the live sword. The wet leading lip
# reaches the forward contact on frame zero. The receding ink peels
# from the inside bank and never runs back towards the hilt.
static func sword(f,e,u:float):
	var heavy:bool=bool(e.big)
	var hot:bool=bool(e.get("fire_edge",false))
	var k:float=1.-smoothstep(.36,.97,u)
	if k<.028:return
	var spare:bool=f.simple or f.small or f.urgent and not f.lavish
	var signed_span:float=(3.446 if heavy else 2.708)*e.get("side",1)
	var r:float=e.r*f.pp
	var p:Vector2=f.project(e.p,e.z)
	var pressure:float=(.55+.45*smoothstep(.0,.17,u))*(1.-smoothstep(.28,1.,u)*.81)
	var wide:float=r*(.198 if heavy else .168)*pressure
	var from:float=.014+.9*smoothstep(.24,1.11,u)
	var to:float=.532+.462*(1.-pow(1.-clampf(u/.36,.0,1.),2.23))+.041*u
	var edge=f.GOLD if hot or heavy else f.MINT
	var body=f.ORANGE if hot else f.JADE
	var under=f.BERRY if hot else f.LAGOON
	var light=f.PALE if hot else f.MINT
	var n:int=34 if spare else 58 if heavy or f.lavish else 46
	var path:=PackedVector2Array()
	var cut:=PackedVector2Array()
	var tongue:=PackedVector2Array()
	var fibre:=PackedVector2Array()
	var innermost:=PackedVector2Array()
	var ring:=PackedVector2Array()
	var dry:=PackedVector2Array()
	var crest:=PackedVector2Array()
	var initial:float=e.a
	var slope:float=f.d
	path.resize(n+1)
	cut.resize(n+1)
	tongue.resize(n+1)
	fibre.resize(n+1)
	innermost.resize(n+1)
	ring.resize(n+1)
	dry.resize(n+1)
	crest.resize(n+1)
	for i:int in n+1:
		var x:float=float(i)/n
		var v:float=lerpf(from,to,x)
		var a:float=initial+signed_span*(v-.5)
		var ca:=cos(a)
		var sa:=sin(a)
		var forward:Vector2=Vector2(ca,-sa*slope)
		var normal:Vector2=Vector2(ca*slope,-sa).normalized()
		var lift:float=(v-.5)*r*(.134 if heavy else .082)*signf(signed_span)
		var at:Vector2=p+forward*r*(.924+.05*v+.012*sin(9.4*v+u*1.754))+Vector2(0.,lift)
		var swell:float=sin(PI*x)
		var tilt:float=pow(maxf(.0,swell),.59)*(.39+1.021*x)
		var w:float=wide*tilt
		var accent:float=sin(v*19.-u*3.)*.119+sin(v*36.)*.046
		var tail:Vector2=normal*(w*(.98+accent))
		path[i]=at
		cut[i]=at-normal*w*.143
		tongue[i]=at-normal*w*.54
		fibre[i]=at-tail
		innermost[i]=at-normal*(wide*(.35+.86*x)+w*(.51+accent))
		ring[i]=at+normal*w*.266
		dry[i]=at+normal*(.241*w+wide*(.434+accent*.76))
		crest[i]=at+normal*(.109*w+.51*swell)
	# Dark ink against snow and old gold against dusk. The broad brush and
	# the luminous seam share the same lip, including on the reverse cut.
	if not spare:
		f.ribbon(innermost,ring,f.fade(f.INK,k*.83),e.n,0)
		f.ribbon(fibre,dry,f.fade(under,k),e.n+1,1)
	f.strip(fibre,crest,f.fade(under,k*.914))
	f.strip(tongue,path,f.fade(body,k))
	f.ribbon(innermost,path,f.fade(body,k*.87),e.n+2,2)
	f.strip(cut,ring,f.fade(edge,k))
	f.strip(cut,crest,f.fade(f.WHITE,k))
	if spare:return
	f.ribbon(crest,dry,f.fade(light,k*.942),e.n+3,2)
	f.ribbon(tongue,ring,f.fade(f.WHITE,k*.87),e.n,2)
	var sun=clampi(roundi(n*(.849-.23*u)),2,n-2)
	var tangent=(path[sun+1]-path[sun-1]).normalized()
	var spark=path[sun]
	var flash=(1.-smoothstep(.201,.717,u))*k
	f.glow(spark,wide*2.45,wide*1.713,edge,flash*.54)
	f.glint(spark,wide*.881+2.,edge,flash,tangent.angle()-.186)
	# A thin stroke of air peels off the hand into the moving edge.
	# Connect it to the cut only while the blade is accelerating.
	var breath=1.-smoothstep(.076,.414,u)
	if breath>.04 and not hot:
		var aim=Vector2(cos(e.a),-sin(e.a)*f.d).normalized()
		var start=p+aim*minf(f.pp*1.37,r*.381)
		var curl=signf(signed_span)*r*(.123+.164*u)
		var join=path[clampi(roundi(n*(.84-.301*u)),2,n-2)]
		silk(f,start,join,curl,.057*curl,wide*.34,f.fade(under,breath*.86),e.n,2)
		silk(f,start,join,curl,.16*curl,wide*.127,f.fade(light,breath),e.n,1)
	var amount=9 if heavy else 6
	for j in amount:
		var slot=clampi(floori(n*(.058+.87*(j+f.randj(j+e.n)*.58)/amount)),2,n-3)
		var along=(path[slot+1]-path[slot-1]).normalized()
		var axis=(ring[slot]-fibre[slot]).normalized()
		var fin=dry[slot]+axis*(u*wide*(.61+f.randj(j+3.))-.223*wide)
		var run=along*(.61+f.randj(18.+j))*(wide*.58+4.)
		f.brush(fin-run*.586,fin+run,1.7+f.randj(j),f.fade(under,k),j)
		f.splinter(fin-run*.361,fin+run,.58,f.fade(edge,k),.59)
		if hot:
			f.flame_tip(tongue[slot],-axis*wide*.873-along*wide*1.47,wide*.43,k,u*2.+j*.321)
		elif (j&1)==0:
			var drop=fibre[slot]-axis*wide*.137
			f.brush(drop-run*.57,drop+run*.28,2.11,f.fade(f.INK,k*.834),j)
			f.brush(drop-run*.32,drop+run*.48,1.15,f.fade(f.PALE,k),j,1)

# A golden lance with a split red tassel. Keep the tip on the clipped end,
# even when a wall stops the attack short of its nominal reach.
static func spear(f,e,u:float):
	var root=f.project(e.p,e.z)
	var tip=f.project(e.q,e.z)
	var span=tip-root
	var dist=span.length()
	if dist<1.3:return
	var dir=span/dist
	var normal=dir.orthogonal()
	var k=1.-smoothstep(.211,.959,u)
	var accent=1.-smoothstep(.132,.721,u)
	var quick=f.small or f.simple or f.urgent and not f.lavish
	var step=smoothstep(.187,.952,u)
	var stretch=sin(minf(.5,u*1.837)*PI)
	var base=root+span*(.032+.65*step)
	var w=(6.06 if e.big else 7.92)*(.827+.334*stretch-.42*step)
	var z=minf(dist*.261,w*4.68)
	var neck=tip-dir*z*.77
	# Do not draw the long body across the shoulder after the thrust.
	f.brush(base,tip,w*1.59,f.fade(f.INK,k*.898),e.n)
	f.brush(base,tip,w*.91,f.fade(f.GOLD,k),e.n,1)
	f.brush(base.lerp(tip,.057),tip,w*.463,f.fade(f.WHITE,k),e.n,1)
	f.splinter(base+dir*2.,tip,1.,f.fade(f.PALE,k),.78)
	f.splinter(tip-dir*z*1.38,tip,w*.83,f.fade(f.BERRY,k),.324)
	f.splinter(tip-dir*z*1.26,tip,w*.647,f.fade(f.ORANGE,k),.36)
	f.splinter(neck-dir*z*.31,tip,w*.399,f.fade(f.WHITE,k),.26)
	if quick:return
	for sign_ in [-1.,1.]:
		var side=normal*sign_
		var end=neck+side*w*.223
		var curve=sign_*w*(.436+.69*sin(6.351*u+sign_))
		var plume=end-dir*minf(dist*.405,z*2.084)+side*w*(1.+.894*stretch)
		silk(f,plume,end,curve,-.416*w*sign_,w*.834,f.fade(f.BERRY,k),e.n)
		silk(f,plume+side*.82,end,curve,-.428*w*sign_,w*.544,f.fade(f.HOT,k),e.n,1)
		var hook=neck-dir*z*.4+side*w*1.25
		f.brush(hook,tip-dir*z*.273,2.63,f.fade(f.BERRY,k),e.n)
		f.brush(hook,tip-dir*z*.21,1.57,f.fade(f.PALE,k),e.n,1)
		var start=base+side*(w*.73+3.)+dir*minf(14.,.15*dist)
		f.brush(start,neck,w*.39,f.fade(f.PALE,k*.87),e.n,2)
	f.glow(neck,24.,18.,f.GOLD,.487*accent)
	f.glint(tip-dir*z*.236,16.3*accent,f.GOLD,accent,dir.angle()+.207)

# Palm wind. A broad heel and five staggered strokes push out one
# compression wave. The ground and the lifted stones have different arcs.
static func palm(f,e,u:float):
	var root=f.project(e.p,.38)
	var reach=e.r*f.pp
	var ease=1.-pow(1.-u,3.52)
	var edge=reach*(.294+.716*ease)
	var k=1.-smoothstep(.293,.946,u)
	var flash=1.-smoothstep(.269,.733,u)
	var quick=f.small or f.simple or f.urgent and not f.lavish
	var angle=-e.a
	var axis=Vector2.from_angle(angle)*Vector2(1.,f.d)
	var normal=axis.orthogonal().normalized()
	var power=1. if e.big else .828
	for j in 3:
		var a=angle-1.061+j*TAU/3.+ease*.213
		crescent(f,root,edge,f.d,a,2.194,13.*power,f.fade(f.INK,k*.91),e.n+j)
		crescent(f,root,edge+1.,f.d,a+.112,1.987,7.7*power,f.fade(f.GOLD,k),e.n+j,1)
		crescent(f,root,edge+2.,f.d,a+.18,1.755,3.6*power,f.fade(f.WHITE,k),e.n+j,1)
		if not quick:crescent(f,root,edge*.876,f.d,a+.211,1.68,9.*power,f.fade(f.PALE,k*.74),j,2)
	var lift=Vector2(0.,-12.-sin(u*PI)*7.)
	var center=root+axis*reach*(.272+.382*ease)+lift
	var side=1. if axis.x>=0. else -1.
	var height=clampf(reach*.886,51.,92.)*(.666+.389*ease)*power
	var spin=side*(.52+.17*axis.y-.238*ease)
	var tx=Vector2.from_angle(spin)*side*height*(.267+.105*ease)
	var ty=Vector2.DOWN.rotated(spin)*height*.5
	var wrist=center-tx*.673+ty*.623
	var origin=f.project(e.p-Vector2.from_angle(e.a)*1.219,1.14)
	var fade=1.-smoothstep(.212,.883,u)
	if not quick:
		f.glow(center,height*.753,height*.594,f.GOLD,.512*flash)
		var width=height*.077
		for i in [-1.,1.]:
			var point=wrist+normal*width*i*.737
			var rise=width*i*.889
			silk(f,origin,point+axis*width,rise,width*.31,width*1.247,f.fade(f.BERRY,.77*fade),e.n,2)
			silk(f,origin,point+axis*width,rise,width*.31,width*.726,f.fade(f.GOLD,fade),e.n)
			silk(f,origin,point+axis*width,rise,width*.31,width*.271,f.fade(f.WHITE,fade),e.n,1)
	f.quad[0]=center-tx-ty
	f.quad[1]=center+tx-ty
	f.quad[2]=center+tx+ty
	f.quad[3]=center-tx+ty
	f.one_ink[0]=f.fade(Color.WHITE,fade*.97)
	f.draw_primitive(f.quad,f.one_ink,tex_uv,PALM)
	f.glint(center+tx*.79-ty*.179,13.*power,f.PALE,flash,axis.angle()-.277)
	if quick:return
	for j in (15 if e.big else 10):
		var a=angle+j*2.39996+.732*f.randj(e.n+j)
		var along=Vector2.from_angle(a)*Vector2(1.,f.d)
		var base=root+along*edge*(.763+f.randj(j)*.309)
		var updraft=Vector2(0.,-sin(u*PI)*(5.+f.randj(j+e.n+2.)*21.))
		var at=base+updraft
		var flight=Vector2.from_angle(a+u*(3.+f.randj(j*2.)*6.))*power*(1.28+f.randj(e.n+j+8.)*3.72)
		f.brush(base,at+along*3.,2.17,f.fade(f.PALE,k*.716),j,2)
		f.splinter(at-flight,at+flight*1.574,flight.length()*.77,f.fade(f.INK,k),.47)
		f.splinter(at-flight,at+flight,flight.length()*.364,f.fade(f.GOLD,k),.425)

# A folded strip of paper, its string and vermilion binding. Trace the
# live homing endpoint rather than inventing a straight path after impact.
static func seal(f,e,u:float):
	var p=f.project(e.p.lerp(e.q,u),1.27+.889*sin(u*PI))
	var prior=maxf(.0,u-.296)
	var prev=f.project(e.p.lerp(e.q,prior),1.27+.889*sin(prior*PI))
	var heading=(p-prev).angle() if prior<u else -e.a
	var dir=Vector2.from_angle(heading+.287*sin(u*TAU+e.n))
	var n=dir.orthogonal()
	var size=1.26 if e.big else 1.082
	var tail=p-dir*size*9.31
	var nose=p+dir*size*9.72
	var half=n*4.325*size
	var quick=f.small or f.simple or f.urgent and not f.lavish
	if not quick:
		silk(f,prev,p,3.81*sin(e.n),-2.77,6.,f.fade(f.BERRY,.74),e.n)
		silk(f,prev,p,3.24*sin(e.n),-2.37,3.51,f.fade(f.GOLD,.991),e.n,1)
		f.glow(p,18.,17.,f.GOLD,.44)
	var bend=dir*1.462*sin(u*PI*4.+e.n)
	f.quad[0]=nose-half-bend
	f.quad[1]=nose+half
	f.quad[2]=tail+half+bend
	f.quad[3]=tail-half
	f.one_ink[0]=f.fade(Color.WHITE,1.)
	f.draw_primitive(f.quad,f.one_ink,tex_uv,PAPER)
	if not quick:f.glint(nose,5.277,f.PALE,.85,heading)

# An angular talisman seal burns through at the lock point and breaks
# into torn halves. The rising shaft fades before the airborne paper.
static func stamp(f,e,u:float):
	var root=f.project(e.p,.211)
	var peak=f.project(e.p,1.12)
	var ease=1.-pow(1.-u,3.72)
	var k=1.-smoothstep(.259,.974,u)
	var flash=1.-smoothstep(.129,.632,u)
	var quick=f.small or f.simple or f.urgent and not f.lavish
	var reach=e.r*f.pp
	var rim=(.174+.826*ease)*reach
	var axis=Vector2.from_angle(-1.476+.24*(f.randj(e.n)-.5))
	var n=axis.orthogonal()
	var scale=clampf(reach*.262,9.,19.)*(.74+.37*ease)
	var at=peak-axis*scale*(.47*ease)
	var top=at+axis*(1.1+2.91*flash)*scale
	f.brush(root-axis*scale*.146,top,scale*.992,f.fade(f.BERRY,flash),e.n)
	f.brush(root-axis*scale*.171,top,scale*.627,f.fade(f.HOT,flash),e.n,1)
	f.brush(root,top,scale*.273,f.fade(f.PALE,flash),e.n,1)
	for side in [-1.,1.]:
		var a=.31+PI*.5*side+u*.695
		crescent(f,root,rim,f.d,a,2.99,8.,f.fade(f.BERRY,k*.921),e.n)
		crescent(f,root,rim,f.d,a,2.69,5.,f.fade(f.ORANGE,k),e.n,1)
		crescent(f,root,rim+1.,f.d,a+.139,2.41,2.45,f.fade(f.WHITE,k),e.n,1)
		var mid=at+n*scale*side*.83*ease
		var split=axis.rotated(side*(.257+ease*.814))*scale*.93
		f.brush(mid-split,mid+split,scale*.46,f.fade(f.BERRY,k),e.n)
		f.brush(mid-split,mid+split,scale*.292,f.fade(f.GOLD,k),e.n,1)
		if not quick:
			var end=mid+split-.17*axis*scale
			f.brush(end,end-n*scale*side*.677,1.97,f.fade(f.PALE,k),e.n,1)
	var half=scale*(.81+.344*ease)
	var x=-n*half
	var y=-axis*half
	var mark=at+axis*half*(.365+u)
	f.quad[0]=mark-x-y
	f.quad[1]=mark+x-y
	f.quad[2]=mark+x+y
	f.quad[3]=mark-x+y
	f.one_ink[0]=f.fade(Color.WHITE,k*(1.-smoothstep(.39,.793,u)))
	f.draw_primitive(f.quad,f.one_ink,tex_uv,ORDER)
	f.glint(mark+x*.84-y*.74,11.14*flash,f.GOLD,k,axis.angle()+.476)
	if quick:return
	for j in 6:
		var dir=Vector2.from_angle(j*2.4+e.n)
		var wind=dir*Vector2(1.,f.d)
		var pos=root+wind*rim*(.43+f.randj(j+e.n)*.67)
		var fleck=pos-Vector2(0.,(7.+f.randj(j*3.)*28.)*sin(u*2.67))
		var leaf=dir.rotated(u*(.7+j*1.21))*(3.16+f.randj(j)*4.21)
		f.brush(fleck-leaf,fleck+leaf,3.233,f.fade(f.BERRY,k),j)
		f.brush(fleck-leaf,fleck+leaf,1.921,f.fade(f.GOLD if j%3==1 else f.HOT,k),j,1)

# Dash follows the projected body. The boot pushes ink in the *opposite*
# direction on takeoff. The two wake ribbons cross once, then disperse.
static func footwork(f,e,u:float):
	var dash=e.name=="dash"
	var counter=e.name=="sunder"
	var p=f.project(e.p,e.z)
	var q=f.project(e.q,e.z)
	if dash and f.b.dash>0. and absf(f.b.last_step+e.age-f.b.time)<.045:
		q=f.project(f.b.p,e.z)
	var span=q-p
	var distance=span.length()
	var dir=span/distance if distance>1. else Vector2(cos(e.a),-sin(e.a)*f.d).normalized()
	var side=dir.orthogonal()
	var k=1.-smoothstep(.29 if dash else .15,.975,u)
	var simple=f.small or f.simple
	var proper=dash or counter
	var deep=proper and not simple and (not f.urgent or f.lavish)
	var w=(14.7 if counter else 10.23 if dash else 6.3 if e.big else 4.86)*(.733+.41*sin(PI*u))
	var colors=[f.INK,f.JADE,f.MINT] if e.id==f.b.BARE else f.SPARKS[e.id]
	# Ink doubles can all return at once. Enemy attack lanes own scarlet.
	# Keep the ghost blades lilac and narrow where they cross a live tell.
	if e.id==2 and not proper:
		colors=[f.INK,f.LILAC,f.WHITE]
		var crowd=f.urgent or f.b.wild_casts.size()>0 or f.b.warnings.size()>0
		w*=.448 if crowd else .734
		k*=.476 if crowd else .84
	var bright=f.PALE if counter or dash else colors[2]
	if dash and not simple:
		var back=f.project(e.p,.12)
		var scale=1.-smoothstep(.034,.694,u)
		var r=(.38+u)*f.pp
		crescent(f,back,r,f.d,PI*.427-e.a,PI*1.24,6.734,f.fade(f.INK,scale),e.n)
		crescent(f,back,r+.1,f.d,PI*.473-e.a,PI*.97,3.24,f.fade(f.PALE,scale),e.n+1,1)
		for i in 4:
			var lift=dir.rotated((i-1.63)*.571)
			var end=back-lift*(5.+f.randj(i+e.n)*13.)*(.52+1.57*u)
			f.brush(back,end,2.91,f.fade(f.INK,scale),i)
	if distance<2.7:return
	var tail=p.lerp(q,.561*smoothstep(.13,1.,u))
	var tip=q-dir*(minf(3.,distance*.073) if dash else .0)
	var curve=minf(distance*.183,w)*(.629+.236*sin(u*TAU))
	if not proper:
		f.brush(tail,tip,w*1.81,f.fade(colors[0],k*.748),e.n)
		f.brush(tail,tip,w*1.28,f.fade(colors[1],k),e.n)
		f.brush(tail,tip,w*.653,f.fade(bright,k),e.n,1)
		return
	silk(f,tail,tip,curve*.24,curve*.41,w*2.241,f.fade(colors[0],.871*k),e.n)
	silk(f,tail,tip,curve*.204,curve*.516,w*1.36,f.fade(colors[1],k),e.n,1)
	silk(f,tail,tip,curve*.203,curve*.55,w*.735,f.fade(colors[2],k),e.n,1)
	silk(f,tail,tip,curve*.162,curve*.51,w*.34,f.fade(f.WHITE,k),e.n,1)
	if simple:return
	for j in [-1.,1.]:
		var start=tail+side*w*j*.71
		var end=tip-side*w*j*.636
		silk(f,start,end,curve*1.137*j,curve*.511,w*.493,f.fade(colors[0],k*.866),e.n+1)
		silk(f,start,end,curve*1.137*j,curve*.511,w*.312,f.fade(bright if j<0. else f.WHITE,k),e.n+1,1)
	if counter:
		f.glint(tip-span*.101,30.,f.PALE,k,dir.angle()-.221)
		f.brush(p+side*w*.728,q-side*w*.834,4.32,f.fade(f.GOLD,k),e.n,1)
		f.brush(p+side*w*.789,q-side*w*.747,2.71,f.fade(f.WHITE,k),e.n,1)
	if not deep:return
	for j in (14 if counter else 8):
		var x=f.randj(e.n*1.733+j)
		var drift=(f.randj(j*6.992)-.51)*w*(1.4+u*3.57)
		var at=tail.lerp(tip,x)+side*drift
		var drift_axis=dir.rotated(.31*sin(x*6.+u))
		var end=at+drift_axis*minf(distance*.153,5.+x*16.)
		f.brush(at-dir*2.,end,1.762,f.fade(f.INK,k),j)
		f.brush(at,end,1.103,f.fade(bright if j%3 else f.MINT,k),j,1)

# Impact accents get their own budget. A hand strike vents along the
# attack vector, a broken guard kicks debris backwards, a kill sheds ink.
static func impact(f,e,p:Vector2,dir:Vector2,kind:int,phase:float,span:float):
	var u=clampf(phase*(1.8 if e.name=="kill" else 1.),.0,1.)
	var k=1.-smoothstep(.112,.727,u)
	if k<.042:return
	var side=dir.orthogonal()
	var plate=e.name=="block"
	var killed=e.name=="kill"
	var scale=span*(.831+.276*sin(u*PI))
	var tint=f.PALE if kind==2 or plate else f.GOLD if kind in [3,4] else f.MINT
	var edge=f.BERRY if kind==4 else f.LAGOON if kind==1 else f.INK
	var axis=(side*.83+dir*.578).normalized() if kind==1 else dir
	var center=p+dir*(.089*scale)
	var along=axis*scale
	if plate:along=side*scale
	f.glow(center,scale*1.55,scale*1.24,tint,(.478 if e.big else .308)*k)
	f.brush(center-along,center+along*1.26,scale*.33,f.fade(edge,k*.782),e.n)
	f.brush(center-along*.856,center+along*1.139,scale*.214,f.fade(tint,k),e.n,1)
	f.splinter(center-along*.733,center+along*1.42,scale*.084,f.fade(f.WHITE,k),.367)
	f.glint(center,scale*(.849 if e.big else .531),tint,k,along.angle()+1.146)
	if f.dense and not f.lavish or f.urgent:return
	for i in (6 if e.big or plate else 4):
		var off=(f.randj(e.n+i*7.3)-.5)*2.68
		var vector=dir.rotated(off)*(-1. if plate else 1.)
		var reach=scale*(.53+f.randj(e.n+i*.717+13.)*.931)
		var along_hit=center+vector*(.08+.812*u)*reach
		var end=along_hit+vector*reach*(.622-.314*u)
		var dark=f.INK if killed or plate else edge
		f.brush(along_hit-vector*2.,end,2.981 if killed else 2.344,f.fade(dark,k),i)
		if not killed or i%3==0:f.splinter(along_hit,end+vector*1.71,1.12,f.fade(tint if i%2 else f.WHITE,k))

# Fork lightning on the actual strike frame. Intermediate forks peel off an
# existing trunk vertex. Only the trunk touches the center of the hit.
# Cast serials give the same noise on every display frame. Keep a bounded
# set of profiles without retaining an event or a reference to its owner.
static var stroke_noise={}
static func bolt_noise(f,tag:int,n:int)->PackedFloat64Array:
	var bucket=tag&63
	var data:PackedFloat64Array=stroke_noise[bucket] if stroke_noise.has(bucket) else PackedFloat64Array()
	if data.size()>0 and data[0]==tag and data.size()>=1+3*(n+1):return data
	data=PackedFloat64Array([float(tag)])
	for i:int in n+1:
		var value:=tag*13.17+i*37.91
		data.append(f.randj(value)-.5)
		data.append(f.randj(value+2.771)-.5)
		data.append(.73+.73*f.randj(value+9.))
	stroke_noise[bucket]=data
	return data

static func bolt(f,e,u:float):
	var jump:bool=e.name=="arc"
	var at:Vector2=f.project(e.p,.89 if jump else .136)
	var sky:Vector2=f.project(e.q,e.z) if jump else Vector2(at.x+(f.randj(e.n)-.5)*87.,-26.)
	var span:Vector2=sky-at
	var len:float=span.length()
	if len<.613:return
	var dim:bool=f.small or f.simple or f.urgent and not f.lavish
	var n:int=clampi(ceili(len/12.),4,9 if jump else 28)
	var side:Vector2=span.orthogonal()/len
	var hot:float=1.-smoothstep(.19,.876,u)
	var arc:float=1.-smoothstep(.0,.42,u)
	var w:float=(1.62 if jump else 4.18 if e.big else 2.674)*(.492+.302*hot+.415*arc)
	var edge:=PackedVector2Array()
	var left:=PackedVector2Array()
	var right:=PackedVector2Array()
	var core:=PackedVector2Array()
	var white:=PackedVector2Array()
	var tag:int=e.n
	var noise:=bolt_noise(f,tag,n)
	var spread:=minf(len*.274,17. if jump else 38.)
	var jit:=minf(14.,len*.117)
	var travel:=.0 if f.small else smoothstep(.094,.392,u)*.853
	edge.resize(n+1)
	left.resize(n+1)
	right.resize(n+1)
	core.resize(n+1)
	white.resize(n+1)
	for i:int in n+1:
		var v:float=float(i)/n
		var j:=i*3
		var offset:float=noise[j+1]*spread
		var jolt:float=noise[j+2]*jit
		var push:float=lerpf(offset,jolt,travel)
		var pt:Vector2=at+span*v+side*(push*(.544 if i%2 else 1.))*minf(1.,minf(v,1.-v)*n)
		var normal:Vector2=side*w*noise[j+3]*(1.29-.64*v)
		edge[i]=pt
		left[i]=pt-normal*2.33
		right[i]=pt+normal*2.33
		core[i]=pt-normal
		white[i]=pt+normal
	if not dim:
		f.ribbon(left,right,f.fade(f.NIGHT,hot*.88),e.n)
		f.ribbon(left,right,f.fade(f.LILAC,hot*.94),e.n+2,2)
	f.strip(core,white,f.fade(f.LILAC,hot*.96))
	f.draw_polyline(edge,f.fade(f.WHITE,hot),maxf(.86,w*.758))
	if jump:return
	var r:float=e.r*f.pp
	var reach:float=r*(.314+.693*(1.-pow(1.-u,4.131)))
	f.glow(at,r*1.07,r*.676,f.LILAC,hot*.81)
	f.glint(at,17.+u*16.,f.LILAC,hot,-.169)
	crescent(f,at,reach,f.d,-.781+u,5.978,7.117,f.fade(f.LAGOON,hot*.919),e.n)
	crescent(f,at,reach,f.d,-.578+u,5.817,3.83,f.fade(f.ICE,hot),e.n,1)
	if dim or f.dense and e.id!=f.b.ultimate_id:return
	for i in range(3,n-1,5):
		var v=edge[i]
		var fork:Vector2=Vector2((1. if i%2 else -1.)*(13.+f.randj(e.n+i)*33.),20.+23.*f.randj(i))
		var mid:Vector2=v+fork*.471+Vector2(-fork.x*.217,4.7)
		var hook:Vector2=v+fork*.566+Vector2(fork.x*.12,-1.47)
		var branch=PackedVector2Array([v,mid,hook,v+fork])
		f.draw_polyline(branch,f.fade(f.LILAC,.911*hot),2.46)
		f.draw_polyline(branch,f.fade(f.WHITE,hot),1.027)
		f.brush(mid,mid+Vector2(-fork.x*.44,fork.y*.54),1.112,f.fade(f.ICE,hot),i,1)
	for j in 7:
		var dir:Vector2=Vector2.from_angle(j*2.39996+e.a)*Vector2(1.,f.d)
		var magnitude:float=f.randj(e.n+j)
		var dest:Vector2=at+dir*reach*(.73+.286*magnitude)
		var bend:Vector2=at+dir*reach*(.251+.248*f.randj(e.n+j+3.))+dir.orthogonal()*(f.randj(e.n+j+7.)-.49)*14.
		var split:Vector2=bend.lerp(dest,.46)+dir.orthogonal()*(5.33 if j%2 else -4.)
		var crack=PackedVector2Array([at,bend,split,dest])
		f.draw_polyline(crack,f.fade(f.LAGOON,hot*.889),2.22)
		f.draw_polyline(crack,f.fade(f.WHITE,hot),.984)
		var tip:Vector2=dest+Vector2(11.*dir.x,-(8.+magnitude*19.)*hot)
		f.brush(dest,tip,2.87,f.fade(f.LILAC,hot),j)
		f.brush(dest,tip,1.49,f.fade(f.WHITE,hot),j,1)
