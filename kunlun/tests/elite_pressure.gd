extends SceneTree
## Late-game fixture. A common 42-relic kit fights the game's real formation.
## Only the marked elite waves change. Each variant is test-only and changes
## the opening, pre-attack protection, or placement of the marked elites.
## -- 4 3   = seed 4, 3 rotations. There are 8 species per rotation.
## -- 4 3 6 = skip the first 6 policies and compare combination policies.
## "resolved" counts attacks released, distinct from hits on the player.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Pressure=preload("res://tests/duel_pressure.gd")
const DT=1./60.
const SPECIES=[9,10,11,12,24,25,26,27]
const MODES=["base","ready","screen","poise","angle","twins","drill","guard","vow","point","production"]
var world=Land.new()
var failures=[]

class Observer:
	extends Battle
	var sample={}
	var method=""
	var impact_by={}
	var starts=0
	var releases=0
	var bodies=0
	var occupied=0
	var threatened=0
	var ticks=0
	var elite_seconds=.0
	var chilled=.0
	var stunned=.0
	var forced=.0
	var tot_damage=.0

	func place_elite(species:int,angle:float):
		var dist=10.481
		if method in ["angle","point"]:dist=minf(dist,CAST_RANGE[species]*.817)
		var pos=opening(p,dist,angle,.927)
		var v=create_species(species,pos)
		if method=="production" and has_method("elite_entry"):call("elite_entry",v)
		if method in ["ready","drill","guard","vow","point"]:v.cooldown=.113
		if method in ["drill","guard","vow","point"]:v.control_after=time+1.367
		if method=="screen":v.armor=.45
		sample[v.id]={"v":v,"born":time,"start":-1.,"died":-1.,"launched":false,"fired":false,"interrupted":false,"hit":-1.,"stun_before":false,"closest":v.pos.distance_to(p),"hp":v.hp,"aim_wait":.0,"delayed":false,"touched":false,"initial":v.cooldown}

	func record_release(v):
		if not sample.has(v.id):return
		var e=sample[v.id]
		if e.fired:return
		e.fired=true
		releases+=1

	func resolve_threats(dt:float):
		for w in warnings:
			if w.owner.kind==ELITE and w.owner.alive and w.owner.stun<=.0 and w.age+dt>=w.life:record_release(w.owner)
		super.resolve_threats(dt)

	func _land(a:GroundAttack):
		if a.owner.kind==ELITE and not a.resolved:record_release(a.owner)
		super._land(a)

	func move_one(v:Creature,dt:float):
		if v.kind!=ELITE or not sample.has(v.id) or not v.alive:
			super.move_one(v,dt)
			return
		var e=sample[v.id]
		elite_seconds+=dt
		if method=="screen" and time-e.born>1.423:v.armor=.0
		if method=="poise" and time-e.born<1.42 and not e.fired:
			if v.stun>0.:v.chill=maxf(v.chill,v.stun)
			v.stun=.0
		var dist=v.pos.distance_to(p)
		e.closest=minf(e.closest,dist)
		if v.stun>.0:
			stunned+=dt
			if not e.launched:e.stun_before=true
			elif not e.fired:e.interrupted=true
		if v.chill>.0:chilled+=dt
		if dist<=CAST_RANGE[v.species]:e.touched=true
		if v.velocity.length_squared()>4.:forced+=dt
		if not e.launched and v.cooldown<=.0 and dist>CAST_RANGE[v.species]:
			e.aim_wait+=dt
			e.delayed=true
		super.move_one(v,dt)
		if v.attack_count and not e.launched:
			e.launched=true
			e.start=time-e.born
			starts+=1

	func strike(v:Creature,base:float,angle:float,id:int=BARE,strong:bool=false,kick:float=1.):
		if not v or v.kind!=ELITE or not v.alive or not sample.has(v.id):
			super.strike(v,base,angle,id,strong,kick)
			return
		var e=sample[v.id]
		var hp=v.hp
		# Test a short guard during only the initial tell. Active E and a
		# successful riposte can still cut straight through the guard.
		if method in ["guard","vow","point"] and not e.fired and time-e.born<=1.367:
			var direct=strong and (id==BARE and flash_step>0. or not in_volley and ultimate>0. and id==ultimate_id)
			if not direct:base*=.49 if method=="guard" else .263
		super.strike(v,base,angle,id,strong,kick)
		var loss=hp-maxi(0,v.hp)
		if loss>0:
			tot_damage+=loss
			if e.hit<.0:e.hit=time-e.born
			impact_by[id]=impact_by.get(id,0)+loss
		if not v.alive:
			e.died=time-e.born
			bodies+=1

	func record_presence():
		var any=false
		var pending=false
		for v in active:
			if v.kind!=ELITE or not v.alive or not sample.has(v.id):continue
			any=true
			if v.leap>.0 or v.winding>.0:pending=true
		if any:occupied+=1
		if pending:threatened+=1
		ticks+=1

	func summary(seed_value:int):
		var first=0.
		var delay=0.
		var interrupted=0
		var distant=0
		var before=0
		var never=0
		var lives=[]
		var species={}
		for value in sample.values():
			if not species.has(value.v.species):species[value.v.species]=[0,0,0]
			var count=species[value.v.species]
			count[0]+=1
			if value.launched:count[1]+=1
			if value.fired:count[2]+=1
			if value.hit>=0.:first+=value.hit
			if value.died>=0.:
				lives.append(value.died)
				if value.died<value.initial:before+=1
			if value.stun_before or value.interrupted:interrupted+=1
			if value.delayed:distant+=1
			if not value.touched:never+=1
			delay+=value.aim_wait
		lives.sort()
		var peak=impact_by.keys()
		peak.sort_custom(func(a,z):return impact_by[a]>impact_by[z])
		var damage=[]
		for i in mini(5,peak.size()):damage.append([peak[i],snappedf(100.*impact_by[peak[i]]/maxf(1.,tot_damage),.1)])
		var alive_s=maxf(.01,elite_seconds)
		var median=0. if lives.is_empty() else lives[lives.size()/2]
		print("ELITE ",seed_value," ",method," spawned=",sample.size()," started=",starts," resolved=",releases," dead=",bodies," early_dead=",before," stunned_before_resolve=",interrupted," out_of_range=",distant," never_near=",never," delay_s=",snappedf(delay,.1)," lifespan=%.2f median=%.2f hit=%.2f cover=%.1f attack=%.1f stun=%.1f chill=%.1f push=%.1f"%[alive_s/sample.size(),median,first/sample.size(),100.*occupied/ticks,100.*threatened/ticks,100.*stunned/alive_s,100.*chilled/alive_s,100.*forced/alive_s]," taken=",hurt_sum," species=",species," sources=",damage)

