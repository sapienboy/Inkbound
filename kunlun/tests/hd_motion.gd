extends SceneTree
## Evaluate the authored rig rather than inferring its motion from the camera.
## Read-only views at 240 Hz must not move either end of a 60 Hz simulation step.
const Game=preload("res://scripts/game.gd")
const Figure=preload("res://scripts/duelist.gd")
const Frame=preload("res://scripts/render_motion.gd")
const Video=preload("res://scripts/video.gd")
const DT=1./60.
var checked=0
var max_yaw=.0
var max_lift=.0
var max_slide=.0
var max_fit=.0
var old_facing=.0
var old_hip=Vector3.ZERO

func _initialize():call_deferred("demo")

func pose(artist,b,state,when):
	artist.motion(b,state,when)
	var rig=artist.rig
	var joints=rig.animate(artist.mode,artist.phase)
	var hip:Vector3=joints.waist.origin
	for key in joints:
		var joint:Transform3D=joints[key]
		assert(joint.is_finite())
		if joint.origin.y< -100.:continue
		assert(joint.basis.determinant()>.0,"Turned inside out "+key)
	if checked>0:
		max_yaw=maxf(max_yaw,absf(angle_difference(old_facing,artist.face)))
		max_lift=maxf(max_lift,hip.distance_to(old_hip))
	old_hip=hip
	old_facing=artist.face
	checked+=1
	for side in rig.FEET:
		var key="foot"+side
		var low=10.
		for v in rig.parts[key].sole:low=minf(low,(joints[key]*v).y)
		max_fit=maxf(max_fit,absf(low-rig.contact[side][3]))
		assert(low>=-.0001)
	if artist.mode=="spear":
		var line=joints.gripL.origin-joints.gripR.origin
		assert(line.cross(joints.spear.basis.x).length()<.00005)
	if artist.mode=="seal":assert((joints.scroll.origin.y> -100.)==(artist.phase<.373))

func demo():
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.quiet=true
	g.no_music=true
	g.easy=true
	g.begin(122)
	var b=g.battle
	var motion=Frame.new()
	var artist=Figure.new()
	var tab=Node3D.new()
	root.add_child(tab)
	artist.install(tab,false)
	assert(artist.rig.parts.size()==33)
	var samples=[]
	for name_ in ["draw","palm","spear","seal","break","back","cast","dash","hurt","idle","walk","run","menu"]:
		for i in 61:
			var r=artist.rig
			var f=float(i)/61.
			r.stride_cycle=f
			r.animate(name_,f)
			var heel=r.joints.footL.origin
			if name_=="run" and i<22:
				if i>0:max_slide=maxf(max_slide,absf((heel.x-samples[-1].x)+r.TRAVEL/61.))
				samples.append(heel)
	var seen={}
	b.facing=.0
	b.time=1.
	b.motion=.8
	motion.sample(b,1.)
	pose(artist,b,motion,b.time)
	for i in 822:
		if i%63==0:
			var clip=["draw","back","break","palm","spear","seal","dash","cast"][int(i/63)%8]
			b.wave_count+=1
			b.act(clip,.376,PI if i%2==0 else .0,2 if clip=="dash" else 1)
			var seq=b.gesture_id
			b.act("cast",.23,1.62)
			assert(b.gesture_id==seq,"Relic stole a primary gesture")
		var from=b.p
		motion.capture(b)
		b.time+=DT
		b.travel=sin(b.time)*.965
		b.p+=Vector2.from_angle(b.travel)*.053
		b.gait=fposmod(b.gait+.053*.379,1.)
		var to=b.p
		var at=b.time
		var logical_facing=b.facing
		for n in 4:
			var a=float(n+1)*.25
			motion.sample(b,a)
			assert(motion.hero.distance_to(from.lerp(to,a))<.00001)
			var clock=b.time-motion.delay
			pose(artist,b,motion,clock)
			seen[artist.mode]=true
			assert(b.time==at and b.p==to and b.facing==logical_facing)
	for id in ["draw","back","break","palm","spear","seal","dash","cast"]:assert(id in seen)
	motion.capture(b)
	b.time+=DT
	b.p+=Vector2(29.,34.)
	motion.sample(b,.123)
	assert(motion.hero==b.p and not motion.smooth)
	motion.capture(b)
	b.chapter+=1
	b.time+=DT
	motion.sample(b,.5)
	assert(not motion.smooth)
	print("MOTION ",checked," posed samples. Max angle deg ",rad_to_deg(max_yaw)," hip m ",max_lift," boot slide ",max_slide," sole ",max_fit," grip ",artist.rig.grip_error)
	assert(max_yaw<=.088 and max_lift<.045 and max_fit<.00001 and max_slide<.00001)
	assert(artist.rig.grip_error<.00001)
	for s in [Vector2i(1920,1080),Vector2i(2560,1440)]:
		var video=Video.new()
		video.apply_size(s,false)
		assert(video.native_size==s and video.field_size==s and video.effect_size==Video.HD)
		video.light=true
		video.apply_size(s,false)
		assert(video.field_size==Video.LIGHT and video.effect_size==Video.HD)
	g.sounds.retire()
	tab.queue_free()
	g.queue_free()
	await process_frame
	print("PASS live rig and interpolated render positions")
	quit()
