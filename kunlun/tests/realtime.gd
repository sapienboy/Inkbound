extends SceneTree
## Real-time scripted endurance test. Godot clocks, menus, audio and rendering
## stay enabled. Never write a user's save. The dwell times below are scripted.
const Pilot=preload("res://tests/pilgrim.gd")
class SandboxGame:
	extends "res://scripts/game.gd"
	func save():pass
	func keep():
		if not battle or battle.chapter<1:return
		battle.transit=false
		var data=Waystone.snapshot(battle)
		if data.is_empty():return
		milestone=data
		data["first"]=true
		data["clock"]=playtime
	func forget():milestone.clear()
	func _notification(_what:int):pass

var g
var pilot
var since=0.
var age=.0
var last_page=""
var report_at=0
var print_at=0.
var press_at=.0
var answer_at=.0
var last_gap=-1
var wants=0
var clicks=0
var pauses=0.
var pending=""
var captured={}
var start=0.
var time_log=[]
var last_time=0.
var debug_end=2720.
var frame=0
var seed_id=4
var out=ProjectSettings.globalize_path("res://../review/pilgrimage/")
func _initialize():call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args()
	if args:seed_id=int(args[0])
	if args.size()>=2:debug_end=float(args[1])
	var width=int(args[2]) if args.size()>=3 else 1600
	if seed_id!=4:out=ProjectSettings.globalize_path("res://../review/pilgrimage-%d/"%seed_id)
	root.size=Vector2i(width,roundi(width*.5625))
	DirAccess.make_dir_recursive_absolute(out)
	g=SandboxGame.new()
	g.automated=true
	root.add_child(g)
	g.resize()
	g.easy=false
	g.low=false
	g.quiet=false
	g.no_music=false
	g.library.clear()
	g.milestone.clear()
	g.force_seed=seed_id
	g.action("enter")
	# Keep the normal game physics, process and UI path. No time scale changes.
	g.automated=false
	pilot=Pilot.new(g.world,"trials")
	start=Time.get_ticks_usec()*.000001
	last_time=start
	physics_frame.connect(step)
	RenderingServer.frame_post_draw.connect(drawn)

func drawn():
	var now=Time.get_ticks_usec()*.000001
	if frame>8 and not pending:time_log.append((now-last_time)*1000.)
	last_time=now
	frame+=1
	if pending:
		var image=root.get_texture().get_image()
		image.save_png(out+pending+".png")
		captured[pending]=true
		pending=""
		last_time=Time.get_ticks_usec()*.000001

func mark(key:String):
	if not pending and not captured.has(key):pending=key

func report(b,finish=false):
	var dt=Time.get_ticks_usec()*.000001-start
	var span=time_log.duplicate()
	span.sort()
	var p95=span[floori(span.size()*.95)] if span else .0
	print("OBS %.2f sim %.2f wait %.2f render %d p95 %.1f C%d HP%.1f items%d kills%d visits%d tr%d/%d charge%.1f voice%d"%[dt,b.time,pauses,frame,p95,b.chapter+1,b.hp,b.kit.picked.size(),b.kills,b.kit.visits.size(),b.optional,b.attempted,b.energy,g.sounds.rendered])
	time_log.clear()
	if finish:
		print("END realtime seed ",seed_id," won ",b.won," dead ",b.dead," seconds ",dt," sim ",b.time," menu ",pauses," choices ",clicks," pursues ",b.pursuits," uses ",b.terrain_hits," held ",b.break_by," seen ",b.first_seen," minions ",b.kills," powers ",b.bursts," bosses ",b.king_times, " trials ",b.completed," side ",b.itineraries," scenes ",captured.keys().size())
		physics_frame.disconnect(step)
		RenderingServer.frame_post_draw.disconnect(drawn)
		wind_down(0 if b.won or b.time>=debug_end else 1)

func wind_down(status:int):
	g.automated=true
	g.sounds.retire()
	await create_timer(.15,true,false,true).timeout
	g.queue_free()
	await process_frame
	quit(status)

