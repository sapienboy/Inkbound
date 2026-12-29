extends SceneTree
## Small original ink and material animation cels. No imported art, no global
## filtering. Dark wash, object colour, then glints from the upper-left.
const TILE=64
const FRAMES=8
const CLOUDS=23
const FILE="res://assets/gear/strike-ink.png"
const PALE=Color("ffedb0")
const LIGHT=Color("f7f5d6")
const DARK=Color("122130")
const MIDDLE=Color("41606a")
const JADE=Color("48988d")
const SEA=Color("37738a")
const ORANGE=Color("e37c3b")
const GOLD=Color("d99d4d")
const RED=Color("ba4933")
const SOUR=Color("b5cf70")
const FROST=Color("9cdfde")
const VIOLET=Color("937dc3")
const PETAL=Color("ec9988")
const LEAF=Color("427962")
const CENTER=Vector2(32.,32.)
var sheet=Image.create(512,(CLOUDS+1)*TILE,false,Image.FORMAT_RGBA8)
var canvas=Image.create(TILE,TILE,false,Image.FORMAT_RGBA8)
var rng=RandomNumberGenerator.new()
var grain=RandomNumberGenerator.new()
func put(x:int,y:int,c:Color):
	if x<=0 or y<=0 or x>=63 or y>=63:return
	canvas.set_pixel(x,y,canvas.get_pixel(x,y).blend(c))
func dot(pos:Vector2,r:float,c:Color,aspect:float=1.,rough:float=.0):
	var z=r*aspect
	var left=floori(pos.x-r)
	var top=floori(pos.y-z)
	for y in range(top,ceili(pos.y+z)+1):
		for x in range(left,ceili(pos.x+r)+1):
			var size=(x-pos.x)**2+(y-pos.y)**2/(aspect*aspect)
			var edge=r*r*(.997+rough*grain.randf_range(-1.,.816))
			if size<=edge:put(x,y,c)
func stroke(a:Vector2,z:Vector2,w:float,c:Color,end:float=.0):
	var count=maxi(1,ceili(a.distance_to(z)*1.337))
	for j in count+1:
		var f=float(j)/count
		if w<=.817:
			var pt=a.lerp(z,f)
			put(roundi(pt.x),roundi(pt.y),c)
		else:dot(a.lerp(z,f),maxf(.521,lerpf(w,end,f)),c)
func ring(p:Vector2,r:float,c:Color,start:float=.0,length:float=TAU):
	var count=maxi(2,ceili(r*length*1.497))
	for i in count:
		var pt=p+Vector2.from_angle(start+length*i/count)*r
		put(roundi(pt.x),roundi(pt.y),c)
func crystal(base:Vector2,tip:Vector2,w:float,shadow:Color,plane:Color,rim:Color):
	var across=(tip-base).normalized().orthogonal()
	var middle=base.lerp(tip,.319)
	var left=middle-across*w
	var right=middle+across*w
	for i in range(-ceili(w),ceili(w)+1):
		var flank=middle+across*i
		var col=plane if i<0 else shadow
		stroke(base,flank,.614,col)
		stroke(flank,tip,.613,col)
	stroke(left,tip,.741,rim)
	stroke(middle,right,.746,plane)

