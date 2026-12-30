extends SceneTree
## Draw geographic fields at 25 cm per sample, north in the positive y
## direction. Red encodes channel depth, green path coverage, blue the
## transition from an open stone court through ordinary ground to a grove.
const Layout=preload("res://scripts/district_layout.gd")
const Valley=preload("res://scripts/valley.gd")
const W=Layout.SIZE
const K=Layout.SCALE
const HALF=Layout.HALF
const MARGIN=4.
var world=Valley.new()
var noise=FastNoiseLite.new()
var streams=PackedFloat32Array()
var paths=PackedFloat32Array()
var trees=PackedFloat32Array()
var steps=PackedFloat32Array()
var zone=0
var board=Image.create(W*3/2,W,false,Image.FORMAT_RGB8)

func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Layout.PATH))
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.113
	noise.fractal_octaves=3
	for i in range(6):
		var start=Time.get_ticks_msec()
		zone=i
		noise.seed=96721+zone*761
		for layer in [streams,paths,trees,steps]:
			layer.resize(W*W)
			layer.fill(-6.)
		match zone:
			0:snowpass()
			1:bamboo()
			2:ridge()
			3:ferry()
			4:temple()
			5:summit()
		join_footings()
		paint()
		print(Layout.MAPS[zone]," ",Time.get_ticks_msec()-start," ms")
	board.save_png(ProjectSettings.globalize_path("res://../review/watersheds.png"))
	quit()

func edge(x:float):return clampi(floori((x+HALF)*K),0,W-1)

func sweep_line(dst:PackedFloat32Array,a:Vector3,b:Vector3):
	var r=maxf(a.z,b.z)+MARGIN
	var left=edge(minf(a.x,b.x)-r)
	var right=edge(maxf(a.x,b.x)+r)
	var top=edge(minf(a.y,b.y)-r)
	var bottom=edge(maxf(a.y,b.y)+r)
	var delta=b-a
	var k=1./maxf(.000001,delta.x*delta.x+delta.y*delta.y)
	for j in range(top,bottom+1):
		var y=(j+.5)/K-HALF-a.y
		for i in range(left,right+1):
			var x=(i+.5)/K-HALF-a.x
			var u=clampf((x*delta.x+y*delta.y)*k,0.,1.)
			var d=a.z+delta.z*u-Vector2(x-u*delta.x,y-u*delta.y).length()
			var idx=j*W+i
			dst[idx]=maxf(dst[idx],d)

func stroke(dst:PackedFloat32Array,path:Array,size:float):
	var knots=[]
	for q in path:knots.append(Vector3(q[0],q[1],q[2] if q.size()>2 else size))
	if zone!=4 and zone!=5:
		var curve=[knots[0]]
		for j in range(1,knots.size()-1):
			curve.append(knots[j].lerp(knots[j-1],.159))
			curve.append(knots[j].lerp(knots[j+1],.159))
		curve.append(knots[-1])
		knots=curve
	for j in range(1,knots.size()):sweep_line(dst,knots[j-1],knots[j])

func island(dst:PackedFloat32Array,x:float,y:float,rx:float,ry:float,fill:bool=true,rect:bool=false):
	var ext=MARGIN if fill else 1.67
	for j in range(edge(y-ry-ext),edge(y+ry+ext)+1):
		var v=absf(((j+.5)/K-HALF-y)/ry)
		for i in range(edge(x-rx-ext),edge(x+rx+ext)+1):
			var u=absf(((i+.5)/K-HALF-x)/rx)
			var k=maxf(u,v) if rect else sqrt(u*u+v*v)
			var dist=(1.-k)*minf(rx,ry)
			var idx=j*W+i
			dst[idx]=maxf(dst[idx],dist) if fill else minf(dst[idx],-dist)

func river(path:Array,w:float):stroke(streams,path,w)
func road(path:Array,w:float):stroke(paths,path,w)
func groves(path:Array,w:float):stroke(trees,path,w)
func lakes(rows:Array):
	for m in rows:island(streams,m[0],m[1],m[2],m[3])
func pads(rows:Array):
	for m in rows:island(steps,m[0],m[1],m[2],m[3],true,zone==4)

