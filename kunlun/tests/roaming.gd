extends SceneTree
## Matched games, without resource injection. The idle path accepts decisions but never moves.
const World=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Route=preload("res://tests/route.gd")
var world=World.new()
const DT=1./60.
func _initialize():
	var options=OS.get_cmdline_user_args()
	var seed_id=int(options[0]) if options else 4
	for mode in [0,1,2]:
		var b=Battle.new(world,seed_id)
		var nav=Route.new(world)
		var minhp=100.
		var all_time=-1.
		var last=0
		for i in 24600:
			if b.ended:break
			nav.equip(b)
			var input=Vector2.ZERO
			if mode>0:
				var centre=Vector2.ZERO
				var diff=b.p-centre
				input=Vector2.from_angle(diff.angle()+PI*.5+atan((diff.length()-5.41)*.941))
				if mode==2:
					if b.trial in [0,2]:
						var pt=b.objective()
						var radius=3.55 if b.trial==0 else .32
						var vec=b.p-pt
						if b.trial==0 and vec.length()<radius:input=Vector2.from_angle(vec.angle()+PI*.512)
						else:input=b.p.direction_to(pt)
					if b.imminent():b.step(input)
				if b.energy>=100.:b.burst()
			b.tick(DT,input)
			if b.time>=last+60:
				last+=60
				print("t=",last," hp ",snapped(b.hp,.1)," K ",b.kills," fury ",b.furor," chapter ",b.chapter+1," challenge ",b.completed)
			if b.kit.picked.size()==18 and all_time<0:all_time=b.time
			minhp=minf(minhp,b.hp)
		print("Route ",mode," seed ",seed_id," t ",snapped(b.time,.1)," won ",b.won," hp ",snapped(b.hp,.1)," lowest ",snapped(minhp,.1)," K ",b.kills," items ",b.kit.picked.size()," collection ",snapped(all_time,.1)," trials ",b.completed," kings ",b.victories," ripostes ",b.ripostes," skills ",b.attacks," hits ",b.got_hit)
	print("Matched movement finished")
	quit()