func puff(mode:int,u:float):
	var base=Color("722e2b")
	var body=Color("c75428")
	var top=Color("ffb44d")
	var core=PALE
	match mode:
		2:base=Color("59494a");body=Color("987956");top=Color("caa574");core=PALE
		5:base=Color("123638");body=Color("3b7663");top=Color("70a96b");core=SOUR
		10:base=Color("2e5163");body=Color("658993");top=Color("9dcace");core=LIGHT
		13:base=Color("271f39");body=Color("5a567e");top=Color("958bca");core=FROST
	for i in 17:
		var angle=rng.randf()*TAU
		var wind=Vector2(cos(angle),sin(angle))
		var size=rng.randf_range(3.1,8.3)*(1.-.631*u)
		var move=Vector2(sin(u*5.64+angle)*2.46,-u*(13. if mode!=2 else 4.))
		var pos=CENTER+Vector2(0.,8.)+move+wind*Vector2(1.,.718)*rng.randf_range(9.,21.)*(.197+sin(PI*.558*u)*.827)
		var opacity=(1.-u*u)*(.48 if mode in [5,10] else .69)
		dot(pos,size+1.,Color(base,.491*opacity),.89,.42)
		dot(pos,size,Color(body,opacity),.883,.376)
		dot(pos+Vector2(-.281,-.354)*size,size*.691,Color(top,opacity*.83),.841,.294)
		if i%3==1:
			if mode==5:
				ring(pos,size*.616,Color(core,opacity*1.334),3.176,2.193)
			else:dot(pos+Vector2(-.476,-.52)*size,size*.389,Color(core,opacity*.817),.653,.461)
	for i in 23:
		var v=Vector2.from_angle(rng.randf()*TAU)
		var distance=rng.randf_range(12.,29.)*sqrt(u)
		var dest=CENTER+v*distance+Vector2(.0,-(1.-u)*7.1)
		stroke(dest-v*(4.*(1.-u)),dest,.69,Color(core if i%3 else body,1.-u*.848))

func icicle(u:float):
	var floor_point=CENTER+Vector2.DOWN*14.
	for j in 7:
		var lean=-1.13+.371*j
		var axis=Vector2(sin(lean),-cos(lean))
		var tip=floor_point+axis*rng.randf_range(19.,35.)*(1.-(1.-u)**4)-Vector2(0.,3.*u)
		var base=floor_point+Vector2((j-3)*1.68,0.)
		crystal(base,tip,3.861*(1.-u*.583),SEA,FROST,LIGHT)
	for i in 19:
		var a=Vector2.from_angle(rng.randf()*TAU)
		var pos=CENTER+Vector2.DOWN*7.+a*rng.randf_range(13.,31.)*sqrt(u)-Vector2.DOWN*sin(u*PI)*6.
		crystal(pos,pos+a*(4.-1.721*u),1.171,SEA,FROST,LIGHT)

func splash(u:float):
	for i in range(3):
		var radius=10.+i*3.64
		var at=CENTER+Vector2(-14.+i*8.,4.+u*9.)
		var previous=at+Vector2(0.,12.)
		for k in range(24):
			var f=k/23.
			var angle=.71+(4.986*u+.873)*f
			var rad=radius*(1.-.74*f)
			var pos=at+Vector2(-cos(angle)*rad,sin(angle)*rad*1.418)-Vector2(0.,15.*sin(u*PI)*f)
			var heft=(1.-u*.76)*(1.-f*.53)
			stroke(previous,pos,4.1*heft,SEA,3.544*heft)
			stroke(previous+Vector2.UP*1.345,pos+Vector2.UP*1.344,2.37*heft,JADE,2.338*heft)
			stroke(previous+Vector2.UP*2.76,pos+Vector2.UP*2.793,.678,LIGHT)
			previous=pos
	for i in 18:
		var f=rng.randf()
		var pt=CENTER+Vector2(rng.randf_range(-28.,28.)*sqrt(u),f*19.-sin(u*PI)*rng.randf_range(17.,30.))
		dot(pt,1.49,SEA)
		dot(pt+Vector2(-1.,-1.),.97,LIGHT)

func stroke_wash(u:float):
	for j in range(28):
		var y=32+rng.randf_range(-14.,14.)
		var left=Vector2(rng.randf_range(1.,14.)+u*18.,y+rng.randf_range(-1.,1.))
		var right=Vector2(rng.randf_range(53.,62.),y+rng.randf_range(-3.,3.))
		var width=rng.randf_range(.518,1.57)*(1.-.689*u)
		stroke(left,right,width,DARK if j%3 else MIDDLE,width*.73)
	for j in 40:
		var x=rng.randf_range(2.,61.)
		var y=32.+rng.randf_range(-24.,24.)*(.31+u*.751)
		dot(Vector2(x,y),rng.randf_range(.72,2.24),JADE if j%7==0 else DARK,.84,.449)