func join_footings():
	# The outer trail is continuous. Each duelling courtyard is dry
	# with a clear approach and a region-specific skyline beyond it.
	road([[-119,-119],[-119,119],[119,119],[119,-119],[-119,-119]],2.453)
	for i in Valley.SHRINES.size():
		var at=Valley.SHRINES[i]
		var start=Valley.TRAILS[i]
		sweep_line(paths,Vector3(start.x,start.y,2.079),Vector3(at.x,at.y,2.731))
		island(streams,at.x,at.y,15.,15.,false)
		island(steps,at.x,at.y,10.4,10.4,true,i==2)
		island(trees,at.x,at.y,13.8,13.8,false)
	for i in 4:
		var turn=i*PI*.5
		var a=Vector2.from_angle(turn)
		var b=a.orthogonal()
		sweep_line(paths,Vector3(80.*a.x,80.*a.y,1.86),Vector3(119.*a.x,119.*a.y,2.33))
		var wobble=10.*sin(float(i*11+zone))
		var pos=a*133.+b*(61.+wobble)
		island(streams,pos.x,pos.y,11.+zone,16.-zone,true,zone==4)
		pos=a*101.+b*(69.-wobble)
		island(trees,pos.x,pos.y,11.,17.)
		pos=a*120.-b*119.
		island(steps,pos.x,pos.y,8.2,8.2,true,zone in [2,4])
	# Six north/east/south/west trails meet on the newly opened ridge.
	# The grounds are real terrain. Each chapter lights a different one.
	road([[-80,-80],[-80,80],[80,80],[80,-80],[-80,-80]],2.258)
	for i in Valley.RINGS.size():
		var point=Valley.RINGS[i]
		var start=Valley.BRANCHES[i]
		if i==0:
			sweep_line(paths,Vector3(start.x,start.y,1.871),Vector3(Valley.BEND.x,Valley.BEND.y,1.964))
			start=Valley.BEND
		sweep_line(paths,Vector3(start.x,start.y,1.871),Vector3(point.x,point.y,2.117))
		island(streams,point.x,point.y,8.7,8.7,false)
		island(steps,point.x,point.y,6.7,6.7,true,zone==4)
		island(paths,point.x,point.y,5.2,5.2,true)
		island(trees,point.x,point.y,8.,8.,false)

	# Preserve both shore approaches before clipping footprints.
	sweep_line(paths,Vector3(-1.93,12.3,2.183),Vector3(-.94,19.5,2.47))
	sweep_line(paths,Vector3(-.94,19.5,2.47),Vector3(0.,26.7,2.18))
	for row in world.high_rocks:
		var p=row[1]
		var s=row[3]
		if zone==1:
			island(streams,p.x,p.y,7.12*s,4.13*s,true,true)
		elif zone==3:
			island(streams,p.x,p.y,8.027*s,5.432*s)
		else:
			island(streams,p.x,p.y,7.14*s,4.718*s,false)
	for p in world.sites:
		island(streams,p.x,p.y,4.8,4.,false)
		island(paths,p.x,p.y,3.91,3.91,true)
		island(trees,p.x,p.y,5.,5.,false)
	for row in world.props:
		var p=row[1]
		var s=row[3]
		var r=.0
		match row[0]:
			"cedar","canopy","plum":
				r=1.417*s
				island(trees,p.x,p.y,r+2.94,r+3.32)
			"pavilion":r=3.74
			"gate":r=3.66*s
			"lamp":r=.858*s
			"stele":r=1.021*s
			"relic":r=1.288*s
			_:continue
		island(streams,p.x,p.y,r+.829,r*.762+.694,false)
		if row[0] not in ["gate","pavilion"]:
			island(paths,p.x,p.y,r*.842,r*.751,false)

