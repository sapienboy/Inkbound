extends Node3D
const Batch=preload("res://scripts/batches.gd")
const Rig=preload("res://scripts/actor_rig.gd")
const TILE=preload("res://shaders/lacquer.gdshader")
const SNOW=preload("res://shaders/courtyard.gdshader")
const CAST=preload("res://shaders/cast.gdshader")
const STAMP=preload("res://shaders/stamp.gdshader")
const STOCK=preload("res://assets/sumi.png")
const NAMES=["bridge"]
var world
var lens=Camera3D.new()
var day=DirectionalLight3D.new()
var groups=Batch.new()
var atlas
var weather=[]
var garments=[]
var hero_sheets=[]
var motion=preload("res://scripts/render_motion.gd").new()
var artist
var silk=preload("res://scripts/silk_actor.gd").new()
var beasts=preload("res://scripts/yao_cast.gd").new()
var sun
var snow
var tint


var sunshade
var centre=Vector2.ZERO
var eye=Vector2.ZERO
var zoom=32.
var slope=.478
var root=sqrt(1.-slope*slope)
var now=0.
var focus=0.
var dusk=.15
const Layout=preload("res://scripts/district_layout.gd")
var layout=Layout.new()
var birds=preload("res://scripts/waterfowl.gd").new()
var wind=preload("res://scripts/season_motion.gd").new()
var accents=[]
var under_stone={}
var banks=preload("res://scripts/revetment.gd").new()
var soil=preload("res://scripts/footpaths.gd").new()
var grove=preload("res://scripts/grove.gd").new()
var climate=preload("res://scripts/seasons.gd").new()
var district=0
var reduced=false
var season_clock=.0
var lamps=[]
var banner=false
var burst=Vector2.ZERO
var heat=.0
var nearby=[]
var ink_ground=[]
var fixed_lamps=[]
var fixed_counts={}
var fixed_zone=-1
var last_cell=Vector2i(-1000,-1000)
var canopy
var shadow

func pigment(shader:Shader,is_scenery:bool=true)->ShaderMaterial:
	var m=ShaderMaterial.new()
	m.shader=shader
	if is_scenery:
		m.set_shader_parameter("rice",STOCK)
		if shader==TILE:m.set_shader_parameter("deck",preload("res://assets/pixels/deck.png"))
		weather.append(m)
	return m

func setup(valley,live:bool=false,small:bool=false):
	world=valley
	climate.setup()
	add_child(lens)
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect=Camera3D.KEEP_WIDTH
	lens.far=135.
	lens.near=.08
	lens.current=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("d4dbd6")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	lens.environment=env
	add_child(day)
	day.shadow_enabled=true
	day.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	day.directional_shadow_max_distance=82.
	day.shadow_bias=.064
	day.shadow_normal_bias=1.05
	day.look_at_from_position(climate.AZIMUTH[0],Vector3.ZERO)
	var land=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(354,354)
	land.mesh=plane
	snow=pigment(SNOW)
	snow.set_shader_parameter("bed",climate.snow[0])
	snow.set_shader_parameter("road",preload("res://assets/pixels/ground.png"))
	snow.set_shader_parameter("ice",preload("res://assets/pixels/water.png"))
	snow.set_shader_parameter("crystal",preload("res://assets/seasons/glacier.png"))
	install_pieces()
	soil.setup(self)
	banks.setup(self)
	for m in world.props:
		if m[0]!="reed":continue
		var support=world.block(m[1],.052)
		if support and support.kind=="deity":under_stone[m[1]]=true
	birds.setup(self)
	wind.setup(self)
	land.material_override=snow
	snow.set_shader_parameter("bridge_y",world.BRIDGE.y)
	snow.set_shader_parameter("half_map",Layout.HALF)
	snow.set_shader_parameter("border_limit",world.LIMIT)
	snow.set_shader_parameter("watershed",layout.sheet(0))
	land.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(land)
	var rock=pigment(TILE)
	var flame=pigment(TILE)
	flame.set_shader_parameter("lantern",true)
	sunshade=pigment(TILE)
	sunshade.set_shader_parameter("enemy",true)
	tint=pigment(TILE)
	tint.set_shader_parameter("paper_actor",true)
	for k in NAMES:
		var m=load("res://assets/mesh/"+k+".res")
		var mat=flame if k in ["lamp","pavilion","bridge","gate"] else rock
		groups.create(self,k,m,mat,384 if k=="reed" else 64,k!="reed")
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/atlas.json"))
	for k in atlas:
		if k in ["silk","hound","bird","queen","moon","king"]:continue
		var data=atlas[k]
		for idx in data.sheets.size():
			var sheet=load(data.sheets[idx])
			var mat=pigment(CAST,false)
			mat.set_shader_parameter("sheet",sheet)
			mat.set_shader_parameter("frame_size",Vector2(data.w/sheet.get_width(),data.h/sheet.get_height()))
			garments.append(mat)
			var square=QuadMesh.new()
			square.size=Vector2(data.w,data.h)/20.
			groups.create(self,k+str(idx),square,mat,157)
	if live:enable_live(small)
	silk.install(self,artist!=null)
	beasts.install(self)
	var quad=PlaneMesh.new()
	quad.size=Vector2(2.,2.)
	groups.create(self,"shadow",quad,pigment(STAMP,false),755,false)
	groups.create(self,"sword",load("res://assets/mesh/sword.res"),tint,230,false)