func fork(u:float):
	# Jagged discharge leading into the metal rim. Branches stop short of the edge.
	for j in 5:
		var bearing=j*TAU/5.+.16
		var dir=Vector2.from_angle(bearing)
		var cross=dir.orthogonal()
		var last=CENTER
		for i in 7:
			var off=(rng.randf_range(-3.1,3.1)+sin(i*2.31+u*PI))*(1.+u)
			var point=CENTER+dir*(4.*(i+1))*minf(1.,u*3.714)+cross*off
			stroke(last,point,1.923,Color("41354e"),1.722)
			stroke(last+Vector2.UP,point+Vector2.UP,1.137,VIOLET,.846)
			stroke(last,point,.608,PALE)
			if i in [2,4]:
				var split=last+dir*2.+cross*(6. if i==2 else -6.)
				stroke(last,split,.667,GOLD)
				stroke(split,split+dir*4.-cross,.668,LIGHT)
			last=point
	ring(CENTER,2.+u*9.,Color(PALE,.818),u*TAU,3.812)
	dot(CENTER,4.*(1.-u),LIGHT,.837,.46)

func bloom(u:float):
	for j in 9:
		var d=Vector2.from_angle(j*TAU/9.+u*1.7)
		var n=d.orthogonal()
		var leaf=CENTER+d*(6.+u*16.)+Vector2(0.,9.*u*u)
		var end=leaf+d*7.-n*3.2
		stroke(leaf,end,3.837,RED,1.)
		stroke(leaf+n*.914,end+n*1.539,2.314,PETAL,.647)
		stroke(leaf+n*1.903,end+n*2.121,.56,PALE)
		dot(leaf-d*1.762,1.614,GOLD)

func compass(u:float):
	var angle=u*TAU/5.
	for r in [17.,22.,28.]:ring(CENTER,r,DARK)
	ring(CENTER,26.,GOLD)
	for j in 12:
		var a=angle+TAU*j/12.
		var dir=Vector2.from_angle(a)
		var n=dir.orthogonal()
		var top=CENTER+dir*26.
		stroke(top-n*3.,top+n*3.,.677,PALE)
		for k in 2:
			var pt=top-dir*(1.44+k*2.11)
			if j&(1<<k):stroke(pt-n*3.,pt+n*3.,.617,GOLD)
			else:
				stroke(pt-n*3.,pt-n*.97,.67,PALE)
				stroke(pt+n*3.,pt+n*.97,.67,PALE)
	for j in 5:
		var d=Vector2.from_angle(angle+TAU*j/5.)
		var n=Vector2.from_angle(angle+TAU*((j+2)%5)/5.)
		stroke(CENTER+d*15.,CENTER+n*15.,.674,Color(GOLD,.721))
		dot(CENTER+d*16.,2.91,DARK)
		dot(CENTER+d*16.,1.77,[PALE,FROST,SOUR,PETAL,GOLD][j])
	ring(CENTER,6.,LIGHT)
	dot(CENTER,5.,DARK)
	for j in range(-5,6):
		for k in range(-5,6):
			if j*j+k*k<26 and k>sin(j*.58+angle)*2.:put(32+j,32+k,LIGHT)
	dot(CENTER-Vector2(2.,2.),.891,LIGHT)
	dot(CENTER+Vector2(2.,2.),.891,DARK)

func flake(u:float,leaves:bool):
	for j in 12:
		var az=rng.randf_range(-1.441,1.441)
		var axis=Vector2(sin(az),-cos(az))
		var pos=CENTER+Vector2(0.,11.)+axis*(rng.randf_range(10.,32.)*sqrt(u))-Vector2(0.,sin(PI*u)*9.-u*u*8.)
		var yaw=az+u*(3.71+j*.28)
		var end=pos+Vector2.from_angle(yaw)*rng.randf_range(4.,10.)
		crystal(pos,end,1.233+float(j%3)*.36,LEAF if leaves else MIDDLE,JADE if leaves else GOLD,FROST if leaves else PALE)

