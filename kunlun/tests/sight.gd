extends SceneTree
## Compare the accelerated sight query against the original discrete test,
## including rays along a wall and projectiles that just clear its top.
const Land=preload("res://scripts/valley.gd")
var valley=Land.new()
var rnd=RandomNumberGenerator.new()
var checked=0
var stops=0

func reference(a:Vector2,b:Vector2,r:float,z:float)->float:
	var n=maxi(1,ceili(a.distance_to(b)/.151))
	for i in n+1:
		if valley.block(a.lerp(b,float(i)/n),r,z):return maxf(.0,(i-1.)/n)
	return 1.

func test(a:Vector2,b:Vector2,r:float,z:float):
	var before=reference(a,b,r,z)
	var after=valley.cast(a,b,r,z)
	if before!=after:
		push_error("Contact changed "+str([a,b,r,z,before,after]))
		quit(1)
		assert(false)
	if before<1.:stops+=1
	checked+=1

func _initialize():
	rnd.seed=46291
	var full="long" in OS.get_cmdline_user_args()
	for i in (52000 if full else 4096):
		var segment=Vector2.from_angle(rnd.randf()*TAU)*rnd.randf_range(.0,31.)
		var p=Vector2(rnd.randf_range(-85.,85.),rnd.randf_range(-85.,85.))
		if i%4==0:p=valley.sites[i%valley.sites.size()]
		if i%5==0:p=valley.pillars[i%valley.pillars.size()].p+Vector2.from_angle(i)*.731
		test(p,p+segment,[.0,.05,.067,.097,.342,.4,.731][i%7],rnd.randf_range(.0,3.3))
	for j in (valley.pillars.size() if full else mini(120,valley.pillars.size())):
		var o=valley.pillars[j]
		for r in [.073,.4]:
			for offset in [-.001,.0,.001]:
				var center=o.p+o.side*(o.size.x+r+offset)
				test(center-o.forward*4.83,center+o.forward*1.87,r,o.high)
				test(center+o.forward*1.87,center-o.forward*4.83,r,o.high+.00001)
			test(o.p,o.p,r,o.high)
			test(o.p-o.side*6.,o.p+o.side*6.,r,.0)
	print("PASS sight ",checked," exact comparisons, ",stops," blocked")
	quit()
