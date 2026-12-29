extends SceneTree
## Report actual healing (never overheal), the source of incoming damage,
## and how often real danger reaches the player. No tuning or supplied items.
## Usage: -- 4 auto, -- 4 hold, -- 4 field, -- 4 ordinary, or -- 4 route.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Compare=preload("res://tests/duel_compare.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const DT=1./60.

class Ledger:
	extends Battle
	var rows={}
	var previous=100.
	var context=""
	var gained=.0
	var lost=.0
	var peak_close=0
	var safe_time=.0
	var longest=.0
	var last_revive=false

	func row():
		var index="early" if chapter<2 else "middle" if chapter<4 else "late"
		if kit.picked.size()>=kit.BARE:index="full"
		if boss:index+="_king"
		if not rows.has(index):rows[index]={}
		return rows[index]

	func record(tag:String,quantity:float):
		if quantity<.00001:return
		var bucket=row()
		bucket[tag]=bucket.get(tag,.0)+quantity

	func credit(tag:String,n:float):
		if n<=.0:return
		gained+=n
		record("heal."+tag,n)

	func balance(tag:String):
		# Account for nested effects (e.g. a lotus killing a chief) only once.
		var delta=hp-previous
		if delta>.000001:credit(tag,delta)
		if delta<-.000001:
			record("hurt.other",-delta)
			lost-=delta
		previous=hp

	func hit_player(damage:int,angle:float,cause:int):
		balance("other")
		var prior=hp
		var before=hurt_frame
		var tags={BITE:"bite",CLAW:"claw",FEATHER:"feather",RUSH:"rush",SLAM:"slam"}
		var name=context if context!="" else tags[cause]
		super.hit_player(damage,angle,cause)
		if before==hurt_frame:record("absorbed."+name,1.)
		else:
			if reborn and not last_revive:
				last_revive=true
				lost+=prior
				record("hurt."+name,prior)
				credit("rebirth",hp)
			else:
				lost+=prior-hp
				record("hurt."+name,prior-hp)
			record("hits",1.)
		previous=hp

	func _land(a:GroundAttack):
		var kind="king" if a.owner.kind==KING else "elite" if a.owner.kind==ELITE else "pack"
		context=kind+"_%d_%d"%[a.owner.species,a.shape]
		super._land(a)
		context=""

	func move_player(dt:float,input:Vector2):
		balance("other")
		var prior=ripostes
		var passive=kit.stat.heal*dt
		super.move_player(dt,input)
		if ripostes>prior and kit.stat.leech>0. and hp-previous>passive+.00001:
			var recovered=minf(4.,hp-previous)
			credit("counter",recovered)
			previous+=recovered
		balance("passive")

	func elite_drop(v:Creature):
		balance("elite")
		super.elite_drop(v)

	func rune(id:int,what:String,at:Vector2,delay:float,power_n:float,r:float,big:bool,a:float=.0):
		var obj=super.rune(id,what,at,delay,power_n,r,big,a)
		if what=="lotus":obj.volley_lotus=in_volley and big
		return obj

	func burst_rune(x,dt:float)->bool:
		var done=super.burst_rune(x,dt)
		if x.what=="lotus":balance("volley_lotus" if x.volley_lotus else "single_lotus" if x.big else "normal_lotus")
		return done

	func feedback(dt:float):
		super.feedback(dt)
		balance("duet")

	func begin_section():
		balance("other")
		super.begin_section()
		balance("entry")

	func prize(request:int=-1,refine:bool=false,caption:String=""):
		balance("trial")
		var result=super.prize(request,refine,caption)
		balance("overflow")
		return result

	func trial_tick(dt:float):
		super.trial_tick(dt)
		balance("trial")

	func field_supplies(dt:float):
		super.field_supplies(dt)
		balance("herb")

	func observe():
		balance("other")
		var close=0
		var elites=0
		for v in active:
			if not v.alive or v.kind==KING:continue
			if v.delta<=36.:close+=1
			if v.kind==ELITE:elites+=1
		peak_close=maxi(peak_close,close)
		record("seconds",DT)
		if hp>99.99:record("full_hp",DT)
		if hp<60.:record("under_60",DT)
		if hp<80.:record("under_80",DT)
		if shield>0. or dash>0.:record("protected",DT)
		if in_volley:record("volley",DT)
		if close:record("inside_6",DT)
		if elites:record("has_elite",DT)
		var danger=not warnings.is_empty() or not wild_casts.is_empty() or not missiles.is_empty() or blockade.mode>=0
		if danger:record("threat",DT)
		safe_time=.0 if danger or close or boss else safe_time+DT
		longest=maxf(longest,safe_time)

	func report():
		for zone in rows:
			var data={}
			for tag in rows[zone]:data[tag]=snappedf(rows[zone][tag],.01)
			print("LIFE ",zone," ",JSON.stringify(data))
		var error=absf(100.+gained-lost-hp)
		print("Vitals recovered=",snappedf(gained,.01)," lost=",snappedf(lost,.01)," end=",snappedf(hp,.01)," accounting_error=",snappedf(error,.000001)," peak_close=",peak_close," longest_clear=",snappedf(longest,.01))
		return error<.001

func _initialize():
	var args=OS.get_cmdline_user_args()
	var seed_value=int(args[0]) if args else 4
	var style=args[1] if args.size()>1 else "auto"
	var cap=float(args[2]) if args.size()>2 else 2200.
	var world=Land.new()
	var b=Ledger.new(world,seed_value)
	var pilot=Pilot.new(world,style) if style in ["route","ordinary","guard"] else null
	var driver=Compare.Driver.new(world,style) if not pilot else null
	var frames=0
	while not b.ended and b.time<cap and frames<ceili((cap+8.)*60.):
		if driver:driver.tick(b)
		else:
			pilot.move(b,DT)
			b.freeze=.0
		b.observe()
		frames+=1
	if driver:driver.report(b,seed_value)
	print("Vitals route ",style," seed=",seed_value," win=",b.won," seconds=",snappedf(b.time,.01))
	quit(0 if b.report() and (b.ended or b.time>=cap) else 1)
