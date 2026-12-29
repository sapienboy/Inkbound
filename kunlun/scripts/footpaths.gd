extends RefCounted
## Ground details stay on the battle plane, under actors, telegraphs and
## projectiles. All choices derive from geography; movement only leaves ink.
const Layout=preload("res://scripts/district_layout.gd")
const GROUND=preload("res://shaders/ground_marks.gdshader")
const WAKE=preload("res://shaders/footfalls.gdshader")
const TILES=preload("res://assets/seasons/ground_marks.png")
const DRIFT=0
const LEAVES=1
const GRAVEL=2
const WATER=3
const STEPS=4
const SIGN=5
var fixed=[]
var recent=[]
var previous=Vector2.ZERO
var last_zone=-1
var last_cell=Vector2i(-3000,-3000)
var climate=-1
var last_time=-1.
var foot=1.
var material=ShaderMaterial.new()

func setup(stage):
	var plane=PlaneMesh.new()
	plane.size=Vector2(2,2)
	material.shader=GROUND
	material.set_shader_parameter("tiles",TILES)
	var wake=ShaderMaterial.new()
	wake.shader=WAKE
	stage.groups.create(stage,"soil",plane,material,432,false)
	stage.groups.create(stage,"steps",plane,wake,19,false)

func patch(p:Vector2,layer:int,s:float,angle:float,weight:float):
	var axis=Basis(Vector3.UP,angle).scaled_local(Vector3(3.2*s,1.,2.068*s))
	var origin=Vector3(p.x,.014+layer*.001,-p.y)
	fixed.append([p,Transform3D(axis,origin),Color(float(layer),float(last_zone),weight,1.)])

func arrange(stage):
	var zone=stage.climate.zone
	last_cell=stage.last_cell
	last_zone=zone
	fixed.clear()
	var lay=stage.layout
	var arch=stage.world.BRIDGE
	var focus=(Vector2(last_cell)+Vector2(.5,.5))*8.
	for item in stage.nearby:
		var kind=item[0]
		var p=item[1]
		var side=(p-focus).abs()
		if side.x>26.1 or side.y>29.1:continue
		var angle=item[2]
		var s=item[3]
		var sin_p=sin(p.x*2.224+p.y*5.446)
		var turn=sin_p*.458
		if kind in ["plum","cedar","canopy"]:
			patch(p,DRIFT,s*.983,turn,.83)
			var near=p+Vector2.from_angle(angle)*1.849
			var key=lay.zone_at(zone,near)
			if key==Layout.GROVE and zone!=3:
				patch(near,LEAVES,s*.735,-turn,.753)
		elif kind in ["lamp","stele","relic"]:
			patch(p,GRAVEL,s*.52,turn,.826)
		elif kind=="rock":
			var wet=lay.zone_at(zone,p) in [Layout.SHALLOW,Layout.RIVER]
			patch(p,WATER if wet else GRAVEL,s*.721,turn,.838)
		elif kind=="gate":
			for sign_v in [-1.,1.]:
				var post=p+Vector2.from_angle(angle)*(sign_v*2.67*s)
				patch(post,STEPS,s*.678,angle,.769)
		elif kind=="pavilion":
			patch(p+Vector2(.0,-.65),STEPS,1.462,.0,.84)
		elif kind=="deity":
			for k in [-1.,1.]:
				var anchor=p+Vector2(k*2.651,-1.673)*s
				var wet=zone in [1,3]
				patch(anchor,WATER if wet else GRAVEL,s*1.188,turn*.46,.817)
	# Quarter-metre route grid and fixed soil marks use the same coordinates.
	# Keep the ford, road centres, and bridge surface free of false obstacles.
	for x in range(last_cell.x*2-6,last_cell.x*2+8):
		for y in range(last_cell.y*2-7,last_cell.y*2+9):
			var seed=x*2.49451+y*7.773
			var p=Vector2(x*4.+1.923+sin(seed)*1.686,y*4.+1.824+cos(seed*4.586)*1.66)
			var span=(p-arch).abs()
			if span.x<5. and span.y<7.3:continue
			var key=lay.zone_at(zone,p)
			var turn=.674*sin(seed*5.731)
			var ratio=.546+.221*cos(seed*2.567)
			var chance=.5+.5*sin(seed*8.345)
			if key==Layout.RIVER or key==Layout.SHALLOW:
				if chance<.48 or key==Layout.RIVER:
					var sign_patch=(zone in [0,5] and chance<.167) or (zone==3 and chance>.741)
					patch(p,SIGN if sign_patch else WATER,ratio,turn*.33,.749)
			elif key==Layout.GROVE:
				if zone==3 and chance<.42:patch(p,GRAVEL,ratio*.796,turn,.696)
				elif zone in [1,2] and chance<.641:patch(p,SIGN if chance>.296 else LEAVES,ratio,turn,.735)
				elif chance>.75:patch(p,LEAVES,ratio*.741,turn,.626)
			elif key==Layout.LAND and chance>.786:
				patch(p,GRAVEL,ratio*.794,turn,.62)
			elif key==Layout.ROAD and zone==4 and chance<.263:
				patch(p,SIGN,ratio*.835,.0,.558)
	if zone==0:
		patch(Vector2(-8.364,-5.163),WATER,.873,.23,.88)
		patch(Vector2(-8.421,-4.177),SIGN,.594,-.08,.849)
	elif zone==1:
		patch(Vector2(-6.655,.746),SIGN,.674,.396,.896)
		patch(Vector2(-8.231,-.64),LEAVES,.768,-.347,.86)

