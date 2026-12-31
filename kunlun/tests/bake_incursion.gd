extends SceneTree
## Authoring only. Convert Blender joints into a portable sequence of pose
## matrices for ink_cels.cjs. Does not need a window, GPU or audio device.
const Poses=preload("res://tests/incursion_rig.gd")
const Cast=preload("res://scripts/incursion.gd")
const LABELS=["run","wind","act","hurt","wind2","act2","wind3","act3","flare"]
const SAMPLE_PITCH=.478
const EYE_UP=Vector3(.0,sqrt(1.-SAMPLE_PITCH*SAMPLE_PITCH),-SAMPLE_PITCH)
const SMALL=[10,5,5,3]
const LARGE=[12,6,6,4]
const KING=[10,6,6,3,5,5,5,5,4]
const LENS=[21.,21.,21.,21.,21.,21.,21.,21.,21.,21.,21.,21.,
	23.,23.,23.,23.,23.,23.,20.,20.,20.,20.,20.,20.]

func load_parts(file:String)->Dictionary:
	var rigs={}
	var stream=FileAccess.open(file,FileAccess.READ)
	assert(stream and stream.get_buffer(4).get_string_from_ascii()=="YAO1")
	for i in stream.get_32():
		var id=stream.get_buffer(stream.get_16()).get_string_from_utf8()
		var parent=stream.get_buffer(stream.get_16()).get_string_from_utf8()
		var kind=int(id.substr(1,2))
		var key=id.substr(4)
		var p=Vector3(stream.get_float(),stream.get_float(),stream.get_float())
		var count=stream.get_32()
		var indices=stream.get_32()
		var pts=stream.get_buffer(count*12).to_vector3_array()
		stream.seek(stream.get_position()+count*28+indices*4)
		assert(kind>=Cast.FIRST and kind<=Cast.LAST)
		if not rigs.has(kind):rigs[kind]=Poses.new(kind)
		var body=rigs[kind]
		assert(not body.parts.has(key))
		body.parts[key]={"pivot":p,"parent":parent.substr(4) if parent!="" else ""}
		if kind not in Cast.SKY:body.floor_points(key,pts)
	assert(stream.get_position()==stream.get_length())
	stream.close()
	return rigs

func pose_set(folder:String,id:int,rig,anchor:Array):
	var px=LENS[id-Cast.FIRST]
	var columns=9
	var source="res://assets/yao/yao_%02d.png"%id
	var meta={"density":px,"dir":columns,"sheet":source,"clips":{}}
	var layout=KING if id>=Cast.ROYAL else LARGE if id>=Cast.CAPTAIN else SMALL
	var file=FileAccess.open(folder.path_join("pose_%s.bin"%id),FileAccess.WRITE)
	var key=anchor[0]
	var point=Vector3(anchor[1][0],anchor[1][2],-anchor[1][1])-rig.parts[key].pivot
	var sockets=PackedByteArray()
	var row=0
	for k in layout.size():
		var count=layout[k]
		var name=LABELS[k]
		meta.clips[name]=[row,count]
		for j in count:
			var u=float(j)/(count if k==0 else count-1)
			for column in columns:
				var alpha=(column-4)*PI/8.
				var pose=rig.animate(alpha,name,u)
				var knot=pose[key]*point
				var at=Vector2i(roundi(knot.x*px),roundi(-knot.dot(EYE_UP)*px))
				assert(absi(at.x)<128 and absi(at.y)<128)
				sockets.append(128+at.x)
				sockets.append(128+at.y)
				var output=PackedVector3Array()
				for limb in rig.parts:
					var xf:Transform3D=pose[limb]
					assert(xf.is_finite() and xf.basis.determinant()>.001)
					var nm=xf.basis.inverse().transposed()
					output.append_array([xf.basis.x,xf.basis.y,xf.basis.z,xf.origin,nm.x,nm.y,nm.z])
				file.store_buffer(output.to_byte_array())
			row+=1
	file.close()
	meta.sockets=Marshalls.raw_to_base64(sockets)
	var slot=2
	var thumb=meta.clips.wind[0]+1
	if id in [37,39,42,44,47,55]:thumb=1
	if id in [49,52,54,56,60]:slot=1
	if id in [54,56]:thumb=meta.clips.wind[0]+layout[1]-2
	var entry={"meta":meta,"rows":row,"icon":thumb*columns+slot,"parts":rig.parts.keys()}
	var notes=FileAccess.open(folder.path_join("pose_%s.json"%id),FileAccess.WRITE)
	notes.store_string(JSON.stringify(entry))
	notes.close()
	print(id," ",Cast.NAMES[id-Cast.FIRST]," ",rig.parts.size()," joints, ",row*columns," turns")

func _initialize():
	var argv=OS.get_cmdline_user_args()
	assert(argv.size()>=3,"parts.klm directory sockets.json [ids...]")
	var rigs=load_parts(argv[0])
	var markers=JSON.parse_string(FileAccess.get_file_as_string(argv[2]))
	var chosen=argv.slice(3)
	DirAccess.make_dir_recursive_absolute(argv[1])
	for id in rigs:
		if chosen and str(id) not in chosen:continue
		pose_set(argv[1],id,rigs[id],markers[str(id)])
	quit()
