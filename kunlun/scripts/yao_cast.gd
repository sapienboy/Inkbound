extends RefCounted
## Animated paper figures use the same projected scale, weather and lighting as the swordsman.
## The symmetrical animals share their left and right poses. A drawn bow, a split
## claw or a turning dragon needs its own image on both sides of the camera.
const Patrol=preload("res://scripts/patrol.gd")
const MANIFEST="res://assets/yao/manifest.json"
const SHADOW=[
	Vector2.ZERO,Vector2(.69,.37),Vector2(1.1,.83),Vector2(1.09,.72),
	Vector2(.68,.48),Vector2(.98,.42),Vector2(.96,.79),Vector2(.81,.713),
	Vector2(.78,.47),Vector2(1.51,.96),Vector2(.842,.677),Vector2(1.312,1.147),
	Vector2(1.18,.585),Vector2(1.93,2.44),Vector2(1.56,1.21),Vector2(2.284,1.317),
	Vector2(1.02,.682),Vector2(.934,.427),Vector2(.832,.39),Vector2(.661,.437),
	Vector2(.727,.613),Vector2(.796,.419),Vector2(.813,.451),Vector2(.841,.57),
	Vector2(.921,.713),Vector2(.782,.611),Vector2(1.231,1.118),Vector2(1.162,.824),
	Vector2(1.108,.428),Vector2(.947,.512),Vector2(1.123,.633),
	Vector2(2.032,1.115),Vector2(2.216,1.199),Vector2(2.493,1.826),Vector2(1.565,.947),Vector2(1.293,.83),Vector2(.89,.72),
	Vector2(.821,.56),Vector2(1.03,.614),Vector2(.937,.511),Vector2(.64,.46),
	Vector2(.736,.529),Vector2(.94,.457),Vector2(.71,.485),Vector2(.957,.43),
	Vector2(1.23,1.07),Vector2(.721,.516),Vector2(.688,.46),Vector2(.89,.564),
	Vector2(.926,.673),Vector2(1.31,.879),Vector2(1.43,.87),Vector2(1.039,.585),
	Vector2(.897,.794),Vector2(.871,.613),
	Vector2(2.056,1.223),Vector2(1.565,1.191),Vector2(2.083,1.421),
	Vector2(2.88,2.2),Vector2(2.083,1.314),Vector2(1.566,1.096)]
const RECOVERY=[.0,.436,.29,.543,.31,.278,.297,.291,.337,.36,.288,.71,.424,.617,.621,.593,
	.26,.311,.437,.436,.273,.443,.377,.364,.387,.411,.528,.823,.436,.235,.36,.53,.496,.736,.609,.571,.677,
	.411,.431,.398,.551,.583,.372,.514,.612,.412,.515,.647,.543,
	.727,.869,.614,.794,.689,.717,
	.778,.771,.835,.916,.774,.832]
const GUARDIANS=[13,14,15,31,32,33,55,56,57,58,59,60]
const LORD_SCALE=[1.052/2.84,1.036/2.71,1.079/1.296]
var figures={}

var anchors={}
var active_lord=0
var region=-1
var regional={}
var native_casts={}
const PIGMENT=preload("res://shaders/yao.gdshader")

func install(stage):
	var pages=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	for key in pages:
		var id=int(key)
		var data=pages[key]
		var mat=stage.pigment(PIGMENT,false)
		var mesh=QuadMesh.new()
		var bytes=Marshalls.base64_to_raw(data.regions)
		var columns=int(data.dir)*2
		var regions=Image.create_from_data(columns,bytes.size()/(4*columns),false,Image.FORMAT_RGBA8,bytes)
		mat.set_shader_parameter("regions",ImageTexture.create_from_image(regions))
		if id>=34:mat.set_shader_parameter("density",data.density)
		mat.set_shader_parameter("pivot",Vector2(data.w*.5,data.foot))
		mesh.size=Vector2.ONE
		data.erase("regions")
		if data.has("sockets"):data.sockets=Marshalls.base64_to_raw(data.sockets)
		data.key="yao_"+key
		data.mat=mat
		figures[id]=data
		stage.garments.append(mat)
		if id<Patrol.Ink.FIRST and id not in GUARDIANS:mat.set_shader_parameter("sheet",load(data.sheet))
		if id==31:mat.set_shader_parameter("airborne",34.)
		stage.groups.create(stage,data.key,mesh,mat,1 if id in GUARDIANS else 157)

