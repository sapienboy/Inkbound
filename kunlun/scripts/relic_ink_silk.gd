extends RefCounted
## Narrow pigment bands in the 640×360 brush space. The renderer packs every
## curved band into one strip instead of drawing a separate line at each join.
## A single dark bank and a split paper edge keep the bright centre readable.
const STEPS=10

static func ribbon(f,a:Vector2,b:Vector2,z:Vector2,width:float,palette:Array,k:float,lean:float=1.):
	if width<.28 or k*f.amount<.047 or a.distance_squared_to(z)<2.:return
	var low:bool=f.small or f.simple
	var count:int=6 if low else STEPS
	var outer:=PackedVector2Array()
	var inner:=PackedVector2Array()
	var split:=PackedVector2Array()
	var edge=PackedVector2Array()
	var start=b-a
	var finish=z-b
	for i:int in count+1:
		var t:float=float(i)/count
		var rise:float=4.*t*(1.-t)
		var w=(rise*(.48+.906*t))*width
		# Pressure fluctuates along the pen, never randomly between frames.
		var axis:Vector2=start.lerp(finish,t)
		var normal:Vector2=axis.orthogonal().normalized()*lean
		var p:Vector2=a+start*t*(2.-t)+finish*t*t
		var blade:Vector2=normal*w
		outer.append(p+blade*.57)
		inner.append(p-blade*(.57 if i==3 or i==7 else .88))
		edge.append(p+blade*.21)
		if not low:split.append(p-blade*(.19 if i==4 else .48))
	f.strip(outer,inner,f.fade(palette[0],k*.93))
	if low:
		f.strip(outer,edge,f.fade(palette[2],k))
	else:
		if width>=2.8:f.ribbon(outer,split,f.fade(palette[1],k),2 if lean<.0 else 0,1)
		else:f.strip(outer,split,f.fade(palette[1],k))
		f.strip(outer,edge,f.fade(palette[2],k))
		if width>3.9 and not f.dense:f.draw_polyline(outer,f.fade(f.WHITE,k*.72),.66)

# A torn arc is defined by a start point, a length and the sign of its travel.
# Keep the inner space empty even at very shallow camera angles.
static func arc(f,p:Vector2,r:float,ratio:float,a:float,sweep:float,width:float,palette:Array,k:float):
	if k*f.amount<.04 or r<2. or width<.22 or not f.visible_point(p,r+5.):return
	var low:bool=f.simple or f.small
	var steps:int=clampi(ceili(absf(sweep)*sqrt(r*.256)),6 if low else 8,11 if low else 23)
	var rim:=PackedVector2Array()
	var well:=PackedVector2Array()
	var ink:=PackedVector2Array()
	var spine:=PackedVector2Array()
	var hand:float=1. if sweep>.0 else -1.
	for i:int in steps+1:
		var t:float=i/float(steps)
		var angle:float=a+t*sweep
		var axis:Vector2=Vector2(cos(angle),sin(angle)*ratio)
		var head:float=t*(1.-t)*4.
		var spread:float=minf(r*.29,width)*head*(.393+1.18*t)
		var tip:Vector2=p+axis*(r+width*.22*t)
		var edge=axis*spread
		rim.append(tip)
		well.append(tip-edge*(.79 if i%7==4 else 1.))
		spine.append(tip-edge*.245)
		if not low:ink.append(tip-edge*.727)
	f.strip(rim,well,f.fade(palette[0],.96*k))
	if not low:
		if width>=3.:f.ribbon(rim,ink,f.fade(palette[1],k),1 if hand>.0 else 3)
		else:f.strip(rim,ink,f.fade(palette[1],k))
	f.strip(rim,spine,f.fade(palette[2],k))
	if not low and not f.dense and width>3.:
		var seed=steps-3
		var dir=(rim[seed+1]-rim[seed]).normalized()
		var w=dir.orthogonal()*hand*width
		f.splinter(rim[seed]-w*.32-dir*5.,rim[steps]+w*.33,1.02,f.fade(f.WHITE,k*.836))

# Diamond of raw paper with an asymmetric fold. A plucked leaf, an ice chip
# and a fleck of burning paper share the cut, but not the flight or colour.
static func leaf(f,p:Vector2,axis:Vector2,length:float,width:float,dark:Color,bright:Color,k:float):
	if k*f.amount<.05 or length<.5:return
	var dir=axis*length
	var side=axis.orthogonal()*width
	var root=p-dir
	var tip=p+dir
	f.splinter(root,tip,width*1.27,f.fade(f.INK,.89*k),.402)
	f.tri(root,p+side-dir*.19,tip,f.fade(bright,k))
	f.tri(root,p-side*.77-dir*.19,tip,f.fade(dark,k))
	if width>=2.5 and not f.simple:f.splinter(root+dir*.33,tip-side*.053,.49,f.fade(f.WHITE,k*.89))
