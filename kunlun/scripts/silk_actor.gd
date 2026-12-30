extends RefCounted
## The portrait is a separate, close orthographic performance. Only the
## battle sheets participate in foreground protection, hit flash and echoes.
const INDEX="res://assets/swordplay/deck.json"
const ORBIT=5.
const STEPS=["run","walk","turnL","turnR"]
var pages={}
var tracks={}

func install(stage,echoes_only:bool=false):
	var data=JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	for name in data:
		var page=data[name]
		if echoes_only and not page.clips.has("dash"):continue
		var material=stage.pigment(stage.CAST,false)
		var bytes=Marshalls.base64_to_raw(page.regions)
		var table=Image.create_from_data(int(page.dir)*3,int(page.rows),false,Image.FORMAT_RGBA8,bytes)
		material.set_shader_parameter("regions",ImageTexture.create_from_image(table))
		material.set_shader_parameter("anchor_px",Vector2(page.pivot[0],page.pivot[1]))
		material.set_shader_parameter("density",page.density)
		material.set_shader_parameter("sheet",load(page.sheet))
		var portrait=page.clips.has("menu")
		material.set_shader_parameter("hero_priority",-1. if portrait else .0)
		if not portrait:stage.hero_sheets.append(material)
		stage.garments.append(material)
		var plane=QuadMesh.new()
		plane.size=Vector2.ONE
		stage.groups.create(stage,name,plane,material,1 if portrait else 6)
		page.erase("regions")
		page.contacts=Marshalls.base64_to_raw(page.contacts)
		pages[name]=page
		for clip in page.clips:
			var track=page.clips[clip]
			tracks[clip]=[name,int(track[0]),int(track[1]),int(page.dir)]

# Movement, wind-up and hit timing are read from the simulation. No additional
# clock, target interpolation or random draw is needed on the rendering side.
static func motion(b)->String:
	if b.pose!="run":return b.pose
	if b.motion<.54:return "walk"
	var delta=angle_difference(b.facing,b.travel)
	return ("turnL" if delta>.0 else "turnR") if absf(delta)>.335 else "run"

static func timing(b,progress:float)->float:
	# The third spear, palm or talisman has a longer preparation than the
	# first two. Stretch just the wind-up to keep the cel on the impact tick.
	if b.pose in ["spear","palm","seal"] and b.wave_count>0 and b.wave_count%3==0:
		if progress<=.456:return progress*.379/.456
		return .379+(progress-.456)*.621/.544
	return progress

func place(stage,pos:Vector2,angle:float,clip:String,phase:float,lift:float,size:float,flash:float,ink:float,roll:float):
	var frame=tracks[clip]
	var column=posmod(roundi(angle*frame[3]/TAU),frame[3])
	var u=clampf(phase,.0,.99999)
	var loop=clip in STEPS or clip in ["idle","menu"]
	# Avoid dropping exact frame boundaries such as (1.45/5)*100.
	var cel=mini(frame[2]-1,floori(u*frame[2]+.000001)) if loop else roundi(u*(frame[2]-1))
	if clip=="seal":
		# The hand-held paper disappears on the exact release tick, even when
		# rounding the nearest pose would have released it one frame early.
		var release=roundi(.379*(frame[2]-1))
		cel=mini(cel,release-1) if u<.379 else maxi(cel,release)
	var row=frame[1]+cel
	var up=Vector3(.0,stage.root,-stage.slope)
	var axis=Basis(Vector3.RIGHT,up,Vector3(.0,stage.slope,stage.root))
	if roll!=.0:axis*=Basis(Vector3.BACK,roll)
	var pivot=stage.world.xyz(pos,lift+.037)
	var tr=Transform3D(axis.scaled(Vector3.ONE*size),pivot)
	stage.groups.place(frame[0],tr,Color(column,row,flash,ink))
	if ink>=2.8:return
	var reach=.0 if clip in STEPS or clip in ["idle","menu","hurt"] else sin(PI*phase)
	var depth=clampf(1.-lift*.71,.36,1.)
	var footprint=pos+Vector2.from_angle(angle)*reach*.109*size
	stage.mark(footprint,Vector2(1.028+.29*reach,.554)*size,angle+.179,.484*depth)
	# The broad body shadow stays behind while a moving boot lifts. These two
	# small contact shadows use the actual baked soles, including the cut step.
	if lift>.11 or absf(roll)>.13:return
	var contacts=pages[frame[0]].contacts
	var direction=column*TAU/frame[3]
	for i in 2:
		var at=row*8+i*4
		var strength=1.-smoothstep(.0,.126,lift+(contacts[at+3]-128)*.0134)
		if strength<=.001:continue
		var offset=Vector2(contacts[at]-128,contacts[at+1]-128).rotated(direction)*(.01*size)
		var heading=(contacts[at+2]-128)*.01+direction
		stage.mark(pos+offset,Vector2(.304,.153)*size,heading,.433*strength)

func demonstrate(stage,t:float,pos:Vector2,size:float):
	place(stage,pos,.0,"menu",fposmod(t/ORBIT,1.),.0,size,.0,.0,.0)
