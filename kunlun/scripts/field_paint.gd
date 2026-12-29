extends RefCounted
## Marks live in the 640x360 world layer. Build the strip in world space, including
## rounded tips. Under a tilted camera a screen-space stroke lies about safe ground.
const FAWN=preload("res://assets/trials/fawn.png")
const FLAG=preload("res://assets/trials/pennant.png")
const HERB=preload("res://assets/trials/lingzhi.png")
const SKY=Color("9af8de")
const INK=Color("0d1b27")
const JADE=Color("145767")
const HONEY=Color("ffe595")
const PAPER=Color("fffbe3")
const GOLD=Color("f6c860")
const WINE=Color("662229")
const CINNABAR=Color("c33423")
const HOT=Color("fe8a33")

func capsule(f,a:Vector2,end:Vector2,r:float)->PackedVector2Array:
	var path=PackedVector2Array()
	var angle=(end-a).angle()
	for j in 2:
		var pt=a if j==0 else end
		for i in 13:
			var t=angle+PI*(float(i)/12.+.5+j)
			path.append(f.project(pt+Vector2.from_angle(t)*r))
	return path

func emergency(f,c:Vector2,r:float,progress:float,tail:float,lightning:bool):
	if not f.visible_point(c,r+4.):return
	var k=clampf(progress,.0,1.)
	if tail<=.0:
		f.draw_set_transform(c,.0,Vector2(1.,f.d))
		f.draw_circle(Vector2.ZERO,r,Color(CINNABAR,.163+.18*k))
		f.draw_circle(Vector2.ZERO,r-1.,Color(WINE,.211*k),false,maxf(1.,r*.09))
		f.draw_set_transform(Vector2.ZERO)
		f.ellipse(c,r,f.d,WINE,2.2)
		f.ellipse(c,r,f.d,Color(HOT,.967),1.,-PI*.5,TAU*k-PI*.5,32)
		f.ellipse(c,r*(1.-k),f.d,Color(PAPER,.794),1.,0.,TAU,26)
		for j in 4:
			var dir=Vector2.from_angle(j*PI*.5)*Vector2(1.,f.d)
			f.splinter(c+dir*(r+5.),c+dir*(r-4.),2.,HONEY)
		if lightning:
			var h=c-Vector2(0.,18.+(1.-k)*36.)
			f.splinter(h-Vector2(1.,9.),h+Vector2(1.,1.),2.67,WINE)
			f.splinter(h+Vector2(2.,-3.),h+Vector2(-1.,8.),2.5,HOT)
	else:
		f.glow(c,r*1.28,r*.79,HOT,tail*.678)
		f.ellipse(c,r*(1.106-tail*.32),f.d,Color(HONEY,tail),1.+tail*2.)
		if lightning:
			var line=PackedVector2Array([c])
			for j in 8:line.append(c+Vector2(f.randj(c.x+j)*17.-8.,-24.*(1+j)))
			f.draw_polyline(line,Color(HOT,tail),1.+tail*4.)
			f.draw_polyline(line,Color(PAPER,tail),1.+tail)
		else:
			for j in 5:
				var dir=Vector2.from_angle(j*1.256+c.x)*Vector2(1.,f.d)
				f.splinter(c+dir*r*.36,c+dir*r*(1.22-tail*.386)-Vector2(0,24.*(1.-tail)),2.4*tail,Color(HOT,tail))

