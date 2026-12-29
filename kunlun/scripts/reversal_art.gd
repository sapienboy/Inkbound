extends RefCounted
## Return cuts are ink strokes with an identifiable source point. The small
## winter/summer shards are carried away by the same normal as the first cut.
const COLORS=[0,5,11,4,1,8,0]
func chip(f,a:Vector2,w:float,h:float,angle:float,c:Color,edge:Color,k:float):
	var stem=Vector2.from_angle(angle)
	var side=stem.orthogonal()*w
	var tip=a+stem*h
	f.shard(a-side,tip,a+side,c,k)
	f.shard(a+side*.261,tip,a+side,edge,k)
	f.shard(a-side,a+stem*h*.239,tip,f.WHITE,.537*k)

func tag(f,at:Vector2,glow:Color,u:float):
	var idx=Vector2(7.,.0)
	for i in 4:
		var side=idx.rotated(i*PI*.5+.39)
		var next=side.orthogonal()
		f.draw_line(at+side,at+next,f.fade(f.INK,u),2.43)
		f.draw_line(at+side,at+next,f.fade(glow,u),1.)
	f.glint(at,4.,glow,u,.83)

func snow(f,pos:Vector2,dir:Vector2,seed:float,u:float,k:float,palette):
	var cross=dir.orthogonal()
	var side=-1. if seed<.5 else 1.
	var a=pos+dir.rotated(seed*1.83)*minf(9.,18.*u)
	var z=a+cross*side*(8.+7.*u)
	# Sudden angular fracture with a shard buried at its end.
	f.draw_polyline(PackedVector2Array([pos,a,z,z+dir*6.]),f.fade(f.LAGOON,k),2.)
	f.draw_polyline(PackedVector2Array([pos,a,z]),f.fade(f.WHITE,k),1.)
	var h=(11.+22.*seed)*minf(1.,u*8.)*(1.-u*u)
	chip(f,z,2.5+seed*3.,h,-PI*.5+seed*.62-.32,palette[1],palette[2],k)

func trail_move(f,x):
	var a=f.project(x.a,.34)
	var z=f.project(x.z,.34)
	var palette=f.SPARKS[COLORS[x.mode]]
	if not x.fired:
		var timing=minf(1.,x.age/x.wait)
		if x.branch==0:
			f.draw_line(a,a.lerp(z,timing),f.fade(palette[0],.741),1.)
			f.glint(a.lerp(z,timing),6.,palette[2],.91)
		return
	var u=clampf((x.age-x.wait)/x.life,.0,1.)
	var k=1.-pow(u,1.44)
	var step=(z-a).normalized()
	var perpendicular=step.orthogonal()
	if x.branch==8:
		# A single guided splinter when the original lane has already cleared.
		f.burnish(a.lerp(z,u*u),z,3.07*k,palette[1],palette[2],k)
		f.glint(z,11.*k,f.WHITE,k)
		return
	if a.distance_squared_to(z)<.5:
		var radius=f.pp*x.width*(.32+.84*sqrt(u))
		f.ellipse(a,radius,f.d,f.fade(palette[1],k),2.1)
		f.glow(a,radius,radius,palette[1],.412*k)
		for i in 5:
			var dir=Vector2.from_angle(i*TAU/5.+x.branch*.817)
			var at=a+dir*Vector2(1.,f.d)*radius
			f.flame_tip(at,-Vector2(4.,19.*(1.-u)),5.,k,i*.43)
		return
	var inner=a.lerp(z,minf(1.,u*6.8))
	var w=(4.2 if x.branch else 6.69)*(1.-u)
	f.splinter(a,z,w*2.2,f.fade(palette[0],.79*k),.64)
	f.splinter(a,z,w*1.4,f.fade(palette[1],k),.61)
	f.splinter(a,z,w*.58,f.fade(f.WHITE,k),.53)
	if u<.31:f.glint(inner,9.*k,palette[2],k)
	var n=5 if f.small or x.branch else 11
	for i in n:
		var seed=f.randj(i+52.*x.mode+5.)
		var dir=1. if i%2==0 else -1.
		var q=a.lerp(z,(i+seed)/n)
		match x.mode:
			1:snow(f,q,step,seed,u,k,palette)
			2:
				var tip=q+perpendicular*dir*(4.+19.*u)+step*7.*u-Vector2(0.,sin(u*PI)*19.)
				var heading=(step.angle()+i*.919+u*3.*dir)
				var leaf=Vector2.from_angle(heading)
				f.splinter(tip-leaf*4.,tip+leaf*7.,2.6,f.fade(palette[0],k),.72)
				f.splinter(tip-leaf*3.,tip+leaf*6.,1.47,f.fade(palette[2],k),.71)
			3:
				var pt=q+perpendicular*dir*u*17.-Vector2(0.,u*(11.+22.*seed))
				for j in 3:
					f.splinter(pt,pt+Vector2.from_angle(i+u*3.+j*.83)*(4.+seed*3.),1.61,f.fade(f.ORANGE if j==1 else f.BERRY,k))
			4:
				var bend=q+perpendicular*dir*(4.+11.*seed)
				f.draw_polyline(PackedVector2Array([q,bend,q+(bend-q)*.687+step*6.,bend+perpendicular*dir*6.]),f.fade(f.MINT,k),1.44)
				if i%3==0:f.ellipse(q,(5.+21.*u)*seed,f.d,f.fade(f.ICE,k),1.)
			5:
				var bump=sin(PI*u)
				var pt=q+perpendicular*(5.+18.*u)*dir-Vector2(0.,bump*(15.+seed*27.))
				chip(f,pt,1.8+seed*2.,5.+seed*5.,i+u*2.,f.NIGHT,f.GOLD,k)
				if i%4==0:f.ellipse(q,(6.+41.*sqrt(u)),f.d,f.fade(f.GOLD,k),1.38)
			6:
				var q2=q+perpendicular*dir*(6.+27.*u)
				f.splinter(q2,q2+step*(11.+9.*seed),1.48,f.fade(f.MINT,k))

