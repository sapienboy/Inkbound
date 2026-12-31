extends RefCounted
## The remaining twelve casts dispatch real paths and runes once. Only the
## preparation and recoil belong here. The path pass handles moving targets.
const Silk=preload("res://scripts/relic_ink_silk.gd")

static func crossbow(f,at:Vector2,axis:Vector2,age:float,k:float,detail:bool):
	var fire=maxf(.0,age-.116)
	var group=mini(2,floori(fire/.252))
	var side=axis.orthogonal()
	var span=2 if detail else 1
	for i in range(-span,span+1):
		var p=clampf((fire-group*.252-.022*absf(i))/.268,.0,1.)
		var launch=1.-pow(1.-p,1.63)
		var dir=axis.rotated(-i*.173)
		var bow=at+side*i*4.
		var nose=bow+dir*(11.+launch*56.)
		var foot=bow+dir*maxf(.0,launch*49.-9.)
		var alpha=k*(1.-smoothstep(.54,.98,p))
		var n=dir.orthogonal()
		f.brush(foot,nose,1.87,f.fade(f.NIGHT,alpha),i+3,2)
		f.splinter(foot,nose,.89,f.fade(f.GOLD,alpha))
		f.tri(nose+dir*5.,nose-dir*4.+n*2.61,nose-dir*3.-n*2.61,f.fade(f.WHITE,alpha))
		if detail:
			f.splinter(foot-n*2.,foot+dir*8.,.96,f.fade(f.ORANGE,alpha))
			f.splinter(foot+n*2.,foot+dir*8.,.96,f.fade(f.PALE,alpha))

static func pearl(f,at:Vector2,size:float,t:float,k:float,detail:bool):
	var r=size*.393
	var c=f.SPARKS[7]
	var pulse=sin(t*6.84)
	for side in [-1.,1.]:
		var center=at+Vector2(.0,pulse*4.75)
		var start=t*3.24+(PI if side<0 else .0)
		var w=r+4.*side+5.
		Silk.arc(f,center,w,.49,start,2.41,5.63,c,k)
		var head=start+2.41
		var point=center+Vector2(cos(head),sin(head)*.49)*w
		var axis=Vector2(-sin(head),cos(head)*.49).normalized()
		var tail=point+axis*11.-Vector2(0.,6.)
		Silk.ribbon(f,point,tail+Vector2(0.,-8.),tail-axis*4.,4.824,c,k)
		if detail:
			for j in 3:
				var n=tail+axis*j*5.-Vector2(0.,7.*sin(head+j*.52))
				Silk.leaf(f,n,axis,2.1+j*.3,1.36,f.JADE,f.WHITE,k*(1.-j*.19))

static func mountain(f,at:Vector2,size:float,age:float,k:float,detail:bool):
	# A cinnabar stamp contracts under the stone. Each visible target and
	# falling tablet is tied to its own rune by relic_fx.gd.
	var shape=f.SPARKS[8]
	var width=size*.367
	var bottom=at+Vector2(0.,size*.4)
	var pulse=1.-smoothstep(.0,.179,fposmod(age-.47,.216)) if age>.47 else .0
	var edge=Vector2(width,.0)
	var reach=Vector2(.0,width*.38)
	var floor_line=bottom+Vector2(.0,7.*pulse)
	for hand in [-1.,1.]:
		var x=floor_line+edge*hand
		var delta=Vector2(2.*hand,-21.-20.*pulse)
		Silk.ribbon(f,x,x+delta*.78,x+delta+edge*hand*.31,3.46,shape,k*.87)
		f.brush(x,floor_line+reach,1.97,f.fade(f.GOLD,k),int(hand+2),1)
		f.splinter(x,floor_line-reach,1.1,f.fade(f.BERRY,k))
		if detail:f.splinter(x,x+Vector2(0.,-22.-18.*pulse),.82,f.fade(f.WHITE,k))
	if pulse>.0:f.glint(floor_line,10.*pulse,f.GOLD,k,.0)

static func axe(f,at:Vector2,roll:float,size:float,k:float,detail:bool):
	var edge=roll-.59
	var blade=f.SPARKS[9]
	var r=size*.461
	Silk.arc(f,at,r,.91,edge-2.224,2.53,8.94,blade,k)
	Silk.arc(f,at,r*.794,.9,edge+.924,-1.11,5.7,blade,k)
	if detail:
		Silk.arc(f,at,r*1.187,.91,edge-1.73,1.61,3.83,blade,k)
		f.glint(at+Vector2.from_angle(edge)*r,8.,f.GOLD,k,edge+.794)

