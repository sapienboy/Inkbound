extends SceneTree
## Play a complete seeded run to prepare cuts at the real gates. The movie
## driver restores ordinary checkpoint data. Never use a player's profile.
const Pilot=preload("res://tests/pilgrim.gd")
const Gate=preload("res://scripts/waystone.gd")
const Field=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const OUT="res://../review/film/"
# Use ordinary searches to plan the five demonstration gates. Even when
# the selected relic drops early the draft still costs a normal box.
class Showcase extends "res://tests/pilgrim.gd":
	const ITEMS=[11,0,15,12,43,50]
	func choose(b):
		var k=b.kit
		# Gate snapshots belong to the recorder, never to the fallback pilot.
		if k.gate>=0 or b.ended:return
		if b.chapter<ITEMS.size():
			var wanted=ITEMS[b.chapter]
			if not k.level[wanted]:
				if k.seek_id<0:k.seek(wanted,b.chapter)
				if k.boxes and b.ultimate<=0. and k.draw_items() and wanted in k.reserve:
					var chosen=b.claim(k.reserve.find(wanted))
					assert(chosen==wanted)
					loot_count+=1
					busy+=3.
		super.choose(b)

func _initialize():
	var world=Field.new()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var pilot=Showcase.new(world,"trials")
	var b=Battle.new(world,4)
	var low=100.
	var counter=0
	var full=.0
	var dt=1./60.
	var peak=0
	var taps=0
	var prev_time=.0
	for i in 119000:
		if b.ended:break
		# Pursuit can finish the guardian on input, before the next tick.
		# Save that gate before the pilot makes any choices for the next map.
		if b.kit.gate<0:
			if b.pursuit_ready:
				b.pursue()
			elif b.breach_live and b.energy>=b.kit.cost and b.ultimate<=0. and b.breach_window<.904:
				b.burst(true)
			if b.ended:break
			if b.kit.gate>=0:print("Gate on input ",b.kit.gate+1)
		if b.kit.gate>=0:
			assert(b.chapter==taps and b.kit.gate==taps)
			print("Cut ",b.chapter+1," ",snappedf(b.time,.1),"s  HP min ",low," strikes ",b.kills," chain ",b.max_chain," loot ",b.kit.picked.size()," peak mobs ",peak)
			var entered=b.boon([1,0,1,2,1][b.kit.gate])
			assert(entered)
			pilot.busy+=5.
			var path=ProjectSettings.globalize_path(OUT+"cut%d.sav"%b.chapter)
			var state=Gate.snapshot(b)
			assert(not state.is_empty())
			var saved=Gate.write_file(path,state)
			assert(saved)
			var test=Gate.restore(world,Gate.read_file(path))
			assert(test!=null and test.chapter==taps+1 and b.kills==test.kills and b.kit.picked==test.kit.picked)
			taps+=1
			low=100.
		pilot.move(b,dt)
		if b.freeze>0.:
			counter+=ceili(b.freeze*60.)
			b.freeze=.0
		if b.time>prev_time+60.:
			print("run ",int(b.time)," C",b.chapter+1," hp ",b.hp," items ",b.kit.picked.size()," kills ",b.kills)
			prev_time=b.time
		low=minf(low,b.hp)
		peak=maxi(peak,b.mobs.size())
		if b.kit.picked.size()==b.BARE and full==.0:full=b.time
	print("Cut end ",b.won," time ",b.time," menu ",pilot.busy," stop ",counter*dt," full ",full," peak ",peak," chain ",b.max_chain," kills ",b.kills," bosses ",b.king_times," optional ",b.optional," / ",b.attempted," HP ",b.hp," min ",low," breaks ",b.break_by," seen ",b.first_seen.size())
	assert(taps==5 and b.won)
	print("PASS five earned gates")
	quit()
