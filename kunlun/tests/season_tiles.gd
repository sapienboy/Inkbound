extends "res://tests/pixel_land.gd"
## Paint the five new ground materials as seamless 256² pixel fields. One image
## addresses a 12.8 × 25.6 area on the ground. Channels are pigment, not noise maps.
const S="res://assets/seasons/"
const W=256
func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(S))
	for c in TINT:colors.append(Color(c))
	for s in ["578073","75927a","91ab89","a7ba8c","b9c99b","ccce9f","d3d2ae",
		"ad7950","c58e5d","d79e69","e0b979","e0c096","f3d7a1","e4c699",
		"668788","729594","88a5a0","9cb4a5","acc0a8","896d51","8f947e",
		"6e8290","7b8c9a","80929e","8397a5","91a1ab","95a5b1",
		"7293b4","62829f","7091ab","859fc1","95b2c8","a2bacf","b6ccd7"]:
		colors.append(Color(s))
	meadow()
	clay()
	river()
	squares()
	glacier()
	quit()

func tile(tag:String,ink:int):
	start(tag,W,W,255)
	ox=0
	canvas.fill(colors[ink])

func paint():
	var err=canvas.save_png(S+key+".png")
	assert(err==OK)
	print("Ground ",key," ",canvas.get_size())

func fleck(x:int,y:int,w0:int,h0:int,ink:int):
	for i in range(-h0,h0+1):
		var width=maxi(1,int(w0*sqrt(maxf(.0,1.-pow(i/(h0+.5),2.)))))
		var start_x=posmod(x-width,W)
		var end_x=start_x+width*2+1
		rect(start_x,posmod(y+i,W),end_x-start_x,1,ink)
		if end_x>W:rect(0,posmod(y+i,W),end_x-W,1,ink)

func dust(n:int,range0:Array,dx:int,dy:int):
	for j in n:
		var x=roll(0,255)
		var y=roll(0,255)
		var rx=roll(int(dx*.21),dx)
		var ry=roll(int(dy*.24),dy)
		var c=range0[roll(0,range0.size()-1)]
		fleck(x,y,rx,ry,c)
		for i in roll(2,8):fleck(x+roll(-rx-4,rx+4),y+roll(-ry-2,ry+2),roll(1,5),roll(0,1),c)

func meadow():
	tile("moss",44)
	dust(307,[43,44,45,46],24,9)
	dust(315,[42,43,44,46,47],12,3)
	for j in 1394:
		var x=roll(0,255)
		var y=roll(2,251)
		var h0=roll(0,2)
		rect(x,y,roll(1,4),1,roll(43,45))
		if flip(.371):
			var dx=roll(-5,4)
			line(x,y,x+dx,y+h0,42 if flip() else 47)
			dot(x+dx,y+h0+1,46 if flip(.87) else 26)
		if flip(.18):
			var d0=-1 if flip() else 1
			line(x,y,x+d0*4,y+3,42)
			line(x+d0,y+1,x+d0*7,y+2,47)
			line(x,y,x-d0*3,y+1,43)
	# Bamboo sheaths and the fallen leaf's narrow point against pale lichen.
	for j in 49:
		var x=roll(12,244)
		var y=roll(8,244)
		for i in roll(1,5):
			x+=roll(-6,9)
			y+=roll(-3,5)
			var a=roll(3,8)*(1 if flip() else -1)
			var b=roll(-4,4)
			line(x,y,x+a,y+b,42)
			line(x,y+1,x+a*.63,y+b*.74+1,27 if flip(.23) else 46)
			dot(x,y+1,49 if flip(.19) else 43)
	paint()

