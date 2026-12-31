extends RefCounted
## A cast keeps only its own targets and geometry. It never holds a reference to
## the battle, consumes no encounter RNG and cannot recursively start a relic.
const HALBERD=18
const SPIKE=19
const KILN=20
const DRUM=21
const BALLISTA=22
const BRUSH=23
const HOOK=24
const LOT=25
const VENOM=26
const SOLAR=27
const LUNES=28
const BANNER=29
const DEER=30
const SHIELD=31
const BASKET=32
const GLASS=33
const FISH=34
const WINE=35
const BAMBOO=36
const BOOTS=37
const WHISK=38
const RIDGE=39
const FOX=40
const COMPASS=41
# Metal, water, wood, fire, earth. The last of these gives birth to metal.
const ELEMENT=[0,3,0,0,3,1,0,1,4,0,2,2,3,0,4,1,0,2,0,1,3,3,0,1,1,4,2,3,0,4,2,4,2,4,1,3,2,1,2,4,3,
 -1,3,0,4,2,4,2,1,1,1,0,3,0]
const CYCLE=[1.57,1.77,2.84,2.56,3.16,1.82,1.85,1.46,1.99,2.13,1.83,2.29,2.31,2.78,2.75,2.69,1.46,2.12,2.43,1.76,2.11,2.36,2.17,2.01]
class Cast:
	var id:int
	var tier:int
	var big:bool
	var age:float
	var life:float
	var phase=0
	var ticks=0
	var next=.0
	var radius:float
	var strong:float
	var base:Vector2
	var end:Vector2
	var pos:Vector2
	var direction:Vector2
	var target
	var points=PackedVector2Array()
	var hits=[]
	var nearby=[]
	var charge=.0
	var mode=0
	var linked=false
	func _init(index:int,t:int,ult:bool,at:Vector2,to:Vector2,force:float,r:float,delay:float,duration:float):
		id=index
		tier=t
		big=ult
		base=at
		pos=at
		end=to
		direction=at.direction_to(to)
		if direction==Vector2.ZERO:direction=Vector2.RIGHT
		strong=force
		radius=r
		age=-delay
		life=duration

var casts:Array[Cast]=[]
var line=PackedVector2Array()
var footsteps=.0
var furnace=.0
var fragments=PackedVector2Array()
var school=-1
var last_school=-1
var old_counts=[0,0,0,0,0,0]
var old_bursts=[0,0,0,0,0,0]
var fish_cold=true
var boots_dash=false
var boot_angle=.0
var last_position=Vector2.ZERO
var tracking=false
var dispelled=0
var petal_gain=.0
var crushed=0
var frozen=0
var executions=0
var wind_steps=0
var converted=0
var duets=0

func remember(id:int):
	if id>=0 and id!=COMPASS and id<ELEMENT.size():
		last_school=school
		school=ELEMENT[id]

func from_hit(b,v,hp:int,id:int):
	if b.kit.level[KILN] and id!=KILN and furnace<90.:
		# Credit actual health lost, not overkill or the victim's full life.
		furnace=minf(90. if b.kit.level[KILN]>=2 else 45.,furnace+.096*(hp-maxi(0,v.hp)))
	if b.kit.level[BANNER] and id!=BANNER and hp>0 and v.hp<=0:
		if fragments.size()>=(5 if b.kit.level[BANNER]>=2 else 3):fragments.remove_at(0)
		fragments.append(v.pos)

func reserve(id:int,tier:int,big:bool,at:Vector2,dest:Vector2,power:float,radius:float,delay:float=.0,duration:float=.0)->Cast:
	var q=Cast.new(id,tier,big,at,dest,power,radius,delay,duration)
	casts.append(q)
	return q

func select(b,at:Vector2,reach:float,preference:int,exclude:Array=[]):
	var found=null
	var rank=INF
	var range2=reach*reach
	for v in b.active:
		if not v.alive or v.ward>0. or v in exclude:continue
		var d=at.distance_squared_to(v.pos)
		if d>range2:continue
		var cost=d
		match preference:
			HALBERD:
				if v.plated:cost-=200.
				if v.leap>.0 or v.winding>.0:cost-=240.
			HOOK:
				cost=-d-(200. if v.kind==b.CROW else .0)
			LOT:
				cost+=float(v.hp)/v.max_hp*860.-(120. if v.kind<b.ELITE and v.hp<v.max_hp*.4 else 0.)
			SOLAR,KILN,VENOM:
				cost-=minf(134.,v.hp*.12)
				if v.kind>=b.ELITE:cost-=180.
			WHISK:
				if v.get("vigor_until")!=null and v.get("vigor_until")>b.time:cost-=180.
		if cost<rank:
			found=v
			rank=cost
	return found

func answer_target(b,id:int,here:Vector2,reach:float):
	# E can direct the first shot at an exposed lord. No extra range, wall
	# penetration, fake hit or early stagger. Normal attacks still choose by role.
	if b.in_volley or not b.boss or not valid(b.boss):return null
	if not b.get("break_invoked") or id not in [b.get("break_id"),b.get("second_break_id")] or not b.get("breach_live"):return null
	if b.boss.pos.distance_squared_to(here)>reach*reach:return null
	var tip=b.stop_at(here,b.boss.pos)
	return b.boss if tip.distance_squared_to(b.boss.pos)<.001 else null

