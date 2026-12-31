extends SceneTree
## The pilot walks, dodges and explicitly opens stored rewards. All
## progression and incoming damage use normal combat rules.
const Game=preload("res://scripts/game.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const DT=1./60.
func _initialize():call_deferred("run")

func tap(g,code:int):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g.keyboard(e)
	e.pressed=false
	g.keyboard(e)

func run():
	var args=OS.get_cmdline_user_args()
	var id=int(args[0]) if args else 4
	var refine="refine" in args
	var collect="collect" in args
	var mix="mix" in args
	var stationary="stationary" in args
	var reckless="reckless" in args
	var opening="opening" in args
	var cap=120. if opening else 600. if "short" in args else 2100.
	var first_level=-1.
	var shortest=INF
	var last_level=.0
	var early_grade=1
	var first_full=-1.
	var ten=-1
	var interruptions=0
	var defer=opening and "bank" in args
	var next_reward=INF if defer else 30. if opening and "later" in args else .0
	var last_realm=0
	var casual="casual" in args
	var circle="circle" in args
	# Optional counterfactual. Keep the same input policy until the chosen
	# instant, then hold an outward direction for one second of field time.
	var outward_at=INF
	var outward=Vector2.ZERO
	for arg in args:
		if not arg.begins_with("outward="):continue
		var stamp=arg.trim_prefix("outward=")
		if not opening or not circle or not stamp.is_valid_float() or stamp.to_float()<=.0 or stamp.to_float()>119.:
			push_error("outward needs an opening circle and a start time between 0 and 119 s")
			quit(2)
			return
		outward_at=stamp.to_float()
	var spent=0
	var rolled=0
	var lowest=1.
	var next_window=60.
	var prev_kills=0
	var prev_hurt=0
	var vulnerable=.0
	var mob_seconds=.0
	var in_tide=0
	var tide_seconds=.0
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.easy=true
	g.low=false
	g.quiet=true
	g.no_music=true
	g.force_seed=id
	g.tempest="tempest" in args
	tap(g,KEY_SPACE)
	var b=g.battle
	var k=b.kit
	assert(g.tempest==b.tempest)
	# Optional counterfactual for the opening. Use real inventory inputs.
	# No extra drop or free item. Pick the mark only the first time it appears.
	var wanted=-1
	for arg in args:
		if not arg.begins_with("seek="):continue
		var token=arg.trim_prefix("seek=")
		if not token.is_valid_int() or token.to_int()<0 or token.to_int()>=k.BARE or wanted!=-1 or not opening or not collect or refine or defer or mix:
			push_error("Pass one seek=<id> with opening and collect")
			quit(2)
			return
		wanted=token.to_int()
	if wanted>=0:
		var old_rng=k.roll.state
		tap(g,KEY_I)
		assert(g.page=="inventory")
		for j in posmod(k.BARE-wanted,k.BARE):tap(g,KEY_LEFT)
		assert(g.selected==wanted)
		tap(g,KEY_F)
		assert(k.seek_id==wanted and old_rng==k.roll.state and k.picked.is_empty())
		tap(g,KEY_I)
		assert(g.page=="")
		print("MARK ",wanted," held without a roll or new gear ",k.picked.size())
	var pilot=Pilot.new(g.world,"circle" if circle else "trials")
	var opens=0
	var studies=0
	var boons=0
	var avoided=0
	var stops=0
	var next_info=.0
	var min_hp=100.
	for j in 130000:
		if b.ended or b.time>=cap:break
		if k.rank!=last_realm:
			last_realm=k.rank
			print("REALM ",k.realm_title," grade ",k.grade," at ",int(b.time))
		if first_full<.0 and k.picked.size()==k.BARE:first_full=b.time
		if ten<0 and b.time>=599.95:ten=k.picked.size()
		if g.page!="" and g.page!="crossroad":interruptions+=1
		if g.page=="" and b.time>=next_reward and not b.breach_live and (k.boxes or k.pending):
			tap(g,KEY_B if k.boxes else KEY_H)
			next_reward=b.time+4.2
			assert(g.page in ["upgrade","treasure"])
		if b.time>=next_window:
			var hurt=b.hurt_sum.reduce(func(a,n):return a+n,0)
			print("CURVE ",int(next_window)," ",b.kills-prev_kills," ",hurt-prev_hurt," ",snappedf(lowest,.001)," ",k.picked.size()," ",k.level.count(k.MAX_TIER)," ",snappedf(vulnerable,.01)," ",snappedf(mob_seconds/60.,.01))
			prev_kills=b.kills
			prev_hurt=hurt
			next_window+=60.
			lowest=1.
			vulnerable=.0
			mob_seconds=.0
		if b.time>=next_info:
			print("STEP ",int(b.time)," C",b.chapter+1," HP ",b.hp," items ",k.picked.size()," boxes ",opens," studies ",studies," kills ",b.kills," follow ",b.pursuits," returned ",b.terrain_hits)
			next_info+=120.
		if g.page!="":
			var desired=0
			match g.page:
				"crossroad":
					desired=[1,0,1,2,1][k.gate]
					boons+=1
				"upgrade":
					studies+=1
					var effects=["heal","guard","power","area","stride","rate","extra","duel","sweep","roam","step","counter","edge","chase"]
					if circle:effects.erase("heal")
					var best=100
					for q in k.insight.size():
						var at=effects.find(b.Gear.INSIGHTS[k.insight[q]][2])
						if at>=0 and at<best:
							desired=q
							best=at
				"treasure":
					opens+=1
					if collect:
						for jx in k.reserve.size():
							if not k.level[k.reserve[jx]]:
								desired=jx
								break
					if wanted>=0 and not k.level[wanted] and wanted in k.reserve:
						desired=k.reserve.find(wanted)
						print("FOUND ",wanted," at ",snappedf(b.time,.01)," box ",opens)
					if mix:
						var best_value=-100
						for ix in k.reserve.size():
							var candidate=k.reserve[ix]
							var additions=k.Links.gains(k,candidate)
							var score=12 if candidate in k.Links.STARTERS and not k.level[candidate] else 0
							score+=additions.size()*45+2*k.links(candidate)
							if score>best_value:
								best_value=score
								desired=ix
					if refine and k.picked:
						var can=k.ready_to_refine()
						var which=-1
						var priority=-1
						for ix in k.reserve.size():
							var option=k.reserve[ix]
							var score=k.level[option]*10+k.links(option)*2
							if k.picked.size()<4 and not k.level[option]:score+=64
							if score>priority:
								priority=score
								which=ix
						if can and (priority<10 or opens%4==0 or k.level[k.highlighted]<k.MAX_TIER and k.links(k.highlighted)==3):
							tap(g,KEY_F)
							assert(g.forging and g.page=="inventory")
							tap(g,KEY_ENTER)
							assert(g.page=="")
							spent+=1
							continue
						if priority<10 and k.can_refresh():
							tap(g,KEY_R)
							rolled+=1
							which=0
							for ix in k.reserve.size():
								if k.level[k.reserve[ix]]>k.level[k.reserve[which]]:which=ix
						desired=which
				_:
					push_error("unexpected page "+g.page)
					quit(1)
					return
			g.delay=.0
			for n in desired:tap(g,KEY_RIGHT)
			tap(g,KEY_SPACE)
			assert(g.page=="")
			continue
		if b.freeze>0.:
			stops+=ceili(60.*b.freeze)
			b.freeze=.0
		if pilot.last.distance_squared_to(b.p)<.00042:pilot.stalled+=1
		else:pilot.stalled=0
		pilot.last=b.p
		var v=Vector2.ZERO if stationary else pilot.roam(b)
		if mix and b.tide.waiting>0. and b.trial<0:v=pilot.track(b,b.tide.seal)
		if b.time>=outward_at and b.time<outward_at+1.:
			if outward==Vector2.ZERO:
				outward=b.p.normalized() if b.p!=Vector2.ZERO else Vector2.RIGHT
				print("OUTWARD ",snappedf(b.time,.01)," hp ",b.hp," pos ",b.p," kills ",b.kills," rng ",b.rng.state," items ",k.picked)
			v=outward
		g.held=1
		g.anchor=Vector2(169.,717.)
		g.cursor=g.anchor+v*Vector2(77.,-77.)
		if not stationary and not reckless and b.dash_cd<=.0 and b.imminent() and (not casual or j%19==0):
			tap(g,KEY_SPACE)
			avoided+=1
		var pre_tide=b.tide.active>0.
		var before_kills=b.kills
		g.advance(DT,g.dir())
		if pre_tide or b.tide.active>0.:
			tide_seconds+=DT
			in_tide+=b.kills-before_kills
		if b.time<=120.+DT and k.grade>early_grade:
			if first_level<.0:first_level=b.time
			shortest=minf(shortest,.0 if k.grade>early_grade+1 else b.time-last_level)
			last_level=b.time
			early_grade=k.grade
		min_hp=minf(min_hp,b.hp)
		lowest=minf(lowest,b.hp/b.max_hp)
		mob_seconds+=DT*b.mobs.size()
		if b.shield<=.0 and b.dash<=.0:vulnerable+=DT
		if not b.p.is_finite() or b.world.block(b.p):
			push_error("wall at "+str(b.p))
			quit(1)
			return
	var spells=b.bursts.slice(0,k.BARE)
	var cast=spells.filter(func(q):return q>0).size()
	print("EASY ",id," won ",b.won," seconds ",snappedf(b.time,.01)," stops ",snappedf(stops*DT,.01)," HP min ",min_hp," choices ",[opens,studies,boons]," kills ",b.kills," dash ",avoided," return ",b.terrain_hits," pursuits ",b.pursuits," breaks ",b.break_by," contact ",b.got_hit," group ",b.pair_casts," items ",k.picked.size()," ultimates ",cast," trials ",b.optional,"/",b.attempted)
	print("TEMPEST ",b.tempest," paired ",b.tempest_plan.paired," echoes ",b.tempest_plan.echoed," omens ",b.tempest_plan.omens)
	print("HUNTS ",b.patrol.count," wins ",b.patrol.wins," elapsed ",b.patrol.durations," seen ",b.first_seen," hits ",b.got_hit," steps ",avoided)
	print("GROW ",k.grade," HP ",b.hp," / ",b.max_hp," waves ",b.segment_times," bosses ",b.king_times," heals ",b.foraged," of ",b.mushrooms," guards ",b.blocks," damage ",b.hurt_sum," refined ",spent," rolled ",rolled," tiers ",[k.level.count(1),k.level.count(2),k.level.count(3),k.level.count(4),k.level.count(5)]," ridge skipped ",b.ridge.wins==0," landmarks ",k.visits.size())
	print("HUNT ",[b.pack.launched,b.pack.warned,b.pack.sent,b.pack.counters,b.pack.cuts]," skills ",k.learned," tier ",k.level)
	print("RESULT grade ",k.grade," ten ",ten," full ",snappedf(first_full,.01)," forced pickups ",interruptions," rank ",k.rank," attacks ",b.exposure," wards ",b.blocks," actual ",b.hurt_sum," lotus ",snappedf(b.lotus_health,.1))
	print("FUSION ",JSON.stringify({"counts":b.weave.uses,"direct":b.weave.damage,"ice_contacts":b.weave.frozen,"cleared_feathers":b.weave.silenced,"peak_traces":b.weave.peak,"tide_offers":b.tide.offered,"tides":b.tide.taken,"perfect_tides":b.tide.answered,"tide_kills":b.tide.kills,"during_tides":in_tide,"tide_seconds":snappedf(tide_seconds,.01),"tide_damage":b.tide.damage,"gold":k.gold_count,"fifth_tier":k.level.count(k.MAX_TIER),"total_out":b.total_damage.reduce(func(a,n):return a+n,0)}))
	print("OPENING seed ",id," grade ",early_grade," first ",snappedf(first_level,.01)," min ",snappedf(shortest,.01)," forced ",interruptions)
	if stationary or reckless or cap<1000.:
		print("PROBE ",id," seconds ",snappedf(b.time,.1)," hp ",b.hp," items ",k.picked.size()," kills ",b.kills)
		g.sounds.retire()
		g.queue_free()
		await process_frame
		var rushed=opening and (first_level<4. or shortest<3. or early_grade>15 or early_grade<5 or b.time<119.99)
		if defer:
			print("STORED chests ",k.boxes," studies ",k.pending," drafts ",[k.reserve.size(),k.insight.size()])
			rushed=rushed or k.boxes<1 or k.pending<1 or opens>0 or studies>0 or not k.reserve.is_empty() or not k.insight.is_empty()
		quit(int(interruptions>0 or rushed))
		return
	var coverage=ten>0 and ten<30 and interruptions==0 and (first_full<0. or first_full>1100.) and cast>=k.picked.size()-1
	if refine:coverage=coverage and k.level.count(k.MAX_TIER)>=3 and spent>0
	var newcomers=0
	for creature in range(b.Incursion.FIRST,b.Incursion.LAST+1):
		if creature in b.studied_mobs:newcomers+=1
	print("DEMONS ",newcomers," new, roster ",b.first_seen.size()," complete ",b.patrol.count)
	coverage=coverage and newcomers==24 and b.patrol.count==6
	if b.tempest:coverage=coverage and b.tempest_plan.paired>0 and b.tempest_plan.echoed>0 and b.tempest_plan.omens>0
	var success=b.won and b.victories==6 and boons==5 and coverage and (circle or b.terrain_hits>0) and b.pair_casts>0 and b.ridge.wins==0 and (b.pursuits>0 or casual)
	g.sounds.retire()
	g.queue_free()
	await process_frame
	if success:print("PASS simple campaign")
	quit(0 if success else 1)
