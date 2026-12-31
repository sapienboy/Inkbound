extends SceneTree
## Canvas assertions, not a playthrough. High-health targets and supplied
## equipment exercise each cast on its own and during one accelerated volley.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Links=preload("res://scripts/lineage.gd")
const DT=1./60.
var layers=[]
var land=Land.new()
var shots=0
var peak_strokes=0
var patterns={}
var total=0
var packed_marks=[]

class View:
	var root=.878
	var eye=Vector2.ZERO
	var focus=.0
	var now=.0
	var slope=.478
	var zoom=32.
	var motion={"delay":.0,"smooth":false,"hero":Vector2.ZERO,"raw":Vector2.ZERO,"weight":.55}

class Probe extends "res://scripts/relic_fx.gd":
	var stamps=0
	var strokes=0
	var curves=0
	var plumes=[]
	var flights={}
	var landings={}
	var returned=false
	func _ready():prepare_strokes()
	func _draw():
		if not b:return
		stamps+=1
		strokes=0
		curves=0
		plumes.clear()
		index_events()
		begin_tracks()
		var base=amount
		masters.show(self)
		assert(amount==base)
		for q in b.paths:
			if q.age<.0:continue
			flights[q.id]=true
			if q.id==9 and q.ret:returned=true
			moving(q)
		for x in b.runes:
			landings[x.what]=true
			relic_rune(x)
		for evt in ornament_events:
			landings[evt.name]=true
			motif(evt,clampf((evt.age-lag)/evt.life,.0,1.))
		if b.shade>0.:umbrella()
		assert(amount==base)
		Flourish.water(self)
		Flourish.draw(self)
		assert(amount==1.)
	func strip(a:PackedVector2Array,z:PackedVector2Array,c:Color):
		assert(a.size()==z.size() and a.size()>1)
		if c.a>.035:
			curves+=1
			for p in a:assert(p.is_finite())
			for p in z:assert(p.is_finite())
			plumes.append([a[0],a[a.size()>>1],z[-1],c])
		super.strip(a,z,c)
	func ribbon(a:PackedVector2Array,z:PackedVector2Array,c:Color,seed:int=0,style:int=0):
		assert(a.size()==z.size() and a.size()>1 and style in [0,1,2])
		for p in a:assert(p.is_finite())
		for p in z:assert(p.is_finite())
		curves+=1
		super.ribbon(a,z,c,seed,style)
	func brush(at:Vector2,end:Vector2,half_width:float,ink:Color,seed:int=0,style:int=0):
		assert(at.is_finite() and end.is_finite() and is_finite(half_width))
		strokes+=1
		super.brush(at,end,half_width,ink,seed,style)
	func splinter(a:Vector2,z:Vector2,w:float,c:Color,bias:float=.273):
		assert(a.is_finite() and z.is_finite() and is_finite(w))
		strokes+=1
		super.splinter(a,z,w,c,bias)
	func tri(a:Vector2,z:Vector2,y:Vector2,c:Color):
		assert(a.is_finite() and z.is_finite() and y.is_finite())
		strokes+=1
		super.tri(a,z,y,c)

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
		var target=b.create(b.FANG,pos)
		target.pos=pos
		target.hp=1000000
		target.max_hp=target.hp
		target.lock=300.
		target.delta=pos.length_squared()
		b.active.append(target)
	return b

func checksum(b)->int:
	return hash([b.time,b.rng.state,b.kit.roll.state,b.drops.state,b.p,b.origin,b.momentum,
		b.hp,b.energy,b.chain,b.kills,b.total_damage,b.events,b.fx_serial,b.bursts,
		b.ultimate_id,b.ultimate,b.ultimate_tick,b.echo_marks,b.circles,b.paths,b.runes,
		b.weave.traces,b.weave.sheet,b.tide.strokes,b.warnings,b.wild_casts,b.missiles])

func expose(b,blades:bool=false,record:bool=false,lag:float=.0):
	var before=checksum(b)
	var view=View.new()
	view.now=b.time
	view.eye=b.p
	view.motion.delay=lag
	var visits=[]
	for e in layers:
		visits.append(e.stamps)
		e.set_frame(view,b,e==layers[-1])
	await process_frame
	await process_frame
	for i in layers.size():
		var e=layers[i]
		assert(e.stamps>visits[i],"unpainted layer")
		if blades:
			assert(e.curves+e.strokes>0,"empty art "+str([b.ultimate_id,b.ultimate,e.small]))
			if record and i==0:
				var n=hash(e.plumes)
				assert(not patterns.has(n),"identical gesture "+str(b.ultimate_id))
				patterns[n]=b.ultimate_id
		peak_strokes=maxi(peak_strokes,e.strokes+e.curves)
		total+=e.strokes+e.curves
		shots+=1
	assert(checksum(b)==before,"rendering changed combat")

