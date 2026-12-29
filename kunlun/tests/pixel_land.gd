extends SceneTree
## Draw small, opaque ink clusters at their intended pixel pitch. No down-sampling
## of a scene: each strip is an independent piece attached to a point in space.
const TINT=[
	"101925","152634","1d3544","294859","3e5a6a","537382","6f8e99","88a7b2",
	"9fbac1","b5cbd0","cfdbd9","e2e7db","f4efdb","fff5db",
	"0f2831","17383d","245057","346a6a","519092","73b3ae","9bd2c2",
	"291e24","412a28","603a30","86513b","ae7450","d2a469","edc574","ffe69c",
	"471e28","71242b","9a2d29","c43928","e35430","f78440","fbb65e",
	"644042","935058","c2726a","e39d84","efc6a6","bb9b77"]
var colors:Array[Color]=[]
var rng=RandomNumberGenerator.new()
var canvas:Image
var w=0
var h=0
var ox=0
var oy=0
var key=""
var info={}
const OUT="res://assets/pixels/"
func start(name:String,width:int,height:int,foot:int=-1):
	key=name
	w=width
	h=height
	ox=w>>1
	oy=height-7 if foot<0 else foot
	canvas=Image.create(w,h,false,Image.FORMAT_RGBA8)
	rng.seed=hash(name)

