extends RefCounted
## Original Blender character, projected on its own transparent orthographic
## plate. There is only one pose and one blade for a given instant.
const Rig=preload("res://scripts/swordplay_rig.gd")
const Cel=preload("res://shaders/swordplay_cel.gdshader")
const Edge=preload("res://shaders/duelist.gdshader")
const MODEL=preload("res://assets/swordplay/duelist.res")
const SILK=preload("res://scripts/silk_actor.gd")
const FIGHT=Vector2(8.6,7.2)
const TITLE=Vector2(6.4,4.)
const HANDS=["gripR","gripL","signL","palm","pinch"]
var rig=Rig.new()
var plate=SubViewport.new()
var camera=Camera3D.new()
var body=Node3D.new()
var board=MeshInstance3D.new()
var dye=ShaderMaterial.new()
var pieces={}
var initialized=false
var portrait=false
var lightweight=false
var above=.0
var actor=0
var chapter=-1
var moment=-1.
var last_mode=""
var mode=""
var phase=.0
var face=.0
var stage_id=-1
var last_change=.0
var tween=.0
var stride=.0
var bank=.0
var from_face=.0
var facing_time=.0
var turn_duration=.0
var destination=.0

static func category(key:String)->int:
	if key.begins_with("arm"):return 1
	if key.begins_with("sash"):return 2
	if key.begins_with("hair"):return 3
	if key.begins_with("skirt"):return 4
	if key=="head":return 5
	if key in HANDS:return 6
	if key=="blade":return 7
	if key=="hat":return 8
	if key=="scroll":return 9
	return 0

func install(stage,small:bool):
	lightweight=small
	plate.name="Brushwork"
	plate.own_world_3d=true
	plate.transparent_bg=true
	plate.render_target_update_mode=SubViewport.UPDATE_DISABLED
	stage.add_child(plate)
	plate.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.current=true
	camera.far=52.
	plate.add_child(body)
	rig.live=true
	rig.parts=MODEL.get_meta("shapes")
	var shared=ShaderMaterial.new()
	shared.shader=Cel
	for key in rig.parts:
		var mesh=MeshInstance3D.new()
		mesh.name=key
		mesh.mesh=rig.parts[key].mesh
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var part=category(key)
		var mat=shared
		if part:
			mat=ShaderMaterial.new()
			mat.shader=Cel
			mat.set_shader_parameter("part",part)
		mesh.material_override=mat
		mesh.visible=false
		rig.mats[key]=mat
		pieces[key]=mesh
		body.add_child(mesh)
	dye.shader=Edge
	dye.set_shader_parameter("ink",plate.get_texture())
	board.mesh=QuadMesh.new()
	board.material_override=dye
	board.name="Swordsman"
	board.visible=false
	stage.add_child(board)

func layout(title:bool):
	if initialized and title==portrait:return
	initialized=true
	portrait=title
	actor=0
	var size=TITLE if title else FIGHT
	above=1.5 if title else 1.8
	var detail=(96. if lightweight else 144.) if title else (28. if lightweight else 40.)
	var pixels=Vector2i((size*detail).round())
	var angle=.416 if title else .478
	var z=sqrt(1.-angle*angle)
	var target=Vector3(0.,z,-angle)*above
	camera.size=size.y
	camera.look_at_from_position(target+Vector3(0.,angle,z)*20.,target)
	plate.size=pixels*(1 if lightweight else 2)
	board.mesh.size=size
	dye.set_shader_parameter("pixel",Vector2.ONE/Vector2(pixels))
	dye.set_shader_parameter("portrait",title)

func submit(stage,at:Vector2,alt:float,scale:float,roll:float,red:float,crowd:float):
	var joints=rig.animate(mode,phase)
	body.basis=Rig.turn(face).scaled(Vector3.ONE*Rig.SCALE)
	for key in pieces:
		var mesh:MeshInstance3D=pieces[key]
		var pose:Transform3D=joints[key]
		var present=pose.origin.y> -32.
		if mesh.visible!=present:mesh.visible=present
		if present:mesh.transform=pose
	var up=Vector3(0.,stage.root,-stage.slope)
	var orient=Basis(Vector3.RIGHT,up,Vector3(.0,stage.slope,stage.root))
	if roll>.0:orient*=Basis(Vector3.BACK,roll)
	board.transform=Transform3D(orient.scaled(Vector3.ONE*scale),stage.world.xyz(at,alt+.037)+orient.y*above*scale)
	board.visible=true
	dye.set_shader_parameter("dusk",stage.dusk)
	dye.set_shader_parameter("struck",red)
	dye.set_shader_parameter("crowd",crowd)
	dye.set_shader_parameter("heat",stage.heat)
	dye.set_shader_parameter("flare",stage.burst)
	plate.render_target_update_mode=SubViewport.UPDATE_ONCE
	var depth=clampf(1.-alt*.71,.36,1.)
	var reach=.0 if mode in Rig.LOOP or mode=="hurt" else sin(PI*phase)
	stage.mark(at+Vector2.from_angle(face)*reach*.109*scale,Vector2(1.028+.29*reach,.554)*scale,face+.179,.484*depth)
	if alt>.11 or absf(roll)>.13:return
	for side in Rig.FEET:
		var sole=rig.contact[side]
		var strength=1.-smoothstep(.0,.126,alt+sole[3]*Rig.SCALE)
		if strength<=.001:continue
		var offset=Vector2(sole[0],sole[1]).rotated(face)*(Rig.SCALE*scale)
		stage.mark(at+offset,Vector2(.304,.153)*scale,face+sole[2],.433*strength)

