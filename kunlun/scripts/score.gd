extends Node
## Two short crossfades can overlap without restarting a playing track.
## Clocks and filters live entirely outside the seeded simulation.
const SCORE=["unseal","rush","ascend"]
var songs=[]
var beds=[]
var wanted=-1
var district=-1
var entered=false
var duck=.0
var lift=.0
var suspended=false
var last_time=-10.
var last_chapter=-1
var journey=.0
var fades=0

func make(path:String):
	var v=AudioStreamPlayer.new()
	v.volume_db= -70.
	v.stream=load(path)
	add_child(v)
	return v

func _ready():
	for name_ in SCORE:songs.append(make("res://assets/sound/score/"+name_+".ogg"))
	for j in 6:beds.append(make("res://assets/sound/places/d%d.ogg"%j))

func hush(group:Array):
	for v in group:
		if v.playing or v.stream_paused:v.stop()
		if v.volume_db!= -70.:v.volume_db= -70.

func stop_all():
	hush(songs)
	hush(beds)
	wanted=-1
	district=-1
	last_chapter=-1
	last_time=-10.
	journey=.0
	lift=.0

func switch_focus(pause:bool):
	suspended=pause
	for bank in [beds,songs]:
		for v in bank:
			if v.playing or v.stream_paused:v.stream_paused=pause

func shade(weight:float=.33):
	duck=maxf(duck,weight)

func drift(bank:Array,index:int,target:float,dt:float):
	for j in bank.size():
		var v=bank[j]
		if j==index:
			if not v.playing:
				v.volume_db= -49.
				v.play()
			var goal=db_to_linear(target)
			var gain=move_toward(db_to_linear(v.volume_db),goal,dt*(.447 if goal<.116 else .361))
			v.volume_db=linear_to_db(maxf(.0004,gain))
		elif v.playing:
			var gain=db_to_linear(v.volume_db)-dt*.235
			if gain<.001:
				v.stop()
				v.volume_db= -70.
			else:v.volume_db=linear_to_db(gain)

func mix(dt:float,b,page:String,music:bool,effects:bool):
	if suspended:return
	if not entered and not b:return
	dt=minf(dt,.156)
	duck=maxf(.0,duck-dt)
	var zone=0
	var song=0
	var soft=page!=""
	if b:
		zone=b.chapter%6
		if b.chapter!=last_chapter or b.time<last_time:
			journey=.0
			last_chapter=b.chapter
		if b.boss and b.boss.alive:song=2
		elif not b.ended:
			var fraction=b.chap_time/b.Road.duration(b.chapter)
			song=1 if fraction>.761 or fraction>.219 and fraction<.526 else 0
			if fraction>.58 and fraction<=.761 and b.trial>=0:song=1
		last_time=b.time
		journey=b.chap_time
		if b.ended:soft=true
		if b.ultimate>0.:duck=maxf(duck,.113)
	else:
		soft=true
		last_chapter=-1
	if not music:song=-1
	if not effects:zone=-1
	if wanted!=song:
		fades+=1
		wanted=song
	district=zone
	var space=4.7*clampf(duck/.313,.0,1.)
	var gain= -13.75 if song==2 else -14.3 if song==1 else -12.9
	if soft:gain-=4.2
	if music:drift(songs,wanted,gain-space,dt)
	else:hush(songs)
	if effects:drift(beds,district,(-27.8 if soft else -22.3 if song==0 else -27.1)-space,dt)
	else:hush(beds)