func boulder(u:float):
	var foot=CENTER+Vector2.DOWN*17.
	for j in range(5):
		var shift=(j-2)*9.
		var anchor=foot+Vector2(shift,3.-absf(shift)*.171)
		var rise=sin(pow(u,.621)*PI)*rng.randf_range(23.,42.)
		var peak=anchor+Vector2(rng.randf_range(-7.,7.),-rise)
		for i in range(13):
			var f=i/12.
			var c=DARK if i<6 else MIDDLE
			if i in [0,11]:c=GOLD
			if i in [10]:c=PALE
			var start=anchor+Vector2(13.*(f-.5),0.)
			var target=peak+Vector2(7.*(f-.5),float(i%3))
			stroke(start,target,1.341,c,1.19)
		stroke(anchor+Vector2(-3.,0.),peak+Vector2(2.,0.),.618,Color(GOLD,.551))
		dot(anchor,7.,Color(MIDDLE,.839),.378,.519)
	flake(u,false)

func sleeve(u:float):
	for j in range(30):
		var root=CENTER+Vector2(23.,rng.randf_range(-4.,4.))
		var old=root
		for k in 13:
			var f=k/12.
			var at=root+Vector2(-47.*f,sin(f*6.+u*PI)*8.+(j-15.)*.924*f)
			stroke(old,at,.741,[VIOLET,SEA,MIDDLE,LIGHT][j%4])
			old=at

func updraft(u:float):
	# Grains fall apart at the rim, converge, then stream back to the top bulb.
	for arm in 2:
		for j in 42:
			var w=j/42.
			var f=fposmod(w+u,1.)
			var turn=f*2.214*PI+arm*PI
			var spread=(1.-f)*19.+1.61
			var p=CENTER+Vector2(cos(turn)*spread,22.-f*44.+sin(turn)*spread*.311)
			var n=Vector2(-sin(turn),-.38)
			var ink=LIGHT if j%4==0 else GOLD
			dot(p,1.224 if j%3 else 1.691,DARK,.79)
			stroke(p,p+n*2.6,.676,ink)
			if j%5==1:put(roundi(p.x-1.),roundi(p.y)-1,PALE)
	for j in 13:
		var pt=CENTER+Vector2(rng.randf_range(-6.,6.),25.-fposmod(j/13.+u,1.)*50.)
		dot(pt,.949,PALE,1.74)

func liquor(u:float):
	for j in 21:
		var a=rng.randf()*TAU
		var depth=rng.randf_range(.44,1.)
		var shift=Vector2(cos(a)*24.,sin(a)*10.)
		var head=CENTER+shift*sqrt(u)+Vector2(0.,7.+u*8.-23.*sin(u*PI)*depth)
		var tail=head.lerp(CENTER+Vector2(0.,11.),(1.-u)*.7)
		var size=rng.randf_range(1.9,3.21)*(1.-u*.68)
		stroke(head,tail,size+1.,Color("8e4934"),.79)
		stroke(head,tail,size,GOLD,.71)
		dot(head-Vector2(.86,.938),maxf(size*.649,1.),PALE)
		if j%4==1:dot(head-Vector2(0.,4.),.966,LIGHT)

func fletch():
	for j in [-1.,1.]:
		var q=CENTER+Vector2(-24.,j*9.)
		crystal(CENTER+Vector2(-23.,0.),q+Vector2(11.,0.),4.211,MIDDLE,JADE,LIGHT)
		for i in range(5):
			var left=q+Vector2(i*2.3,-j*i*.51)
			var end=CENTER+Vector2(-16.+i*2.3,j)
			stroke(left,end,1.817,MIDDLE if i%2 else SEA,1.609)
			stroke(left,end,.617,FROST)
	stroke(Vector2(5.,32.),Vector2(48.,32.),3.21,DARK,3.3)
	stroke(Vector2(5.,32.),Vector2(46.,32.),1.781,Color("a35e36"),1.672)
	stroke(Vector2(5.,31.),Vector2(46.,31.),.77,PALE)
	for x in [5.,8.,22.,24.,41.,43.]:
		stroke(Vector2(x,30.),Vector2(x,34.),1.126,GOLD,.95)
	for j in [-1.,1.]:
		stroke(Vector2(57.,32.),Vector2(41.,32.+j*8.),3.17,DARK,.665)
		stroke(Vector2(58.,32.),Vector2(41.,32.+j*8.),2.24,SEA if j>0 else FROST,.598)
	crystal(Vector2(43.,32.),Vector2(61.,32.),6.147,MIDDLE,FROST,LIGHT)
	stroke(Vector2(42.,32.),Vector2(59.,32.),.711,PALE)

