extends RefCounted
## Voluntary fights. Proximity only exposes a prompt. Time, bosses, rewards
## from the main route and the chapter exit never wait for an invitation.
const Land=preload("res://scripts/valley.gd")
const NAMES=["叩山金猊","掠月风鸢","星罗判官"]
const TREASURES=["镇岳钟心","回风翎","两仪劫子"]
const MOVES=["双叩山门","月刃折返","纵横劫"]
const HINTS=["穿过钟波缺口，第二重会换边。","避开两翼，再让开折返的月刃。","先让开黑线，再避开白线。"]
const POWERS=["挡下一次伤害，震退群妖。每 18 秒可触发一次。","瞬步时放出双翎，沿原路折返，再斩一次。","每三次绝式引落双子。黑子聚敌，白子震爆。"]
const NEAR=6.6
const FENCE=16.
const FIRST=34
const WARM=[1.15,1.04,1.16]
const SPAN=[4.37,4.13,4.48]
const RECOVER=.69
const SAND=3
const SAND_VALUE=2
var all_taken=(1<<Land.RINGS.size())-1
var emptied=0
var focus=-1
var choice=-1
var champion
var shrine=Vector2.ZERO
var wins=0
var relics=0
var fallen={}
var pickup_after={}
var clock=.0
var rounds=0
var warning=false
var sequence=0
var landed=0
var anchor=Vector2.ZERO
var aim=.0
var stretch=12.
var next_guard=.0
var beat=0
var wake=-1.
var flock=[]
var constellation=[]
var triggered=[0,0,0]

func won(i:int)->bool:return bool(wins&(1<<i))
func owns(i:int)->bool:return bool(relics&(1<<i))
func stocked(i:int)->bool:return not (emptied&(1<<i))
func destination(i:int)->Vector2:
	if i>=SAND:return Land.RINGS[i-SAND]
	return fallen.get(i,Land.SHRINES[i])

func title(i:int)->String:
	if i>=SAND:return Land.FIELDS[i-SAND]
	return TREASURES[i] if won(i) else Land.WATCH[i]

func visit(b):
	if absf(maxf(absf(b.p.x),absf(b.p.y))-Land.OUTER_ROAD)>2.1:return
	for i in Land.RINGS.size():
		if not stocked(i) or b.p.distance_squared_to(Land.RINGS[i])>4.:continue
		emptied|=1<<i
		if focus==i+SAND:focus=-1
		b.kit.dust+=SAND_VALUE
		b.fx("gift",Land.RINGS[i],.579,.0,2.446,2,true)
		b.sounds.append("gem")
		b.notify(Land.FIELDS[i]+"　·　灵砂 +%d"%SAND_VALUE,1.714)
		return
func near(b)->int:
	if choice>=0 or b.ended or b.boss or b.remaining<15.:return -1
	for i in 3:
		if not won(i) and b.p.distance_squared_to(Land.SHRINES[i])<=NEAR*NEAR:return i
	return -1

func invite(b)->bool:
	var i=near(b)
	if i<0 or b.kit.gate>=0 or b.mobs.size()>=b.CAP:return false
	choice=i
	shrine=Land.SHRINES[i]
	focus=i
	var side=(shrine-b.p).normalized()
	if side==Vector2.ZERO:side=Vector2.UP
	var v=b.create(b.ELITE,shrine+side*4.8)
	champion=v
	v.ridge=i
	v.size=[1.33,1.07,1.32][i]
	v.eye_level=[1.78,1.73,2.04][i]
	v.radius=[.92,.66,.72][i]
	v.speed=[2.09,3.43,2.21][i]
	v.ward=.366
	v.control_after=b.time+1.3
	v.cooldown=.563
	v.armor=.164 if i==0 else .112
	# Identical clock, identical opponent. A player who focuses on one
	# set or collects everything sees exactly the same health and armour.
	var elapsed=maxf(.0,b.time-22.)
	v.max_hp=roundi((1570.+elapsed*(30.+.068*elapsed))*(1.08 if i==0 else .97 if i==1 else 1.))
	v.hp=v.max_hp
	b.mark_species(v)
	b.sounds.append(["gong","wing","seal"][i])
	b.fx("summon",v.pos,.637,v.yaw,3.66,2+i,true)
	b.notify(NAMES[i]+"　·　"+HINTS[i],2.21)
	clock=.0
	rounds=0
	landed=0
	sequence=0
	warning=false
	return true

func leave():
	if champion and champion.alive:
		champion.gone=true
		champion.hp=0
	champion=null
	choice=-1
	clock=.0
	warning=false
	landed=0

func transition():
	leave()
	wake=-1.
	flock.clear()
	constellation.clear()

func trophy(b,v):
	if v!=champion or choice<0 or won(choice):return
	var k=choice
	wins|=1<<k
	var spot=b.world.free_point(v.pos,.517)
	fallen[k]=spot
	pickup_after[k]=b.time+.486
	b.fx("gift",spot,.823,.0,4.2,2+k,true)
	b.sounds.append("gift")
	b.notify(NAMES[k]+"　·　已破",1.54)
	leave()

