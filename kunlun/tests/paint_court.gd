extends SceneTree
## Original cut-paper paintings for the 28 insights. paint_boons.gd shares this ink work.
## godot --headless --path kunlun --script res://tests/paint_court.gd
## Use -- proof to draw only the inspection sheets outside the shipping tree.
const SIDE=128
const OUT="res://assets/court/"
const PALETTE={
	"N":["101b25","142b39","1f4052","345c6d","527c89","7b9fa4","acc7c4","dae4d7"],
	"T":["10292f","113c41","16575b","197876","2a9890","52b4a1","92d2b7","d9eed3"],
	"I":["172b42","1d415d","255e7e","377e9b","54a0b7","83c2cc","bbdfd8","f2f3d9"],
	"G":["332328","5d3929","8d522e","b97639","d8984a","ecb960","ffdd8c","fff2bc"],
	"R":["381d29","5c2530","85282b","ae3525","ce4828","ea6840","f49057","ffbe7a"],
	"W":["2a2d34","565150","867261","ae9270","cbb690","ddcea9","ede3c3","fff6d7"],
	"V":["162d30","264438","416344","66864c","8fa95b","b8c577","dfdc96","fff2be"],
	"P":["241f34","352948","493957","695075","876c8a","b0949f","d5bcc4","f6e2d5"]}
const INSIGHTS=["分光","叠浪","拂云袖","听风诀","破军","吞星","金缕衣","生息","凌波","万里游","破阵歌","踏云","逐风","饮魄","藏锋","断流","挽澜","踏雪","纸人","背水","折梅","长虹","悬灯","飞霜","横江","不屈","绕指","留影"]
const BOONS=["借剑","归元","金身","返照","惊蛰","涅槃","飞白","寒魄","流霞","御风","神行","天衡","照夜","守心","追魂"]
const PAPER=Color("eee7d1")
const PAD=48
var palette={}
var layer:Image
var pose=Transform2D.IDENTITY
var poses=[]
var proof=false
var roll=RandomNumberGenerator.new()
var label=""
var output=""

func _initialize():
	for family in PALETTE:
		for i in 8:palette[family+str(i)]=Color(PALETTE[family][i])
	output=ProjectSettings.globalize_path("res://../review/")
	DirAccess.make_dir_recursive_absolute(output)
	proof="proof" in OS.get_cmdline_user_args()
	if not proof:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var art=[split_light,breakers,cloud_sleeve,whistle,army,swallow_stars,brocade,
		sprout_shell,skim_water,mountain_scroll,red_drum,cloud_boot,wind_arc,soul_cup,
		counter_sheath,counter_breakwater,counter_plume,counter_snow,counter_paper,counter_last_stand,counter_plum,
		tail_rainbow,tail_lantern,tail_hoarfrost,tail_sweep,tail_roots,tail_threads,tail_afterimage]
	paint("insights",INSIGHTS,art,7)
	quit()

func paint(key:String,items:Array,art:Array,cols:int):
	var rows=ceili(float(art.size())/cols)
	var atlas=Image.create(cols*SIDE,rows*SIDE,false,Image.FORMAT_RGBA8)
	var stamps={}
	for id in art.size():
		label=items[id]
		roll.seed=70893+id
		pose=Transform2D.IDENTITY
		layer=Image.create(SIDE+PAD*2,SIDE+PAD*2,false,Image.FORMAT_RGBA8)
		art[id].call()
		assert(poses.is_empty())
		var picture=finish()
		var mark=hash(picture.get_data())
		assert(not stamps.has(mark))
		stamps[mark]=label
		atlas.blit_rect(picture,Rect2i(0,0,SIDE,SIDE),Vector2i(id%cols,floori(float(id)/cols))*SIDE)
	if not proof:
		assert(art.size()==items.size())
		var result=atlas.save_png(OUT+key+".png")
		assert(result==OK)
	var board=Image.create(cols*SIDE,rows*SIDE,false,Image.FORMAT_RGBA8)
	board.fill(PAPER)
	board.blend_rect(atlas,Rect2i(Vector2i.ZERO,atlas.get_size()),Vector2i.ZERO)
	board.save_png(output+key+"-paper.png")
	board.resize(board.get_width()*2,board.get_height()*2,Image.INTERPOLATE_NEAREST)
	board.save_png(output+key+"-study.png")
	print(key," ",art.size()," pieces, ",atlas.get_size()," ",stamps.values())

func finish()->Image:
	var cut=layer.get_used_rect()
	assert(cut.position.x>1 and cut.position.y>1 and cut.end.x<layer.get_width()-1 and cut.end.y<layer.get_height()-1,label)
	var im=layer.get_region(cut)
	var big=maxi(cut.size.x,cut.size.y)
	if big>119:im.resize(roundi(cut.size.x*118./big),roundi(cut.size.y*118./big),Image.INTERPOLATE_NEAREST)
	var cell=Image.create(SIDE,SIDE,false,Image.FORMAT_RGBA8)
	var offset=Vector2i((Vector2.ONE*SIDE-Vector2(im.get_size()))*.5)
	cell.blit_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),offset)
	# Edges receive a thin dry ink line. Broken golden flecks sit inside
	# the shaded silhouettes, never as a frame or a painted backdrop.
	var src=cell.duplicate()
	var total=0
	for y in range(1,SIDE-1):
		for x in range(1,SIDE-1):
			var c=src.get_pixel(x,y)
			if c.a<.5:
				if src.get_pixel(x,y-1).a>.8 or src.get_pixel(x-1,y).a>.8:
					cell.set_pixel(x,y,Color("142533ba"))
				continue
			total+=1
			var value=roll.randf()
			if value>.763:
				var level=roll.randf_range(-.098,.112)*(.2+.916*c.g)
				cell.set_pixel(x,y,Color(c.r+level,c.g+level*.915,c.b+level*.781))
			if value<.029 and c.g>.267 and c.r>c.b+.07:
				cell.set_pixel(x,y,c.lerp(palette.G7,.34))
	assert(Rect2i(2,2,124,124).encloses(cell.get_used_rect()))
	if total<2050 or big>122:print("Inspect ",label," ",cut.size," ink ",total)
	return cell

# Shape notation uses x/y pixel pairs. Q and C introduce quadratic and
# cubic brush curves. Coordinates are transformed before rasterization.
func save(x:float,y:float,angle:float=0.,scale_x:float=1.,scale_y:float=1.):
	poses.append(pose)
	pose=pose*Transform2D(deg_to_rad(angle),Vector2(scale_x,scale_y),.0,Vector2(x,y))
func restore():pose=poses.pop_back()

func path(s:String)->PackedVector2Array:
	var a=s.split(" ",false)
	var n=0
	var result=PackedVector2Array()
	while n<a.size():
		var cmd=a[n]
		if cmd=="L":
			n+=1
			continue
		if cmd in ["Q","C"]:
			var p=result[-1]
			var b=pose*Vector2(float(a[n+1]),float(a[n+2]))
			var c=pose*Vector2(float(a[n+3]),float(a[n+4]))
			var q=c if cmd=="Q" else pose*Vector2(float(a[n+5]),float(a[n+6]))
			var count=clampi(ceili((b.distance_to(p)+b.distance_to(c)+q.distance_to(c))*.42),4,48)
			for j in range(1,count+1):
				var u=float(j)/count
				if cmd=="Q":result.append(p.lerp(b,u).lerp(b.lerp(c,u),u))
				else:result.append(p.bezier_interpolate(b,c,q,u))
			n+=5 if cmd=="Q" else 7
		else:
			result.append(pose*Vector2(float(a[n]),float(a[n+1])))
			n+=2
	return result

func pixel(p:Vector2,tone:Color,r:float=.5):
	var x=PAD+roundi(p.x)
	var y=PAD+roundi(p.y)
	if r<=.748:
		layer.set_pixel(x,y,tone)
		return
	for j in range(-floori(r),floori(r)+1):
		var span=floori(sqrt(maxf(.0,r*r-j*j)))
		layer.fill_rect(Rect2i(x-span,y+j,span*2+1,1),tone)

func brush(points:PackedVector2Array,tint:String,width:float=1.,tip:float=-1.):
	var c=palette[tint]
	var end=width if tip<0. else tip
	var scale_v=pose.x.length()
	for j in range(1,points.size()):
		var p=points[j-1]
		var q=points[j]
		var steps=maxi(1,ceili(maxf(absf(p.x-q.x),absf(p.y-q.y))))
		for k in range(steps+1):
			var u=float(k)/steps
			var t=(j-1.+u)/(points.size()-1.)
			pixel(p.lerp(q,u),c,lerpf(width,end,t)*.5*scale_v)

func fill(points:PackedVector2Array,tint:String,edge:String="",width:float=1.):
	var low=512.
	var high=-512.
	for p in points:
		low=minf(low,p.y)
		high=maxf(high,p.y)
	var dye=palette[tint]
	for y in range(floori(low),ceili(high)+1):
		var cuts=[]
		var z=y+.271
		for i in points.size():
			var p=points[i-1]
			var q=points[i]
			if (p.y<z)!=(q.y<z):
				cuts.append(roundi(lerpf(p.x,q.x,(z-p.y)/(q.y-p.y))))
		cuts.sort()
		for i in range(0,cuts.size()-1,2):
			layer.fill_rect(Rect2i(cuts[i]+PAD,y+PAD,cuts[i+1]-cuts[i]+1,1),dye)
	if edge!="":
		points.append(points[0])
		brush(points,edge,width)

func shape(s:String,tint:String,edge:String="",width:float=1.):fill(path(s),tint,edge,width)
func line(s:String,tint:String,width:float=1.,tip:float=-1.):brush(path(s),tint,width,tip)
func streak(s:String,width:float,ink:String,mid:String,shine:String):
	var pts=path(s)
	brush(pts,ink,width,1.)
	brush(pts,mid,width*.788,.0)
	brush(pts,shine,width*.313,.0)
func oval(x:float,y:float,a:float,b:float,tint:String,edge:String="",width:float=1.):
	var pts=PackedVector2Array()
	for i in 48:pts.append(pose*(Vector2(x,y)+Vector2(a,b)*Vector2.from_angle(i*TAU/48.)))
	fill(pts,tint,edge,width)
