extends SceneTree
## godot --headless --path kunlun --script res://tests/duel_compare.gd -- 4 hold
## auto = full Qi -> volley. hold = save E for the lord's opening. field = hold
## plus deliberate terrain dashes and E. Shared route, choice, focus and
## trial movement rules. No automatic riposte on incoming telegraphs.
## The reported times exclude reading and menu decisions. Nothing is saved.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const DT=1./60.
const STYLES=["auto","hold","field"]
const SETUP=[27,20,22,18,7,1,21,14,40,2,6,28,30,31,41,9,34,15]
var world=Land.new()

class Driver:
	var pilot
	var mode:String
	var strikes=0
	var cascades=0
	var aimed=0
	var field_taps=0
	var pushed=0
	var delayed=0
	var out_of_qi=0
	var next_check=.0
	var recorded_opening=-1
	var opened_at=-1.
	var invoked=false
	var next_react=.0
	var section=-1
	var use_followup=true
	var followups=0
	var follow_at=-1.
	var field_hits=[0,0,0,0,0,0,0]
	var any_miss=0
	var typed=[0,0,0,0,0,0,0]
	var contacts=[0,0,0,0,0,0,0]
	var whiffs=0
	var records=[]
	var first_max=-1.
	var under_max=100.
	var full_ticks=0
	var full_hurt=0
	var healthy_ticks=0
	var casting_ticks=0
	var endured=0
	var actor_ticks=0
	var frozen=0
	var lowest=100.
	var redirects=0
	var last_redirects=0
	var used_ground=0
	var last_ground=0
	var connected=0
	var last_connected=0
	var hits_start=0
	var current_low=100.
	var stage_time=.0
	var start_defense=[]
	var start_breaks=[]
	var start_kills=0
	var boss_clock=.0
	var setup_delay=[]

	func _init(w,policy:String):
		mode=policy
		pilot=Pilot.new(w,"trials")

	func leader(b):
		for id in SETUP:
			if b.kit.level[id]>0:
				b.kit.lead(id)
				return

	func single(b,opening:bool):
		# Same ordering as game.gd's single action. A terrain strike can still
		# fire while a long volley blocks the ordinary single cast.
		var cast=b.burst(true)
		var used=b.terrain_cut.offer(b)
		if cast:
			strikes+=1
			if opening:
				invoked=true
				aimed+=1
		if used:field_taps+=1

	func seek(b,dir:Vector2):
		# Only visible, reachable landing sites and the actual dash arc.
		# Prefer to pass through enemies, without teleporting or changing terrain.
		var terrain=b.terrain_cut
		if b.time<next_check or b.dash_cd>.0 or b.dash>.0 or terrain.cool>.0 or terrain.pending or terrain.ready:return
		if b.trial>=0 or b.breach_live or b.kit.pending or b.kit.visits.size()<7:return
		next_check=b.time+.231
		var best=-INF
		var heading=Vector2.ZERO
		var base=terrain.type_of(b.chapter,terrain.map.zone_at(b.chapter,b.p))
		for j in [0,1,-1,2,-2,3,-3,4,-4]:
			var arc=dir.rotated(j*.329).normalized()
			if arc==Vector2.ZERO:continue
			var end=b.p+arc*4.2492
			if b.world.cast(b.p,end,.388)<.999:continue
			var kind=terrain.type_of(b.chapter,terrain.map.zone_at(b.chapter,end))
			if not kind and not base:continue
			var weight=-.317*absf(j)
			for unit in b.active:
				if not unit.alive or unit.delta>56.:continue
				var closest=Geometry2D.get_closest_point_to_segment(unit.pos,b.p-arc*1.32,end)
				if closest.distance_squared_to(unit.pos)<pow(1.421+unit.radius,2.):
					weight+=3.65 if unit.kind>=b.ELITE else 1.
			if weight>best:
				best=weight
				heading=arc
		if best>.0 and b.step(heading):
			pushed+=1
			next_react=b.time+.295

	func read_ground(b):
		# The engine resets the per-section counters on transition. Capture
		# their increments before the next boon clears the prior objects.
		used_ground+=maxi(0,b.terrain_cut.combos-last_ground)
		last_ground=b.terrain_cut.combos
		var successes=b.terrain_cut.get("connected")
		if successes!=null:
			connected+=maxi(0,successes-last_connected)
			last_connected=successes
		var streak=b.terrain_cut.get("redirected")
		if streak!=null:
			redirects+=maxi(0,streak-last_redirects)
			last_redirects=streak
		for q in b.terrain_cut.history:
			if q.age>DT+.001 or q.branch!=0:continue
			typed[q.mode]+=1
			records.append({"base":q,"parts":b.terrain_cut.history.duplicate()})
		for i in range(records.size()-1,-1,-1):
			var q=records[i].base
			if q.age<.668 and q in b.terrain_cut.history:continue
			var ids={}
			for part in records[i].parts:
				for id in part.seen:ids[id]=true
			field_hits[q.mode]+=ids.size()
			if ids.is_empty():any_miss+=1
			contacts[q.mode]+=q.seen.size()
			if q.seen.is_empty():whiffs+=1
			records.remove_at(i)

	func tick(b):
		pilot.choose(b)
		if pilot.last.distance_squared_to(b.p)<.00042:pilot.stalled+=1
		else:pilot.stalled=0
		pilot.last=b.p
		if section!=b.chapter:
			section=b.chapter
			last_redirects=0
			last_ground=0
			last_connected=0
			stage_time=b.time
			current_low=b.hp
			start_kills=b.kills
			start_breaks=b.break_by.duplicate()
			start_defense=b.blocks.duplicate()
			hits_start=b.hurt_frame
			boss_clock=.0
			setup_delay=[]
		var dir=pilot.roam(b)
		if b.boss!=null and boss_clock==.0:
			boss_clock=b.time
			leader(b)
		var reserve=mode!="auto" and (b.boss!=null or b.remaining<12.)
		if mode=="field":
			seek(b,dir)
			if b.terrain_cut.ready and b.time>=next_react and (not reserve or b.ultimate>0. or b.energy<b.kit.cost):
				single(b,false)
		if b.breach_live and recorded_opening!=b.openings:
			opened_at=b.time
			recorded_opening=b.openings
			invoked=false
			if b.ultimate>.0:delayed+=1
			if b.energy<b.kit.cost:out_of_qi+=1
		if reserve and b.breach_live and not invoked and b.time>=opened_at+.196 and b.ultimate<=.0 and b.energy>=b.kit.cost:
			single(b,true)
			if invoked:setup_delay.append(snappedf(b.time-opened_at,.01))
		if use_followup and mode!="auto" and b.has_method("pursue") and b.get("pursuit_ready"):
			if follow_at<.0:follow_at=b.time+.196
			elif b.time>=follow_at and b.pursue():followups+=1
		else:follow_at=-1.
		if not reserve and b.energy>=100. and b.ultimate<=.0:
			# During ordinary play Space can answer a breaking dash, too.
			if use_followup and b.has_method("pursue") and b.get("pursuit_ready"):
				if b.pursue():followups+=1
			elif b.burst():cascades+=1
		b.tick(DT,dir)
		if b.freeze>0.:
			frozen+=ceili(b.freeze/DT)
			b.freeze=.0
		if b.terrain_cut.history or records or b.terrain_cut.combos!=last_ground:read_ground(b)
		current_low=minf(current_low,b.hp)
		lowest=minf(lowest,b.hp)
		actor_ticks+=1
		if b.kit.picked.size()==b.BARE and first_max<0.:
			first_max=b.time
			full_hurt=b.hurt_frame
		if first_max>=0.:
			full_ticks+=1
			under_max=minf(under_max,b.hp)
			if b.hp>99.99:healthy_ticks+=1
			if b.ultimate>0.:casting_ticks+=1
			if b.shield>0. or b.dash>0.:endured+=1
		if b.kit.gate>=0 or b.ended:
			var breaks=[]
			var defended=[]
			for i in 3:
				breaks.append(b.break_by[i]-start_breaks[i])
				defended.append(b.blocks[i]-start_defense[i])
			var lord=b.time-boss_clock if boss_clock>.0 else .0
			print("STAGE ",section+1," fight=",snappedf(b.time-stage_time,.01)," king=",snappedf(lord,.01)," hp=",snappedf(b.hp,.1)," low=",snappedf(current_low,.1)," blows=",b.hurt_frame-hits_start," kills=",b.kills-start_kills," lead=",b.kit.highlighted," breaks=",breaks," defended=",defended," E_delays=",setup_delay," area=",typed)

	func report(b,seed_value:int):
		var real=b.time+frozen*DT
		var denom=maxf(1.,full_ticks)
		print("POLICY ",mode," seed=",seed_value," won=",b.won," fight=",snappedf(b.time,.01)," freeze=",snappedf(frozen*DT,.01)," active=",snappedf(real,.01)," min_hp=",snappedf(lowest,.1)," slain=",b.kills," trials=",b.optional,"/",b.attempted," decisions=",pilot.choices,"+",pilot.loot_count)
		print("BREACH windows=",b.openings," via=",b.break_by," deliberate_E=",aimed," locked=",delayed," low_qi=",out_of_qi," single=",strikes," cascade=",cascades," pursue=",followups)
		print("GROUND voluntary_steps=",pushed," taps=",field_taps," used=",used_ground," connected=",connected," casts=",typed," main_targets=",contacts," zero_targets=",whiffs," all_targets=",field_hits," empty=",any_miss," redirected=",redirects," blocked=",b.blockade.hurt,"/",b.blockade.triggered)
		print("HURT hp=",b.hurt_sum," hits=",b.got_hit," defended=",b.blocks," at_all_items=",snappedf(first_max,.1)," full_seconds=",snappedf(full_ticks*DT,.1)," at_full_hp_pct=",snappedf(100.*healthy_ticks/denom,.1)," skill_pct=",snappedf(100.*casting_ticks/denom,.1)," protected_pct=",snappedf(100.*endured/denom,.1)," lowest=",snappedf(under_max,.1)," hits_after=",b.hurt_frame-full_hurt)
		print("EQUIPPED ",b.kit.picked," learned=",b.kit.learned," breakthroughs=",b.kit.boons)

func _initialize():
	var args=OS.get_cmdline_user_args()
	var seed_value=int(args[0]) if args else 4
	var mode=args[1] if args.size()>1 else "auto"
	var limit=float(args[2]) if args.size()>2 else 2200.
	if mode not in STYLES:
		quit(2)
		return
	var b=Battle.new(world,seed_value)
	var driver=Driver.new(world,mode)
	while b.time<limit and not b.ended and driver.actor_ticks<ceili((limit+7.)*60.):
		driver.tick(b)
		if not b.p.is_finite() or world.block(b.p,.341):
			print("Outside ",b.p," ",b.time)
			quit(1)
			return
	driver.report(b,seed_value)
	quit(0 if b.ended or b.time>=limit else 1)