func enable_live(small:bool):
	if artist or DisplayServer.get_name()=="headless":return
	artist=preload("res://scripts/duelist.gd").new()
	artist.install(self,small)

func look(at:Vector2,width:float,height_ratio:float,height:float=0.):
	eye=at
	zoom=width
	slope=height_ratio
	root=sqrt(1.-slope*slope)
	focus=height
	var target=Vector3(at.x,height,-at.y)
	lens.size=width
	lens.look_at_from_position(target+Vector3(0.,slope,root)*54.,target)
	day.directional_shadow_max_distance=68. if banner else 82.

func project(p:Vector2,z:float=0.)->Vector2:
	if not banner and motion.smooth and p==motion.raw:p=motion.hero
	var diff=p-eye
	return Vector2(800.,450.)+Vector2(diff.x,-diff.y*slope-(z+world.terrain(p)-focus)*root)*(1600./zoom)

func mark(at:Vector2,s:Vector2,a:float=.0,strength:float=.37,kind:Color=Color("112031")):
	var tr=Transform3D(Basis(Vector3.UP,a).scaled_local(Vector3(s.x,1.,s.y)),world.xyz(at,.026))
	var d=at-world.BRIDGE
	if absf(d.x)<3.4 and absf(d.y)<6.:
		tr.basis=Basis(Vector3.RIGHT,atan(-d.y*.07666))*tr.basis
	kind.a=strength
	groups.place("shadow",tr,kind)

func prop(k:String,p:Vector2,a:float,s:float,z:float=.0):
	if not banner and scenery(k,p,a,s):return
	var base=Vector3(p.x,z,-p.y)
	var fade=.0
	if not banner and k in ["gate","plum","cedar","canopy","pavilion","deity"]:
		var depth=centre.y-p.y
		var width=5.58 if k=="gate" else 4.77
		fade=(1.-smoothstep(width*s,width*s+1.86,absf(p.x-centre.x)))*smoothstep(-.067,2.15,depth)*(1.-smoothstep(12.*s,19.*s,depth))
	groups.place(k,Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*s),base),Color(fade,1. if k=="bridge" else .0,0.,1.))
	if k!="reed":
		var f=float({"gate":3.64,"cedar":2.45,"deity":4.33,"plum":2.44,"canopy":2.28,"relic":1.19,"rock":1.73,"pavilion":2.85}.get(k,.929))*s
		if k!="bridge":
			mark(p,Vector2(f,f*.69),-.166,.326)
		if k=="lamp":lamps.append([p,1.96*s])

