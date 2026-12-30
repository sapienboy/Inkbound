extends SceneTree
## Short matched stress fixtures. Same supplied six-chapter kit, level and paths,
## directly before a dense formation and a king. Never infer run length from these.
## -- 4 5  runs seed 4, chapter index 5. Index -1 is the formation test.
## passive = no buttons or movement. idle = standing with full-Qi volleys.
## auto / hold use the same moving target as duel_compare. pounce adds Space
## after a successful E. field adds the dash and terrain interaction.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Compare=preload("res://tests/duel_compare.gd")
const DT=1./60.
const LOADOUT=[34,10,5,11,3,12,19,24,13,2,28,0,33,41,22,37,20,26,4,7,15,30,38,16,31,39,36,29,6,9,40,25,27,17,35,18,1,21,32,23,8,14]
const INSIGHTS=[3,16,7,10,11,13,4,18,3,2,27,4,14,23,1,24,2,6,0,9,12]
const BOONS=[1,6,4,11,13]
const POLICIES=["passive","idle","auto","hold","field","pounce"]
var world=Land.new()
var failures=[]
func make_battle(seed_value:int,phase:int):
	return configure(Battle.new(world,seed_value),phase)

static func configure(b,phase:int):
	b.time=1516.
	b.chapter=phase if phase>=0 else 5
	b.begin_section()
	b.event_seen=true
	b.loot_index=110
	b.shield=.0
	b.clearing=.0
	var k=b.kit
	for id in LOADOUT:
		for j in 3:k.learn_item(id)
	for i in range(1,8):k.reach(i,false)
	for id in INSIGHTS:
		k.insight=[id]
		k.pending=1
		k.choose(0)
	k.boons=BOONS.duplicate()
	while k.grade<92:k.add_xp(k.need,.0)
	# This benchmark supplies a fixed list of insights, including boss-time levels.
	k.pending=0
	k.need=10000000
	k.lead(27)
	assert(k.taken==126 and k.grade==92 and k.rank==k.rank_at(92) and k.pending==0)
	return b

func battle(seed_value:int,policy:String,phase:int):
	var b=make_battle(seed_value,phase)
	var driver=Compare.Driver.new(world,"field" if policy=="field" else "hold" if policy in ["hold","pounce"] else "auto")
	driver.use_followup=policy in ["pounce","field"]
	var t0=b.time
	var lord=phase>=0
	if lord:
		b.origin_time=b.time-b.Road.duration(phase)
		b.kit.boss_at=b.time
		b.spawn_lord()
		b.loot_index=110
	else:
		b.origin_time=b.time-b.Road.duration(5)+58.
		b.kit.boss_at=b.time+58.
	var duration=82. if lord else 56.
	var presence=0
	var empty=0
	var ranged=0
	var pressure=0
	var full_on=0
	var min_hp=100.
	var old_hp=b.hp
	var hp_returned=.0
	var ward_lost=0
	var before=b.kills
	var start_rng=b.rng.state
	var pounces=0
	var ready_stagger=0
	var qi_stagger=0
	var manual_stagger=0
	var shield_frames=0
	var close_frames=0
	var threat_free=0
	var longest_safe=0
	while b.time-t0<duration and not b.ended and b.kit.gate<0:
		if policy in ["passive","idle"]:
			if policy=="idle" and b.energy>=100. and b.ultimate<=.0:b.burst()
			b.tick(DT,Vector2.ZERO)
		else:
			if policy=="pounce" and not b.has_method("pursue") and b.staggered and b.ultimate<=.0 and b.energy>=100.:
				if b.burst():pounces+=1
			driver.tick(b)
		if b.freeze>.0:b.freeze=.0
		min_hp=minf(min_hp,b.hp)
		if b.hp>old_hp:hp_returned+=b.hp-old_hp
		old_hp=b.hp
		var near=0
		var aiming=0
		for v in b.active:
			if not v.alive:continue
			if v.kind==b.KING:continue
			if v.delta<36.:near+=1
			if v.delta<144. and v.winding>.0:aiming+=1
		if near:presence+=1
		if not b.active:empty+=1
		if aiming:ranged+=1
		if b.warnings or b.wild_casts or b.missiles:pressure+=1
		if b.ultimate>0.:full_on+=1
		if b.shield>0. or b.dash>0.:shield_frames+=1
		if b.boss and b.boss.alive and b.boss.delta<16.:close_frames+=1
		if not near and not b.warnings and not b.wild_casts and not b.missiles:
			threat_free+=1
			longest_safe=maxi(longest_safe,threat_free)
		else:threat_free=0
		if b.staggered and (b.get("break_mode")==1 if b.get("break_mode")!=null else b.break_by[1]>0):
			manual_stagger+=1
			if b.ultimate<=.0:ready_stagger+=1
			if b.energy>=100.:qi_stagger+=1
		if b.boss and b.boss.ward>0. and b.ultimate>0.:ward_lost+=1
		if b.ended or b.kit.gate>=0:break
		if b.time-t0>=duration or b.kit.pending:break
	var dt=b.time-t0
	var steps=maxf(1.,dt/DT)
	var cut=b.break_by
	var attack_windows=b.openings
	var cond="king%d"%(phase+1) if lord else "formation"
	var lost_hp=0
	for amount in b.hurt_sum:lost_hp+=amount
	var hp=0 if not b.boss else maxi(0,b.boss.hp)
	print("PRESS ",seed_value," ",cond," ",policy," sec=%.2f hp_min=%.1f lost=%d heal=%.1f hits=%d windows=%d"%( [dt,min_hp,lost_hp,hp_returned,b.hurt_frame,attack_windows] )," break=",cut," e=",driver.aimed," h=",hp," killed=",b.kills-before," active_pct=%.1f near_pct=%.1f aiming_pct=%.1f hazard_pct=%.1f free_pct=%.1f immune_ult_s=%.2f"%[full_on*100./steps,presence*100./steps,ranged*100./steps,pressure*100./steps,empty*100./steps,ward_lost*DT]," field=",driver.typed," hit=",driver.contacts," exposed_s=",snappedf((steps-shield_frames)*DT,.01)," close_king_s=",snappedf(close_frames*DT,.01)," quiet_s=",snappedf(longest_safe*DT,.01)," pounces=",pounces+driver.followups," stagger_total/unlocked/qi=",[manual_stagger,ready_stagger,qi_stagger]," rng=",start_rng)
	if dt<1. or not b.p.is_finite() or not lord and dt<duration and not b.dead:
		failures.append(cond+" "+policy)
	if driver.followups>b.break_by[0]+b.break_by[1]:failures.append("repeated pursuit")
	return start_rng

func _initialize():
	var args=OS.get_cmdline_user_args()
	var seed_value=int(args[0]) if args else 4
	var phases=[int(args[1])] if args.size()>1 else [-1,3,4,5]
	if phases[0]<-1 or phases[0]>5:
		quit(2)
		return
	for phase in phases:
		var rng_seed=0
		for policy in POLICIES:
			if phase<0 and policy in ["hold","pounce"]:continue
			var value=battle(seed_value,policy,phase)
			if not rng_seed:rng_seed=value
			elif rng_seed!=value:failures.append("unmatched stream")
	print("Pressure errors ",failures)
	quit(0 if failures.is_empty() else 1)
