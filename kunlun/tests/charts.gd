extends SceneTree
## Author these maps from the same masks queried by the step/collision systems.
const Layout=preload("res://scripts/district_layout.gd")
const Valley=preload("res://scripts/valley.gd")
const W=370
const H=260
const SCALE=preload("res://scripts/map_labels.gd").SCALE*.5
const MID=Vector2(W*.5,H*.5)
const LAND=[Color("dde6e0"),Color("d6e0c9"),Color("ede2cb"),Color("e5e8d2"),Color("d1dfdc"),Color("d5e1e0")]
const WOOD=[Color("9eb9b0"),Color("89ad8b"),Color("c79f78"),Color("95b094"),Color("90a6a1"),Color("9dafae")]
const CANAL=[Color("93bdce"),Color("77acaf"),Color("88aba8"),Color("77adae"),Color("779eaa"),Color("8bb4ca")]
const BANK=Color("658d94")
const PATH=Color("f3e9c9")
const SHADE=Color("344f59")
const GOLD=Color("af8951")
var land=Valley.new()
var map=Layout.new()
var image:Image
var rng=RandomNumberGenerator.new()

func dab(pos:Vector2,color:Color,tint:float=1.):
	var x=roundi(pos.x)
	var y=roundi(pos.y)
	if x<0 or y<0 or x>=W or y>=H:return
	image.set_pixel(x,y,image.get_pixel(x,y).lerp(color,tint))

func stroke(a:Vector2,z:Vector2,c:Color,k:float):
	var l=maxi(1,ceili(a.distance_to(z)))
	for i in range(l+1):dab(a.lerp(z,float(i)/l),c,k)

func mountain(pt:Vector2,height:float):
	var a=pt+Vector2(0.,-height)
	for j in range(-16,16):
		var t=float(j)/16.
		var y=-height*maxf(0.,1.-absf(t))*(.91+.084*sin(t*31.)+.14*sin(t*6.22))
		var x=t*height*.96
		var here=pt+Vector2(x,y)
		stroke(here,pt+Vector2(x,0.),SHADE,.035 if t<0 else .07)
		if j>-16:stroke(a,here,SHADE,.218 if t>0 else .114)
		a=here

func build(j:int):
	rng.seed=5381+j*273
	var zone=[]
	for y in H:
		var row=[]
		for x in W:row.append(map.zone_at(j,(Vector2(x,y)-MID)/SCALE))
		zone.append(row)
	image=Image.create(W,H,false,Image.FORMAT_RGB8)
	for y in H:
		for x in W:
			var q=zone[y][x]
			var left=zone[y][maxi(0,x-1)]
			var up=zone[maxi(0,y-1)][x]
			var c=LAND[j]
			match q:
				Layout.ROAD:c=PATH
				Layout.SHALLOW:c=CANAL[j].lerp(LAND[j],.51)
				Layout.RIVER:c=CANAL[j]
				Layout.GROVE:c=WOOD[j].lerp(LAND[j],.37)
				Layout.ALTAR:c=GOLD.lerp(LAND[j],.73)
				Layout.BRIDGE:c=GOLD
			if left!=q or up!=q:c=c.lerp(BANK,.285 if q!=Layout.GROVE else .126)
			var n=.006*rng.randfn(.0,1.)+.006*sin((x+y*.47)*.114)
			if q in [2,3] and (y%5==1 and sin(x*.28+y*1.58)>.873):n+=.082
			if maxf(absf(x-MID.x)/SCALE.x,absf(y-MID.y)/absf(SCALE.y))>land.LIMIT:c=c.lerp(SHADE,.16)
			image.set_pixel(x,y,c+Color(n,n,n,.0))
	for point in land.pillars:
		var here=MID+point.p*SCALE
		if point.kind in ["cedar","plum","canopy","bamboo"]:
			var h=2.+rng.randf()*3.
			stroke(here,here-Vector2(.0,h),SHADE,.37)
			for sign_ in [-1.,1.]:stroke(here+Vector2(sign_*h*.39,-1.),here-Vector2(.0,h),WOOD[j].lerp(SHADE,.59),.619)
		elif point.kind=="lamp":dab(here,GOLD,.89)
		else:
			var width=clampf(point.radius*1.49,.6,4.3)
			for i in range(-floori(width),floori(width)+1):
				var d=sqrt(maxf(0.,width*width-i*i))
				stroke(here+Vector2(-d,i*.71),here+Vector2(d,i*.71),SHADE,.166 if i<=0 else .236)
	for i in 27:
		var pos=Vector2(rng.randf_range(9.,W-9.),rng.randf_range(12.,H-12.))
		var value=zone[int(pos.y)][int(pos.x)]
		if value in [0,4]:mountain(pos,14.+rng.randf()*10.)
	var bridge=MID+land.BRIDGE*SCALE
	for i in range(-9,10,2):stroke(bridge+Vector2(-7.,i),bridge+Vector2(7.,i),PATH,.827)
	for n in [-7.,7.]:stroke(bridge+Vector2(n,10.),bridge+Vector2(n,-10.),SHADE,.617)
	var name="res://assets/seasons/chart%d.png"%j
	assert(image.save_png(name)==OK)
	print(j," chart ",image.get_size())

func _initialize():
	for j in 6:build(j)
	quit()