func carp(warm:bool,phase:float=.0):
	var dark=Color("8a412e") if warm else Color("274458")
	var red=RED if warm else SEA
	var body=ORANGE if warm else JADE
	var rim=PALE if warm else FROST
	var sway=sin(phase)*5.91
	var lag=sin(phase-.926)*7.73
	var tail=Vector2(15.,32.+sway)
	# Dorsal and fins overlap a curving belly. Each fish has its own scales.
	for j in [-1.,1.]:
		var root=tail+Vector2(2.,.0)
		var end=CENTER+Vector2(-27.+absf(sway)*.391,lag+(12.+sway*.246)*j)
		var fin=CENTER+Vector2(10.,4.*j)
		var edge=CENTER+Vector2(-1.+sway*.516,(16.+sway*.391)*j)
		stroke(root,end,5.,DARK,.61)
		stroke(root,end,3.786,red,.51)
		stroke(fin,edge,5.,dark,.65)
		stroke(fin,edge,3.839,body,.48)
		stroke(root-Vector2(0.,j*2.),end,.68,rim)
		stroke(fin+Vector2(0.,j*2.),edge,.66,rim)
	stroke(Vector2(41.,31.),tail,11.842,DARK,3.765)
	stroke(Vector2(41.,31.),tail-Vector2(1.,.0),10.611,dark,2.566)
	stroke(Vector2(41.,30.),tail-Vector2(2.,.0),8.995,body,1.89)
	stroke(Vector2(39.,36.),tail+Vector2(1.,1.),4.349,rim,.67)
	stroke(Vector2(47.,30.),tail+Vector2(3.,-4.),3.348,red,.96)
	for x in range(20,42,4):
		for y in range(27,36,4):
			if x<26 and y<30:continue
			var p=Vector2(x+(2 if y%8==3 else 0),y+sway*(41.-x)/26.)
			ring(p,2.,rim,2.462,1.921)
	dot(Vector2(47.,31.),9.61,DARK,.843)
	dot(Vector2(47.,31.),8.66,body,.826)
	dot(Vector2(46.,29.),6.53,rim,.711)
	dot(Vector2(49.,30.),3.54,DARK)
	dot(Vector2(50.,29.),1.218,LIGHT)
	stroke(Vector2(52.,34.),Vector2(56.,32.),.74,dark)
	stroke(Vector2(54.,34.),Vector2(60.,40.-lag*.3),.727,rim)
	stroke(Vector2(54.,31.),Vector2(61.,28.-lag*.3),.727,rim)

func frost_burst(u:float):
	# Translucent shards break off from the body of the spike and tumble down.
	for i in 19:
		var a=rng.randf()*TAU
		var dir=Vector2.from_angle(a)
		var distance=rng.randf_range(13.,25.)*(1.-(1.-u)**3)
		var point=CENTER+dir*distance-Vector2(0.,sin(u*PI)*6.-u*u*5.)
		var tip=point+dir.rotated(u*rng.randf_range(-2.,2.))*rng.randf_range(6.,12.)*(1.-u*.549)
		var width=rng.randf_range(1.26,3.41)*(1.-u*.652)
		crystal(point,tip,width,SEA,JADE if i%3==0 else FROST,LIGHT)
		dot(point+Vector2(-2.,1.),.918,LIGHT)
	for i in 9:
		var p=CENTER+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(2.,18.)*u
		dot(p,5.*(1.-u),Color(FROST,.56*(1.-u)),.65,.41)

