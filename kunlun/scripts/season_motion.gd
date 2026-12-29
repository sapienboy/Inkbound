extends RefCounted
## Wind, gravity and water are presentation only. Object coordinates are
## shared with stage.standee. All attachments use pixels ABOVE the foot.
const INK=preload("res://shaders/wind.gdshader")
const ATLAS=preload("res://assets/seasons/wind.png")
const CLOUDS=preload("res://assets/seasons/cirrus.png")
const CAP=[Vector2(-51,78),Vector2(18,129),Vector2(-38,103)]
const PINE=[Vector2(-40,88),Vector2(-7,126),Vector2(29,118)]
const CANE=[Vector2(-40,116),Vector2(-12,157),Vector2(37,70),Vector2(16,193)]
const LEAN=[Vector2(-55,111),Vector2(40,75),Vector2(5,161),Vector2(-22,146)]
const MAPLE=[Vector2(-68,83),Vector2(65,118),Vector2(-46,141),Vector2(88,85)]
const WILLOW=[Vector2(-66,75),Vector2(44,92),Vector2(76,42),Vector2(-36,113)]
const TRIM=[.375,.5625,.40625,.40625,.375,.375,.3125,.34375,1.,1.,.21875,.4375]
var brush=ShaderMaterial.new()
var sky=ShaderMaterial.new()
var time=.0
var rod=Vector3.ZERO
var strike=.0
var score=.0

func setup(stage):
	var plane=QuadMesh.new()
	plane.size=Vector2.ONE*3.2
	brush.shader=INK
	brush.set_shader_parameter("paper",ATLAS)
	stage.groups.create(stage,"wind",plane,brush,256,false)
	var bank=QuadMesh.new()
	bank.size=Vector2(19.2,4.4)
	sky.shader=INK
	sky.set_shader_parameter("paper",CLOUDS)
	sky.set_shader_parameter("mist",true)
	stage.groups.create(stage,"cirrus",bank,sky,32,false)

func age(p:Vector2)->float:
	return fposmod(time+p.x*.731+p.y*.257,8.72)

func lean(zone:int,p:Vector2)->float:
	var a=age(p)
	if zone==0:
		if a>=1.46:return .0
		return -.028*sin(a*12.)*exp(-a*2.16)
	if zone==1:
		var gust=sin(a*PI/8.72)
		return .049*gust*gust+.021*sin(time*1.74+p.y*.457)
	if zone==2:return -.012*sin(time*1.704+p.x)
	return .0

func mote(stage,item:int,q:Vector2,high:float,scale_v:float,angle:float,
		alpha:float,stretch:float=1.,light:float=1.):
	if alpha<.024:return
	var size=scale_v*TRIM[item]
	var axis=Basis(Vector3.BACK,angle).scaled_local(Vector3(size,size*stretch,1.))
	axis=axis.scaled(Vector3(1.,1./stage.root,1.))
	var at=Vector3(q.x,maxf(.024,high)/stage.root,-q.y)
	stage.groups.place("wind",Transform3D(axis,at),Color(item,alpha,light,TRIM[item]))

func show(stage,crowd:float):
	time=stage.season_clock
	rod=Vector3.ZERO
	strike=.0
	score=.0
	if stage.banner:return
	if stage.climate.zone==5:sea_of_clouds(stage,crowd)
	if stage.reduced:return
	brush.set_shader_parameter("bustle",crowd)
	var zone=stage.climate.zone
	for row in stage.accents:
		var k=row[0]
		var p=row[1]
		var rel=p-stage.eye
		if absf(rel.x)>stage.zoom*.5+5.1 or rel.y>stage.zoom*.605:continue
		var tree=k in ["cedar","canopy","plum"]
		var gate=k in ["beam","lintel"]
		if zone==0 and tree and k!="plum":snow(stage,row)
		elif zone in [1,2,3] and tree:leaves(stage,row,zone)
		elif zone==2 and gate:thresh(stage,row)
		elif zone==4 and (gate or k in ["pavilion","relic","deity"]):
			if gate or k=="pavilion":drip(stage,row,gate)
			if stage.climate.light>.134:conductor(stage,row)
		elif zone==5 and k=="deity":offering(stage,row)

func snow(stage,row):
	var p=row[1]
	var a=age(p)
	if a>2.29:return
	var s=row[2]
	var branches=CAP if row[0]=="canopy" else PINE
	# A cap breaks. Coarse snow falls first. Powder outlasts the clumps.
	for i in 9:
		var n=i%3
		var spot=branches[n]
		var flight=sqrt(spot.y*s/98.)
		var t=a-.131-.163*n-.047*floorf(i/3.)
		if t<0. or t>flight+.74:continue
		var u=minf(1.,t/flight)
		var x=(spot.x*row[4]+8.*sin(i*3.531)-u*(18.+10.*sin(i*1.142)))*s
		var q=p+Vector2(x,-2.-n*.83)*.05
		var height=(1.-u*u)*spot.y*s*.05
		if u<1.:
			mote(stage,0,q,height,s*(1.161 if i<3 else .657),u*(i-3)*.35,row[5]*.974)
			if i<3:mote(stage,1,q,height+.321,s*1.371,.0,row[5]*u*.972)
		else:
			var settle=(t-flight)/.74
			var opacity=(1.-smoothstep(.04,1.,settle))*row[5]
			mote(stage,1,q,.137+sin(settle*PI)*.201,s*(.452+.73*settle),.0,opacity,.623)
			if i<3:mote(stage,0,q,.068,s*1.116,.0,opacity*.913,.481)

