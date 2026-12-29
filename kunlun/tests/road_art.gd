extends "res://tests/pixel_land.gd"
## Original pixel clusters with a shared footline. The fawn is animated frame by frame.
func stroke(points:Array,col:int):
	for i in range(1,points.size()):
		line(points[i-1][0],points[i-1][1],points[i][0],points[i][1],col)
func brushline(points:Array,rad:float,col:int):
	for i in range(1,points.size()):
		var a=Vector2(points[i-1][0],points[i-1][1])
		var b=Vector2(points[i][0],points[i][1])
		var n=maxi(1,ceili(a.distance_to(b)))
		for j in n+1:
			var q=a.lerp(b,float(j)/n)
			oval(q.x,q.y,rad,rad,col)

func hoof(x:float,dx:float,height:float,front:bool,distant:bool):
	var knee=dx*.43+(1.5 if front else -1.5)*height
	var upper=[[x,18],[x-knee*.49,14],[x+knee,8.+height*2.]]
	var lower=[upper.back(),[x+dx,2.+height*2.],[x+dx+1,1.+height*2.]]
	brushline(upper,1.63,1)
	brushline(lower,.84,1)
	brushline(upper,1.04,7 if distant else 11)
	stroke(lower,6 if distant else 10)
	rect(x+dx-1.,height*2.,4,2,1)

func fawn(frame:int):
	start("fawn",72,66,62)
	var phase=frame*PI/4.
	var rise=roundi(absf(sin(phase))*1.186)
	for j in [1,-1]:
		var f=phase+PI*.7*j
		hoof(j*10.,sin(f)*4.8,maxf(0.,cos(f)),j>0,true)
	# Chest and hindquarters are separate volumes joined by the rib cage.
	oval(0,20+rise,14,7,0)
	oval(-9,20+rise,7,8,1)
	oval(-1,21+rise,13,6,8)
	oval(-9,21+rise,6,6,10)
	oval(-7,22+rise,6,5,12)
	oval(3,22+rise,9,5,11)
	oval(7,18+rise,5,3,20)
	for j in [1,-1]:
		var f=phase+PI*.7*j+PI
		hoof(j*10.,sin(f)*5.73,maxf(0.,cos(f)),j>0,false)
	poly([[-13,23],[-22,28+rise],[-19,22],[-12,19]],1)
	poly([[-12,23],[-20,26+rise],[-16,22],[-13,21]],13)
	poly([[6,24],[11,37],[14,40],[20,37],[16,23],[12,16],[6,15]],1)
	poly([[6,24],[12,36],[17,38],[16,27],[11,17],[6,18]],11)
	poly([[9,21],[14,34],[16,32],[15,26],[10,18]],13)
	var lean=roundi(cos(phase)*1.09)
	for side in [1,-1]:
		var horn=[[14+lean,39],[14+lean+side*4,46],[11+lean+side*8,50],[11+lean+side*8,55],[10+lean+side*11,59]]
		brushline(horn,1.,23)
		stroke(horn,28)
		stroke([[14+lean+side*4,46],[16+lean+side*5,51],[17+lean+side*5,54]],27)
		stroke([[11+lean+side*8,51],[10+lean+side*13,54],[10+lean+side*14,57]],27)
	poly([[11,36],[4,40],[1,45],[8,44],[13,39]],1,1.,lean)
	poly([[11,38],[4,41],[3,44],[8,42],[11,40]],10,1.,lean)
	poly([[11,39],[17,42],[21,40],[25,36],[29,35],[27,31],[23,30],[14,32],[11,36]],0,1.,lean)
	poly([[12,38],[17,41],[21,39],[24,35],[27,35],[26,32],[21,32],[16,34],[12,35]],11,1.,lean)
	poly([[16,40],[20,40],[26,34],[24,34],[18,37],[12,37]],13,1.,lean)
	rect(18+lean,35,3,2,1)
	dot(20+lean,36,28)
	line(24+lean,32,26+lean,32,5)
	for pt in [[-8,22],[-5,23],[-9,20],[1,24],[5,23]]:dot(pt[0],pt[1]+rise,26)
	brushline([[10,32],[9,30],[13,27],[16,26]],1.,30)
	stroke([[10,32],[10,30],[14,27],[16,26]],34)
	poly([[9,30],[3,29],[-3,31],[-13,32],[-7,31],[1,27],[7,27],[11,29]],31,1.,0.,sin(phase)*1.7)
	oval(16,24,2,2,22)
	oval(16,25,1,1,27)

func lingzhi():
	start("lingzhi",42,38,35)
	brushline([[-9,1],[0,1],[3,0],[10,1]],1.,14)
	brushline([[-4,2],[-4,5],[4,12],[1,20]],2.,1)
	brushline([[-4,3],[-4,6],[4,12],[1,20]],1.,26)
	poly([[-14,17],[-13,22],[-8,26],[-3,27],[1,25],[8,26],[13,22],[15,17],[14,14],[8,13],[3,16],[-4,14],[-11,14]],1)
	poly([[-13,18],[-11,22],[-6,25],[-2,26],[2,24],[8,25],[13,21],[14,17],[12,15],[7,15],[3,17],[-5,15],[-11,15]],27)
	poly([[-12,19],[-9,23],[-3,25],[2,23],[7,24],[12,21],[13,18],[11,16],[6,17],[3,19],[-6,16],[-11,17]],31)
	stroke([[-10,20],[-5,22],[3,21],[8,22],[11,20]],34)
	stroke([[-9,19],[-4,20],[1,20],[8,18]],30)
	for i in [-1,1]:
		poly([[0,0],[5,9],[15,11],[12,5],[6,3]],15,i)
		poly([[0,1],[6,7],[14,10],[9,6]],19,i)
		line(i*3,3,i*11,8,20)
	for pt in [[0,30],[-15,25],[17,15],[-17,11]]:
		line(pt[0],pt[1]-2,pt[0],pt[1]+2,28)
		line(pt[0]-1,pt[1],pt[0]+1,pt[1],13)

func banner():
	start("pennant",42,65,62)
	brushline([[-5,0],[-5,56]],1.,1)
	line(-4,0,-4,56,26)
	poly([[-4,49],[6,48],[12,51],[18,50],[16,41],[19,21],[10,23],[7,16],[0,22],[-4,20]],1)
	poly([[-3,48],[5,47],[12,50],[17,49],[15,41],[17,23],[10,25],[6,19],[2,24],[-3,23]],30)
	poly([[-1,46],[6,45],[10,47],[10,26],[6,22],[3,26],[-1,25]],32)
	stroke([[1,35],[6,42],[12,35],[6,28],[1,35]],27)
	oval(6,35,2,3,28)
	oval(-5,55,3,4,22)
	oval(-5,56,2,3,27)
	line(-13,51,18,53,1)
	line(-13,52,18,54,26)
	stroke([[-8,51],[-13,36],[-11,21]],31)

func _initialize():
	for c in TINT:colors.append(Color(c))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/trials"))
	var strip=Image.create(72*8,66,false,Image.FORMAT_RGBA8)
	for i in 8:
		fawn(i)
		strip.blit_rect(canvas,Rect2i(0,0,72,66),Vector2i(i*72,0))
	strip.save_png("res://assets/trials/fawn.png")
	lingzhi()
	canvas.save_png("res://assets/trials/lingzhi.png")
	banner()
	canvas.save_png("res://assets/trials/pennant.png")
	print("PASS field props")
	quit()