func finish():
	var err=canvas.save_png(OUT+key+".png")
	assert(err==OK)
	info[key]=[w,h,oy]
	var proof=Image.create(w,h,false,Image.FORMAT_RGBA8)
	proof.fill(Color("8fa5ad"))
	proof.blend_rect(canvas,Rect2i(0,0,w,h),Vector2i.ZERO)
	proof.resize(w*3,h*3,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/pix-"+key+".png"))
	print(key," ",canvas.get_size()," ",canvas.get_used_rect())

func roll(a:int,b:int)->int:
	return rng.randi_range(a,b)
func flip(prob:float=.5)->bool:
	return rng.randf()<prob
func dot(x:float,y:float,c:int):
	var i=ox+roundi(x)
	var j=oy-roundi(y)
	if i>=0 and i<w and j>=0 and j<h:canvas.set_pixel(i,j,colors[c])
func rect(x:float,y:float,width:float,height:float,c:int):
	var r=Rect2i(ox+roundi(x),oy-roundi(y)-roundi(height)+1,roundi(width),roundi(height))
	var box=r.intersection(Rect2i(0,0,w,h))
	if box.has_area():canvas.fill_rect(box,colors[c])
func line(x:float,y:float,tx:float,ty:float,c:int):
	var n=maxi(1,ceili(maxf(absf(tx-x),absf(ty-y))))
	for j in range(n+1):dot(lerpf(x,tx,float(j)/n),lerpf(y,ty,float(j)/n),c)
func oval(x:float,y:float,rx:float,ry:float,c:int):
	var d=maxi(0,roundi(ry))
	for j in range(-d,d+1):
		var span=roundi(rx*sqrt(1.-j*j/float((ry+.53)*(ry+.53))))
		rect(roundi(x)-span,roundi(y)+j,span*2+1,1,c)
func poly(points:Array,c:int,s:float=1.,dx:float=.0,dy:float=.0):
	var lo=10000
	var hi=-10000
	for pt in points:
		hi=maxi(hi,roundi(pt[1]+dy))
		lo=mini(lo,roundi(pt[1]+dy))
	for y in range(lo,hi+1):
		var cuts=[]
		for i in points.size():
			var a=points[i-1]
			var b=points[i]
			var k=y-dy-.001
			if (a[1]<k)!=(b[1]<k):
				cuts.append(roundi(dx+s*lerpf(a[0],b[0],float(k-a[1])/(b[1]-a[1]))))
		cuts.sort()
		for j in range(0,cuts.size()-1,2):rect(cuts[j],y,cuts[j+1]-cuts[j]+1,1,c)
func ridge(x:int,y:int,width:int,deep:int,side:int,cap:int):
	rect(x-1,y-1,width+2,deep+1,0)
	rect(x,y,width,deep,side)
	rect(x,y+deep-1,width,1,cap)
	if deep>2:
		rect(x+1,y+deep-2,width*.31,1,cap)
		rect(x+width-1,y,1,deep-1,1)
func bark(points:Array,radius:float,light:bool=true):
	for i in range(points.size()-1):
		var a=Vector2(points[i][0],points[i][1])
		var b=Vector2(points[i+1][0],points[i+1][1])
		var n=maxi(1,ceili(a.distance_to(b)))
		for j in range(n+1):
			var f=float(j)/n
			var p=a.lerp(b,f)
			var r=radius*sqrt(maxf(.0,1.-(i+f)/(points.size()-1)))
			oval(p.x,p.y,r,r*.726,0)
			if r>=1.:
				oval(p.x-.31*r,p.y+.19*r,r*.624,r*.52,2 if light else 1)
				if flip(.46):dot(p.x-r*.34,p.y+.46*r,4)
			if r>=2. and flip(.33):rect(p.x-r*.78,p.y+r*.46,roll(1,3),1,6)
		if b.x<a.x and light:
			line(a.x,a.y+radius*.51,b.x,b.y+1,6 if i==0 else 8)
func snow(x:int,y:int,rx:int,ry:int,lit:bool=true):
	oval(x,y-1,rx,ry,4)
	oval(x,y,rx,ry,8 if lit else 6)
	oval(x-1,y+1,maxi(1,rx-1),maxi(0,ry-1),11 if lit else 9)
	var last=x-rx
	while last<=x+rx-2:
		var size=roll(1,maxi(1,mini(5,rx/2)))
		var y0=y+roundi(ry*sqrt(maxf(.0,1.-pow(float(last-x)/rx,2))))
		rect(last,y0,size,1,12 if lit else 10)
		if flip(.47):
			rect(last,y0+1,mini(size,2),1,11 if lit else 8)
		if flip(.38):rect(last,y-ry,1,roll(1,3),7)
		last+=size+roll(0,3)

func pine_spray(x:int,y:int,span:int,ht:int,lit:bool):
	# Ink tufts sweep out and down, snow sits in small flat caps.
	for layer in 3:
		var n=ceili(span*.96)
		for j in n:
			var u=(float(j)+rng.randf())/n*2.-1.
			var px=roundi(x+span*u)
			var py=roundi(y+ht*(1.-absf(u)*.79)+roll(-2,2)+layer*.86)
			var f=roll(2,6)
			var end=px+int(signf(u)*roll(0,6))
			var c=[0,14,15][layer]
			if layer>0 and flip(.38):c=[0,2,16][layer]
			line(px,py,end,py-f,c)
			line(px+1,py,end+1,py-f+1,c)
			if j%3==0:line(px,py,px+roll(-2,2),py-2,c)
			if layer==2:
				rect(px,py-1,roll(1,3),1,17 if flip() else 4)
				if flip(.45):dot(end,py-f+1,18 if lit else 4)
	if not lit and flip(.43):return
	snow(x,y+ht+3,mini(span-1,int(span*.69)+1),maxi(1,int(ht*.44)),lit)
	for i in maxi(2,span/4):
		var u=rng.randf_range(-.9,.9)
		snow(int(x+span*u),int(y+ht*(1.-.72*absf(u)))+roll(2,4),roll(2,4),1,lit and flip(.86))

func fir(name:String,mirror:int):
	start(name,198,192,180)
	var signs=mirror
	for s in [-1,1]:
		bark([[0,11],[s*12,5],[s*25,1],[s*28,-1]],4)
		bark([[0,8],[s*4,-1],[s*12,-4]],3)
	bark([[0,1],[-2,24],[8*signs,48],[3*signs,73],[12*signs,108],[8*signs,142],[10*signs,154]],8.21)
	for k in range(12):
		var s=signs*(-1 if k%2==0 else 1)
		var y=23+k*10
		var x=signs*roundi(4.+.071*(y-26)+sin(y*.071)*4.1)
		var extent=int((137-y)*.448+12)+roll(-9,8)
		extent=mini(extent,66)
		var top=y+roll(8,19)
		var mid=roundi(x+s*extent*.52)
		var tip=x+s*extent
		var lit=k>4 or s<0
		bark([[x,y-9],[mid,y+2],[tip-s*12,top-5],[tip,top+3],[tip+s*5,top+9]],maxf(1.,(12-k)*.269),lit)
		for i in range(4):
			var offs=i*.211+.339
			var bx=roundi(lerpf(x,tip,offs))
			var by=roundi(lerpf(y,top,offs))
			bark([[bx-s*6,by-5],[bx,by+1],[bx+3*s,by+8]],1.29,lit)
			pine_spray(bx,by+roll(0,7),roll(10,18),roll(4,9),lit and flip(.8))
		if k%2==0:pine_spray(x+roll(-5,6),y+19,roll(10,21),roll(5,10),k>=6)
	pine_spray(10*signs,148,13,9,true)
	snow(-4,6,9,2)
	snow(11,3,7,2)
	finish()

func blossom(x:int,y:int,scale_v:int,bright:bool):
	var count=roll(5,12)
	for i in count:
		var a=TAU*i/count
		var px=x+int(scale_v*cos(a)*rng.randf_range(.293,1.24))
		var py=y+int(scale_v*sin(a)*rng.randf_range(.137,.593))
		var c=37 if bright else 36
		oval(px+1,py-2,roll(1,4),roll(1,3),29 if flip(.53) else 21)
		oval(px,py,roll(1,3),roll(1,2),c if flip(.67) else 31)
		if flip(.57):rect(px+roll(-4,4),py+roll(-5,5),roll(1,2),1,roll(37,40))
		rect(px-1,py+1,roll(1,4),1,38 if bright else 31)
		if flip(.527):
			rect(px-2,py+2,2,1,39 if bright else 32)
			dot(px-1,py+1,40)
		if flip(.291):
			rect(px+3,py-5,2,2,30)
			dot(px+4,py-4,33)
		if i%3==1:
			dot(px+1,py+3,11)
			dot(px-1,py,28)
	if flip(.77):snow(x-2,y+int(scale_v*.46),maxi(2,int(scale_v*.65)),1,bright)
	if flip(.31):rect(x+roll(-3,3),y-7,2,1,32)

func plum():
	start("plum",238,188,174)
	bark([[-1,3],[13,19],[7,38],[-13,53],[-7,78],[-18,101],[-7,117],[-13,151]],7.6)
	for s in [-1,1]:
		bark([[0,5],[s*9,2],[s*15,2],[s*25,-2]],3.1)
		bark([[1,9],[s*5,0],[s*13,-5]],2.8)
	var limbs=[
	 [[6,34],[35,51],[57,47],[70,56],[89,59]],
	 [[-9,51],[-32,46],[-49,59],[-71,57],[-95,69]],
	 [[-6,72],[18,81],[30,102],[61,104],[77,119]],
	 [[-13,79],[-33,85],[-59,78],[-71,94],[-86,102]],
	 [[-18,101],[-31,125],[-49,130],[-59,144]],
	 [[-8,115],[12,119],[23,134],[47,142]],
	 [[24,84],[42,82],[63,92],[77,84],[96,98]]]
	for k in limbs.size():
		var pts=limbs[k]
		bark(pts,4.46 if k<3 else 2.813)
		for j in range(1,pts.size()):
			var pt=pts[j]
			var s=signi(pt[0])
			var y=clampi(pt[1]+roll(5,17),0,149)
			var x=clampi(pt[0]-s*roll(1,12),-93,93)
			bark([pt,[x,y],[x+s*6,y+4]],1.32)
			blossom(x,y,roll(5,12),flip(.648))
			blossom(pt[0],pt[1],roll(4,10),flip(.46))
			if flip(.38):blossom(x+roll(-11,11),y+3,roll(4,8),true)
	for cord in [Vector2i(-49,59),Vector2i(69,56),Vector2i(28,104)]:
		line(cord.x,cord.y,cord.x-2,cord.y-11,21)
		rect(cord.x-3,cord.y-12,3,2,26)
		rect(cord.x-4,cord.y-24,2,12,31)
		line(cord.x-2,cord.y-13,cord.x+2,cord.y-22,32)
		dot(cord.x-2,cord.y-16,34)
	snow(-4,6,9,2)
	finish()

func _initialize():
	for c in TINT:colors.append(Color(c))
	fir("cedar",1)
	fir("canopy",-1)
	plum()
	build()
	var file=FileAccess.open(OUT+"pieces.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(info))
	file.close()
	quit()

func pine_needle():
	start("reed",32,26,22)
	for i in 14:
		var x=roll(-9,9)
		var y=roll(-1,2)
		var height=roll(3,17)
		var tx=x+roll(-6,4)
		var ty=y+height
		line(x,y,tx,ty,4 if i%2 else 41)
		if i%4==0:
			oval(tx,ty,1.,2.,7)
			rect(tx,ty,1,2,11)
		if i%2:line(x,y,x+roll(-4,3),y+roll(3,6),11)
	finish()

func cliff_stone():
	start("rock",74,65,55)
	var outline=[[-34,0],[-30,9],[-22,13],[-19,30],[-14,39],[-6,42],[-1,46],[9,43],[15,38],[20,27],[25,24],[29,9],[33,3],[28,0],[4,-3],[-8,-5],[-21,-3]]
	poly(outline,1)
	poly([[-30,1],[-27,8],[-20,13],[-16,30],[-12,37],[-4,41],[6,43],[12,40],[12,27],[17,18],[11,12],[11,3],[-7,0]],4)
	poly([[-25,4],[-20,19],[-13,32],[-9,40],[3,42],[-4,33],[-7,17],[-12,12],[-16,6]],6)
	poly([[-12,39],[-1,46],[10,43],[16,38],[8,37],[4,33],[-10,31],[-17,24]],7)
	poly([[-4,11],[1,36],[6,39],[3,26],[6,18],[5,10],[-2,4]],3)
	poly([[9,0],[11,17],[18,26],[24,24],[26,9],[20,6],[15,7]],3)
	poly([[12,26],[17,26],[22,23],[11,19]],8)
	poly([[-34,1],[-25,12],[-19,10],[-14,4],[-23,3]],5)
	poly([[-28,9],[-24,10],[-20,14],[-15,12],[-17,9],[-26,8]],9)
	for i in 46:
		var x=roll(-13,16)
		var y=roll(3,31)
		line(x,y,x+roll(-1,1),y+roll(0,5),roll(3,6))
	for p in [[4,43,9,3],[-8,38,9,3],[-16,30,4,2],[18,24,6,1],[-23,12,7,1],[-4,3,14,2],[19,6,6,1]]:
		snow(p[0],p[1],p[2],p[3])
	for x in [-29,-24,-14,5,9,10,27]:
		oval(x,-2,roll(1,4),1,4)
		rect(x,-1,3,1,9)
	finish()

func glow_box(x:int,y:int,red:bool=true):
	var k=30 if red else 24
	oval(x,y,6,9,21)
	oval(x,y,5,8,k)
	oval(x-1,y+1,4,7,32 if red else 34)
	oval(x-2,y+2,2,6,34 if red else 35)
	rect(x-3,y-4,1,7,35 if red else 28)
	for s in [-1,1]:
		rect(x-4,y+s*7,9,1,21)
		rect(x-3,y+s*8,7,1,26)
		rect(x-5,y+s*5,11,1,31 if red else 25)
	line(x,y-8,x,y-11,25)
	rect(x-1,y-16,3,6,31)
	rect(x-1,y-15,1,5,33)
	dot(x,y-10,28)

func stone_lamp():
	start("lamp",38,66,60)
	oval(0,0,10,3,2)
	ridge(-9,1,19,4,4,7)
	ridge(-7,5,15,2,3,9)
	ridge(-4,7,9,16,3,5)
	rect(-3,7,2,15,5)
	line(-2,9,-1,14,2)
	ridge(-7,22,15,3,2,4)
	ridge(-10,24,21,3,4,8)
	ridge(-8,27,17,2,1,4)
	rect(-7,29,15,12,1)
	rect(-5,29,11,11,25)
	rect(-4,30,9,10,35)
	rect(-4,31,7,7,28)
	rect(-3,31,4,6,13)
	for x in [-2,3]:rect(x,29,1,12,24)
	for y in [30,37]:rect(-5,y,11,1,26)
	poly([[-16,40],[-12,42],[-3,48],[0,53],[4,48],[11,43],[16,42],[13,39],[-13,39]],1)
	poly([[-15,42],[-9,43],[-2,50],[0,51],[10,44],[15,42],[9,42],[-4,44],[-9,41]],5)
	snow(0,47,6,2)
	snow(-9,43,5,1)
	snow(10,43,4,1,false)
	oval(0,52,2,2,1)
	oval(-1,53,1,1,7)
	dot(-1,54,12)
	snow(-5,27,4,1)
	snow(5,5,4,1,false)
	finish()

func slab():
	start("stele",40,69,61)
	ridge(-12,1,25,5,3,6)
	ridge(-10,6,21,2,1,8)
	ridge(-8,9,17,43,2,5)
	rect(-8,9,3,43,4)
	rect(-7,11,1,39,5)
	ridge(-10,49,21,4,4,6)
	ridge(-8,53,17,3,4,6)
	snow(-2,56,9,2)
	snow(-9,53,3,1)
	snow(7,9,5,1)
	line(-9,44,9,46,30)
	line(-9,43,9,45,32)
	line(7,45,12,42,32)
	line(12,42,12,38,31)
	rect(11,35,3,5,31)
	dot(12,39,28)
	for x in [-4,4]:rect(x,14,1,28,24)
	for y in [14,41]:rect(-4,y,9,1,24)
	for s in [-1,1]:
		line(0,20,s*3,27,26)
		line(s*3,27,0,34,26)
		dot(s,29,27)
	rect(0,24,1,6,26)
	dot(0,37,27)
	finish()

func pillar():
	start("post",38,117,109)
	oval(0,0,12,4,1)
	ridge(-12,1,25,6,4,6)
	ridge(-10,7,21,4,3,7)
	ridge(-8,11,17,7,4,6)
	snow(-4,10,8,2)
	ridge(-6,18,13,87,22,25)
	rect(-5,19,3,85,24)
	rect(-3,19,3,85,23)
	rect(5,19,1,85,21)
	for i in 73:
		var x=roll(-5,4)
		rect(x,roll(24,94),1,roll(1,5),24 if x<0 else 22)
	for y in [18,26,74,82,95]:
		ridge(-7,y,15,3,21,26)
		rect(-6,y+1,6,1,25)
	for j in 4:line(-8,34+j*2,7,40+j,30+j%3)
	line(-7,36,-11,31,32)
	line(-11,31,-13,25,31)
	line(-7,37,-14,33,32)
	rect(-12,30,3,4,29)
	rect(-11,29,2,3,27)
	finish()

func roof(span:int,y:int,tiles:int,up:int):
	# Curved eaves. Each tile is a rib, a shadow seam, a chipped snow lip and an end cap.
	for i in range(-span,span+1):
		var u=float(i)/span
		var lift=roundi(pow(absf(u),3.7)*up)
		var base=y+lift
		var depth=roundi((1.-absf(u)*.587)*tiles)
		rect(i,base-3,1,depth+5,0)
		rect(i,base,1,depth,2)
		for j in depth:
			var along=roundi(i/(1.-.009*j))
			var c=4 if posmod(along,5)==1 else 2
			if posmod(along,5)==3:c=5
			if j>depth*.58:c+=1
			if j%6==1:c=3
			if j>depth*.78 and flip(.481):c=8
			dot(i,base+j,c)
		rect(i,base-1,1,2,1 if i%4!=0 else 25)
		if i%4==0:dot(i,base,8)
		if i%3==1:dot(i,base+1,6)
		var snow_line=base+depth
		rect(i,snow_line,1,3,9)
		dot(i,snow_line+2,11)
		if flip(.374):rect(i,snow_line-1,1,roll(1,3),10)
		if i%9==0:
			snow(i,snow_line+2,roll(2,6),1,flip(.5))
	for s in [-1,1]:
		poly([[span-15,y+up+6],[span-4,y+up+13],[span+4,y+up+18],[span+2,y+up+7],[span-3,y+up],[span-11,y+up-4]],1,s)
		line((span-13)*s,y+up+5,(span+3)*s,y+up+18,8)
		line((span-11)*s,y+up-3,(span-3)*s,y+up+1,26)
		oval((span-5)*s,y+up+6,2,2,26)
		line((span-6)*s,y+up-1,(span-6)*s,y+up-9,21)
		oval((span-6)*s,y+up-11,2,2,26)
		rect((span-7)*s,y+up-13,4,1,27)
		dot((span-6)*s,y+up-14,22)
func gateway(name:String="beam"):
	start(name,222,111,103)
	for s in [-1,1]:
		for j in 4:
			ridge(s*53-10-j*4,33+j*5,21+j*8,4,22+(j%2),24)
			for t in [-1,1]:rect(s*53+(9+j*4)*t-2,34+j*5,4,2,26)
		for y in [30,42,50]:ridge(-72,y,145,4,22,25)
		var cx=71*s
		line(cx,30,cx,22,22)
		glow_box(cx,17,true)
		line(s*47,31,s*34,23,21)
		line(s*34,23,s*18,19,22)
		line(s*18,19,0,17,22)
		for j in range(1,5):
			var x=s*(6+j*8)
			var y=18+j*2
			rect(x-2,y-6,5,6,24 if j%2 else 30)
			rect(x-1,y-5,2,4,26 if j%2 else 32)
	roof(99,51,28,14)
	for x in range(-68,69,17):
		var y=80-roundi(13.*absf(x)/76.)+roundi(7.*pow(absf(x)/71.,3.))
		snow(x,y,10,1)
	ridge(-20,25,41,23,1,26)
	ridge(-18,27,37,19,1,24)
	var seal=[
		[".#.######","..#.....#","#.......#","#.#####.#","#.#...#.#","#.#...#.#","#.#####.#","#.......#","#.....##."],
		[".#######.","....#....","....#....","#########","....#....","...#.#...","..#...#..",".#.....#.","#.......#"],
		[".#.######","..#.....#","#.......#","#.......#","#.......#","#.......#","#.......#","#.......#","#.....##."]]
	if name=="beam":
		for i in seal.size():
			for y in 9:
				for x in 9:
					if seal[i][y][x]=="#":dot(-15+i*11+x,41-y,27 if y<4 else 26)
	else:
		for s in [-1,1]:
			line(0,44,s*7,37,26)
			line(s*7,37,0,30,26)
			line(s*5,37,s*13,37,25)
			rect(s*14,36,1,3,27)
		line(0,32,0,42,27)
		line(-2,35,2,35,27)
	for s in [-1,1]:
		for j in 5:
			var x=s*(38+j*7)
			rect(x,47,4,2,26)
		snow(s*44,32,8,1,false)
	finish()

func shrine():
	start("pavilion",164,151,140)
	ridge(-61,1,123,8,4,9)
	ridge(-63,8,127,6,5,7)
	ridge(-54,14,109,4,2,6)
	for s in [-1,1]:
		var x=37*s
		ridge(x-6,18,13,64,22,25)
		rect(x-5,20,2,58,24)
		for y in [19,25,67,76]:ridge(x-7,y,15,3,22,26)
		var xt=51*s
		ridge(xt-3,16,7,65,22,24)
		for y in [20,31]:ridge(-49 if s==-1 else 17,y,34,4,23,25)
		for j in range(6):rect(s*(17+j*5),20,2,12,22)
		for j in range(3):
			ridge(x-11-j*3,71+j*5,23+j*6,4,22+j%2,26)
		glow_box(58*s,57)
		line(58*s,65,58*s,88,21)
	ridge(-56,71,113,6,23,25)
	roof(73,83,29,17)
	poly([[-49,104],[-32,111],[0,133],[31,113],[50,104],[-2,109]],3)
	for i in range(-37,38,4):
		line(0,130,i,107,6 if i%8==3 else 5)
	snow(-2,127,9,2)
	oval(0,132,4,4,22)
	oval(-1,133,2,3,26)
	rect(0,136,1,3,27)
	finish()

func build():
	pine_needle()
	cliff_stone()
	stone_lamp()
	slab()
	pillar()
	gateway()
	gateway("lintel")
	shrine()
	floor_tiles()

func floor_tiles():
	for layer in ["snow","ground","water","deck"]:
		start(layer,256,256,255)
		ox=0
		var plain=layer=="snow"
		var water=layer=="water"
		var stone=layer=="ground"
		canvas.fill(colors[10 if plain else 4 if water else 7 if stone else 5])
		if plain or water:
			for i in (262 if plain else 352):
				var x=roll(0,255)
				var y=roll(0,255)
				var rx=roll(6,26)
				var ry=roll(2,9)
				var tone=([4,5,16,17,3] if water else [9,10,10,11,9])[roll(0,4)]
				for j in range(-1,2):
					for k in range(-1,2):
						if x+256*j< -rx-6 or x+256*j>261+rx or y+256*k< -ry-6 or y+256*k>261+ry:continue
						oval(x+256*j,y+256*k,rx,ry,tone)
				for j in 7:
					rect(x+roll(-rx,rx),y+roll(-ry-3,ry+3),roll(1,7),roll(1,2),tone)
			for i in (790 if water else 572):
				var x=roll(0,255)
				var y=roll(0,255)
				var length=roll(1,12) if water else roll(1,4)
				rect(x,y,length,1,[6,7,8,18][roll(0,3)] if water else roll(9,12))
				if i%6==0:rect(x+length-1,y+1,roll(1,4),1,11 if water else 10)
		else:
			var height=16 if stone else 8
			for j in range(0,256,height):
				var x=-16 if j%(2*height) else -32
				while x<256:
					var width=[16,24,32][roll(0,2)] if stone else [20,28,36][roll(0,2)]
					var lit=roll(7,8) if stone else roll(6,8)
					rect(x+1,j+1,width-1,height-1,lit)
					rect(x+1,j+height-1,width-2,1,lit+1)
					rect(x+1,j+3,1,height-4,lit+1)
					rect(x+3,j+1,width-3,1,lit-1)
					rect(x+width-1,j+2,1,2,lit-2)
					dot(x+1,j+height-1,lit-1)
					for i in 4:
						rect(x+roll(2,width-6),j+roll(2,height-2),roll(1,4),1,lit+(1 if i>2 else -1))
					if flip(.136):
						var a=x+roll(3,width-7)
						line(a,j+height,a+3,j+height-4,lit-2)
						line(a+3,j+height-4,a+1,j+height-6,lit-2)
					x+=width
		finish()