func bead(x:float,y:float,r:float,group:String="T"):
	oval(x,y,r+1.3,r+1.3,"G4","G0")
	oval(x,y,r,r,group+"1")
	oval(x,y+.25,r*.862,r*.776,group+"3")
	oval(x+r*.18,y+r*.37,r*.571,r*.322,group+"5")
	oval(x-r*.29,y-r*.291,maxf(.5,r*.259),maxf(.5,r*.218),"G7")
func sparkle(x:float,y:float,s:float):
	save(x,y,.0,s,s)
	shape("0 -9 2 -2 7 0 2 2 0 9 -2 2 -7 0 -2 -2","G4","G2")
	shape("0 -6 1 -1 5 0 1 1 0 6 -1 1 -4 0 -1 -1","G7")
	restore()
func cord(x:float,y:float,angle:float,s:float,group:String="R"):
	save(x,y,angle,s,s)
	shape("-3 3 Q -3 14 -11 21 C -16 29 -9 34 -15 42 Q -7 37 -6 29 Q -2 35 -6 39 Q 2 38 2 27 C 10 14 3 10 3 3",group+"2",group+"0")
	shape("-1 6 C -2 22 -14 21 -11 34 Q -8 26 -3 25 Q 4 20 1 7",group+"4")
	line("0 7 Q -1 18 -6 22 Q -11 26 -11 30",group+"6")
	line("2 12 C 5 25 -6 22 -3 34",group+"5")
	oval(0,3,4,4,"G3","G0")
	line("-3 2 Q 0 4 3 1","G6")
	bead(0,-1,2.4,group)
	restore()

func split_light():
	# Twin prismatic leaves separate from a common gilded clasp.
	streak("28 95 C 6 82 24 48 51 32",4.3,"T1","T4","T6")
	streak("29 99 C 43 113 79 104 91 73",4.1,"T1","T3","T6")
	cord(24,99,28,.62)
	for j in 2:
		save(29+j*5,92+j*5,20.+j*43.,1.,1.)
		shape("-8 -13 -7 -63 -1 -89 6 -64 8 -21 0 -11","N2","N0",2.)
		shape("-7 -21 -5 -64 -1 -87 0 -26 -3 -20","I5")
		shape("0 -27 -1 -87 4 -64 6 -19","I2")
		shape("-3 -35 -1 -86 0 -52","I7")
		shape("1 -63 4 -47 6 -23 2 -31","T4")
		line("3 -45 4 -25","I6")
		shape("-11 -26 -6 -21 -2 -29 2 -20 10 -25 6 -14 -1 -10 -7 -16","G3","G0")
		line("-9 -24 -5 -19 -2 -26 1 -19 8 -23","G6")
		bead(-1,-17,3.3,"T")
		restore()
	shape("17 93 31 73 46 84 35 102 22 104","N2","N0",2.)
	shape("19 91 32 76 41 84 29 101 21 101","G4","G1")
	bead(30,89,6.2,"R")
	sparkle(78,27,1.06)
	sparkle(94,39,.434)
	sparkle(32,29,.52)

func breakers():
	shape("5 94 C 23 96 14 48 48 25 C 77 5 114 27 115 54 C 109 50 100 45 104 61 Q 92 56 98 46 C 81 38 65 54 76 68 Q 88 81 113 70 Q 107 85 96 88 Q 112 93 122 88 C 102 108 65 107 48 98 Q 28 108 5 94","N2","N0")
	shape("10 94 C 35 81 26 34 69 24 C 94 17 108 35 114 49 Q 88 31 71 43 C 52 58 57 91 99 94 C 56 100 50 75 45 69 C 47 82 24 96 10 94","T3")
	shape("22 86 Q 48 19 79 26 Q 61 32 56 46 Q 44 46 38 62 Q 30 82 22 86","T5")
	shape("51 32 C 75 7 117 24 115 54 L 107 44 Q 109 54 103 55 Q 103 40 89 40 Q 94 45 91 50 Q 84 38 74 46 Q 79 39 81 38 Q 64 35 54 49 Q 58 40 61 37 L 45 43","I6","N2")
	shape("54 32 Q 86 9 108 38 Q 89 22 66 34 L 73 26","W7")
	line("33 74 C 40 45 67 32 61 56","I7",2.1,1.)
	line("52 53 C 43 80 85 106 117 90","I4",2.3,1.)
	line("40 65 Q 40 93 87 99","T6",2.2,.5)
	shape("15 98 C 36 97 53 75 50 59 C 58 63 58 73 55 81 Q 72 62 94 73 Q 80 74 72 87 Q 77 84 87 88 C 77 91 72 106 53 107 Q 64 101 65 97 Q 33 113 15 98","T4","N0")
	shape("24 100 Q 52 96 54 71 Q 59 81 52 88 C 62 84 75 68 89 74 Q 77 75 69 88 Q 74 86 81 88 Q 65 91 61 98 Q 66 89 50 98 Q 38 104 24 100","I6")
	shape("12 92 Q 2 85 11 75 Q 9 83 17 83 Q 15 75 24 73 Q 19 87 31 87 Q 28 98 12 92","I6","N2")
	for a in [[16,63,2],[34,46,3],[27,51,1],[89,51,2],[97,61,2],[117,64,1],[49,19,2],[108,28,3]]:
		oval(a[0],a[1],a[2],a[2]+1,"I6","N3")
	streak("42 95 Q 75 116 106 101",2.6,"G2","G5","G7")
	sparkle(81,23,.823)

func cloud_sleeve():
	# A turned wrist and a wide, folded sleeve with gold piping.
	streak("43 34 C 67 0 117 17 108 44",5.4,"T1","T4","T6")
	shape("8 37 Q 26 22 36 28 Q 50 34 51 51 C 53 80 95 92 117 69 Q 116 88 95 97 Q 109 104 121 100 C 78 129 54 90 32 105 C 17 112 5 94 10 76 Q 17 63 8 37","N2","N0",2.)
	shape("11 42 Q 34 59 43 70 C 72 111 86 94 116 76 Q 103 97 73 100 Q 86 106 107 105 C 62 114 64 84 32 102 Q 14 108 12 86","T3")
	shape("14 54 Q 21 89 42 89 L 23 89 Q 40 94 55 89 Q 22 107 15 96","T5")
	shape("10 38 C 23 26 49 19 51 44 C 57 63 77 64 89 50 Q 78 75 57 73 C 46 72 47 87 58 89 Q 44 88 32 77 Q 13 62 10 38","W6","N1")
	shape("11 40 Q 29 29 37 34 L 25 34 Q 47 32 52 53 Q 41 44 26 44 Q 47 57 51 72 Q 38 53 21 52","W7")
	shape("17 50 Q 37 64 39 74 L 48 82 Q 45 68 63 70 Q 78 70 83 62 C 48 79 43 52 17 50","W4")
	line("12 43 Q 31 38 41 48","G4",2.4,.8)
	shape("36 22 C 66 13 64 58 86 57 Q 74 64 68 66 Q 57 69 45 58 C 46 42 29 44 36 22","T2","N0",2.)
	shape("38 27 Q 52 14 61 40 Q 58 46 48 50","T5")
	shape("44 31 Q 50 21 66 36 L 82 22 Q 90 18 106 21 L 115 20 Q 119 24 102 28 L 95 30 L 110 33 Q 112 37 104 37 L 100 40 Q 95 41 90 43 L 74 41 Q 64 43 61 54 L 48 51","W5","G1")
	shape("48 32 Q 57 25 66 36 L 83 23 94 22 114 21 96 26 87 29 99 34 82 32 73 35 61 42","W7")
	line("96 30 L 87 29 81 33","G2")
	line("103 37 91 34 87 36","G3")
	shape("42 30 Q 55 19 62 30 L 72 43 Q 59 47 57 61 L 45 55","R2","N0")
	shape("43 30 Q 53 21 61 30 L 65 36 Q 56 32 49 48","R5")
	line("43 31 Q 55 20 62 30 71 43 Q 59 47 57 61","G5",2.)
	bead(56,38,4.5)
	line("15 71 Q 29 96 53 92 Q 79 109 103 94","G5",2.1,1.)
	streak("14 75 C 36 120 57 66 91 85 Q 109 91 113 78",4.7,"N2","I5","I7")
	streak("108 55 C 98 67 72 62 90 48 Q 103 43 102 52 Q 100 57 97 52",3.1,"T2","T5","T6")

func whistle():
	streak("16 42 C 28 9 62 23 53 37 Q 41 51 32 38 Q 31 32 39 33",5.2,"N3","T5","T6")
	streak("22 63 C 26 36 82 56 81 23",3.3,"T2","T4","T6")
	save(61,62,43.)
	shape("-7 -56 6 -56 8 53 Q 2 59 -8 54","T2","N0",2.)
	shape("-6 -55 1 -56 1 55 -6 54","T4")
	shape("-4 -53 -2 -54 -1 49 -4 52","T6")
	line("5 -32 6 42","T3")
	for y in [-55,-48,-30,18,42,50]:
		shape("-8 0 8 0 8 5 -8 5","G3","G0") if false else set_band(y)
	for y in [-40,-21,-12,-3,6,30]:
		oval(-1,y+1,2.8,2.8,"T6")
		oval(-1,y,2.4,2.35,"N0")
	oval(0,-56,8,3.8,"G5","G0")
	oval(0,-56,5.4,2.4,"N1")
	restore()
	line("81 43 Q 98 53 85 74","R1",4.)
	line("81 43 Q 98 53 85 74","R5",1.)
	cord(85,72,-16,1.)
	streak("46 110 C 63 83 129 85 112 54 Q 105 39 96 50 Q 92 59 104 57",4.3,"T1","T4","T6")
	line("49 101 Q 58 91 76 89","G4")
	sparkle(65,34,.63)
	sparkle(105,93,.48)

func set_band(y:float):
	save(0,y)
	shape("-8 0 8 0 8 5 -8 5","G3","G0")
	line("-7 1 5 1","G6")
	line("-4 1 -4 4","G7")
	line("5 2 5 4","G2")
	restore()

