extends SceneTree
## Deterministic headless drawing checks. High-health stationary targets
## and timed counter windows are supplied only for the canvas tests.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Art=preload("res://scripts/constellation_ink.gd")
const DT=1./60.
const FLIGHTS=["lamp","dipper","needle","orbit","starnet","eagle","tiger","hive","bee","tidewall","spring","fan","guillotine","scatter","hammer","tempered"]
const HITS=["star","spark","close","nova","feather","roar","sting","breakwater","geyser","cleave","strike","thread","stoop","surge","temper"]
var layers=[]
var land=Land.new()
var flights={}
var hits={}
var names={}
var snapshots=0
var max_marks=0

class View:
	var root=.878
	var eye=Vector2.ZERO
	var focus=.0
	var now=.0
	var slope=.478
	var zoom=32.
	var motion={"delay":.0,"smooth":false,"hero":Vector2.ZERO,"raw":Vector2.ZERO,"weight":.55}

class Probe extends "res://scripts/relic_fx.gd":
	const Painter=preload("res://scripts/constellation_ink.gd")
	var stamps=0
	var strokes=0
	var shapes=[]
	func _ready():prepare_strokes()
	func _draw():
		if not b:return
		index_events()
		begin_tracks()
		stamps+=1
		strokes=0
		shapes.clear()
		var original=amount
		Painter.draw(self)
		assert(original==amount,"pigment leaked into the next layer")
	func brush(at:Vector2,end:Vector2,half_width:float,ink:Color,seed:int=0,style:int=0):
		assert(at.is_finite() and end.is_finite() and is_finite(half_width))
		shapes.append([at,end,half_width,seed,style])
		super.brush(at,end,half_width,ink,seed,style)
	func splinter(a:Vector2,z:Vector2,w:float,c:Color,bias:float=.273):
		assert(a.is_finite() and z.is_finite() and is_finite(w))
		shapes.append([a,z,w,bias])
		super.splinter(a,z,w,c,bias)
	func record(a:PackedVector2Array,z:PackedVector2Array):
		assert(a.size()==z.size() and a.size()>1)
		for p in a:assert(p.is_finite())
		for p in z:assert(p.is_finite())
		shapes.append([a[0],a[a.size()>>1],z[-1]])
	func strip(a:PackedVector2Array,z:PackedVector2Array,c:Color):
		record(a,z)
		super.strip(a,z,c)
	func ribbon(a:PackedVector2Array,z:PackedVector2Array,c:Color,seed:int=0,style:int=0):
		record(a,z)
		super.ribbon(a,z,c,seed,style)
	func fade(c:Color,q:float)->Color:
		assert(is_finite(q))
		if q*amount>.034:strokes+=1
		return super.fade(c,q)

func scene():
	var b=Battle.new(land,151)
	b.transition()
	b.clearing=900.
	b.arc_cd=900.
	b.p=Vector2.ZERO
	b.energy=100.
	b.shield=900.
	b.next_elite=900.
	b.next_wave=900.
	b.next_pack=900.
	for i in 12:
		var pos=Vector2.from_angle(i*2.4)*(3.81+.5*i)
		var target=b.create(b.FANG if i else b.CROW,pos)
		target.pos=pos
		target.hp=1000000
		target.max_hp=target.hp
		target.lock=300.
		target.delta=pos.length_squared()
		b.active.append(target)
	return b

func checksum(b)->int:
	var h=b.constellation
	return hash([b.time,b.rng.state,b.kit.roll.state,b.drops.state,b.p,b.origin,b.momentum,
		b.hp,b.energy,b.chain,b.kills,b.total_damage,b.events,b.fx_serial,b.bursts,
		b.ultimate_id,b.ultimate,b.warnings,b.wild_casts,b.missiles,h.casts,h.traces,h.stars,
		h.charges,h.gates,h.stored,h.returns])

func expose(b,lag:float=.0):
	var h=b.constellation
	var before=checksum(b)
	var view=View.new()
	view.now=b.time
	view.eye=b.p
	view.motion.delay=lag
	for q in h.casts:
		if q.age>=.0:flights[q.type]=true
	for q in h.traces:hits[q.type]=true
	var visits=[]
	for e in layers:
		visits.append(e.stamps)
		e.set_frame(view,b,e==layers[-1])
	await process_frame
	await process_frame
	for i in layers.size():
		var e=layers[i]
		assert(e.stamps>visits[i],"missed a drawing frame")
		max_marks=maxi(max_marks,e.strokes)
		snapshots+=1
	assert(checksum(b)==before,"rendering changed combat")

func arm(b,id:int):
	for _i in 3:assert(b.kit.learn_item(id))
	b.reloads[id]=900.

