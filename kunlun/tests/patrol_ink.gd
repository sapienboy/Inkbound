extends SceneTree
## Controlled stage: no relics, no real input, fixed casts, one frozen camera.
## CanvasItem callbacks are exercised with the headless driver. The release
## checks separately inspect WebGL output over the actual painted terrain.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Ink=preload("res://scripts/patrol_ink.gd")
const Alert=preload("res://scripts/threat_ink.gd")
const Footprint=preload("res://scripts/patrol_footprint.gd")
const Wash=preload("res://scripts/enemy_wash.gd")
const I=preload("res://scripts/incursion.gd")
const DT=1./60.

class Hill:
	var zoom=32.
	var root=.878
	var slope=.478
	var eye=Vector2.ZERO
	var focus=.0
	var now=.0
	var motion={"delay":.0,"raw":Vector2.ZERO,"hero":Vector2.ZERO,"smooth":false}
	var beasts={"anchors":{}}
	var world
	func project(p:Vector2,h:float=.0):
		return (Vector2(320.,180.)+Vector2(p.x,-p.y*slope-h*root)*(640./zoom))*2.5

var land=Land.new()
var prepared=[]
var gliding=0
var sprays=0
var charges=0
var peacock=0
var bodies={}
var cover_checks=0
var boundary_checks=0
var adjusted_checks=0
var mixed=[]

func empty():
	var b=Battle.new(land,842)
	b.mobs.clear()
	b.clearing=100.
	b.p=Vector2.ZERO
	return b

# The wash may soften the outline, but all bristles point into the
# hazardous capsule. Check every cap and bank sample in world units.
func blade_boundaries():
	var h=Hill.new()
	h.world=land
	var e=Alert.new()
	root.add_child(e)
	var b=empty()
	var a=Vector2(-2.62,-2.013)
	for scale in [1.,4.]:
		e.precision=scale
		e.set_frame(h,b,scale==1.)
		var error=.032/(scale*e.d)
		for turn in 16:
			var z=a+Vector2.from_angle(float(turn)*PI/8.)*9.833
			for radius in [.571,.858,1.214,1.817]:
				var rim=e.field.capsule(e,a,z,radius)
				var outline=Wash.banks(rim,e.project(a),e.project(z),18)
				var edge:PackedVector2Array=outline[0]
				var middle:PackedVector2Array=outline[1]
				assert(edge.size()==61 and edge[0]==edge[-1] and middle[0]==middle[-1])
				for j in edge.size():
					var pt=(edge[j]-Vector2(320.,180.))/Vector2(e.pp,-e.pp*e.d)
					var d=pt.distance_to(Geometry2D.get_closest_point_to_segment(pt,a,z))
					assert(absf(d-radius)<error,"stroke moved "+str([turn,j,d,radius]))
					var inner=edge[j].lerp(middle[j],.454)
					inner=(inner-Vector2(320.,180.))/Vector2(e.pp,-e.pp*e.d)
					assert(inner.distance_to(Geometry2D.get_closest_point_to_segment(inner,a,z))<radius*.7)
					boundary_checks+=1
	e.free()

