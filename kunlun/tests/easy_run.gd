extends SceneTree
## Normal rewards and damage. The route helper walks, taps dash and makes
## choices. It never casts, cycles items or opens the inventory itself.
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
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.easy=true
	g.low=false
	g.quiet=true
	g.no_music=true
	g.force_seed=id
	tap(g,KEY_SPACE)
	var b=g.battle
	var k=b.kit
	var pilot=Pilot.new(g.world,"trials")
	var opens=0
	var studies=0
	var boons=0
	var avoided=0
	var stops=0
	var next_info=.0
	var min_hp=100.
	for j in 120000:
		if b.ended:break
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
					var best=100
					for q in k.insight.size():
						var at=effects.find(b.Gear.INSIGHTS[k.insight[q]][2])
						if at>=0 and at<best:
							desired=q
							best=at
				"treasure":opens+=1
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
		var v=pilot.roam(b)
		g.held=1
		g.anchor=Vector2(169.,717.)
		g.cursor=g.anchor+v*Vector2(77.,-77.)
		if b.dash_cd<=.0 and b.imminent():
			tap(g,KEY_SPACE)
			avoided+=1
		g.advance(DT,g.dir())
		min_hp=minf(min_hp,b.hp)
		if not b.p.is_finite() or b.world.block(b.p):
			push_error("wall at "+str(b.p))
			quit(1)
			return
	var spells=b.bursts.slice(0,k.BARE)
	var cast=spells.filter(func(q):return q>0).size()
	print("EASY ",id," won ",b.won," seconds ",snappedf(b.time,.01)," stops ",snappedf(stops*DT,.01)," HP min ",min_hp," choices ",[opens,studies,boons]," kills ",b.kills," dash ",avoided," return ",b.terrain_hits," pursuits ",b.pursuits," breaks ",b.break_by," contact ",b.got_hit," group ",b.pair_casts," items ",k.picked.size()," ultimates ",cast," trials ",b.optional,"/",b.attempted)
	var success=b.won and b.victories==6 and boons==5 and k.picked.size()==42 and cast==42 and b.terrain_hits>0 and b.pursuits>0 and b.pair_casts>0
	g.sounds.retire()
	g.queue_free()
	await process_frame
	if success:print("PASS simple campaign")
	quit(0 if success else 1)