func clay():
	tile("ochre",52)
	dust(286,[51,52,53,54,55],22,8)
	dust(178,[50,51,52,53],11,4)
	for i in 1313:
		var x=roll(1,254)
		var y=roll(1,254)
		var n=roll(2,6)
		rect(x,y,n,1,50 if flip(.853) else 49)
		rect(x,y+1,n-1,1,54)
		if i%9==0:dot(x+1,y+1,33)
	for i in 34:
		var x=roll(17,243)
		var y=roll(12,245)
		for j in roll(3,9):
			var a=x+roll(-13,13)
			var b=y+roll(-7,7)
			var c=[32,33,34,50,52,27,51][roll(0,6)]
			rect(a,b,roll(2,5),1,49)
			rect(a,b+1,3,1,c)
			rect(a+1,b+2,2,1,27 if flip() else c)
			if j%4==0:
				line(a,b+1,a-2,b+2,c)
				line(a+1,b+2,a+2,b+3,c)
	paint()

func river():
	tile("shallows",57)
	dust(247,[56,57,58,59],27,5)
	for j in 832:
		var x=roll(0,255)
		var y=roll(1,251)
		var n=roll(1,22)
		rect(x,y,n,1,56 if flip() else 58)
		if flip(.16):
			rect(x+roll(-3,3),y+1,maxi(1,n-2),1,60)
			rect(x+roll(-3,3),y+2,3,1,10)
		if flip(.056):
			oval(x,y,5,1,56)
			line(x-2,y+1,x+4,y+1,57)
			rect(x-1,y+1,2,1,20)
	paint()

func squares():
	tile("rainstone",4)
	for j in range(0,256,16):
		var x=0 if j%32 else -16
		while x<256:
			var shade=roll(63,66)
			var width=[16,32,32,48][roll(0,3)]
			width=mini(width,256-x if j%32 else 272-x)
			var off=roll(1,width-4)
			var faded=roll(4,10)
			var plant=flip(.182)
			for shift in [x,x+256,x-256]:
				if shift>=256 or shift+width<0:continue
				rect(shift+1,j+1,width-1,15,shade)
				rect(shift+1,j+1,width-1,1,62)
				rect(shift+1,j+1,1,15,5)
				rect(shift+2,j+15,width-4,1,67)
				rect(shift+off,j+14,4,1,66)
				for i in range(faded):
					var xx=shift+roll(2,width-4)
					var yy=j+roll(3,13)
					rect(xx,yy,roll(1,3),1,shade-1 if i%2 else 67)
				if plant:
					line(shift+off,j+1,shift+off+2,j+4,5)
					line(shift+off+2,j+4,shift+off,j+6,62)
					line(shift+off,j+6,shift+off+1,j+7,63)
					rect(shift+off-1,j+1,5,1,4)
					rect(shift+off,j,4,1,17)
			x+=width
	paint()

func frost_scratch(tip:Vector2,dir:float,strength:float,depth:int):
	var start=tip
	for i in (6 if depth==2 else 4):
		var step=Vector2.from_angle(dir+rng.randf_range(-.731,.731))*strength*Vector2(1.,.793)
		var end=start+step
		if end.x>252 or end.y>251 or end.x<4 or end.y<5:return
		line(start.x,start.y,end.x,end.y,68 if depth==2 else 70)
		if depth>0:line(start.x,start.y+1,end.x,end.y+1,73)
		if i%3==0 and depth>0:frost_scratch(end,dir+rng.randf_range(-1.23,1.23),strength*.59,depth-1)
		strength*=.85
		start=end

func glacier():
	tile("glacier",70)
	dust(320,[69,70,71,72],26,8)
	dust(165,[68,69,70,71,72,73],9,3)
	for i in 14:
		var at=Vector2(roll(20,235),roll(20,235))
		var a=rng.randf()*TAU
		frost_scratch(at,a,rng.randf_range(11.,21.),2)
		frost_scratch(at,a+PI,rng.randf_range(8.,15.),1)
	for i in 556:
		var x=roll(1,249)
		var y=roll(2,250)
		rect(x,y,roll(1,4),1,roll(69,74))
		if i%4==0:dot(x+1,y+1,72)
	paint()
