extends SceneTree
const Menu=preload("res://scripts/game.gd")
var g
func _initialize():call_deferred("picture")
func picture():
	root.size=Vector2i(1280,720)
	g=Menu.new()
	g.automated=true
	root.add_child(g)
	g.resize()
	g.begin(9)
	var b=g.battle
	b.chapter=2
	b.kit.boss_at=.067
	b.p=Vector2(-2.64,-2.83)
	b.next_pack=6.
	for i in range(145):
		if b.kit.pending:
			b.kit.draw_insight()
			b.study(0)
		b.tick(1./60.,Vector2(.0,.24))
		if i in [11,83,131]:
			for f in 3:
				g.refresh()
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review/king"+str(i)+".png"))
			print("BOSS ",b.boss.pos," ",b.boss.hp)
	quit()