func stage():
	lamps.clear()
	accents.clear()
	if banner:
		fixed_zone=-1
		for row in [
			["gate",-3.3,7.8,.0,.76],["plum",6.884,-2.976,2.13,1.116],["cedar",6.77,4.72,-1.06,1.28],
			["deity",1.39,8.66,.0,.648],["lamp",4.774,.291,.18,.759],["lamp",-3.54,5.17,.45,.742],
			["rock",-2.578,1.769,.12,.65],["rock",4.816,-.34,.116,.625],["rock",4.032,3.88,.28,.735],
			["rock",3.56,-2.832,2.416,.64],["canopy",-8.613,-3.066,.07,1.57],
			["cedar",-5.26,2.45,.615,1.218],["stele",-7.314,-2.873,.17,.878],
			["reed",2.134,2.79,.0,1.326],["reed",3.16,.643,.0,1.02],["reed",-1.7,1.118,.0,.976]]:
			scenery(row[0],Vector2(row[1],row[2]),row[3],row[4])
		return
	var cell=Vector2i((eye/8.).floor())
	# Stationary brushwork remains in the same MultiMesh slots until the
	# next camera cell. Nearby occluders still dissolve at simulation speed.
	if cell!=last_cell or fixed_zone!=climate.zone:
		last_cell=cell
		fixed_zone=climate.zone
		nearby.clear()
		ink_ground.clear()
		var midpoint=(Vector2(cell)+Vector2(.5,.5))*8.
		for i in range(-4,5):
			for j in range(-5,5):
				nearby.append_array(world.sections.get(cell+Vector2i(i,j),[]))
		for m in nearby:
			var p:Vector2=m[1]
			var delta=p-midpoint
			if absf(delta.x)>28. or delta.y>31. or delta.y< -39.:continue
			if m[0] in ["bridge","gate","cedar","plum","canopy","pavilion","relic","deity"] or m[0]!="reed" and absf(delta.x)<16. and delta.y<7. and delta.y> -35.:
				ink_ground.append(m)
				continue
			prop(m[0],p,m[2],m[3])
		fixed_counts=groups.counts.duplicate()
		fixed_lamps=lamps.duplicate()
	else:
		for key in fixed_counts:
			if fixed_counts[key]>0:groups.counts[key]=fixed_counts[key]
		lamps.append_array(fixed_lamps)
	for m in ink_ground:
		var p:Vector2=m[1]
		var diff=p-eye
		if absf(diff.x)>zoom*.516+5.3 or diff.y>zoom*.625+5. or diff.y< -zoom*.625-11.:continue
		prop(m[0],p,m[2],m[3])
		if m[0]=="bridge":
			for s in [-1.,1.]:
				for t in [-1.,1.]:lamps.append([p+Vector2(s*3.36,t*6.),2.028])


# Static tint and shadow settings otherwise fan out to every material
# on every frame. The uniforms that actually move still update each draw.
var lighting_ready=false
var prev_sun=Vector3.ZERO
var prev_sky=Vector3.ZERO
var prev_shadow=-1.
var prev_glow=-1.
var prev_fire=Vector2.INF
var prev_tide=-1.
var prev_wind=-1.
var prev_portrait=false