static func crane(f,at:Vector2,t:float,k:float,detail:bool):
	var palette=f.SPARKS[10]
	# Two folds of paper separate at the wing root. The existing nine
	# cranes are still the only marks along the damaging flight paths.
	for i in [-1.,1.]:
		var wing=Vector2(25.*i,-15.-sin(t*11.7)*8.)
		var quill=at+wing*1.33
		Silk.ribbon(f,at,at+wing*.36+Vector2(0.,11.),quill,6.,[f.NIGHT,f.PAPER,f.WHITE],k,i)
		if detail:
			for j in 3:
				var q=fposmod(j*.32+t*1.15,1.)
				var pt=quill+Vector2(i*(4.+8.*sin(q*4.)),q*29.)
				var dir=Vector2.from_angle(t*3.52+i*j)
				Silk.leaf(f,pt,dir,4.311,1.58,palette[0],palette[2],k*(1.-q))

static func fan(f,at:Vector2,roll:float,size:float,t:float,k:float,detail:bool):
	var c=f.SPARKS[11]
	var apex=at+Vector2(0.,size*.18).rotated(roll)
	var a=roll-PI*.5
	var reach=size*.51
	# The spread opens around the actual brass pivot. Bent ribs loosen
	# into wind; the same three wakes as the moving gusts leave the edge.
	for i in [-1.,.0,1.]:
		var dir=Vector2.from_angle(a+i*.92)
		var side=dir.orthogonal()
		var curl=7.+7.*sin(t*5.61+i)
		var rise=apex+dir*reach*.748
		var wave=apex+dir*(reach+24.)-side*curl
		Silk.ribbon(f,rise,apex+dir*(reach+19.)+side*17.,wave,5.28,c,k)
		if detail:
			var spin=fposmod(t*.91+i*.316,1.)
			var pt=rise.lerp(wave,spin)+side*(5.+14.*sin(PI*spin))
			Silk.leaf(f,pt,dir.rotated(.87-2.*spin),6.,1.97,f.JADE,f.PALE,k*sin(PI*spin))
	Silk.arc(f,apex,reach,.94,a-.99,2.02,4.4,c,k)

static func blossom(f,at:Vector2,size:float,t:float,k:float,detail:bool):
	var foot=at+Vector2(0.,size*.156)
	var sides=7 if detail else 5
	for i in sides:
		var q=i/float(sides-1)
		var bloom=smoothstep(.0,.53,t-.075*absf(q-.5))
		var a=2.32*(q-.5)*bloom
		var dir=Vector2(sin(a),-cos(a))
		var z=foot+dir*size*(.38+.22*bloom)
		var control=foot.lerp(z,.56)+dir.orthogonal()*size*.18
		Silk.ribbon(f,foot,control,z,size*.134,f.SPARKS[12],k)
		if detail and i%2:
			var flake=(t-q)*1.58
			if flake>.0 and flake<1.:
				var p=z+Vector2(sin(flake*4.)*7.,-23.*flake)
				Silk.leaf(f,p,dir.rotated(flake),3.4,2.36,f.RED,f.GOLD,k*(1.-flake))

static func clasp(f,at:Vector2,size:float,t:float,k:float,detail:bool):
	var links=f.b.linked
	if not links:return
	var index=0
	for target in links:
		if not target.alive:continue
		var point=f.project(target.pos,.847)
		var v=at.direction_to(point)
		if v==Vector2.ZERO:continue
		# Never invent another segment between the real bound targets.
		var edge=at+v*size*.25
		var length=minf(point.distance_to(edge),23.+11.*sin(t*3.41))
		var end=edge+v*length
		var w=v.orthogonal()*3.7
		Silk.ribbon(f,edge,edge.lerp(end,.46)+w*3.,end,4.71,f.SPARKS[13],k)
		Silk.leaf(f,end,v,5.,3.12,f.ORANGE,f.GOLD,k)
		index+=1
		if index>=(3 if detail else 1):break

static func stones(f,at:Vector2,size:float,age:float,k:float,detail:bool):
	# Two curved rows echo the successive black and white placements.
	var stone=clampf((age-.116)/.056,.0,7.)
	var r=size*.48
	for hand in [-1.,1.]:
		var base=at+Vector2(r*hand*.65,-r*.87)
		var end=at+Vector2(r*hand*.77,r*.76)
		var control=at+Vector2(r*hand*1.56,0.)
		Silk.ribbon(f,base,control,end,2.9,[f.INK,f.PALE,f.GOLD],k,hand)
		for j in (3 if detail else 1):
			var q=smoothstep(j*2.,j*2.+1.,stone)
			var p=(j+.932)/4.
			var point=base.lerp(control,p).lerp(control.lerp(end,p),p)
			point.y-=(1.-q)*16.
			var a=k*(.23+.77*q)
			f.draw_circle(point,5.21,f.fade(f.INK,a))
			f.draw_circle(point,4.29,f.fade(f.WHITE if (j%2==0)==(hand<.0) else f.NIGHT,a))
			f.splinter(point-Vector2(2.67,1.),point-Vector2(.0,2.66),.69,f.fade(f.WHITE,a))

