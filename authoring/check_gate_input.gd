extends SceneTree
# Controlled last hit, isolated I/O. Use a real pursuit and the normal gate UI.
const Game=preload("res://scripts/game.gd")
const Gate=preload("res://scripts/waystone.gd")
func _initialize():call_deferred("start")
func start():
	# Run only from check_package.py, which provisions a fresh user directory.
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or args[0]!=ProjectSettings.get_setting("application/config/version") or not args[1].is_absolute_path() or not DirAccess.dir_exists_absolute(args[1]):
		quit(2)
		return
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.quiet=true
	g.no_music=true
	for assisted in [false,true]:
		g.easy=assisted
		g.begin(4)
		var kept=0
		for i in range(5):
			var b=g.battle
			var k=b.kit
			assert(b.chapter==i and k.gate<0)
			if i==0:
				var marked=k.seek(48,i)
				assert(marked)
			b.time+=24.
			b.spawn_lord()
			b.time+=2.
			b.boss_enraged=true
			b.boss.hp=1.
			b.boss.ward=.0
			b.breach_phase=true
			b.breach_until=b.time+.45
			b.turn_attack(0)
			assert(b.pursuit_ready)
			var wins=b.victories
			var after=k.boxes+1
			var stamp=b.time
			var n=k.boons.size()
			g.action("burst")
			assert(b.victories==wins+1 and k.gate==i and k.boons.size()==n)
			assert(k.boxes==after)
			g.advance(1./60.,Vector2.ZERO)
			assert(g.page=="crossroad" and b.time==stamp and k.gate==i)
			g.delay=.0
			g.action("boon",[1,0,1,2,1][i])
			assert(g.page=="" and k.boons.size()==n+1 and k.gate<0)
			assert(not g.milestone.is_empty())
			var name=args[1].path_join("replay-%d-gate-%d.sav"%[int(assisted),i+1])
			assert(not FileAccess.file_exists(name))
			var saved=Gate.write_file(name,g.milestone.duplicate(true))
			assert(saved)
			var loaded=Gate.read_file(name)
			g.milestone=loaded
			var resumed=g.resume()
			assert(resumed)
			assert(g.battle.chapter==i+1 and g.battle.victories==i+1 and g.battle.kit.boons.size()==n+1)
			assert(g.battle.kit.boxes==after and g.battle.kit.seek_id==48 and g.battle.kit.seek_left==2)
			kept+=1
			print("SLOT ",i+1," quick ",assisted," pending ",after," hp ",g.battle.hp)
		assert(kept==5)
	print("PASS 10 input kills, 10 gate confirmations, 10 reloads")
	g.queue_free()
	quit()
