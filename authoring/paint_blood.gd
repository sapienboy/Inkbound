extends SceneTree
## Offline data texture. Red is ink density, green is impact time / .32,
## blue selects a dry grain or a tiny wet reflection. No lighting is baked.
const Shape=preload("res://scripts/splatter.gd")
const W=Shape.WIDTH
const H=Shape.HEIGHT
var atlas=Image.create(3*W,4*H,false,Image.FORMAT_RGB8)
var rng=RandomNumberGenerator.new()
var corner=Vector2i.ZERO

func random(lo:float,hi:float)->float:
	return rng.randf_range(lo,hi)

func dot(p:Vector2,rx:float,ry:float,angle:float,density:float,delay:float,shag:float=.19):
	var axis=Vector2.from_angle(angle)
	var side=axis.orthogonal()
	var reach=ceili(maxf(rx,ry)*1.37)+1
	var px=roundi(p.x)
	var py=roundi(p.y)
	for y in range(maxi(py-reach,1),mini(py+reach+1,H-1)):
		for x in range(maxi(px-reach,1),mini(px+reach+1,W-1)):
			var d=Vector2(x,y)-p
			var k=Vector2(d.dot(axis)/rx,d.dot(side)/ry).length()
			if k>1.+random(-shag,shag):continue
			var color=density*(.81+.19*(1.-k*k))
			var place=Vector2i(x,y)+corner
			var old=atlas.get_pixelv(place)
			if old.r>color:continue
			var strength=snappedf(color*random(.894,1.05),.066667)
			var wet=.98 if d.y<-.18 and k<.84 and k>.56 and rng.randf()>.46 else snappedf(random(.03,.74),.18)
			var stamp=delay if old.r==0. else minf(delay,.32*old.g)
			atlas.set_pixelv(place,Color(clampf(strength,.07,1.),snappedf(stamp/.32,.03125),wet))

# A dragged pool with two off-centre lobes, forked strokes and dry bristles.
func pull(a:Vector2,z:Vector2,swirl:float,r:float,delay:float,pigment:float):
	var side=(z-a).normalized().orthogonal()
	var angle=(z-a).angle()
	var n=ceili(a.distance_to(z)*.74)
	for i in n:
		var u=i/float(n)
		var at=a.lerp(z,u)+side*(swirl*u*(1.-u)*4.+random(-.57,.57))
		var w=pow(1.-u,.88)*r*random(.65,1.17)
		if w<.6 and random(.0,1.)>.515:continue
		dot(at,maxf(.82,w*1.32),maxf(.47,w),angle,pigment,delay+.087*u,.27)

func swash(row:int):
	corner=Vector2i(posmod(row,3)*W,floori(row/3.)*H)
	rng.seed=87473+row*196613
	var form=Shape.BRUSHES[row]
	var c=Shape.SOURCE
	var thick=form.w
	var ahead=form.y
	var sway=form.x
	var d=Vector2(1,sway*.58)
	dot(c+Vector2(2.,.0),10.2,6.3*thick,d.angle(),1.,.026,.25)
	for i in 14:
		var p=c+Vector2(random(-7.,12.),random(-5.,5.)*thick)
		var w=random(1.61,4.19)
		dot(p,w*random(1.18,1.87),w*thick,random(-.7,.7),random(.73,1.),random(.017,.085),.263)
	pull(c-d*2.,c+Vector2(37.*ahead,10.*sway),sway*7.,6.1*thick,.032,.91)
	for i in 5:
		var s=-1. if i%2==0 else 1.
		var a=c+Vector2(random(-.5,8.),s*random(.1,3.))
		var tip=Vector2(random(13.,46.)*ahead,random(.7,12.)*s*form.z+14.*sway)
		pull(a,c+tip,s*random(-1.,3.),random(.9,2.87)*thick,.053,random(.49,.869))
	for i in 13:
		var theta=random(-PI,PI)
		var p=c+Vector2.from_angle(theta)*random(6.,16.)*Vector2(1.,.73)
		var r=random(.56,1.64)
		dot(p,r*random(1.,1.76),r,theta,random(.64,.94),random(.064,.144))
	for i in Shape.DOTS.size():
		var delta=Shape.tip(row,i)*Shape.UNITS
		var end=c+delta
		var t=Shape.landing(row,i)
		var axis=delta.normalized()
		var normal=axis.orthogonal()
		var amount=random(1.15,2.08)*(1.27 if i<3 else .77)
		dot(end,amount*random(1.03,1.74),amount,delta.angle(),random(.89,1.),t,.135)
		for j in (5 if i<4 else 3):
			var grain=end+axis*random(-7.,6.)+normal*random(-5.,6.)
			var size=random(.44,1.04)
			dot(grain,size*random(1.,1.83),size,delta.angle(),random(.46,.93),t+random(.011,.043),.08)

func _initialize():
	for row in Shape.ROWS:swash(row)
	var args=OS.get_cmdline_user_args()
	var path=args[0] if args else "res://assets/swordplay/cinnabar.png"
	if atlas.save_png(path)!=OK:
		quit(1)
		return
	print("PASS painted ",Shape.ROWS," separate ink swashes in ",path)
	quit()