func paint():
	var rgb=PackedByteArray()
	rgb.resize(W*W*3)
	var proof=Image.create(W,W,false,Image.FORMAT_RGB8)
	var colors=[Color("d0d4bb"),Color("dca766"),Color("62bbbe"),Color("226182"),Color("547049"),Color("a47c68"),Color("fff2db")]
	var water_noise=[1.384,1.683,.967,1.891,.146,.693][zone]
	for j in W:
		var y=(j+.5)/K-HALF
		for i in W:
			var idx=j*W+i
			var x=(i+.5)/K-HALF
			var n=noise.get_noise_2d(x,y)
			var n1=noise.get_noise_2d(x*3.976+37.,y*3.976)
			var r=streams[idx]+(n+.313*n1)*water_noise
			var g=paths[idx]+(.82*n1+.67*n)*(.118 if zone==4 else .693)
			var green=trees[idx]+n*1.47
			var ground=steps[idx]+n*(.067 if zone==4 else .294)
			var b=.502+.477*clampf(green*.333,0.,1.)
			if ground>0.:b=.502-.476*clampf(ground*.487,.0,1.)
			# Mark stone fords across channels along the authored roads.
			if g>.0 and r>.0:
				r=minf(r,1.42-.7*minf(1.,g))
			var dx=absf(x-Layout.ARCH.x)
			var dy=absf(y-Layout.ARCH.y)
			if dx<5.5 and dy<8.:
				r=lerpf(r,4.338-dy,1.-smoothstep(3.643,5.413,dx))
			var river_byte=clampi(roundi(127.5+r*25.5),0,255)
			var lane_byte=clampi(roundi(127.5+g*31.875),0,255)
			var tree_byte=clampi(roundi(255.*b),0,255)
			rgb[idx*3]=river_byte
			rgb[idx*3+1]=lane_byte
			rgb[idx*3+2]=tree_byte
			var key=6 if dx<3.44 and dy<6. else 3 if river_byte>=171 else 2 if river_byte>=128 else 5 if tree_byte<=117 else 1 if lane_byte>=128 else 4 if tree_byte>=138 else 0
			proof.set_pixel(i,W-j-1,colors[key])
	var image=Image.create_from_data(W,W,false,Image.FORMAT_RGB8,rgb)
	var result=image.save_png(Layout.PATH+Layout.MAPS[zone]+".png")
	assert(result==OK)
	for p in world.sites:
		proof.fill_rect(Rect2i(edge(p.x)-5,W-edge(p.y)-6,11,11),Color("4e2732"))
	proof.resize(W/2,W/2,Image.INTERPOLATE_LANCZOS)
	board.blit_rect(proof,Rect2i(0,0,W/2,W/2),Vector2i(zone%3*(W/2),zone/3*(W/2)))


func snowpass():
	# A single meltwater channel crosses the pass. Southern roads fork
	# around a frozen lake below the southwest ridgeline.
	river([[-103,35],[-71,30,6.4],[-58,24],[-51,17],[-31,22],[-21,16],[-8,19.5],[9,19.5],[22,21],[42,15,5.8],[62,21],[81,32],[102,35]],4.1)
	river([[-25,18],[-24,9],[-20,-1],[-16,-4],[-8,-5,3.92]],1.826)
	lakes([[-8.2,-5.16,5.34,4.07]])
	river([[-42,21],[-29,35],[-33,55,2.7],[-18,76],[0,103]],2.36)
	river([[35,18],[34,3],[46,-9],[53,-23],[53,-37,2.7],[74,-45],[100,-61]],1.76)
	lakes([[-39,-27,12.1,9.5],[-27,-26,9.7,4.6],[65,21,8.4,6.3],[-59,28,11.,7.]])
	road([[0,-102],[3,-71],[12,-48],[8,-36],[-5,-22],[0,0],[-1.93,12.3],[-.94,19.5],[0,36],[5,53],[14,68],[15,102]],2.62)
	road([[-101,-7],[-66,3],[-48,12],[-33,9],[-22,-1],[0,0],[17,-4],[31,-7],[48,-12],[64,-12],[102,-3]],1.82)
	road([[-68,-57],[-54,-42],[-36,-36],[-20,-39],[-12,-33],[-5,-22]],2.033)
	road([[-36,-36],[-49,-29],[-55,-15],[-48,12]],1.24)
	road([[-100,55],[-69,49],[-49,52],[-36,48],[-23,42],[0,36],[26,38],[48,36],[68,42],[101,60]],1.91)
	road([[48,-12],[38,1],[34,13],[44,26],[48,36]],1.3)
	groves([[-95,-29],[-62,-19],[-46,-14],[-26,0],[-17,8]],10.)
	groves([[3,66],[36,62],[52,51],[85,56]],11.)
	groves([[13,-10],[21,-19],[39,-28],[42,-47],[55,-70]],9.3)
	groves([[-66,60],[-43,62],[-24,82]],9.)
	pads([[0,0,7.4,7.4],[0,36,7.6,7.6],[-36,-36,5.2,5.2],[48,36,7.,7.]])