func begin(t:float,anchor:Vector2,is_title:bool=false,bustle:float=.0):
	banner=is_title
	now=t
	centre=anchor
	groups.begin()
	var region=world.closest(anchor,[],true)
	var update=climate.adjust(0 if banner else district,t,reduced,banner)
	var z=climate.zone
	season_clock=climate.time
	var slope_light=smoothstep(25.,66.,-anchor.y)*.24+smoothstep(16.,61.,-anchor.x)*.257
	dusk=.115 if banner else clampf(climate.shade+slope_light*(1.-climate.shade),.0,.94)
	var sun_hue=Vector3(climate.tint.r,climate.tint.g,climate.tint.b)
	var sky_hue=Vector3(climate.haze.r,climate.haze.g,climate.haze.b)
	if update:
		grove.season(z,sprites)
		snow.set_shader_parameter("watershed",layout.sheet(z))
		snow.set_shader_parameter("bed",climate.snow[z])
		day.look_at_from_position(climate.AZIMUTH[z],Vector3.ZERO)
	var reset=not lighting_ready or update or prev_portrait!=banner
	var colors=reset or prev_sun!=sun_hue or prev_sky!=sky_hue
	var shadows=reset or dusk!=prev_shadow
	var flames=reset or heat!=prev_glow or heat>0. and prev_fire!=burst
	var flash=reset or climate.light!=prev_tide
	var moving=reset or climate.wind!=prev_wind
	for mat in weather:
		mat.set_shader_parameter("eye",eye)
		mat.set_shader_parameter("center",centre)
		mat.set_shader_parameter("moment",season_clock)
		if shadows:mat.set_shader_parameter("dusk",dusk)
		if flash:mat.set_shader_parameter("storm",climate.light)
		if colors:
			mat.set_shader_parameter("district",z)
			mat.set_shader_parameter("sun_hue",sun_hue)
			mat.set_shader_parameter("sky_hue",sky_hue)
			mat.set_shader_parameter("portrait",1. if banner else .0)
	snow.set_shader_parameter("altar",world.sites[region])
	if flames:
		snow.set_shader_parameter("flare",burst)
		snow.set_shader_parameter("flare_amount",heat)
	for mat in painted:
		mat.set_shader_parameter("care",centre)
		mat.set_shader_parameter("time_s",season_clock)
		if shadows:mat.set_shader_parameter("evening",dusk)
		if flames:
			mat.set_shader_parameter("fire",burst)
			mat.set_shader_parameter("strength",heat)
		if moving:mat.set_shader_parameter("wind",climate.wind)
		if flash:mat.set_shader_parameter("storm",climate.light)
		if colors:
			mat.set_shader_parameter("portrait_mode",banner)
			mat.set_shader_parameter("pitch",root/slope)
			mat.set_shader_parameter("district",z)
			mat.set_shader_parameter("sun_hue",sun_hue)
			mat.set_shader_parameter("sky_hue",sky_hue)
	if shadows or flames:
		for mat in garments:
			if shadows:mat.set_shader_parameter("dusk",dusk)
			if flames:
				mat.set_shader_parameter("flare",burst)
				mat.set_shader_parameter("flash",heat)
	lighting_ready=true
	prev_portrait=banner
	prev_sun=sun_hue
	prev_sky=sky_hue
	prev_shadow=dusk
	prev_glow=heat
	prev_fire=burst
	prev_tide=climate.light
	prev_wind=climate.wind
	banks.show(self)
	wind.time=season_clock
	stage()
	soil.place(self)
	birds.swim(self)
	wind.show(self,bustle)

func sprite(k:String,p:Vector2,a:float,clip:String,f:float,lift:float=.0,s:float=1.,flash:float=0.,ink:float=0.,roll:float=.0):
	if k=="silk":
		silk.place(self,p,a,clip,f,lift,s,flash,ink,roll)
		return
	if k=="hound" or k=="bird":
		var mode="act" if clip=="leap" else "wind" if clip=="stalk" else clip
		beasts.place(self,28 if k=="hound" else 29,p,a,mode,f,lift,s,flash,ink,roll,k=="bird")
		return
	var art=atlas[k]
	var slot=art.clips[clip]
	var column=posmod(roundi(a*art.dir/TAU),int(art.dir))
	var row=slot[1]+floori(clampf(f,0.,.99999)*slot[2])
	var up=Vector3(0.,root,-slope)
	var pivot=world.xyz(p,lift+.037)+up*((art.foot-art.h*.5)*s/20.)
	var basis=Basis(Vector3.RIGHT,up,Vector3(0.,slope,root))*Basis(Vector3.BACK,roll)
	groups.place(k+str(int(slot[0])),Transform3D(basis.scaled(Vector3.ONE*s),pivot),Color(column,row,flash,ink))
	if ink<2.8:
		var span=.58 if k=="silk" else .385
		mark(p,Vector2(1.08,span)*s,.13 if k=="silk" else a,.486 if k!="bird" else .246)