# Reuse the same fixed stroke while walking, zooming or crossing the
# arched bridge. Test ordinary radii, an inner gap and both clipped ends.
func reproject():
	var e=Alert.new()
	root.add_child(e)
	var h=Hill.new()
	h.world=land
	var b=empty()
	e.precision=4.
	e.set_frame(h,b)
	var v=b.create_species(I.JELLY,Vector2(4.,.0))
	for base in [Vector2(141.,-103.),Land.BRIDGE-Vector2(.47,1.277)]:
		var a=base-Vector2(5.36,4.1)
		var z=base+Vector2(5.061,4.221)
		var lane=Wash.Lane.new(e,a,z,1.042)
		var stroke=b._place(v,I.JELLY,base,8.42,.781,12)
		stroke.gap=2.11
		var ring=Footprint.new(land,stroke)
		var arc=Wash.Arc.new(e,ring)
		for width in [28.4,32.,33.117]:
			h.eye=base-Vector2(.23*width,.113*width)
			h.focus=land.terrain(h.eye)
			h.zoom=width
			e.set_frame(h,b)
			assert(lane.matches(e,a,z,1.042) and arc.aligned(e))
			assert(not lane.matches(e,a,z,1.2))
			var matrix=lane.view(e)
			var reference=e.field.capsule(e,a,z,1.042)
			for i in reference.size():
				# e.project() snaps to a quarter pixel in this capture.
				assert(reference[i].distance_to(matrix*lane.rim[i])<.18)
				adjusted_checks+=1
			matrix=arc.view(e)
			for g in ring.groups:
				for j in range(g.x,g.y):
					assert(e.project(ring.outer[j]).distance_to(matrix*arc.bands[g][1][j-g.x])<.18)
					assert(e.project(ring.inner[j]).distance_to(matrix*arc.bands[g][0][j-g.x])<.18)
					adjusted_checks+=2
	e.free()

# Staged mix of the pre-existing warnings with a committed later hit.
# The old and new marks must share one drawing surface without claiming
# each other's counters, firing the attack or mutating the combat clock.
func continuity(after:bool,low:bool):
	var b=empty()
	var v=b.create(b.KING,Vector2(3.,.61))
	var t=b.create_species(I.YAKSHA,Vector2(-4.,.71))
	b.telegraph(v,b.p,3.219,.892,14,b.SLAM)
	b.telegraph(v,b.p,.25,.913,9,b.FEATHER)
	b.telegraph(v,b.p,1.817,.731,13,b.RUSH)
	for w in b.warnings:w.age=.523
	b._cross(v,b.TALON,b.p,Vector2.LEFT,8.,1.07,.712,11)
	b._cross(v,b.SILK,b.p,Vector2.UP,4.,.573,.712,6,1.36)
	b._ring(v,b.TIDE,b.p,1.839,5.47,.712,11)
	b._firebreath(v,b.p,.712,.54)
	for a in b.wild_casts:
		a.age=.758 if after else .643
		a.resolved=after
	var follow=b._place(t,I.BULL,b.p,2.58,1.573,13)
	follow.committed=true
	follow.age=.851
	var h=Hill.new()
	h.world=land
	var e=Alert.new()
	e.precision=4.
	e.scale=Vector2.ONE*(390./360. if low else 4.)
	e.decoration_mode=2 if low else 1
	root.add_child(e)
	e.set_frame(h,b,low)
	mixed.append([e,b.time,b.rng.state,b.hp,follow])

func obstacles():
	land.grid.clear()
	land.add_block(Land.Pillar.new("pier",Vector2(1.43,.0),Vector2(.641,.0),.0,2.1,true))
	land.add_block(Land.Pillar.new("gate",Vector2(-3.7,1.7),Vector2(.406,1.22),.34,2.18,false))
	var b=empty()
	var v=b.create_species(I.LOTUS,Vector2(4.6,-3.))
	for radius in [5.41,9.73]:
		for gap in [.0,2.13]:
			for spread in [.0,.771]:
				var a=b._place(v,I.LOTUS,Vector2.ZERO,radius,.682,8)
				a.gap=gap
				a.heading=.0
				a.half_arc=spread
				var rim=Footprint.new(land,a)
				assert(rim.groups and rim.matches(a))
				assert(rim.inner.size()==rim.outer.size())
				for j in rim.outer.size():
					assert(is_equal_approx(rim.inner[j].length(),gap))
					assert(rim.outer[j].length()<=radius+.0001)
					b.p=rim.radial(.51,j)
					assert(b._can_land(a),"hidden floor "+str([radius,gap,spread,j]))
					cover_checks+=1
				b.p=Vector2(3.05,.0)
				assert(a.touches(b.p) and not b._can_land(a))
				for pt in rim.outer:assert(pt.x<1.6 or absf(pt.y)>.17)
				a.radius+=.3
				assert(not rim.matches(a))
	for dir in [Vector2.RIGHT,Vector2.UP,Vector2(-3.71,1.7).normalized()]:
		b.p=Vector2.ONE*-19.
		b.events.clear()
		var start=Vector2.ZERO
		var velocity=dir*10.986
		var predicted=Ink.limit_ray(land,start,dir,velocity.length())
		b.missiles.append({"p":start,"vec":velocity,"angle":dir.angle(),"z":1.56,"age":.0,"damage":7})
		var finish=start
		for j in 99:
			if not b.missiles:break
			b.resolve_threats(DT)
			if b.missiles:finish=b.missiles[0].p
		if b.events:finish=b.events.back().p
		assert(finish.distance_to(predicted)<.002)
	land.grid.clear()

