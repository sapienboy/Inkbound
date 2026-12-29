extends RefCounted
## Animated paper figures use the same projected scale, weather and lighting as the swordsman.
## The symmetrical animals share their left and right poses. A drawn bow, a split
## claw or a turning dragon needs its own image on both sides of the camera.
const MANIFEST="res://assets/yao/manifest.json"
const SHADOW=[
	Vector2.ZERO,Vector2(.69,.37),Vector2(1.1,.83),Vector2(1.09,.72),
	Vector2(.68,.48),Vector2(.98,.42),Vector2(.96,.79),Vector2(.81,.713),
	Vector2(.78,.47),Vector2(1.51,.96),Vector2(.842,.677),Vector2(1.312,1.147),
	Vector2(1.18,.585),Vector2(1.93,2.44),Vector2(1.56,1.21),Vector2(2.284,1.317),
	Vector2(1.02,.682),Vector2(.934,.427),Vector2(.832,.39),Vector2(.661,.437),
	Vector2(.727,.613),Vector2(.796,.419),Vector2(.813,.451),Vector2(.841,.57),
	Vector2(.921,.713),Vector2(.782,.611),Vector2(1.231,1.118),Vector2(1.162,.824)]
const RECOVERY=[.0,.436,.29,.543,.31,.278,.297,.291,.337,.36,.288,.71,.424,.617,.621,.593,
	.26,.311,.437,.436,.273,.443,.377,.364,.387,.411,.528,.493]
var figures={}

var anchors={}
var active_lord=0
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
		mat.set_shader_parameter("pivot",Vector2(data.w*.5,data.foot))
		mesh.size=Vector2.ONE
		data.erase("regions")
		if data.has("sockets"):data.sockets=Marshalls.base64_to_raw(data.sockets)
		data.key="yao_"+key
		data.mat=mat
		figures[id]=data
		stage.garments.append(mat)
		if id not in [13,14,15]:mat.set_shader_parameter("sheet",load(data.sheet))
		stage.groups.create(stage,data.key,mesh,mat,1 if id in [13,14,15] else 157)

func begin(stage,b,low:bool):
	anchors.clear()
	# A chapter has at most one lord. Pull its sheet a little before its
	# arrival. Release the previous one instead of keeping all three in VRAM.
	var aspect=b.boss.aspect if b.boss else b.act_index if b.remaining<8. else -1
	var needed=aspect+10 if aspect in [3,4,5] else 0
	if needed!=active_lord:
		if active_lord:figures[active_lord].mat.set_shader_parameter("sheet",null)
		active_lord=needed
		if needed:
			var art=figures[needed]
			art.mat.set_shader_parameter("sheet",load(art.sheet))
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
	if id==18 and b.pacts.submerged(v):return
	var art=figures[id]
	var cell=sector(v.yaw)
	var mirror=cell>8 and art.dir==9
	if mirror:cell=16-cell
	var mode="run"
	var u=v.phase
	var age=b.time-v.action_time
	var collapse=clampf(v.dying/.303,.0,1.)
	if outro>.0 and b.won:collapse=maxf(collapse,smoothstep(.0,.62,outro))
	if collapse>.0 or v.stun>.0:
		mode="hurt"
		u=collapse if collapse>.0 else .47
	elif v.leap>.0:
		mode="act"
		u=1.-v.leap/v.duration
	elif v.winding>.0 and v.cast_life>.0:
		mode="wind"
		u=1.-v.winding/v.cast_life
	elif age>=.0 and age<RECOVERY[id]:
		mode="act"
		u=age/RECOVERY[id]
	elif v.recoil>.0:
		mode="hurt"
		u=1.-v.recoil/.123
	if v.kind==b.KING and mode in ["wind","act"]:
		var variant=posmod(v.attack_count-1,3)
		if variant:mode+=str(variant+1)
	var frames=art.clips[mode]
	var row=frames[0]+floori(clampf(u,.0,.99999)*frames[1])
	var scale=v.size*(1.-smoothstep(.34,1.,collapse)*.86)
	var up=Vector3(0.,stage.root,-stage.slope)
	var lift=v.lift
	var flying=v.kind==b.CROW
	if flying:lift+=v.eye+.149*sin(stage.now*5.617+v.id)
	var pivot=stage.world.xyz(v.pos,lift+.037)
	if art.has("sockets") and (mode.begins_with("wind") or mode.begins_with("act")):
		var offset=(int(row)*int(art.dir)+cell)*2
		var tip=Vector2(art.sockets[offset]-128,art.sockets[offset+1]-128)
		if mirror:tip.x=-tip.x
		anchors[v.id]=stage.project(v.pos,lift+.037)*.4+tip*scale*(32./stage.zoom)
	var basis=Basis(Vector3.RIGHT,up,Vector3(0.,stage.slope,stage.root))
	if collapse>.0:basis*=Basis(Vector3.BACK,collapse*(1.98 if v.id%2 else -1.98))
	basis=basis.scaled_local(Vector3(-scale if mirror else scale,scale,scale))
	var flash=clampf(v.recoil*(4.33 if v.kind==b.KING else 7.74),.0,1.)
	var tint=2. if v.chill>.01 else 1. if v.champion or v.kind==b.KING and b.boss_enraged else .0
	stage.groups.place(art.key,Transform3D(basis,pivot),Color(cell,row,flash,tint))
	stage.mark(v.pos,SHADOW[id]*scale,v.yaw,.25 if flying or id==15 else .468)