func king(pos:Vector2,a:float,f:float,flash:float=0.,fall:float=.0):
	beasts.preview_king(self,pos,a,f,flash,fall)

func demonstrate(t:float,position:Vector2,size:float):
	silk.demonstrate(self,t,position,size)

func showcase(t:float):
	banner=true
	for mat in hero_sheets:mat.set_shader_parameter("hero_priority",-.1)
	district=0
	var pos=Vector2(-1.26,-2.68)
	look(pos-Vector2(280.,-250./.416)*15.697/1600.,15.697,.416,world.terrain(pos))
	heat=.0
	motion.invalidate()
	begin(t,pos,true)
	if artist:artist.title_pose(self,t,pos)
	else:demonstrate(t,pos,1.63)
	groups.end()

func fight(b,low:bool=false,outro:float=0.,mix_weight:float=1.):
	banner=false
	motion.sample(b,mix_weight)
	district=posmod(b.chapter,6)
	var crowd=smoothstep(28.,86.,float(b.mobs.size()))
	for mat in hero_sheets:mat.set_shader_parameter("hero_priority",crowd)
	reduced=low
	var f=b.time-motion.delay+outro*.49
	var at=motion.hero+Vector2(.0,1.517)
	if not low:
		at+=Vector2(sin(f*51.7),cos(f*43.1))*.101*motion.shake
		if b.won and b.boss:at+=(b.boss.pos-b.p)*.36*smoothstep(.0,.95,outro)
	# Keep the center steady for pixel animation, with a restrained zoom on the large finishers.
	var wide=32.0
	if not low:
		wide+=(1.042*sin(PI*b.ultimate/1.64) if b.volley.size()<4 else .453*smoothstep(.0,1.,b.time-b.last_cast_time)*clampf(b.ultimate/1.12+b.volley.size()-1-b.chain_index,.0,1.))-motion.shake*.32
		if b.won:wide-=3.82*smoothstep(.0,.95,outro)
	look(at,wide,.478,world.terrain(motion.hero))
	burst=b.origin
	heat=0.
	if b.ultimate>0. and b.ultimate_id==4:
		heat=.414*sin(b.ultimate*PI/1.64)
	elif not b.fire.is_empty():
		burst=b.fire[-1].p
		heat=.29
	begin(f,motion.hero,false,crowd)
	var crowded=b.kit.picked.size()>10 or b.events.size()>67
	for e in b.fire:
		var alpha=clampf(minf(e.age*8.,(e.life-e.age)*3.),.0,1.)
		var r=e.r
		if crowded and b.ultimate_id!=4:alpha*=.477
		mark(e.p,Vector2(r,r)*1.225,.0,alpha*(.384 if b.fire.size()<10 else .218),Color("a13920"))
		mark(e.p,Vector2(r,r)*.85,.0,alpha*.373,Color("fb8834"))
	if not low:
		var budget=0
		for i in range(b.marks.size()-1,-1,-1):
			var m=b.marks[i]
			if m.p.distance_squared_to(b.p)>228.:continue
			if budget>=39 and m.radius>.212:continue
			budget+=1
			var a=.19*clampf((3.92-m.age)*.53,.0,1.)
			mark(m.p,Vector2(m.radius*1.47,m.radius*.77),m.a,a)
	beasts.begin(self,b,low)
	for v in b.mobs:
		var q=v.pos-eye
		if absf(q.x)>wide*.53+2.5 or q.y<-.628*wide-4.7 or q.y>.628*wide+3.1: continue
		var id=34+v.ridge if v.ridge>=0 else v.species if v.species>0 else 28+v.kind
		if v.kind==b.KING:id=(10 if v.aspect>=3 else 31)+v.aspect
		beasts.draw(self,b,v,id,outro)
	if not low:
		var n=0
		for i in range(b.events.size()-1,-1,-1):
			var e=b.events[i]
			if e.name!="dash" and e.name!="ghost":continue
			var u=clampf((e.age-motion.delay)/e.life,0.,1.)
			var pos=e.p.lerp(e.q,1.-pow(1.-u,3.))
			sprite("silk",pos,e.a,"dash" if e.name=="dash" else "back",u,.116,1.,0.,3.+(1.-u)*.821)
			n+=1
			if n==4:break
	var death=smoothstep(0.,.56,outro) if b.dead else .0
	if artist:artist.fight_pose(self,b,death,crowd)
	else:
		var frame_fraction=fposmod(f*.894,1.)
		if b.pose=="run":frame_fraction=motion.gait
		elif b.pose!="idle":frame_fraction=clampf((b.pose_age-motion.delay)/maxf(.01,b.pose_end),0.,.999)
		sprite("silk",motion.hero,b.facing,silk.motion(b),silk.timing(b,frame_fraction),motion.lift,1.,maxf(0.,b.red-.22)*3.,0.,death*.641)
	for blade in b.swords:
		var prev=blade.pos-blade.prev
		var ang=prev.angle() if prev.length_squared()>.0001 else blade.a
		var tilt=atan2(blade.start_z-blade.end_z,maxf(1.,blade.p.distance_to(blade.q)))
		var mat=Rig.turn(ang,tilt).scaled(Vector3.ONE*(.876 if blade.big else .547))
		var point=blade.prev.lerp(blade.pos,motion.weight)
		var tr=Vector3(point.x,blade.z,-point.y)-mat*Vector3(.904,0.,0.)
		groups.place("sword",Transform3D(mat,tr))
	groups.end()

