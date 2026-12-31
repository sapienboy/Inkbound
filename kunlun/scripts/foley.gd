extends Node
## Movement, impact, danger and free accents have separate voice budgets. Never
## admit a skill by stealing a boss warning. Cosmetic randomness is isolated here.
const Gear=preload("res://scripts/loadout.gd")
static var SOUND={
 "hit":"impact","kill":"fall","hurt":"damage","slash":"draw","find":"gift",
 "bolt":"thunder","arc":"crystal","ghost":"dash","sunder":"ripcut","scar":"blade",
 "ring":"gong","ice":"crystal","summon":"quake","feather":"wing","flame":"fire",
 "ember":"fire","ult"+str(Gear.BARE):"ult0","pierce":"spear","tag":"seal","crag":"quake",
 "lotus":"fire","splash":"gem","crosscut":"blade","wingcut":"wing","ward":"dispel"}
const HOLD={"sealburst":6.5,"rebound":3.8,"impact":.106,"thunder":.222,"fall":.216,"draw":.118,"blade":.194,"fire":.31,
 "gong":.373,"dash":.126,"crystal":.244,"plate":.189,"finish":.226,"gift":.273,"roar":.46,
 "quake":.346,"block":.17,"wing":.22,"ripcut":.168,"alarm":.357,"pulse":.458,
 "chain":.286,"seal":.171,"chop":.184,"gem":.243,"stone":.29}
const COMMON=["ui","sealburst","counteredge","stamp","unfold","rebound","draw","impact","fall","damage","dash","wing","blade","thunder","gift","quake",
 "crystal","fire","gong","spear","palm","seal","bow","gem","chop","wind","seed","chain","stone",
 "roar","umbrella","pulse","draw2","draw3","impact2","impact3","plate","finish","block","windup",
 "breakseal","alarm","icepath","bamboo","redmaple","stream","stomp","ripcut","rage","dispel","vanish"]
const PAIRS=preload("res://scripts/resonance.gd").STINGS
const SEALS=["tidecall","tidedraw","tidecut0","tidecut1","tidecut2"]
const PATROL_STRIKE=23
const BODY=24
const RESOLVE=25
const CUTS={
	"cleave_edge":-10.6,"cleave_edge2":-10.6,"cleave_edge3":-10.6,"cleave_fan":-8.2,
	"cleave_many":-10.8,"cleave_return":-7.3,"cleave_sheathe":-7.6,"cleave_rise":-7.3,
	"cleave_hundred":-9.2,"cleave_thousand":-7.4}
var edge_variant=0
const ATTACK_GAP=.205
const FOOT=["powder","twigs","puddle","stone","leaves","snow","gravel","wood"]
const GAIN={"tidecall":-8.1,"tidedraw":-7.1,"tidecut0":-10.4,"tidecut1":-10.6,"tidecut2":-10.8,
 "unfold":-14.7,"stamp":-10.4,"rebound":-10.7,"sealburst":-9.4,"counteredge":-4.9,"spear":-11.1,"damage":-4.4,"finish":-9.3,"plate":-12.556,"impact":-11.2,"fall":-15.3,"alarm":-5.9,
 "draw":-9.2,"dash":-7.71,"quake":-10.5,"fire":-13.3,"gong":-15.8,"crystal":-15.2,
 "ui":-8.8,"gift":-9.3,"wing":-12.9,"gem":-12.9,"breakseal":-5.39,"vanish":-5.7,
 "windup":-10.8,"dispel":-6.3,"rage":-6.6,"roar":-13.8,"ripcut":-10.2}
var track_time=-1.
var voices=[]
var streams={}
var recent={}
var last_variant={}
var noise=RandomNumberGenerator.new()
var score=preload("res://scripts/score.gd").new()
var active_weight=.0
var foot_alt=0
var input_tag=0
var rendered=0
var cues=0
var busy=false
var hero=0
var record=[]
var logging=false

static func _static_init():
	SOUND.make_read_only()

func acquire(name_:String):
	var path="res://assets/sound/"+name_+".wav"
	streams[name_]=load(path)

func _ready():
	add_child(score)
	noise.seed=171
	for x in COMMON+PAIRS+SEALS:acquire(x)
	for key in CUTS:acquire(key)
	for id in Gear.BARE:
		acquire("ult"+str(id))
		if id>=18:acquire("charm"+str(id))
	for i in 6:
		acquire("lord"+str(i))
		acquire("patrol"+str(i))
		acquire("patrol_hit"+str(i))
	for key in FOOT:
		for i in 2:acquire("foot_"+key+str(i))
	for i in RESOLVE+1:
		var v=AudioStreamPlayer.new()
		voices.append(v)
		add_child(v)

func hush():
	for v in voices:v.stop()
	recent.clear()
	last_variant.clear()
	busy=false
	active_weight=.0

func retire():
	# Stop the mixer before freeing the owning scene. The Windows output
	# thread holds the previous buffer for at least one more audio callback.
	hush()
	score.stop_all()
	for player in voices+score.songs+score.beds:
		player.stream=null

func _exit_tree():
	hush()
	score.stop_all()