func title_pose(stage,t:float,at:Vector2):
	layout(true)
	mode="menu"
	phase=fposmod(t/SILK.ORBIT,1.)
	face=-.48
	rig.transition=1.
	submit(stage,at,.0,1.63,.0,.0,.0)

func reset_state(b,t:float):
	actor=b.get_instance_id()
	chapter=b.chapter
	stage_id=-1
	face=b.facing
	moment=t
	stride=b.motion
	mode=""
	phase=0.
	bank=.0
	facing_time=t
	turn_duration=.0
	rig.stride_weight=.0
	rig.begin_change(true)

func motion(b,movement,t:float):
	var restart=actor!=b.get_instance_id() or b.chapter!=chapter or t<moment-.0001 or t-moment>.21
	if restart:reset_state(b,t)
	var dt=clampf(t-moment,.0,.09)
	moment=t
	var active=b.gesture!="" and t<b.gesture_end+(.118 if b.accent==1 else .0)
	var action_age=maxf(.0,t-b.gesture_at)
	var duration=maxf(.016,b.gesture_end-b.gesture_at)
	var contact=.456 if b.emphasis else .379
	var changing=false
	var target=b.bearing
	stride=lerpf(stride,b.motion,1.-exp(-dt*23.))
	var running=stride>(.083 if mode in SILK.STEPS else .171)
	last_mode=mode
	var heading_before=face
	if b.dead:
		mode="hurt"
		phase=.702
		active=false
	elif active:
		mode=b.gesture
		phase=clampf(action_age/duration,.0,1.)
		if b.emphasis and mode in ["spear","palm","seal"]:
			phase=.379*phase/.456 if phase<.456 else .379+(phase-.456)*.621/.544
		changing=stage_id!=b.gesture_id
		stage_id=b.gesture_id
	else:
		if running:
			mode="walk" if stride<(.61 if mode=="walk" else .38) else "run"
			phase=movement.gait
		else:
			mode="idle"
			phase=fposmod(t*.894,1.)
	# Do not flick back to travel for the two or three recovery ticks
	# between attacks. The legs still follow actual distance travelled.
	if active and changing:
		from_face=face
		destination=from_face+angle_difference(from_face,target)
		facing_time=t
		turn_duration=maxf(.073,minf(.153,duration*contact)-action_age)
		turn_duration=maxf(turn_duration,absf(destination-from_face)*.059)
		if mode=="dash":turn_duration=maxf(.082,absf(destination-from_face)*.051)
	if active:
		var fraction=smoothstep(.0,turn_duration,t-facing_time)
		face=lerpf(from_face,destination,fraction)
	elif running and not b.dead and t-b.gesture_end>.096:
		var difference=angle_difference(face,b.travel)
		face+=clampf(difference*(1.-exp(-dt*17.)),-13.6*dt,13.6*dt)
	# Limit angular velocity and also cap a single displayed turn after
	# a long frame. Never jump the torso to face an unrelated new target.
	var turn_step=minf(.319,dt*(21. if mode=="dash" else 18.2))
	face=wrapf(heading_before+clampf(angle_difference(heading_before,face),-turn_step,turn_step),-PI,PI)
	bank=lerpf(bank,clampf(angle_difference(face,b.travel)*.86,-1.,1.) if running else .0,1.-exp(-dt*14.))
	if mode!=last_mode or changing:
		rig.begin_change(restart or last_mode=="")
		last_change=t
		tween=minf(duration*.271,.072) if active else .108
		if mode=="dash":tween=.054
	rig.transition=1. if rig.prior.is_empty() else smoothstep(.0,tween,t-last_change)
	rig.stride_weight=lerpf(rig.stride_weight,smoothstep(.07,.73,stride)*(1. if not active else .782),1.-exp(-dt*19.))
	rig.stride_cycle=movement.gait
	rig.phase_clock=t*(TAU*1.69)
	rig.course=angle_difference(face,b.travel)
	rig.bank_amount=bank

func fight_pose(stage,b,death:float,crowd:float):
	layout(false)
	motion(b,stage.motion,stage.now)
	submit(stage,stage.motion.hero,stage.motion.lift,1.,death*.641,maxf(0.,b.red-.22)*3.,crowd)
