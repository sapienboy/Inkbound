extends SceneTree
## Composition checks only. Use imported atlases, real page targets and
## representative values. Do not persist fixtures or call these normal runs.
const Game=preload("res://scripts/game.gd")
var g
var b
var compiled=0
var out=ProjectSettings.globalize_path("res://../review/album/")

func _initialize():call_deferred("run")
func paint(key:String,buttons:int=-1):
	g.refresh()
	await RenderingServer.frame_post_draw
	if buttons>=0:assert(g.panel.actions.size()==buttons,key)
	for btn in g.panel.actions:
		assert(Rect2(0,0,1600,900).encloses(btn[0]),"button clipped "+btn[1])
		var j=g.panel.hit(btn[0].get_center())
		assert(j and btn[1]==j[1] and btn[2]==j[2],"overlapping buttons "+btn[1])
	compiled+=1
	if key!="":
		var im=root.get_texture().get_image()
		im.save_png(out+key+".png")

func run():
	DirAccess.make_dir_recursive_absolute(out)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.low=false
	g.quiet=true
	g.no_music=true
	for v in [Vector2i(1600,900),Vector2i(844,390),Vector2i(390,844)]:
		var prefix=str(v.x)+"-"
		root.size=v
		g.touch=v.x<1168
		g.orientation_override=g.touch
		await process_frame
		g.resize()
		g.begin(4)
		b=g.battle
		var k=b.kit
		for j in 5:
			b.chapter=j
			k.gate=j
			g.modal("crossroad")
			g.panel.hot=Vector2(798,449) if j==3 else Vector2.ZERO
			await paint(prefix+"boon"+str(j),3)
		k.gate=-1
		for i in range(0,28,3):
			g.modal("upgrade")
			k.insight=[i,(i+1)%28,(i+2)%28]
			await paint(prefix+"study"+str(i),3)
		k.insight.clear()
		g.modal("treasure")
		for i in range(0,k.BARE,3):
			k.reserve=[i,i+1,i+2]
			await paint(prefix+"chest"+str(i),5)
		g.modal("map")
		for section in range(1,6):
			b.chapter=section
			b.begin_section()
			b.trial_slot=1
			b.time=b.origin_time+61.
			b.p=b.byway.spots[section%2]
			b.byway.track=section%2
			assert(b.byway.available(b))
			await paint(prefix+"side"+str(section))
		g.modal()
		b.message_left=0.
		for count in [9,109,1007,14581,156139,1205437]:
			b.chain=count
			b.chain_duration=2.28
			b.time+=1.
			g.panel.streak.advance(g.generation,b,g.low)
			b.time+=.058
			await paint(prefix+"chain"+str(count))
		b.kills=76410
		b.max_chain=26846
		b.time=1580.24
		b.victories=6
		b.optional=17
		b.attempted=18
		b.won=true
		b.total_damage[36]=85030
		b.downed_by[36]=789
		k.grade=92
		k.rank=6
		k.learn_item(36)
		g.modal("ending")
		g.new_peak=true
		await paint(prefix+"won",5)
		b.won=false
		g.new_peak=false
		await paint(prefix+"dead",4)
	g.sounds.retire()
	g.queue_free()
	await process_frame
	print("PASS album ",compiled," screens")
	quit()
