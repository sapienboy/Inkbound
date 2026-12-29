extends "res://tests/season_paint.gd"
## Buildings attach to the original pillar anchors. Pilings, footings and
## lantern centres are measured in the same twenty-pixel projection.
const SET=["","cane","ridge","port","shrine","astral"]
const TIMBER=[0,43,22,23,2,60]
const TRIM=[0,46,26,26,25,65]
const TILE=[0,44,2,15,1,62]
var zone=1
var wood=0
var trim=0
var tile=0

func _initialize():
	for c in TINT+SAGE+MAPLE+ICE+LOTUS:colors.append(Color(c))
	for i in range(1,6):
		zone=i
		wood=TIMBER[i]
		trim=TRIM[i]
		tile=TILE[i]
		wayside()
		plaque()
		posts()
		entrance(false)
		entrance(true)
		lodge()
		swords()
	var file=FileAccess.open(OUT_SCENE+"buildings.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(info))
	file.close()
	print(info.size()," buildings. Cropped: ",report)
	assert(report.is_empty())
	quit()

func cord(x:int,y:int,length:int,red:bool):
	var end=y-length
	var col=31 if red else 25
	line(x,y,x,end+4,22)
	rect(x-2,end+6,5,3,21)
	rect(x-1,end+7,3,2,26)
	dot(x-1,end+8,28)
	line(x-1,end+5,x-2,end,col)
	line(x,end+5,x+1,end,col+1)
	line(x+1,end+5,x+3,end+1,col)

func reed_post(x:int,y:int,h0:int,r:int):
	rect(x-r-1,y,2*r+2,h0,G)
	rect(x-r,y+1,2*r,h0-1,G+2)
	rect(x-r,y+1,r,h0-1,G+3)
	rect(x-r,y+1,1,h0-1,G+5)
	for k in range(y+4,y+h0-1,13):
		rect(x-r-1,k,2*r+3,2,G)
		rect(x-r,k+1,2*r,1,G+5)
		dot(x-r,k+2,G+7)
	for i in range(h0/5):
		var yy=roll(y+1,y+h0-4)
		rect(x+roll(-r,r-1),yy,1,roll(1,4),G+roll(2,4))

func binding(x:int,y:int,r:int):
	for j in range(4):line(x-r,y+j,x+r,y+j+2,22 if j%2 else 26)
	line(x-r,y+1,x-r/2,y-2,25)
	dot(x-r,y-2,27)

func orb(x:int,y:int,r:int,cold:bool=false):
	var dark=F+1 if cold else 23
	var mid=F+4 if cold else 34
	var hot=F+6 if cold else 27
	oval(x,y,r,r+2,dark)
	oval(x,y+1,r-1,r,mid)
	oval(x-1,y+1,r-2,r-1,hot)
	oval(x-2,y+1,maxi(1,r/3),r-3,F+8 if cold else 13)
	for s in [-1,1]:
		rect(x-r+2,y+s*(r+1),2*r-3,1,21)
		rect(x-r+3,y+s*(r+2),2*r-5,1,trim)

func brazier(x:int,y:int,span:int):
	for s in [-1,1]:
		poly([[0,0],[span,0],[span-5,-5],[0,-7]],22,s,x,y)
		line(x+s*span,y,x+s*(span-5),y-5,25)
		line(x+s*(span-5),y-5,x,y-6,26)
		for i in 5:
			var dx=roll(0,span-5)*s
			var dy=roll(6,15)
			leaf(x+dx,y,roll(-4,3),dy,2,32,34,.82)
		leaf(x,y,3*s,10,2.42,35,28,1.)
	rect(x-span-1,y,2*span+3,2,21)
	rect(x-span,y+1,2*span+1,1,26)
	leaf(x-2,y+2,1,10,1.737,28,13,-2.)

func halo(x:int,y:int,r:int,c:int):
	for i in range(2):
		var n=r*8
		for j in n:
			var a=TAU*j/n
			dot(x+cos(a)*(r-i),y+sin(a)*(r-i),c if i==1 else 1)

func wayside():
	start(SET[zone]+"_lamp",68,85,75)
	oval(0,0,12,3,1)
	match zone:
		1:
			ridge(-10,1,21,4,2,5)
			for x in [-4,4,0]:reed_post(x,5,26,2)
			binding(0,10,6)
			orb(0,35,8)
			for x in [-9,-5,5,9]:
				line(x,26,x,44,22)
				line(x+1,28,x+1,43,25)
			for y in [24,26,43,45]:ridge(-11,y,23,2,23,26)
			poly([[-16,47],[0,56],[16,47]],G+1)
			for i in range(-14,15,3):line(0,55,i,47,G+roll(2,5))
			bar_top(0,57)
			leaf_fan(2,53,1,G+2)
			for s in [-1,1]:cord(s*12,46,11,false)
		2:
			ridge(-11,1,23,4,22,25)
			ridge(-8,5,17,3,23,26)
			ridge(-5,8,11,15,21,26)
			rect(-4,8,3,15,24)
			for i in [-1,1]:
				line(i*5,15,i*9,27,25)
				line(i*9,27,i*16,30,24)
				cord(i*14,28,12,true)
			ridge(-7,20,15,5,23,26)
			brazier(0,29,13)
			for i in 6:dot(roll(-8,9),roll(45,52),34 if i%2 else 27)
		3:
			for s in [-1,1]:
				ridge(s*6-2,0,5,14,23,25)
				line(0,12,s*7,35,15)
				leaf(s*3,17,s*11,12,2.114,16,18,s*3.)
			ridge(-12,10,25,4,22,26)
			binding(0,8,11)
			ridge(-3,14,7,17,16,19)
			orb(0,35,8)
			for s in [-1,1]:
				for i in 3:
					var x=s*(16-i*3)
					var y=38+i*3
					leaf(s,27,x,y-27,2.381,L+2+i,L+6+i,s*1.89)
					line(s*4,29,x,y,L+4+i)
			oval(0,26,6,2,15)
			rect(-4,27,9,1,26)
			waterleaf(9,1,10,2)
			for i in range(4):rect(roll(-19,-4),roll(-2,1),roll(3,9),1,17)
		4:
			ridge(-13,0,27,4,3,5)
			ridge(-10,4,21,4,2,26)
			ridge(-6,8,13,18,2,5)
			rect(-4,9,2,16,4)
			for y in [11,21,25,28]:ridge(-9,y,19,2,21,25)
			orb(0,35,7)
			for s in [-1,1]:
				line(s*8,29,s*8,43,1)
				line(s*9,29,s*9,43,24)
				poly([[0,42],[14,42],[18,48],[11,46],[0,53]],2,s)
				line(s*17,46,s*7,44,6)
				line(s*11,46,0,53,5)
				cord(s*14,43,14,true)
			ridge(-5,49,11,3,1,26)
			poly([[0,64],[-3,55],[0,51],[4,55]],25)
			line(-1,53,0,62,28)
		5:
			for i in [-1,1]:
				poly([[0,0],[14,1],[10,6],[13,22],[6,17],[1,29]],F+2,i)
				line(i*13,21,i*5,5,F+5)
				line(i*13,19,i*10,2,F+6)
			ridge(-6,9,13,12,F+1,F+4)
			ridge(-8,19,17,3,23,27)
			halo(0,35,14,26)
			halo(0,35,12,F+5)
			for s in [-1,1]:
				oval(15*s,35,2,2,26)
				icicle(11*s,24,2,9)
			poly([[0,24],[-6,35],[0,48],[6,35]],F+4)
			poly([[0,24],[-5,35],[0,47]],F+7)
			line(0,26,0,46,F+8)
			oval(0,51,2,3,26)
			icicle(0,60,2,6)
			snow(-3,4,7,1)
	save_piece()

func bar_top(x:int,y:int):
	oval(x,y,3,3,21)
	oval(x-1,y+1,1,2,26)
	dot(x-1,y+2,28)

func plaque():
	start(SET[zone]+"_stele",68,95,81)
	oval(0,0,13,3,1)
	ridge(-11,1,23,5,3,6)
	ridge(-8,6,17,2,2,trim)
	match zone:
		1:
			for i in range(-2,3):reed_post(i*4,8,roll(39,52),2)
			for y in [14,44]:binding(0,y,12)
			ridge(-6,20,13,21,22,26)
			for j in 3:leaf(-2,22+5*j,6,5,.84,26,28)
			leaf_fan(-1,48,-1,G+3)
		2:
			ridge(-5,9,11,45,22,25)
			for j in 4:
				ridge(-10,12+11*j,21,3,23,26)
				ridge(-7,15+11*j,15,2,22,25)
			for i in [-1,1]:
				line(-12,51,12,53,26)
				cord(i*10,51,27+i*3,true)
				cord(i*8,52,17-i*5,false)
			tiny_roof(0,51,15)
			bar_top(0,64)
		3:
			ridge(-5,8,11,47,22,25)
			for j in range(7):
				var y=10+2*j
				line(-7,y,7,y+3,24)
				line(-7,y+1,7,y+4,26)
			halo(-12,21,8,25)
			ridge(-16,37,33,7,22,26)
			ridge(-11,46,23,7,23,26)
			for y in [40,49]:
				line(-8,y,8,y,25)
				for s in [-1,1]:line(8,y,4,y+2*s,26)
			oval(0,57,4,3,22)
			leaf(2,27,12,3,2.12,16,19,2.)
		4:
			ridge(-9,8,19,43,2,5)
			rect(-8,9,4,40,3)
			ridge(-12,49,25,4,2,5)
			ridge(-9,53,19,3,3,6)
			ridge(-6,56,13,3,2,5)
			halo(0,66,6,26)
			oval(0,66,2,2,25)
			ridge(-4,16,9,30,26,28)
			for i in 6:
				var y=22+i*3
				line(-3,y,3,y+2,30)
				rect(roll(-2,2),y,1,3,32)
			rect(0,20,1,21,31)
			cord(10,50,24,true)
		5:
			ridge(-6,8,13,9,F+2,F+6)
			ridge(-9,16,19,3,23,26)
			poly([[-6,20],[-10,48],[0,70],[10,49],[7,20]],F+2)
			poly([[-5,20],[-8,48],[0,69],[0,20]],F+5)
			poly([[-8,48],[0,69],[9,49],[0,43]],F+6)
			line(-7,48,0,69,F+8)
			line(0,44,0,67,F+7)
			line(0,21,0,43,F+4)
			halo(0,33,12,26)
			halo(0,33,7,25)
			oval(0,33,2,2,28)
			icicle(9,29,2,11)
			snow(-4,7,6,2)
	save_piece()

func swords():
	start(SET[zone]+"_relic",116,168,137)
	# The embedded blade keeps 藏锋岭 and 悬剑崖 legible on every route.
	# The guard and grip are framed by the local material rather than a decal.
	var dark=[0,G,21,14,1,F+1][zone]
	var mid=[0,G+2,23,16,3,F+3][zone]
	var light=[0,G+5,25,18,5,F+6][zone]
	var cap=[0,G+7,26,19,7,F+8][zone]
	var width=[0,4,8,5,7,6][zone]
	var low=[0,67,58,65,63,71][zone]
	var high=[0,104,93,101,102,109][zone]
	for s in [-1,1]:
		var end=width*s
		poly([[0,4],[end,18],[end,low-1],[0,low+3]],dark if s>0 else mid)
		line(end,17,end,low-1,1)
		line(end-s,18,end-s,low-3,light if s<0 else mid)
		line(0,8,0,low,cap)
		if zone==2 or zone==4:
			for y in range(21,low-7,7):
				line(0,y,end-s,y+3,mid)
		if zone==5:
			poly([[0,25],[5,50],[17,68],[8,42]],F+3,s)
			line(s*16,67,s*7,40,F+6)
	# Wind-wrapped grip, pommel, and a raised central boss.
	ridge(-4,low,9,high-low,wood,trim)
	for y in range(low+4,high-2,4):
		line(-4,y,3,y+2,wood+1)
		line(-4,y+2,3,y,wood+2)
	for y in [low+2,low+7,high-3]:ridge(-5,y,11,3,22,26)
	halo(0,high+4,6,trim)
	oval(0,high+4,3,3,light)
	for s in [-1,1]:
		var arm=[0,16,23,19,19,17][zone]
		var rise=[0,5,17,11,14,12][zone]
		poly([[0,-7],[8,-2],[arm,rise-6],[arm+2,rise],[arm-4,rise-1],[7,3],[0,5]],22,s,0,low)
		poly([[0,-5],[8,1],[arm,rise-2],[arm+1,rise],[arm-5,rise-2],[6,4],[0,5]],trim,s,0,low)
		line(6*s,low+4,(arm-3)*s,low+rise-1,27)
		oval(s*(arm-3),low+rise-3,2,2,26)
		halo(0,low,6,26)
		oval(0,low,4,4,mid)
		oval(-1,low+1,1,1,cap)
	match zone:
		1:
			# Tied bamboo rests and a small wind chime beneath the guard.
			for s in [-1,1]:
				reed_post(s*10,2,roll(33,45),2)
				leaf_fan(s*10,36,s,G+2)
				binding(0,21,13)
			cord(15,low+3,27,false)
			for j in range(4):leaf_fan(1,high+3,1,G+roll(1,4))
		2:
			for j in range(5):
				var x0=j*7+4
				var y0=high+roundi(4.7*sin(j*1.3))
				var x1=x0+7
				var y1=high+roundi(4.7*sin((j+1)*1.3))
				for k in range(7):
					line(x0,y0+k,x1,y1+k,30 if k<3 else 32 if k<6 else 34)
			for j in [0,3]:line(38,high+j,46,high+j-5,31)
			cord(-18,low+7,27,true)
		3:
			for s in [-1,1]:
				line(11*s,low+1,11*s,low-5,21)
				orb(11*s,low-7,4)
				cord(11*s,low-12,14,true)
			halo(0,36,10,25)
			halo(6,28,6,24)
			for j in range(3):binding(0,13+j*4,7)
		4:
			for s in [-1,1]:
				halo(11*s,low+5,9,25)
				cord(18*s,low+3,21,true)
			ridge(-3,low-28,7,24,26,28)
			for j in range(5):
				line(-2,low-12-j*3,2,low-10-j*3,31)
			rect(0,low-25,1,18,30)
			halo(0,high+3,12,25)
			line(0,high+6,0,high+20,26)
		5:
			halo(0,low+4,21,26)
			halo(0,low+4,15,F+5)
			for s in [-1,1]:
				icicle(14*s,low-9,2,13)
				oval(21*s,low+4,2,2,F+6)
			leaf(0,high+9,0,14,3,F+5,F+7)
	# Embedded stone with faceted planes and a cracked collar.
	poly([[-20,-1],[-14,9],[-7,12],[8,11],[13,8],[20,-1],[9,-5],[-6,-6]],1)
	poly([[-17,0],[-13,8],[-6,11],[1,9],[-3,-4]],mid)
	poly([[-4,-4],[2,9],[10,8],[8,-3]],dark)
	poly([[7,-3],[11,8],[16,1]],mid)
	poly([[-13,7],[-7,12],[7,11],[11,8],[0,6]],light)
	line(-9,10,-4,8,cap)
	line(-4,8,2,7,dark)
	if zone==1:lichen(1,6,8)
	if zone==3:
		waterleaf(-10,1,9,2)
		rect(0,-4,20,1,18)
	if zone==5:snow(2,9,10,2)
	for i in range(9):
		var x=roll(-22,21)
		var y=roll(-6,0)
		rect(x,y,roll(2,4),1,mid if i%2 else light)
	save_piece()

func tiny_roof(x:int,y:int,r:int):
	poly([[-r,-2],[-r-3,5],[-r+4,3],[-2,12],[3,12],[r-3,3],[r+4,5],[r,-2]],1,1.,x,y)
	for i in range(-r,r+1,3):
		var yy=y+roundi(4*pow(absf(float(i)/r),3.))
		line(x,y+11,x+i,yy,tile+2)
		dot(x+i,yy-1,trim)
	rect(x-4,y+10,9,2,trim)

func posts():
	start(SET[zone]+"_post",56,129,117)
	oval(0,0,12,4,1)
	ridge(-12,1,25,5,3,6)
	ridge(-10,6,21,4,2,5)
	if zone==1:
		for x in [-5,5,0]:reed_post(x,9,91,3)
		for y in [11,16,37,72,85]:binding(0,y,8)
		for i in range(9):leaf(0,6,roll(-18,18),roll(2,13),.833,G+2,G+5,-2)
	else:
		ridge(-7,10,15,91,wood,trim)
		rect(-6,11,3,88,wood+1)
		for j in range(33):
			var x=roll(-5,5)
			rect(x,roll(13,86),1,roll(1,7),wood+1 if flip() else wood)
		for y in [11,18,68,76,89]:ridge(-9,y,19,3,wood,trim)
		match zone:
			2:
				for i in range(5):line(-9,35+i*2,8,38+i*2,31+i%3)
				cord(-8,38,21,true)
				line(-8,42,-19,35,32)
				line(-9,43,-15,42,33)
				for i in range(7):rect(roll(-17,12),roll(-2,2),roll(2,5),1,A+roll(2,6))
			3:
				for y in [24,29,34]:binding(0,y,9)
				halo(6,45,7,26)
				halo(10,38,7,25)
				cord(12,37,15,false)
				ridge(-12,12,25,3,23,26)
			4:
				for y in [27,42,57]:
					ridge(-8,y,17,2,1,5)
					for s in [-1,1]:line(-5,y+7,5,y+7+s*5,4)
				halo(0,29,9,25)
				rect(-2,23,5,12,26)
				rect(-1,24,3,10,31)
			5:
				for s in [-1,1]:
					poly([[2,11],[10,36],[11,19],[17,29],[10,9]],F+2,s)
					line(10*s,33,4*s,11,F+6)
					snow(s*7,9,6,1,s<0)
					icicle(s*8,77,2,roll(13,18))
				ridge(-3,37,7,21,F+2,F+5)
				for s in [-1,1]:
					line(0,58,s*6,48,F+6)
					line(s*6,48,0,37,F+6)
	save_piece()

func shingle(x:int,span:int,base:int,depth:int,up:int):
	var t=tile
	var straw=zone==1
	for j in range(-span,span+1):
		var u=absf(j/float(span))
		var y=base+roundi(up*pow(u,3.5))
		var n=roundi(depth*(1.-u*.484))
		rect(x+j,y-3,1,n+6,0)
		for k in n:
			var rib=posmod(roundi(j/(1.-.012*k)),6)
			var ink=t+1 if rib==1 else t
			if rib==0:ink=t+2
			if k%6==1:ink=t+1
			if k>n*.63:ink+=1
			if straw:
				ink=25 if (j%3==1 and k>5) or flip(.155) else 24
				if k<4:ink=22 if j%2 else 23
				if k>n*.78:ink=26 if j%4 else G+4
			dot(x+j,y+k,ink)
		if straw:
			rect(x+j,y-4,1,roll(1,6),23 if j%2 else 41)
		else:
			rect(x+j,y-2,1,2,1 if j%3 else trim)
			dot(x+j,y+n,trim)
			if j%4==0:dot(x+j,y,t+3)
		if zone==5:
			rect(x+j,y+n,1,3,F+6)
			if j%6==1:snow(x+j,y+n+3,4,1,flip())
			if j%11==2:icicle(x+j,y-1,roll(1,2),roll(5,15))
	for s in [-1,1]:
		var tip=x+s*span
		var top=base+up
		if straw:
			for k in range(4):line(tip-s*7,top+1+k,tip+s*8,top+11+k,22+k%3)
			for j in range(8):leaf(tip,top+8,s*roll(-9,11),roll(-6,11),.846,G+roll(1,3),G+6)
		else:
			poly([[0,0],[5,15],[-4,9],[-13,2],[-13,-5]],t,s,tip,top)
			line(tip-s*12,top+1,tip+s*5,top+15,t+3)
			line(tip-s*12,top-4,tip+s,top+1,trim)
			bar_top(tip-s*6,top+4)
		cord(tip-s*2,top-1,17,zone==2)

func gate_paint(x:int,y:int,lettered:bool):
	ridge(x-20,y,41,22,1,trim)
	ridge(x-18,y+2,37,18,14 if zone in [1,3] else 1,25)
	if lettered:
		var seal=[
			[".#.######","..#.....#","#.......#","#.#####.#","#.#...#.#","#.#...#.#","#.#####.#","#.......#","#.....##."],
			[".#######.","....#....","....#....","#########","....#....","...#.#...","..#...#..",".#.....#.","#.......#"],
			[".#.######","..#.....#","#.......#","#.......#","#.......#","#.......#","#.......#","#.......#","#.....##."]]
		for i in seal.size():
			for dy in 9:
				for dx in 9:
					if seal[i][dy][dx]=="#":dot(x-15+i*11+dx,y+15-dy,27 if dy<4 else 26)
	else:
		match zone:
			1:
				for s in [-1,1]:leaf(x,y+10,14*s,5*s,1.34,G+5,G+7,-1)
				line(x-4,y+4,x+3,y+16,26)
			2:
				poly([[-3,5],[-6,8],[-5,16],[5,16],[6,8],[3,5]],25,1.,x,y)
				rect(x-7,y+6,15,1,27)
				oval(x,y+5,1,1,28)
			3:
				for s in [-1,1]:
					leaf(x,y+6,s*11,7,1.34,L+4,L+7,1.)
					leaf(x,y+6,s*4,10,1.38,L+5,L+8,1.)
			4:
				for j in range(8):
					var a=j*PI*.25
					var pt=Vector2(cos(a),sin(a))
					line(x+pt.x*6,y+11+pt.y*6,x+pt.x*8,y+11+pt.y*8,27)
				halo(x,y+11,5,26)
			5:
				halo(x,y+11,7,F+6)
				line(x-12,y+11,x+12,y+11,27)
				oval(x,y+11,2,2,F+8)

func entrance(lettered:bool):
	start(SET[zone]+("_beam" if lettered else "_lintel"),252,158,142)
	for s in [-1,1]:
		var x=s*53
		for j in range(4):
			var r=9+j*4
			ridge(x-r,29+j*5,2*r+1,4,wood,trim)
			rect(x-r+2,30+j*5,4,1,26)
			rect(x+r-4,30+j*5,4,1,26)
		line(s*71,32,s*71,20,21)
		orb(s*71,17,7,zone==5)
		cord(s*71,10,10,zone==2 or zone==4)
	for y in [30,40,47]:ridge(-76,y,153,4,wood,trim)
	match zone:
		1:
			for s in [-1,1]:
				line(s*58,32,s*34,19,22)
				line(s*34,19,0,15,23)
				for j in range(4):cord(s*(8+10*j),16+2*j,9+j,false)
			shingle(0,97,52,22,7)
			ridge(-60,72,121,4,23,26)
			for x in range(-47,50,21):binding(x,73,4)
		2:
			shingle(0,103,52,24,12)
			shingle(0,63,73,16,12)
			ridge(-39,88,79,4,22,26)
			for s in [-1,1]:
				poly([[0,0],[11,7],[12,17],[6,13],[7,9]],24,s,38*s,89)
				for j in range(3):
					var x=s*(32+j*8)
					rect(x-2,13+j*2,5,19-j*2,30+j%2)
					binding(x,26,3)
					cord(x,16+j*2,11,true)
		3:
			for s in [-1,1]:
				line(0,17,45*s,29,24)
				for j in 4:
					var x=s*(7+j*11)
					poly([[0,0],[7,-9],[9,2]],L+3+j,1.,x,19+j*3)
					dot(x+6,19+j*3,28)
			shingle(0,98,53,19,14)
			ridge(-58,70,117,4,15,26)
			for s in [-1,1]:
				poly([[0,0],[47,0],[38,9],[8,22]],41,s,0,74)
				for j in range(6):line(0,75+j*3,(45-j*6)*s,75+j*3,25)
				cord(s*85,58,22,false)
			rect(-1,75,3,25,22)
			bar_top(0,100)
		4:
			shingle(0,91,51,24,15)
			shingle(0,54,74,19,14)
			tiny_roof(0,91,27)
			halo(0,111,9,26)
			line(0,103,0,126,26)
			for s in [-1,1]:
				for j in range(4):
					var x=s*(27+8*j)
					ridge(x-2,13,5,18,26,28)
					line(x,16,x,25,31)
					line(x-1,22,x+2,24,31)
					cord(x,14,10,false)
		5:
			shingle(0,102,53,22,17)
			ridge(-64,75,129,4,F+1,F+6)
			for s in [-1,1]:
				for i in range(6):
					var x=s*(9+9*i)
					icicle(x,31,roll(2,4),roll(8,23))
					poly([[-5,0],[0,29-3*i],[6,0]],F+3,s,x,79)
					line(x-s*4,79,x,108-3*i,F+7)
			halo(0,96,23,26)
			halo(0,96,18,F+6)
			oval(0,96,9,9,F+5)
			oval(-2,98,6,7,F+7)
			line(-27,96,27,96,26)
			line(0,73,0,123,26)
			snow(47,78,12,2)
			snow(-47,78,12,2,false)
	gate_paint(0,26,lettered)
	save_piece()

func lodge():
	start(SET[zone]+"_pavilion",190,201,182)
	oval(0,1,61,5,1)
	ridge(-58,0,117,8,3,6)
	ridge(-62,8,125,6,4,7)
	ridge(-55,14,111,5,wood,trim)
	for s in [-1,1]:
		var x=s*38
		if zone==1:
			for i in range(3):reed_post(x-4+4*i,18,62,2)
			for y in [21,27,67,73]:binding(x,y,8)
		else:
			ridge(x-6,18,13,59,wood,trim)
			rect(x-5,19,2,58,wood+1)
			for y in [20,28,64,71]:ridge(x-7,y,15,3,wood,26)
		line(58*s,67,58*s,82,22)
		orb(58*s,56,7,zone==5)
		cord(58*s,48,13,zone in [2,4])
		for j in 3:
			ridge(x-10-j*3,68+j*4,21+j*6,3,wood,trim)
		for y in [19,31]:ridge(mini(16*s,51*s),y,36,3,wood,trim)
		for j in 5:rect(s*(22+j*6),21,2,11,wood+1)
	ridge(-59,74,119,5,wood,trim)
	match zone:
		1:
			# Workshop with bamboo blinds and a small table for tea.
			for x in range(-30,31,2):
				var y=roll(48,56)
				rect(x,y,2,75-y,G+3 if x%4 else G+1)
			for x in [-26,26,-8,8]:line(x,51,x,74,25)
			for x in [-12,12]:ridge(x-2,19,5,13,22,25)
			ridge(-17,31,35,4,23,26)
			oval(-1,39,6,5,15)
			line(-6,39,-10,42,17)
			oval(-2,43,4,1,18)
			halo(5,40,4,18)
			for x in [-11,12]:ridge(x-2,35,5,3,6,10)
			shingle(0,76,81,31,7)
			ridge(-49,109,99,4,23,26)
			for x in [-33,-19,23,32]:binding(x,110,4)
		2:
			for s in [-1,1]:
				ridge(s*23-2,20,5,47,22,25)
				for j in 5:cord(s*(7+j*5),74,roll(14,37),true)
			shingle(0,75,81,24,16)
			shingle(0,53,104,18,12)
			ridge(-29,120,59,4,22,26)
			tiny_roof(0,124,18)
			bar_top(0,137)
		3:
			for i in range(-6,7):
				var y=roll(50,56)
				var x=5*i
				rect(x,y,5,75-y,17 if i%2 else 15)
				rect(x+1,y,3,1,26)
			for j in [-1,1]:
				line(24*j,45,36*j,23,23)
				oval(26*j,24,8,6,24)
				oval(26*j,27,7,3,26)
				oval(26*j,27,5,2,22)
				halo(29*j,27,6,25)
				leaf(41*j,7,22*j,32,2.35,24,26)
			shingle(0,72,81,24,12)
			for x in range(-38,39):
				var top=roundi(27.*sqrt(maxf(.0,1.-x*x/1444.)))
				rect(x,101,1,top,24 if x%6 else 25)
				dot(x,101+top,26)
			for y in range(104,127,6):
				var span=roundi(38.*sqrt(1.-pow((y-101.)/27.,2.)))
				rect(-span,y,2*span+1,1,23)
			bar_top(0,130)
		4:
			for s in [-1,1]:
				ridge(21*s-2,20,5,54,2,5)
				brazier(s*20,36,10)
				cord(14*s,72,19,true)
			halo(0,58,12,25)
			halo(0,58,8,26)
			rect(-2,49,5,16,24)
			shingle(0,74,80,21,12)
			shingle(0,51,101,19,11)
			shingle(0,35,121,16,10)
			ridge(-8,137,17,4,3,25)
			for i in range(5):
				oval(0,142+i*4,6-i,2,25)
				rect(-3,143+i*4,4,1,27)
			line(0,159,0,167,26)
		5:
			halo(0,45,24,26)
			halo(0,45,17,F+6)
			halo(0,45,11,F+4)
			oval(0,45,6,7,F+5)
			oval(-2,47,3,4,F+7)
			for s in [-1,1]:
				line(0,45,27*s,45,26)
				line(0,45,0,45+27*s,26)
				icicle(27*s,74,2,17)
			shingle(0,78,81,24,17)
			for i in range(-3,4):
				var x=i*11
				var ht=53-abs(i)*13
				poly([[-7,0],[0,ht],[6,0]],F+2,1.,x,104)
				line(x-6,105,x,104+ht,F+6)
				line(x-2,108,x,100+ht,F+5)
				snow(x,105,8,2,flip())
			halo(0,126,17,25)
			line(-24,126,24,126,26)
			for x in [-51,-31,34,56]:snow(x,13,8,2)
	save_piece()