static func ink_dragon(f,at:Vector2,roll:float,size:float,age:float,k:float,detail:bool):
	var brush=at+Vector2(.0,-size*.126)
	var dir=Vector2.from_angle(roll-.65)
	var flank=dir.orthogonal()
	for i in [-1.,1.]:
		var sway=sin(age*5.47+i)*7.
		var bend=brush+dir*(21.+sway)+flank*i*33.
		var end=brush+dir*(33.+sway*1.47)-flank*i*7.
		Silk.ribbon(f,brush,bend,end,10.2,[f.INK,f.NIGHT,f.JADE],k,i)
		if detail:
			for j in 3:
				var t=fposmod(age*.831+j*.327,1.)
				var p=end.lerp(bend,t*.33)+dir*t*14.
				f.brush(p,p+flank*i*4.+dir*5.,2.5-t,f.fade(f.INK,k*(1.-t)),j+3,2)

static func silk_canopy(f,at:Vector2,size:float,age:float,k:float,detail:bool):
	var radius=size*.418
	var arc=.821+age*2.09
	for j in (6 if detail else 4):
		var a=arc+j*TAU/(6. if detail else 4.)
		var dir=Vector2(cos(a),sin(a)*.39)
		var start=at+dir*radius
		var tip=start+dir*7.+Vector2(0.,10.+sin(3.*a)*5.)
		Silk.ribbon(f,start,start+Vector2(-3.,7.),tip,2.63,f.SPARKS[16],k)
		Silk.leaf(f,tip,Vector2.DOWN,3.4,1.62,f.RED,f.PALE,k)
	Silk.arc(f,at,radius,.39,arc,3.67,3.36,f.SPARKS[16],k)

static func zither(f,at:Vector2,axis:Vector2,size:float,t:float,k:float,detail:bool):
	# The last wave travels inward. Its counterstroke goes back along
	# the strings, timed from the live wave rather than a second timer.
	var energy=.0
	var crest=null
	var inward=false
	for wave in f.b.circles:
		if not wave.big or wave.age<.0:continue
		if wave.back:inward=true
		if wave.r>1.52 and (crest==null or wave.back or wave.r>crest.r):crest=wave
		energy=maxf(energy,1.-smoothstep(.0,.24,wave.age))
	var pitch=.37+.63*energy
	var side=axis.orthogonal()
	var r=size*.46
	var hand=-1. if inward else 1.
	if detail and crest!=null:
		# Pair each echo with two short combs on one visible wave. Each
		# finger is pressed along the real radius of the moving contact.
		var center=f.project(crest.p,.313)
		var travel=crest.r*f.pp
		var tilt=axis.angle()+.36*hand*sin(t*4.32)
		var ink=k*(1.-smoothstep(.73,1.,crest.age/crest.life))
		for j in 2:
			var start=tilt+PI*j
			Silk.arc(f,center,travel,f.d,start,.89*hand,6.,f.SPARKS[17],ink)
			for note in 3:
				var a=start+hand*(.386+.127*note)
				var v=Vector2(cos(a),sin(a)*f.d)
				var tangent=Vector2(-sin(a),cos(a)*f.d)
				var p=center+v*travel
				var stem=(v*hand-tangent*.54)*(5.2+3.16*sin(note*1.71))
				f.brush(p-stem,p+stem,1.126,f.fade(f.MINT,ink),note,2)
				f.splinter(p,p+stem*1.62,.714,f.fade(f.WHITE,ink))
	var voices=2 if detail else 1
	for i in range(-voices,voices+1):
		var point=at+side*float(i)*3.11
		var a=point-axis*r*hand
		var z=point+axis*r*hand
		var move=sin(28.*t+i*1.64)*pitch
		var mid=point+side*move*(4.+absf(i)*1.46)
		Silk.ribbon(f,a,mid,z,2.27,[f.NIGHT,f.JADE,f.WHITE if i%2 else f.PALE],k,hand)
		if not detail or i%2==0:continue
		var finger=point.lerp(mid,.53)+axis*hand*move*7.3
		f.glint(finger,3.69+pitch*2.71,f.GOLD,k,axis.angle())
	for s in [-1.,1.]:
		var a=at-axis*r*.62+side*s*9.
		var end=at+axis*r*.92+side*s*7.
		var bow=at+side*s*(13.+21.*pitch)
		Silk.ribbon(f,a,bow,end,3.31,f.SPARKS[17],k,s)