var cuts={}
var sprites={}
var painted=[]
func install_pieces():
	grove.setup()
	cuts=grove.faces
	for key in cuts:
		var grass=key in ["reed","flower"]
		var mesh=QuadMesh.new()
		mesh.subdivide_depth=2 if grass else 16
		var mat=pigment(preload("res://shaders/foliage.gdshader"),false)
		var wash:ShaderMaterial
		if not grass:
			wash=pigment(preload("res://shaders/ink_wash.gdshader"),false)
			wash.set_shader_parameter("fiber",STOCK)
			groups.create(self,"wash_"+key,mesh,wash,32,false)
		for ink in [mat,wash]:
			if ink==null:continue
			ink.set_shader_parameter("monument",key=="deity")
			ink.set_shader_parameter("hanging",key in ["lamp","pavilion","beam","lintel","post","deity"])
			ink.set_shader_parameter("tree",key in ["cedar","canopy","plum"])
			ink.set_shader_parameter("overhead",key in ["beam","lintel"])
			painted.append(ink)
		grove.install(key,mat,mesh,wash)
		sprites[key]=mat
		groups.create(self,"paper_"+key,mesh,mat,456 if grass else 78,not grass)

func standee(key:String,p:Vector2,s:float,off:float=0.,flip:bool=false,minimum:float=.0):
	var data=cuts[key]
	var stem=(data[2]-data[1]*.5)*s/20.
	var pivot=Vector3(p.x,(stem+off)/root,-p.y)
	var basis=Basis.IDENTITY.scaled(Vector3(s*(-1 if flip else 1),s/root,s))
	if not banner and not reduced and key in ["cedar","plum","canopy"]:
		var bend=wind.lean(climate.zone,p)
		basis.y.x=bend*s
		pivot.x+=bend*stem
	var dif=centre-p
	var fade=0.
	var sky=.717+.195*sin(p.x*.57+.29*p.y)
	# Fade from the top toward the foot. A local circular hole could leave
	# disconnected treetops or floating sword pommels above the player.
	if not banner and key not in ["reed","flower"] and dif.y>-.38:
		var width=data[0]*s/40.
		var span=data[1]*s/20.
		var lift=(data[2]*s/20.)+off
		var bottom=dif.y*slope+focus*root
		var reach=1.-smoothstep(width*.78+.947,width+2.113,absf(dif.x))
		if key in ["beam","lintel"]:reach=1.-smoothstep(2.61*s,5.77*s,absf(dif.x))
		var limit=clampf((lift-bottom+1.41)/span,.0,1.143)
		fade=limit*reach*smoothstep(-.38,.623,dif.y)
		if key in ["beam","lintel"]:fade=smoothstep(.018,.841,limit)*reach*smoothstep(-.38,1.726,dif.y)
		elif key=="post":fade=maxf(minimum,minf(.988,fade))
		elif key in ["relic","lamp","stele"]:fade=smoothstep(.11,.491,fade)*.976
	var transform3d=Transform3D(basis,pivot)
	var ink=Color(fade,sky,0.,1.)
	groups.place("paper_"+key,transform3d,ink)
	if fade>.001:groups.place("wash_"+key,transform3d,ink)
	if not banner and not reduced and fade<.296 and key in ["cedar","plum","canopy","beam","lintel","pavilion","deity","relic"]:
		accents.append([key,p,s,off,-1. if flip else 1.,1.-fade])
	return fade