func collect(b):
	if fallen.is_empty():return
	for k in fallen.keys():
		if b.time<pickup_after.get(k,.0) or b.p.distance_squared_to(fallen[k])>2.45:continue
		relics|=1<<int(k)
		fallen.erase(k)
		pickup_after.erase(k)
		if k==focus:focus=-1
		b.sounds.append("gem")
		b.fx("gift",b.p,.764,.0,3.46,2+k,true)
		b.notify(TREASURES[k]+"　·　"+POWERS[k],3.32)

func encode()->Dictionary:
	return {"won":wins,"relics":relics,"emptied":emptied,"fallen":fallen.duplicate(),"focus":focus,"guard":next_guard,"beat":beat}

func restore(data)->bool:
	if data==null:return true
	if typeof(data)!=TYPE_DICTIONARY:return false
	for key in ["won","relics","beat","focus"]:
		if typeof(data.get(key))!=TYPE_INT:return false
	if data.won<0 or data.won>7 or data.relics<0 or (data.relics&data.won)!=data.relics:return false
	var stored=data.get("emptied",0)
	if typeof(stored)!=TYPE_INT or stored<0 or stored>=(1<<Land.RINGS.size()):return false
	if data.focus>=SAND and data.focus<SAND+Land.RINGS.size() and stored&(1<<(data.focus-SAND)):return false
	if data.focus< -1 or data.focus>=SAND+Land.RINGS.size() or data.beat<0 or data.beat>2:return false
	if typeof(data.get("guard"))!=TYPE_FLOAT or not is_finite(data.guard) or data.guard<.0:return false
	if typeof(data.get("fallen"))!=TYPE_DICTIONARY:return false
	var missing=data.won^data.relics
	for id in data.fallen:
		if typeof(id)!=TYPE_INT or id not in [0,1,2] or (missing&(1<<id))==0:return false
		var p=data.fallen[id]
		if typeof(p)!=TYPE_VECTOR2 or not p.is_finite() or p.distance_to(Land.SHRINES[id])>20.:return false
		missing^=1<<id
	if missing!=0:return false
	emptied=stored
	wins=data.won
	relics=data.relics
	focus=data.focus
	beat=data.beat
	next_guard=data.guard
	fallen=data.fallen.duplicate()
	return true

func parry(b)->bool:
	if not owns(0) or b.time<next_guard:return false
	triggered[0]+=1
	next_guard=b.time+18.
	wake=b.time
	b.shield=.813
	b.fx("ring",b.p,.578,.0,5.74,2,true)
	b.sounds.append("gong")
	return true

func dodge(b):
	if not owns(1):return
	triggered[1]+=1
	for sign_ in [-1.,1.]:
		var dir=Vector2.from_angle(b.dash_angle+sign_*.451)
		var hit=b.stop_at(b.p,b.p+dir*9.23)
		flock.append([b.time,b.p,hit,[],[]])
	b.sounds.append("wing")

func chorus(b):
	if not owns(2):return
	beat=(beat+1)%3
	if beat!=0:return
	triggered[2]+=1
	var point=b.p
	var distance=144.
	for foe in b.active:
		if foe.alive and foe.delta<distance and b.world.cast(b.p,foe.pos,.07,1.)>=.999:
			point=foe.pos
			distance=foe.delta
	constellation.append([b.time,point])
	b.fx("ring",point,.395,.0,4.12,13,true)
	b.impulse(point,4.12,24.+b.kit.grade,13,true,true)
	b.sounds.append("gem")

static func feather(q:Array,t:float)->Vector2:
	var u=clampf((t-q[0])/.328,.0,2.)
	return q[1].lerp(q[2],sin(u*PI*.5))

func extras(b,dt:float):
	if wake>=.0:
		wake=-1.
		b.impulse(b.p,5.74,48.+b.kit.grade*2.,2,true)
	for j in range(flock.size()-1,-1,-1):
		var q=flock[j]
		var prev=feather(q,b.time-dt)
		var next=feather(q,b.time)
		var log=q[3] if b.time-q[0]<.328 else q[4]
		b.sweep_segment(prev,next,.755,39.+b.kit.grade*1.57,b.BARE,true,1.44,log)
		if b.time-q[0]>=.656:flock.remove_at(j)
	for j in range(constellation.size()-1,-1,-1):
		var pair=constellation[j]
		if b.time-pair[0]<.38:continue
		constellation.remove_at(j)
		b.impulse(pair[1],4.56,106.+2.1*b.kit.grade,13,true)
		b.fx("quake",pair[1],.414,.0,4.56,5,true)
		b.sounds.append("pulse")

func retreat(b):
	leave()
	b.notify("已离开擂台　·　回到台中可再战",1.51)

