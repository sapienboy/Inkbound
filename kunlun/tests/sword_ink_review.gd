extends SceneTree
## Controlled weapon fixtures only. Their high-HP targets let every ink
## layer render exactly the same contacts, without a progression roll.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Motion=preload("res://scripts/render_motion.gd")
const STEP=1./60.
var land=Land.new()
var layers=[]
var canvases=0
var repeated=0
var profiles={}
var seen={}
var peaks=PackedInt32Array([0,0,0,0])

class View:
	var motion=Motion.new()
	var impact=preload("res://scripts/impact_read.gd").new()
	var eye=Vector2.ZERO
	var now=.0
	var root=.878
	var zoom=32.
	var slope=.478
	var focus=.0

class Paper extends "res://scripts/ember.gd":
	var visits=0
	var trace=[]
	var count_strokes=0
	func _ready():prepare_strokes()
	func climate():pass
	func _draw():
		if not b:return
		visits+=1
		count_strokes=0
		trace.clear()
		super._draw()
		assert(amount==1.)
		assert(accent_left>=0)
	func brush(a:Vector2,z:Vector2,w:float,c:Color,seed:int=0,style:int=0):
		assert(a.is_finite() and z.is_finite() and is_finite(w))
		assert(style in [0,1,2] and w>=.0)
		count_strokes+=1
		trace.append([a,z,w,c,seed,style])
		super.brush(a,z,w,c,seed,style)
	func ribbon(a:PackedVector2Array,z:PackedVector2Array,c:Color,seed:int=0,style:int=0):
		assert(a.size()==z.size() and a.size()>1)
		assert(style in [0,1,2])
		for p in a:assert(p.is_finite())
		for p in z:assert(p.is_finite())
		count_strokes+=1
		trace.append([a[0],a[a.size()>>1],z[-1],c,style,seed])
		super.ribbon(a,z,c,seed,style)
	func strip(a:PackedVector2Array,z:PackedVector2Array,c:Color):
		assert(a.size()==z.size() and a.size()>1)
		count_strokes+=1
		trace.append([z[0],a[-1],c])
		super.strip(a,z,c)
	func splinter(a:Vector2,z:Vector2,w:float,c:Color,bias:float=.273):
		assert(a.is_finite() and z.is_finite() and is_finite(w))
		count_strokes+=1
		trace.append([a,z,w,c,bias])
		super.splinter(a,z,w,c,bias)

func scene(angle:float):
	var b=Battle.new(land,4)
	b.transition()
	b.mobs.clear()
	b.active.clear()
	b.events.clear()
	b.next_pack=500.
	b.next_wave=500.
	b.next_elite=500.
	b.clearing=500.
	b.arc_cd=500.
	b.shield=500.
	b.time=11.7
	b.p=Vector2.ZERO
	b.travel=angle
	b.facing=angle
	for j in 9:
		var at=Vector2.from_angle(angle+2.4*j)*(3.44+.463*j)
		var m=b.create(b.FANG,at)
		m.pos=at
		m.hp=34000
		m.max_hp=m.hp
		m.lock=900.
		m.delta=at.length_squared()
		b.active.append(m)
	return b

func fingerprint(b):
	return hash([b.time,b.p,b.rng.state,b.kit.roll.state,b.drops.state,b.fx_serial,
		b.total_damage,b.attacks,b.kills,b.shield,b.hp,b.events,b.pose,b.pose_age,
		b.wave_count,b.freeze,b.sounds,b.swords,b.dash,b.dash_cd,b.swing,b.queued])

func expose(b,verify_still=false,lag=.0):
	var before=fingerprint(b)
	var view=View.new()
	view.now=b.time
	view.motion.delay=lag
	var hashes=[]
	for repeat in (2 if verify_still else 1):
		for fx in layers:fx.set_frame(view,b,fx==layers[-1])
		await process_frame
		await process_frame
		for i in layers.size():
			var fx=layers[i]
			assert(fx.visits==1+canvases,"missed weapon frame")
			assert(fx.selected_hits.size()<=(5 if i>=2 else 14 if i==1 else 16))
			for e in fx.foreground:seen[e.name]=true
			peaks[i]=maxi(peaks[i],fx.count_strokes)
			if repeat==0:hashes.append(hash(fx.trace))
			else:assert(hash(fx.trace)==hashes[i],"ink moved on pause")
		canvases+=1
		assert(fingerprint(b)==before,"a drawing changed combat state")
	if verify_still:repeated+=1