func scenery(k:String,p:Vector2,a:float,s:float)->bool:
	if k=="gate":
		var lintel="beam" if p.y>25 and p.x> -12 else "lintel"
		var reveal=standee(lintel,p,s,2.432*s)
		for sign_value in [-1.,1.]:
			var post=p+Vector2.from_angle(a)*(sign_value*2.67*s)
			standee("post",post,s,.0,false,reveal*.966)
			mark(post,Vector2(.976,.63)*s,.0,.482)
			if banner or reveal<.428:
				lamps.append([p+Vector2(3.55*sign_value*s,0.),(2.4+.89)*s/root])
		return true
	if not sprites.has(k):return false
	var scale_v=s
	if k=="reed" and (under_stone.has(p) or cos(a*16.)>.013 or (p-world.BRIDGE).abs().x<3.77 and absf(p.y-world.BRIDGE.y)<6.61):return true
	if k in ["cedar","canopy","plum"]:
		scale_v=clampf(s*.776,.677,1.316)
		if climate.zone in [2,3]:scale_v*=.865
		elif climate.zone>0:scale_v*=.926
	elif k=="rock":scale_v=s*.857
	elif k=="reed":scale_v=(.678 if climate.zone==0 else .546)*s
	var key=grove.variant(k,climate.zone,p,a,s)
	if not banner and k in ["reed","rock"]:
		var surface=layout.zone_at(climate.zone,p)
		if k=="reed":
			if surface in [Layout.ROAD,Layout.ALTAR,Layout.BRIDGE]:return true
			if surface in [Layout.SHALLOW,Layout.RIVER]:
				if climate.zone!=3:return true
				key="flower" if surface==Layout.RIVER or sin(a*5.34)>.16 else "reed"
			elif key=="flower":key="reed"
		elif climate.zone==3 and surface not in [Layout.SHALLOW,Layout.RIVER]:key="rock"
	var fade=standee(key,p,scale_v,.0,cos(a)<0. and k not in ["lamp","stele","pavilion","deity"])
	if k!="reed":
		var r=(4.3 if k=="deity" else 1.8 if k=="rock" else 1.226 if k in ["canopy","cedar","plum"] else 2.71 if k=="pavilion" else .815)*s
		mark(p,Vector2(r,.523*r),-.12,.423)
	else:mark(p,Vector2(.421,.16)*s,.0,.162)
	if k=="pavilion" and fade<.45:
		for side in [-1.,1.]:lamps.append([p+Vector2(side*2.889,0.),3.19])
	if k=="lamp" and fade<.389:lamps.append([p,1.726*s/root])
	return true
