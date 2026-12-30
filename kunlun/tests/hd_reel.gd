extends "res://tests/film.gd"
## Capture with Godot --fixed-fps 120 --resolution 2560x1440. Every
## integration step yields two distinct samples of the motion between ticks.
## Same earned gates and input pilot as film.gd. No item grants.
const SAVE="res://../review/hd/reel/"
const RATE=120.
var count=0
var proof=""
var folder=""
var poses=0
var previous=Vector3.ZERO

func expose(alpha:float):
	g.sounds.track_time=count/RATE
	music.volume_db=linear_to_db(maxf(.0001,fade*minf(1.,(count+1)/24.)*(.213 if g.battle else .29)))
	g.refresh(alpha)
	var live_rig=g.display.stage.artist.rig
	var next:Vector3=live_rig.joints.chest.origin
	if next.distance_squared_to(previous)>.00000001:poses+=1
	previous=next
	await RenderingServer.frame_post_draw
	if proof!="":
		root.get_texture().get_image().save_png(folder+proof+".png")
		g.display.art.get_texture().get_image().save_png(folder+proof+"-fx.png")
		proof=""
	count+=1

func drive(way:Vector2,manage:bool=false):
	var b=g.battle
	if b.freeze>.0:
		g.display.stage.motion.invalidate()
	else:g.display.stage.motion.capture(b)
	live(way,manage)
	await expose(.5)
	await expose(1.)

func part(index:int,start:float,form:int,id:int,length:int,name_:String):
	gate(index)
	skip_to(start,true)
	var b=g.battle
	b.set_form(form)
	var ready=b.kit.lead(id)
	assert(ready)
	print("CUT ",name_," ",count," earned ",b.kit.picked.size()," start ",b.time)
	for j in length:
		var way=pilot.roam(b)
		if j==14:g.action("single")
		if j in [72,184] and b.dash_cd<=.0:step_move(way)
		if j in [34,98,160]:proof=name_+str(j)
		await drive(way,true)

func film():
	folder=ProjectSettings.globalize_path(SAVE)
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(2560,1440)
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.video.light=false
	g.touch=false
	g.low=false
	g.no_music=false
	g.quiet=false
	g.easy=true
	g.resize()
	assert(g.display.art.size==root.size and g.display.landscape.size==root.size)
	g.sounds.track_time=.0
	music=g.sounds.score.songs[1]
	music.volume_db= -48.
	music.play()
	for j in 213:
		g.menu_time=1.793+j/RATE
		if j in [29,107]:proof="title"+str(j)
		await expose(1.)
	gate(0)
	g.sounds.play("stamp")
	print("CUT bridge ",count)
	var b=g.battle
	for j in 258:
		if j==64:step_move(Vector2.DOWN)
		if j in [17,31,78,133,201]:proof="bridge"+str(j)
		await drive(Vector2.DOWN if b.p.y<19.51 else Vector2.RIGHT*.09)
	g.easy=false
	await part(1,25.,4,11,194,"bamboo")
	await part(2,46.,3,0,191,"maples")
	gate(5)
	skip_to(87.,true)
	b=g.battle
	var has_dragon=b.kit.lead(15)
	assert(b.kit.picked.size()==42 and has_dragon)
	print("CUT summit ",count," earned ",b.kit.picked.size())
	for j in 277:
		if j==5:g.action("burst")
		if j in [85,217]:step_move(pilot.roam(b))
		if j in [31,105,146,218]:proof="summit"+str(j)
		fade=minf(1.,(277.-j)/31.)
		await drive(pilot.roam(b),true)
	print("PASS reel ",count," frames ",count/RATE," seconds, ",poses," different torso positions, output ",root.size," FX ",g.display.art.size)
	g.sounds.retire()
	for i in 30:await process_frame
	g.queue_free()
	await process_frame
	quit()