func committed():
	var b=empty()
	var v=b.create_species(I.SHOOT,Vector2(3.,.0))
	var a=b._place(v,I.SHOOT,Vector2.ZERO,1.2,.71,8)
	var t=Alert.new()
	t.b=b
	v.stun=.4
	t.patrol.prepare(t)
	assert(not t.patrol.moving)
	a.committed=true
	t.patrol.prepare(t)
	assert(a in t.patrol.moving)
	v.gone=true
	a.age=.54
	t.patrol.prepare(t)
	assert(a in t.patrol.final and b.wild_imminent())
	a.resolved=true
	a.age=.744
	t.patrol.prepare(t)
	assert(a in t.patrol.echoes and not b.wild_imminent())
	b.clear_wild()
	t.patrol.prepare(t)
	assert(not t.patrol.fields and not t.patrol.echoes)
	t.free()

func priority():
	var t=Alert.new()
	var b=empty()
	t.b=b
	# Several equal circles can share one clock without suppressing
	# the repeat count. The next deadline takes over immediately.
	var caster=b.create(b.KING,Vector2(6.,.0))
	b.boss=caster
	var last=b._place(caster,I.BULL,b.p,2.28,1.39,11)
	var start=b._place(caster,I.BULL,b.p,2.28,.63,11)
	var mid=b._place(caster,I.BULL,b.p,2.28,.97,11)
	t.patrol.prepare(t)
	assert(t.patrol.moving==[start] and t.patrol.repeat[start]==3)
	for a in [start,mid,last]:a.age=.71
	start.resolved=true
	t.patrol.prepare(t)
	assert(start in t.patrol.echoes and t.patrol.moving==[mid] and t.patrol.repeat[mid]==2)
	mid.age=.894
	t.patrol.prepare(t)
	assert(t.patrol.final==[mid])
	b.clear_wild()
	b.boss_enraged=true
	caster.attack_count=2
	b.tempest=true
	for i in 6:
		b.chapter=i
		b._place(caster,b.TALON,b.p,2.1,.82,12)
		b.tempest_plan.echo(b,caster,0,0)
		t.patrol.prepare(t)
		assert(t.patrol.delayed.size()>0 and t.patrol.moving.is_empty())
		b.wild_casts.pop_front()
		t.patrol.prepare(t)
		assert(not t.patrol.moving.is_empty())
		b.clear_wild()
	t.free()

func shot(id:int,beat:int,angry:bool,lag:float,low:bool):
	var b=empty()
	var v
	if id<I.ROYAL:v=b.create_species(id,Vector2(minf(6.92,I.BODY[id-I.FIRST][5]-.231),.0))
	else:
		b.chapter=id-I.ROYAL
		b.patrol.start(b)
		v=b.boss
		v.pos=Vector2(6.,.0)
		v.yaw=PI
		v.ward=.0
		v.attack_count=beat
		b.shield=.0
		b.boss_enraged=angry
	v.cooldown=.0
	b.time+=DT
	b.advance_hostiles(DT)
	v.cooldown=6.
	var first=12.
	for a in b.wild_casts:first=minf(first,a.delay)
	for w in b.warnings:first=minf(first,w.life)
	assert(first<2.,"no valid first tell "+str([id,beat,angry]))
	for j in maxi(0,roundi((first+lag)*60)-1):
		b.time+=DT
		b.advance_hostiles(DT)
	var h=Hill.new()
	h.world=land
	h.now=b.time
	if not low:h.beasts.anchors[v.id]=h.project(v.pos,v.eye)*.4
	var e=Alert.new()
	e.precision=3. if low else 4.
	e.scale=Vector2.ONE*(390./360. if low else e.precision)
	e.decoration_mode=2 if low else 1
	root.add_child(e)
	e.set_frame(h,b,low)
	prepared.append([e,id,lag,low,b.time,b.rng.state,b.hp,v.pos,v])
	bodies[id]=true

