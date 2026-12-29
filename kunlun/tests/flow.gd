extends SceneTree
## Test-only fixtures isolate timed growth, stage transitions, challenge rewards, and defense.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const DT=1./60.
var world=Land.new()
func fixture():
	var b=Battle.new(world,271)
	b.mobs.clear()
	b.next_pack=200.
	b.next_elite=200.
	b.next_wave=200.
	b.arc_cd=300.
	b.energy=.0
	return b

func scaling():
	var prior=[]
	for stamp in [0.,220.,550.,990.,1320.,1650.]:
		var b=fixture()
		b.time=stamp
		var wolf=b.create(b.FANG,Vector2(-5.,0.))
		var hawk=b.create(b.CROW,Vector2(3.63,1.4))
		var brute=b.create(b.ELITE,Vector2(-3.24,-1.4))
		var pos=wolf.pos
		wolf.cooldown=9.
		b.move_one(wolf,DT)
		var speed=wolf.pos.distance_to(pos)/DT
		b.hit_player(9,0,b.BITE)
		var current=[wolf.max_hp,hawk.max_hp,brute.max_hp,speed,100.-b.hp,b.furor]
		print("t=",stamp," fang, bird, elite, speed, incoming, furor ",current)
		if prior:
			for i in prior.size():assert(current[i]>prior[i])
		prior=current
	var onfield=fixture()
	var already=onfield.create(onfield.FANG,Vector2(4.,1.64))
	var loc=already.pos
	onfield.move_one(already,DT)
	var initial=already.pos.distance_to(loc)
	onfield.time=1020.
	loc=already.pos
	onfield.move_one(already,DT)
	assert(already.pos.distance_to(loc)>initial*1.3)

func timed_evade():
	for style in [0,1,2]:
		var b=fixture()
		var v=b.create(b.ELITE,Vector2(6.,.0))
		v.lock=4.
		b.telegraph(v,b.p,3.54,.5,15,b.SLAM)
		for f in 52:
			if style==1 and f==1 or style==2 and f==24:assert(b.step(Vector2.UP))
			b.tick(DT)
		if style==0:assert(b.hp==85. and b.got_hit[b.SLAM]==1)
		else:assert(b.hp==100.)
		if style==2:assert(b.ripostes==1 and b.energy>=18.)
		else:assert(b.ripostes==0 and b.energy<18.)
	var b=fixture()
	b.kit.boons=[2,5]
	b.protections=1
	b.hit_player(101,.0,b.BITE)
	assert(b.hp==100. and b.protections==0)
	b.shield=.0
	b.hit_player(101,.0,b.BITE)
	assert(b.hp==100. and b.reborn)
	b.shield=.0
	b.hit_player(101,.0,b.BITE)
	assert(b.dead)

func events():
	for i in 3:
		var b=fixture()
		b.chapter=i
		b.challenge(i)
		assert(b.trial==i)
		if i==0:
			b.p=b.trial_targets[0]
			for j in 365:
				if j==160:
					b.p+=Vector2(5.,0.)
					var progress=b.trial_progress
					for f in 30:b.tick(DT)
					assert(b.trial_progress==progress)
					b.p-=Vector2(5.,0.)
				b.tick(DT)
		elif i==1:
			for foe in b.hunt:b.strike(foe,10000,.0)
			b.tick(DT)
		else:
			for j in [1,0,0]:
				b.p=b.trial_targets[j]
				b.tick(DT)
		assert(b.trial==-1 and b.optional==1 and b.kit.picked.size()==1 and b.energy==100.)
		b.tick(DT)
		assert(b.optional==1 and b.kit.picked.size()==1)
	var fail=fixture()
	fail.challenge()
	fail.trial_timer=.01
	fail.tick(DT)
	assert(fail.trial==-1 and fail.optional==0 and fail.kit.picked.is_empty())

func path():
	for journey in 243:
		var b=fixture()
		var digits=journey
		var expected=[]
		for i in 8:
			b.kit.boss_at=b.time
			b.clearing=.0
			b.tick(DT)
			var foe=b.boss
			assert(foe and foe.alive and b.chapter==i)
			assert(foe.aspect==b.Road.LORDS[i%6])
			foe.ward=.0
			b.strike(foe,9999999.,.0)
			assert(b.boss_enraged and foe.alive and foe.ward>0.)
			b.strike(foe,9999999.,.0)
			assert(foe.alive)
			foe.ward=.0
			b.strike(foe,9999999.,.0)
			assert(not foe.alive and b.victories==i+1)
			if i<5:
				var t=b.time
				b.tick(DT)
				assert(b.time==t and not b.burst())
				var choice=digits%3
				digits=floori(digits/3.)
				expected.append(b.Road.BOON_ORDER[i]*3+choice)
				assert(b.kit.gate==i and b.boon(choice))
				assert(b.kit.gate==-1 and not b.boon(0))
			elif i==5:
				assert(b.ended and b.won)
				var old=b.kit.picked.duplicate()
				assert(b.continue_endless() and b.endless and not b.won and b.kit.picked==old)
			else:
				b.travel_on()
				assert(not b.ended and b.chapter==i+1)
		assert(b.kit.boons==expected)
	print("PASS 243 routes through 6 bosses and 2 more endless waves")

func _initialize():
	scaling()
	timed_evade()
	events()
	path()
	print("PASS timeline, troops, riposte, trials, boons, second chances")
	quit()
