extends SceneTree
## Controlled encounter fixtures, no random loot or character upgrades.
const Bestiary=preload("res://scripts/bestiary.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var world=Land.new()
var checks=0

func fixture():
	var b=Bestiary.new(world,712)
	b.mobs.clear()
	b.p=Vector2.ZERO
	return b

func step(b:Bestiary,duration:float):
	for j in roundi(duration*60):
		b.time+=DT
		b.shield=maxf(0.,b.shield-DT)
		b.advance_hostiles(DT)

func case_species():
	for i in range(1,13):
		var b=fixture()
		var from=Vector2(minf(5.6,b.CAST_RANGE[i]-.32),0.)
		var v=b.create_species(i,from)
		assert(v.species==i and v.hp>0 and v.kind==b.SPECIES_KINDS[i])
		var friend=null
		if i==b.TOAD:
			friend=b.create(b.FANG,v.pos+Vector2(0,2.))
			friend.lock=5.
		v.cooldown=.0
		step(b,DT)
		assert(v.attack_count==1 and v.lock>0.,"no attack "+str(i))
		assert(b.wild_casts.size()+b.warnings.size()>0)
		var first_time=10.
		for a in b.wild_casts:first_time=minf(first_time,a.delay)
		for w in b.warnings:first_time=minf(first_time,w.life)
		step(b,first_time-.086)
		assert(b.hp==100.,"early damage "+str(i))
		if i not in [b.TOAD,b.MOTH,b.ARCHER]:assert(b.wild_imminent() or b.warnings.size()>0)
		step(b,.958)
		if i==b.TOAD:
			assert(friend.vigor_until>b.time and b.hp==100.)
		else:assert(b.hp<100.,"no impact "+str(i))
		print(i," ",b.BEAST_NAMES[i]," hp ",b.hp," warnings ",b.warnings.size()," marks ",b.wild_casts.size())
		checks+=1

func case_block():
	var b=fixture()
	var v=b.create_species(b.TURTLE,Vector2(4.,0.))
	v.hp=1000
	v.yaw=PI
	b.strike(v,100.,0.,6)
	assert(v.hp==967 and v.plated)
	b.strike(v,100.,PI,6)
	assert(v.hp==867 and not v.plated)
	var hare=b.create_species(b.HARE,Vector2(3.,1.))
	hare.plated=false
	hare.hp=1000
	hare.vigor_until=2.39
	b.strike(hare,100.,0.,6)
	assert(hare.hp==915)
	hare.vigor_until=0.
	b.strike(hare,100.,0.,6)
	assert(hare.hp==815)
	for gate in world.gates:
		var dir=Vector2.from_angle(gate[2])
		var normal=dir.orthogonal()
		for sign_value in [-1,1]:
			var at=gate[1]+sign_value*dir*2.67*gate[3]
			for index in [b.MOTH,b.ARCHER,b.RHINO,b.VIPER]:
				var q=fixture()
				q.p=at-normal*3.82
				var foe=q.create_species(index,at+normal*3.82)
				foe.cooldown=.0
				q.warn_attacks(foe,7.64)
				assert(q.warnings.is_empty() and q.wild_casts.is_empty(),"through pillar "+str(index))
				checks+=1
	for species in [b.SPIDER,b.MANTIS,b.LANTERN,b.TREANT,b.TURTLE]:
		var next=fixture()
		var foe=next.create_species(species,Vector2(2.96,0.))
		foe.cooldown=0.
		step(next,.233)
		assert(next.wild_casts)
		foe.stun=3.
		step(next,1.534)
		assert(next.wild_casts.is_empty() and next.hp==100.)
		checks+=1

func case_lords():
	for index in [3,4,5]:
		for angry in [false,true]:
			for cycle in 3:
				var b=fixture()
				b.boss_enraged=angry
				b.boss=b.create(b.KING,Vector2(6.,0.))
				b.custom_lord(b.boss,index)
				b.boss.attack_count=cycle
				b.custom_lord_attack(b.boss,6.)
				var n=b.wild_casts.size()+b.warnings.size()
				assert(n>0 and b.boss.attack_count==cycle+1)
				step(b,.385)
				assert(b.hp==100.)
				step(b,1.281)
				if cycle!=1 or index!=3:assert(b.hp<100.,"no boss damage "+str([index,angry,cycle]))
				b.clear_wild()
				assert(b.wild_casts.is_empty())
				checks+=1
	var a=fixture()
	var enemy=a.create(a.KING,Vector2(5.,0.))
	a.custom_lord(enemy,3)
	a._ring(enemy,a.TIDE,enemy.pos,2.42,7.28,.62,12)
	a.p=enemy.pos+Vector2(2.27,0.)
	step(a,.683)
	assert(a.hp==100. and not a.wild_imminent())
	checks+=1

func _initialize():
	case_species()
	case_block()
	case_lords()
	assert(checks==60)
	print("PASS ",checks," creature attacks, cover, stun, bosses and counterplay")
	quit()
