extends "res://tests/pixel_land.gd"
## Pixel illustrations for the upright scenery. Drawn at 20 pixels per metre.
## x is relative to the trunk, y rises from the ground contact pixel.
const OUT_SCENE="res://assets/seasons/"
const SAGE=["112428","163530","264939","3a5940","557445","789354","9cab60","c2c47c","dae09d"]
const MAPLE=["35191f","59232a","7b2f26","9f3d21","be4820","d86225","ee863d","f7b25a","ffcf73"]
const ICE=["10263a","1b3653","244b69","346489","5191ab","70b2c1","9ccccc","c3e5e3","e2f3e7"]
const LOTUS=["452532","642f3d","9d4557","c85863","e57c75","f49983","ffb49b","f8ccb2","ffe3c9"]
const G=42
const A=51
const F=60
const L=69
var report={}
func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_SCENE))
	for c in TINT+SAGE+MAPLE+ICE+LOTUS:colors.append(Color(c))
	bamboo(false)
	bamboo(true)
	maple(false)
	maple(true)
	willow(false)
	willow(true)
	tempest()
	rime()
	understory()
	stonework()
	scree()
	high_pine(false)
	high_pine(true)
	var file=FileAccess.open(OUT_SCENE+"flora.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(info))
	file.close()
	print("Season art ",info.size()," pieces with touching edges ",report)
	quit()

func save_piece():
	# Preserve the foot position if a broad canopy brushes its original edge.
	var ext=canvas.get_used_rect()
	if ext.position.x<1 or ext.position.y<1 or ext.end.x>=w or ext.end.y>=h:report[key]=ext
	assert(canvas.save_png(OUT_SCENE+key+".png")==OK)
	info[key]=[w,h,oy]
	var proof=Image.create(w,h,false,Image.FORMAT_RGBA8)
	proof.fill(Color("a4b8b7"))
	proof.blend_rect(canvas,Rect2i(0,0,w,h),Vector2i.ZERO)
	proof.resize(w*3,h*3,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/flora-"+key+".png"))

func leaf(x:float,y:float,dx:float,dy:float,span:float,base:int,tip:int,arc:float=.0):
	var length=maxi(2,ceili(maxf(absf(dx),absf(dy))))
	var z=Vector2(-dy,dx).normalized()
	for j in range(length+1):
		var u=float(j)/length
		var p=Vector2(x+dx*u,y+dy*u)+z*arc*sin(PI*u)
		var d0=z*span*pow(maxf(.0,sin(PI*u)),.804)
		line(p.x-d0.x,p.y-d0.y,p.x+d0.x,p.y+d0.y,tip if u>.77 else base)
		if span>.824 and u>.09 and u<.771:dot(p.x+d0.x,p.y+d0.y,tip)

func roots(origin:int,trunk:int,w0:float):
	for j in [-1,1]:
		bark([[origin,11],[origin+j*6,6],[origin+j*15,3],[origin+j*24,0],[origin+j*32,-1]],w0)
		bark([[origin,14],[origin+j*5,3],[origin+j*8,-1],[origin+j*16,-5]],w0*.761)
		for i in range(8):
			var x=origin+roll(2,5)*i*j
			var y=roll(-3,3)
			oval(x,y,roll(1,3),roll(0,1),trunk)
			dot(x,y+1,4)

func leaf_fan(x:int,y:int,side:int,tone:int,frosted:bool=false):
	for i in roll(4,7):
		var a=side*roll(6,20)
		var dy=roll(-17,8)
		var x0=x+roll(-3,3)
		var y0=y+roll(-2,3)
		var c=mini(G+6,tone+roll(0,1))
		leaf(x0,y0,a,dy,rng.randf_range(.529,1.242),c,c+roll(0,1),roll(-3,2))
		if frosted and i%3==0:line(x0,y0+1,x0+a*.67,y0+dy*.736+3,F+6)
		if flip(.251):dot(x0+a,y0+dy+1,c+2)

func bamboo(lean:bool):
	start("bamboo_wind" if lean else "bamboo",248,255,238)
	var layout=[
		[-8,11,-39,177,3], [6,12,44,141,2], [12,9,19,199,3],
		[4,6,-2,184,4], [-9,3,-48,119,2], [-3,0,-17,207,4], [10,-1,51,171,3]]
	if lean:layout=[[-10,5,-53,120,2],[11,7,12,203,3],[0,5,35,186,5],[-4,0,-23,157,4],[8,-1,54,133,3]]
	for idx in layout.size():
		var stalk=layout[idx]
		var base=Vector2(stalk[0],stalk[1])
		var tip=Vector2(stalk[2],stalk[3])
		var span=stalk[4]
		var step=9 if tip.y>193 else 7 if tip.y>163 else 6
		var tint=G+(2 if idx<2 else 0)
		var x0=base.x
		var y0=base.y
		var bend=roll(-8,8)
		for k in range(step):
			var f=float(k+1)/step
			var x1=roundi(lerpf(base.x,tip.x,f)+bend*sin(f*PI))
			var y1=roundi(lerpf(base.y,tip.y,f)+roll(-3,3))
			var half=maxi(1,roundi(lerpf(float(span),1.,f)))
			for j in range(-half,half+1):
				var value=tint if j==half else tint+1
				if j<.0:value=tint+2
				if j==-half:value=tint+3
				line(x0+j,y0,x1+j,y1,value)
				if j==-half and half>=2:line(x0+j,y0+2,x1+j-maxi(0,roundi(.041*(x1-x0))),y1-2,value+1)
			for j in maxi(1,half):
				var u=rng.randf_range(.04,.67)
				var a=lerpf(x0,x1,u)+roll(-half,half)
				var b=lerpf(y0,y1,u)
				line(a,b,a+(x1-x0)*.123,b+(y1-y0)*.18,tint+roll(1,3))
			rect(x0-half-1,y0,half*2+3,2,tint)
			rect(x0-half,y0+1,half*2+1,1,tint+3)
			dot(x0-half,y0+2,tint+5)
			if k>=2 and (flip(.683) or k>=step-2):
				var side=1 if flip() else -1
				if absf(x0)>36. and flip(.816):side=-signf(x0)
				var length=roll(17,41)
				if k+1==step:length=minf(length,22)
				var top=roundi(y0)+roll(6,22)
				var b0=clampi(roundi(x0)+side*length,-90,90)
				var mid=roundi(lerpf(x0,b0,.46))
				bark([[x0,y0],[x0+side*4,y0+6],[mid,top-3],[b0,top]],1.248,false)
				for m in range(3):
					var dx=roundi(lerpf(mid,b0,m*.5))
					var dy=top+roll(-2,4)
					line(dx,top-3,dx-side*3,dy+6,G)
					var tone=G+roll(0,2)+(2 if idx<3 else 0)
					leaf_fan(dx,dy,side,tone)
			x0=x1
			y0=y1
		leaf_fan(x0,y0,-1,G+role(idx))
		leaf_fan(x0,y0,1,G+role(idx))
	for side in [-1,1]:
		for i in 25:
			var x=roll(0,24)*side
			var y=roll(-3,5)
			leaf(x,y,roll(4,12)*side,roll(5,17),1.062,G+roll(0,3),G+roll(3,6),.86)
		for i in 9:
			var x=roll(0,32)*side
			oval(x,-3+roll(0,2),roll(2,6),2,1)
			oval(x-1,-1,3,1,G+3)
			dot(x-1,1,G+5)
	save_piece()

func role(i:int)->int:return 5 if i<2 else 2 if i<4 else 0

func fall_cloud(x:int,y:int,rx:int,ry:int,depth:int,amber:bool):
	# Fine leaf islands sit in front of a broad wine-coloured brush shape.
	for i in roll(4,7):
		var px=x+roll(-rx,rx)
		var py=y+roll(-ry,ry)
		var span=roll(4,9)
		oval(px+1,py-3,span,roll(3,5),22+depth if amber else A+depth)
		oval(px,py,span-1,roll(2,5),23+depth if amber else A+depth+1)
		for j in range(18):
			var u=rng.randf_range(-1.,1.)
			var q=roundi(px+span*u)
			var z=py+roundi(3.-u*u*3.)+roll(-5,4)
			var ink=clampi(depth+roll(0,2)+(1 if z>py else 0),1,7)
			var col=A+ink
			if amber:col=[21,22,23,24,25,26,27,28][ink]
			rect(q,z,roll(1,4),roll(1,2),col)
			if j%5==0:
				line(q-2,z,q+2,z+2,col)
				dot(q+1,z-1,A+ink-1)
			if j%7==0:
				rect(q+roll(-6,6),z-6,2,1,col)
				dot(q+1,z+2,27 if amber else A+6)
		if flip(.58):rect(px-span+1,py+4,roll(2,span),1,28 if amber else A+7)

func maple(amber:bool):
	start("ginkgo" if amber else "maple",252,209,192)
	var mirror=-1 if amber else 1
	var branches=[
		[[-1,85],[-41,96],[-64,124],[-82,128]],
		[[-3,42],[16,69],[56,71],[70,85],[99,94]],
		[[-14,54],[-30,64],[-60,61],[-79,70],[-95,88]],
		[[-18,86],[16,97],[31,125],[58,127],[87,142]],
		[[-5,90],[-31,110],[-38,133],[-56,142],[-57,161]],
		[[-16,105],[17,128],[28,148],[52,162]],
		[[0,122],[-17,138],[-5,154],[-16,171]],
		[[27,118],[56,104],[71,109],[94,118]]]
	if amber:branches=[[[0,51],[-26,56],[-52,71],[-73,69]],[[3,63],[34,77],[67,74],[88,86]],[[0,86],[-25,99],[-56,94],[-88,117]],[[0,98],[34,117],[72,111],[88,126]],[[0,112],[-19,121],[-44,144],[-61,143]],[[0,130],[26,145],[45,156],[65,156]],[[0,141],[-18,156],[-22,173]],[[0,155],[14,173]]]
	for i in branches.size():
		for q in branches[i]:
			fall_cloud(q[0]*mirror,q[1],14,7,0 if i<2 else 1,amber)
	roots(0,21,5.)
	var trunk=[[-1,1],[9,21],[-6,43],[-17,72],[-4,90],[-8,113],[0,127],[-12,151]] if not amber else [[0,0],[-6,28],[2,53],[1,88],[-4,113],[3,136],[-1,165]]
	bark(trunk,8.613)
	for i in range(1,trunk.size()-1):
		var p=trunk[i]
		var q=trunk[i+1]
		for j in range(9):
			var dx=roundi(lerpf(p[0],q[0],j*.114))
			var dy=roundi(lerpf(p[1],q[1],j*.114))
			rect(dx-roll(1,4),dy+1,roll(1,2),roll(1,4),23 if flip() else 22)
			if flip(.32):rect(dx-5,dy+1,2,2,24)
		if i>1:oval(p[0],p[1],1,2,1)
	for i in branches.size():
		var b=[]
		for q in branches[i]:b.append([q[0]*mirror,q[1]])
		bark(b,4.126 if i<5 else 2.67)
		for j in range(1,b.size()):
			var p=b[j]
			var side=signi(p[0])
			var px=clampi(p[0]+side*roll(3,14),-97,97)
			var py=mini(173,p[1]+roll(4,16))
			bark([p,[p[0],py-6],[px,py]],1.726)
			if flip(.85):bark([p,[px,p[1]-3],[px+3,p[1]+2]],1.11,false)
			var color=clampi(roundi(.008*py)+roll(0,2),1,4)
			fall_cloud(px,py,12,7,color,amber)
			fall_cloud(p[0],p[1]+2,12,5,color if j>2 else 1,amber)
			if flip(.384):fall_cloud(px-17*side,py-12,9,4,color,amber)
	for j in 57:
		var x=roll(-47,47)
		var y=roll(-6,6)
		var c=roll(25,27) if amber else A+roll(2,6)
		rect(x,y,roll(2,5),1,c)
		dot(x+1,y+1,c+1)
	save_piece()

func waterleaf(x:int,y:int,span:int,level:int):
	var h0=maxi(2,roundi(span*.395))
	oval(x+1,y-2,span+1,h0,14)
	oval(x,y,span,h0,14+level)
	oval(x-1,y+1,span-1,h0-1,15+level)
	rect(x-span+1,y+1,mini(5,span-1),1,18+mini(2,level-1))
	line(x,y,x+span*.53,y-h0,14)
	line(x,y,x+span*.84,y-h0*.42,14)
	for j in range(6):
		var a=(j-1)*.86
		line(x,y,x+span*.78*cos(a),y+h0*.76*sin(a),G+level+1)
	if span>6:dot(x-3,y+1,9)

func lotus_flower(x:int,y:int,u:float):
	for side in [-1,1]:
		var s=side*u
		poly([[0,0],[-4,6],[-3,12],[0,18],[5,11],[5,7],[3,1]],L+3,s,x,y)
		line(x,y+17,x+4*s,y+11,L+6)
		poly([[0,0],[2,8],[10,14],[9,7],[5,1]],L+4,s,x,y)
		line(x+3*s,y+7,x+9*s,y+13,L+7)
		leaf(x,y+2,side*6*u,10.,1.9,L+5,L+7)
		line(x+side,y+3,x+4*s,y+8,L+8)
	oval(x,y+4,3,2,27)
	rect(x-1,y+5,3,1,28)
	for side in [-1,1]:
		var s=side*u
		poly([[0,0],[4,6],[13,8],[9,2],[5,0]],L+3,s,x,y)
		line(x,y,x+9*s,y+5,L+6)
		line(x+5*s,y+5,x+11*s,y+7,L+7)
		oval(x+2*s,y+1,2,1,L+2)
	oval(x,y,2,1,24)
	dot(x-1,y+2,L+7)

func pool(x:int,y:int):
	var stem=x+roll(-4,4)
	for s in [-1,1]:
		rect(x+s*13-6,y,11,1,18)
		rect(x+s*14-6,y-1,10,1,7)
		rect(x+s*11-3,y-4,6,1,17)
	waterleaf(x+9,y+3,10,1)
	waterleaf(x-9,y+1,12,2)
	line(x,y,stem,y+11,G)
	line(x+1,y,stem+1,y+11,G+3)
	waterleaf(x+3,y-1,8,1)
	lotus_flower(stem,y+11,.91)
	line(x+4,y,x+15,y+18,15)
	leaf(x+15,y+18,1,8,1.81,L+3,L+6)
	rect(x-10,y-4,10,1,9)

func understory():
	start("bracken",64,37,30)
	for s in [-1,1]:
		for j in 3:
			var span=roll(7,19)*s
			var length=roll(9,22)
			for i in 9:
				var f=i/8.
				var x=span*f
				var y=length*(f*(2.-f))-.34*length*pow(f,4.)
				var m=mini(5,3+roundi(2.*sin(PI*f)))
				var col=G+1+j+roundi(f*2.)
				if i>1:
					leaf(x,y,-s*m*.57,m,.72,col,col+1)
					leaf(x,y,s*m,-2,.67,col-1,col)
				line(x,y,x+span*.125,length*(f+.125)*(1.875-f)-.34*length*pow(f+.125,4.),col)
		for i in 5:leaf(roll(-3,3),roll(-1,1),s*roll(3,11),roll(4,12),1.38,G+1,G+4,1.61)
	save_piece()
	start("miscanthus",58,46,40)
	for i in range(17):
		var x=roll(-8,7)
		var y=roll(-1,1)
		var dx=roll(-6,9)
		var dy=roll(12,23)
		leaf(x,y,dx,dy,.583,24 if i%2 else 25,26,roll(-3,2))
		if i%4==1:
			for j in 7:
				var xx=x+dx+j
				line(xx,dy+y+j,xx+1,dy+y+j+3,27 if j%2 else 41)
				dot(xx+1,dy+y+j+2,12)
	for i in range(6):
		var x=roll(-23,13)
		rect(x,roll(-2,1),roll(1,4),1,A+roll(3,5))
	save_piece()
	start("lilies",58,46,36)
	pool(0,0)
	save_piece()
	start("rush",52,40,32)
	for i in range(8):
		var x=roll(-6,6)
		var dy=roll(12,22)
		leaf(x,1,-roll(1,8),dy,.813,15,17,roll(-3,3))
		if i%3==1:
			line(x,3,x-6,dy,2)
			oval(x-6,dy,1,4,25)
			line(x-7,dy-2,x-7,dy+1,26)
	for i in range(3):rect(-9+roll(-9,8),roll(-3,0),roll(8,16),1,5+i)
	save_piece()
	start("icebuds",56,42,34)
	for i in range(8):
		var x=roll(-10,12)
		var dx=roll(-8,7)
		var y=roll(5,21)
		leaf(x,0,dx,y,.82,F+2,F+5,1.3)
		if i%3==1:
			for j in 5:
				var a=j*TAU/5.
				leaf(x+dx,y,4*cos(a),3*sin(a),.693,F+5,F+8)
			dot(x+dx,y,28)
	snow(-6,0,5,1,false)
	snow(5,2,3,1)
	save_piece()

func erode(x:int,y:int,rx:int,ry:int):
	oval(x+1,y-1,rx+2,ry+2,5)
	oval(x,y,rx+1,ry+1,1)
	for j in range(-ry,ry+1):
		var span=roundi(rx*sqrt(1.-j*j/float((ry+.36)*(ry+.36))))
		for i in range(-span,span+1):
			canvas.set_pixel(ox+x+i+roundi(.19*j),oy-y-j,Color.TRANSPARENT)

func lichen(x:int,y:int,rx:int):
	for j in range(11):
		var x0=x+roll(-rx,rx)
		var y0=y+roll(-2,2)
		var col=G+roll(0,2)
		oval(x0,y0,roll(2,5),2,col)
		rect(x0-2,y0+1,roll(2,5),1,col+2)
		dot(x0-1,y0+2,col+3)
		if j%4==1:line(x0,y0-1,x0,y0-roll(3,7),col+1)

func basin(x:int,y:int,span:int):
	var cap=mini(3,maxi(1,span/6))
	oval(x,y-1,span,cap,14)
	oval(x,y,span,cap,16)
	line(x-span+1,y,x-4,y+1,7)
	rect(x-3,y+1,roll(1,4),1,18)

func stonework():
	# A pierced garden rock, a tilted sandstone bed, a bank, basalt and ice.
	start("karst",98,82,70)
	poly([[-32,-1],[-26,9],[-13,19],[-23,27],[-21,37],[-10,39],[-14,51],[-4,60],[7,57],[15,46],[10,34],[24,26],[26,14],[21,9],[33,0],[11,-4],[-11,-5]],1)
	poly([[-26,2],[-16,12],[-9,21],[-20,31],[-19,36],[-8,37],[-11,51],[-4,58],[9,55],[10,45],[3,35],[20,23],[18,14],[8,13],[10,4],[-4,-1]],3)
	poly([[-24,4],[-10,14],[-4,23],[-18,34],[-5,38],[-8,53],[4,55],[2,44],[-1,37],[2,31],[11,28],[8,23],[4,15],[-3,8]],5)
	poly([[-18,5],[-10,14],[-6,23],[-14,32],[-6,31],[2,23],[-3,11]],4)
	for i in range(37):
		var x=roll(-9,9)
		var y=roll(6,49)
		rect(x,y,roll(1,2),1,roll(2,5))
	erode(-3,43,4,6)
	erode(9,21,5,6)
	erode(-10,30,3,2)
	for p in [[-3,56,9],[-16,37,5],[15,26,4],[-11,7,9],[12,1,11]]:
		lichen(p[0],p[1],p[2])
	for i in range(7):leaf(-20,5,roll(-16,2),roll(7,19),.928,G+2,G+6,-3)
	save_piece()
	start("red_cliff",86,78,65)
	for slab in [[-4,-1,28,14],[2,10,26,18],[-6,23,21,9],[-8,30,16,13],[6,34,10,16],[-19,-2,15,8],[22,-1,11,8]]:
		var x=slab[0]
		var y=slab[1]
		var span=slab[2]
		var deep=slab[3]
		poly([[x-span,y+3],[x-span+2,y+deep+4],[x+span,y+deep],[x+span,y-1]],22)
		for j in range(deep):
			var reach=roundi(span*(1.-.143*j/deep)+roll(-1,1))
			var overhang=roundi(sin(j*.387)*1.93)
			var tone=22 if j<deep*.406 else 23
			line(x-reach+overhang,y+j+3,x+reach,y+j-1,tone)
			line(x-reach+1+overhang,y+j+4,x+roll(-3,4),y+j+1,tone+1)
			if j%4==2:line(x-reach+2,y+j+4,x+roll(2,7),y+j+2,tone+2)
			if j%6==1:line(x-span,y+j+2,x+span-1,y+j-2,21)
		poly([[x-span+1,y+deep+3],[x-2,y+deep+6],[x+span-1,y+deep+2],[x+span/3,y+deep-1],[x-9,y+deep]],25)
		line(x-span+1,y+deep+3,x+3,y+deep+5,26)
		line(x+span*.516,y+deep+1,x+span*.259,y+deep*.53,21)
		for j in 6:
			var px=roll(-span/2,span/2)
			rect(x+px,y+deep+roll(0,4),roll(1,4),1,A+roll(2,6))
	for j in range(14):
		var x=roll(-32,28)
		rect(x,roll(-4,2),roll(2,6),1,23 if j%3 else A+4)
	save_piece()
	start("lotus_bank",96,74,60)
	for stone in [[5,8,20,19],[-8,6,16,14],[-19,2,15,11],[19,2,14,7]]:
		var x=stone[0]
		var y=stone[1]
		var rx=stone[2]
		var ry=stone[3]
		oval(x,y+ry*.43,rx,ry,1)
		oval(x-2,y+ry*.53,rx-2,ry-2,3)
		oval(x-4,y+ry*.73,rx-5,ry*.649,4)
		basin(x-3,y+ry,rx-5)
		lichen(x-1,y+ry+2,rx-8)
	for i in 7:
		leaf(12,30,roll(-9,14),roll(8,20),1.223,15,18,1.289)
		rect(roll(-36,28),roll(-6,3),roll(7,14),1,7 if i%2 else 19)
	pool(-12,1)
	waterleaf(14,-2,11,2)
	save_piece()
	start("basalt",88,84,72)
	for stone in [[-19,9,31],[-5,12,58],[11,8,38],[20,7,24],[-25,7,12],[2,10,16]]:
		var x=stone[0]
		var r=stone[1]
		var top=stone[2]
		poly([[x-r,-1],[x-r+2,top],[x+2,top+3],[x+r,top],[x+r,1],[x+2,-3]],1)
		poly([[x-r+1,0],[x-r+3,top-2],[x,top-3],[x-1,-2]],3)
		poly([[x-r+2,top],[x+2,top+3],[x+r,top],[x,top-3]],5)
		line(x-r+2,top-1,x,top-3,7)
		line(x,top-3,x-1,3,4)
		for i in 4:
			var y=roll(3,top-7)
			line(x-r+roll(1,5),y+2,x+1,y,2)
			line(x+1,y,x+r-3,y+5,3)
		if top>50:
			line(x-r+1,top-6,x+r,top-12,25)
			line(x-r+1,top-7,x+r,top-13,22)
			rect(x-1,top-12,5,4,24)
			ridge(x-3,top-28,7,18,26,28)
			line(x-2,top-16,x+2,top-13,30)
			rect(x,top-23,1,10,31)
			for j in 4:rect(x-1,top-24+j*2,3,1,31)
	for i in 6:rect(roll(-33,17),roll(-4,1),roll(7,17),1,4 if i%2 else 7)
	save_piece()
	start("serac",92,88,76)
	for ray in [[-9,11,-16,45],[9,10,28,39],[-3,11,4,64],[-15,7,-32,24],[13,7,18,33],[2,9,-7,28],[23,5,32,16]]:
		var x=ray[0]
		var r=ray[1]
		var top=ray[2]
		var y=ray[3]
		poly([[x-r,-1],[top-r+2,y-12],[top,y],[top+r-1,y-9],[x+r,0]],F+2)
		poly([[x-r,0],[top-r+2,y-12],[top+1,y-17],[x+1,0]],F+5)
		poly([[top-r+2,y-12],[top,y],[top+r-1,y-9],[top+1,y-17]],F+7)
		line(x-1,0,top+1,y-16,F+6)
		line(x-4,5,top-2,y-19,F+4)
		line(top+1,y-16,top,y,F+8)
		line(top+2,y-16,top+r-1,y-9,F+5)
		line(top+2,y-18,x+2,3,F+3)
		line(top-r+2,y-12,top,y,F+8)
		for j in 5:
			var f=rng.randf_range(.14,.69)
			var a=lerpf(x,top,f)
			var b=(y-10)*f
			line(a-r+2,b-3,a+1,b+2,F+roll(3,6))
			dot(a-r+2,b-3,F+7)
	for i in range(6):
		snow(-22+i*9,roll(-1,5),roll(4,9),2,flip())
	save_piece()

func high_pine(frost:bool):
	start("ice_pine" if frost else "wind_pine",251,215,199)
	var s=-1 if frost else 1
	roots(0,0,6.27)
	bark([[1,1],[-9*s,23],[-9*s,38],[13*s,62],[16*s,86],[5*s,108],[27*s,129],[20*s,149],[29*s,163]],9.21,true)
	for branch in [[-9,35,-78,43],[5,53,89,75],[16,82,-68,89],[10,99,73,112],[15,116,-52,127],[26,137,72,147],[22,149,-23,161]]:
		var x=branch[0]*s
		var y=branch[1]
		var tx=branch[2]*s
		var ty=branch[3]
		var mid=roundi(lerpf(x,tx,.591))
		var h0=ty+roll(-11,3)
		bark([[x,y],[mid,h0],[tx,ty],[tx+signi(tx)*6,ty+13]],4.38)
		for j in 6:
			var px=roundi(lerpf(mid,tx,j*.22))+roll(-5,7)
			var py=roundi(lerpf(h0,ty,j*.2))+roll(3,14)
			bark([[mid,h0],[px,py-2],[px+4,py]],2.16,false)
			pine_tuft(px,py,roll(11,17),frost)
		if frost:
			for j in range(4):
				var k=j*.28
				icicle(roundi(lerpf(mid,tx,k)),roundi(lerpf(h0,ty,k))+7,roll(1,2),roll(8,18))
	for j in range(8):
		pine_tuft(roll(-4,36)*s,roll(158,172),roll(8,24),frost)
	if frost:
		snow(-4,4,9,2)
		snow(11,2,6,1,false)
	save_piece()

func scree():
	# Low boulders interrupt runs of taller accent rocks.
	for zone in range(1,6):
		start(["","mossy","shale","flagstone","flint","drift"][zone],86,69,56)
		var pigment=[[],[1,2,3,4,5,6,7],[21,22,23,24,25,26,41],[14,1,2,16,5,6,18],[1,2,3,4,5,6,7],[F,F+1,F+2,F+3,F+4,F+5,F+7]][zone]
		for chunk in [[3,21,34],[-15,16,17],[20,12,10]]:
			var x=chunk[0]
			var span=chunk[1]
			var deep=chunk[2]+roll(-4,7)
			var break_x=roundi(span*.67)
			var side=roundi(span*.34)
			var faces=[
				[[-span,-1],[-break_x,deep-5],[-side,deep],[side+2,deep-1],[span-2,deep/2],[span,-1],[side,-4],[-break_x,-2]],
				[[-span+1,0],[-break_x,deep-4],[-side,deep-1],[2,deep-5],[side,deep/3],[0,-2]],
				[[-span+2,2],[-break_x,deep-5],[-side,deep-2],[-2,deep-8],[-side,deep-12]],
				[[-break_x,deep-5],[-side,deep],[side+3,deep-1],[side+5,deep-6],[-2,deep-9]]]
			for i in range(faces.size()):
				poly(faces[i],pigment[[0,2,3,4][i]],1.,x)
			line(x-break_x,deep-5,x-side,deep,pigment[5])
			line(x-side,deep,x+side,deep-1,pigment[6])
			line(x+3,deep-6,x+side,4,pigment[1])
			for j in range(19):
				var y=roll(1,deep-4)
				var px=roll(-break_x,break_x)
				var tone=pigment[roll(0,3)]
				line(x+px,y,x+px-1,y+2,tone)
				if j%2==0:dot(x+px+1,y,tone+1)
			match zone:
				1:lichen(x-1,deep-3,side)
				2:
					for i in range(9):
						rect(x+roll(-break_x,break_x),deep+roll(-5,0),roll(2,5),1,A+roll(2,5))
				3:basin(x,deep-4,side)
				4:
					line(x-break_x,deep-6,x+3,deep-9,5)
					line(x+3,deep-9,x+side+3,deep-5,6)
				5:
					snow(x,deep-1,side+5,3)
					if span>12:
						icicle(x-3,deep-2,2,roll(5,12))
						icicle(x,deep-2,1,roll(3,7))
		if zone==3:
			waterleaf(4,0,15,2)
			waterleaf(22,1,9,1)
		elif zone==1:
			for i in range(9):leaf(-21,1,roll(-12,14),roll(5,13),.864,G+1,G+4,1.2)
		save_piece()

func willow_branch(x:int,y:int,s:int,len0:int,shade:int):
	var old=Vector2(x,y)
	var n=maxi(4,roundi(len0/3.))
	var flow=roll(4,14)
	var stagger=roll(-5,5)
	var bend=roll(-8,8)
	for i in range(n+1):
		var f=i/float(n)
		var at=Vector2(x+s*(flow*f+sin(4.224*f)*bend),y-len0*f+stagger*sin(f*PI))
		line(old.x,old.y,at.x,at.y,shade)
		if i%2==1 or flip(.38):
			var k=1 if i%2==1 else -1
			leaf(at.x,at.y,s*roll(2,7)*k,-roll(4,11),rng.randf_range(.429,.977),shade,shade+1,.97)
			if flip(.386):dot(at.x-1,at.y-3,shade+2)
		old=at

func willow(lean:bool):
	start("willow_arch" if lean else "willow",272,209,186)
	var k=-1 if lean else 1
	var trunk=[[0,1],[-7,24],[-6,39],[8,62],[30,79],[47,109],[42,126]] if lean else [[-1,2],[8,23],[2,48],[-13,63],[-9,89],[1,101],[-4,127],[0,157]]
	var limbs=[
		[[-8,69],[-35,88],[-44,112],[-68,118],[-86,102]],
		[[3,55],[30,74],[48,99],[70,100],[91,92]],
		[[-9,83],[16,103],[41,122],[51,142],[64,137]],
		[[1,99],[-26,122],[-32,143],[-41,157],[-54,148]],
		[[-2,125],[12,144],[26,166],[51,151]],
		[[2,50],[-27,59],[-53,78],[-64,77],[-81,64]]]
	if lean:limbs=[[[1,56],[-21,75],[-40,86],[-68,79]],[[9,65],[-11,87],[-13,112],[-34,133],[-59,127]],[[28,78],[50,62],[74,79],[87,58]],[[38,94],[60,106],[84,118],[97,101]],[[40,106],[22,125],[30,153],[51,147]],[[41,100],[65,133],[84,145],[93,130]]]
	for b in limbs:
		for i in range(1,b.size()):
			var q=b[i]
			for j in 3:
				var px=q[0]+roll(-9,12)
				var py=q[1]+roll(-4,8)
				willow_branch(px,py,k,roll(17,49),G+roll(2,4))
	roots(0,G,6.)
	bark(trunk,8.713,false)
	for branch in limbs:
		bark(branch,3.481,false)
		for j in range(1,branch.size()):
			var pt=branch[j]
			var side=signi(pt[0])
			var start_x=roll(-11,8)+pt[0]
			var start_y=roll(-3,9)+pt[1]
			line(pt[0],pt[1],start_x,start_y,G)
			for t in 4:
				var x=start_x+roll(-7,7)
				var y=start_y+roll(-2,7)
				var h0=roll(22,76)
				var tint=G+roll(1,3 if t%2==0 else 4)
				willow_branch(x,y,k,mini(y-8,h0),tint)
				leaf_fan(x,y,side,G+roll(2,4))
			for t in range(3):
				var tx=pt[0]+roll(-6,8)
				var ty=pt[1]+roll(1,7)
				leaf_fan(tx,ty,-side,G+roll(1,3))
	for i in range(20):
		var x=roll(-18,17)
		leaf(x,roll(-2,3),roll(-7,8),roll(6,19),.888,G+1,G+4,3.21)
	for j in range(6):
		var y=roll(-8,3)
		rect(roll(-23,13),y,roll(9,18),1,19 if j%2 else 7)
		rect(roll(-17,16),y-1,roll(4,12),1,17)
	save_piece()

func pine_tuft(x:int,y:int,r:int,frosted:bool):
	for n in range(3):
		var span=ceili(r*(1.-.14*n))
		var color=F+n+1 if frosted else 14+n
		for j in range(-span,span+1):
			var u=float(j)/span
			var edge=roundi(4.*(1.-u*u))
			var h0=y+edge+n*3+roll(-1,2)
			var dx=j*.18+roll(-3,3)
			line(x+j,h0,x+j+dx,h0-roll(3,10),color if not flip(.241) else maxi(14,color-1))
			if n==2:
				var tone=F+roll(5,8) if frosted else 15+roll(0,2)
				rect(x+j,h0,roll(1,2),2,tone)
				if flip(.376):dot(x+j+dx,h0-roll(4,8),tone)
	if frosted:snow(x-2,y+9,roundi(r*.513),2,flip())

func tempest():
	start("cypress",261,212,190)
	roots(-3,0,6.41)
	bark([[-2,2],[4,19],[15,33],[12,50],[-12,77],[-14,89],[-2,116],[-5,139],[9,159]],8.61,false)
	for j in 9:
		var s=-1 if j%2 else 1
		var y=38+j*13
		var x=clampi(int(13.*cos((y-35.)*.0632))-2,-11,14)
		var length=roundi((168-y)*.48)+roll(9,19)
		var yy=roll(8,19)+y
		var mid_y=yy+roll(-6,7)
		bark([[x,y-12],[x+s*length*.213,y-1],[x+s*length*.623,mid_y-6],[x+s*length,yy+1],[x+s*length*1.12,yy+5]],4.286,false)
		for n in range(6):
			var tx=x+roundi(s*length*(.321+n*.127))
			var ty=lerpf(mid_y,yy,float(n)/6.)
			var tx1=tx+roll(-6,8)
			var ty1=ty+roll(4,12)
			bark([[tx-1,ty-3],[tx1,ty1],[tx1+3*s,ty1+6]],1.148,false)
			pine_tuft(tx1,ty1,roll(8,18),false)
			if n%3==1:pine_tuft(tx-4,ty-5,roll(12,19),false)
		if j in [0,3,5]:
			var x0=x+s*roundi(.693*length)
			line(x0,mid_y,x0+3,mid_y-18,22)
			ridge(x0+1,mid_y-32,5,18,26,28)
			for i in range(4):
				line(x0+2,mid_y-28+3*i,x0+4,mid_y-27+3*i,31)
				if i%2:dot(x0+3,mid_y-26+3*i,29)
			for i in range(3):line(x0+3,mid_y-32,x0+roll(1,9),mid_y-roll(36,42),31)
	for i in range(8):pine_tuft(roll(-18,22),153+roll(-4,14),roll(11,21),false)
	for j in range(13):line(roll(-26,26),0,roll(-19,19),roll(0,7),G+2)
	save_piece()

func icicle(x:int,y:int,r:int,length:int):
	poly([[x-r,y],[x,y-length],[x+r,y]],F+3)
	line(x-r+1,y,x,y-length,F+7)
	line(x+r-1,y,x,y-length+2,F+5)
	if length>12:line(x-1,y,x-1,y-length*.581,F+8)
	dot(x,y-length,F+8)

func rime():
	start("hoarfrost",232,209,192)
	var trunk=[[0,1],[-8,17],[5,52],[-3,76],[11,91],[25,117],[22,146],[41,162]]
	var limbs=[
		[[-5,18],[-30,37],[-38,56],[-53,68],[-72,72],[-88,93]],
		[[0,31],[34,52],[41,64],[71,67],[84,83],[84,93]],
		[[-3,62],[-16,78],[-43,84],[-71,112],[-80,136]],
		[[1,75],[27,92],[63,109],[70,129],[91,138]],
		[[10,92],[-17,112],[-31,138],[-59,147],[-70,166]],
		[[17,106],[46,127],[54,151],[68,169]],
		[[24,133],[2,148],[-21,160],[-27,176]]]
	roots(0,F,5.19)
	bark(trunk,7.593)
	for i in range(1,trunk.size()):
		var p=trunk[i-1]
		var q=trunk[i]
		line(p[0]-4,p[1]+2,q[0]-4,q[1],F+5)
		line(p[0]-3,p[1]+1,q[0]-3,q[1],F+4)
	for k in limbs.size():
		var branch=limbs[k]
		bark(branch,3.641 if k<4 else 2.712)
		for i in range(1,branch.size()):
			var pt=branch[i]
			var side=signi(pt[0])
			var px=pt[0]+side*roll(4,12)
			var py=mini(179,pt[1]+roll(7,16))
			bark([pt,[px-4*side,py-8],[px,py]],1.37)
			var nx=pt[0]-side*roll(3,13)
			var ny=mini(178,pt[1]+roll(11,21))
			bark([pt,[nx,ny-7],[nx+side,ny]],1.17)
			for foot in [[px,py],[nx,ny],[pt[0],pt[1]+2]]:
				var x=foot[0]
				var y=foot[1]
				var ink=roll(3,6)
				for j in range(9):
					var xx=x+roll(-9,9)
					var yy=y+roll(-3,3)
					oval(xx,yy,roll(1,4),roll(1,2),F+ink)
					rect(xx-1,yy+1,roll(2,5),1,F+roll(5,8))
					if flip(.284):dot(xx-1,yy+2,F+8)
				if flip(.627):
					icicle(x,y,roll(1,3),roll(8,26))
					icicle(x+4,y-2,1,roll(5,13))
	snow(-5,5,9,2)
	snow(8,1,7,2)
	save_piece()