func cast(b,id:int,big:bool):
	var tier:int=b.kit.level[id]
	var strong=(1.+b.kit.mastery*.093+clampi(tier-1,0,2)*.139)*(1.87 if big else 1.)
	var area:float=b.kit.stat.area
	var here:Vector2=b.p
	var reach_limit=10.4 if id==WINE else 14.49 if id==LOT else 16.8
	var reply=answer_target(b,id,here,reach_limit) if big else null
	var target=reply if reply else select(b,here,16.8 if big else 12.,id)
	var aim:Vector2=target.pos if target else here+Vector2.from_angle(b.travel)*5.773
	var dir:Vector2=here.direction_to(aim)
	if dir==Vector2.ZERO:dir=Vector2.from_angle(b.travel)
	var side=dir.orthogonal()
	var plus=tier>=2
	var perfect=tier>=3
	if not big:
		b.strike_relic_extra(id,aim)
		b.sounds.append("charm"+str(id))
	match id:
		HALBERD:
			var n=3 if big else 1+int(plus)
			for j in n:
				var v=select(b,here,14.,id) if j>0 else target
				var point=v.pos if v else aim
				var q=reserve(id,tier,big,here,point,strong,area*(1.46 if big else .918),.079+j*.147)
				q.mode=j%2
				q.target=v
		SPIKE,HOOK:
			var n=4 if big else 2 if id==HOOK and plus else 1
			var taken=[]
			for j in n:
				var v=target if not j else select(b,here,14.,id,taken)
				if not v:break
				taken.append(v)
				var q=reserve(id,tier,big,here,v.pos,strong,area*(2.871 if big else 2.044),j*.054,.58)
				q.target=v
		KILN:
			var fuel=(90. if plus else 45.) if big else furnace
			furnace=.0
			for j in (3 if big else 1):
				var q=reserve(id,tier,big,here,aim,strong,(2.396+.0211*fuel)*area,.211*j,.243)
				q.charge=fuel
				q.target=target
		DRUM:
			var n=5 if big else 1+int(b.chain>=10)+int(b.chain>=40)
			for j in n:
				var q=reserve(id,tier,big,here,aim,strong,(6.14+(.822*j if big else .3*j)+(2.17 if j==0 and plus else 0.))*area,.074+j*.217)
				q.mode=j
				q.linked=j+1==n
				q.charge=minf(1.,b.chain/80.)
		BALLISTA:
			var n=3 if big else 1
			for j in n:
				var at=here+Vector2.from_angle(dir.angle()+PI+j*TAU/n)*(3.45 if big else 1.382)
				var base=b.world.free_point(at,.402)
				var q=reserve(id,tier,big,base,aim,strong,.386*area,j*.088,2.06)
				q.next=.156
				q.mode=5 if plus else 3
		BRUSH:
			var pts=line.duplicate()
			var trail=extent(pts,here) if pts.size()>1 else .0
			if trail<3.12:pts=PackedVector2Array([here,b.stop_at(here,aim+dir*2.73)])
			pts.append(here+side*.317)
			var n=3 if big else 1
			for j in n:
				var q=reserve(id,tier,big,here,aim,strong,(1.974 if big else 1.46)*area,.033+j*.277,.216)
				q.charge=clampf((trail-3.)/8.,.0,1.)
				q.points=pts.duplicate()
				q.mode=j
				if j%2:q.points.reverse()
		LOT:
			var q=reserve(id,tier,big,here,aim,strong,1.614*area,.0,1.64)
			q.target=reply
			q.mode=(6 if big else 3)+(2 if perfect else 0)
			q.next=.094
		VENOM:
			if big:
				for x in casts:
					if x.id==VENOM and valid(x.target):
						# Each existing infestation gets one accelerated, amplified bite.
						x.next=x.age
						x.charge=1.
			var taken=[]
			for j in (6 if big else 1):
				var v=target if j==0 else select(b,here,14.,id,taken)
				if not v:break
				taken.append(v)
				var q=reserve(id,tier,big,here,v.pos,strong,2.453*area,j*.042,2.11)
				q.target=v
				q.mode=5 if plus else 3
				q.next=.154
		SOLAR:
			var taken=[]
			for j in (3 if big else 1):
				var v=target if j==0 else select(b,here,15.,id,taken)
				if not v:v=target
				if v:taken.append(v)
				var q=reserve(id,tier,big,here+side*(j-1 if big else 0.),aim,strong,.472*area,.065*j,1.367)
				q.target=v
				q.mode=7 if plus else 5
				q.next=.079
				q.charge=j-1 if big else 0.
		LUNES:
			for j in (3 if big else 1):
				var axis=side.rotated(j*1.214)
				var q=reserve(id,tier,big,aim,aim+axis,strong,1.034*area,.248*j,.371)
				q.charge=(7.691 if plus else 5.612)*area
		BANNER:
			var amount=9 if big else 1+fragments.size()
			for j in amount:
				var from=here+Vector2.from_angle(TAU*j/amount)*.863
				if j<fragments.size() and fragments[j].distance_to(here)<13.:from=fragments[j]
				var q=reserve(id,tier,big,from,aim,strong,1.16*area,.062*j,.738)
				q.target=target
				q.mode=j
			fragments.clear()
		DEER:
			var n=5 if big else 1
			for j in n:
				var shift=side*(j-(n-1)*.5)*2.111
				var base=b.world.free_point(here-dir*1.17+shift,.31)
				var end=b.stop_at(base,base+dir*14.774)
				var q=reserve(id,tier,big,base,end,strong,1.12*area,absf(j-(n-1)*.5)*.081,.723)
				q.charge=minf(footsteps,16. if plus else 9.)
			footsteps=.0
		SHIELD:
			for j in (4 if big else 1):
				var axis=dir.rotated(j*PI*.5)
				var goal=b.stop_at(here,here+axis*minf(here.distance_to(aim),3.017))
				var q=reserve(id,tier,big,goal,goal+axis,strong,(3.097 if plus else 2.136)*area,.0,1.69 if plus else 1.081)
		BASKET:
			var n=8 if big else 3 if plus else 1
			var taken=[]
			for j in n:
				var v=target if j==0 else select(b,here,11.51,id,taken)
				if v:taken.append(v)
				var pt=v.pos if v else aim+Vector2.from_angle(j*2.403)*.7
				reserve(id,tier,big,here,pt,strong,1.773*area,.064*j,3.742)
		GLASS:
			var radius=(5.563 if big else 3.264)*area*(1.27 if plus else 1.)
			var q=reserve(id,tier,big,aim,aim,strong,radius,.0,1.24 if big else .878)
			for v in b.active:
				if not v.alive or v.pos.distance_squared_to(aim)>radius*radius:continue
				q.nearby.append(v)
				q.points.append(v.pos)
				if v.kind!=b.KING:v.chill=maxf(v.chill,q.life)
				b.strike(v,9.11*strong,b.radial_angle(aim,v.pos),id,big,.09)
		FISH:
			if big:fish_cold=true
			for j in (4 if big else 1):
				var q=reserve(id,tier,big,here,aim,strong,2.725*area,.231*j,.284)
				q.target=target
				q.mode=0 if fish_cold else 1
				fish_cold=not fish_cold
		WINE:
			var n=(6 if big else 2 if plus else 1)+(1 if perfect and b.hp<=b.max_hp*.5 else 0)
			for j in n:
				var q=reserve(id,tier,big,here,aim,strong,2.66*area,.091+.115*j)
				if not j:q.target=reply
				q.mode=j%2
				q.charge=clampf(1.-b.hp/b.max_hp,.0,1.)
		BAMBOO:
			for j in (3 if big else 1):
				var at=aim+dir*(j-1 if big else 0.)*3.16
				var q=reserve(id,tier,big,at,at+side,strong,1.057*area,j*.193,1.874)
				var n=7 if plus else 5
				for k in n:
					var pt=at+side*((k-(n-1)*.5)*1.517)
					q.points.append(b.world.free_point(pt,.19))
		BOOTS:
			if big:b.dash_cd=.0
			for j in (8 if big else 1):
				var axis=dir.rotated(j*PI*.25)
				cut_wind(b,here,axis,strong,tier,big,j*.032)
		WHISK:
			if not big and b.missiles:
				var shot=b.missiles.back()
				var toward=here.direction_to(shot.p)
				if toward!=Vector2.ZERO:dir=toward
			for j in (3 if big else 1):
				var q=reserve(id,tier,big,here,here+dir,strong,(11.566 if big else 7.87)*area,j*.211)
				q.charge=PI if plus or big else PI*.5
		RIDGE:
			for j in ([0.,-1.,1.] if big else [0.]):
				var axis=dir.rotated(j*.619)
				var reach=clampf((aim-here).length(),3.17,12.37)+(2.84 if plus else .0)
				var end=b.stop_at(here,here+axis*reach)
				var q=reserve(id,tier,big,here,end,strong,(2.146 if big else 1.886)*area,absf(j)*.134,1.27)
				q.mode=clampi(ceili(q.base.distance_to(end)/2.255),2,8)
		FOX:
			var n=4 if big else 2 if plus else 1
			for j in n:
				var at=aim+dir.rotated(TAU*j/n)*3.71
				var q=reserve(id,tier,big,b.world.free_point(at,.303),aim,strong,1.733*area,.089*j,.482)
				q.mode=j+1 if big else b.actual_form
		COMPASS:
			var elements=[0,2,1,3,4] if big else [school if school>=0 else b.counts[id]%5]
			if plus and not big:elements.append(last_school if last_school>=0 else (elements[0]+4)%5)
			if perfect and last_school>=0 and (last_school+1)%5==school:
				duets+=1
				elements.append((school+1)%5)
			for j in elements.size():
				var q=reserve(id,tier,big,here,aim,strong,2.342*area,.078+.169*j)
				q.mode=elements[j]

