extends "res://tests/season_paint.gd"
## Ground-plane details, fixed to world positions. The last two rows are
## footing stones and route cues, never upright props or new colliders.
const WIDTH=128
const HIGH=72
const TOTAL=6
var field=Image.create(WIDTH*6,HIGH*TOTAL,false,Image.FORMAT_RGBA8)
var hue=0

func _initialize():
	for c in TINT+SAGE+MAPLE+ICE+LOTUS:colors.append(Color(c))
	for district in 6:
		hue=district
		for layer in TOTAL:
			start("soil%d_%d"%[hue,layer],WIDTH,HIGH,HIGH/2)
			match layer:
				0:root_bed()
				1:litter()
				2:cobbles()
				3:spill()
				4:threshold()
				5:cue()
			field.blit_rect(canvas,Rect2i(0,0,WIDTH,HIGH),Vector2i(WIDTH*hue,HIGH*layer))
	var ok=field.save_png(OUT_SCENE+"ground_marks.png")
	assert(ok==OK)
	var proof=Image.create(field.get_width(),field.get_height(),false,Image.FORMAT_RGBA8)
	proof.fill(Color("849ba3"))
	proof.blend_rect(field,Rect2i(Vector2i.ZERO,field.get_size()),Vector2i.ZERO)
	proof.resize(proof.get_width()*2,proof.get_height()*2,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/ground-marks.png"))
	quit()

func pebble(x:int,y:int,r:int,lit:int):
	var h0=maxi(1,roundi(r*.52))
	oval(x+1,y-2,r+1,h0,lit-3)
	oval(x,y,r,h0,lit-2)
	oval(x-1,y+1,maxi(1,r-1),maxi(1,h0-1),lit-1)
	rect(x-r+1,y+2,r,1,lit)

func leaf_fall(x:int,y:int,r:int,c:int):
	var s=1 if flip() else -1
	var dx=roll(2,r+2)*s
	var dy=roll(-r,r)
	if hue==2:
		line(x,y,x-dx*.612,y-dy*.612,23)
		for i in [-1,1]:
			leaf(x,y,dx+i*dy*.82,dy-i*dx*.69,.656,c-1,c)
		leaf(x,y,dx*1.4,dy*1.4,1.,c,c+1)
	elif hue==1:
		leaf(x,y,dx*2,dy,.826,c,c+2,.97)
		dot(x,y,c-1)
	elif hue==3:
		leaf(x,y,dx*1.63,dy,1.537,c,c+2,.37)
		line(x,y,x+dx,y+dy*.776,c+1)
	elif hue in [0,5]:
		rect(x,y,roll(2,5),1,c)
		dot(x+1,y+1,c+2)
	else:
		line(x,y,x+dx,y+dy,c)
		line(x,y+1,x+dx*.657,y+dy*.567+1,c+2)

func mulch()->int:
	match hue:
		0:return roll(6,9) if flip(.851) else 31
		1:return G+roll(1,4) if flip(.731) else 24
		2:return A+roll(2,6) if flip(.821) else 26
		3:return L+roll(3,6) if flip(.632) else 16
		4:return roll(3,5)
		_:return F+roll(4,6)

func root_bed():
	var root_color=[3,G,21,14,1,F+1][hue]
	for j in 8:
		var a=j*TAU/8.+rng.randf_range(-.237,.237)
		var x=cos(a)*roll(28,49)
		var y=sin(a)*roll(12,25)
		var d=rng.randf_range(.51,.84)
		var mx=x*d+roll(-4,6)
		var my=y*d+roll(-4,4)
		for k in range(4):
			var tone=root_color+(1 if k==3 else 0)
			line(0,k,mx,my+k,tone)
			if k>1:line(mx,my+k,x,y,root_color+1)
		line(-2,4,mx,my+4,root_color+2)
		if j%2:line(mx,my+1,x*.812-6,y+5,root_color+1)
		if hue in [0,5]:snow(roundi(mx),roundi(my+1),6,2,flip())
		for k in range(4):leaf_fall(roundi(x*.8)+roll(-9,9),roundi(y)+roll(-5,4),5,mulch())
	for j in range(11):
		var x=roll(-29,29)
		var y=roll(-10,11)
		pebble(x,y,roll(2,6),[8,G+4,25,17,5,F+6][hue])

func litter():
	for cluster in [[-33,7],[2,-8],[31,12]]:
		for j in range(18):
			var x=cluster[0]+roll(-16,16)
			var y=cluster[1]+roll(-9,9)
			leaf_fall(x,y,roll(3,6),mulch())
		if hue==0:
			for i in 3:pine_spray(cluster[0]+roll(-6,6),cluster[1]+roll(-4,2),4,1,flip())
		if hue==3:waterleaf(cluster[0],cluster[1],roll(6,11),1)

func cobbles():
	var ink=[8,6,25,17,5,F+6][hue]
	for j in range(22):
		var x=roll(-49,49)
		var y=roll(-21,21)
		pebble(x,y,roll(1,5),ink)
		if j%3==1:
			for i in 3:leaf_fall(x+roll(-5,6),y+roll(-5,6),4,mulch())

func spill():
	if hue in [0,5]:
		for s in [-1,1]:
			var x=0
			var y=0
			for i in range(5):
				var tx=x+s*roll(6,12)
				var ty=clampi(y+roll(-13,12),-22,22)
				line(x,y,tx,ty,F+3)
				line(x,y+1,tx,ty+1,F+7)
				if i%2:
					line(tx,ty,tx-s*roll(4,8),ty+roll(-11,11),F+6)
				x=tx
				y=ty
		for j in range(22):
			var x=roll(-53,53)
			var y=roll(-27,26)
			rect(x,y,roll(2,7),1,F+5)
			dot(x,y+1,F+8)
	elif hue==3:
		for j in range(5):
			var x=roll(-36,36)
			var y=roll(-23,22)
			waterleaf(x,y,roll(5,14),roll(1,2))
			rect(x-4,y-6,roll(9,21),1,19)
			if j%2:leaf_fall(x-3,y-8,5,L+4)
	else:
		for j in range(19):
			var x=roll(-41,39)
			var y=roll(-23,22)
			var c=18 if hue==1 else 7 if hue==4 else 41
			rect(x,y,roll(6,20),1,c)
			rect(x+3,y+2,roll(2,7),1,20 if hue==1 else 10)
			if j%4==1:pebble(x-2,y+3,roll(2,5),6)

func threshold():
	var col=[7,5,25,6,4,F+5][hue]
	for i in range(3):
		var y=-8+i*9
		var x=-42+roll(-6,6)
		while x<34:
			var span=roll(8,18)
			rect(x,y-1,span,9,col-3)
			rect(x+1,y,span-1,7,col-1)
			rect(x+2,y+6,span-2,1,col)
			rect(x+1,y,1,5,col)
			if flip():line(x+span*.42,y+6,x+span*.63,y+2,col-2)
			x+=span+1
	for i in range(16):
		var x=roll(-44,45)
		var y=roll(-17,-7)
		if i%3==1:pebble(x,y,roll(2,4),col)
		else:leaf_fall(x,y,4,mulch())

func cue():
	if hue in [0,5]:
		for i in range(6):
			var f=Vector2.from_angle(i*TAU/6.)
			var p=f*28.
			line(0,0,p.x,p.y,F+6)
			for s in [-1,1]:
				for length in [11.,18.]:
					var tip=f*length+f.rotated(s*.763)*8.
					line(f.x*length,f.y*length,tip.x,tip.y,F+7 if length>12 else F+5)
			dot(p.x,p.y,F+8)
	elif hue==1:
		for x in [-30,0,26]:
			for i in range(5):
				var y=roll(-7,7)
				var s=1 if flip() else -1
				leaf(x,y,roll(9,21)*s,roll(-11,9),1.68,G+2,G+4,roll(-3,3))
	elif hue==3:
		waterleaf(-9,1,18,1)
		waterleaf(15,-5,13,2)
		waterleaf(-19,-11,8,2)
		lotus_flower(-10,3,.93)
	elif hue==2:
		for j in range(13):leaf_fall(roll(-38,38),roll(-21,21),8,A+roll(3,6))
	else:
		for s in [-1,1]:
			for j in range(-3,4):
				var x=j*11
				var y=s*12
				line(x-5,y,x+5,y,25)
				line(x,y,x,y+6*s,6)
				line(x,y+6*s,x+4,y+6*s,6)