func danger(f):
	var b=f.b
	var cast=b.blockade
	if b.trial in [5,10] and (b.trial_flash>0. or b.trial_cast>0.):
		emergency(f,f.project(b.trial_warning),2.677*f.pp,1.-b.trial_cast/1.089,b.trial_flash/.321,true)
	if cast.mode<0:return
	var k=clampf(1.-cast.wait/cast.life,.0,1.)
	var tail=cast.tail/.243
	for c in cast.circles:emergency(f,f.project(c[0]),f.pp*c[1],k,tail,cast.mode==4)
	for bar in cast.lines:
		var path=capsule(f,bar[0],bar[1],bar[2])
		# Terrain can shift a projected vertex by a pixel. Use a fan, so no
		# self-intersecting polygon triangulation at the rounded ends is needed.
		var mid=f.project(bar[0].lerp(bar[1],.5))
		var fill=Color(HOT,tail*.41) if tail>0. else Color(CINNABAR,.164+k*.18)
		var paint=PackedColorArray([fill])
		path.append(path[0])
		for j in path.size()-1:f.draw_primitive(PackedVector2Array([mid,path[j],path[j+1]]),paint,PackedVector2Array())
		f.draw_polyline(path,Color(WINE,.93 if tail<=0. else tail),2.)
		var a=f.project(bar[0])
		var z=f.project(bar[1])
		if tail>0.:
			f.splinter(a,z,tail*3.22,Color(PAPER,tail),.48)
			for j in (3 if f.small else 9):
				var q=a.lerp(z,(j+.1)/9.)
				f.splinter(q,q+Vector2(-3.,-(14.+f.randj(a.x+j)*28.))*(1.2-tail),2.1*tail,Color(HONEY,tail))
		else:
			f.draw_dashed_line(a,z,Color(WINE,.74),1.5,4.)
			f.draw_line(a,a.lerp(z,k),HOT,1.55)
			var v=(z-a).normalized().orthogonal()
			for j in 7:
				var pt=a.lerp(z,(j+.5)/7.)
				f.splinter(pt-v*3.5,pt+v*3.5,1.42,PAPER if k>.79 else HOT)
	if tail>0.:return
	for door in cast.gaps:
		var at=door[0].lerp(door[1],.5)
		var c=f.project(at)
		f.glow(c,23.,14.,SKY,.69)
		for sign_ in [-1,1]:
			for i in 2:
				var q=f.project(at+door[2]*sign_*(.79+i*.75+fmod(f.t*2.,.74)))
				f.glint(q,3.42,SKY,.87)
		f.ellipse(c,10.,f.d,JADE,3.)
		f.ellipse(c,10.,f.d,SKY,1.4)

func ring(f,c:Vector2,r:float,k:float=0.,ready:bool=true):
	var col=HONEY if ready else SKY
	f.ellipse(c,r,f.d,Color(INK,.79),2.77)
	f.ellipse(c,r,f.d,Color(col,.91),1.16)
	if k>0.:f.ellipse(c,r-3.,f.d,SKY,1.8,-PI*.5,TAU*k-PI*.5)
	for j in 4:
		var dir=Vector2.from_angle(j*PI*.5+f.t*.46)*Vector2(1.,f.d)
		f.splinter(c+dir*(r-4.),c+dir*(r+4.),1.94,col)

func pointer(f,loc:Vector2,active:bool):
	var c=f.project(loc)
	if c.x>=52. and c.x<588. and c.y>=65. and c.y<=296.:return
	var v=c-f.project(f.b.p)
	var reach=maxf(absf(v.x)/250.,absf(v.y)/107.)
	if reach<.01:return
	var pt=Vector2(320,179)+v/maxf(1.,reach)
	var arrow=v.normalized()
	var u=arrow.orthogonal()
	var tone=HONEY if active else SKY
	f.draw_circle(pt,7.,Color(INK,.89))
	f.draw_polyline(PackedVector2Array([pt-arrow*2.+u*4.,pt+arrow*4.,pt-arrow*2.-u*4.]),tone,2.)
	f.splinter(pt-arrow*11.,pt-arrow*6.,1.71,tone)