func single(id:int):
	var b=scene()
	for _tier in 3:assert(b.kit.learn_item(id))
	b.known=1
	b.reloads[id]=900.
	assert(b.burst(true))
	for i in range(1,102):
		b.tick(DT)
		if i in [5,8,15,27,39,55,71,85,93,96]:await expose(b,true,i==27)
	assert(b.ultimate<=.0)
	await expose(b)

func straight_flight():
	# An outbound flock can end out of range. Supply a nearby target at
	# the end of this one paper crane's flight, and let the real resolver
	# decide whether a wing cut should be scheduled.
	var b=scene()
	var crane=b.throw_path(10,b.p,Vector2(3.1,.0),.723,25.,.712,true)
	var arrow=b.throw_path(6,b.p,Vector2(6.,-2.),.497,19.,.278,false)
	assert(not b.resolve_path(arrow,.196))
	assert(b.resolve_path(crane,.729))
	b.paths.erase(crane)
	await expose(b)

func volley():
	var b=scene()
	for id in 18:assert(b.kit.learn_item(id))
	assert(b.burst())
	var seen={}
	for i in 450:
		b.tick(DT,Vector2.from_angle(i*.071))
		if b.ultimate<=.0:break
		var id=b.ultimate_id
		if seen.has(id) or b.ultimate>1.23:continue
		seen[id]=true
		b.pack.opportunity=0
		await expose(b,true)
		b.pack.opportunity=-1
	assert(seen.size()==18)

func pairs():
	var b=scene()
	var w=b.weave
	# Simulated emitters, including the edge case of a zero-length contact.
	for id in Links.COUNT:
		w.reset_field()
		w.last=id
		if id==Links.FROST:
			w.sheet=PackedVector2Array([Vector2(1.,2.),Vector2(2.,1.),Vector2(1.,-1.),Vector2(-2.,-2.),Vector2(-2.,.72)])
			w.thaw=9.
		for step in 3:
			var pt=Vector2(1.,2.)
			w.trace(id,pt,pt if step==0 else Vector2(3.,step-4.),2.1,.4,step)
		for age in [.0,.1,.3]:
			for e in w.traces:e.age=age
			await expose(b)
	w.reset_field()
	for mode in 3:
		b.tide.clear()
		b.tide.mode=mode
		b.tide.seal=Vector2(4.,2.)
		b.tide.waiting=1.12
		await expose(b)
		b.tide.collect(b,true)
		for i in 36:
			b.time+=DT
			b.tide.advance(b,DT)
			if i in [0,4,7,11,18,33]:await expose(b)

func pressure():
	# Place 48 simultaneous shattering contacts, including an old charge
	# halfway offscreen, then interrupt with an actual imminent warning.
	var b=scene()
	var w=b.weave
	w.last=Links.SHATTER
	for i in w.LIMIT:
		var a=Vector2.from_angle(i*2.397)
		var far=a*(32. if i==0 else 4.)
		w.trace(Links.SHATTER,far,far+a*4.61,.79,.342,i%6)
		w.traces[-1].age=.101
	for id in 18:assert(b.kit.learn_item(id))
	b.kit.lead(4)
	assert(b.burst(true))
	for i in 24:
		b.time+=DT
		b.special(DT)
	await expose(b,true,false,.012)
	var frozen=[]
	for fx in layers:
		packed_marks.append(fx.curves+fx.strokes)
		frozen.append(hash(fx.plumes))
	assert(packed_marks[1]>packed_marks[2])
	await expose(b,true,false,.012)
	for i in layers.size():
		assert(hash(layers[i].plumes)==frozen[i],"ink moved during hold")
	b.telegraph(b.active.front(),b.p,2.7,.25,7,b.SLAM)
	await expose(b,true,false,.012)
	for i in layers.size():
		var fx=layers[i]
		assert(fx.ink_tense and fx.curves+fx.strokes<=packed_marks[i],"decorations obscured a counter")
		packed_marks.append(fx.curves+fx.strokes)
	print("Crowded and imminent marks by quality ",packed_marks)

func _initialize():call_deferred("run")
func run():
	land.grid.clear()
	for i in 4:
		var fx=Probe.new()
		fx.effect_mode=i if i<3 else 0
		fx.precision=4. if i<3 else 2.
		layers.append(fx)
		root.add_child(fx)
	for id in 18:await single(id)
	assert(patterns.size()==18)
	await straight_flight()
	for layer in layers:
		for id in [6,7,9,10,11,15,16]:assert(layer.flights.has(id),"missing flight "+str(id))
		for event in ["sky","stone","board","crag","splash","crosscut","wingcut"]:
			assert(layer.landings.has(event),"missing landing "+event)
		assert(layer.returned,"no returning axe")
	await volley()
	await pairs()
	await pressure()
	for e in layers:e.queue_free()
	await process_frame
	print("PASS 18 relic gestures, 16 reactions, 3 tides, ",shots," canvases, sampled marks ",total,", peak ",peak_strokes)
	quit()
