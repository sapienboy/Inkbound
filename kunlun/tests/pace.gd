extends SceneTree
const Menu=preload("res://scripts/game.gd")
const DT=1./60.
var game
var errors=0
func _initialize():call_deferred("play")
func play():
	game=Menu.new()
	game.automated=true
	root.add_child(game)
	game.quiet=true
	game.low=false
	var dims=OS.get_cmdline_user_args()
	var dense="dense" in dims
	if dense:dims.erase("dense")
	var start=Time.get_ticks_usec()
	for width in ([int(dims[0])] if dims else [1920,2560]):
		root.size=Vector2i(width,roundi(width*.5625))
		game.resize()
		for i in 10:
			game.refresh()
			await RenderingServer.frame_post_draw
		game.begin(4 if dense else 9)
		var b=game.battle
		var k=b.kit
		# Reach late-game combat via movement and earned drops, never inject levels.
		var nav=preload("res://tests/route.gd").new(game.world) if dense else null
		if dense:
			nav.start()
			var high=0
			for j in 13350:
				nav.move(b,DT)
				high=maxi(high,b.mobs.size())
				b.freeze=.0
				if b.time>167. and b.mobs.size()>=96 and b.kit.picked.size()==18:break
			print("batch ",b.time," high ",high," opened ",k.picked)
		else:
			for j in 1482:auto_step(b)
		var peak=0
		var costs=[]
		var intervals=[]
		var last=Time.get_ticks_usec()
		var render_resolution=game.display.landscape.size
		for i in 514:
			var t=Time.get_ticks_usec()
			if b.freeze>0.:b.freeze-=DT
			elif dense:nav.move(b,DT)
			else:auto_step(b)
			game.refresh()
			if i==164:
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review/"+("swarm" if dense else "duel")+str(width)+".png"))
			var finish=Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			if i>12 and i not in [164,165]:
				costs.append((finish-t)*.001)
				intervals.append((now-last)*.001)
			last=now
			peak=maxi(peak,b.mobs.size())
		intervals.sort()
		costs.sort()
		print("FRAME ",root.size," stage ",render_resolution," n=",intervals.size()," mean=",snapped(intervals.reduce(func(a,c):return a+c,0.)/intervals.size(),.01)," ms median=",snapped(intervals[249],.01)," p95=",snapped(intervals[474],.01)," p99=",snapped(intervals[494],.01)," max=",snapped(intervals.back(),.01)," >33.35=",intervals.filter(func(v):return v>33.35).size()," cpu95=",snapped(costs[474],.01)," peak=",peak," relics=",k.picked," K=",b.kills," t=",b.time)
	print("elapsed secs ",(Time.get_ticks_usec()-start)*.000001)
	quit()
func auto_step(b):
	if b.kit.pending>0:
		b.kit.draw_insight()
		b.study(0)
	if b.kit.boxes>0:
		b.kit.draw_items()
		b.claim(0)
	if b.energy>=100.:b.burst()
	var angle=b.p.angle()+PI*.5+atan((b.p.length()-5.741)*.686)
	b.tick(DT,Vector2.from_angle(angle))