func extent(pts:PackedVector2Array,origin:Vector2)->float:
	var n=.0
	for pt in pts:n=maxf(n,origin.distance_squared_to(pt))
	return sqrt(n)

func cut_wind(b,base:Vector2,dir:Vector2,power:float,tier:int,big:bool,delay:float):
	var end=b.stop_at(base,base+dir*(12.88 if big else 10.942))
	reserve(BOOTS,tier,big,base,end,power,(1.424 if tier>=2 else .852)*b.kit.stat.area,delay,.278)

func track(b):
	var here:Vector2=b.p
	if b.kit.level[COMPASS]:
		for i in 6:
			if old_counts[i]!=b.counts[i] or old_bursts[i]!=b.bursts[i]:
				remember(i)
				old_counts[i]=b.counts[i]
				old_bursts[i]=b.bursts[i]
	if b.kit.level[DEER] or b.kit.level[BRUSH]:
		var step=here.distance_to(last_position)
		if not tracking or step>5.:
			line.clear()
			footsteps=.0
			tracking=true
		elif b.kit.level[DEER]:
			footsteps=minf(16.,footsteps+step)
		last_position=here
		if b.kit.level[BRUSH] and (line.is_empty() or line[line.size()-1].distance_squared_to(here)>1.392):
			line.append(here)
			if line.size()>(12 if b.kit.level[BRUSH]>=2 else 7):line.remove_at(0)
	if b.kit.level[BOOTS]:
		if b.dash>0.:
			boots_dash=true
			boot_angle=b.dash_angle
		elif boots_dash:
			boots_dash=false
			wind_steps+=1
			var axis=Vector2.from_angle(boot_angle)
			var power=1.+b.kit.mastery*.094
			cut_wind(b,here,axis,power,b.kit.level[BOOTS],false,.0)
			if b.flash_step>0. and b.kit.level[BOOTS]>=3:
				cut_wind(b,here,-axis.rotated(.331),power,3,false,.045)
				cut_wind(b,here,-axis.rotated(-.331),power,3,false,.045)