func bamboo():
	# Braided streams supply four mills. A narrow towpath hugs the
	# embankment and then winds through long stands of bamboo.
	river([[-78,101],[-61,75,6.7],[-67,57],[-63,32],[-50,23,5.8],[-33,14],[-18,17],[-6,19.5],[7,19.5],[20,12],[24,-3,5.1],[15,-16],[22,-35],[16,-57],[21,-76],[13,-105]],4.16)
	river([[-33,14],[-26,-3],[-41,-16],[-39,-25,5.2],[-49,-39],[-43,-61],[-61,-101]],2.72)
	river([[21,11],[33,19],[57,17],[61,7,4.4],[48,-4],[41,-20],[41,-33],[21,-35]],2.363)
	river([[-68,54],[-50,56],[-32,43],[-5,47,4.9],[14,52],[28,39],[22,24],[16,17]],2.24)
	river([[8,15],[10,10],[16,11],[21,13]],2.37)
	river([[-4,46],[2,63],[11,80],[20,104]],1.724)
	lakes([[-60,41,10.,7.],[23,-5,7.8,10.6],[58,10,8.,9.],[-38,-25,8.3,5.3]])
	road([[-100,-76],[-65,-55],[-56,-36],[-36,-36],[-18,-35],[-12,-23],[-17,-10],[0,0],[6,5],[2,9],[-1.93,12.3],[-.94,20],[0,28],[0,36],[14,45],[10,62],[27,73],[34,99]],1.83)
	road([[-94,68],[-61,63],[-50,54],[-36,48],[-21,34],[-8,28],[0,29],[20,27],[37,32],[48,36],[67,24],[97,35]],1.44)
	road([[-78,9],[-68,2],[-48,12],[-35,8],[-20,5],[-8,-4],[0,0],[14,-4],[20,-15],[34,-9],[48,-12],[65,-21],[97,-30]],1.714)
	road([[0,0],[6,-16],[3,-33],[12,-48],[4,-59],[-1,-79]],1.6)
	road([[12,-48],[37,-50],[53,-36],[48,-12]],1.29)
	road([[-48,12],[-56,26],[-43,38],[-36,48]],1.24)
	groves([[-81,-58],[-54,-52],[-35,-45],[-18,-52],[2,-58]],11.)
	groves([[-73,-7],[-48,-2],[-33,-5],[-15,-15],[-2,-10],[12,-13]],6.81)
	groves([[-51,40],[-24,30],[-21,13],[-11,4]],7.9)
	groves([[1,69],[24,64],[33,52],[48,49],[71,50]],12.)
	groves([[9,7],[27,7],[38,1],[30,-20],[37,-40],[22,-50]],8.34)
	groves([[48,-4],[62,-12],[57,-27],[65,-56]],8.7)
	groves([[-85,35],[-69,11],[-57,0],[-58,-29]],10.)
	pads([[-36,48,5.1,4.9],[48,-12,5.,4.],[12,-48,6.1,4.6],[0,0,3.9,3.9]])

