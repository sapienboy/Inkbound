extends Node
const SOUND={"hit":"impact","kill":"fall","hurt":"damage","slash":"draw","find":"gift","gift":"gift","bolt":"thunder","arc":"crystal","ghost":"dash","sunder":"quake","scar":"blade","ring":"gong","block":"impact","ice":"crystal","summon":"quake","vanish":"quake","alarm":"gong","feather":"wing","flame":"fire","ember":"fire","ult18":"ult0","pierce":"spear","tag":"seal","crag":"quake","lotus":"fire","splash":"gem","crosscut":"blade","wingcut":"wing"}
const HOLD={"impact":.061,"thunder":.11,"fall":.13,"draw":.09,"blade":.13,"fire":.296,"gong":.221,"dash":.094,"crystal":.164}
var track_time=-1.
var voices=[]
var streams={}
var recent={}
const NEW=["spear","palm","seal","bow","gem","chop","wind","seed","chain","stone","roar","umbrella","pulse"]
var noise=RandomNumberGenerator.new()
func _ready():
	noise.seed=171
	for x in ["ui","draw","impact","fall","damage","dash","wing","blade","thunder","gift","quake","crystal","fire","gong","ult0","ult1","ult2","ult3","ult4","ult5"]+NEW+range(6,18).map(func(id):return "ult"+str(id)):
		streams[x]=load("res://assets/sound/"+x+".wav")
	for i in 18:
		var voice=AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)
func hush():
	for v in voices:v.stop()
	recent.clear()
func play(id:String):
	var k=SOUND.get(id,id)
	if not streams.has(k):return
	var now=track_time if track_time>=0. else Time.get_ticks_usec()*.000001
	if recent.get(k,-10.)+HOLD.get(k,.069)>now:return
	recent[k]=now
	var i=0 if k.begins_with("ult") else 1 if k=="damage" else 2 if k=="ui" else 3
	if i==3:
		while i<voices.size() and voices[i].playing:i+=1
		if i>=voices.size():return
	var v=voices[i]
	v.stream=streams[k]
	v.volume_db= -6.8 if i==0 else -6.1 if i==1 else -11.2 if k in ["fall","fire","gong","crystal"] else -8.49
	v.pitch_scale=1. if i<3 else noise.randf_range(.91,1.112)
	v.play()