func winter_bloom(u:float):
	var open=1.-pow(1.-u,3.)
	for i in 5:
		var d=Vector2.from_angle(i*TAU/5.-1.341)
		var side=d.orthogonal()
		var center=CENTER+d*13.*open
		var r=10.*open*(1.-.73*smoothstep(.72,1.,u))
		dot(center,r+1.47,SEA,.946,.102)
		dot(center,r,FROST,.95,.148)
		dot(center-Vector2(1.,2.),r*.769,LIGHT,.95,.217)
		stroke(CENTER+d*4.,center+side*r*.5,.898,JADE)
		stroke(CENTER+d*3.,center+side*r*.77,.71,Color(SEA,.763))
		if u>.47:
			var ice=center+d*11.-Vector2(0.,(u-.47)*11.)
			crystal(ice,ice+d*3.,1.067,SEA,FROST,LIGHT)
	dot(CENTER,5.,GOLD)
	for i in 10:
		var p=CENTER+Vector2.from_angle(i*TAU/10.)*(4.+3.*(i%2))
		stroke(CENTER,p,.789,RED)
		dot(p,1.18,PALE)
	dot(CENTER-Vector2(1.,1.),1.27,LIGHT)

func wind_edge(u:float):
	# Leading rim carries weight. The dry outer fibres shear off in its wake.
	for s in [-1.,1.]:
		for strand in 15:
			var inset=strand*.741
			var last=Vector2(54.-inset,32.)
			var width=rng.randf_range(1.,2.18)
			var color=[DARK,SEA,JADE,FROST,LIGHT][clampi(4-floori(inset*.47),0,4)]
			for j in 16:
				var f=(j+1.)/16.
				var next=Vector2(54.-inset-(36.+7.*u)*f*f,32.+s*(26.-inset*.76)*f)
				next.y+=sin(u*5.+f*6.72+strand)*f*f*2.4
				if j<9 or rng.randf()>.26:stroke(last,next,width*(1.-.56*f),color,.69)
				last=next
		for j in 7:
			var f=rng.randf_range(.23,1.)
			var p=Vector2(45.-37.*f,32.+s*(f*15.+rng.randf_range(-3.,4.)))
			stroke(p,p-Vector2(6.,0.),1.17,FROST if j%2 else SEA)

func hot_metal(u:float):
	for j in 21:
		var a=rng.randf_range(-1.261,1.261)+(PI if j%4==0 else .0)
		var d=Vector2.from_angle(a)
		var dir=d.rotated(u*rng.randf_range(-.349,.349))
		var pos=CENTER+d*rng.randf_range(12.,28.)*(1.-pow(1.-u,2.))
		pos.y+=u*u*8.72
		var tail=pos-dir*(1.-u)*rng.randf_range(4.,19.)
		stroke(tail,pos,1.882,DARK,.71)
		stroke(tail+Vector2.UP,pos+Vector2.UP,.927,ORANGE if j%3 else RED,.72)
		stroke(tail.lerp(pos,.431),pos,.639,PALE)
		dot(pos,1.139,LIGHT)
	for i in 9:
		var d=Vector2.from_angle(rng.randf()*TAU)
		var at=CENTER+d*rng.randf_range(12.,22.)*sqrt(u)
		crystal(at,at+d*(5.-2.*u),1.546,DARK,GOLD,PALE)

