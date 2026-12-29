extends SceneTree
const SHADER=preload("res://shaders/cel.gdshader")
const EDGE=preload("res://shaders/sprite_edge.gdshader")
func _initialize():
	call_deferred("bake")
func bake():
	var spec={"deity":[-1.919,314,319,244],"relic":[-.77,118,148,119],"king":[.0,146,143,110]}
	var meta=JSON.parse_string(FileAccess.get_file_as_string("res://assets/pixels/pieces.json"))
	var camera=Camera3D.new()
	var lens=SubViewport.new()
	lens.own_world_3d=true
	lens.transparent_bg=true
	lens.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(lens)
	lens.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var dir=Vector3(0,.478,sqrt(1.-.478*.478))
	camera.look_at_from_position(dir*45.,Vector3.ZERO)
	camera.current=true
	var composite=SubViewport.new()
	composite.transparent_bg=true
	composite.disable_3d=true
	composite.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(composite)
	var panel=TextureRect.new()
	composite.add_child(panel)
	panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.texture=lens.get_texture()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	panel.material=ShaderMaterial.new()
	panel.material.shader=EDGE
	for id in ["deity","relic"]:
		var plan=spec[id]
		var dims=Vector2i(plan[1],plan[2])
		lens.size=dims*3
		camera.size=plan[2]/20.
		composite.size=dims
		panel.size=dims
		var art=MeshInstance3D.new()
		lens.add_child(art)
		art.mesh=load("res://assets/mesh/"+id+".res")
		art.position=camera.transform.basis.y*((plan[2]*.5-plan[3])/20.)
		art.rotation.y=plan[0]
		art.material_override=ShaderMaterial.new()
		art.material_override.shader=SHADER
		for k in 3:await RenderingServer.frame_post_draw
		var picture=composite.get_texture().get_image()
		print(id," ",picture.get_used_rect())
		picture.save_png("res://assets/pixels/"+id+".png")
		meta[id]=[plan[1],plan[2],plan[3]]
		art.queue_free()
		await process_frame
	var out=FileAccess.open("res://assets/pixels/pieces.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(meta))
	out.close()
	quit()
