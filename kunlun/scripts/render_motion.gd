extends RefCounted
## One pair of completed simulation states. Everything sampled here is
## visual only. IDs keep newly spawned creatures out of other units' trails.
var units={}
var relics={}
var prev=Vector2.ZERO
var prior_time=-1.
var owner=0
var previous_chapter=-1
var prev_lift=.0
var prev_shake=.0
var weight=1.
var delay=.0
var hero=Vector2.ZERO
var raw=Vector2.ZERO
var gait=.0
var lift=.0
var shake=.0
var smooth=false

static func elevation(b)->float:
	return .344*sin(clampf(b.dash/.193,.0,1.)*PI)+(.573 if b.ultimate_id==4 else .31)*sin(b.ultimate/1.64*PI)

func invalidate():
	owner=0
	smooth=false
	delay=.0
	weight=1.
	units.clear()
	relics.clear()

func capture(b):
	owner=b.get_instance_id()
	previous_chapter=b.chapter
	prior_time=b.time
	prev=b.p
	prev_shake=b.shake
	prev_lift=elevation(b)
	units.clear()
	relics.clear()
	for q in b.vault.casts:relics[q.get_instance_id()]=q.pos
	for unit in b.mobs:
		if not unit.gone:units[unit.id]=unit.pos

func sample(b,alpha:float):
	raw=b.p
	var span=b.time-prior_time
	smooth=alpha<1. and owner==b.get_instance_id() and previous_chapter==b.chapter and span>.0 and span<=.025 and prev.distance_squared_to(raw)<1.21
	weight=clampf(alpha,.0,1.) if smooth else 1.
	delay=span*(1.-weight) if smooth else .0
	hero=prev.lerp(raw,weight) if smooth else raw
	shake=lerpf(prev_shake,b.shake,weight)
	lift=lerpf(prev_lift,elevation(b),weight)
	gait=fposmod(b.gait-raw.distance_to(hero)*.379,1.)

func relic(q)->Vector2:
	var now:Vector2=q.pos
	if not smooth:return now
	var before:Vector2=relics.get(q.get_instance_id(),now)
	if before.distance_squared_to(now)>2.56:return now
	return before.lerp(now,weight)

func enemy(unit)->Vector2:
	var at:Vector2=unit.pos
	if not smooth:return at
	var before:Vector2=units.get(unit.id,at)
	if before.distance_squared_to(at)>1.96:return at
	return before.lerp(at,weight)
