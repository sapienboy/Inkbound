extends SceneTree
## Read the standalone Blender exchange file. No intermediate meshes enter
## the playable project, and one picture uses the same sampling as icon_bake.
const ART="res://assets/seasons/"
const SHADER=preload("res://shaders/district_bake.gdshader")
const EDGE=preload("res://shaders/sprite_edge.gdshader")
const ANGLES={"watermill":.309,"bell_tower":-.216,"junk":.27,"censer":-.162,"astrolabe":.237}
const SIDE=356
const HIGH=321
const BASE=249

func _initialize():call_deferred("bake")

func bake():
	var file=FileAccess.open("res://../review/districts.klm",FileAccess.READ)
	assert(file and file.get_buffer(4).get_string_from_ascii()=="KLD2")
	var camera=Camera3D.new()
	var lens=SubViewport.new()
	lens.own_world_3d=true
	lens.transparent_bg=true
	lens.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	lens.size=Vector2i(SIDE,HIGH)*3
	root.add_child(lens)
	lens.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var dir=Vector3(0,.478,sqrt(1.-.478*.478))
	camera.look_at_from_position(dir*45.,Vector3.ZERO)
	camera.current=true
	camera.size=HIGH/20.
	var composite=SubViewport.new()
	composite.transparent_bg=true
	composite.disable_3d=true
	composite.size=Vector2i(SIDE,HIGH)
	composite.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(composite)
	var panel=TextureRect.new()
	composite.add_child(panel)
	panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.texture=lens.get_texture()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	panel.material=ShaderMaterial.new()
	panel.material.shader=EDGE
	panel.size=composite.size
	var meta={}
	var board=Image.create(SIDE*3,HIGH*2,false,Image.FORMAT_RGBA8)
	board.fill(Color("a4b6b6"))
	for n in file.get_32():
		var key=file.get_buffer(file.get_16()).get_string_from_utf8()
		var count=file.get_32()
		var rotating=file.get_32()
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=file.get_buffer(count*12).to_vector3_array()
		arrays[Mesh.ARRAY_NORMAL]=file.get_buffer(count*12).to_vector3_array()
		arrays[Mesh.ARRAY_COLOR]=file.get_buffer(count*16).to_color_array()
		var art=MeshInstance3D.new()
		lens.add_child(art)
		art.position=camera.transform.basis.y*((HIGH*.5-BASE)/20.)
		art.rotation.y=ANGLES[key]
		art.material_override=ShaderMaterial.new()
		art.material_override.shader=SHADER
		var vertices=arrays[Mesh.ARRAY_VERTEX].duplicate()
		var normals=arrays[Mesh.ARRAY_NORMAL].duplicate()
		var frames=16 if rotating>0 else 1
		var bounds=Rect2i(34,52,288,248) if rotating>0 else Rect2i(32,32,292,268)
		var anchor=BASE-bounds.position.y
		var span=4 if rotating>0 else 1
		var sheet=Image.create(bounds.size.x*span,bounds.size.y*span,false,Image.FORMAT_RGBA8)
		var hub=Vector3(0.,5.201,0.)
		for i in frames:
			# Sixteen steps to the next of twelve identical spokes. The flume
			# and A-frame are fixed. Only the axle and buckets revolve in 3-D.
			var pivot=Basis(Vector3.FORWARD,TAU*i/(12.*frames))
			for j in rotating:
				arrays[Mesh.ARRAY_VERTEX][j]=pivot*(vertices[j]-hub)+hub
				arrays[Mesh.ARRAY_NORMAL][j]=pivot*normals[j]
			var mesh=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			art.mesh=mesh
			for k in 3:await RenderingServer.frame_post_draw
			var picture=composite.get_texture().get_image()
			var rect=picture.get_used_rect()
			assert(bounds.grow(-2).encloses(rect),"%s: %s"%( [key,rect] ))
			picture.convert(Image.FORMAT_RGBA8)
			if i==0:
				board.blend_rect(picture,Rect2i(0,0,SIDE,HIGH),Vector2i(SIDE*(n%3),HIGH*floori(n/3.)))
			sheet.blit_rect(picture,bounds,Vector2i((i%span)*bounds.size.x,(i/span)*bounds.size.y))
		print(key," ",count/3," triangles ",frames," frames ",bounds)
		var err=sheet.save_png(ART+key+".png")
		assert(err==OK)
		meta[key]=[bounds.size.x,bounds.size.y,anchor]
		art.queue_free()
		await process_frame
	assert(meta.size()==5 and file.get_position()==file.get_length())
	var out=FileAccess.open(ART+"monuments.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(meta))
	out.close()
	board.save_png(ProjectSettings.globalize_path("res://../review/monuments.png"))
	quit()
