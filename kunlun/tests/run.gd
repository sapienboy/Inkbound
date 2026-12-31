extends SceneTree
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Pilot=preload("res://tests/pilgrim.gd")
var world=Land.new()
func _initialize():
	var options=OS.get_cmdline_user_args()
	var failed=0
	for id in ([4,9,1,2,5,23] if "--all" in options else [int(options[0]) if options else 4]):
		var b=Battle.new(world,id)
		var k=b.kit
		var nav=Pilot.new(world,"trials")
		var started=Time.get_ticks_usec()
		var minhp=100.
		var cap=0
		var first=-1.
		var full=-1.
		var freeze_frames=0
		var sec=0
		var observed=0
		var arrivals={}
		var local_only=true
		var furthest=.0
		var before=-1.
		for i in 129600:
			if b.ended:break
			nav.move(b,1./60.)
			furthest=maxf(furthest,maxf(absf(b.p.x),absf(b.p.y)))
			# Keep an encounter timeline without changing the director or
			# reading the pilot's future route. IDs 1–36 keep their old order.
			while observed<b.first_seen.size():
				var monster=b.first_seen[observed]
				observed+=1
				if monster<b.Incursion.FIRST:continue
				var district=floori((monster-b.Incursion.FIRST)/2.) if monster<b.Incursion.CAPTAIN else (monster-b.Incursion.CAPTAIN)%6
				local_only=local_only and b.chapter==district
				arrivals[monster]=[b.chapter,snappedf(b.time,.01)]
			if b.freeze>0.:
				freeze_frames+=ceili(b.freeze*60.)
				b.freeze=0.
			minhp=minf(minhp,b.hp)
			cap=maxi(cap,b.mobs.size())
			if b.boss and before<b.origin_time:before=b.time
			if first<0. and k.picked:first=b.time
			if full<0. and k.picked.size()==k.BARE:full=b.time
			if b.time>sec or k.gate>=0 or b.ended:
				print("t %.1f act %d lv %d K %d furor %d items %d hp %.1f mobs %d hits "%[b.time,b.chapter,k.grade,b.kills,b.furor,k.picked.size(),b.hp,b.mobs.size()],b.got_hit," Q ",b.attacks," boss ",b.boss.hp if b.boss else 0," at ",snapped(before,.1)," trial ",b.trial," ",b.completed," path ",b.paths.size()," cpu ",(Time.get_ticks_usec()-started)/1000)
				sec=snapped(b.time,30.)+30.
			if world.block(b.p,.342) or not b.p.is_finite():
				print("FAIL inside ",b.p)
				quit(1)
				return
		print("Seed ",id," items ",k.picked," lv ",k.level," skills ",k.learned," ended ",b.won," sites ",k.visits," route ",nav.nav.reached," t ",snapped(b.time,.1)," hp ",snapped(b.hp,.1)," minHP ",snapped(minhp,.1)," hits ",b.got_hit," K ",b.kills," cap ",cap," first ",snapped(first,.1)," full ",snapped(full,.1)," ults ",b.bursts," freeze=",freeze_frames," cpu_ms ",(Time.get_ticks_usec()-started)/1000)
		print("Damage ",b.total_damage," kills ",b.downed_by," casts ",b.counts," ref ",b.reflected)
		print("ENCOUNTERS ",id," max_axis ",snappedf(furthest,.01)," patrols ",b.patrol.count," kills ",b.patrol.wins," left ",b.patrol.expired," entries ",JSON.stringify(arrivals))
		var all_seen=local_only and arrivals.size()==24 and b.patrol.count==6 and b.patrol.wins+b.patrol.expired==6
		if not b.won or k.visits.size()!=7 or not b.ended or b.victories!=6 or not all_seen:
			print("FAIL position ",b.p," target ",nav.nav.target_index," waypoints ",nav.nav.points.size())
			failed+=1
	print("PASS full runs" if failed==0 else "unfinished runs %d"%failed)
	quit(failed)
