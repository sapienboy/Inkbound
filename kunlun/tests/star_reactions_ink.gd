extends SceneTree
## Controlled reaction-only probes. Repaint the same traces without time
## passing, then reduce motion, introduce a warning and test a zero span.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const View=preload("res://tests/sword_ink_review.gd").View

class Paper extends "res://scripts/relic_fx.gd":
	const Pairs=preload("res://scripts/lineage.gd")
	var ledger=[]
	var samples=0
	var peak=0
	var distinct={}
	var done=false
	func _ready():prepare_strokes()
	func brush(a:Vector2,z:Vector2,w:float,c:Color,seed:int=0,style:int=0):
		assert(a.is_finite() and z.is_finite() and is_finite(w) and w>=.0)
		assert(style in [0,1,2])
		ledger.append([a,z,w,c,seed,style])
		super.brush(a,z,w,c,seed,style)
	func splinter(a:Vector2,z:Vector2,w:float,c:Color,bias:float=.273):
		assert(a.is_finite() and z.is_finite() and is_finite(w) and w>=.0)
		ledger.append([a,z,w,c,bias])
		super.splinter(a,z,w,c,bias)
	func tri(a:Vector2,z:Vector2,y:Vector2,c:Color):
		assert(a.is_finite() and z.is_finite() and y.is_finite())
		ledger.append([a,z,y,c])
		super.tri(a,z,y,c)
	func check_strip(a:PackedVector2Array,z:PackedVector2Array,c:Color):
		assert(a.size()==z.size() and a.size()>1)
		for point in a:assert(point.is_finite())
		for point in z:assert(point.is_finite())
		ledger.append([a,z,c])
	func ribbon(a:PackedVector2Array,z:PackedVector2Array,c:Color,seed:int=0,style:int=0):
		check_strip(a,z,c)
		assert(style in [0,1,2])
		super.ribbon(a,z,c,seed,style)
	func strip(a:PackedVector2Array,z:PackedVector2Array,c:Color):
		check_strip(a,z,c)
		super.strip(a,z,c)
	func state()->int:
		var w=b.weave
		return hash([b.rng.state,b.kit.roll.state,b.time,b.p,b.total_damage,b.sounds,w.uses,w.ready,w.damage,
			w.traces,w.pending,w.routes.stars,w.routes.pairs])
	func paint(active:bool=true)->int:
		ledger.clear()
		begin_tracks()
		actor_chest=project(b.p,1.43)
		actor_foot=project(b.p)
		ink_room=0 if small else 1 if ink_tense or simple else 13
		var before=state()
		Flourish.draw(self)
		assert(before==state() and amount==1.)
		assert((not ledger.is_empty())==active,"missing or stale reaction "+str(b.weave.last))
		peak=maxi(peak,ledger.size())
		samples+=1
		return hash(ledger)
	func _draw():
		if not b or done:return
		var w=b.weave
		var a=Vector2(-3.44,1.)
		var z=Vector2(4.,-.75)
		w.routes.stars.append({"p":a,"born":b.time-.38,"id":43})
		paint()
		w.ready[Pairs.STAR]=b.time+.4
		paint(false)
		w.reset_field()
		for i in range(Pairs.STAR,Pairs.COUNT):
			w.last=i
			for phase in 3:
				w.traces.clear()
				w.trace(i,a,a if phase==2 else z,2.21,.451,phase if phase!=2 else 0)
				for age in [.0,.123,.276]:
					w.traces[0].age=age
					var ink=paint()
					var prior=ledger.size()
					assert(ink==paint(),"paused paint drift")
					if not phase and age==.123:
						assert(not distinct.has(ink))
						distinct[ink]=i
					urgent=true
					paint()
					assert(ledger.size()<=prior,"detail increased during a warning")
					urgent=false
				w.traces[0].age=.45
				paint(false)
		# A long line with a distant start is visible at its near end.
		w.traces.clear()
		w.trace(Pairs.SALVO,Vector2(-26.,.0),Vector2(-13.,.0),.6,.247)
		paint()
		assert(distinct.size()==8 and peak<100)
		done=true

func _initialize():call_deferred("run")
func run():
	var land=Land.new()
	land.grid.clear()
	var layers=[]
	var view=View.new()
	view.now=7.
	for j in 4:
		var b=Battle.new(land,115)
		b.transition()
		b.time=view.now
		b.p=view.eye
		var fx=Paper.new()
		fx.precision=2. if j==3 else 4.
		fx.effect_mode=j if j<3 else 0
		root.add_child(fx)
		layers.append(fx)
		fx.set_frame(view,b,j==3)
	await process_frame
	await process_frame
	var samples=0
	var peaks=[]
	for fx in layers:
		assert(fx.done)
		samples+=fx.samples
		peaks.append(fx.peak)
		fx.queue_free()
	await process_frame
	assert(peaks[1]>peaks[2] and peaks[1]>peaks[3])
	print("PASS eight distinct reactions, ",samples," paints, peak marks by quality ",peaks)
	quit()