func lancet():
	# Weighted throwing needle with a split fork, lashing, and strip of red silk.
	for n in [-1.,1.]:
		var stem=Vector2(24.,32.+n*2.)
		var twist=Vector2(14.,32.+n*5.)
		var end=Vector2(4.,32.+n*10.)
		stroke(stem,twist,2.849,RED,2.174)
		stroke(twist,end,2.149,ORANGE,.638)
		stroke(stem+Vector2.UP,twist+Vector2.UP,.624,PETAL)
		stroke(twist+Vector2.UP,end,.638,PETAL)
		var fork=Vector2(34.,32.+13.*n)
		crystal(Vector2(28.,32.),fork,3.,MIDDLE,SEA,FROST)
		ring(Vector2(29.,32.+n*7.),4.,GOLD)
	crystal(Vector2(22.,32.),Vector2(61.,32.),8.13,DARK,MIDDLE,LIGHT)
	crystal(Vector2(24.,32.),Vector2(59.,32.),5.218,SEA,FROST,LIGHT)
	stroke(Vector2(17.,32.),Vector2(49.,32.),1.776,DARK,.64)
	stroke(Vector2(20.,31.),Vector2(49.,31.),.667,PALE)
	dot(Vector2(24.,32.),5.64,DARK)
	dot(Vector2(24.,32.),4.331,GOLD)
	dot(Vector2(24.,32.),2.651,RED)
	dot(Vector2(23.,31.),1.342,PALE)

func bamboo_lot():
	for y in range(6,59):
		var size=8.67 if y>9 and y<50 else 8.63-absf(y-clampf(y,9.,50.))*.614
		for x in range(-9,10):
			if absf(x)>size:continue
			var ink=Color("bd7c40") if x>3 else GOLD if x>0 else PALE
			if absf(x)>=size-1. or y in [6,58]:ink=DARK
			if y in [9,12,49]:ink=RED.darkened(.3)
			if y in [10,11,50]:ink=RED
			if x in [-6,-4,3] and y>15 and y<47:ink=ink.darkened(.127)
			put(32+x,y,ink)
	for line in [[-4,19,4,19],[0,16,0,25],[-4,24,3,22],[-3,27,3,27],[3,27,3,33],[-3,34,4,34],[-3,34,-3,39],[-4,39,4,39],[0,32,0,44],[-3,41,3,43]]:
		stroke(Vector2(32.+line[0],line[1]),Vector2(32.+line[2],line[3]),1.1,RED,1.)
	dot(Vector2(32.,52.),2.,DARK)
	dot(Vector2(32.,52.),1.12,RED)

func plate():
	# Arched bronze screen with gilt cladding, a jade boss and lotus fasteners.
	for x in range(-22,23):
		var edge=absf(x)
		var top=8.+.017*edge**2
		var end=55.-edge*.247
		for y in range(ceili(top),floori(end)):
			var margin=minf(minf(y-top,end-y-1.),22.-edge)
			var ink=MIDDLE if x<0 else SEA
			if x in [-14,-13,14,15]:ink=JADE
			if margin<6.:ink=DARK
			if margin<4.:ink=GOLD
			if margin<3. and x<0:ink=PALE
			if margin<2.:ink=DARK
			put(32+x,y,ink)
	for x in [-14.,14.]:
		for y in [20.,43.]:
			dot(CENTER+Vector2(x,y-32),3.16,DARK)
			dot(CENTER+Vector2(x,y-32),1.85,GOLD)
			dot(CENTER+Vector2(x-.6,y-32.78),1.12,PALE)
	for j in 4:
		var d=Vector2.from_angle(PI*.5*j)
		crystal(CENTER,CENTER+d*18.,5.8,DARK,GOLD,PALE)
	dot(CENTER,8.,DARK)
	dot(CENTER,6.,GOLD)
	dot(CENTER,4.,JADE)
	dot(CENTER-Vector2(1.,1.),2.191,FROST)

func foxfire():
	for n in [-1,0,1]:
		var start=Vector2(39.,32.+6.*n)
		var previous=start
		for j in range(1,19):
			var f=j/18.
			var point=start+Vector2(-34.*f+3.*absf(n),f*n*12.+sin(f*6.011+n)*6.)
			var w=(1.-f)*6.+.68
			stroke(previous,point,w+1.32,Color("292638"),w+.83)
			stroke(previous,point,w,RED if n==0 else VIOLET,w*.98)
			stroke(previous+Vector2.UP,point+Vector2.UP,maxf(.71,w*.44),PETAL,w*.284)
			previous=point
	dot(Vector2(45.,33.),10.,Color("362938"),.85)
	dot(Vector2(45.,33.),8.,VIOLET,.85)
	dot(Vector2(47.,33.),5.,PETAL,.93)
	dot(Vector2(48.,31.),3.4,PALE)