func verify(entry):
	var e=entry[0]
	var id=entry[1]
	var lag=entry[2]
	var b=e.b
	var v=entry[8]
	assert(e.effect_mode==0 and e.patrol.lavish!=e.small and e.patrol.narrow==e.small)
	assert(e.small==entry[3] and b.time==entry[4] and b.rng.state==entry[5] and b.hp==entry[6] and v.pos==entry[7])
	if lag<.0:
		assert(e.patrol.painted+e.lanes>0,"missing "+str(id))
		assert(e.patrol.bright+e.lanes>0,"no last counter frame "+str(id))
		if id==I.GLIDER:gliding+=1
	if e.patrol.salvos:
		assert(e.patrol.salvos[v.id].aims.size()==b.warnings[0].number)
		sprays+=1
	if v.leap>.0:charges+=1
	if id==I.PEACOCK and e.shots>0:peacock+=1
	for a in e.patrol.tracks:
		assert(a in b.wild_casts)
		if a.start!=a.end:assert(e.patrol.tracks[a].rim.size()==26)
	var casts=b.wild_casts.duplicate()
	b.wild_casts.clear()
	e.patrol.prepare(e)
	assert(e.patrol.tracks.is_empty() and e.patrol.fields.is_empty())
	b.wild_casts.assign(casts)
	e.queue_free()

func stages(e:Alert)->Array:
	var path=[]
	for group in [e.patrol.moving,e.patrol.delayed,e.patrol.final,e.patrol.echoes]:
		var cues=[]
		for a in group:
			cues.append([a.shape,a.start,a.end,a.radius,a.gap,a.half_arc,a.heading,a.delay-a.age,a.resolved])
		path.append(cues)
	return [e.lanes,e.shots,e.patrol.painted,e.patrol.bright,path]

func _initialize():call_deferred("run")
func run():
	blade_boundaries()
	obstacles()
	land.grid.clear()
	reproject()
	for low in [false,true]:
		for after in [false,true]:continuity(after,low)
	committed()
	priority()
	for id in range(I.FIRST,I.LAST+1):
		for beat in (1 if id<I.ROYAL else 3):
			for phase in (1 if id<I.ROYAL else 2):
				for offset in [-.083,.043]:
					for low in [false,true]:shot(id,beat,phase>0,offset,low)
	await process_frame
	await process_frame
	for sample in mixed:
		var e=sample[0]
		assert(e.grounded==1 and e.lanes==2 and e.patrol.painted==1)
		assert(e.b.time==sample[1] and e.b.rng.state==sample[2] and e.b.hp==sample[3])
		assert(e.b.wild_casts.size()==5 and sample[4].committed and not sample[4].resolved)
		e.queue_free()
	for i in range(0,prepared.size(),2):
		assert(stages(prepared[i][0])==stages(prepared[i+1][0]),"lost low-motion warning")
	for entry in prepared:verify(entry)
	assert(bodies.size()==24 and gliding==2 and sprays>=6 and charges>=4 and peacock==4)
	await process_frame
	print("PASS patrol cues ",prepared.size()," canvases, ",cover_checks," radial samples, ",sprays," fans, ",charges," charges, committed casts and silhouettes, ",boundary_checks," edge samples, ",adjusted_checks," projections, ",mixed.size()," legacy mixes")
	quit()