func tick(b,dt:float):
	for i in range(casts.size()-1,-1,-1):
		var q=casts[i]
		q.age+=dt
		if q.age<.0:continue
		if resolve(b,q,dt):casts.remove_at(i)

func valid(v)->bool:
	return v and v.alive and v.ward<=0.

func locked(b,q:Cast,center:Vector2):
	if not valid(q.target) or center.distance_squared_to(q.target.pos)>291.:
		q.target=select(b,center,14.93,q.id)
	return q.target

func trace(b,q:Cast,style:String,at:Vector2,to:Vector2,scale:float,life:float=.288):
	var e=b.fx("craft",at,life,q.direction.angle(),scale,q.id,q.big,to,.0)
	e.style=style
	e.mode=q.mode
	return e

func resists(b,v)->bool:
	if v.kind!=b.ELITE:return false
	var after=v.get("control_after")
	return after!=null and after>b.time

func interrupt(b,v,duration:float)->bool:
	if v.kind==b.KING:return false
	if resists(b,v):
		v.chill=maxf(v.chill,duration)
		return false
	if v.kind==b.ELITE and v.get("control_after")!=null:v.set("control_after",b.time+1.5)
	v.stun=maxf(v.stun,duration)
	v.lift=.0
	v.leap=.0
	return true

func drag(b,v,goal:Vector2,force:float):
	if v.kind==b.KING:return
	v.velocity=(goal-v.pos).limit_length(5.73)*force

