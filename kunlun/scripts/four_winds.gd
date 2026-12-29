extends RefCounted
## The same seed is used for each projected depth plane. Parallax follows
## camera travel. Particles are never spawned into the combat simulation.
const EDGE=Vector2(698.,408.)
const WARM=[Color("eeae5e"),Color("b9623e"),Color("d58648"),Color("e9c075")]
const GREEN=[Color("225751"),Color("4a7a57"),Color("618357"),Color("bfd394")]
const SILK=[Color("d08175"),Color("efe3ba"),Color("eda396"),Color("e3bec1")]
const RAIN=Color("b8d9ef")
const WHITE=Color("fff8de")
const SNOW=Color("c1e1f3")
const FROST=Color("8ee3ee")
const COOL=Color("ddfeff")
const PEARL=Color("ffe8a8")
var stars=[]
var seeds=[]
var gust=0.
var tick=0.
var eye=Vector2.ZERO
var screen=Vector2.ZERO
var depth=.478
var mobile=false
var zone=0
var view
var count=0
var flicker=.0

func _init():
	var stream=RandomNumberGenerator.new()
	stream.seed=942367
	for i in 152:
		var f=stream.randf()
		var v=Vector2(stream.randf(),stream.randf())*EDGE
		stars.append(v)
		seeds.append(Vector4(f,stream.randf(),stream.randf(),stream.randf()))

func show(drawer):
	var hill=drawer.view
	zone=hill.climate.zone
	eye=hill.eye
	tick=hill.season_clock
	mobile=hill.get_viewport().size.x<1000
	flicker=hill.climate.light
	# Lamp cores sit in the plane of the solid post, the warmer reflection
	# extends only across the courtyard and water below it.
	for lamp in hill.lamps:
		var q=drawer.project(lamp[0],lamp[1])
		if not drawer.visible_point(q,89.):continue
		var k=.88 if drawer.small else .875+.043*sin(tick*6.385+q.y)+.075*cos(tick*3.61)
		var w=drawer.pp*(1.077+.13*hill.dusk)
		var hue=lamp[2] if lamp.size()>2 else hill.climate.lamps
		drawer.glow(q,w*2.147,w*2.091,hue,(.383+.218*hill.dusk)*k)
		drawer.glow(q,w*1.132,w*1.341,hue,.735*k)
		drawer.glow(q,w*.496,w*.661,WHITE,.958*k)
		var ground=drawer.project(lamp[0])
		drawer.glow(ground,w*2.173,w*1.187,hue,.227*k)
		if zone in [3,4] and not drawer.small:
			for i in 5:
				var f=float(i)*.2
				var start=ground+Vector2(-2.+sin(tick*3.216+i*4.64+ground.x)*3.,4.+i*3.)
				drawer.draw_line(start,start+Vector2.RIGHT*(11.-8.*f),Color(hue,(.649-.494*f)*k),1.)
	if drawer.small:return
	gust=sin(.714*tick)+.464*sin(tick*1.419+.826)
	depth=drawer.d
	screen=Vector2(-eye.x*drawer.pp,eye.y*drawer.pp*depth)
	count=[87,43,56,46,125,109][zone] if drawer.b else 116
	if mobile:count=floori(count*.672)
	if zone==4:
		shower(drawer)
		if hill.wind.strike>.134:lightning(drawer,hill.wind)
	elif zone in [0,5]:drift(drawer)
	else:flutter(drawer)

func cycle(pos:Vector2)->Vector2:
	return Vector2(fposmod(pos.x,EDGE.x)-29.,fposmod(pos.y,EDGE.y)-21.).round()

func drift(drawer):
	var winter=zone==5
	var wind=tick*(31.02 if winter else 12.11)+gust*7.123
	for i in count:
		var f=seeds[i]
		var distance=.473+.79*f.x
		var pos=stars[i]+screen*distance+Vector2(-wind+sin(i+tick*.82)*8.64,tick*(9.+23.*f.x))*distance
		var pt=cycle(pos)
		if not drawer.visible_point(pt,6.):continue
		var ht=1.+floorf(f.x*1.293)
		var color=SNOW if winter else WHITE
		if winter and f.x>.413:
			drawer.draw_line(pt,pt+Vector2(2.,-2.)*ht,Color(COOL,.525+.144*f.z),1.)
			if f.z>.876:
				drawer.glow(pt,3.8,3.3,FROST,.712)
		else:
			drawer.draw_rect(Rect2(pt,Vector2.ONE*ht),Color(color,.48+.369*f.y))
		if f.x>.945:drawer.glow(pt,4.,4.,color,.327)
	if winter:
		for i in range(0,count,13):
			var f=seeds[i]
			var q=cycle(stars[i]+screen*.941+Vector2(-.1,4.)*tick)
			var k=maxf(0.,sin(tick*1.8+f.z*TAU))
			drawer.glint(q,2.47+2.181*f.x,FROST,k*.776)

