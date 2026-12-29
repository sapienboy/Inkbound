extends "res://tests/season_paint.gd"
## Cut the small windborne silhouettes at the same pitch as the trees.
## The sword is an offering orbiting the observatory, hilt up, tip down.
const CELL=64

func _initialize():
	for color in TINT+SAGE+MAPLE+ICE+LOTUS:colors.append(Color(color))
	var atlas=Image.create(CELL*4,CELL*3,false,Image.FORMAT_RGBA8)
	for i in 12:
		start("wind_%d"%i,CELL,CELL,32)
		match i:
			0:
				snow(-3,0,5,2)
				snow(2,1,4,2)
				snow(4,-2,2,1)
				dot(-7,-3,11)
				dot(8,2,10)
			1:
				for j in 26:
					var x=roll(-14,14)
					var y=roll(-8,8)
					rect(x,y,roll(1,3),1,roll(9,12))
			2,3:
				var n=G+(0 if i==2 else 2)
				leaf(-10,-2,19,2,1.71,n+1,n+4,2.1)
				leaf(-8,-1,15,2,.67,n+3,n+5,1.)
				dot(-11,-2,n+1)
			4:
				poly([[-2,-3],[-7,-2],[-5,0],[-9,4],[-4,3],[-5,7],
					[-2,5],[0,10],[2,4],[6,6],[5,2],[9,3],[6,0],[7,-2],[1,-4]],A+2)
				for j in [-1,1]:
					leaf(0,-3,6*j,5,1.85,A+4,A+5)
					line(0,-1,j*5,4,A+6)
				leaf(0,-3,0,11,1.92,A+5,A+6)
				line(-1,-2,-4,-8,A+2)
				line(-1,-1,-1,5,A+7)
			5:
				line(0,-3,-2,-8,23)
				for j in range(-6,7):
					var angle=j*.162
					var y=roundi(-3.+cos(angle)*(10 if abs(j)>1 else 7))
					line(0,-3,9.*sin(angle),y,25 if j%2 else 26)
					dot(9.*sin(angle),y,27)
			6:
				line(0,8,0,-3,F+5)
				line(0,0,0,-5,F+8)
				dot(-1,-5,F+6)
				dot(0,-8,F+8)
			7:
				line(-9,0,-3,0,F+4)
				line(-7,-1,4,-1,F+6)
				line(4,0,9,0,F+7)
				leaf(0,0,-4,4,.78,F+6,F+8)
				line(0,0,3,3,F+8)
				dot(-5,6,F+7)
				dot(6,4,F+6)
			8:
				poly([[-3,9],[-2,-20],[0,-27],[2,-21],[3,9]],F)
				poly([[-2,8],[-1,-20],[0,-25],[0,8]],F+6)
				poly([[0,8],[0,-24],[2,-16],[2,8]],F+3)
				line(-1,-20,-1,4,F+7)
				line(1,7,1,-9,F+5)
				rect(-1,10,3,12,21)
				for j in [12,15,18,21]:line(-1,j,1,j+1,26)
				oval(0,24,2,2,24)
				dot(-1,25,27)
				dot(0,24,F+7)
				for sign_v in [-1,1]:
					poly([[0,6],[7,10],[8,14],[4,11],[0,12]],23,sign_v)
					line(0,8,6*sign_v,11,25)
					line(2*sign_v,10,6*sign_v,12,27)
				oval(0,10,2,3,25)
				oval(0,10,1,2,F+5)
				dot(-1,11,F+8)
				line(1,24,8,24,24)
				line(8,24,11,21,24)
				leaf(11,21,0,-13,1.42,F+3,F+6,2.)
				leaf(11,21,4,-11,.78,F+5,F+7,.82)
			9:
				# Tapered silver mist around the astrolabe.
				for j in 32:
					var x=roll(-24,17)
					var rise=roundi(3.*sin(x*.134))+roll(-5,5)
					rect(x,rise,roll(2,11),1,roll(F+4,F+7))
			10:
				leaf(-4,-2,9,5,2.17,L+4,L+7,1.)
				line(-3,-2,0,1,L+6)
			11:
				for j in 7:
					var x=roll(-10,8)
					var y=roll(-3,2)
					rect(x,y,roll(2,5),1,F+roll(4,7))
		assert(Rect2i(1,1,62,62).encloses(canvas.get_used_rect()))
		atlas.blit_rect(canvas,Rect2i(0,0,CELL,CELL),Vector2i((i%4)*CELL,floori(i/4.)*CELL))
	assert(atlas.save_png(OUT_SCENE+"wind.png")==OK)
	var board=Image.create(CELL*4,CELL*3,false,Image.FORMAT_RGBA8)
	board.fill(Color("49616d"))
	board.blend_rect(atlas,Rect2i(0,0,CELL*4,CELL*3),Vector2i.ZERO)
	board.resize(CELL*16,CELL*12,Image.INTERPOLATE_NEAREST)
	board.save_png(ProjectSettings.globalize_path("res://../review/wind-atlas.png"))
	cloud_banks()
	quit()

func cloud_banks():
	# A pair of long cloud scrolls, darker at their waterline. Split the
	# long edge into fine dry strokes instead of using an outlined sprite.
	var roll_out=Image.create(384,176,false,Image.FORMAT_RGBA8)
	for row in 2:
		start("cloud_%d"%row,384,88,48)
		for i in 3:
			var lobes=[]
			for k in 11:
				var x=-129+k*26+roll(-10,10)
				var y=8.*sin(x*.026+row*1.323)+6.-11.*i
				var power=1.-absf(x)/172.
				var rx=roll(15,31)
				var ry=roll(9,26)*power
				lobes.append(Vector4(x,y,rx,ry))
			for shape in lobes:
				var x=shape.x
				var y=shape.y
				var rx=shape.z
				var ry=shape.w
				var shade=F+3+i
				oval(x,y,rx,ry,shade)
				for j in range(2):
					oval(x-2,y-j-1,rx-1,ry-1,shade+1)
				for j in 22:
					var u=rng.randf_range(-.95,.95)
					var a=x+u*rx
					var b=y+ry*sqrt(1.-u*u)
					rect(a,b-roll(0,5),roll(1,8),1,shade+roll(0,2))
				for j in 15:
					rect(x-roll(8,36),y-roll(0,8),roll(9,43),1,shade+roll(0,1))
			for shape in lobes:
				if not flip(.22):continue
				for j in 50:
					var u=float(j)/50.
					var a=u*TAU*.947
					var r=(1.-u)*shape.w*.791
					dot(shape.x+1.516*cos(a)*r,shape.y+sin(a)*r,F+6)
		for x in 384:
			for y in 88:
				var tone=canvas.get_pixel(x,y)
				if tone.a<.1:continue
				var taper=smoothstep(.0,47.,minf(x,383-x))*smoothstep(.0,24.,minf(y,87-y))
				var alpha=taper*clampf(.744+.293*sin(x*.032)+.17*sin(y*.813),.0,1.)
				canvas.set_pixel(x,y,Color(tone,alpha))
		roll_out.blit_rect(canvas,Rect2i(0,0,384,88),Vector2i(0,row*88))
	assert(roll_out.save_png(OUT_SCENE+"cirrus.png")==OK)
	var proof=Image.create(384,176,false,Image.FORMAT_RGBA8)
	proof.fill(Color("425977"))
	proof.blend_rect(roll_out,Rect2i(0,0,384,176),Vector2i.ZERO)
	proof.resize(1152,528,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/cirrus.png"))
