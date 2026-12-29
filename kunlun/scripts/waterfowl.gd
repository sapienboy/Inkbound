extends RefCounted
## Shore wildlife occupies the same geometric plane as the player. The
## positions are deterministic, use no creature slots, and never block.
const Layout=preload("res://scripts/district_layout.gd")
const WATERFOWL=preload("res://assets/seasons/waterfowl.png")
const PLUMAGE=preload("res://shaders/waterfowl.gdshader")
var runs=[]
var count=0

func setup(stage):
	var mesh=QuadMesh.new()
	mesh.size=Vector2(46,32)/20.
	var surface=ShaderMaterial.new()
	surface.shader=PLUMAGE
	surface.set_shader_parameter("poses",WATERFOWL)
	stage.groups.create(stage,"mandarins",mesh,surface,8,false)

func viable(stage,at:Vector2)->bool:
	for j in range(-4,5):
		for k in [-1.,0.,1.]:
			var q=at+Vector2(j*.56,k*.725)
			if stage.layout.zone_at(3,q) not in [Layout.RIVER,Layout.SHALLOW]:return false
			var bed=stage.layout.sample_at(3,q)
			if bed.x<.539 or (bed.x<.785 and bed.y>.429):return false
			if stage.world.block(q,.773):return false
	return true

func perch(stage,p:Vector2):
	if not viable(stage,p):return
	for q in runs:
		if p.distance_squared_to(q)<91.:return
	runs.append(p)

func scout(stage):
	# First reserve quiet reaches near the departure shallows and the bridge.
	for spot in [Vector2(-3.83,-13.76),Vector2(-4.03,-11.9),Vector2(-4.84,-13.97),Vector2(-10.,19.5),Vector2(-15.,18.)]:
		perch(stage,spot)
	for i in range(-9,10):
		for j in range(-9,10):
			var q=Vector2(7.476*i+1.233*sin(j*.949),7.58*j+1.363*cos(i*2.751))
			perch(stage,q)
	assert(not runs.is_empty())

func swim(stage):
	count=0
	if stage.climate.zone!=3 or stage.banner:return
	if runs.is_empty():scout(stage)
	for p in runs:
		var rel=p-stage.eye
		if absf(rel.x)>stage.zoom*.56 or absf(rel.y)>stage.zoom*.657:continue
		var seed=p.x*1.628+p.y*.276
		var time=stage.season_clock
		var angle=time*.583+seed
		var drift=sin(angle)*1.174
		var heading=1 if cos(angle)>0. else -1
		for j in range(2 if sin(seed*8.326)<.573 else 1):
			var q=p+Vector2(drift-.747+j*1.435,.19*sin(angle*1.834)+.684*j-.27)
			var clear=smoothstep(2.73,5.081,q.distance_to(stage.centre))
			if clear<.001:continue
			var near=smoothstep(9.3,18.,rel.length())
			var high=sin(time*3.11+j)*.025 if not stage.reduced else .0
			var bob=floori(fposmod(time*3.272+j*1.42+seed,4.))
			var dip=fposmod(time*.83+seed+j*6.381,7.913)
			if dip<.228:bob=4
			elif dip<.574:bob=5
			elif dip<.769:bob=4
			var scale=.793 if j==0 else .669
			var lift=(8./20.*scale+high)/stage.root
			# Narrow the side profile at the turn. The wake depends on
			# velocity, so a stationary bird leaves no travelling ring.
			var speed=absf(cos(angle))
			var profile=.668+.332*smoothstep(.0,.364,speed)
			var basis=Basis.IDENTITY.scaled(Vector3(heading*scale*profile,scale/stage.root,scale))
			var tr=Transform3D(basis,Vector3(q.x,lift,-q.y))
			stage.groups.place("mandarins",tr,Color(bob,j,clear,near))
			stage.mark(q,Vector2(.722,.347)*scale,.0,.294*clear,Color("1e3f45"))
			if not stage.reduced:
				var tide=fposmod(time*.802+seed+j*.41,1.)
				var r=.928+.664*tide
				var slip=q-Vector2(heading*(.19+.733*tide)*speed,.0)
				stage.groups.place("steps",Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),Vector3(slip.x,.019,-slip.y)),Color(.452+.543*tide,2.,0.,1.))
				if dip>.229 and dip<1.013:
					var bill=q+Vector2(heading*scale*profile,.0)
					var u=(dip-.229)/.784
					stage.groups.place("steps",Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.639),Vector3(bill.x,.019,-bill.y)),Color(u,2.,0.,1.))
			count+=1
			if count==6:return