func flutter(drawer):
	var colors=GREEN if zone==1 else WARM if zone==2 else SILK
	var bamboo=zone==1
	var pond=zone==3
	var vx=(36.91 if bamboo else 18.17 if pond else -27.39)
	for i in count:
		var f=seeds[i]
		var distance=.367+f.z*.782
		var slip=tick*(.946+.727*f.y)+TAU*f.z
		var twist=cos(slip*2.047)
		var travel=Vector2(vx*tick+24.*cos(slip)+gust*12.,tick*(9.25+14.*f.y)+6.*sin(slip))
		var q=cycle(stars[i]+(screen+travel)*distance)
		if not drawer.visible_point(q,12.):continue
		var alpha=.553+.324*distance
		var s=1.243+3.437*f.z
		if pond and i%2==1:
			var pulse=maxf(0.,sin(slip))
			drawer.glow(q,6.+f.x*5.,6.+f.x*5.,PEARL,pulse*.527)
			drawer.draw_rect(Rect2(q,Vector2.ONE*1.6),Color(WHITE,pulse*.899))
			continue
		var dir=Vector2(1.,.083+sin(slip)*.547 if bamboo else sin(slip*.886)).normalized()
		var c=colors[i%4]
		var edge=dir.orthogonal()
		if bamboo:
			var start=q-dir*(s*2.322)
			drawer.splinter(start,q+dir*(s*1.44),.63+f.x,Color(c,alpha),.589)
			if i%3==0:drawer.draw_line(start,q,Color(colors[3],alpha*.832),1.)
		else:
			var h=.435+absf(twist)
			drawer.splinter(q-dir*s,q+dir*s,s*h*.56,Color(c,alpha),.638)
			drawer.draw_line(q-dir*s*.57,q+dir*s*.781,Color(colors[(i+1)%4],alpha),1.)
			if i%3==0:drawer.splinter(q,q+dir*s*.4+edge*s*twist,.88,Color(colors[i%4],alpha))
		if i%6==1 and not mobile:drawer.draw_line(q-Vector2(4.,.0),q-Vector2(13.,-2.),Color(c,alpha*.338),.748)
	if not pond:
		for i in range(5):
			var f=seeds[i*7]
			var v=cycle(stars[i*7]+screen*.841+Vector2(-4.,5.)*tick)
			drawer.glow(v,5.,5.,colors[3],.613*f.y)

func shower(drawer):
	for i in count:
		var f=seeds[i]
		var distance=.516+f.x*.715
		var v=stars[i]+screen*distance+Vector2(-69.*tick+gust*8.,tick*(152.+146.*f.y))*distance
		var pt=cycle(v)
		if not drawer.visible_point(pt,18.):continue
		var dir=Vector2(-.294-.073*gust,1.)*(3.+distance*8.)
		drawer.draw_line(pt,(pt+dir).round(),Color(RAIN,.217+.258*f.w+.216*flicker),1.)
		if i%6==0:
			var offset=fposmod(f.z*3.+tick*1.76,1.)
			var point=cycle(stars[i]+screen+Vector2(floorf(tick*1.76+f.z*3.)*79.,i*13.175))
			drawer.ellipse(point,1.272+6.28*offset,depth,Color(RAIN,.756*(1.-offset)),1.,.0,TAU,11)
			if offset<.331:
				drawer.splinter(point,point+Vector2(-2.,-4.),1.,Color(WHITE,.682))

func lightning(drawer,wind):
	# Trace a single, stable channel to the cast finial. The second flash
	# retraces it. No bright line crosses the middle of the playing strip.
	var at=drawer.project(Vector2(wind.rod.x,wind.rod.y),wind.rod.z)
	var side=signf(at.x-320.)
	var seed=wind.rod.x*.713+wind.rod.y*1.477
	var path=PackedVector2Array([at])
	var alpha=smoothstep(.134,.848,wind.strike)*.847
	if alpha<.025:return
	var length=maxi(6,ceili(at.y/10.))
	for j in range(1,length+1):
		var u=float(j)/length
		var x=24.*u+sin(j*2.139+seed)*5.+sin(j*.831+seed)*7.
		var spot=(at+Vector2(side*x,-(at.y+6.)*u)).round()
		path.append(spot)
		if j%5==3:
			var fork=spot+Vector2(side*(14.+sin(seed+j)*8.),-4.)
			drawer.draw_polyline(PackedVector2Array([spot,fork,fork+Vector2(8.*side,-12.)]),Color(COOL,.537*alpha),1.)
	drawer.draw_polyline(path,Color(RAIN,.197*alpha),5.)
	drawer.draw_polyline(path,Color(COOL,alpha),1.37)
	drawer.glow(at,24.,21.,FROST,.723*alpha)
	drawer.glint(at,8.65,COOL,alpha)
