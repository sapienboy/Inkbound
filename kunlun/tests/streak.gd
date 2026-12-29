extends SceneTree
## Check counter rhythm without a viewport. The capture in killstreak.gd
## also exercises the same control with live game input.
const Brush=preload("res://scripts/streak.gd")
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
func _initialize():
	var s=Brush.new()
	var b=Battle.new(Land.new(),9)
	b.time=1.
	b.chain=90
	s.advance(1,b,false)
	assert(s.emphatic==1)
	b.time+=.03
	b.chain=99
	s.advance(1,b,false)
	assert(s.turns==1 and s.pending==9)
	b.time+=.02
	b.chain=106
	s.advance(1,b,false)
	assert(s.turns==2 and s.emphatic==2 and s.mark==106)
	b.time+=.051
	b.chain=108
	s.advance(1,b,false)
	assert(s.jump>.9 and s.pending==2)
	var hold=s.jump
	for j in 60:s.advance(1,b,false)
	assert(is_equal_approx(hold,s.jump) and s.pending==2 and s.turns==2)
	b.time+=.031
	b.chain=1001
	s.advance(1,b,false)
	assert(s.emphatic==3 and s.turns==3)
	b.time+=.32
	s.advance(1,b,false)
	assert(s.jump==.0)
	for i in 180:
		b.chain+=1
		b.time+=1./60.
		s.advance(1,b,false)
	assert(s.turns<26 and s.last==1181 and s.pending<13)
	var repeats=s.turns
	assert(s.crossed(10004,9999)==4 and s.crossed(13001,12984)==3)
	b.time+=.36
	s.advance(1,b,true)
	assert(is_zero_approx(s.jump) and s.pending==0 and s.mark==1181)
	for j in 7:
		var n=j+1
		assert(s.script_size(n)*n*.548+97.<329.)
	b.protections=1
	b.hit_player(4,.0,0)
	assert(b.hp==100. and b.hurt_frame==0 and b.chain==1181)
	b.shield=.0
	b.hit_player(4,.0,0)
	s.advance(1,b,false)
	assert(b.hp<100. and b.chain==0 and s.emphatic==0 and s.turns==0)
	b.time+=.27
	b.chain=2000
	s.advance(2,b,true)
	assert(s.jump==.0 and s.last==2000 and s.serial==2)
	b.time=.0
	b.chain=3
	s.advance(3,b,false)
	assert(s.emphatic==0 and s.glyph=="3" and s.turns==1)
	b.time=448.
	b.chain=1234
	s.recall(12,b)
	s.advance(12,b,false)
	assert(s.emphatic==0 and s.turns==0 and s.last==1234 and is_zero_approx(s.jump))
	b.chain=1235
	s.advance(12,b,false)
	assert(s.emphatic==0 and s.turns==1 and s.last==1235)
	print("PASS calligraphy ",repeats," springs, 99–106, timed pause, seven digits, guard, hurt, low and restart")
	quit()
