extends SceneTree
## Controlled, non-progression fixtures. Measure readback at fixed combat
## timestamps. A late paint, a checkpoint or a full FX list must not score.
const Game=preload("res://scripts/game.gd")
const Ink=preload("res://scripts/cinnabar.gd")
const Brush=preload("res://scripts/splatter.gd")
const Step=1./60.
var g=Game.new()
var stage
var marks
var strokes=0

func _initialize():call_deferred("verify")

func snapshot(b):
	return var_to_bytes([b.time,b.p,b.hp,b.energy,b.momentum,b.shield,b.freeze,b.ultimate,b.dash,b.dash_cd,
		b.kills,b.chain,b.hurt_frame,b.rng.state,b.drops.state,b.kit.roll.state,b.kit.picked,b.kit.xp,b.kit.grade,
		b.kit.level,b.reloads,b.bursts,b.total_damage,b.weave.uses,b.events,b.marks,b.texts,b.sounds])

func target(b,p:Vector2,hp:int=1):
	var v=b.create(b.FANG,p)
	v.hp=hp
	v.max_hp=hp
	v.lock=10.
	v.delta=v.pos.distance_squared_to(b.p)
	b.active.append(v)
	return v

func field():
	g.begin(117)
	var b=g.battle
	b.time=24.
	b.p=Vector2.ZERO
	b.mobs.clear()
	b.events.clear()
	b.marks.clear()
	b.active.clear()
	b.shield=.0
	b.loot_index=99
	b.clearing=100.
	b.kit.need=100000
	marks.remember(b)
	return b

func test_prints():
	var texture=Ink.ATLAS.get_image()
	assert(texture.get_size()==Vector2i(288,224))
	var cells=[]
	for row in Brush.ROWS:
		var origin=Vector2i((row%3)*Brush.WIDTH,floori(row/3.)*Brush.HEIGHT)
		var tile=texture.get_region(Rect2i(origin,Vector2i(Brush.WIDTH,Brush.HEIGHT)))
		var key=hash(tile.get_data())
		assert(not key in cells)
		cells.append(key)
		for i in Brush.DOTS.size():
			var end=Brush.SOURCE+Brush.tip(row,i)*Brush.UNITS
			assert(end.x>=1. and end.x<95. and end.y>=1. and end.y<55.)
			assert(tile.get_pixelv(Vector2i(end.round())).r>.2)
			assert(Brush.landing(row,i)>0. and Brush.landing(row,i)<Ink.FLIGHT)
			strokes+=1
	print("PASS twelve distinct ink stamps, ",strokes," traced droplets")

func sample(b)->String:
	var old=snapshot(b)
	var cue=marks.read(stage,b)
	assert(marks.read(stage,b)=="")
	assert(old==snapshot(b))
	return cue

func test_groups():
	var b=field()
	var v=target(b,Vector2(3.,1.),250)
	b.time+=Step
	b.strike(v,17.,.0,b.BARE,false)
	assert(sample(b)=="" and marks.ink.stamps.is_empty() and marks.ink.droplet)
	v.gone=true
	b.time+=Step
	b.fx("kill",v.pos,.229)
	assert(sample(b)=="" and marks.ink.stamps.is_empty())
	# Kill particles can be dropped by the battle when a dense volley
	# covers the cell. Bodies still own exactly one exit print each.
	for j in 160:b.fx("arc",b.p,.4)
	b.chain=990
	b.kills=2026
	marks.remember(b)
	b.time+=Step
	var count=b.fx_serial
	for j in 16:
		var u=target(b,Vector2.from_angle(j*2.17)*(3.1+.04*j))
		b.strike(u,51.,j*2.17,b.BARE,true)
	assert(not b.events.any(func(e):return e.name=="kill" and e.n>count))
	assert(sample(b)=="cleave_thousand")
	var pool=marks.ink.stamps
	assert(pool.size()==16 and marks.wave_count==16 and marks.peak==1000 and b.chain==1006)
	for j in 16:
		var m=pool[j]
		var d=Vector2.from_angle(2.17*j)
		assert(d.dot(m.axis)>.9999)
		for i in Brush.DOTS.size():
			var xy=Brush.tip(m.row,i)
			var ground=m.pose*Vector3(xy.x,.0,xy.y)
			assert((m.end(i)-Vector2(ground.x,-ground.z)).length()<.0001)
			assert(is_zero_approx(Ink.altitude(m,i,1.)))
	var fixed=snapshot(b)
	for j in 8:g.refresh(.11*j)
	assert(fixed==snapshot(b) and pool.size()==16)
	assert(stage.groups.counts.splash==16 and marks.ink.air.size()<=10)
	g.low=true
	g.refresh()
	assert(marks.ink.air.is_empty() and stage.groups.counts.splash==16)
	g.low=false
	g.action("blood")
	g.refresh()
	assert(g.blood_style==Ink.SOOT and stage.groups.counts.splash==16)
	g.action("blood")
	g.refresh()
	assert(g.blood_style==Ink.OFF and stage.groups.counts.splash==0 and pool.is_empty())
	g.action("blood")
	g.refresh()
	assert(g.blood_style==Ink.RED and pool.is_empty() and fixed==snapshot(b))
	b.time+=Step
	b.hit_player(5,.0,b.BITE)
	sample(b)
	assert(b.chain==0 and marks.peak==0)
	print("PASS scored bodies, 128 world landing points, freeze, impact budget, ink, off and reduced")