func army():
	# A pennant shreds in the wind above a bronze spear.
	shape("34 72 Q 53 81 91 72 Q 104 69 119 75 Q 106 76 99 82 Q 84 91 53 86 32 78","R2","R0")
	shape("46 35 C 80 10 107 44 119 13 Q 118 35 104 41 L 113 39 Q 99 63 88 60 L 99 63 Q 71 82 31 62","R3","N0",2.)
	shape("49 36 C 81 13 104 45 117 20 Q 104 38 82 34 Q 68 33 63 53 L 39 57","R5")
	shape("40 54 Q 60 60 77 49 C 80 36 93 49 110 35 Q 92 57 72 53 L 74 60 88 63 Q 50 74 39 62","R1")
	shape("67 28 Q 87 26 93 37 L 88 52 104 51 Q 87 60 75 58 L 62 49","R3")
	line("48 38 C 78 15 98 49 114 26","G5",2.)
	line("38 60 Q 58 74 87 64","G4",1.)
	shape("44 37 53 42 62 34 63 42 78 39 67 47 69 55 58 50 49 59 51 47","G5","G1")
	shape("55 41 61 40 59 48 55 51","G7")
	streak("111 20 Q 96 80 62 92",4.7,"N1","N3","I6")
	save(39,63,25.)
	shape("-3 -37 3 -37 4 58 -3 58","G2","N0",2.)
	line("-1 -35 0 55","G5",2.)
	shape("0 -64 9 -39 3 -32 -5 -33 -8 -39","N2","N0")
	shape("0 -62 -1 -36 -7 -39","I6")
	shape("0 -62 6 -39 1 -37","I3")
	line("0 -55 0 -37","I7")
	for y in [-34,-28,-4,48]:set_band(y)
	restore()
	shape("53 35 C 41 30 32 14 12 18 Q 23 21 25 31 Q 15 30 11 37 L 36 37 Q 46 44 53 35","R4","R0")
	line("51 35 Q 38 31 22 22","R6",2.,.5)
	bead(51,36,4.)
	streak("21 94 Q 65 105 92 95",4.1,"G2","G4","G7")
	sparkle(101,67,.742)

func swallow_stars():
	shape("40 44 C 14 48 12 79 29 95 Q 42 109 45 101 L 90 104 C 112 88 114 59 88 45","P2","N0",2.)
	shape("25 65 Q 45 89 94 62 Q 86 105 53 103 Q 22 100 25 65","P3")
	shape("22 64 Q 40 83 76 73 Q 40 98 22 64","P4")
	shape("32 97 Q 65 113 95 97 L 99 107 Q 64 119 29 106","G3","G0",2.)
	line("33 98 Q 65 112 94 98","G6",2.)
	oval(64,57,49,19,"G4","G0",2.)
	oval(64,55,44,16,"N1","G7",1.)
	oval(64,55,38,13,"P1")
	shape("30 53 C 34 36 56 25 64 15 Q 58 32 78 33 Q 103 41 84 57 Q 64 70 41 61 Q 23 58 45 49","P2")
	streak("66 62 C 114 48 49 38 62 19 Q 72 4 82 19",6.1,"P2","P4","P6")
	streak("46 59 C 18 44 57 26 68 43 Q 79 58 61 57",4.3,"I2","T4","T6")
	streak("25 58 C 30 63 94 76 101 34",3.1,"G2","G5","G7")
	shape("18 65 Q 64 85 111 64 Q 107 77 90 80 77 90 65 84 51 91 39 80 Q 25 78 18 65","G3","G0")
	line("21 67 Q 65 86 108 66","G6",2.2)
	line("34 77 50 87 64 81 76 87 95 77","G5")
	bead(64,82,7.3,"P")
	for a in [[32,28,.72],[81,22,1.23],[46,53,.674],[86,51,.565],[65,39,.418],[98,11,.378]]:
		sparkle(a[0],a[1],a[2])
	for i in 15:
		pixel(Vector2(roll.randi_range(32,96),roll.randi_range(15,61)),palette.G6)

func brocade():
	# Overlapping lapels lead to an enamel clasp and quilted skirt.
	shape("43 20 Q 63 6 85 20 L 103 30 Q 97 55 90 71 L 103 102 Q 75 121 31 105 L 37 69 23 30","G2","N0",2.)
	shape("43 20 Q 64 9 84 20 L 68 58","N2","N0")
	for side in [-1.,1.]:
		save(64,0,.0,side,1.)
		shape("25 26 Q 42 20 57 43 Q 46 42 34 63 L 20 52","N2","N0",2.)
		shape("30 24 Q 49 25 57 43 Q 46 36 25 47","G4","G1")
		shape("26 34 Q 31 27 40 28 L 53 40 Q 35 34 26 43","G5")
		line("27 31 Q 38 24 52 37","G7",2.)
		line("28 48 Q 41 40 48 45","G5")
		line("28 54 Q 41 46 46 50","G4")
		shape("17 19 Q 26 21 33 29 L 23 71 35 106 Q 20 115 2 111 L 0 60","G3","G0")
		shape("19 23 Q 30 24 30 32 L 16 68 27 90 25 105 13 109 6 77","G5")
		shape("17 32 L 22 44 12 52 12 66 21 66 17 82 26 103 L 11 108 4 84 6 58","G4")
		line("24 22 Q 26 45 10 63","W7",2.)
		for y in [77,87,97]:
			line("8 "+str(y)+" 16 "+str(y+5)+" 24 "+str(y-1),"G2")
			line("8 "+str(y-1)+" 16 "+str(y+4)+" 24 "+str(y-2),"G6")
		restore()
	shape("41 22 49 15 Q 62 28 82 59 71 67 Q 55 37 41 22","N2","G1")
	shape("84 15 92 23 Q 66 53 59 73 L 47 65 Q 56 47 84 15","T2","G0")
	line("42 23 68 60","G7",2.)
	line("84 17 Q 53 51 48 65","G7",2.)
	line("87 22 Q 60 57 57 67","T5",2.)
	shape("37 61 Q 63 69 91 61 L 91 71 Q 63 79 37 71","R2","N0")
	line("37 63 Q 65 71 90 63","R5",2.)
	bead(62,69,7.)
	cord(63,76,-9,.818,"R")
	sparkle(33,27,.81)

func sprout_shell():
	# New leaves push through a split seed shell, with a single bead of dew.
	oval(61,110,39,6,"N1")
	streak("24 100 Q 7 76 21 63 Q 18 81 34 88",3.5,"V3","V5","V7")
	streak("91 102 Q 130 91 113 59",3.8,"V3","V5","V7")
	shape("56 100 C 70 62 40 54 60 32 Q 52 58 66 71 Q 74 87 65 105","V4","V0",2.)
	shape("60 68 Q 53 41 12 42 Q 23 86 60 68","V3","V0",2.)
	shape("58 68 Q 49 45 17 45 Q 33 50 38 60 Q 43 60 58 68","V6")
	shape("58 68 Q 33 69 16 46 Q 21 68 41 72","V4")
	line("15 45 Q 31 57 58 68","V1",1.2)
	line("25 58 Q 42 72 50 69","V5")
	shape("62 60 C 58 20 96 30 108 10 Q 114 65 62 60","V3","V0",2.)
	shape("62 58 Q 77 32 108 15 Q 103 50 62 58","V4")
	shape("63 52 Q 78 30 105 17 Q 95 31 80 37","V6")
	shape("93 33 L 104 21 97 42 88 50 92 41 75 51","V5")
	line("62 60 Q 67 52 79 44 L 93 34 106 15","V1",2.,1.)
	line("80 44 L 83 33","V1")
	line("87 39 L 96 39","V1")
	shape("56 22 Q 57 15 50 5 Q 24 32 43 35 Q 58 39 56 22","T3","N0",2.)
	shape("41 23 L 49 9 53 22 48 19","I6")
	shape("39 28 Q 44 38 54 26 Q 45 31 39 28","T5")
	oval(42,24,3,4,"I7")
	shape("20 88 Q 26 82 37 81 L 51 85 57 92 70 88 83 76 99 79 106 92 Q 97 117 65 117 Q 30 118 20 88","G1","N0",2.)
	shape("20 88 L 38 83 47 86 50 94 59 102 70 114 Q 29 117 20 88","G3")
	shape("29 91 L 44 85 49 92 40 92 48 106 36 101","G5")
	shape("72 95 L 86 80 98 81 87 101 69 112 77 106","G4")
	line("21 88 L 34 92 46 90 51 96 59 98","G6",2.)
	line("85 80 L 73 91 70 98 65 104","G6",2.)
	line("68 102 L 84 93 93 85","G1")
	sparkle(90,67,.86)
	sparkle(21,25,.58)

func skim_water():
	# A swallow touches down for one beat. The forked tail and ripple meet.
	oval(68,105,49,10,"T5","N1")
	oval(68,104,44,8,"I7","T3")
	oval(70,104,31,5,"T2")
	oval(68,104,21,3,"T5")
	streak("32 92 C 29 97 0 95 19 84",3.2,"T2","T5","T7")
	streak("83 100 Q 108 71 99 91",3.2,"T2","T5","T7")
	shape("9 35 Q 35 73 69 64 Q 77 81 64 88 Q 43 84 27 90 Q 38 80 50 76 Q 23 74 9 35","N1","N0",2.)
	shape("15 46 Q 38 70 60 68 L 51 74 Q 35 71 15 46","I4")
	line("19 52 Q 30 65 52 69","I6")
	shape("70 65 C 79 42 94 33 119 27 Q 112 42 103 46 L 110 44 98 56 104 54 Q 99 66 83 71","N2","N0",2.)
	shape("77 60 Q 94 38 114 32 L 99 47 88 52 90 59","I5")
	line("93 53 L 105 46","I4",2.)
	shape("52 75 Q 42 53 9 7 Q 47 13 62 31 L 59 26 73 42 75 49 79 45 83 63 Q 101 54 104 67 L 118 69 102 74 Q 95 92 67 87","N1","N0",2.)
	shape("14 10 Q 51 18 61 43 L 50 34 56 51 40 36 44 43","I4")
	shape("28 25 Q 61 38 68 65 L 65 70 48 55 57 56 38 37","I3")
	line("17 12 Q 49 25 60 41","I6",2.)
	line("35 27 L 49 38","N0",1.8)
	shape("101 73 Q 86 83 80 72 Q 68 77 53 76 Q 73 100 101 73","I7","N0")
	shape("83 71 L 104 68 Q 100 84 83 79","R4","R1")
	shape("104 67 120 69 104 72","G5","N0")
	oval(97,65,2.2,1.4,"G7")
	line("69 85 L 63 97 73 100","G1",2.5)
	streak("61 104 Q 50 100 45 90",3.,"I3","I6","I7")
	line("56 100 L 68 104 77 99","I7",2.)
	sparkle(28,76,.67)