# Native warnings predate the new creatures and do not populate cast_life.
# Follow the actual warning shape, including the commander's longer slam and
# a summoned dog's shorter rush, without writing a second clock to Creature.
func native_warnings(b):
	if native_casts:
		for key in native_casts.keys():
			var cue=native_casts[key]
			var v=cue.unit
			if not v.alive or v.stun>.0 or b.time>cue.end+.89 or b.time<cue.start:
				native_casts.erase(key)
			elif v.kind==b.KING and (v.attack_count!=cue.beat or b.boss_enraged!=cue.enraged):
				native_casts.erase(key)
	for w in b.warnings:
		var v=w.owner
		if v.species or (v.kind==b.KING and v.aspect>=3) or v.stun>.0 or not v.alive:continue
		var start=b.time-w.age
		var end=start+w.life
		var existing=native_casts.get(v.id)
		# Rain and rings contain several staggered hazards. Keep the first
		# impact even after its mark has resolved, never restart the same slam.
		if existing and existing.unit==v and absf(existing.start-start)<.001 and existing.end<=end+.0001:continue
		native_casts[v.id]={"unit":v,"kind":w.kind,"start":start,"end":end,
			"angle":v.yaw if w.kind==b.SLAM else v.pos.direction_to(w.p).angle(),
			"beat":v.attack_count,"enraged":b.boss_enraged}

# Only three of the 18 new non-boss sheets belong to the current district.
# Keep their IDs and small region tables stable, release the texture itself.
func bind_region(index:int):
	if region==index:return
	for id in regional:figures[id].mat.set_shader_parameter("sheet",null)
	regional.clear()
	region=index
	if index<0:return
	for id in Patrol.Ink.GROUPS[index]:regional_sheet(id)
	regional_sheet(Patrol.Ink.CAPTAIN+index)

func regional_sheet(id:int):
	if regional.has(id):return
	var art=figures[id]
	art.mat.set_shader_parameter("sheet",load(art.sheet))
	regional[id]=true

func rest():
	bind_region(-1)
	bind_lord(0)
	native_casts.clear()

func bind_lord(id:int):
	if id==active_lord:return
	if active_lord:
		var previous=figures[active_lord]
		previous.mat.set_shader_parameter("sheet",null)
		previous.mat.set_shader_parameter("veil",false)
	active_lord=id
	if id:figures[id].mat.set_shader_parameter("sheet",load(figures[id].sheet))

func preview_king(stage,position:Vector2,angle:float,smash:float,flash:float,fall:float):
	bind_lord(33)
	var beat=1.-smash/1.352
	var clip="run" if smash<=.0 else "wind" if beat<.733 else "act"
	var progress=fposmod(stage.now*.919,1.) if smash<=.0 else beat/.733 if beat<.733 else (beat-.733)/.267
	place(stage,33,position,angle,clip,progress,.0,1.079*(1.-.781*fall),flash,.0,.34*fall,false)

# With many creatures in the same area, a simultaneous fill can erase
# every silhouette. Keep a single strike bright. Fade only mass impacts.
var crowd_flash=1.
static func flash_gain(b,low:bool)->float:
	if b.active.size()<28:return 1.
	var lit=0
	for v in b.active:
		if v.recoil<=.0 or v.pos.distance_squared_to(b.p)>225.:continue
		lit+=1
		if lit>=16:break
	var gain=.111 if low else .17
	var density=smoothstep(27.,44.,float(b.active.size()))
	return lerpf(1.,gain,density*smoothstep(5.,16.,float(lit)))

