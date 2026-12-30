extends SceneTree
## No scene art or HUD in this test. The GPU must render into a transparent
## 2560 by 1440 framebuffer. Compare actual output pixels across two times.
const Brush=preload("res://scripts/gpu_brush.gd")
const TARGET_SIZE=Vector2i(2560,1440)
var vp=SubViewport.new()
var brush=Brush.new()
var folder=ProjectSettings.globalize_path("res://../review/hd/gpu/")
class Screen extends Node2D:
	var eye=Vector2(2.,4.)
	var view
	var pp=20.
	var d=.478
	var small=false
	var climate={"zone":0,"light":.173}
	var season_clock=13.28
	var b=true

func _initialize():call_deferred("test")

func sample(tag:String="")->Image:
	for i in 2:await RenderingServer.frame_post_draw
	var img=vp.get_texture().get_image()
	assert(img.get_size()==TARGET_SIZE)
	if tag and "nosave" not in OS.get_cmdline_user_args():img.save_png(folder+tag+".png")
	return img

func test():
	DirAccess.make_dir_recursive_absolute(folder)
	vp.disable_3d=true
	vp.transparent_bg=true
	vp.size=TARGET_SIZE
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.canvas_transform=Transform2D.IDENTITY.scaled(Vector2(4.,4.))
	var field=Screen.new()
	field.view=field
	vp.add_child(field)
	brush.setup(field)
	print("GPU ",RenderingServer.get_video_adapter_name())
	for i in 6:
		field.climate.zone=i
		field.season_clock=12.866
		brush.frame(field)
		var a=await sample("weather"+str(i))
		var r=a.get_used_rect()
		print("Weather ",i," instances ",brush.air.multimesh.visible_instance_count," pixels ",r)
		assert(r.size.x>1420 and r.size.y>772)
		var still=await sample()
		assert(a.get_data()==still.get_data())
		field.season_clock+=.147
		brush.frame(field)
		var next=await sample()
		assert(a.get_data()!=next.get_data())
	field.small=true
	brush.frame(field)
	var empty=await sample()
	assert(not empty.get_used_rect().has_area())
	for i in 2:
		brush.begin()
		for kind in 7:
			for j in 3:
				var at=Vector2(51.+89.*kind,69.+j*106.)
				brush.add(at,kind,26.,.21+j*.193+i*.084,.4,.94,kind*13+6,12)
		brush.finish()
		var pic=await sample("contacts"+str(i))
		for kind in 7:
			for j in 3:
				var region=Rect2i(Vector2i(51+89*kind,69+j*106)*4-Vector2i(160,182),Vector2i(329,352))
				var bounds=pic.get_region(region).get_used_rect()
				assert(bounds.size.x>5 and bounds.size.y>4,"Empty contact "+str(kind)+" at "+str(j))
		assert(brush.used==21 and brush.projected==252)
	brush.begin()
	brush.finish()
	empty=await sample()
	assert(not empty.get_used_rect().has_area())
	field.view=null
	vp.queue_free()
	for i in 3:await process_frame
	print("PASS GPU 6 weathers, stationary and moving, 7 contacts, cleared layer")
	quit()