func trail(f):
	var b=f.b
	var herb=b.medicine_left>0.
	if herb:
		var c=f.project(b.herb_spot)
		if f.visible_point(c):
			f.glow(c-Vector2(0.,8.),19.,18.,SKY,.81)
			f.draw_texture_rect(HERB,Rect2(c-Vector2(13.,22.),Vector2(26.,24.)),false)
			f.glint(c+Vector2(8.,-20.+sin(f.t*5.2)*2.),5.,PAPER,.929)
			f.ellipse(c,12.,f.d,SKY,1.)
		else:pointer(f,b.herb_spot,false)
	var trip=b.byway
	if trip.active:
		if trip.selection==1:ring(f,f.project(trip.spots[1]),3.9*f.pp,trip.progress/6.,false)
		else:ring(f,f.project(trip.spots[0]),5.8*f.pp,trip.stage/3.)
	elif trip.available(b):
		for i in 2:
			var at=f.project(trip.spots[i])
			if not f.visible_point(at,57.):continue
			var col=HONEY if i==0 else SKY
			ring(f,at,2.68*f.pp,trip.hold/trip.ENTRY if trip.hover==i else .0,i==0)
			f.glow(at-Vector2(0.,12.),32.,26.,col,.56)
			if i==0:f.draw_texture_rect(FLAG,Rect2(at-Vector2(12.,41.),Vector2(28.,43.)),false)
			else:
				for j in 3:
					var a=fposmod(f.t*.71+j*.332,1.)
					f.ellipse(at,6.+a*25.,f.d,Color(SKY,1.-a),1.)
					f.glint(at+Vector2(sin(j*2.073)*8.,-24.*a),4.,PAPER,1.-a)
	if b.trial<0:return
	if b.trial!=10:pointer(f,b.objective(),true)
	for i in b.trial_targets.size():
		var q=b.trial_targets[i]
		var c=f.project(q)
		if not f.visible_point(c,116.):continue
		var k=b.trial_progress/b.trial_goal
		match b.trial:
			8:
				ring(f,c,5.5*f.pp,k)
				for j in 5:
					var a=j*1.257+f.t*1.8
					var at=c+Vector2(cos(a),sin(a)*f.d)*18.-Vector2(0.,6.)
					f.glint(at,4.,HONEY,.92)
			5:
				ring(f,c,.88*f.pp)
				var r=f.t*.74
				for j in 4:
					var v=Vector2.from_angle(j*PI*.5+r)*Vector2(1.,f.d)*10.
					var u=Vector2.from_angle((j+1)*PI*.5+r)*Vector2(1.,f.d)*10.
					f.draw_line(c+v,c+u,HONEY,1.2)
				f.glint(c-Vector2(0.,4.),6.,GOLD,.91)
			3:
				var spark=c-Vector2(0.,11.+3.*sin(f.t*4.+i*1.42))
				f.glow(spark,14.,14.,GOLD,.88)
				f.glint(spark,6.,PAPER,.96)
				for j in [-1.,1.]:f.splinter(spark,spark+Vector2(j*6.,-3.-sin(f.t*21.)*2.),1.6,SKY)
			4:
				ring(f,c,2.083*f.pp,.0,false)
				for j in [-1.,1.]:
					var a=c+Vector2(j*13.,0.)
					f.splinter(a,a-Vector2(j*2.,31.),3.5,JADE)
					f.splinter(a,a-Vector2(j*1.,23.),1.1,SKY)
				f.ellipse(c-Vector2(0.,14.),13.,1.32,SKY,2.,PI,TAU)
				var h=c-Vector2(0.,15.)
				for j in 2:
					var a=h+Vector2(j*6.-6.,.0)
					f.draw_polyline(PackedVector2Array([a-Vector2(3.,4.),a+Vector2(1.,0.),a+Vector2(-3.,4.)]),HONEY,1.5)
			6:
				ring(f,c,4.4*f.pp,k)
				var end=f.project(b.trial_path[1])
				f.draw_dashed_line(c,end,Color(INK,.649),2.,5.)
				f.draw_dashed_line(c,end,HONEY,1.,5.)
				var flip=b.trial_path[1].x<b.trial_path[0].x
				var frame=int(f.t*11.)%8 if b.trial_moving else 0
				f.ellipse(c,14.,.33,Color(INK,.37),3.)
				f.draw_set_transform(c,.0,Vector2(-1. if flip else 1.,1.))
				f.draw_texture_rect_region(FAWN,Rect2(-24.,-41.,48.,44.),Rect2(frame*72,0,72,66))
				f.draw_set_transform(Vector2.ZERO)
			7:
				ring(f,c,2.8*f.pp)
				f.draw_texture_rect(FLAG,Rect2(c-Vector2(14.,41.),Vector2(28.,43.)),false)
			9,11:
				var lit=i==(b.trial_side if b.trial==9 else 0)
				if lit:
					ring(f,c,f.pp*1.967 if b.trial==9 else f.pp*2.083)
					f.glow(c-Vector2(0.,12.),17.,18.,GOLD,.823)
					f.glint(c-Vector2(0.,13.),9.,PAPER,.94)
				else:
					f.ellipse(c,11.,f.d,Color(JADE,.886),2.)
					f.glint(c-Vector2(0.,6.),4.,SKY,.75)
				if b.trial==11 and i>0:f.draw_dashed_line(c,f.project(b.trial_targets[i-1]),Color(JADE,.64),1.,4.)
