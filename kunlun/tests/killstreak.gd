extends SceneTree
## Render a short normal-play cut, starting at an earned streak. No grants.
const Game=preload("res://scripts/game.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const DT=1./60.
var game
var pilot
var last=0
var highs=0
var jumps=0
var old=.0

func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(1280,720)
	game=Game.new()
	game.automated=true
	root.add_child(game)
	game.easy=false
	game.low=false
	game.quiet=false
	game.no_music=false
	game.resize()
	game.begin(4)
	pilot=Pilot.new(game.world,"trials")
	var b=game.battle
	for i in 3450:
		if b.chain>=66:break
		pilot.move(b,DT)
		b.freeze=.0
	print("streak shot start ",b.time," kills ",b.kills," current ",b.chain)
	var previous=b.chain
	var kept=0
	var initiated=false
	for j in 545:
		game.sounds.track_time=j*DT
		pilot.choose(b)
		if b.freeze>0.:
			b.freeze=maxf(.0,b.freeze-DT)
			b.shake*=.877
		else:
			if j in [12,162,351]:game.action("dash")
			if not initiated and j>=37 and b.energy>=b.kit.cost and b.ultimate<=0.:
				game.action("single")
				initiated=true
			elif j>195 and b.energy>=100. and b.ultimate<=.0:game.action("burst")
			var q=pilot.roam(b)
			b.tick(DT,q)
			game.sounds.events(b)
		game.sounds.score.mix(DT,b,"",true,true)
		game.refresh()
		await RenderingServer.frame_post_draw
		if (previous<100 and b.chain>=100) or (previous<200 and b.chain>=200):
			kept=j
		if j in [3,93,307,405] or j==kept+3:
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review/chain-"+str(j)+".png"))
		previous=b.chain
		if game.panel.streak.jump>.46 and old<=.46:jumps+=1
		old=game.panel.streak.jump
		highs=maxi(highs,b.chain)
	print("streak shot end ",b.time," kills ",b.kills," peak ",highs," rebounds ",jumps," frames 545")
	game.sounds.hush()
	game.sounds.score.stop_all()
	for v in game.sounds.voices:v.stream=null
	for j in 5:await process_frame
	game.queue_free()
	await process_frame
	quit()