func mountain_scroll():
	# A path runs through a pair of drawn peaks to a seal, on rolled silk.
	save(61,59,-12.,1.,1.)
	shape("-49 -35 L 51 -34 46 33 -49 35","W4","G1",2.2)
	shape("-46 -30 L 45 -31 43 26 -46 30","W6","G3")
	shape("-43 -28 L 42 -30 40 23 -40 27","W7")
	oval(15,-16,9,9,"R5","R3")
	shape("-40 15 L -13 -25 -2 -8 5 -17 28 10 40 14 41 22 -40 25","I5")
	shape("-36 16 L -13 -25 -16 -3 -7 -9 -11 4 0 12","N3")
	shape("-14 -22 L -23 -5 -13 -14 -6 -4","I7")
	shape("0 17 L 15 -2 23 4 33 -13 42 0 42 21","T3")
	shape("30 -7 L 26 4 38 6","I6")
	shape("-26 26 L -7 4 2 8 12 2 25 21","N2")
	shape("-39 26 Q -24 4 -9 14 L 0 21 26 10 40 16 41 24","V3")
	var route="-26 23 Q -16 12 -8 18 Q 9 27 13 17 Q 17 10 29 11"
	line(route,"G1",3.7)
	line(route,"G6",2.)
	bead(-26,23,3.8,"T")
	bead(29,11,5.1,"R")
	line("-3 -23 8 -26 2 -24 11 -22 6 -20","T3")
	for side in [-1.,1.]:
		save(side*47.,0.,0.,side,1.)
		shape("-4 -53 4 -53 4 50 -4 50","G2","N0",2.)
		shape("-8 -39 Q 0 -44 8 -39 L 8 38 Q 0 43 -8 37","R2","N0",2.)
		shape("-6 -36 Q 1 -40 5 -37 L 5 35 Q 0 39 -6 35","R4")
		line("-4 -34 -4 34","R6",2.)
		for y in [-39,36]:
			oval(0,y,8,3.5,"G3","G1")
			line("-7 %d Q -1 %d 6 %d"%[y,y+3,y],"G6")
		restore()
	restore()
	cord(30,111,-35,.456)
	sparkle(95,14,.68)

func red_drum():
	oval(64,77,49,41,"N2","N0",2.)
	shape("16 60 L 114 64 112 89 Q 67 142 17 92","R2","N0",2.)
	shape("25 71 L 93 76 96 102 Q 63 125 22 96","R4")
	shape("35 69 L 51 77 51 110 38 107","R5")
	oval(65,60,49,36,"G3","G0",2.)
	oval(65,59,44,30,"W5","R1",1.9)
	oval(65,57,41,27,"W6")
	oval(65,55,19,13,"R2","R1",1.8)
	oval(65,53,14,10,"R4","G4")
	for j in 11:
		var pt=Vector2(65,60)+Vector2(45.5,32.5)*Vector2.from_angle(j*TAU/11.+.08)
		oval(pt.x,pt.y,2.6,2.3,"G6","N0")
	line("18 89 Q 67 137 111 88","G1",4.2)
	line("20 90 Q 66 133 111 90","G6",2.)
	bead(66,101,5.2)
	for side in [-1.,1.]:
		save(64.+6*side,54.+5*side,36.*side,.893,1.)
		shape("-3 -63 3 -63 4 -15 -4 -15","G2","N0",1.8)
		line("-2 -61 -2 -18","G5",2.)
		oval(0,-12,8,12,"R3","R0",2.)
		shape("-5 -20 Q 0 -23 4 -20 L -2 -4 Q -9 -7 -5 -20","R5")
		line("-6 -16 Q -4 -21 1 -20","G6",2.)
		for i in 3:line("-4 %d L 4 %d"%[-32-i*7,-36-i*7],"G6",1.8)
		restore()
	streak("20 60 Q 10 50 9 38",3.2,"G2","G5","G7")
	streak("112 73 Q 123 62 121 49",4.,"G2","G5","G7")
	sparkle(66,38,1.22)
	sparkle(50,51,.61)

func cloud_boot():
	# Loose silk brushes the heel while the toe clears a curling cloud.
	shape("13 69 C 2 68 13 47 24 61 Q 28 66 33 62 C 14 53 39 33 48 59 Q 42 82 13 69","I4","N0",2.)
	shape("16 62 Q 14 69 22 68 C 41 75 51 53 37 51 Q 47 59 32 64","I7")
	shape("53 85 Q 15 93 14 110 Q 6 86 35 84 Q 21 76 42 70 Q 52 68 53 85","I6","N0",2.)
	streak("88 90 Q 103 106 28 117",4.7,"I2","I5","I7")
	streak("70 89 Q 53 102 18 108",3.4,"I3","I5","I7")
	shape("39 6 L 89 24 68 65 Q 76 81 96 65 Q 107 57 117 69 Q 107 94 71 96 L 41 92 26 78 40 57 45 42","N1","N0",2.)
	shape("44 14 L 82 25 62 62 45 71 32 71 Q 49 55 44 14","T3","N0")
	shape("47 22 L 55 22 48 57 40 63 45 50","T5")
	shape("35 6 L 91 23 87 38 35 22","G3","N0",2.)
	shape("37 10 L 89 26 87 31 36 15","G6")
	line("38 20 L 87 35","G5",2.)
	shape("39 30 L 76 46 69 57 37 40","R3","N0")
	line("41 32 L 74 46","R5",2.)
	cord(40,41,64,.806)
	bead(60,44,5.)
	shape("28 74 L 44 62 63 61 Q 85 69 94 64 Q 102 61 104 66 Q 102 75 86 78 L 96 73 Q 93 89 56 85","I3","N0")
	shape("54 70 Q 66 60 86 70 Q 112 61 113 68 Q 103 87 64 82 L 84 78 61 76","T4")
	line("46 72 C 56 52 69 88 106 65","I7",2.,1.)
	shape("29 74 C 46 79 92 105 115 66 Q 113 88 93 95 Q 76 105 24 86","G4","N0",2.)
	line("28 79 Q 85 107 110 78","G7",2.)
	sparkle(101,46,.923)

func wind_arc():
	# Curved jade bow, drawn string and a single shaft struggling against the wind.
	streak("64 23 Q 25 17 11 37",3.4,"T2","T5","T7")
	streak("109 78 Q 82 116 40 112",4.6,"T2","T5","T7")
	save(62,64,39.,1.,1.)
	line("-62 -1 L 2 51 62 -1","N0",3.)
	line("-62 -1 L 2 51 62 -1","G6",1.)
	for side in [-1.,1.]:
		save(0.,0.,0.,side,1.)
		shape("3 -31 Q 16 -52 38 -43 Q 53 -37 55 -23 L 60 -6 69 -10 62 1 50 -5 Q 51 -33 31 -34 Q 23 -29 13 -25","T2","N0",2.)
		shape("15 -31 Q 44 -55 54 -15 Q 37 -37 15 -31","T4")
		line("15 -34 Q 34 -49 48 -31","T6",2.)
		shape("42 -29 L 56 -21 Q 54 -8 66 -8 L 63 -3 Q 50 -6 50 -16 L 47 -16","G3","G0")
		line("46 -25 Q 54 -9 63 -7","G6",1.6)
		restore()
	shape("-19 -37 Q 0 -32 19 -37 L 17 -25 -18 -24","R2","N0",2.)
	line("-17 -35 L 17 -35","R5",2.)
	for j in 5:line("%d -34 %d -26"%[-11+j*6,-17+j*6],"G5")
	shape("-2 -55 2 -55 2 54 -2 52","G5","N0")
	shape("0 -76 L 13 -43 0 -48 -13 -43","I3","N0",2.)
	shape("0 -72 0 -51 -10 -47","I7")
	bead(0,-38,5.2,"R")
	for sign_ in [-1.,1.]:
		save(0.,2.,0.,sign_,1.)
		shape("2 13 14 27 12 36 9 32 11 35 10 47 3 41 2 51","T3","N0",1.6)
		shape("3 19 12 29 8 29 10 33 8 40 3 33","T6")
		restore()
	restore()
	sparkle(80,62,1.)
	sparkle(89,49,.47)

func soul_cup():
	# A bronze drinking vessel reflects a captured wisp through its chasing.
	shape("87 61 C 124 33 121 91 92 89 L 93 79 Q 110 76 106 64 Q 103 58 89 69","G4","G0",2.)
	line("94 60 Q 110 52 111 62","G7",2.)
	shape("46 86 80 86 90 114 79 119 71 104 44 117 36 114 51 95","G3","N0",2.)
	line("46 111 L 68 97 75 97 81 114","G5",2.)
	shape("13 48 Q 55 61 102 44 L 95 81 Q 74 111 31 89 Q 23 62 13 58","G2","N0",2.)
	shape("21 57 Q 68 74 99 50 L 93 79 Q 64 99 34 84","R2")
	shape("23 60 Q 50 73 76 66 L 76 92 39 87","R4")
	shape("30 65 L 36 68 40 81 47 84 46 89 36 87","R6")
	line("36 82 Q 57 97 95 74","G3",3.)
	line("36 81 Q 58 95 95 73","G6",1.8)
	oval(57,52,49,10,"G4","N0",1.4)
	oval(57,51,44,7,"P1","G7",1.4)
	for side in [-1.,1.]:
		save(61.,78.,0.,side,1.)
		shape("1 6 8 -11 26 -11 22 1 14 2 13 -5 19 -5 17 -2 20 -2 22 -8 11 -8 9 6 4 10","G5","G1")
		restore()
	bead(60,78,8.2,"T")
	shape("28 53 C 0 24 52 39 39 17 Q 52 22 54 32 C 52 17 97 26 81 6 C 117 22 72 35 88 38 Q 95 31 100 36 Q 91 51 80 54","P3","N0",1.75)
	shape("34 53 Q 16 39 39 39 Q 48 39 45 30 Q 54 31 50 44 C 46 18 87 34 92 17 Q 98 31 75 34 Q 64 36 70 43 L 84 41 74 54","T4")
	shape("45 54 C 29 46 48 44 46 42 Q 51 46 57 43 Q 62 36 73 35 Q 57 47 76 45 Q 69 55 45 54","T6")
	line("51 53 L 60 50 58 47 67 46","T7",2.)
	sparkle(21,25,.9)
	sparkle(70,15,.64)