func begin(stage,b,low:bool):
	crowd_flash=flash_gain(b,low)
	anchors.clear()
	bind_region(b.chapter%6)
	native_warnings(b)
	# Load just the expected duel sheet and keep a defeated patrol's
	# final frames visible until its body has actually dissolved.
	var next=0
	if b.boss:next=Patrol.figure(b.boss.aspect)
	elif b.remaining<8.:next=Patrol.figure(b.act_index)
	elif b.chapter<6 and not b.patrol.met and b.chap_time>b.Road.duration(b.chapter)*Patrol.FRACTION-7.:
		next=Patrol.Ink.ROYAL+b.chapter
	elif active_lord>=Patrol.Ink.ROYAL:
		for v in b.mobs:
			if v.kind==b.KING and not v.gone:
				next=Patrol.figure(v.aspect)
				break
	bind_lord(next)
	if active_lord:
		var mat=figures[active_lord].mat
		mat.set_shader_parameter("veil",true)
		mat.set_shader_parameter("player",stage.world.xyz(stage.motion.hero,1.222))
		var light=.0
		if b.boss and b.boss_enraged:
			light=.794 if low else .711+.14*sin(b.time*5.441)
		mat.set_shader_parameter("fury",light)
	if low:return
	for a in b.wild_casts:
		if a.shape!=b.MIRAGE or a.start==a.end:continue
		var u=clampf((a.age-a.delay+.084)/.31,.0,1.)
		if u<=.0 or u>=1.:continue
		var art=figures[12]
		var cell=sector(a.heading)
		var mirror=cell>8
		if mirror:cell=16-cell
		var row=art.clips.act[0]+1
		var size=.81 if a.owner.kind==b.KING else .659
		var pos=stage.world.xyz(a.start.lerp(a.end,u),.064)
		var up=Vector3(.0,stage.root,-stage.slope)
		var base=Basis(Vector3.RIGHT,up,Vector3(0.,stage.slope,stage.root))
		var basis=base.scaled_local(Vector3(-size if mirror else size,size,size))
		stage.groups.place(art.key,Transform3D(basis,pos),Color(cell,row,.0,3.+sin(PI*u)*.718))

static func sector(heading:float)->int:
	# First cel faces the camera. Column 4 faces right, column 8 faces away.
	return posmod(roundi(heading*8./PI)+4,16)

func draw(stage,b,v,id:int,outro:float):
	if id>=Patrol.Ink.FIRST and id<Patrol.Ink.ROYAL:regional_sheet(id)
	if id==18 and b.pacts.submerged(v):return
	if v.gone:return
	var cue=native_casts.get(v.id) if id>=28 else null
	if cue and cue.unit!=v:cue=null
	var heading=cue.angle if cue and v.leap<=.0 and b.time<=cue.end+RECOVERY[id] else v.yaw
	var mode="run"
	var u=v.phase
	var age=b.time-(cue.end if cue else v.action_time)
	var collapse=clampf(v.dying/.303,.0,1.)
	if outro>.0 and b.won:collapse=maxf(collapse,smoothstep(.0,.62,outro))
	if collapse>.0 or (v.stun>.0 and v.ridge<0):
		mode="hurt"
		u=collapse if collapse>.0 else .47
	elif (id in [31,32,33] or id>=Patrol.Ink.ROYAL) and b.boss_enraged and v.ward>.0 and v.attack_count==0:
		mode="flare"
		u=clampf((.763-v.ward)/.38,.0,1.)
	elif v.leap>.0:
		mode="act"
		u=1.-v.leap/v.duration
	elif cue and age<.0:
		mode="wind"
		u=clampf((b.time-cue.start)/(cue.end-cue.start),.0,1.)
	elif v.winding>.0 and v.cast_life>.0:
		mode="wind"
		u=1.-v.winding/v.cast_life
	elif id==26 and age>=.0 and age<1.164:
		mode="act"
		u=.371 if age<.911 else .867
	elif age>=.0 and age<RECOVERY[id]:
		mode="act"
		u=age/RECOVERY[id]
	elif v.recoil>.0:
		mode="hurt"
		u=1.-v.recoil/.123
	if id==30 and cue and cue.kind==b.SLAM and mode in ["wind","act"]:
		mode+="2"
	if v.kind==b.KING and mode in ["wind","act"]:
		var variant=posmod(v.attack_count-1,3)
		if id==32:variant=1 if cue and cue.kind==b.SLAM else 0
		elif id in [31,33]:variant=1 if variant==1 else 0
		elif id==15 and variant==1 and v.leap<=.0:
			for a in b.wild_casts:
				if a.owner==v and a.shape==b.VOLCANO:variant=2
		if variant:mode+=str(variant+1)
	var size=v.size*(1.-smoothstep(.34,1.,collapse)*.86)
	if id in [31,32,33]:size*=LORD_SCALE[id-31]
	var lift=v.lift
	var flying=v.kind==b.CROW or id==31
	if flying:lift+=v.eye+.149*sin(stage.now*5.617+v.id)
	var flash=clampf(v.recoil*(4.33 if v.kind==b.KING else 3.07 if v.ridge>=0 else 7.74),.0,1.)
	if v.kind<b.KING:flash*=crowd_flash
	var tint=2. if v.chill>.01 else 1. if v.champion or v.kind==b.KING and b.boss_enraged else .0
	var tilt=collapse*(1.98 if v.id%2 else -1.98)*(.34 if v.kind==b.KING else 1.)
	# Once the kill has resolved, split the actual pose along its exit
	# direction. Keep the corpse pivot on the simulation's arc. Live hit
	# boxes, winding poses and the silhouettes used by the codex stay intact.
	if v.dying>.0 and v.hp<=0 and v.kind!=b.KING:
		var sign_x=1. if v.velocity.x>=0. else -1.
		if stage.reduced:
			tilt=-sign_x*collapse*.21
		else:
			size=v.size*(1.-smoothstep(.39,1.,collapse)*.32)
			tilt=-sign_x*smoothstep(.061,1.,collapse)*.46
			tint=5.+collapse
			flash=sign_x*(1.+clampf(flash,0.,1.)*(1.-smoothstep(.04,.44,collapse)))
	var ground=stage.motion.enemy(v)
	if id==Patrol.Ink.GLIDER and v.alive and age>-.101 and age<.064:
		for a in b.wild_casts:
			if a.owner!=v or a.cancelled():continue
			var amount=smoothstep(-.1,.06,a.age-a.delay-stage.motion.delay)
			ground=a.start.lerp(a.end,amount)
			lift+=.427*sin(amount*PI)
			heading=a.heading
			break
	place(stage,id,ground,heading,mode,u,lift,size,flash,tint,tilt,flying,v.id)

