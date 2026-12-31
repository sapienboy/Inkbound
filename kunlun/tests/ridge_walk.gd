extends RefCounted
## Recorded route on real drops. Only walk, dodge, collect an offered reward,
## invite, and use a charged attack. No changes to health, map or loot.
const Land=preload("res://scripts/valley.gd")
const FPS=60.
const ROUTE=[
	[Vector2(0.,36.),Land.BEND,Land.RINGS[0],Vector2(80.,80.),Land.TRAILS[0],Land.SHRINES[0]],
	[Land.SHRINES[0],Land.TRAILS[0],Vector2(80.,80.),Vector2(-80.,80.),Land.TRAILS[1],Land.SHRINES[1]],
	[Land.SHRINES[1],Land.TRAILS[1],Vector2(-80.,-80.),Land.TRAILS[2],Land.SHRINES[2]]]
var b
var phase="road"
var post=0
var target=0
var tick=0
var duelling=0
var contact=0
var finale=-1
var ready=0
var victory=0
var logbook=[]
var now=""
var fired=false
var changing=false
var roll_count=0
var forge_count=0
var asked=false
var reason=""
var verbose=false

func _init(battle):
	b=battle

func capture(s:String):
	now=s
	var row=[s,tick,snappedf(b.time,.01),b.kills,b.kit.picked.size(),b.kit.taken,b.hp,snappedf(b.energy,.1),b.ridge.relics]
	logbook.append(row)
	if verbose:print("ROAD ",row)

func manage():
	var k=b.kit
	var h=b.ridge
	if k.pending>0 and b.ultimate<=.0 and k.draw_insight():
		var top=0
		for j in k.insight.size():
			if k.INSIGHTS[k.insight[j]][2] in ["rate","area","power","guard"]:top=j
		b.study(top)
	if h.choice>=0:return
	if not k.boxes or b.ultimate>0. or not k.draw_items():return
	if roll_count==0 and k.picked and k.refresh():roll_count+=1
	if not forge_count and k.picked.size()>=3 and k.can_refine(k.focus):
		if b.claim(k.focus,true)>=0:forge_count+=1
	else:b.claim(0)

func advance()->Vector2:
	var h=b.ridge
	var k=b.kit
	tick+=1
	now=""
	fired=false
	asked=false
	# A roaming boss can arrive on the third trail. Keep walking and
	# dodging until it dies or leaves. Only the gate ends this route.
	if b.ended or b.kit.gate>=0 or (b.boss and not b.patrol_live):
		phase="fail"
		reason="deadline or defeated"
		return Vector2.ZERO
	manage()
	var dir=Vector2.ZERO
	var goal=Land.SHRINES[post]
	if phase=="road":
		var path=ROUTE[post]
		while target<path.size()-1 and b.p.distance_to(path[target])<.61:target+=1
		if target==path.size()-1 and h.near(b)==post:
			phase="approach"
			ready=tick
			capture("approach"+str(post))
		else:
			dir=b.p.direction_to(path[target])
			if b.p.distance_to(path[target])>10. and b.imminent() and b.dash_cd<=.0:b.step(dir)
			if post==0 and target==2 and b.p.distance_to(path[target])<5.9 and not changing:
				changing=true
				capture("cache")
			return dir
	if phase=="approach":
		if b.p.distance_to(goal)>3.71:dir=b.p.direction_to(goal)
		elif tick-ready>=48:
			if not h.invite(b):
				phase="fail"
				reason="invite refused"
				return dir
			asked=true
			phase="fight"
			duelling=tick
			capture("duel"+str(post))
		return dir
	if phase=="fight":
		if h.won(post):
			phase="collect"
			victory=tick
			capture("drop"+str(post))
		elif h.choice<0:
			phase="fail"
			reason="left arena"
		else:
			var move=tick-duelling
			var v=h.champion
			var head=b.p.direction_to(v.pos)
			if b.imminent() and b.dash_cd<=.0:b.step(head.orthogonal())
			if move>117 and b.p.distance_to(v.pos)>4.6:dir=head
			if move>=154 and b.energy>=100. and b.ultimate<=.0:
				fired=b.burst()
				if fired:capture("burst"+str(post))
			return dir
	if phase=="collect":
		if h.owns(post):
			capture("claimed"+str(post))
			phase="leave"
			contact=tick
		elif tick-victory>43:dir=b.p.direction_to(h.destination(post))
		return dir
	if phase=="return":
		dir=b.p.direction_to(Land.TRAILS[2]) if b.p.y< -81. else Vector2.RIGHT
		if finale<0 and b.energy>=100. and b.ultimate<=.0:
			fired=b.burst()
			if fired:
				finale=tick
				capture("salvo")
		if (finale>=0 and tick==finale+16) or (b.imminent() and b.dash_cd<=.0):b.step(dir)
		if finale>0 and tick-finale>283:
			phase="done"
			capture("finish")
	if phase=="leave":
		if tick-contact>45:
			if post==2:
				phase="return"
				capture("return")
			else:
				phase="road"
				post+=1
				target=0
	return dir

func progress():
	if b.freeze>.0:
		b.freeze=maxf(.0,b.freeze-1./FPS)
		b.shake*=.857
		tick+=1
		now=""
		asked=false
		fired=false
		return false
	b.tick(1./FPS,advance())
	return true