func counter_sheath():
	# Only a thumb of steel shows. Three arcs escape the lacquered scabbard.
	for k in 3:
		save(46+k*12,21+k*9,26.+k*9.,1.-k*.063,1.-k*.063)
		shape("0 -7 C -20 4 -26 29 -9 53 L -10 44 Q -19 16 0 -7","T4","N1")
		line("-1 -4 Q -22 16 -11 43","I7",2.8,.2)
		restore()
	cord(104,16,-27,.86)
	save(61,64,43.)
	shape("-7 -56 7 -58 7 -21 -7 -21","R2","N0",2.)
	shape("-9 -59 5 -63 10 -57 9 -52 -8 -51","G4","G0",2.)
	bead(0,-57,3.4)
	for i in 4:
		save(0,-47+i*7)
		line("-6 -4 6 1","R5",3.1)
		line("-6 1 6 -4","G6",2.1)
		restore()
	shape("-6 -23 7 -23 6 8 -8 5","I4","N0",2.)
	shape("-4 -21 2 -17 -1 10 -6 4","I7")
	shape("-26 -26 Q -14 -16 0 -26 L 13 -21 25 -26 Q 24 -15 11 -14 L 3 -9 -12 -15 Q -23 -13 -26 -26","G4","G0",2.)
	shape("-22 -22 -11 -18 2 -23 14 -18 21 -22 14 -16 4 -15","G6")
	bead(0,-19,5.3)
	shape("-13 -3 -2 1 13 -3 11 59 4 68 -9 64","N2","N0",2.3)
	shape("-9 0 1 3 0 63 -7 61","T3")
	shape("6 0 13 -3 9 61 4 65","N1")
	shape("-14 -3 -1 1 14 -3 14 8 6 8 0 15 -7 9 -14 8","G4","G0")
	line("-12 3 -5 4 0 10 5 4 13 2","G6",2.)
	line("-9 10 -7 51","G5",1.7,.5)
	line("9 11 7 58","G3",1.4)
	shape("-10 49 0 56 10 49 10 61 2 69 -9 62","G4","G1",2.)
	line("-7 57 1 62 8 57","G7",2.5,.5)
	shape("0 18 5 28 0 43 -5 30","G4","N0")
	bead(0,29,3.1,"R")
	restore()
	streak("113 53 Q 96 100 40 115",4.3,"N1","T4","I6")
	sparkle(65,54,1.319)
	sparkle(92,78,.611)

func counter_breakwater():
	# A step strikes the channel between opposing crests and throws water outward.
	shape("8 86 Q 44 93 54 68 L 67 57 84 74 116 79 109 96 82 102 50 106 16 99","I3","N0",2.)
	for s in [-1,1]:
		save(63,76,0,s,.971 if s<0 else .802)
		shape("1 12 C 17 -15 0 -31 24 -49 C 39 -61 57 -49 56 -24 L 48 -28 Q 54 -20 47 -14 Q 42 -30 31 -21 Q 22 -6 47 0 L 56 -4 Q 54 8 43 8 Q 55 13 59 7 Q 54 23 22 16","N2","N0",2.)
		shape("3 9 Q 14 -2 16 -23 C 19 -43 34 -57 47 -44 Q 23 -38 25 -24 Q 18 3 46 5 Q 33 9 18 3 L 29 11","T4")
		shape("9 -9 Q 18 -19 20 -29 Q 12 -52 34 -53 C 46 -53 56 -46 55 -27 Q 50 -35 42 -33 L 44 -24 Q 38 -32 31 -26 L 33 -35 Q 26 -29 25 -23 Q 20 -30 24 -37","I6","N2")
		shape("21 -36 Q 26 -60 50 -42 Q 37 -48 33 -44 L 38 -41 27 -41","W7")
		line("10 4 C 26 -19 10 -27 24 -38","I7",2.7,.3)
		line("17 3 Q 31 17 48 12","I5",2.4,.4)
		shape("17 6 Q 27 7 31 -1 Q 33 6 30 10 Q 42 4 52 9 Q 37 10 29 19","T5","N1")
		line("26 15 Q 35 7 45 9","I7",2.4,1.)
		oval(28,-60,2.,4.,"I5","N1")
		oval(46,-7,2.4,3.3,"I5","N1")
		restore()
	shape("62 9 65 32 71 26 68 68 79 57 66 90 55 89 42 68 54 73 58 33 60 43","G5","G1",2.)
	shape("61 27 64 55 68 45 65 77 71 71 62 88 52 76 59 79","W7")
	shape("62 86 68 76 73 82 94 71 81 86 104 85 77 93 73 101 66 94 56 95 41 98 48 92 24 85 45 85 37 76 57 86","G6","G2")
	shape("36 86 56 89 60 84 65 90 78 85 71 91 57 92","W7")
	streak("15 96 Q 56 125 112 95",4.6,"T2","T4","I7")
	line("25 106 Q 53 122 84 111","G4",2.7,.4)
	shape("42 34 36 20 39 16 46 26","I4","N2")
	shape("79 18 88 11 84 30 78 32","T5","N2")

func counter_plume():
	# The quill snaps at the parry. Splinters turn back along the bow of water.
	streak("102 100 C 53 131 6 109 15 73",6.2,"T1","T4","I7")
	shape("45 93 C 80 90 121 70 112 37 Q 108 26 92 24 L 100 21 Q 75 19 65 33 C 80 24 90 32 92 41 Q 82 36 79 45 Q 90 41 90 54 Q 84 75 45 93","T3","N0",2.)
	shape("108 37 Q 104 29 95 29 Q 96 33 99 38 L 94 34 Q 107 71 65 84 C 99 79 120 49 97 30","I6")
	line("112 53 Q 105 78 78 86","I5",2.7,.4)
	shape("57 79 Q 70 49 60 28 L 55 36 56 22 35 9 Q 36 27 31 36 L 37 34 Q 32 45 38 52 29 47 36 66","P2","N0",2.)
	shape("43 66 34 43 42 48 37 22 45 29 51 46 56 37 56 57 49 50 48 70","P4")
	shape("38 14 49 35 52 30 47 21","R4")
	shape("38 66 32 56 45 62 44 56 52 64 62 56 57 74","R4","R0")
	line("39 21 49 49 49 68","I6",2.7,.7)
	shape("57 84 51 80 63 77 68 68 75 78 77 86 71 94 85 108","P3","N0",2.)
	line("66 81 102 116","G5",3.,.4)
	shape("24 86 34 74 25 65 40 69 45 50 51 68 69 60 55 77 60 95 47 83 39 97 37 82","G5","G0")
	shape("32 72 45 75 46 61 50 74 60 68 49 79 55 86 45 79 32 81 40 76","W7")
	for p in [[89,14,6,.931],[84,31,-4,.719],[80,47,-21,.567]]:
		save(p[0],p[1],p[2],p[3],p[3])
		shape("-21 -1 11 -8 27 -1 11 8","I3","N0",1.7)
		shape("-17 -1 12 -6 25 -2 5 0","I7")
		line("-18 1 1 1","G6",2.)
		restore()
	shape("13 54 24 59 18 43","P4","N0")
	shape("17 95 28 83 29 93","R4","R1")

func counter_snow():
	# A dark heel and ridged sole remain in fresh snow. Four drops rise from the cut.
	shape("7 81 12 65 20 53 34 50 Q 34 31 52 32 Q 66 16 75 21 Q 91 16 99 30 L 113 49 113 70 103 77 Q 103 100 81 100 L 64 105 48 116 24 112 20 104 9 99","I3","N0",2.)
	shape("8 81 Q 15 57 27 57 L 39 54 Q 37 35 53 36 Q 62 24 80 23 Q 100 18 109 47 L 107 61 92 77 82 78 85 88 L 56 102 47 111 22 108 12 96","I6")
	shape("13 77 Q 30 56 43 58 Q 41 35 53 40 L 68 29 87 25 100 34 85 46 77 62 82 68 63 82 52 78 30 99 17 92 22 84","I7")
	save(57,67,31.,1.,1.)
	shape("-16 7 Q -19 -10 -22 -21 C -25 -48 18 -52 20 -26 Q 22 -5 10 8 L 10 31 6 40 -10 39 -17 32","I5","I3")
	shape("-13 0 C -32 -49 20 -55 17 -25 L 15 -9 7 4","N2","N0",2.)
	shape("-13 7 10 10 8 30 Q -9 40 -14 26","N2","N0",2.)
	shape("-16 -24 Q -9 -42 6 -37 Q -10 -33 -10 -22 L -6 -2 -12 -5","T4")
	line("-14 -13 0 -8 13 -12","I4",3.,.7)
	line("-13 -21 -1 -17 13 -21","I4",3.,.7)
	line("-12 15 3 17 8 15","T5",2.2,.7)
	line("-10 23 4 24","I5",2.4,.6)
	line("-14 37 Q -2 43 9 33","W7",2.8,.7)
	restore()
	shape("14 103 C 55 108 105 72 96 37 Q 120 65 75 92 L 67 92 Q 49 108 14 103","R4","R0",2.)
	line("23 104 Q 89 91 98 55","G6",2.,.4)
	shape("96 58 C 90 48 83 43 90 28 Q 93 20 90 12 C 115 17 122 48 96 58","R4","R0",2.2)
	shape("99 50 Q 88 34 96 19 Q 112 34 99 50","R6")
	line("96 26 Q 93 39 99 41","G7",2.6,.7)
	for p in [[55,14,3.],[70,7,4.],[80,19,4.3]]:
		oval(p[0],p[1],p[2],p[2]+1.,"R4","R1")
		oval(p[0]-1,p[1]-1,1.,1.,"G7")
	sparkle(28,43,.849)
	sparkle(94,97,.522)

