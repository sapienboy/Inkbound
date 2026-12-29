extends SceneTree
const Stage=preload("res://scripts/stage.gd")
const Valley=preload("res://scripts/valley.gd")
var world
var stage
var panel
func _initialize():
	call_deferred("_run")
func _run():
	world=Valley.new()
	root.size=Vector2i(1280,720)
	stage=Stage.new()
	var surface=SubViewport.new()
	surface.size=Vector2i(1280,720)
	surface.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(surface)
	surface.add_child(stage)
	stage.setup(world)
	panel=TextureRect.new()
	panel.texture=surface.get_texture()
	panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	panel.size=Vector2(1280,720)
	root.add_child(panel)
	var lens=ShaderMaterial.new()
	lens.shader=load("res://shaders/lens.gdshader")
	lens.set_shader_parameter("rice",Stage.STOCK)
	lens.set_shader_parameter("blur",1.)
	panel.material=lens
	var k=0
	for p in [Vector2.ZERO, Vector2(-.94,19.5), Vector2(43,-9),Vector2(-26.6,47.),Vector2.ZERO,Vector2(1.1,10.8)]:
		var t=1.11*k
		if k==4:
			stage.showcase(t)
			lens.set_shader_parameter("closeup",true)
		else:
			lens.set_shader_parameter("closeup",false)
			stage.look(p+Vector2(0.,1.52),32.,.478,world.terrain(p))
			stage.begin(t,p)
			stage.sprite("silk",p,.112+t,"draw",.52)
			for i in range(48 if not k else 12):
				var a=i*2.39996
				var pt=world.free_point(p+Vector2.from_angle(a)*(4.07+.22*i+sin(3.*i)),.341)
				var bird=i%7==6
				stage.sprite("bird" if bird else "hound",pt,a+PI,"run",fposmod(.617*i,1.),1.37 if bird else 0.,.87+sin(a*4.)*.14)
			if k==3:stage.king(p+Vector2(-4.,3.),-.797,.577)
			stage.groups.end()
		for i in 4:await RenderingServer.frame_post_draw
		var im=root.get_texture().get_image()
		im.save_png(ProjectSettings.globalize_path("res://../review/godot"+str(k)+".png"))
		print("Shot ",k," ",im.get_size())
		k+=1
	quit()