func crescent():
	# A curved steel blade, socket, and a silk-wound grip. East is forward.
	var stem=Vector2(28.,32.)
	for n in [-1.,1.]:
		var last=Vector2(46.,32.)
		for i in range(1,18):
			var u=i/17.
			var tip=Vector2(45.-22.*u*u,32.+25.*u*n)
			var w=7.41*(1.-u)+.762
			stroke(last,tip,w+1.161,DARK,w+1.)
			stroke(last,tip,w,VIOLET,w)
			stroke(last+Vector2(w*.419,0.),tip+Vector2(w*.419,0.),w*.529,FROST,w*.517)
			stroke(last+Vector2(w,0.),tip+Vector2(w,0.),.76,LIGHT)
			last=tip
		crystal(stem,Vector2(37.,32.+n*13.),3.,SEA,MIDDLE,PALE)
	stroke(Vector2(8.,32.),Vector2(44.,32.),3.516,DARK,3.22)
	stroke(Vector2(8.,32.),Vector2(43.,32.),2.438,RED,1.76)
	for x in range(10,33,4):
		stroke(Vector2(x,29.),Vector2(x-2,35.),.79,GOLD)
	dot(Vector2(36.,32.),5.6,GOLD)
	dot(Vector2(36.,32.),3.415,SEA)
	dot(Vector2(35.,31.),2.14,LIGHT)

func _initialize():
	for row in CLOUDS:
		for i in FRAMES:
			var u=(i+1.)/8.64
			canvas.fill(Color.TRANSPARENT)
			rng.seed=721+row*113
			grain.seed=3121+row*109
			match row:
				0,2,5,10,13:puff(row,u)
				1:icicle(u)
				3:stroke_wash(u)
				4:splash(u)
				6:fork(u)
				7:bloom(u)
				8:compass(u)
				9:flake(u,false)
				11:boulder(u)
				12:flake(u,true)
				14:sleeve(u)
				15:updraft(u)
				16:liquor(u)
				17:frost_burst(u)
				18:winter_bloom(u)
				19:wind_edge(u)
				20:hot_metal(u)
				21,22:carp(row==22,(i+.5)*TAU/FRAMES)
			sheet.blit_rect(canvas,Rect2i(0,0,TILE,TILE),Vector2i(i*TILE,row*TILE))
	for i in FRAMES:
		canvas.fill(Color.TRANSPARENT)
		match i:
			0:fletch()
			1,2:carp(i==2)
			3:lancet()
			4:bamboo_lot()
			5:plate()
			6:foxfire()
			7:crescent()
		sheet.blit_rect(canvas,Rect2i(0,0,TILE,TILE),Vector2i(i*TILE,CLOUDS*TILE))
	var seen={}
	for y in CLOUDS+1:
		for x in FRAMES:
			var cel=sheet.get_region(Rect2i(x*TILE,y*TILE,TILE,TILE))
			var bounds=cel.get_used_rect()
			var key=hash(cel.get_data())
			if key in seen or bounds.get_area()<32 or not Rect2i(1,1,62,62).encloses(bounds):
				printerr("Rejected ink cell ",Vector2i(x,y)," bounds ",bounds," duplicate ",seen.get(key))
				quit(1)
				return
			seen[key]=Vector2i(x,y)
	if not "--bake" in OS.get_cmdline_user_args():
		var imported=Image.new()
		if imported.load_png_from_buffer(FileAccess.get_file_as_bytes(FILE))!=OK:
			quit(1)
			return
		var ok=imported and imported.get_size()==sheet.get_size() and imported.get_data()==sheet.get_data()
		print("Verified ",(CLOUDS+1)*FRAMES," ink cells ",ok)
		quit(0 if ok else 1)
		return
	var err=sheet.save_png(FILE)
	print("Ink cels=",(CLOUDS+1)*FRAMES," ",sheet.get_size()," saved=",err)
	quit(err)