func counter_paper():
	# Folded tabs at the shoulder and hip hold a small paper swordsman together.
	streak("115 58 C 114 27 75 13 39 26",4.2,"R2","R4","G5")
	shape("69 45 L 80 49 Q 98 51 109 38 L 106 46 120 43 Q 101 66 66 53","R4","R1",2.)
	line("82 52 Q 99 58 110 47","G6",2.,.4)
	shape("46 69 79 66 101 95 90 95 85 107 63 84 40 115 34 106 23 106","W5","G0",2.)
	shape("46 78 56 77 41 107 37 101 29 103","W7")
	shape("72 75 93 90 83 92 82 100 67 81","W7")
	line("47 87 37 101 28 105","G3")
	line("76 83 86 91 90 93","G3")
	shape("40 46 74 39 101 60 91 60 94 71 77 67 89 81 53 87 27 81 43 67 23 69 27 61 16 56","W5","G0",2.)
	shape("45 50 58 49 75 46 95 59 84 57 87 63 71 61 77 77 61 82 41 79 52 64 26 66 33 60 22 58","W7")
	line("47 49 60 61 74 46","W3",2.)
	line("29 59 50 54 44 68","W3",1.5)
	line("75 65 69 58 87 61","W3",1.5)
	shape("43 17 56 9 79 16 82 34 71 48 46 49 37 38 38 26","W6","G0",2.2)
	shape("41 23 57 11 77 17 71 35 68 46 50 46 42 37","W7")
	shape("56 11 79 17 68 23","W4")
	line("42 17 46 29 38 38","W4")
	line("48 32 54 34","N1",2.8,.6)
	line("64 33 72 29","N1",2.8,.6)
	shape("51 16 59 14 64 26 55 28","R4","R1")
	line("55 17 60 21 57 23","G6",1.7)
	shape("41 64 74 58 76 66 41 71","R4","R0")
	shape("60 63 Q 80 69 78 88 L 73 82 69 88 Q 73 74 58 68","R4","R1")
	bead(57,65,3.4,"G")
	shape("22 61 11 28 27 44 32 60","I4","N0",2.)
	shape("14 34 25 47 27 58","I7")
	line("18 61 36 55","G3",3.)
	shape("6 69 C 20 95 93 100 122 64 C 116 89 74 106 23 89 L 31 89 Q 10 83 6 69","T4","N0",2.)
	line("15 80 Q 70 115 117 72","I7",3.7,.7)
	line("29 89 Q 81 107 108 92","G5",1.8,.5)

func counter_last_stand():
	# A fraying binding and bent thumb brace the last forward blow.
	shape("50 102 Q 24 109 12 79 Q 21 90 27 82 Q 6 65 19 37 Q 23 50 31 51 L 46 64 84 72 Q 102 71 106 39 Q 123 60 110 75 L 121 69 Q 120 97 85 98","I2","N0",2.6)
	shape("16 84 Q 43 100 31 72 Q 17 60 20 45 Q 28 63 47 66 L 60 86 58 101 Q 34 105 16 84","T4")
	shape("95 80 Q 112 69 108 52 Q 116 59 107 85 Q 113 79 116 79 106 94 78 93","I5")
	line("17 89 Q 35 102 56 99","I6",2.8,.7)
	shape("38 106 Q 51 82 39 59 L 72 49 Q 79 75 100 95 Q 91 110 71 115 L 66 109 53 119","R2","R0",2.4)
	shape("48 62 Q 68 75 89 101 L 73 108 Q 65 95 49 103 Q 53 92 48 62","R5")
	shape("40 66 74 53 85 73 Q 66 68 45 92 L 38 89 44 79","W5","G0",2.)
	shape("43 72 64 62 78 65 52 76 79 70 63 78 44 87","W7")
	line("46 79 74 68","G2")
	shape("49 73 C 36 73 23 62 26 46 L 22 33 Q 23 22 36 23 Q 39 14 49 17 Q 58 7 68 14 Q 79 11 83 22 L 90 42 Q 84 57 73 63 L 64 69","R3","R0",2.4)
	for p in [[26,28,15],[38,22,17],[51,17,17],[65,15,12]]:
		save(p[0],p[1],-12.)
		shape("-2 2 1 -4 9 -4 13 0 13 13 5 17 -1 14","R5","R1")
		shape("0 3 3 -2 9 -2 11 4 8 3 3 9","G6")
		line("1 10 8 14","R3",2.)
		restore()
	shape("33 38 Q 43 33 55 37 L 64 39 60 47 47 49 Q 48 59 60 61 L 54 68 Q 35 65 33 55 L 27 49","R5","R0",2.)
	shape("29 46 35 39 44 38 45 45 39 48 41 57 34 53","G6")
	line("51 40 56 42 60 41","G6",2.)
	line("62 37 74 36 64 47 72 45 63 56","R1",2.)
	line("80 28 85 40 77 51","G5",3.,.8)
	shape("35 68 Q 26 79 9 53 L 16 57 Q 11 49 13 42 Q 22 60 35 61","R4","R1")
	shape("91 90 Q 98 73 116 86 Q 103 83 102 94 L 112 95 Q 95 100 96 112","R5","R1")
	streak("44 99 Q 53 86 82 77",3.9,"R1","R5","G6")
	line("92 31 105 13","G4",3.8,.5)
	line("95 41 116 31","R4",3.2,.5)
	line("13 24 7 15","G5",3.,.5)

func counter_bloom(x:float,y:float,angle:float,z:float):
	save(x,y,angle,z,z)
	for j in 5:
		save(0,0,72.*j,1.,1.)
		shape("-1 1 C -6 -2 -18 -9 -11 -19 Q -8 -24 -1 -21 Q 5 -27 11 -20 C 16 -13 8 -3 -1 1","R3","R0",1.9)
		shape("-9 -10 Q -15 -21 -3 -20 L 2 -17 Q 7 -24 11 -18 Q 10 -9 4 -6 L 3 -13 -2 -8","R5")
		line("-9 -13 Q -12 -19 -5 -19","R7",2.5,.4)
		restore()
	oval(0,0,6.3,5.7,"R1")
	for j in 8:
		save(0,0,45.*j)
		line("0 0 1 -9","G5",1.5,.5)
		oval(1,-9,1.7,1.7,"G7")
		restore()
	oval(0,0,2.4,2.4,"G5")
	restore()

func counter_plum():
	# The branch breaks at the open blossom, scattering a crown of sharp ice.
	for p in [[3.,48.],[41.,67.],[85.,62.],[118.,49.],[158.,58.],[209.,60.],[265.,60.],[306.,55.]]:
		save(67,60,p[0],1.,p[1]/55.)
		shape("-3 -7 -9 -22 1 -55 9 -19 3 -8","I4","I0")
		shape("-8 -22 1 -54 0 -20 3 -12","I7")
		shape("2 -43 6 -20 1 -25","T6")
		line("-6 -22 2 -28","I5",1.3)
		restore()
	shape("6 103 24 92 28 79 22 67 28 45 24 25 34 43 32 64 38 76 48 65 64 60 80 44 91 40 106 22 101 39 113 38 88 52 77 69 54 79 44 94 65 91 84 101 62 98 39 102 19 116 10 116","G1","N0",2.)
	shape("9 104 29 94 34 79 41 80 52 70 62 66 50 76 40 93 29 99 17 110","G3")
	line("12 105 27 97 33 86","G5",2.6,.3)
	line("29 44 30 68 34 75","G4")
	shape("13 96 Q 17 87 23 91 Q 30 80 34 85 Q 28 92 27 96 L 10 104","I7","N1")
	shape("64 95 Q 72 93 78 98 L 88 99 79 104","I6","I2")
	save(30,31,19.)
	shape("-6 6 Q -16 -4 -1 -14 Q 12 -10 7 3 L 1 10","R4","R1",2.)
	shape("-7 -2 Q -8 -9 2 -11 L 1 -6 6 -7 -2 2","R6")
	shape("-10 0 -3 2 7 -2 7 6 -1 10","V2","N0")
	restore()
	counter_bloom(92,40,12.,.72)
	counter_bloom(59,61,-11.,1.09)
	shape("85 75 Q 98 73 105 81 Q 100 92 86 84 L 91 82","R4","R1")
	shape("47 107 Q 51 97 59 105 L 54 114","R5","R1")
	sparkle(105,61,.793)
	sparkle(42,18,.583)

