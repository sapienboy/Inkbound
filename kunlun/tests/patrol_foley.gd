extends SceneTree
## Isolated effect buses, no music input or recordings. The arrival, the
## warning and actual contact are driven by the same king as in combat.
const Foley=preload("res://scripts/foley.gd")
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
var f=Foley.new()
var world=Land.new()
var rate=0.
var unique={}
var encoded=0
var latest_onset=.0
var largest=.0
var hottest_tail=.0
var mix_peak=.0
var attacks=0

func audit(name:String):
	var clip=f.streams[name] as AudioStreamWAV
	assert(clip and not clip.stereo and clip.mix_rate==24000)
	assert(clip.loop_mode==AudioStreamWAV.LOOP_DISABLED and clip.format==AudioStreamWAV.FORMAT_QOA)
	assert(clip.get_length()>.24 and clip.get_length()<1.)
	assert(not hash(clip.data) in unique)
	unique[hash(clip.data)]=true
	encoded+=clip.data.size()
	var voice=clip.instantiate_playback()
	voice.start()
	var pcm=voice.mix_audio(1.,ceili((clip.get_length()+.03)*rate))
	voice.stop()
	var start=-1
	var peak=.0
	var tail=.0
	var last=roundi(rate*.02)
	assert(absf(float(pcm.size())/rate-clip.get_length())<.002)
	for j in pcm.size():
		var s=absf(pcm[j].x)
		if s>.004 and start<0:start=j
		peak=maxf(peak,s)
		if j>=pcm.size()-last:tail+=s*s
	latest_onset=maxf(latest_onset,float(start)/rate)
	largest=maxf(largest,peak)
	hottest_tail=maxf(hottest_tail,sqrt(tail/last))
	assert(start>=0 and latest_onset<.004 and peak>.2 and largest<.77 and hottest_tail<.006,name)

func audition(b,index:int):
	# A deliberately dense, one-frame stack of normal game accents. Decode
	# the last sample assigned to each actual voice with its pitch and gain.
	f.hush()
	f.record.clear()
	f.track_time+=1.
	b.ultimate=1.
	b.sounds=["hurt","alarm","patrol_hit"+str(index),"plate","bind3","sealburst","ult20","ult30","draw","tidecut1"]
	f.events(b)
	var channels={}
	for entry in f.record:channels[entry[4]]=entry
	assert(channels[2][1]=="damage" and channels[4][1]=="alarm" and channels[19][1]=="sealburst")
	assert(channels[Foley.PATROL_STRIKE][1]=="patrol_hit"+str(index))
	var output=PackedFloat32Array()
	output.resize(ceili(rate*.441))
	for channel in channels:
		var entry=channels[channel]
		var sample=f.streams[entry[1]].instantiate_playback()
		var gain=db_to_linear(entry[2])
		sample.start()
		var buffer=sample.mix_audio(entry[3],output.size())
		sample.stop()
		for j in buffer.size():output[j]+=buffer[j].x*gain
	for value in output:mix_peak=maxf(mix_peak,absf(value))
	assert(mix_peak<1.,"effect stack clips "+str([index,mix_peak]))

func duel(index:int):
	var b=Battle.new(world,842)
	b.clearing=100.
	b.mobs.clear()
	b.chapter=index
	f.hush()
	f.record.clear()
	f.track_time+=5.
	b.patrol.start(b)
	f.events(b)
	var arrival="patrol"+str(index)
	var attack="patrol_hit"+str(index)
	assert(f.voices[7].stream==f.streams[arrival] and f.key_is_major(arrival))
	assert(not f.key_is_major(attack))
	var v=b.boss
	v.pos=Vector2(6.,.0)
	v.yaw=PI
	v.cooldown=.0
	v.ward=.0
	var hit=false
	for j in 129:
		b.sounds.clear()
		b.time+=DT
		f.track_time+=DT
		b.advance_hostiles(DT)
		v.cooldown=4.
		f.events(b)
		if j==0:assert(f.voices[4].stream==f.streams.alarm)
		if not hit and attack in b.sounds:
			assert(b.wild_casts.any(func(a):return a.resolved and a.age-a.delay<DT))
			assert(f.voices[Foley.PATROL_STRIKE].stream==f.streams[attack])
			hit=true
	assert(hit)
	var last=-2.
	for event in f.record:
		if event[1]==attack:
			assert(event[0]-last>=Foley.ATTACK_GAP and event[3]==1.)
			last=event[0]
			attacks+=1
	f.hush()
	f.track_time+=2.
	var before=f.rendered
	f.play(attack)
	f.track_time+=.17
	f.play(attack)
	assert(f.rendered==before+1)
	f.track_time+=.076
	f.play(attack)
	assert(f.rendered==before+2)
	audition(b,index)

func _initialize():call_deferred("run")
func run():
	rate=AudioServer.get_mix_rate()
	root.add_child(f)
	f.logging=true
	for i in 6:
		audit("patrol"+str(i))
		audit("patrol_hit"+str(i))
		duel(i)
	assert(unique.size()==12 and encoded<148000 and attacks>=6)
	f.retire()
	for channel in f.voices:assert(not channel.playing and channel.stream==null)
	OS.delay_msec(130)
	f.queue_free()
	await process_frame
	print("PASS patrol foley ",encoded," encoded bytes, ",attacks," strikes, latest onset ",snappedf(latest_onset*1000.,.01)," ms, tails ",snappedf(linear_to_db(hottest_tail),.1)," dBFS, effect mix peak ",snappedf(linear_to_db(mix_peak),.1)," dBFS")
	quit()