func begin_move(b):
	rounds+=1
	warning=true
	clock=.0
	sequence=0
	landed=0
	var v=champion
	anchor=v.pos
	aim=anchor.direction_to(b.p).angle()
	v.yaw=aim
	v.attack_count+=1
	v.winding=WARM[choice]
	v.cast_life=v.winding
	v.control_after=b.time+WARM[choice]
	if choice==1:
		var target=b.p+b.momentum*.27
		aim=anchor.direction_to(target).angle()
		stretch=clampf(anchor.distance_to(target)+3.37,8.62,14.37)
		v.yaw=aim
	elif choice==2:
		anchor=shrine+(b.p-shrine).limit_length(7.15)
		aim=0. if rounds%2 else PI*.25
	b.sounds.append(["windup","wing","crystal"][choice])

func wave_angle(ring:int)->float:
	return aim+(.88 if ring==0 else -1.22)*(1. if rounds%2 else -1.)

func wave_radius(i:int,t:float)->float:
	return 1.18+(t-WARM[0]-.87*i)*7.69

func blade_point(side:int,u:float,back:bool)->Vector2:
	var normal=Vector2.from_angle(aim)
	var bend=sin(u*PI)*(1.03 if back else 3.63)
	return anchor+normal*(u*stretch)+normal.orthogonal()*side*bend

func grid_line(which:int,axis:int)->Vector2:
	var dir=Vector2.from_angle(aim+(PI*.5 if which==1 else .0))
	return anchor+dir.orthogonal()*float(axis)*3.74

func touches(p:Vector2,part:int,t:float)->bool:
	var age=t-WARM[choice]
	match choice:
		0:
			var r=wave_radius(part,t)
			if r<1.18 or r>13.62 or absf(p.distance_to(anchor)-r)>.545:return false
			return absf(angle_difference(wave_angle(part),anchor.direction_to(p).angle()))>.644
		1:
			var back=part==1
			var u=(age-(.973 if back else .0))/.806
			if u<.0 or u>1.:return false
			if back:u=1.-u
			for side in [-1,1]:
				if p.distance_squared_to(blade_point(side,u,back))<.91:return true
		2:
			if age<part*.816 or age>part*.816+.191:return false
			var d=(p-anchor).rotated(-aim-PI*.5*part)
			if absf(d.x)>8.51:return false
			return minf(absf(d.y),absf(absf(d.y)-3.74))<=.585
	return false

func imminent(b)->bool:
	if not warning or not champion or not champion.alive:return false
	for part in 2:
		if landed&(1<<part):continue
		for t in [.0,.056,.118,.184]:
			if touches(b.p,part,clock+t):return true
	return false

func move(b,v,dt:float):
	v.phase=fposmod(v.phase+dt*(1.39 if choice==1 else .87),1.)
	v.ward=maxf(.0,v.ward-dt)
	v.recoil=maxf(.0,v.recoil-dt)
	v.chill=maxf(.0,v.chill-dt)
	v.stun=maxf(.0,v.stun-dt)
	v.velocity*=exp(-dt*8.)
	var diff=b.p-v.pos
	if not warning:
		v.cooldown-=dt
		var gap=diff.length()
		var heading=diff.angle()
		var f=[3.96,7.226,7.81][choice]
		var course=diff.normalized()*clampf((gap-f)*.61,-.6,1.)
		if gap<f+2.8:course+=diff.normalized().orthogonal()*(.52 if rounds%2 else -.52)
		v.yaw=lerp_angle(v.yaw,heading,1.-exp(-dt*10.2))
		var speed=v.speed*(.57 if v.chill>0. else 1.)
		var next=v.pos+course.limit_length()*speed*dt
		v.pos=shrine+(next-shrine).limit_length(9.2)
		if v.cooldown<=.0:begin_move(b)
		return
	clock+=dt
	v.winding=maxf(.0,WARM[choice]-clock)
	for part in 2:
		var target=WARM[choice]+[.87,.973,.816][choice]*part
		if clock>=target and not (sequence&(1<<part)):
			sequence|=1<<part
			v.action_time=b.time
			v.recoil=.0
			b.sounds.append(["gong","ripcut","pulse"][choice])
			if choice==0:b.fx("quake",anchor,.274,aim,1.88,2,true)
		if landed&(1<<part) or not touches(b.p,part,clock):continue
		landed|=1<<part
		var damage=[15,12,14][choice]+mini(5,b.chapter)
		b.hit_player(damage,anchor.direction_to(b.p).angle(),[b.SLAM,b.FEATHER,b.CLAW][choice])
	if clock>=SPAN[choice]-.571:
		warning=false
		v.cooldown=RECOVER
		v.winding=.0

func tick(b,dt:float):
	if choice>=0 and (b.boss or b.remaining<=.01 or b.p.distance_squared_to(shrine)>FENCE*FENCE):
		retreat(b)
	if emptied!=all_taken:visit(b)
	if not fallen.is_empty():collect(b)
	if relics:extras(b,dt)
