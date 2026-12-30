extends RefCounted
## Fixed light sources stay on the world plane. Weather particles are
## projected separately by the instanced weather shader in gpu_brush.gd.
const RAIN=Color("b8d9ef")
const WHITE=Color("fff8de")
const FROST=Color("8ee3ee")
const COOL=Color("ddfeff")
var tick:=0.

func show(drawer):
	var hill=drawer.view
	var zone:int=hill.climate.zone
	tick=hill.season_clock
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
	if not drawer.small and zone==4 and hill.wind.strike>.134:lightning(drawer,hill.wind)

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