static func socket_delta(pixels:Vector2,scale:float,width:float,density:float)->Vector2:
	# Effect coordinates span 640 units. Sprite pixels span a variable
	# number of texels per metre, including 21, 23 and 27 in the new poses.
	return pixels*scale*(640./(width*density))

func place(stage,id:int,at:Vector2,heading:float,mode:String,u:float,lift:float,scale:float,flash:float,tint:float,tilt:float,flying:bool,serial:int=-1):
	var art=figures[id]
	var cell=sector(heading)
	var mirror=cell>8 and art.dir==9
	if mirror:cell=16-cell
	var frames=art.clips[mode]
	var row=frames[0]+floori(clampf(u,.0,.99999)*frames[1])
	if id==28:scale*=.929
	elif id==30:scale*=.906
	var up=Vector3(0.,stage.root,-stage.slope)
	var pivot=stage.world.xyz(at,lift+.037)
	if serial>=0 and art.has("sockets") and (mode.begins_with("wind") or mode.begins_with("act")):
		var offset=(int(row)*int(art.dir)+cell)*2
		var tip=Vector2(art.sockets[offset]-128,art.sockets[offset+1]-128)
		if mirror:tip.x=-tip.x
		anchors[serial]=stage.project(at,lift+.037)*.4+socket_delta(tip,scale,stage.zoom,float(art.get("density",20.)))
	var basis=Basis(Vector3.RIGHT,up,Vector3(0.,stage.slope,stage.root))
	if tilt!=.0:basis*=Basis(Vector3.BACK,tilt)
	basis=basis.scaled_local(Vector3(-scale if mirror else scale,scale,scale))
	var cutting=tint>=5.
	if cutting and mirror:flash=-flash
	stage.groups.place(art.key,Transform3D(basis,pivot),Color(cell,row,flash,tint))
	if tint>=2.8 and not cutting:return
	var foot=at
	if id==32 and mode in ["wind","act"]:
		foot-=Vector2.from_angle(heading)*(.811 if mode=="act" else .733*smoothstep(.0,.88,u))*scale
	if id==30:
		var lean=.577 if mode=="act" else .473*smoothstep(.0,.95,u) if mode=="wind" else .0
		foot-=Vector2.from_angle(heading)*(.166+lean)*scale
	var shade=.25 if flying or id==15 else .468
	if cutting:shade*=1.-smoothstep(.24,.872,tint-5.)
	if shade>.017:stage.mark(foot,SHADOW[id]*scale,heading,shade)