func ridge():
	# Short diagonal ravines and a switchback climbing the spine.
	river([[-98,-14],[-72,3],[-67,9],[-51,16],[-31,23],[-17,22],[-8,19.5],[7,19.5],[17,28],[38,42],[65,48],[79,66],[100,73]],3.336)
	river([[29,34],[25,15],[35,2],[43,-3],[53,-14],[65,-31],[99,-45]],1.772)
	river([[-58,14],[-55,-7],[-39,-21],[-15,-26],[1,-48],[18,-59],[33,-100]],1.467)
	lakes([[-22,23,7.3,4.7],[44,-3,6.8,5.2],[-62,-9,6.,6.]])
	road([[-90,-69],[-58,-50],[-36,-36],[-24,-33],[-13,-43],[12,-48],[24,-41],[19,-28],[-3,-24],[-14,-14],[-3,-13],[10,-9],[0,0],[-6,5],[-2,12],[-.94,20],[0,28],[0,36]],2.054)
	road([[-94,10],[-67,13],[-48,12],[-35,4],[-17,4],[0,0],[14,4],[28,-8],[48,-12],[58,-20],[77,-19],[99,-34]],2.01)
	road([[-48,12],[-35,26],[-24,27],[-42,38],[-36,48],[-24,57],[-46,66],[-31,93]],1.772)
	road([[-36,48],[-17,44],[0,36],[18,34],[26,26],[36,26],[48,36],[69,39],[80,56]],1.734)
	road([[48,-12],[55,2],[40,7],[48,14],[58,21],[61,31],[48,36]],1.701)
	road([[32,-8],[36,-25],[20,-34],[24,-41]],1.42)
	groves([[-71,58],[-40,61],[-21,51],[4,54],[15,76]],9.41)
	groves([[-62,-20],[-43,-14],[-30,-6],[-13,4],[-7,19]],7.96)
	groves([[-10,33],[15,24],[28,15],[46,9],[69,19]],6.)
	groves([[-67,-58],[-46,-49],[-24,-54],[-3,-59]],10.)
	groves([[9,-8],[23,-17],[45,-24],[62,-41],[52,-66]],9.76)
	pads([[0,0,6.7,4.6],[48,36,9.,7.4],[-36,48,6.,5.],[12,-48,6.,4.]])

func ferry():
	# Water reaches the dock from three directions. Causeways divide a broad
	# salt marsh into lagoons. Dry islands hold trees, lamps and structures.
	river([[-102,50],[-76,32],[-55,21,9.],[-42,25],[-23,17,8.],[-7,19.5,4.2],[8,19.5,4.6],[18,16],[46,13],[67,23],[103,21]],6.81)
	river([[-74,-89],[-59,-61],[-55,-34,10.4],[-36,-23],[-39,-8],[-48,6],[-52,22],[-42,46],[-56,71],[-79,104]],5.272)
	river([[-73,-52],[-56,-42],[-37,-49],[-21,-37],[-9,-21],[1,-13,7.7],[15,-6],[12,8],[8,17]],4.346)
	river([[0,48],[18,37],[36,30],[46,13],[39,-13,7.1],[30,-38],[41,-58],[43,-97]],5.546)
	river([[42,-9],[55,-21],[72,-16],[104,6]],4.654)
	river([[-47,48],[-28,61],[-5,47],[14,56],[24,78],[55,85]],4.918)
	lakes([[-50,23,16.,9.4],[9,14,11.,7.5],[-39,-24,11.,7.6],[-4,47,8.,8.],
		[-14,-39,12.,9.],[54,2,14.,15.],[30,27,11.,11.],[-46,-48,14.,9.],[-30,1,11.,8.],[30,-57,15.,12.]])
	road([[-95,-24],[-64,-9],[-48,12],[-34,6],[-14,6],[0,0],[8,-9],[27,-17],[48,-12],[66,-24],[96,-38]],2.76)
	road([[-1,-96],[-7,-62],[12,-48],[14,-29],[7,-18],[0,0],[-2,12],[-.94,20],[0,28],[0,36],[-14,52],[-12,69],[9,86]],2.43)
	road([[-71,56],[-54,43],[-36,48],[-23,37],[0,36],[17,44],[34,39],[48,36],[65,41],[103,57]],2.331)
	road([[-48,12],[-50,-4],[-31,-15],[-36,-36],[-20,-44],[12,-48],[22,-53],[49,-53],[65,-40]],2.201)
	road([[48,-12],[54,0],[39,15],[48,36]],2.51)
	road([[-48,12],[-53,25],[-36,48]],1.916)
	groves([[-61,-67],[-37,-59],[-10,-58]],7.4)
	groves([[-61,57],[-37,39],[-25,28],[-1,29]],7.)
	groves([[3,64],[38,53],[64,62]],10.71)
	groves([[-9,3],[-21,-5],[-16,-17],[-29,-24]],6.38)
	groves([[17,4],[27,-5],[23,-18],[40,-26],[58,-41]],6.31)
	pads([[0,0,5.,5.],[-36,-36,6.,4.],[48,-12,6.1,6.1],[-36,48,5.7,5.]])

