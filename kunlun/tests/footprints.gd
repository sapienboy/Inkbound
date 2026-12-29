extends SceneTree
## Isolate ground responses from player inputs and hostile attacks. Every move
## is collision-checked. No encounters, memory or saved progress are modified.
const Land=preload("res://scripts/valley.gd")
const View=preload("res://scripts/ink_view.gd")
const Game=preload("res://scripts/combat.gd")
const POINTS=[Vector2(-8,-5),Vector2(-6,0),Vector2(-11.5,17.4),Vector2(0,-9),Vector2(-21.,-33.),Vector2(-9,-15)]
var world=Land.new()
var view=View.new()
var out="res://../review/"

func _initialize():call_deferred("samples")

func samples():
	root.size=Vector2i(1280,720)
	root.add_child(view)
	view.setup(world)
	view.scale=Vector2(.8,.8)
	var graphic=DisplayServer.get_name()!="headless"
	var board=Image.create(1280,1080,false,Image.FORMAT_RGBA8) if graphic else null
	for chapter in 6:
		var b=Game.new(world,4)
		b.chapter=chapter
		b.mobs.clear()
		b.active.clear()
		b.pose="run"
		b.time=1.417+303.*chapter
		var target=POINTS[chapter]
		var dir=Vector2(-1,0) if chapter in [1,3] else Vector2(0,-1) if chapter==4 else Vector2(-.84,-.23).normalized()
		b.facing=dir.angle()
		b.p=world.free_point(target-dir*4.8,.342)
		for i in 54:
			b.p=world.walk(b.p,dir*.09768)
			b.gait=fposmod(b.gait+.0378,1.)
			b.time+=1./60.
			view.show_frame(b,.0,false)
			if graphic and (i%4==0 or i==53):await RenderingServer.frame_post_draw
		var soil=view.stage.soil
		print(chapter," at ",b.p," recent ",soil.recent.size()," visible marks ",view.stage.groups.counts.soil)
		assert(soil.recent.size()>0)
		if graphic:
			var im=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.save_png(ProjectSettings.globalize_path(out+"sole%d.png"%chapter))
			board.blit_rect(im,Rect2i(320,200,640,360),Vector2i(640*(chapter%2),360*floori(chapter/2.)))
		view.show_frame(b,.0,true)
		if graphic:await RenderingServer.frame_post_draw
		assert(soil.recent.is_empty() and view.stage.groups.counts.steps==0)
	if graphic:board.save_png(ProjectSettings.globalize_path(out+"soles.png"))
	print("Footfalls OK. ", "Rendered samples." if graphic else "Headless position and low-motion checks only.")
	quit()
