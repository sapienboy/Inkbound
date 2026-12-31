extends SceneTree
## Validate imported Web/desktop streams regardless of the active audio device.
func _initialize():
	var seen={}
	var issues=[]
	var total=.0
	for prefix in ["charm","ult"]:
		for id in range(18,54):
			var file="res://assets/sound/%s%d.wav"%[prefix,id]
			var stream=load(file) as AudioStreamWAV
			if not stream:
				issues.append(file)
				continue
			var key=hash(stream.data)
			if stream.get_length()<.081 or stream.get_length()>2.9 or stream.loop_mode!=AudioStreamWAV.LOOP_DISABLED:
				issues.append(file+" duration/loop")
			if key in seen:issues.append(file+" duplicate")
			seen[key]=file
			total+=stream.get_length()
	assert(seen.size()==72)
	print("Combat Foley files ",seen.size()," seconds ",snappedf(total,.01)," issues ",issues)
	quit(0 if issues.is_empty() else 1)