func hand(kind:int,heavy:bool,tilt:float):
	var b=scene(tilt)
	var v=b.active[0]
	var clip=["","break" if heavy else "back","spear","palm","seal"][kind]
	b.swing={"a":tilt,"mode":kind,"big":heavy,"r":5.52,"side":1 if heavy else -1,"foe":v,"left":.026}
	b.act(clip,.317,tilt,1)
	await expose(b)
	b.actual_form=kind
	b.technique()
	assert(b.attacks[kind-1]==1)
	for j in 34:
		if j in [0,1,3,6,11,15,18,21,26,31]:
			await expose(b,j==3 or j==18,.004 if j%2 else .0)
			if j==3:
				var shape=hash(layers[0].trace)
				assert(layers[0].count_strokes>0 and not profiles.has(shape))
				profiles[shape]=true
			if j==(18 if kind==4 else 1):
				for fx in layers:assert(kind in fx.selected_hits.values(),"lost a hand contact")
		b.time+=STEP
		b.fade_ink(STEP)
		b.deliver(STEP)
	assert(v.hp<34000)

func dash_and_thunder(a:float):
	var b=scene(a)
	assert(b.step(Vector2.from_angle(a)))
	for i in 18:
		b.time+=STEP
		b.move_player(STEP,Vector2.ZERO)
		b.fade_ink(STEP)
		if i%2==0:await expose(b,i==6)
	b.fx("bolt",Vector2(1.,.2),.39,a,2.4,1,true)
	b.fx("arc",Vector2(1.,.2),.156,a,1.2,1,false,Vector2(-4.,2.),.847)
	b.fx("sunder",b.p,.41,a,3.4,b.BARE,true,b.p+Vector2.from_angle(a)*3.4,1.1)
	b.fx("counter",b.p,.395,a,2.47,b.BARE,true)
	for i in 14:
		await expose(b,i%6==2)
		b.time+=STEP
		b.fade_ink(STEP)

func crowded():
	var b=scene(.411)
	for j in b.BARE:b.kit.learn_item(j)
	for j in 102:b.fx("hit",Vector2(-8.+j%13,5.-floorf(j/13.)),.193,1.,.78,j%41)
	b.fx("bloom",b.p,.25,.0,2.3,12,true)
	b.fx("pierce",b.p,.183,.0,.7,16,true,Vector2(8.,.0),1.1)
	b.fx("palm",b.p,.354,.2,3.41,3,true)
	b.fx("tag",b.p,.248,.2,1.,17,true,Vector2(1.,5.),1.251)
	b.fx("bloom",b.p,.296,.0,2.3,17,true)
	b.fx("pierce",b.p,.222,.0,.61,6,false,Vector2(6.,.0),1.04)
	b.fx("hit",Vector2(5.,.0),.193,.0,1.,b.BARE,true)
	await expose(b,true)
	for fx in layers:
		assert(fx.foreground.size()==4 and fx.ornament_events.size()==2)
		assert(fx.selected_hits.values().has(2))

func _initialize():call_deferred("run")
func run():
	land.grid.clear()
	for i in 4:
		var fx=Paper.new()
		fx.effect_mode=i if i<3 else 0
		fx.precision=4. if i<3 else 2.
		assert(fx.BRISTLE.get_size()==Vector2(320,576))
		assert(fx.Hand.PALM.get_size()==Vector2(384,480))
		root.add_child(fx)
		layers.append(fx)
	for j in 4:
		for heavy in [false,true]:
			for k in range(1,5):await hand(k,heavy,.319+PI*.5*j)
		await dash_and_thunder(PI*.5*j)
	await crowded()
	for name in ["slash","pierce","palm","tag","bloom","sunder","counter","dash"]:assert(seen.has(name))
	assert(profiles.size()==32)
	assert(peaks[2]<peaks[0] and peaks[3]<peaks[0])
	for e in layers:e.queue_free()
	await process_frame
	print("PASS brush techniques ",profiles.size()," profiles, ",canvases*layers.size()," canvases, ",repeated," pauses, peak operations ",peaks)
	quit()