func tail_rainbow():
	# Three sparks gather in the long wake of a rising carp.
	shape("10 99 C 16 41 60 23 95 49 C 59 15 6 46 10 99","N2","N0")
	shape("10 99 C 16 43 59 21 95 49 Q 63 35 40 61 L 46 54 29 72 29 65","T4","N1")
	shape("16 89 C 24 44 62 28 93 49 Q 61 38 49 53 L 52 47 Q 31 56 16 89","I6")
	shape("21 97 C 24 65 62 22 99 54 Q 76 49 67 59 L 70 54 Q 47 59 36 79 L 37 72","G5","G2")
	shape("24 96 C 37 55 67 36 98 56 C 71 44 45 61 24 96","R4","R1")
	shape("44 82 Q 49 97 26 106 L 7 109 Q 21 116 39 110 Q 54 108 58 95 Q 63 111 88 115 Q 82 108 81 98 Q 74 79 52 79","R3","R0",2.)
	shape("50 88 Q 39 111 15 109 Q 30 116 49 104 L 55 93 Q 69 98 77 108 Q 76 95 67 91","R5")
	line("37 108 Q 55 101 52 90","G6",2.3,.6)
	shape("52 91 Q 32 78 60 58 L 66 45 80 46 Q 78 33 97 28 L 110 16 Q 116 34 103 47 Q 100 69 77 75 L 63 80 70 90","G3","G0",2.)
	shape("47 81 C 45 64 74 55 82 43 Q 88 31 105 27 Q 96 39 97 50 C 87 76 58 64 56 82 L 62 88","R4")
	shape("55 80 Q 61 64 87 61 Q 96 58 107 38 Q 101 65 78 71 Q 53 77 63 87","G6")
	shape("86 49 Q 98 44 109 30 Q 95 59 84 59 L 89 54","G7")
	shape("74 49 Q 58 54 54 34 Q 68 39 80 36 L 79 47","R4","R1")
	line("59 39 73 45 72 39","G6",2.)
	shape("80 64 97 59 108 72 Q 91 77 80 64","R5","R0")
	line("85 64 Q 94 63 102 69","G6",2.,.6)
	line("110 23 Q 119 33 112 41","G4",2.,.6)
	line("94 29 Q 109 20 96 14 Q 91 13 92 19","G5",2.3,.5)
	oval(96,39,4.4,4.4,"G6","G0")
	oval(98,38,2.3,2.3,"N0")
	oval(99,37,.94,.94,"W7")
	for k in [[58,72],[65,66],[73,60],[80,53]]:
		save(k[0],k[1])
		line("-5 -2 Q 0 4 4 1","R1",2.,.5)
		line("-4 -3 Q 0 2 4 0","G6",1.7,.4)
		restore()
	for p in [[14,58,4.],[27,36,5.5],[49,20,7.2]]:
		bead(p[0],p[1],p[2],"G")
	sparkle(64,14,.661)

func tail_lantern():
	# The hook takes the weight. Light falls through the ribs onto the long knot.
	streak("16 92 Q 2 69 13 43 Q 23 14 47 17",5.8,"G1","G4","G7")
	streak("112 43 Q 134 85 83 107",6.1,"G2","G5","G7")
	line("99 104 Q 120 94 119 69","R4",2.6,.5)
	save(64,59,12)
	shape("-4 -40 C -11 -47 1 -54 5 -50 Q 9 -46 4 -44 Q 7 -49 3 -49 C -4 -50 -3 -44 1 -41","G4","G0")
	line("-2 -41 -17 -30 17 -31 2 -41","G2",3.)
	shape("-20 -36 Q 0 -41 19 -36 L 22 -30 -23 -29","T2","N0",2.)
	line("-18 -34 18 -34","G5",2.)
	shape("-39 -17 -25 -29 25 -29 39 -16 34 17 23 29 -23 29 -34 18","R2","R0",2.)
	shape("-36 -16 -20 -25 -27 -4 -24 20 -32 15","R5")
	shape("25 -21 36 -15 32 12 25 19 28 -3","R4")
	shape("-22 -22 -15 -26 14 -26 23 -18 25 5 17 23 -14 26 -25 13 -26 -3","R5","R1")
	shape("-16 -23 16 -23 20 -6 15 16 9 22 -10 22 -19 13 -21 -9","G5")
	shape("-7 18 C -18 11 -14 0 -5 -9 L -3 -4 Q 4 -9 0 -22 C 17 -10 6 -4 10 1 Q 14 1 15 -2 C 19 9 7 21 -7 18","G7")
	shape("-3 15 Q -8 12 -3 4 L 0 8 4 0 Q 9 14 -3 15","W7")
	for s in [-1,1]:
		save(0,0,0,s,1)
		shape("15 -24 Q 28 -6 17 23 L 22 25 Q 33 -1 18 -26","R2","R0")
		line("18 -24 Q 30 1 19 23","G6",2.,.8)
		line("26 -21 Q 38 -3 26 19","R1",2.3,.8)
		line("36 8 30 10","G5",2.)
		restore()
	shape("-45 -20 Q -24 -21 -17 -33 L 17 -34 Q 25 -22 44 -21 L 39 -14 Q 0 -20 -39 -14","N2","N0",2.)
	shape("-38 -20 -14 -30 13 -31 33 -20 Q 10 -24 -38 -20","T4")
	line("-42 -17 Q 0 -24 42 -17","G6",2.,.5)
	shape("-33 18 Q 3 23 33 18 L 27 24 15 27 10 34 -10 34 -15 27 -27 24","N2","N0",2.)
	line("-31 20 -16 24 17 24 30 20","G5",2.)
	line("-8 29 9 29","T5",2.)
	cord(0,33,-17,.676)
	bead(0,-24,5.3,"R")
	restore()
	sparkle(20,29,.715)
	sparkle(104,85,.928)
	sparkle(25,100,.491)

func tail_ice_edge(x:float,y:float,a:float,s:float):
	save(x,y,a,s,s)
	shape("-4 1 -8 -10 2 -35 7 -14 3 0","I3","N0")
	shape("-6 -11 2 -34 0 -12 2 -1","I6")
	shape("-4 -14 2 -33 2 -20","I7")
	line("0 -11 6 -15","I5",1.7)
	restore()

func tail_hoarfrost():
	# Frost condenses along the point and crawls up the talisman's lower edge.
	streak("13 72 C 2 40 45 3 76 18",5.7,"I1","I4","I7")
	streak("30 53 Q 39 6 85 20",3.6,"N2","T4","I6")
	shape("18 105 84 43 90 46 31 113 18 117","T2","N0",2.)
	line("19 109 86 47","I5",2.5,.7)
	line("25 104 31 110 35 106 30 99","G5",2.1)
	shape("63 64 Q 42 75 30 65 Q 20 58 13 63 C 28 35 44 62 74 47 L 62 68 Q 64 82 47 100 Q 49 87 45 81","R4","R1",2.)
	shape("21 55 C 38 42 47 64 67 51 Q 58 63 46 61 L 49 60 32 56 35 58","R6")
	line("55 73 Q 59 80 51 91","G6",2.4,.7)
	tail_ice_edge(74,50,-16,1.081)
	tail_ice_edge(69,51,-47,.822)
	tail_ice_edge(70,55,83,1.16)
	shape("58 49 79 25 119 7 101 40 74 60 62 59","I3","I0",2.5)
	shape("62 48 81 28 116 10 67 55","I6")
	shape("78 37 114 11 82 27","I7")
	shape("67 54 90 39 119 8 94 36 97 37 88 43","T5")
	line("64 54 93 33 114 13","W7",2.9,.5)
	shape("56 48 55 39 65 50 76 53 82 63 69 59 65 68 53 56","G4","G0")
	line("58 48 74 57 65 57 63 63","G6",2.,1.)
	bead(64,55,4.1,"T")
	save(93,80,17)
	shape("-14 -22 13 -36 15 12 8 30 -12 34","R3","R0",2.)
	shape("-11 -21 11 -31 11 10 4 28 -8 30","G6")
	line("-7 -15 8 -21 1 -13 7 -11 -4 -6 6 -1 -1 9","R3",3.2)
	line("-4 -14 1 -4","R4",2.4)
	shape("-11 8 -4 12 0 3 3 14 13 5 10 24 1 32 0 23 -8 38","I4","N2")
	shape("-6 13 -3 18 0 9 2 23 -6 33","I7")
	restore()
	tail_ice_edge(34,84,-82,.873)
	sparkle(37,24,.963)
	sparkle(114,45,.716)

func tail_sweep():
	# Palm faces forward. A low sword returns behind him through the second wave.
	shape("34 82 Q 6 83 6 60 Q 10 32 48 36 C 14 39 15 60 36 61 Q 67 63 89 48 Q 122 50 123 68 Q 121 79 96 91 L 88 73 44 79","T2","N0",2.)
	shape("10 67 Q 4 46 34 39 C 10 48 14 63 28 69 L 18 60 Q 39 72 55 63 Q 48 75 21 75","I4")
	line("12 64 C 8 50 27 41 37 41","I7",3.,.3)
	line("80 58 Q 123 48 118 72","T6",3.,.5)
	shape("58 40 Q 41 16 22 26 Q 16 29 7 20 Q 8 34 26 31 Q 38 29 46 44","R4","R0")
	line("20 29 Q 36 23 50 39","R6",2.4,.6)
	shape("49 70 63 79 46 100 Q 33 109 20 104 L 19 101 31 96","N2","N0",2.)
	line("29 100 42 102","G5",2.5)
	shape("74 67 89 76 94 94 Q 107 96 104 103 L 84 105 80 92 66 84","N2","N0",2.)
	line("84 94 93 92","G5",2.1)
	shape("51 40 67 39 Q 79 36 86 46 L 77 60 71 68 84 75 68 72 Q 75 82 79 82 L 63 88 47 86 35 80 24 84 Q 27 73 43 66 L 38 55","T3","N0",2.1)
	shape("49 42 Q 69 39 84 44 L 72 49 68 62 63 61 59 54 56 63 42 53","I6")
	shape("57 65 Q 43 68 33 79 L 44 77 40 81 65 84 52 78 71 80 64 69","I7")
	shape("52 60 73 61 71 69 50 66","N1","N0")
	line("53 62 72 65","G5",2.)
	bead(66,65,2.25,"R")
	shape("54 26 53 42 Q 60 48 71 42 L 74 26","N1","N0")
	shape("63 31 76 28 72 40 65 42","W5")
	line("67 34 73 33","N0",2.)
	shape("32 32 57 12 64 11 Q 75 22 88 24 Q 77 32 32 32","N1","N0",2.)
	shape("39 29 60 15 52 24 65 19 61 26 77 24","N4")
	line("35 30 Q 70 28 86 24","G6",1.9,.4)
	shape("47 39 Q 66 47 76 38 L 75 44 Q 56 51 47 44","R4","R0")
	shape("75 44 86 43 99 41 99 55 88 65 Q 73 69 75 44","I4","N0")
	shape("78 46 89 44 83 50 91 51 83 62 78 59","I7")
	shape("94 41 101 39 104 53 94 56","N1","N0")
	line("98 41 102 52","G5",2.4)
	shape("102 50 98 42 92 36 Q 91 31 98 35 L 99 26 Q 100 21 103 25 L 104 22 Q 107 19 109 24 Q 113 20 114 26 L 114 30 Q 119 25 119 31 L 115 42 110 49","W5","G0",1.8)
	shape("101 28 104 33 111 24 112 36 116 31 112 41 106 46 99 36","W7")
	line("103 25 104 32","G2")
	line("109 24 108 31","G2")
	line("114 28 112 34","G2")
	line("99 35 106 39 106 43","G3",1.4)
	shape("47 43 Q 29 44 31 56 L 32 72 46 65 57 52","I5","N0")
	shape("47 44 34 50 36 59 42 54 40 60 52 49","W7")
	shape("28 52 39 56 38 64 24 61","N1","N0")
	line("37 57 35 62","G4",2.)
	shape("31 55 25 53 6 15 25 34","I4","N0")
	shape("28 52 21 38 8 20 22 48","I7")
	line("20 54 34 49","G5",3.)
	oval(28,57,4,5,"G5","G0")
	shape("4 64 C 31 89 85 91 121 57 L 111 74 119 69 C 93 106 19 95 4 64","T4","N1")
	shape("8 68 C 35 87 84 89 113 67 L 100 81 104 79 Q 43 105 8 68","I6")
	line("30 79 Q 65 94 103 77","W7",3.,.5)
	streak("14 86 Q 48 117 114 88",4.5,"N2","I4","I6")

