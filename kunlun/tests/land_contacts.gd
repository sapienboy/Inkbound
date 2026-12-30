extends SceneTree
## Manual calibration. Draw the true blockers (red) and required boot
## clearance (pale line) over a normally lit battlefield. No save writes.
const Game=preload("res://scripts/game.gd")
const Land=preload("res://scripts/valley.gd")
const VIEWS=[
	["bridge",Vector2(-.94,10.3),0],["pine",Vector2(-13.8,6.8),0],
	["stone",Vector2(10.5,3.25),0],["canopy",Vector2(51.28,-4.95),0],
	["plum",Vector2(-10.,4.34),2],["field",Vector2(44.9,-6.7),3],
	["rail",Vector2(1.82,18.91),1],["rim",Vector2(142.6,2.),4],
	["idol",Vector2(10.01,19.42),0],["pass",Vector2(14.,8.1),2],
	["shelter",Vector2(-27.,47.4),0],["out",Vector2(-7.,-143.9),0],
	["rear",Vector2(-13.48,10.35),0],["tablet",Vector2(10.57,5.4),0],
	["west",Vector2(-141.,.1),1],["north",Vector2(.2,139.6),3],
	["ne",Vector2(138.1,139.2),0],["se",Vector2(138.1,-136.3),2],
	["nw",Vector2(-139.1,138.2),5],["sw",Vector2(-138.1,-137.3),4]]
class Inspect extends Node2D:
	var stage
	var world
	func path(ob,margin:float):
		var route=PackedVector2Array()
		for i in 64:
			var n=Vector2.from_angle((i+.5)*TAU/64.)
			var p=n*margin
			if ob.circle:p+=n*ob.radius
			else:p+=n.sign()*ob.size
			var loc=ob.p+p.rotated(ob.a)
			var level=.02
			if ob.kind=="rail" or ob.kind=="lamp":level+=.053
			route.append(stage.project(loc,level))
		return route
	func _draw():
		for ob in world.pillars:
			var d=ob.p-stage.eye
			if absf(d.x)>stage.zoom*.5+ob.radius+1. or absf(d.y)>stage.zoom*.65+ob.radius:continue
			var points=path(ob,.001)
			draw_colored_polygon(points,Color(1.,.03,.0,.31))
			points.append(points[0])
			draw_polyline(points,Color(.9,.05,.03,.93),1.6,true)
			points=path(ob,.342)
			points.append(points[0])
			draw_polyline(points,Color(1.,.88,.5,.93),1.15,true)
		var rim=PackedVector2Array()
		for p in [Vector2(-144,-144),Vector2(-144,144),Vector2(144,144),Vector2(144,-144),Vector2(-144,-144)]:rim.append(stage.project(p))
		draw_polyline(rim,Color(1.,0.,.22,.9),2.,true)

func _initialize():call_deferred("run")
func run():
	var options=OS.get_cmdline_user_args()
	var label=options[0] if options else "map"
	var out=ProjectSettings.globalize_path("res://../review/hd/"+label+"/")
	DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1280,720)
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.quiet=true
	g.no_music=true
	g.begin(4)
	var b=g.battle
	var overlay=Inspect.new()
	overlay.world=g.world
	overlay.stage=g.display.stage
	g.frame.add_child(overlay)
	g.panel.visible=false
	for sample in VIEWS:
		b.chapter=sample[2]
		b.time=b.chapter*258.+6.
		b.p=g.world.free_point(sample[1],.342)
		b.facing=.71
		for clean in [true,false]:
			overlay.visible=not clean
			g.refresh()
			overlay.queue_redraw()
			for j in 2:await RenderingServer.frame_post_draw
			var file=out+sample[0]+("-art" if clean else "")+".png"
			root.get_texture().get_image().save_png(file)
		print(sample[0]," ",b.p)
	g.sounds.retire()
	for i in 6:await process_frame
	g.queue_free()
	await process_frame
	print("PASS contact plates")
	quit()