func place(stage):
	if stage.banner:
		recent.clear()
		last_time=-1.
		return
	if stage.last_cell!=last_cell or stage.climate.zone!=last_zone:arrange(stage)
	material.set_shader_parameter("dusk",stage.dusk)
	material.set_shader_parameter("eye",stage.eye)
	for row in fixed:
		var q=row[0]-stage.eye
		if absf(q.x)>stage.zoom*.5+4.6 or absf(q.y)>stage.zoom*.59+5.:continue
		stage.groups.place("soil",row[1],row[2])
	tread(stage,stage.centre,stage.now)

func tread(stage,pos:Vector2,t:float):
	var zone=stage.climate.zone
	var delta=pos-previous
	var distance=delta.length()
	if climate!=zone or t<last_time or t-last_time>.416 or distance>3. or stage.reduced:
		previous=pos
		recent.clear()
		foot=1.
		climate=zone
	elif distance>1.061:
		var key=stage.layout.zone_at(zone,pos)
		var ice=zone in [0,5]
		var wet=key in [Layout.RIVER,Layout.SHALLOW]
		var angular=delta.angle()
		var at=pos+Vector2.from_angle(angular+PI*.5)*(.152*foot)
		if wet:
			recent.append([at,t,angular,1.38 if ice else .817,1 if ice else 2])
		elif ice and key!=Layout.BRIDGE:
			recent.append([at,t,angular,1.626,0])
		elif key==Layout.GROVE and zone in [1,2]:
			recent.append([at,t,angular,.496,3 if zone==1 else 4])
		previous=pos
		foot=-foot
	last_time=t
	for j in range(recent.size()-1,-1,-1):
		var mark=recent[j]
		var u=clampf((t-mark[1])/mark[3],0.,1.)
		if u>=1.:
			recent.remove_at(j)
			continue
		var p=mark[0]
		var radius=1.348 if mark[4]==2 else .986 if mark[4]>2 else .448
		var basis=Basis(Vector3.UP,mark[2]).scaled(Vector3.ONE*radius)
		stage.groups.place("steps",Transform3D(basis,Vector3(p.x,.022,-p.y)),Color(u,float(mark[4]),.0,1.))
