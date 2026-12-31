extends "res://tests/season_review.gd"
## Controlled targets, exact strike methods and actual timestamps. Deliberate
## synthetic pile-up at the end tests the visibility budget, not damage.
func _initialize():call_deferred("check")

func set_target(b,point:Vector2):
	var unit=b.create(b.FANG,point)
	unit.yaw=PI
	unit.hp=999
	unit.max_hp=999
	unit.delta=b.p.distance_squared_to(unit.pos)
	b.active.append(unit)
	return unit

func strike_sample(i:int):
	var b=Battle.new(world,4)
	b.mobs.clear()
	b.active.clear()
	b.events.clear()
	b.p=Vector2.ZERO
	b.chapter=[1,4,2,3,5,0][i]
	b.time=4.16+31.75*i
	var unit=set_target(b,Vector2(3.77,0))
	if i<4:
		b.swing={"a":.0,"mode":i+1,"big":true,"r":5.52,"side":1,"foe":unit,"left":.0}
		b.technique()
		if i==3:b.deliver(.253)
		b.pose=["draw","spear","palm","seal"][i]
		assert(b.attacks[i]==1)
		assert(unit.hp<999)
	elif i==4:
		unit.plated=true
		b.strike(unit,11.,0.,b.BARE,true)
		assert(not unit.plated)
		b.shield=.0
		b.hit_player(8,PI,b.BITE)
		assert(b.hp<100.)
		b.pose="draw"
	else:
		unit.hp=1
		b.strike(unit,90.,.0,b.BARE,true)
		assert(unit.hp<=0)
		b.pose="draw"
	b.pose_age=.124
	b.pose_end=.313
	b.facing=0.
	for e in b.events:e.age=.048 if i<4 else .096
	return b

func flash_test():
	var painter=preload("res://scripts/yao_cast.gd")
	var b=Battle.new(world,1128)
	b.p=Vector2.ZERO
	b.active.clear()
	b.mobs.clear()
	for i in 84:
		var target=set_target(b,Vector2.from_angle(i*2.132)*(3.5+i%7))
		if i<5:target.recoil=.118
	assert(painter.flash_gain(b,false)==1.)
	var prior=1.
	for i in range(5,24):
		b.active[i].recoil=.118
		var next=painter.flash_gain(b,false)
		assert(next<=prior and next>=.16)
		prior=next
	assert(prior<.18 and painter.flash_gain(b,true)<prior)
	# A simultaneous tail must stay dim to the last frame. Counting only
	# large recoil values could produce a second flash as the hit faded.
	for v in b.active:v.recoil=.001
	assert(is_equal_approx(prior,painter.flash_gain(b,false)))
	for v in b.active:v.pos=Vector2(23.,5.)
	assert(painter.flash_gain(b,false)==1.)
	print("PASS group flashes, contact through release, low motion and offscreen")

func check():
	flash_test()
	var graphic=DisplayServer.get_name()!="headless"
	low="low" in OS.get_cmdline_user_args()
	root.size=Vector2i(1280,720)
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	var board=Image.create(960,780,false,Image.FORMAT_RGBA8) if graphic else null
	for i in 6:
		var b=strike_sample(i)
		view.show_frame(b,.542,low)
		var selected=view.fx.choose_impacts()
		assert(not selected.is_empty())
		if i<4:assert(i+1 in selected.values())
		if i==4:assert(selected.size()==2)
		if i==5:assert(selected.size()==1)
		if graphic:
			b.time+=1.32
			var im=await shot(b)
			board.blit_rect(im,Rect2i(474,256,480,260),Vector2i(480*(i%2),260*floori(i/2.)))
		print("Impact ",i," profiles ",selected)
	if graphic:board.save_png(ProjectSettings.globalize_path(out+("low-" if low else "")+"contacts.png"))
	var b=strike_sample(4)
	var hurt=b.events[-1]
	var plate=b.events[0]
	for j in range(142):
		var point=Vector2(-9.+(j%11)*1.7,-8.+floori(j/11.)*1.763)
		b.fx("hit",point,.193,j*.143,.67,0)
	var before=b.events.duplicate(true)
	for quiet in [false,true]:
		view.show_frame(b,.0,quiet)
		var selected=view.fx.choose_impacts()
		assert(hurt.n in selected and plate.n in selected and selected.size()<=(5 if quiet else 10))
		assert(b.events==before)
		print("Pile-up ",b.events.size()," low ",quiet," selected ",selected.size())
	quit()