func temple():
	# Hard-edged runoff channels frame interlocking courtyards.
	river([[-104,11],[-68,11],[-68,21],[-35,21],[-35,19.5],[31,19.5],[31,13],[59,13],[59,23],[103,23]],2.781)
	river([[-21,98],[-21,19.5],[-21,-29],[23,-29],[23,-6],[31,-6],[31,19.5]],1.96)
	river([[-21,-29],[-21,-62],[-54,-62],[-54,-102]],2.059)
	river([[32,96],[32,56],[18,56],[18,19.5]],1.478)
	river([[59,13],[59,-34],[45,-34],[45,-60],[63,-60],[63,-96]],1.872)
	road([[0,-99],[0,-48],[0,-12],[0,0],[-1.93,12.3],[-.94,19.5],[0,28],[0,36],[0,64],[0,103]],3.246)
	road([[-88,0],[-48,0],[-48,12],[-36,12],[-36,48],[0,48],[0,36],[48,36],[48,-12],[0,-12],[-36,-12],[-36,-36],[12,-36],[12,-48],[31,-48],[31,-74]],2.11)
	road([[-98,55],[-58,55],[-58,36],[0,36],[24,36],[24,68],[48,68],[48,36],[103,36]],1.804)
	road([[-76,-70],[-76,-36],[-36,-36],[-36,-69],[-8,-69],[-8,-48],[12,-48],[12,-12],[12,0],[49,0],[76,0]],1.61)
	road([[64,-61],[64,-12],[48,-12],[48,-36],[34,-36],[34,-12]],1.539)
	groves([[-63,-61],[-52,-48],[-49,-20],[-38,-4]],8.)
	groves([[-47,59],[-47,40],[-32,29],[-29,15]],5.8)
	groves([[19,75],[34,51],[54,48],[81,51]],9.)
	groves([[29,-19],[40,-29],[51,-55]],7.8)
	groves([[-12,31],[-11,9],[-14,-15]],4.1)
	pads([[0,0,10.,9.],[0,36,12.,10.],[48,36,9.,9.],[48,-12,7.4,7.4],
		[12,-48,11.,9.],[-36,-36,8.,8.],[-48,12,8.,7.],[-36,48,9.,8.]])

func summit():
	# Glacial fissures cut between six ridges. The inner paths form a
	# pair of offset star figures ringed by wind-polished ice.
	river([[-90,-53],[-61,-29],[-52,-8],[-28,9],[-2,19.5],[7,19.5],[17,32],[29,48],[37,70],[56,103]],4.119)
	river([[-65,101],[-51,55],[-25,26],[-11,22],[-11,11],[-7,-10],[-17,-33],[-2,-50],[-3,-93]],2.441)
	river([[18,34],[38,11],[53,-1],[38,-24],[53,-38],[77,-62]],3.447)
	river([[-48,-3],[-55,19],[-78,42],[-103,56]],2.31)
	lakes([[-55,-7,10.6,7.6],[39,12,10.,9.],[-5,-52,10.,7.],[35,58,8.6,12.5]])
	road([[0,0],[-2,12],[-.94,19.5],[0,36],[-36,48],[-48,12],[0,0],[48,-12],[12,-48],[-36,-36],[0,0],[48,36],[0,36]],2.14)
	road([[-48,12],[-36,-36],[-65,-48],[-87,-74]],1.74)
	road([[0,0],[12,-48],[38,-74]],1.642)
	road([[-36,48],[-55,70],[-74,101]],1.685)
	road([[48,36],[56,12],[48,-12],[72,-32],[103,-26]],1.89)
	road([[0,36],[9,72],[-6,97]],2.008)
	groves([[-57,-72],[-34,-56],[-26,-39],[-13,-19]],8.57)
	groves([[-61,68],[-30,51],[-21,28],[-7,7]],8.1)
	groves([[3,66],[24,51],[47,53],[65,67]],8.39)
	groves([[16,7],[36,-5],[27,-26],[44,-53]],9.1)
	groves([[-81,25],[-60,13],[-48,-18]],8.)
	pads([[0,0,7.4,7.4],[0,36,6.1,6.1],[48,36,5.7,5.7],[48,-12,6.3,6.3],
		[12,-48,7.3,7.3],[-36,-36,5.7,5.7],[-48,12,5.1,5.1],[-36,48,5.2,5.2]])
