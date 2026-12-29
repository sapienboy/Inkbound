extends RefCounted
## Controller for repeatable trials. Only sends choices, movement vectors and ability inputs.
const Route=preload("res://tests/route.gd")
var nav
var mode:String
var began=0
var choices=0
var permits=0
var bank=0
var retries=0
var speed=1.
var last=Vector2.ZERO
var stalled=0
var way=[]
var destination=Vector2.ZERO
var focus_timer=.0
var standard_trigger=.0
var panic=.0
var busy=.0
var loot_count=0
var stance=0

func _init(world,style:String):
	mode=style
	nav=Route.new(world)
	nav.start()
	if mode=="trials":nav.plan=1

func choose(b):
	var k=b.kit
	if k.gate>=0:
		var strategy=[0,1,0,0,0]
		if mode=="trials":strategy=[1,0,1,2,1]
		if mode=="guard":strategy=[2,1,2,1,2]
		b.boon(strategy[k.gate])
		choices+=1
		busy+=5.
	if k.pending and b.ultimate<=.0:
		if k.draw_insight():
			var i=0
			if mode in ["ordinary","trials","guard"]:
				var levels=["heal","guard","power","area","stride","rate","extra","duel","sweep","roam","step","counter","edge","chase"]
				var best=9999
				for j in k.insight.size():
					var ix=levels.find(b.Gear.INSIGHTS[k.insight[j]][2])
					if ix>=0 and ix<best:
						i=j
						best=ix
			if mode=="circle":i=choices%k.insight.size()
			b.study(i)
			choices+=1
			busy+=3.
	if k.boxes and (b.ultimate<=0. or mode=="route"):
		k.draw_items()
		if not k.reserve.is_empty():
			var i=0
			if mode=="guard":
				for j in k.reserve.size():
					if k.reserve[j] in [3,5,12,16,31]:i=j
			b.claim(i)
			loot_count+=1
			busy+=3.

func track(b,target:Vector2)->Vector2:
	if b.world.cast(b.p,target,.39)>=1.:return b.p.direction_to(target)
	if destination.distance_squared_to(target)>1. or not way or stalled>16:
		stalled=0
		destination=target
		nav.new_segment(b.p,b.world.free_point(target,.76))
		way=nav.points.duplicate()
		nav.points.clear()
	if way:
		if way.size()>1 and b.p.distance_to(way[0])<.285:way.pop_front()
		return b.p.direction_to(way[0])
	return b.p.direction_to(target)

func roam(b)->Vector2:
	if mode=="idle":return Vector2.ZERO
	var diff=b.p
	var to=Vector2.from_angle(diff.angle()+PI*.5+atan((diff.length()-5.43)*.91))
	if mode not in ["trials","ordinary","guard","route"]:return to
	if mode!="route" and b.trial>=0 and b.trial!=10:
		var destination=b.objective()
		var delta=b.p-destination
		if b.trial in [0,6,8] and delta.length()<3.44:
			return Vector2.from_angle(delta.angle()+PI*.54)
		if b.trial==4 and delta.length()<4.91:b.step(-delta)
		if b.trial==5 and delta.length()<1.1:
			if b.trial_cast>.0 and b.trial_cast<.165:b.step(Vector2.from_angle(b.time*.432))
			return Vector2.ZERO
		if b.trial==1 or b.trial==7:
			if delta.length()<=4.72 and b.hunt.any(func(v):return v.alive):return Vector2.from_angle(delta.angle()+1.71)
		return track(b,destination)
	if b.kit.visits.size()<7:
		if mode=="route":return nav.steer(b)
		var target=b.world.closest(b.p,b.kit.visits)
		if target>0:return track(b,b.world.sites[target])
	if mode=="route":return nav.steer(b)
	if mode=="ordinary":
		var anchor=b.world.sites[3] if b.chapter%2 else b.world.sites[1]
		if b.p.distance_to(anchor)>8.:return track(b,anchor)
		diff=b.p-anchor
		return Vector2.from_angle(diff.angle()+PI*.5+atan((diff.length()-5.43)*.91))
	return to

func move(b,delta):
	choose(b)
	if mode!="idle" and b.energy>=100. and b.ultimate<=0. and b.time>standard_trigger:
		b.burst()
		standard_trigger=b.time+(32. if mode=="ordinary" else 0.)
	if mode in ["trials","guard"] and b.time>focus_timer and b.kit.picked.size()>2:
		b.kit.cycle()
		focus_timer=b.time+23.
	if last.distance_squared_to(b.p)<.00042:stalled+=1
	else:stalled=0
	last=b.p
	var dir=roam(b)
	if mode in ["trials","guard"] and b.dash_cd<=0. and b.imminent():
		var stepdir=dir if dir.length_squared()>.47 else Vector2.from_angle(b.time*.679)
		if b.world.cast(b.p,b.p+stepdir*4.13,.342)<.652:stepdir=stepdir.orthogonal()
		if b.step(stepdir):permits+=1
	if mode=="ordinary" and b.dash_cd<=0. and b.imminent() and b.time>panic:
		b.step(dir)
		panic=b.time+8.7
	b.tick(delta,dir)