func preset(id:int,big:bool,joint:bool):
	var b=scene()
	var h=b.constellation
	arm(b,id)
	b.known=1
	if joint:
		arm(b,id+1)
		arm(b,id+2)
		assert(h.joint(b,id,3))
	else:b.relic_cast(id,big)
	assert(h.casts.size()>0,"no cast "+str(id))
	var printed=false
	var sample=[]
	for frame in range(1,137):
		b.time+=DT
		h.tick(b,DT)
		if frame==7 and h.gates:
			for q in h.casts:
				if q.type!="tidewall":continue
				assert(h.intercept(b,{"p":q.p},q.p))
				break
		if h.charges:h.weapon_hit(b,b.active[0],.0,true)
		if frame not in [2,5,8,11,14,17,20,23,27,31,37,43,51,62,75,90,98,109,121,132]:continue
		if not h.casts and not h.traces:break
		await expose(b,.01 if frame%2 else .0)
		if layers[0].strokes>0:printed=true
		if frame==5:sample=layers[0].shapes.duplicate()
	assert(printed,"empty cast "+str([id,big,joint]))
	if big and not joint:
		assert(sample.size()>0 or id in [51,53],"no gesture "+str(id))
		if sample:
			var shape=hash(sample)
			assert(not names.has(shape),"two relics have identical gestures")
			names[shape]=id
	return true

func initial_pose(id:int)->bool:
	var b=scene()
	arm(b,id)
	b.known=1
	assert(b.burst(true,id))
	for frame in 21:
		b.freeze=.0
		b.tick(DT)
		if frame!=3 and frame!=11 and frame!=19:continue
		await expose(b,.004)
		if frame==3:
			assert(b.ultimate_tick==0 and b.constellation.casts.is_empty())
			for e in layers:assert(e.strokes>0,"missing initial pose "+str(id))
		else:
			assert(b.ultimate_tick>0)
			assert(layers[0].strokes>0,"missing release "+str(id))
	return true

func pressure():
	var b=scene()
	var h=b.constellation
	for id in range(42,54):
		arm(b,id)
		b.relic_cast(id,true)
	for _i in 20:
		b.time+=DT
		h.tick(b,DT)
	await expose(b,.011)
	var counts=[]
	for e in layers:counts.append(e.strokes)
	b.active[0].stun=.0
	b.telegraph(b.active[0],b.p,2.7,.25,7,b.SLAM)
	await expose(b,.011)
	for i in layers.size():
		var e=layers[i]
		assert(e.ink_tense and e.strokes<=counts[i],"unsafe counter "+str([i,e.ink_tense,e.strokes,counts[i]]))
		counts.append(e.strokes)
	print("Simultaneous marks by quality, then counter: ",counts)
	h.reset()
	h.stars.append({"p":b.p+Vector2(3.,4.),"age":.517,"life":1.})
	await expose(b)
	for e in layers:assert(e.strokes>0)
	h.reset()
	await expose(b)
	for e in layers:assert(e.strokes==0,"ghost after reset")
	return true

func chorus()->bool:
	# The real accelerated chain advances at its own rate. It must not
	# turn the short solo wind-ups into a strobe of ever-changing props.
	var b=scene()
	for id in b.BARE:
		arm(b,id)
		b.reloads[id]=.018*id
	b.known=b.kit.picked.size()
	b.energy=100.
	assert(b.burst())
	var seen={}
	for i in 980:
		b.freeze=.0
		b.tick(DT,Vector2.from_angle(i*.031)*.27)
		if b.ultimate<=.0:break
		if b.ultimate_id<42 or b.ultimate_tick==0 or seen.has(b.ultimate_id):continue
		seen[b.ultimate_id]=true
		await expose(b,.006)
		for e in layers:assert(e.strokes>0,"missing chorus entry "+str(b.ultimate_id))
	assert(seen.size()==12 and b.ultimate<=.0,"incomplete chorus")
	return true

func _initialize():call_deferred("run")
func run():
	land.grid.clear()
	assert(Art.ICONS.size()==12)
	for i in Art.RECT.size():
		var tile=Art.RECT[i]
		assert(Rect2(Vector2.ZERO,Art.PIECES.get_size()/1.5).encloses(tile))
		assert(Rect2(Vector2.ZERO,tile.size).has_point(Art.PIVOT[i]))
	for i in 4:
		var fx=Probe.new()
		fx.effect_mode=i if i<3 else 0
		fx.precision=4. if i<3 else 2.
		layers.append(fx)
		root.add_child(fx)
	for id in range(42,54):
		if not await initial_pose(id) or not await preset(id,false,false) or not await preset(id,true,false):
			quit(1)
			return
	for id in [42,45,48,51]:
		if not await preset(id,true,true):
			quit(1)
			return
	for type in FLIGHTS:assert(flights.has(type),"missing cast "+type)
	for type in HITS:assert(hits.has(type),"missing impact "+type)
	if not await pressure() or not await chorus():
		quit(1)
		return
	for e in layers:e.queue_free()
	await process_frame
	print("PASS constellation ink, 12 relics, 4 joints, ",flights.size()," casts, ",hits.size()," impacts, ",snapshots," canvases, peak ",max_marks)
	quit()