func test_pressure():
	var b=field()
	for k in 4:
		b.time+=.045
		for j in 64:
			var u=target(b,Vector2.from_angle(j*.613)*(3.+(j%6)*.68))
			b.strike(u,31.,j*.613)
		sample(b)
		b.mobs.clear()
		b.active.clear()
	assert(marks.ink.stamps.size()==Ink.LIMIT and marks.ink.fresh.size()==Ink.LIMIT)
	for preset in 3:
		g.effect_mode=preset
		g.refresh()
		assert(stage.groups.counts.splash==[116,184,41][preset])
		assert(marks.ink.air.size()<=[10,17,4][preset])
	g.effect_mode=0
	b.time+=9.86
	g.refresh()
	assert(stage.groups.counts.splash==0 and marks.ink.stamps.is_empty())
	var one=target(b,Vector2(2.,.0))
	b.time+=Step
	b.strike(one,36.,.0)
	sample(b)
	b.time+=.111
	b.next_step=b.time+.2
	b.marks.append({"p":one.pos,"a":.0,"age":.0,"radius":.153})
	sample(b)
	assert(marks.ink.stained[-1][3]==4)
	for j in 4:
		b.time+=.221
		b.next_step+=.221
		b.marks.append({"p":one.pos-Vector2(2.+j,.0),"a":.0,"age":.0,"radius":.153})
		sample(b)
		assert(marks.ink.stained[-1][3]==3-j)
	b.chapter+=1
	g.refresh()
	assert(marks.ink.stamps.is_empty() and marks.ink.stained.is_empty())
	print("PASS bounded ground ink ",Ink.LIMIT,", 3 presets, 3 carried steps, chapter change")

func test_lord():
	var b=field()
	var boss=b.create(b.KING,Vector2(-3.,4.))
	b.boss=boss
	boss.max_hp=10000
	boss.hp=boss.max_hp
	sample(b)
	b.time+=Step
	b.strike(boss,853.,.47,b.BARE,true)
	sample(b)
	var actual=boss.hp/10000.
	assert(is_equal_approx(marks.health,actual) and marks.trailing>actual and marks.trailing<1.)
	var trail=marks.trailing
	for j in 8:sample(b)
	assert(is_equal_approx(marks.trailing,trail))
	for j in 62:
		b.time+=Step
		sample(b)
	assert(is_equal_approx(marks.health,marks.trailing))
	b.strike(boss,7000.,.47,b.BARE,true)
	sample(b)
	assert(is_equal_approx(marks.health,.5) and boss.ward>0.)
	var prev=marks.trailing
	b.strike(boss,7000.,.47,b.BARE,true)
	sample(b)
	assert(marks.trailing==prev and boss.hp==5000)
	print("PASS lord damage reaches half-health gate, true leading edge, trailing band settles")

func test_finish():
	var b=field()
	for n in [42,43,44]:b.kit.learn_item(n)
	b.known=b.kit.picked.size()
	b.energy=100.
	assert(b.burst())
	b.time+=Step
	sample(b)
	assert(marks.chorus and marks.score==0)
	for j in 6:b.strike(target(b,Vector2(3.,1.)),105.,.0)
	for i in 340:
		b.time+=Step
		b.special(Step)
		var key=sample(b)
		if not b.in_volley:
			assert(key=="cleave_sheathe" and marks.score==6 and marks.finish==b.time)
			break
	assert(not b.in_volley)
	b.time+=Step
	b.realm_flash=2.61
	assert(sample(b)=="cleave_rise" and marks.rise==b.time)
	marks.remember(b)
	assert(sample(b)=="" and marks.rise<.0 and marks.score==0 and marks.finish<.0)
	g.home()
	assert(marks.owner_id==0 and marks.ink.stamps.is_empty())
	print("PASS volley from three relics, finish, ascension and re-entry without replay")

func verify():
	g.automated=true
	root.add_child(g)
	g.easy=true
	g.quiet=true
	g.no_music=true
	g.low=false
	g.blood_style=0
	g.effect_mode=0
	stage=g.display.stage
	marks=stage.impact
	test_prints()
	test_groups()
	test_pressure()
	test_lord()
	test_finish()
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS presentation readback")
	quit()
