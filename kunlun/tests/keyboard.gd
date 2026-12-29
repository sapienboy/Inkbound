extends SceneTree
## Use Godot input dispatch and real movement. No direct changes to the keys array.
const Game=preload("res://scripts/game.gd")
var g
var passed=0
var broken=[]
var data=[]
func _initialize():call_deferred("start")

func send(logical:int,physical:int,down:bool,repeat:bool=false):
	var event=InputEventKey.new()
	event.keycode=logical
	event.physical_keycode=physical
	event.pressed=down
	event.echo=repeat
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	return event

func check(ok:bool,label:String):
	if ok:passed+=1
	else:broken.append(label)

func walk(n:int=5):
	var b=g.battle
	var begin=b.p
	for j in n:
		var v=g.dir()
		b.move_player(1./60.,v)
	return b.p-begin

func start():
	g=Game.new()
	g.automated=true
	root.add_child(g)
	g.begin(81)
	var b=g.battle
	b.mobs.clear()
	for axis in [[KEY_W,Vector2.DOWN],[KEY_A,Vector2.LEFT],[KEY_S,Vector2.UP],[KEY_D,Vector2.RIGHT],
				[KEY_UP,Vector2.DOWN],[KEY_LEFT,Vector2.LEFT],[KEY_DOWN,Vector2.UP],[KEY_RIGHT,Vector2.RIGHT]]:
		for mode in 4:
			var code=axis[0]
			var k=0 if mode==1 else KEY_UNKNOWN if mode==2 else code
			var phys=0 if mode==0 else code
			b.p=Vector2.ZERO
			send(k,phys,true)
			var d=walk(8)
			var good=d.dot(axis[1])>.704 and absf(d.cross(axis[1]))<.001
			check(good,OS.get_keycode_string(code)+" mode"+str(mode))
			if good:data.append(roundi(d.dot(axis[1])*1000.))
			if mode==3:
				g.modal("pause")
				g.modal()
				check(walk(7).dot(axis[1])>.582,"held across panel "+OS.get_keycode_string(code))
				g.resize()
				check(walk(6).dot(axis[1])>.47,"held across resize "+OS.get_keycode_string(code))
			send(k,phys,false)
			check(walk(2).length()<.001,"release "+OS.get_keycode_string(code))
	b.p=Vector2.ZERO
	send(KEY_W,KEY_W,true)
	send(KEY_RIGHT,KEY_RIGHT,true)
	var diagonal=walk(8)
	check(diagonal.distance_to(Vector2.ONE.normalized()*.78147)<.012,"diagonal limit")
	send(KEY_D,KEY_D,true)
	send(KEY_RIGHT,KEY_RIGHT,false)
	check(walk(3).x>.173,"two aliases one release")
	send(KEY_S,KEY_S,true)
	check(absf(walk(2).y)<.001,"opposites")
	for key in [KEY_D,KEY_W,KEY_S]:send(key,key,false)
	send(KEY_W,KEY_W,true)
	b.p=Vector2.ZERO
	g.held=-2
	g.anchor=Vector2(450.,340.)
	g.cursor=Vector2(450.,784.)
	check(walk(5).y>.39,"pointer cannot cancel W")
	g.held=-1
	send(KEY_W,KEY_W,false)
	g.modal("pause")
	send(KEY_A,KEY_A,true)
	send(KEY_A,KEY_A,false)
	g.modal()
	check(walk(5).length()<.001,"no menu drift")
	send(KEY_W,KEY_W,true)
	send(KEY_W,KEY_W,false)
	g.reset()
	check(walk(2)==Vector2.ZERO,"focus loss")
	g.sounds.hush()
	g.queue_free()
	print("INPUT count=",passed," steps=",data," missing=",broken)
	if not broken:print("PASS desktop WASD and arrows")
	quit(0 if not broken else 1)
