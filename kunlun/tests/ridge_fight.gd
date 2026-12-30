extends SceneTree
## Stress test fixtures. Health, equipment and position are set up only at
## the start. The timeline, all attacks, costs, contact and drops are live.
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const Pilot=preload("res://scripts/easy_play.gd")
const DT=1./60.
var world=Land.new()
var issues=0
var shortest=INF
var longest=.0
var passed=0
func fight(i:int,plan:Array):
	var b=Battle.new(world,62)
	var auto=Pilot.new()
	b.transition()
	b.p=world.SHRINES[i]+Vector2(-3.,-1.1)
	b.chapter=plan[0]
	b.time=plan[0]*259.+(156. if plan[0]==0 and plan[1]==5 else 47. if plan[0]==0 and plan[1]==3 else 24.)
	b.origin_time=b.time
	b.event_seen=true
	b.kit.boss_at=b.time+240.
	b.next_elite=b.time+6.
	b.next_wave=b.time+7.
	b.next_pack=.38
	var k=b.kit
	for q in plan[1]:
		var id=b.Sets.SETS[floori(q/3.)][q%3]
		for m in plan[2]:k.learn_item(id)
	while k.grade<plan[3]:k.add_xp(k.need,0.)
	k.stat.power+=.12*plan[0]
	k.stat.rate+=.09*plan[0]
	k.stat.area+=.05*plan[0]
	b.hp=float(b.max_hp)
	b.energy=100.
	var h=b.ridge
	assert(h.invite(b))
	var hp=h.champion.max_hp
	var start=b.time
	for f in 3300:
		if h.choice<0 or b.ended:break
		var gait=Vector2.ZERO
		var vec=b.p.direction_to(h.champion.pos)
		if b.p.distance_to(h.champion.pos)>4.86:gait=vec
		if b.dash_cd<=0. and b.imminent():b.step(vec.orthogonal())
		b.tick(DT,gait)
		if k.pending and b.ultimate<=.0 and k.draw_insight():b.study(0)
		if auto.next_action(b)=="burst":b.burst()
	var elapsed=b.time-start
	var ok=h.won(i) and h.rounds>=1 and elapsed>2.6 and elapsed<41.
	if not ok:issues+=1
	else:passed+=1
	shortest=minf(elapsed,shortest)
	longest=maxf(elapsed,longest)
	print(plan," ",i," life ",hp," rounds ",h.rounds," seconds ",snappedf(elapsed,.01)," hp ",b.hp," won ",h.won(i)," ok ",ok)
func _initialize():
	for plan in [[0,0,0,1],[0,3,1,7],[0,5,3,13],[1,13,1,22],[2,9,5,38],[2,30,1,38],[4,17,5,62],[5,42,2,85],[5,42,5,88]]:
		for i in 3:fight(i,plan)
	print("RIDGE trials ",passed," issues ",issues," range ",snappedf(shortest,.01)," to ",snappedf(longest,.01))
	quit(int(issues>0))