func select_voice(key:String,now:float):
	if key in CUTS:
		if key in ["cleave_return","cleave_sheathe","cleave_rise","cleave_hundred","cleave_thousand"]:return RESOLVE
		if recent.get("cleave_many",-1.)+.28>now:return -1
		return BODY
	if key.begins_with("ult"):return 0 if not voices[0].playing else 1 if not voices[1].playing else int(rendered%2)
	if key=="damage":return 2
	if key in ["ui","stamp","unfold"]:return 3
	if key in ["rebound","sealburst"]:return 19
	# One bounded texture at a time for reactions. Sword retrieval may
	# finish ringing while the first stroke lands. Neither borrows alarms.
	if key.begins_with("bind"):
		if recent.get("pair",-1.)+.372>now:return -1
		recent["pair"]=now
		return 20
	if key in ["tidecall","tidedraw"]:return 21
	if key.begins_with("tidecut"):return 22
	# A peacock fan is one impact, even though it paints five overlapping
	# feathers. Staggered waves (and the spinner's .246s cuts) each sound.
	if key.begins_with("patrol_hit"):
		if recent.get("patrol_impact",-1.)+ATTACK_GAP>now:return -1
		recent["patrol_impact"]=now
		return PATROL_STRIKE
	if key.begins_with("patrol"):return 7
	if key=="counteredge":return 6
	if key in ["alarm","windup"]:return 4 if key=="alarm" else 5
	if key in ["vanish","rage","breakseal","dispel"] or key.begins_with("lord"):
		return 6 if key in ["breakseal","dispel"] else 7
	if key.begins_with("foot_"):return 8+foot_alt
	if key in ["impact","plate","finish"]:
		if recent.get("contact",-1.)+.073>now and key=="impact":return -1
		recent["contact"]=now
		input_tag=(input_tag+1)%3
		return 10+input_tag
	if key in ["dash","bamboo","redmaple","icepath","stream","stomp"]:return 13
	if key in ["draw","spear","palm","seal"]:return 14
	var gap=.091 if key.begins_with("charm") else .076 if busy else .048
	if recent.get("accent",-1.)+gap>now:return -1
	for i in range(15,19):
		if not voices[i].playing:
			recent["accent"]=now
			return i
	return -1

func play(id:String):
	var k=SOUND.get(id,id)
	if not streams.has(k):return
	var now=track_time if track_time>=0. else Time.get_ticks_usec()*.000001
	if recent.get(k,-10.)+HOLD.get(k,.087)>now:return
	var i=select_voice(k,now)
	if i<0:return
	recent[k]=now
	var v=voices[i]
	var sample=k
	if k=="cleave_edge":
		sample=["cleave_edge","cleave_edge2","cleave_edge3"][edge_variant]
		edge_variant=(edge_variant+1)%3
	if k in ["impact","draw"]:
		var n=(last_variant.get(k,2)+1+noise.randi_range(0,1))%3
		last_variant[k]=n
		if n>0:sample=k+str(n+1)
	v.stream=streams[sample]
	var level=GAIN.get(k,-8.2 if i<2 else -20.62 if i in [8,9] else -12.1 if i>=15 else -9.88)
	if i==20:level=-9.65
	if i==PATROL_STRIKE:level=-8.15
	if i==RESOLVE or i==BODY:
		level=CUTS[k]
		if busy:level-=.61 if i==RESOLVE else 1.24
	elif busy and i!=21:level-=2.74 if i>=15 or i in [8,9] else 1.4 if i>=10 and i<=12 else .0
	if (active_weight>0. or recent.get("damage",-1.)+.32>now or recent.get("alarm",-1.)+.23>now) and i>=15:level-=2.48
	# Keep the wet and low tail behind alarms and incoming damage. This
	# attenuates only presentation layers, never the original warning.
	if i in [BODY,RESOLVE] and (recent.get("damage",-1.)+.29>now or recent.get("alarm",-1.)+.208>now):
		level-=4.4
	if i==7 and (k.begins_with("lord") or k.begins_with("patrol")):level=-5.9
	if k.begins_with("charm"):level+=1.51
	if i==RESOLVE or k=="cleave_many":score.shade(.136 if i==BODY else .228)
	if i<3 or i==6 or i==7 or i==21 or k=="alarm":
		score.shade(.46 if key_is_major(k) else .239)
		if i>=2:cues+=1
	v.volume_db=level
	v.pitch_scale=1. if i<8 or i>=PATROL_STRIKE else noise.randf_range(.942,1.068)
	v.play()
	if logging:record.append([now,sample,v.volume_db,v.pitch_scale,i])
	rendered+=1

func key_is_major(k:String)->bool:
	return k in ["rage","breakseal","vanish","damage"] or k.begins_with("lord") or (k.begins_with("patrol") and not k.begins_with("patrol_hit"))

func events(b,accent:String=""):
	busy=b.ultimate>0. or b.kit.picked.size()>16
	active_weight=maxf(.0,active_weight-1./60.)
	# The killing stroke owns the accent, even with a hundred foes in the same frame.
	for key in ["hurt","breakseal","ward","alarm","vanish","rage","sealburst","rebound","finish","plate","block"]:
		if b.sounds.has(key):play(key)
	for key in b.sounds:
		if key in ["hurt","breakseal","ward","alarm","vanish","rage","sealburst","rebound","finish","plate","block"]:continue
		if key=="hit" and (b.sounds.has("plate") or b.sounds.has("finish")):continue
		if key=="foot":
			var terrain=b.terrain_cut.under
			var chapter=b.chapter%6
			var name_=["snow","twigs","leaves","gravel","stone","powder"][chapter]
			if terrain==6:name_="wood"
			elif terrain==2 or terrain==3:name_="powder" if chapter in [0,5] else "puddle"
			elif terrain==1 or terrain==5:name_="stone" if chapter==4 else "gravel"
			foot_alt=1-foot_alt
			play("foot_"+name_+str(foot_alt))
		else:play(key)
	if b.sounds.has("hurt") or b.sounds.has("breakseal"):active_weight=.322
	if accent and not b.dead:play(accent)