func tail_roots():
	# The greaves bear weight on an outcrop. Cracks run away from both soles.
	shape("5 105 17 88 38 84 46 90 62 82 85 83 112 91 121 105 106 103 97 114 64 108 45 115 27 110 18 112","N2","N0",2.)
	shape("9 103 27 86 40 93 32 95 43 101 23 100 18 107","N4")
	shape("55 99 74 87 105 94 116 102 97 99 89 108 82 102 71 106 71 99","N4")
	for i in [[25,93,1.],[84,94,-1.]]:
		save(i[0],i[1],0,i[2],1)
		shape("-14 10 6 0 1 8 16 14 0 10 -4 19 -6 9","N0")
		line("-13 10 1 5 -3 9 8 11","G5",2.6,.6)
		restore()
	shape("36 23 Q 29 49 20 70 L 12 79 10 87 22 91 40 88 42 72 61 45","N1","N0",2.)
	shape("28 61 40 37 54 48 42 65 36 77 26 71","T3","N0")
	line("24 68 38 74 40 70 28 62","G5",2.2)
	line("12 83 19 87 38 84","N5",2.5)
	shape("59 17 Q 61 40 55 60 L 59 86 81 97 Q 99 103 111 95 Q 113 86 98 82 L 85 76 91 42 87 17","N1","N0",2.5)
	shape("56 40 Q 76 47 91 36 L 86 61 Q 78 66 75 80 L 63 74 59 57","G3","G0",2.)
	shape("64 46 86 45 84 61 75 71 67 63","G5")
	shape("63 46 79 48 69 58 74 68 65 60","G6")
	shape("65 50 74 53 81 49 75 61","N2","G1")
	line("59 61 66 70 76 77 84 66","T6",2.1)
	shape("60 75 72 80 79 80 86 75 105 86 101 92 83 93 62 84","N3","N0")
	shape("74 83 84 79 104 87 89 88","N5")
	line("60 84 82 94 105 94 110 90","G5",3.3,.7)
	shape("101 84 112 79 111 91 101 95","G4","G0")
	line("104 86 111 81 107 90","G7",2.)
	shape("21 11 Q 55 17 102 8 L 108 38 Q 96 41 82 37 L 61 46 45 37 18 47 22 39 8 36","T2","N0",2.)
	shape("20 13 37 15 24 36 45 24 37 37 Q 65 23 67 15 L 60 31 77 24 90 12 90 25 104 33 89 32 79 28 62 40 47 32 21 42 27 33 14 35","T4")
	line("15 32 21 20 18 29 30 23","I6",1.8)
	line("12 37 28 38 44 33 61 43 81 34 102 36","G5",2.5)
	shape("70 10 88 10 81 28 66 44 63 57 57 43","R4","R1")
	line("77 12 70 30 61 43","R6",2.)
	streak("111 62 Q 131 77 88 85",4.1,"G1","G4","G7")
	streak("57 93 Q 16 97 7 78 Q 5 73 15 68",4.6,"G1","G4","G7")
	shape("100 71 108 62 101 55","N4","N1")
	shape("10 64 12 52 18 62","N4","N1")
	line("49 72 49 82","G6",2.6,.3)
	line("111 50 111 60","G6",2.6,.3)

func tail_threads():
	# A single fingertip winds a blade and the green pearl into motion.
	streak("13 74 C -1 33 57 8 90 28 Q 115 43 88 60",4.5,"G1","G4","G7")
	streak("57 71 Q 99 58 114 75 Q 126 95 92 103",4.2,"T2","T5","I6")
	shape("13 33 Q 31 15 59 9 L 45 24 19 40","I4","N0",2.2)
	shape("20 31 55 11 36 26 25 31","I7")
	shape("7 43 21 27 25 38 16 47 11 52","N1","N0")
	line("10 26 27 44","G4",4.4,.6)
	bead(19,36,3.3,"R")
	bead(99,82,13.2,"T")
	line("94 74 Q 101 73 106 78","T6",2.2,.7)
	shape("15 103 Q 28 72 43 67 L 53 55 52 38 Q 50 28 58 31 L 68 43 87 19 Q 92 10 97 13 Q 103 17 91 33 L 78 51 92 46 Q 104 40 104 50 L 96 60 Q 95 69 85 70 Q 83 78 72 78 L 57 86 Q 49 97 45 109","W5","G0",2.3)
	shape("23 98 Q 34 75 48 71 L 56 62 56 34 66 52 75 42 Q 90 17 96 16 Q 91 30 72 52 L 73 59 65 61 Q 62 75 48 76 L 40 98","W7")
	shape("56 43 65 50 Q 64 64 50 69 Q 60 56 56 43","W4")
	shape("76 54 Q 88 46 100 47 L 100 51 80 59","W7")
	line("55 39 64 48 66 54","G3",1.3)
	line("100 54 91 60 81 60 76 57 68 58","G2",2.,.8)
	line("82 61 Q 76 69 72 68 L 67 63","G2",1.7)
	line("86 69 79 68 73 73 65 72","G2",1.7)
	line("58 76 Q 52 82 44 83","G3",1.8,.5)
	shape("7 99 Q 19 82 31 78 L 51 92 57 113 28 121 8 114","T3","N0",2.2)
	shape("9 103 25 86 30 94 23 111 45 106 31 118 14 112","T5")
	shape("25 82 38 73 55 82 63 98 57 111 49 98","N2","N0")
	line("26 83 46 96 54 108","G5",2.6,.7)
	line("36 81 48 91","T5",2.,1.)
	bead(46,89,4.4,"R")
	streak("82 39 C 68 43 73 31 84 27 Q 100 20 106 26 Q 116 36 86 38",4.1,"G0","G4","G7")
	streak("75 48 C 98 45 111 27 119 18",3.5,"R1","R5","G6")
	streak("13 44 C 10 67 59 62 74 40",4.6,"G1","G5","G7")
	line("22 56 Q 55 73 85 38","R4",1.5,.4)
	sparkle(111,14,.607)
	sparkle(28,71,.481)

func tail_afterimage():
	# The runner recedes left into torn silk, while the blade peels off to the right.
	shape("31 46 Q 42 29 69 36 C 82 35 93 43 115 28 Q 102 50 80 46 Q 92 50 106 47 Q 91 60 67 54 L 69 58 53 48","P2","N0",2.)
	shape("51 40 Q 74 34 89 43 L 103 39 Q 92 50 69 44 L 73 48","P4")
	shape("27 40 Q 14 48 14 64 L 21 65 Q 17 80 29 86 L 27 76 Q 40 90 69 80 Q 50 77 48 67 L 70 69 Q 56 64 51 49","N1","N0",2.)
	shape("27 57 Q 22 74 35 80 L 33 71 Q 46 84 57 78 L 46 71 39 56","P4")
	shape("10 48 29 23 40 19 Q 51 25 65 30 Q 43 41 10 48","P2","N0",2.2)
	shape("16 43 32 25 44 26 39 29 52 29 26 36","P5")
	line("12 46 35 37 62 30","I6",2.)
	shape("24 45 Q 50 39 62 28 Q 71 23 83 28 Q 104 30 119 12 Q 114 38 86 34 Q 72 32 64 38 L 52 45 30 52","R3","R0")
	line("42 43 Q 66 27 77 31 Q 101 34 115 20","R6",2.4,.2)
	streak("100 64 Q 73 81 33 72 Q -2 66 12 48",4.6,"P1","P4","P6")
	streak("8 78 Q 28 101 70 98",6.6,"I1","I4","I6")
	line("14 90 40 101","T4",2.6,.4)
	streak("48 43 Q 103 50 119 84",4.8,"T2","T4","T6")
	line("78 53 100 61 113 73","I7",1.8,.4)
	save(54,62,34)
	shape("-33 -2 -29 -6 -6 -4 5 -7 4 6 -30 6","N2","N0",2.)
	line("-29 -4 -5 -4","G5",2.2)
	for i in 3:
		save(-26+i*6,0)
		line("0 3 3 -3","G5",1.5)
		restore()
	shape("0 -9 39 -11 78 0 38 11 0 9","I3","N0",2.4)
	shape("4 -7 39 -9 76 0 36 -1 11 -2","I7")
	shape("16 2 38 5 74 0 40 9 10 8","T5")
	shape("8 1 31 -1 77 0 24 4","I6")
	line("14 1 64 0","N3",2.,.4)
	shape("8 -19 6 -9 14 -3 12 7 4 9 10 20 -1 16 -7 7 -6 -8 0 -14","G4","G0",2.)
	line("7 -16 2 -8 8 -3 4 5 1 9 8 17","G7",2.3)
	bead(3,0,5.3,"R")
	bead(-30,0,4.3,"T")
	restore()
	sparkle(94,96,.647)
	shape("23 99 Q 29 113 53 109 Q 39 108 32 102","P4","N0")
