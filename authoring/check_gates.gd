extends SceneTree
## Simulate a last-hit input against the actual packaged battle and save code.
## Run independently of rendering. Chrome checks the live Web rig.
const Battle=preload("res://scripts/combat.gd")
const Gate=preload("res://scripts/waystone.gd")
const Land=preload("res://scripts/valley.gd")

func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0]!=ProjectSettings.get_setting("application/config/version"):
		quit(2)
		return
	if not args[1].is_absolute_path() or not DirAccess.dir_exists_absolute(args[1]):
		quit(2)
		return
	var world=Land.new()
	for hard in [false,true]:
		var b=Battle.new(world,4)
		b.tempest=hard
		var marked=b.kit.seek(48,0)
		assert(marked)
		for chapter in range(5):
			assert(b.chapter==chapter and b.kit.gate<0)
			# Controlled phase and HP, no automatic boon or forced transition.
			b.time+=24.
			b.spawn_lord()
			b.time+=2.
			b.boss_enraged=true
			b.boss.hp=1.
			b.boss.ward=.0
			b.breach_phase=true
			b.breach_until=b.time+.45
			b.turn_attack(0)
			var clock=b.time
			var hit=b.pursue()
			assert(hit and b.kit.gate==chapter and b.victories==chapter+1)
			b.tick(1./60.,Vector2.ZERO)
			assert(b.time==clock and b.kit.boons.size()==chapter)
			assert(Gate.snapshot(b).is_empty())
			var accepted=b.boon([1,0,1,2,1][chapter])
			assert(accepted and b.kit.gate<0 and b.chapter==chapter+1)
			var path=args[1].path_join("battle-%d-%d.sav"%[int(hard),chapter])
			assert(not FileAccess.file_exists(path))
			var saved=Gate.write_file(path,Gate.snapshot(b))
			assert(saved)
			b=Gate.restore(world,Gate.read_file(path))
			assert(b and b.tempest==hard and b.chapter==chapter+1 and b.victories==b.chapter)
			assert(b.kit.boons.size()==b.chapter and b.kit.boxes==b.chapter)
			assert(b.kit.seek_id==48 and b.kit.seek_left==2)
	print("PASS 10 pursuit kills, choices, saves and restores")
	quit()
