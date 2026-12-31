extends SceneTree
## Decode the imported audio from both extra buses. The deep sweep may
## overlap a resolution, but cannot replace a warning, step or patrol cue.
const Bank=preload("res://scripts/foley.gd")
const Battle=preload("res://scripts/combat.gd")
const Terrain=preload("res://scripts/valley.gd")
var mix=Bank.new()
var peak=.0
var last=.0
var latest=.0
var encoded=0
var rate=.0
var loudest=.0

func _initialize():call_deferred("test")

func decode(name_:String):
	var source=mix.streams[name_]
	assert(source is AudioStreamWAV and source.format==AudioStreamWAV.FORMAT_QOA)
	assert(not source.stereo and source.mix_rate==24000 and source.loop_mode==AudioStreamWAV.LOOP_DISABLED)
	var live=source.instantiate_playback()
	var n=ceili((source.get_length()+.01)*rate)
	live.start()
	var pcm=live.mix_audio(1.,n)
	live.stop()
	var onset=-1
	var tail=.0
	assert(absf(pcm.size()/rate-source.get_length())<.002)
	for j in pcm.size():
		var value=absf(pcm[j].x)
		if value>.004 and onset<0:onset=j
		peak=maxf(peak,value)
		if j>=pcm.size()-floori(.016*rate):tail+=value*value
	last=maxf(last,sqrt(tail/floori(.016*rate)))
	latest=maxf(latest,onset/rate)
	encoded+=source.data.size()
	assert(onset>=0 and latest<.005 and peak<.77 and last<.009,str([name_,latest,peak,last]))

func stack(b,i:int):
	mix.hush()
	mix.record.clear()
	mix.track_time+=3.7
	var patrol="patrol_hit"+str(i%6)
	var effect=["cleave_return","cleave_sheathe","cleave_rise","cleave_hundred","cleave_thousand"][i%5]
	var swash=["cleave_edge","cleave_fan","cleave_many"][i%3]
	# Deliberately use the dry, unsuppressed sweep first, then start an
	# improbable same-frame collision in the middle of the sample.
	b.ultimate=.0
	mix.play(swash)
	b.ultimate=.44
	b.sounds=["hurt","alarm","plate","bind3",patrol,"sealburst","ult20","ult30","draw","tidecut1"]
	mix.events(b,effect)
	var actual={}
	for play in mix.record:actual[play[4]]=play
	assert(actual[Bank.BODY][1].begins_with(swash))
	assert(actual[Bank.RESOLVE][1]==effect and actual[Bank.PATROL_STRIKE][1]==patrol)
	assert(actual[4][1]=="alarm" and actual[2][1]=="damage" and actual[19][1]=="sealburst")
	assert(actual.size()==12)
	var bus=PackedFloat32Array()
	bus.resize(ceili(rate*.83))
	for id in actual:
		var entry=actual[id]
		var p=mix.streams[entry[1]].instantiate_playback()
		p.start()
		var pcm=p.mix_audio(entry[3],bus.size())
		p.stop()
		var gain=db_to_linear(entry[2])
		for j in pcm.size():bus[j]+=pcm[j].x*gain
	for value in bus:loudest=maxf(loudest,absf(value))
	assert(loudest<.842,str([i,loudest]))

func test():
	root.add_child(mix)
	var b=Battle.new(Terrain.new(),57)
	rate=AudioServer.get_mix_rate()
	for key in Bank.CUTS:decode(key)
	mix.logging=true
	mix.track_time=.0
	var variants=[]
	for i in 6:
		mix.track_time+=.45
		mix.play("cleave_edge")
		variants.append(mix.record[-1][1])
	assert(variants==["cleave_edge","cleave_edge2","cleave_edge3","cleave_edge","cleave_edge2","cleave_edge3"])
	for i in 15:stack(b,i)
	mix.hush()
	for v in mix.voices:assert(not v.playing)
	mix.retire()
	# Playback holds the previous mix buffer on the independent audio thread.
	OS.delay_msec(180)
	mix.queue_free()
	await process_frame
	print("PASS 10 cut sounds, ",encoded," encoded bytes, onset ",snappedf(latest*1000.,.01)," ms, tail ",snappedf(linear_to_db(last),.1)," dBFS, 15 mixes of 12 voices, peak ",snappedf(linear_to_db(loudest),.1)," dBFS")
	quit()