func resolve(b,q:Cast,dt:float)->bool:
	var id=q.id
	var r=q.radius
	var a=q.direction.angle()
	var force=q.strong
	var big=q.big
	var perfect=q.tier>=3
	var elapsed=q.age>=q.life-.0001
	var u=minf(1.,q.age/maxf(.001,q.life))
	match id:
		HALBERD:
			if big and valid(q.target):
				q.direction=q.base.direction_to(q.target.pos)
				q.end=q.target.pos
				a=q.direction.angle()
			var tip=b.stop_at(q.base,q.base+q.direction*clampf(q.base.distance_to(q.end)+2.,6.8,15.))
			trace(b,q,"glaive",q.base,tip,r,.241)
			for v in b.active:
				if not v.alive:continue
				var reach=r+v.radius
				var nearest=Geometry2D.get_closest_point_to_segment(v.pos,q.base,tip)
				if nearest.distance_squared_to(v.pos)>reach*reach:continue
				if b.world.cast(nearest,v.pos,.065,1.)<.999:continue
				var stop=v.plated or v.kind!=b.KING and not resists(b,v) and (v.leap>0. or v.winding>0.)
				if stop:
					v.plated=false
					interrupt(b,v,.411)
					crushed+=1
				var thrust=(57. if big else 37.)+(52. if stop else .0)
				b.strike(v,thrust*force,a,id,big,1.09)
				if stop and (perfect or big):
					var reach_break=3.476 if big else 2.752
					trace(b,q,"shatter",v.pos,v.pos,reach_break)
					b.blast(id,v.pos,26.*force,reach_break,big)
			return true
		SPIKE,HOOK:
			var v=q.target
			if q.phase==0:
				if not valid(v):
					v=select(b,q.base,14.,id)
					if not v:return true
					q.target=v
					q.direction=q.base.direction_to(v.pos)
					a=q.direction.angle()
				q.end=v.pos
				q.pos=q.base.lerp(q.end,minf(1.,q.age/.156))
				if q.age<.156:return false
				var tip=b.stop_at(q.base,q.end)
				if tip.distance_squared_to(q.end)>.0081:
					trace(b,q,"shatter",tip,tip,.937)
					return true
				b.strike(v,(36. if id==SPIKE else 27.)*force,a,id,big,.0)
				q.phase=1
				q.pos=q.end
				if id==SPIKE:
					if v.kind!=b.KING:b.frost(v,2.82 if q.tier>=2 else 1.36)
					var span=6.883 if q.tier>=2 else 4.73
					q.charge=b.world.cast(v.pos,v.pos+q.direction*span,v.radius,b.world.terrain(v.pos)+(.914 if v.kind==b.CROW else .0))
					if not resists(b,v):drag(b,v,v.pos+q.direction*span,8.19 if q.tier>=2 else 6.76)
				else:
					if interrupt(b,v,.32):drag(b,v,q.base+q.direction*1.641,6.842)
					q.hits.append(v.id)
				if not v.alive and not big and not perfect:return true
			if v.alive:
				var prev=q.pos
				q.pos=v.pos
				if id==HOOK and (big or q.tier>=2) and v.kind<b.KING and prev.distance_squared_to(q.pos)>.001:
					b.sweep_segment(prev,q.pos,.99,25.*force,id,true,.88,q.hits)
			if q.age<.465 and v.alive:return false
			if id==SPIKE:
				var hard=q.charge<.988 and b.world.cast(q.pos,q.pos+q.direction*1.081,v.radius,.37)<.999
				if hard or big or perfect or v.kind>=b.ELITE:
					var size=r*(1.729 if hard else 1.076)
					trace(b,q,"shatter",q.pos,q.pos,size,.423)
					b.blast(id,q.pos,(109. if hard else 35.)*force,size,big,.132)
					if perfect:
						for other in b.active:
							if other.alive and other.kind!=b.KING and other.pos.distance_squared_to(q.pos)<size*size:
								frozen+=1
								b.frost(other,1.817)
			else:
				var distance=q.end.distance_to(q.pos)
				var haul=minf(6.75,distance) if v.kind!=b.KING else .0
				if v.alive:b.strike(v,(21.+haul*7.85)*force,a,id,big,.581)
				if perfect or big:
					var spray=r*(1.17+.037*haul)
					trace(b,q,"impact",q.pos,q.pos,spray)
					b.blast(id,q.pos,(19.+haul*2.712)*force,spray,big)
			return true
		KILN:
			var v=locked(b,q,q.base)
			if v:q.end=v.pos
			q.pos=q.base.lerp(q.end,u)
			if not elapsed:return false
			var heat=(21.+q.charge*.64)*force
			trace(b,q,"kiln",q.end,q.end,r,.471)
			b.blast(id,q.end,heat,r,big,.0,1.13)
			if perfect:b.schedule("pulse",q.end,.319,heat*.463,r*1.219,id,big)
			return true
		DRUM:
			trace(b,q,"beat",b.p,b.p,r,.326)
			b.blast(id,b.p,((24.+13.*q.charge) if q.linked else 14.)*force,r,big,.452 if perfect and q.linked else .0,2.21 if q.linked else .472)
			if q.linked and (big or b.kit.picked.size()<4):b.pause_hit(.276 if big else .143)
			return true
		BALLISTA:
			if q.age>=q.next:
				q.next+=1.724/q.mode
				var v=select(b,q.base,15.,BALLISTA)
				if v:
					q.end=v.pos
					q.direction=q.base.direction_to(q.end)
					var pierce=(perfect and q.ticks==q.mode-1) or (big and q.ticks%2==1)
					var tip=b.stop_at(q.base,q.end+q.direction*(6. if pierce else .0))
					trace(b,q,"bolt",q.base,tip,r*(2.281 if pierce else 1.),.168)
					if pierce:
						b.sweep_segment(q.base,tip,r*2.247,24.*force,id,big)
					elif tip.distance_squared_to(q.end)<.004:b.strike(v,18.*force,q.direction.angle(),id,big,.74)
					if big and q.ticks==q.mode-1 and b.stop_at(q.base,q.end).distance_squared_to(q.end)<.004:
						trace(b,q,"shatter",q.end,q.end,3.177)
						b.blast(id,q.end,17.*force,3.177,big)
				q.ticks+=1
				if q.ticks>=q.mode:return true
			return elapsed
		BRUSH:
			var n=q.points.size()-1
			var target_step=ceili(u*n)
			while q.phase<target_step:
				var from=q.points[q.phase]
				var end=q.points[q.phase+1]
				q.phase+=1
				b.sweep_segment(from,end,r,(36.+41.*q.charge)*force,id,big,.821,q.hits)
				trace(b,q,"stroke",from,end,r,.378)
			if elapsed:
				if perfect and n>1:
					var from=q.points[n]
					var end=b.stop_at(from,q.points[0])
					trace(b,q,"stroke",from,end,r,.416)
					b.sweep_segment(from,end,r,(27.+32.*q.charge)*force,id,big)
				if big and q.mode==2:
					var tip=b.stop_at(q.base,q.end+q.direction*4.36)
					trace(b,q,"stroke",q.base,tip,r*1.52,.413)
					b.sweep_segment(q.base,tip,r*1.28,(34.+35.*q.charge)*force,id,true)
			return elapsed
		LOT:
			if q.age<q.next:return false
			var v=answer_target(b,id,q.base,14.49) if not q.ticks and q.target else null
			if not v:v=select(b,q.base,14.49,id,q.hits)
			# When a boss is hidden behind healthy fodder, keep the last lot for it.
			if big and q.ticks==q.mode-1 and valid(b.boss) and b.boss not in q.hits and b.boss.pos.distance_squared_to(q.base)<209.96:
				v=b.boss
			if not v:return true
			var cut=1.-float(v.hp)/v.max_hp
			var power=(37.+cut*59.)*force*(1.+q.charge)
			if v.kind>=b.ELITE:power*=(2.173+1.431*cut if big else 1.462)
			if v.kind<b.ELITE and cut>=(.61 if q.tier>=2 else .76):
				power=maxf(power,v.hp*6./maxf(.101,b.power))
				executions+=1
			trace(b,q,"execution",v.pos,v.pos,1.+cut,.307)
			q.hits.append(v)
			b.strike(v,power,b.radial_angle(q.base,v.pos),id,big,1.79)
			if perfect and not v.alive:q.charge=minf(1.,q.charge+.35)
			q.next=q.age+.124
			q.ticks+=1
			return (v.alive and not big) or q.ticks>=q.mode
		VENOM:
			var v=q.target
			if v and v.alive:q.end=v.pos
			if not v or not v.alive:
				if perfect and v and v.hp<=0.:
					trace(b,q,"venom",q.end,q.end,r,.592)
					b.blast(id,q.end,24.517*force,r,big)
				if q.linked or q.ticks>=q.mode:return true
				v=select(b,q.end,3.714,id)
				if not v:return true
				trace(b,q,"hop",q.end,v.pos,r,.345)
				q.target=v
				q.linked=true
				q.end=v.pos
			if q.age>=q.next and q.ticks<q.mode:
				q.next=q.age+.308
				q.ticks+=1
				var bite=(23. if big else 19.)*(1.4 if q.tier>=2 and v.kind>=b.ELITE else 1.)
				b.strike(v,bite*(1.+2.43*q.charge)*force,b.radial_angle(q.base,v.pos),id,big,.066)
				q.charge=.0
				if q.ticks==2 and not q.linked:
					var other=select(b,q.end,3.219,id,[v])
					if other:
						var child=reserve(id,q.tier,big,q.end,other.pos,force*.839,r,.023,1.394)
						child.target=other
						child.mode=3
						child.linked=true
						child.next=.059
						q.linked=true
						trace(b,q,"hop",q.end,other.pos,r,.324)
			return elapsed or (q.ticks>=q.mode and v.alive)
		SOLAR:
			var v=locked(b,q,b.p)
			if not v:return elapsed
			q.base=b.p+q.direction.orthogonal()*q.charge*.557
			q.end=b.stop_at(q.base,v.pos)
			if q.age>=q.next:
				q.next=q.age+.166
				q.ticks+=1
				var heat=(6.42+q.ticks*2.12)*force*(1.21 if v.kind>=b.ELITE else 1.)
				if perfect:b.sweep_segment(q.base,q.end,r,heat,id,big,.069)
				elif q.end.distance_squared_to(v.pos)<.01:b.strike(v,heat,b.radial_angle(q.base,v.pos),id,big,.079)
			return q.ticks>=q.mode or elapsed
		LUNES:
			var prior=maxf(0.,u-dt/q.life)
			for side in [-1.,1.]:
				var axis=q.direction*side
				var start=q.base+axis*q.charge*(1.-prior*prior)
				var finish=q.base+axis*q.charge*(1.-u*u)
				b.sweep_segment(start,finish,r,26.*force,id,big,.724,q.hits)
			if elapsed:
				trace(b,q,"moon",q.base,q.base,2.142,.31)
				b.blast(id,q.base,21.*force,2.142,big)
				if perfect:
					var tip=b.stop_at(q.base,q.base-q.direction.orthogonal()*6.72)
					trace(b,q,"bolt",q.base,tip,r*1.92,.255)
					b.sweep_segment(q.base,tip,r,24.*force,id,big)
			return elapsed
		BANNER:
			var v=locked(b,q,q.pos)
			if not v:return elapsed
			q.end=v.pos
			q.pos=q.pos.move_toward(q.end,dt*(36. if big else 26.1))
			if q.pos.distance_squared_to(q.end)<.386:
				b.strike(v,26.*force,(q.end-q.base).angle(),id,big,.89)
				if perfect:
					trace(b,q,"soul",q.end,q.end,1.942,.267)
					b.blast(id,q.end,11.*force,1.942,big)
				return true
			return elapsed
		DEER,BOOTS:
			var from=q.pos
			q.pos=q.base.lerp(q.end,u)
			var damage=(37.+4.68*q.charge) if id==DEER else 38.
			b.sweep_segment(from,q.pos,r,damage*force,id,big,1.562,q.hits)
			if id==DEER and perfect:
				var n=ceili(5.*u)
				if n>q.phase:
					q.phase=n
					trace(b,q,"plum",q.pos,q.pos,r*1.29,.731)
					b.blast(id,q.pos,9.782*force,r*1.29,big)
					for v in b.active:
						if v.alive and v.kind!=b.KING and v.pos.distance_squared_to(q.pos)<r*r*1.72:
							v.chill=maxf(v.chill,1.41)
			return elapsed


		SHIELD:
			if q.age>=q.next:
				q.next=q.age+.081
				for v in b.active:
					if not v.alive or v in q.hits:continue
					var delta=v.pos-q.base
					if absf(delta.dot(q.direction))>1.+v.radius or absf(delta.cross(q.direction))>r+v.radius:continue
					q.hits.append(v)
					if perfect:interrupt(b,v,.419)
					b.strike(v,54.*force,a,id,big,5.411)
					trace(b,q,"impact",v.pos,v.pos,1.4,.234)
			if elapsed:
				var tip=b.stop_at(q.base,q.base+q.direction*(8.213 if big else 5.117))
				trace(b,q,"rampart",q.base,tip,r,.23)
				b.sweep_segment(q.base,tip,r*.717,24.*force,id,big,3.14)
			return elapsed
		BASKET:
			if q.phase==0:
				q.pos=q.base.lerp(q.end,minf(q.age/.285,1.))
				if q.age>=.285:
					q.phase=1
					q.end=b.world.free_point(q.end,.211)
					trace(b,q,"petal",q.end,q.end,r,.432)
					b.blast(id,q.end,25.*force,r,big)
			else:
				var d=q.pos.distance_to(b.p)
				if d<2.133 or big and q.age>1.066:
					q.pos=q.pos.move_toward(b.p,dt*14.26)
					if d<.692:
						var saved=b.energy
						b.restore_ultimate(1.38 if big else 1.92)
						petal_gain+=b.energy-saved
						b.weave.flower(b)
						trace(b,q,"petal",b.p,b.p,.68,.231)
						if perfect:b.blast(id,b.p,11.45*force,2.682,big,.0,3.39)
						return true
			return elapsed
		GLASS:
			if not elapsed:return false
			trace(b,q,"hourglass",q.base,q.base,r,.358)
			for j in q.nearby.size():
				var v=q.nearby[j]
				if not valid(v):continue
				var walked=.0
				if v.kind!=b.KING and not resists(b,v):
					var prev=v.pos
					var height=1.39 if v.kind==b.CROW else .0
					var back=(q.points[j]-v.pos).limit_length(8.64)
					v.pos=b.world.walk(v.pos,back,v.radius,height)
					v.delta=v.pos.distance_squared_to(b.p)
					v.velocity=Vector2.ZERO
					if perfect:interrupt(b,v,.661)
					walked=prev.distance_to(v.pos)
					if walked>.39:trace(b,q,"rewind",prev,v.pos,.87,.216)
				b.strike(v,(34.+walked*9.)*force,b.radial_angle(q.base,v.pos),id,big,.0)
			return true
		FISH:
			var v=locked(b,q,q.base)
			if v:q.end=v.pos
			q.pos=q.base.lerp(q.end,u)+q.direction.orthogonal()*sin(u*PI)*1.164*(1. if q.mode==0 else -1.)
			if not elapsed:return false
			var hot=q.mode==1
			var harmonized=false
			if hot and perfect:
				for ground in b.fire:
					if ground.age<ground.life-.1 and ground.p.distance_squared_to(q.end)<ground.r*ground.r:
						ground.age=ground.life-.05
						harmonized=true
						break
			if not hot and q.tier>=2:
				for enemy in b.active:
					if enemy.alive and enemy.kind!=b.KING and enemy.pos.distance_squared_to(q.end)<r*r:
						b.frost(enemy,1.949)
			if v:
				if hot and v.ice_until>b.time:harmonized=true
				if not hot:b.frost(v,2.414)
				b.strike(v,24.*force,a,id,big,.861)
			if harmonized:
				converted+=1
				b.blast(id,q.end,31.*force,r*1.25,big)
			trace(b,q,"tai",q.end,q.end,r*(1.25 if harmonized else .54),.315)
			return true
		WINE:
			var v=answer_target(b,id,b.p,10.4) if q.target else null
			if not v:v=b.nearest(b.p,10.4)
			if v:q.end=v.pos
			var at=b.stop_at(b.p,q.end)
			trace(b,q,"wine",b.p,at,r,.256)
			b.blast(id,at,(18.+q.charge*35.)*force,r,big,.0,2.128)
			return true
		BAMBOO:
			if q.age>=q.next:
				q.next=q.age+.113
				var a1=q.points[0]
				var a2=q.points[q.points.size()-1]
				for v in b.active:
					if not v.alive or v in q.hits or v.pos.distance_squared_to(q.base)>61.:continue
					if Geometry2D.get_closest_point_to_segment(v.pos,a1,a2).distance_squared_to(v.pos)>(r+v.radius)*(r+v.radius):continue
					q.hits.append(v)
					interrupt(b,v,.399)
					if v.kind!=b.KING:v.chill=maxf(v.chill,.998)
					b.strike(v,28.*force,a+PI*.5,id,big,.58)
			if elapsed and perfect:
				var toward=-q.direction.orthogonal()
				for j in range(0,q.points.size(),2):
					var root=q.points[j]
					var tip=b.stop_at(root,root+toward*5.014)
					trace(b,q,"sprout",root,tip,.498,.293)
					b.sweep_segment(root,tip,.674,19.*force,id,big)
			return elapsed
		WHISK:
			trace(b,q,"whisk",q.base,q.end,r,.353).width=q.charge
			for v in b.active:
				if not v.alive or q.base.distance_squared_to(v.pos)>r*r:continue
				var yaw=(v.pos-q.base).angle()
				if absf(angle_difference(a,yaw))>q.charge:continue
				var vigor=v.get("vigor_until")
				var remove=vigor!=null and vigor>b.time
				if remove:
					v.set("vigor_until",.0)
					dispelled+=1
					trace(b,q,"thread",q.base,v.pos,.86,.241)
				b.strike(v,(73. if remove else 21.)*force,yaw,id,big,1.672)
			for i in range(b.missiles.size()-1,-1,-1):
				if i>=b.missiles.size():continue # A patrol may leave unrelated shots.
				var feather=b.missiles[i]
				var delta=feather.p-q.base
				if delta.length_squared()>r*r or absf(angle_difference(a,delta.angle()))>q.charge:continue
				b.missiles.remove_at(i)
				trace(b,q,"sprout",feather.p,feather.p-delta.normalized()*.869,.394,.166)
				if perfect or big:
					var victim=b.nearest(feather.p,12.)
					if victim:
						trace(b,q,"thread",feather.p,victim.pos,.86,.241)
						b.strike(victim,59.*force,b.radial_angle(feather.p,victim.pos),id,big,.84)
			return true
		RIDGE:
			if q.age<q.next:return false
			q.next=q.age+.083
			var from=q.pos
			q.phase+=1
			q.pos=q.base.lerp(q.end,q.phase/float(q.mode))
			trace(b,q,"fissure",from,q.pos,r,.414)
			b.blast(id,q.pos,(23.+q.phase*.863)*force,r,big,.0,1.419)
			if q.phase>=q.mode and perfect:
				for side in [-1.,1.]:
					var tip=b.stop_at(q.end,q.end+q.direction.rotated(.773*side)*3.773)
					trace(b,q,"fissure",q.end,tip,r,.473)
					b.sweep_segment(q.end,tip,r*.817,31.*force,id,big)
			return q.phase>=q.mode
		FOX:
			if q.phase==0 and q.age>=.139:
				q.phase=1
				var heavy=perfect or big
				var tip=b.stop_at(q.base,q.end+q.direction*2.67)
				match q.mode:
					1:
						b.slash(q.base,a,r*(3.886 if heavy else 2.816),(32. if heavy else 23.)*force,heavy,id)
					2:
						trace(b,q,"glaive",q.base,tip,.911)
						b.sweep_segment(q.base,tip,r*(.884 if heavy else .48),(32. if heavy else 23.)*force,id,heavy,1.44)
					3:
						trace(b,q,"impact",q.end,q.end,r*1.947,.349)
						b.blast(id,q.end,(32. if heavy else 22.)*force,r*1.947,heavy,.487 if heavy else .166,2.59)
					4:
						trace(b,q,"thread",q.base,q.end,1.14,.218)
						b.schedule("pulse",q.end,.145,(32. if heavy else 21.)*force,r*1.593,id,heavy)
			return elapsed
		COMPASS:
			var v=select(b,q.base,14.,SOLAR)
			if v:q.end=v.pos
			var glyph=trace(b,q,"phase",q.base,q.end,r,.287)
			match q.mode:
				0:
					var tip=b.stop_at(q.base,q.end+q.base.direction_to(q.end)*3.867)
					glyph.tip=tip
					b.sweep_segment(q.base,tip,.822,24.*force,id,big)
				1:b.blast(id,q.end,18.*force,r*1.632,big,.0,3.167)
				2:b.blast(id,q.end,19.*force,r,big,.478,.023)
				3:
					b.blast(id,q.end,17.*force,r,big)
					b.schedule("pulse",q.end,.271,13.*force,r*.973,id,big)
				4:b.blast(id,q.end,31.*force,r*.886,big,.144)
			return true
	return true