func leaves(stage,row,zone:int):
	var p=row[1]
	var s=row[2]
	var cane=zone==1
	var willow=zone==3
	var branch=(LEAN if row[0]=="plum" else CANE) if cane else WILLOW if willow else MAPLE
	var period=6.47 if cane else 8.72
	for i in (3 if willow else 7):
		var seed=p.x*.741+p.y*.336+i*1.773
		var duration=3.942+.521*sin(seed)
		var t=fposmod(time+p.x*.731+p.y*.257-i*.394,period)
		if t>duration+.777:continue
		var u=minf(1.,t/duration)
		var v=branch[i%4]
		var phase=seed+minf(t,duration)*3.165
		var x=v.x*row[4]+(sin(phase)-sin(seed))*14.46
		x+=u*(89. if cane else -53. if not willow else 43.)
		var q=p+Vector2(x*s,-3.-u*(11.+7.*sin(seed)))*.05
		var high=(v.y*s*(1.-u)+sin(u*PI)*sin(phase)*6.)*.05
		var fade=row[5]*smoothstep(.0,.163,t)*(1.-smoothstep(duration,duration+.777,t))
		var roll=.23+.53*sin(phase) if cane else wrapf(phase,-PI,PI)
		var item=2+i%2 if cane else 10 if willow else 5 if row[0]=="cedar" else 4
		var settled=smoothstep(.92,1.,u)
		var flatten=lerpf(.42+.527*absf(sin(phase*.73)),.326,settled)
		mote(stage,item,q,high+.059,(.849 if cane else .628)+.164*sin(seed),lerpf(roll,.037,settled),fade,flatten)

func thresh(stage,row):
	# Leaves lift from the sill, turn in the lee of the gate, then settle.
	var p=row[1]
	var s=row[2]
	for i in 13:
		var seed=i*2.391+p.x*.537
		var t=fposmod(time*.163-seed*.349,1.)
		var a=t*TAU*1.28+seed
		var r=(2.1+1.074*t+.42*sin(seed))*s
		var high=pow(sin(t*PI),1.674)*(.943+.547*cos(seed))*s
		var q=p+Vector2(r*cos(a),r*.653*sin(a)-.72*s)
		var alpha=row[5]*smoothstep(.0,.187,t)*(1.-smoothstep(.792,1.,t))
		mote(stage,5 if i%4==0 else 4,q,high+.08,.645+.165*cos(seed),sin(a*2.)*.861,alpha,.48+.491*absf(cos(a)))

func drip(stage,row,gate:bool):
	var p=row[1]
	var s=row[2]
	for side in [-1.,1.]:
		for i in 5:
			var seed=i*.711+side*3.447
			var pos=(89. if gate else 69.)-3.*i
			var h=row[3]+(60.-i*.967 if gate else 87.-i*.843)*s*.05
			var q=p+Vector2(side*pos*s,-4.)*.05
			var t=fposmod(time*(1.083+sin(seed)*.124)+seed,1.)
			var u=minf(1.,t/.739)
			q.x-=.314*u*u
			if t<.739:
				mote(stage,6,q,h*(1.-u*u)+.2,.839,-.074,row[5]*(.633+.341*u),.407+u*1.317)
			else:
				var v=(t-.739)/.261
				mote(stage,7,q,.07,.477+v*.357,.0,row[5]*(1.-v)*.811,1.-.323*v)

func conductor(stage,row):
	var k=row[0]
	var height=126. if k in ["beam","lintel"] else 168. if k=="pavilion" else 190. if k=="deity" else 122.
	var p=row[1]
	var top=(row[3]+height*row[2]*.05)/stage.root
	var v=stage.project(p,top)*.4
	if v.y<30. or v.y>301. or v.x<19. or v.x>621.:return
	if absf(v.x-320.)<85. and v.y>92.:return
	var weight=row[5]*(1.-absf(v.y-105.)/295.)*(.681 if k=="relic" else 1.)
	if weight>score:
		score=weight
		rod=Vector3(p.x,p.y,top)
		strike=stage.climate.light*row[5]

func offering(stage,row):
	# Blades orbit the brass sphere in world space. The far half of the
	# procession passes behind the bronze supports, never through them.
	var p=row[1]
	var s=row[2]
	for i in 7:
		var a=time*.349+p.x*.767+TAU*i/7.
		var q=p+Vector2(cos(a)*6.53,sin(a)*4.657)*s
		var high=4.721+sin(a*2.+.864)*.718
		var alpha=row[5]*(.876-.116*sin(a))
		mote(stage,8,q,high*s,1.077*s,-.278*cos(a),alpha,1.,1.156)
		if sin(a)<.0:
			mote(stage,9,q,(high-1.412)*s,s*.884,.0,alpha*.686,.79)

func sea_of_clouds(stage,crowd:float):
	# World-locked banks at alternating heights. Lower layers skirt the
	# stones. The screen-space falloff leaves the battle plane open.
	sky.set_shader_parameter("bustle",crowd)
	var row=floori(stage.eye.y/8.)
	for i in range(row-4,row+4):
		var upper=posmod(i,2)
		var speed=.713 if upper else .394
		var shift=time*speed+23.*sin(i*1.52)
		var column=floori((stage.eye.x+shift)/19.)
		for j in range(column-2,column+3):
			var phase=sin(j*4.527+i*7.713)
			var q=Vector2(19.*j-shift,8.*i+1.975*phase)
			if absf(q.x-stage.eye.x)>29.:continue
			var level=3.842 if upper else 1.516
			var dist=(q.y-stage.eye.y)*stage.slope+level*stage.root
			if absf(dist)<1.56 or absf(dist)>12.57:continue
			var at=Vector3(q.x,level,-q.y)
			var basis=Basis.IDENTITY.scaled(Vector3(1.238+.185*phase,1.514+.36*phase,1.))
			stage.groups.place("cirrus",Transform3D(basis,at),Color(upper,.556+.14*phase,1.,1.))