func blade(f,c:Vector2,angle:float,reach:float,width:float,k:float):
	var dir=Vector2.from_angle(angle)
	var d=dir.orthogonal()
	var stem=c-dir*reach
	var heel=c-dir*reach*.846
	var ridge=c-dir*reach*.286
	f.facet(heel-d*width,ridge-d*width*.745,c,heel,f.LAGOON,k)
	f.facet(heel,ridge,c,heel+d*width,f.PALE,k)
	f.splinter(heel,c,maxf(1.,width*.27),f.fade(f.WHITE,k))
	f.splinter(heel-d*width*2.33,heel+d*width*2.33,width*.596,f.fade(f.GOLD,k),.5)
	f.splinter(stem,heel,width*.53,f.fade(f.INK,k))
	f.glint(stem,width*.93,f.GOLD,k)

func riposte(f,e):
	var u=clampf(e.age/e.life,.0,1.)
	var at=f.project(e.p,e.z*.43)
	var start=f.project(e.q,1.38)
	var k=1.-u*u
	if u<.36:
		f.burnish(start,at,4.2*(1.-u),f.JADE,f.WHITE,1.-u*2.74)
		f.glow(at,44.,42.,f.GOLD,.721*(1.-u*2.76))
	var ground=f.project(e.p)
	var r=(.17+.864*sqrt(u))*f.pp*e.r
	for i in 3:
		var a=2.094*i+u*1.46
		f.hollow_arc(ground,r,a,1.482,3.91*k,f.GOLD,f.PALE,k,f.d)
		var q=clampf(u*1.46-.104*i,.0,1.)
		if q<=.0:continue
		var theta=PI*.5+(i-1)*.642
		var axis=Vector2.from_angle(theta)
		var tip=at+axis*(-42.+(69. if i==1 else 52.)*minf(1.,q*5.3))
		var ink=(1.-q)*maxf(.0,k)
		blade(f,tip,theta,(107. if i==1 else 84.)*ink,5.3*ink,ink)
		if q<.4:f.splinter(tip-axis*127.,tip,1.73,f.fade(f.WHITE,k))
	if u<.482:f.glint(at,21.*(1.-u*1.92),f.WHITE,k)
	for j in (5 if f.small else 17):
		var a=TAU*j/17.+f.randj(j*3.7)
		var v=Vector2.from_angle(a)*Vector2(1.,.529)
		var q=ground+v*r-Vector2(0.,sin(u*PI)*(9.+36.*f.randj(j+.71)))
		f.splinter(q-v*2.,q+v*(7.+7.*k),1.58,f.fade(f.PALE if j%3 else f.INK,k))

func show(f):
	var t=f.b.terrain_cut
	if t.ready:
		var palette=f.SPARKS[COLORS[t.ready]]
		var a=f.project(t.from)
		var z=f.project(t.tip)
		f.draw_dashed_line(a,z,f.fade(f.INK,.832),2.,4.)
		f.draw_dashed_line(a,z,f.fade(palette[2],.904),1.,4.)
		tag(f,a-Vector2(0.,6.),palette[2],.993)
	for x in t.history:trail_move(f,x)
	for e in f.b.events:
		if e.name=="pursuit":riposte(f,e)
	if not f.b.boss or not f.b.boss.alive:return
	var v=f.b.boss
	if not f.b.breach_live and not f.b.staggered:return
	var point=f.project(v.pos,2.35)
	var k=f.b.breach_window/1.134 if f.b.breach_live else (f.b.stagger_until-f.b.time)/(f.b.STAGGER+.392)
	var radius=v.radius*f.pp+9.
	var gold=f.GOLD if f.b.breach_live else f.MINT
	for i in 4:
		var angle=i*PI*.5-PI*.637
		f.ellipse(point,radius,1.,f.INK,3.,angle,angle+.88,12)
		f.ellipse(point,radius,1.,gold,1.5,angle,angle+.88,12)
	f.ellipse(point,radius+3.,1.,gold,1.56,-PI*.5,TAU*k-PI*.5)
	if f.b.pursuit_ready:
		tag(f,point-Vector2(0.,radius+13.),f.GOLD,.991)