func step():
	var b=g.battle
	if not b:
		print("Missing battle")
		quit(1)
		return
	var k=b.kit
	var dt=1./60.
	var page=g.page
	if page!=last_page:
		age=.0
		last_page=page
	age+=dt
	if b.time>=print_at:
		print_at+=60.
		report(b)
	if b.time>=debug_end or page=="ending" and age>=1.2:
		report(b,true)
		return
	if page!="":
		pauses+=dt
		if age>.21:mark(page+str(b.chapter))
		if age<(.7 if page=="pause" else 5. if page=="crossroad" else 3.):return
		match page:
			"pause":g.action("close")
			"crossroad":
				clicks+=1
				g.action("boon",[1,0,1,2,1][k.gate])
			"upgrade":
				var levels=["heal","guard","power","area","stride","rate","extra","duel","sweep","roam","step","counter","edge","chase"]
				var best=9999
				var id=0
				for j in k.insight.size():
					var ix=levels.find(b.Gear.INSIGHTS[k.insight[j]][2])
					if ix>=0 and ix<best:
						id=j
						best=ix
				clicks+=1
				g.action("study",id)
			"treasure":
				clicks+=1
				g.action("take",0)
		return
	if b.ended:return
	if k.pending and b.ultimate<=.0 and not b.boss:
		g.action("insight")
		return
	if k.boxes>0 and b.ultimate<=0. and not b.boss:
		g.action("box")
		return
	if b.freeze>0.:return
	if b.time>.71:mark("intro"+str(b.chapter))
	if b.trial>=0 and b.trial_age>1.347:mark("trial"+str(b.trial))
	if b.blockade.mode>=0 and b.blockade.wait<1.21:mark("zone"+str(b.blockade.mode))
	if b.boss and b.boss.alive:
		if b.time-b.boss_began>.62:mark("lord"+str(b.act_index))
		if b.boss_enraged and b.boss.ward<=.03:mark("rage"+str(b.act_index))
	if b.ultimate>0. and b.ultimate<1.03 and b.ultimate>.736:mark("cast"+str(b.ultimate_id))
	if b.time>pilot.focus_timer and not b.boss and k.picked.size()>2:
		g.action("next",1)
		pilot.focus_timer=b.time+23.
	if pilot.last.distance_squared_to(b.p)<.00042:pilot.stalled+=1
	else:pilot.stalled=0
	pilot.last=b.p
	var movement=pilot.roam(b)
	var detour=b.byway
	if b.trial<0 and not b.boss and (detour.enterable(b) or detour.active):
		var which=0 if b.chapter%2==1 else 1
		var target=detour.spots[which]
		if detour.active:
			mark("detour"+str(b.chapter))
			if which==0 and not detour.proof and b.dash_cd<=0. and b.terrain_cut.cool<=0. and b.terrain_cut.ready==0:
				movement=Vector2.from_angle(.61+b.chapter*.736)
				b.step(movement)
			else:movement=pilot.track(b,target) if target.distance_to(b.p)>1.61 else Vector2.ZERO
		else:movement=pilot.track(b,target) if target.distance_to(b.p)>1.05 else Vector2.ZERO
	if b.trial==10:
		movement=Vector2.ZERO if b.trial_cast<.5 else movement
	g.held=11
	g.anchor=Vector2(136.,720.)
	g.cursor=g.anchor+movement*Vector2(77.,-77.)
	if b.pursuit_ready:
		mark("pursue"+str(b.chapter))
		if b.time>answer_at:
			g.action("burst")
			answer_at=b.time+.2
	elif b.breach_live:
		if b.openings!=last_gap:
			last_gap=b.openings
			press_at=b.time+.21
			answer_at=b.time+.49
		if b.time>=press_at and b.ultimate<=0. and b.energy>=k.cost:
			g.action("single")
			press_at=b.time+1.2
	elif b.energy>=100. and b.ultimate<=0. and not b.boss and b.remaining>9.:g.action("burst")
	elif b.terrain_cut.ready and b.terrain_cut.ready_for<1.97 and not b.boss:g.action("single")
	if b.dash_cd<=0. and b.imminent() and (b.trial!=10 or b.trial_imminent()):g.action("dash")
	if not detour.active and not detour.available(b) and b.dash_cd<=0. and b.terrain_cut.cool<=0. and not b.boss and b.trial<0 and b.terrain_cut.type_of(b.chapter,b.terrain_cut.under)>0 and b.time>12.:g.action("dash")
