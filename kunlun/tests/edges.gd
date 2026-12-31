extends SceneTree
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
var world=Land.new()
var seen=0
func shots(a:Vector2,p:Vector2,dodge:int,health:float):
	var b=Battle.new(world,312)
	b.mobs.clear()
	b.p=p
	b.next_pack=4.
	var to=(p-a).normalized()
	b.missiles.append({"p":a,"vec":to*11.,"z":1.56+world.terrain(a),"angle":to.angle(),"age":0.,"damage":6})
	for step in 50:
		if dodge==2 and step==12:b.step(to.orthogonal())
		b.tick(1./60.,to.orthogonal() if dodge==1 else Vector2.ZERO)
	assert(b.hp==health)
	seen+=1

func centered_hits():
	# A missing radial vector must not send every target to the right.
	# These are isolated, unarmoured dummies with no voluntary movement.
	for axis in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		var b=Battle.new(world,792)
		b.p=Vector2.ZERO
		b.facing=axis.angle()
		var point=axis*1.31
		var v=b.create(b.FANG,point)
		v.hp=10000
		v.max_hp=v.hp
		v.pos=point
		b.active.clear()
		b.active.append(v)
		b.kit.learn_item(11)
		for n in 3:
			v.velocity=Vector2.ZERO
			var before=v.hp
			if n==0:b.blast(11,point,15.,2.,false)
			elif n==1:b.impulse(point,2.,15.,11)
			else:b.weave.pulse(b,{"id":11,"a":axis.angle(),"kind":0,"step":0},point,2.,15.)
			assert(v.hp<before and v.velocity.dot(axis)>1. and absf(v.velocity.cross(axis))<.0001)
		assert(Vector2.from_angle(b.radial_angle(b.p,b.p)).dot(axis)>.999)
		assert(Vector2.from_angle(b.radial_angle(point+axis*.001,point)).dot(axis)<-.999)
		assert(Vector2.from_angle(b.radial_angle(b.p,b.p,(-axis).angle())).dot(axis)<-.999)
	print("PASS radial knockback on four axes, blast, impulse and reaction")

func _initialize():
	centered_hits()
	for index in 3:shots(Vector2(-5.,0.),Vector2.ZERO,index,94. if index==0 else 100.)
	for m in world.gates:
		var dir=Vector2.from_angle(m[2])
		var normal=Vector2(-dir.y,dir.x)
		shots(m[1]-normal*2.3,m[1]+normal*1.77,0,94.)
		for side in [-1,1]:
			var at=m[1]+side*dir*2.67*m[3]
			shots(at-normal*2.3,at+normal*1.77,0,100.)
			var b=Battle.new(world,312)
			b.p=at-normal*1.81
			b.mobs.clear()
			b.next_pack=5.
			var enemy=b.create(b.FANG,at+normal*1.81)
			enemy.lock=3.
			var hp=enemy.hp
			b.blade(b.p,enemy,1.3,100.,true,.0,.176)
			b.step(normal)
			for i in 33:b.tick(1./60.)
			assert((b.p-at).dot(normal)<-.917 and enemy.hp==hp and not world.block(b.p))
			assert(b.swords.is_empty())
	var b=Battle.new(world,1)
	b.mobs.clear()
	b.next_pack=8.
	b.arc_cd=3.
	var first=b.create(b.ELITE,Vector2(2.81,0.))
	var last=b.create(b.ELITE,Vector2(5.77,0.))
	first.lock=3.
	last.lock=3.
	b.blade(Vector2.ZERO,last,1.261,44.,false,.0,.219)
	for i in 26:b.tick(1./60.)
	assert(first.max_hp-first.hp==35 and last.max_hp-last.hp==44)
	print("PASS ",seen," hostile projectiles, 6 solid pillar dashes and sword blocks, piercing 35/44")
	var visits=0
	for s in 64:
		for route in 9:
			var g=Battle.Gear.new(s)
			assert(g.picked.is_empty() and g.highlighted==g.BARE)
			assert(g.found()==-1 and g.picked.is_empty() and g.draw_items())
			var initial=g.take(route%3)
			assert(initial>=0 and initial<g.BARE and initial==g.highlighted)
			g.found()
			assert(g.draw_items())
			var keep=g.reserve.duplicate()
			assert(g.draw_items() and keep==g.reserve)
			assert(g.take(route%3)>=0)
			assert(g.picked.size() in [1,2] and g.taken==2)
			for j in g.BARE*g.MAX_TIER-2:
				g.found()
				if g.boxes and (j%3!=1 or j>=g.BARE*g.MAX_TIER-4):
					assert(g.draw_items())
					assert(g.take((j+route)%g.reserve.size())>=0)
				assert(g.level.max()<=g.MAX_TIER and g.highlighted==initial)
			while g.boxes:
				assert(g.draw_items())
				assert(g.take(0)>=0)
			assert(g.picked.size()==g.BARE and g.level.min()==g.MAX_TIER and g.capacity()==0)
			assert(g.found()==-2)
			g.cycle(-1)
			assert(g.order().size()==g.BARE and g.order()[0]==g.picked.back())
			visits+=1
	print("PASS ",visits," full draws. 54 active, all tiers, saved decisions, rotation.")
	quit()