func run(seed_value:int,method:String,reps:int):
	var b=Pressure.configure(Observer.new(world,seed_value),5)
	b.method=method
	# Normal formation advancement, but a controlled number of elites at equal angles.
	b.next_elite=INF
	b.next_wave=INF
	b.blockade.due=INF
	b.origin_time=b.time-156.
	b.kit.boss_at=b.time+119.
	var start=b.time
	var next=.953
	var seq=0
	while b.time-start<4.2+3.36*reps*8 and not b.ended and b.kit.gate<0:
		if seq<reps*8 and b.time-start>=next:
			var id=SPECIES[seq%8]
			var yaw=seq*2.39996+.321
			b.place_elite(id,yaw)
			if method=="twins":b.place_elite(SPECIES[(seq+4)%8],yaw+2.313)
			seq+=1
			next+=3.36
		if b.energy>=100. and b.ultimate<=.0:b.burst()
		var pos=b.p
		var heading=pos.angle()+PI*.5+atan((pos.length()-5.43)*.91)
		b.tick(DT,Vector2.from_angle(heading))
		b.freeze=.0
		b.record_presence()
	if seq!=reps*8 or b.starts<b.releases:failures.append(method)
	b.summary(seed_value)

func _initialize():
	var args=OS.get_cmdline_user_args()
	var seed_value=int(args[0]) if args else 4
	var reps=clampi(int(args[1]),1,3) if args.size()>1 else 3
	var index=clampi(int(args[2]),0,MODES.size()-1) if args.size()>2 else 0
	for mode in MODES.slice(index):
		if mode=="production" and not Battle.new(world,seed_value).has_method("elite_entry"):continue
		run(seed_value,mode,reps)
	print("Elite errors ",failures)
	quit(0 if failures.is_empty() else 1)
