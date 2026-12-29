extends SceneTree
## Asset authoring only. Render animated meshes to transparent cel atlases.
const Rig=preload("res://scripts/actor_rig.gd")
const CELL_SHADER=preload("res://shaders/cel.gdshader")
const EDGE=preload("res://shaders/sprite_edge.gdshader")
const PPU=20.
const SLOPE=.478
const CLIPS=[[["idle",6],["run",10],["draw",10]],[["back",10],["break",13],["hurt",5]],[["cast",12],["dash",5]],[["spear",10],["palm",10],["seal",10]]]
var atlas_info={}

func _initialize():
	call_deferred("_go")

func _go():
	var output="res://assets/sprites/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	if "--guardian" in OS.get_cmdline_user_args():
		atlas_info=JSON.parse_string(FileAccess.get_file_as_string(output+"atlas.json"))
		await bake("king",Rig.KING,16,Vector2i(176,172),109,[[["run",8],["slam",13]]])
		var done=FileAccess.open(output+"atlas.json",FileAccess.WRITE)
		done.store_string(JSON.stringify(atlas_info))
		done.close()
		quit()
		return
	await bake("silk",Rig.BODY,16,Vector2i(192,136),106,CLIPS)
	for beast in ["hound","bird"]:
		var bird=beast=="bird"
		await bake(beast,Rig.BIRD if bird else Rig.BEAST,16,Vector2i(96,88) if bird else Vector2i(84,64),44 if bird else 44,[[["run",10],["stalk",3],["leap",4],["hurt",4]]])
	await bake("king",Rig.KING,16,Vector2i(176,172),109,[[["run",8],["slam",13]]])
	for beast in ["moon","queen"]:
		var bird=beast=="queen"
		await bake(beast,Rig.BIRD+["sun_crown"] if bird else Rig.BEAST+["moon_crown"],16,Vector2i(144,128),67 if bird else 81,[[["run",10],["stalk",3],["leap",4],["hurt",4]]])
	var out=FileAccess.open(output+"atlas.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(atlas_info))
	out.close()
	print("Finished sprite bake")
	quit()

func bake(id:String,parts:Array,dirs:int,cell:Vector2i,foot:int,clips:Array):
	var hero=id=="silk"
	var rig=Rig.new(parts)
	var look=ShaderMaterial.new()
	look.shader=CELL_SHADER
	look.set_shader_parameter("species",0 if hero else 1)
	var lens=SubViewport.new()
	lens.own_world_3d=true
	lens.transparent_bg=true
	var target=Vector2i(cell.x*dirs,cell.y)
	lens.size=target*(2 if id=="king" else 3)
	lens.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(lens)
	var camera=Camera3D.new()
	lens.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=cell.y/PPU
	var dir=Vector3(0,SLOPE,sqrt(1.-SLOPE*SLOPE))
	camera.look_at_from_position(dir*45.,Vector3.ZERO)
	camera.current=true
	var side=camera.transform.basis.x
	var top=camera.transform.basis.y
	var objects={}
	for part in parts:
		var m=MultiMeshInstance3D.new()
		lens.add_child(m)
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=rig.pieces[part]
		mm.instance_count=dirs
		mm.custom_aabb=AABB(Vector3(-256,-128,-128),Vector3(512,256,256))
		m.material_override=look
		m.multimesh=mm
		objects[part]=mm
	var composite=SubViewport.new()
	composite.transparent_bg=true
	composite.disable_3d=true
	composite.size=target
	composite.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(composite)
	var panel=TextureRect.new()
	composite.add_child(panel)
	panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.size=target
	panel.texture=lens.get_texture()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var material=ShaderMaterial.new()
	material.shader=EDGE
	panel.material=material
	var data={"dir":dirs,"foot":foot,"w":cell.x,"h":cell.y,"clips":{},"sheets":[]}
	atlas_info[id]=data
	for page in clips.size():
		var table=clips[page]
		var rows=0
		for each in table: rows+=each[1]
		var sheet=Image.create(target.x,cell.y*rows,false,Image.FORMAT_RGBA8)
		var path="res://assets/sprites/"+id+str(page)+".png"
		data.sheets.append(path)
		var row=0
		for each in table:
			var count=each[1]
			var clip=each[0]
			data.clips[clip]=[page,row,count]
			for frame in count:
				var f=float(frame)/(count if clip=="run" or clip=="idle" else count-1.)
				for d in dirs:
					var a=TAU*d/dirs
					var pose=rig.crowned(id=="queen",a,clip,f) if id in ["moon","queen"] else rig.guardian(a,clip,f) if id=="king" else rig.swordsman(a,clip,f) if hero else rig.beast(id=="bird",a,clip,f)
					var anchor=side*((d+.5-dirs*.5)*cell.x/PPU)+top*((cell.y*.5-foot)/PPU)
					for part in objects:
						var xf:Transform3D=pose[part]
						xf.origin+=anchor
						objects[part].set_instance_transform(d,xf)
				await RenderingServer.frame_post_draw
				var image=composite.get_texture().get_image()
				if image.get_format()!=Image.FORMAT_RGBA8:
					image.convert(Image.FORMAT_RGBA8)
				sheet.blit_rect(image,Rect2i(Vector2i.ZERO,target),Vector2i(0,row*cell.y))
				row+=1
		var status=sheet.save_png(path)
		assert(status==OK)
		print("Drew ",path," ",sheet.get_size()," ",sheet.get_used_rect())
		var cols=mini(4,dirs)
		var proof=Image.create(cols*cell.x,mini(4,rows)*cell.y,false,Image.FORMAT_RGBA8)
		proof.fill(Color("b7c4c5"))
		for k in cols:
			for j in mini(4,rows):
				proof.blend_rect(sheet,Rect2i(int(k*dirs/cols)*cell.x,int(rows*(j+.31)/4)*cell.y,cell.x,cell.y),Vector2i(k*cell.x,j*cell.y))
		proof.resize(proof.get_width()*2,proof.get_height()*2,Image.INTERPOLATE_NEAREST)
		proof.save_png(ProjectSettings.globalize_path("res://../review/"+id+str(page)+".png"))
	composite.queue_free()
	lens.queue_free()
	await process_frame
