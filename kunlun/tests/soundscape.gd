extends SceneTree
## Import, voice stealing, scene transitions and separate mute controls.
const Game=preload("res://scripts/game.gd")
func _initialize():call_deferred("check")
func quiet(bank:Array):
	for voice in bank:assert(not voice.playing)

func check():
	var g=Game.new()
	g.automated=true
	root.add_child(g)
	g.sounds.score.entered=false
	g.quiet=false
	g.no_music=false
	var f=g.sounds
	var music=f.score
	var seen={}
	var total=.0
	for name_ in f.streams:
		var v=f.streams[name_] as AudioStreamWAV
		assert(v and v.loop_mode==AudioStreamWAV.LOOP_DISABLED and v.get_length()>.031)
		var fingerprint=hash(v.data)
		assert(not seen.has(fingerprint),name_+" duplicates "+str(seen.get(fingerprint,"")))
		seen[fingerprint]=name_
		total+=v.get_length()
	assert(seen.size()==206)
	assert(f.SOUND["ult"+str(g.Gear.BARE)]=="ult0" and not f.SOUND.has("ult42"))
	for v in music.beds+music.songs:
		assert(v.stream is AudioStreamOggVorbis and v.stream.loop and v.stream.get_length()>5.)
	music.mix(.062,null,"",true,true)
	quiet(music.songs)
	g.begin(4)
	var b=g.battle
	for i in 10:music.mix(.124,b,"",true,true)
	assert(music.songs[0].playing and music.beds[0].playing)
	# Simultaneous contacts must leave a warning, a combo, and damage audible.
	f.logging=true
	f.track_time=1.
	b.sounds=["alarm","hurt","sealburst","hit","plate","lord0","counteredge"]
	for i in b.BARE:b.sounds.append("ult"+str(i))
	f.events(b)
	for channel in [0,1,2,4,6,7,19]:assert(f.voices[channel].playing)
	assert(f.voices[4].stream==f.streams.alarm and f.voices[19].stream==f.streams.sealburst)
	assert(f.voices[2].stream==f.streams.damage)
	var n=f.rendered
	f.events(b)
	assert(f.rendered==n)
	# Dense same-frame hit tests leave the warning and damage voices alone.
	f.track_time=1.1
	b.sounds=f.PAIRS+["tidedraw","tidecut0"]
	f.events(b)
	assert(f.rendered==n+3)
	assert(f.voices[20].stream==f.streams.bind0 and f.voices[21].stream==f.streams.tidedraw)
	assert(f.voices[22].stream==f.streams.tidecut0 and f.voices[4].stream==f.streams.alarm)
	assert(f.voices[2].stream==f.streams.damage and f.voices[19].stream==f.streams.sealburst)
	for id in 8:
		f.track_time+=.51
		f.play("bind"+str(id))
		assert(f.voices[20].stream==f.streams["bind"+str(id)])
	f.play("tidecall")
	assert(f.voices[21].stream==f.streams.tidecall)
	b.time=b.Road.duration(0)*.3
	music.mix(.1,b,"",true,true)
	assert(music.wanted==1 and music.songs[1].playing and music.songs[0].playing)
	for i in 14:music.mix(.112,b,"",true,true)
	assert(not music.songs[0].playing)
	g.action("sound")
	music.mix(.115,b,"",not g.no_music,not g.quiet)
	assert(g.quiet and music.songs[1].playing)
	quiet(f.voices)
	quiet(music.beds)
	g.action("music")
	music.mix(.105,b,"",not g.no_music,not g.quiet)
	assert(g.no_music)
	quiet(music.songs)
	g.action("sound")
	for i in 6:
		b.chapter=i
		for j in 11:music.mix(.145,b,"pause",not g.no_music,not g.quiet)
		assert(music.beds[i].playing and music.district==i)
		quiet(music.songs)
	g.action("music")
	music.mix(.1,b,"",true,true)
	music.switch_focus(true)
	assert(music.beds[5].stream_paused and music.songs[music.wanted].stream_paused)
	music.switch_focus(false)
	assert(not music.beds[5].stream_paused and not music.songs[music.wanted].stream_paused)
	f.retire()
	# Headless checks can finish several game ticks inside one device buffer.
	# Give the independent mixer enough real time to drop stopped playbacks.
	OS.delay_msec(180)
	g.queue_free()
	await process_frame
	print("PASS soundscape ",seen.size()," unique cues / ",snappedf(total,.1),"s, 9 loops, warnings, voice routing, ducking, mute, focus")
	quit()
