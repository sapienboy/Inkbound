extends "res://tests/season_paint.gd"
## A pair of mandarin ducks on the ferry shallows. Each pose is drawn
## from the bill and the sail feathers down to the feathered waterline.
const CELL=Vector2i(46,32)

func _initialize():
	for c in TINT+SAGE+MAPLE+ICE+LOTUS:colors.append(Color(c))
	var sheet=Image.create(CELL.x*6,CELL.y*2,false,Image.FORMAT_RGBA8)
	for row in 2:
		for i in 6:
			start("duck%d_%d"%[row,i],CELL.x,CELL.y,24)
			body(row==0,i)
			assert(Rect2i(1,1,44,30).encloses(canvas.get_used_rect()))
			sheet.blit_rect(canvas,Rect2i(Vector2i.ZERO,CELL),Vector2i(i*CELL.x,row*CELL.y))
	assert(sheet.save_png(OUT_SCENE+"waterfowl.png")==OK)
	var proof=Image.create(sheet.get_width(),sheet.get_height(),false,Image.FORMAT_RGBA8)
	proof.fill(Color("527f87"))
	proof.blend_rect(sheet,Rect2i(Vector2i.ZERO,sheet.get_size()),Vector2i.ZERO)
	proof.resize(proof.get_width()*5,proof.get_height()*5,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/mandarins.png"))
	quit()

func body(male:bool,pose:int):
	var rise=[0,1,0,-1,0,0][pose]
	var tilt=[0,0,1,2,4,7][pose]
	var x0=10+roundi(tilt*.58)
	var y0=13+rise-tilt
	# The tips of the tail project beyond the rounded back.
	for i in range(3):
		leaf(-5,5+rise,-12+2*i,4-2*i+rise,1.51,1,4,1.174)
	oval(-1,5+rise,14,6,0)
	oval(-2,5+rise,12,5,24 if male else 41)
	oval(4,4+rise,7,4,10)
	oval(7,6+rise,6,5,29 if male else 24)
	oval(8,6+rise,4,4,37 if male else 41)
	oval(-3,6+rise,8,4,15 if male else 24)
	oval(-4,5+rise,7,3,17 if male else 41)
	for j in range(-9,2,3):
		line(j,5+rise,j+2,4+rise,19 if male else 8)
	if male:
		# Paired orange tertials and two cream bars across the breast.
		poly([[-10,6],[-13,18],[-8,16],[-2,8],[-2,6]],21,1.,0,rise)
		poly([[-9,7],[-12,17],[-8,15],[-4,8]],33,1.,0,rise)
		line(-11,16+rise,-6,10+rise,35)
		line(-10,7+rise,-2,6+rise,26)
		for dx in [1,4]:line(dx,9+rise,dx+3,3+rise,12)
	else:
		# Keep the wing markings attached through the feeding poses.
		for i in 10:dot(-9+posmod(i*7,13),3+posmod(i*3,5)+rise,10 if i%2 else 23)
	leaf(6,7,x0-5,y0-7,3.62,12,11)
	oval(x0,y0,5,5,1)
	oval(x0-1,y0+1,5,4,15 if male else 23)
	oval(x0,y0-1,4,3,11 if male else 41)
	if male:
		leaf(x0+2,y0+4,-10,-2,1.68,16,17)
		leaf(x0+3,y0+2,-10,-1,1.37,12,10)
		leaf(x0-3,y0-1,-3,-5,1.77,34,35)
	else:
		oval(x0+1,y0,2,2,11)
		line(x0-5,y0-1,x0,y0,11)
	oval(x0+1,y0,1,1,0)
	dot(x0+1,y0+1,13)
	var end_y=y0-1-roundi(tilt*.56)
	line(x0+3,y0-1,x0+7,end_y,21)
	line(x0+3,y0,x0+7,end_y+1,33 if male else 25)
	rect(x0+4,y0-1,2,1,34 if male else 26)
	for i in range(4):
		var x=roll(-17,5)
		rect(x,-1-i,roll(3,8),1,16 if i%2 else 17)
	rect(-15,0,29,1,2)
	rect(-9,1,12,1,14)
	rect(3,0,9,1,19)
	rect(-12,-2,8,1,7)
	if pose==5:
		rect(17,0,5,1,9)
		rect(19,-1,3,1,19)
