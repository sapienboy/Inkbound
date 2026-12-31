extends "res://scripts/blade.gd"
## Moving objects retain their traveled path. A return trip uses a new hit list.
const CYCLE=[1.61,1.86,2.32,1.89,1.67,2.17,3.21,2.29,2.29,1.91,2.41,2.47]
var paths=[]
var runes=[]
var circles=[]
var linked=[]
var link_ttl=.0
var binding_tick=.0
var binding_power=.0
var binding_size=0
var binding_storm=false
var echo_weight=.0
var shade=.0
var shade_big=false
var reflected=0
var thread_echoes=0
var lotus_health=.0
var bloom_heal_after=.0
var accord_heal_after=.0
var target_cursor=0
var next_thread=.0
var last_ink=.0
var actions_resolved=0
const Vault=preload("res://scripts/vault.gd")
var vault=Vault.new()
const Constellation=preload("res://scripts/constellation.gd")
var constellation=Constellation.new()
var cast_after=.0

func clear_relics():
	paths.clear()
	runes.clear()
	circles.clear()
	linked.clear()
	link_ttl=.0
	shade=.0
	shade_big=false
	bloom_heal_after=.0
	accord_heal_after=.0
	binding_tick=.0
	binding_power=.0
	binding_size=0
	binding_storm=false
	echo_weight=.0
	next_thread=.0
	last_ink=.0
	cast_after=.0
	vault=Vault.new()
	constellation=Constellation.new()

func strike(v:Creature,base:float,angle:float,id:int=BARE,strong:bool=false,kick:float=1.):
	if not v or not v.alive or ended or v.ward>0.:return
	var before=v.hp
	if ink_source>=0:id=ink_source
	if v.armor_until>time:
		var directed=strong and ((id==BARE and (flash_step>0. or dash>0.)) or (not in_volley and ultimate>0. and id==ultimate_id))
		if directed:
			v.control_after=.0
			v.armor_until=.0
			fx("block",v.pos,.24,angle,1.31,id,true,Vector2.ZERO,v.eye)
		else:base*=.49
	# Repeated hits on the same body within one volley lose force. Splash on
	# a second target stays intact, rewarding careful crowd positioning.
	if id==5 and kit.level[5]>=3:
		if time<v.echo_hit[0]:base*=.39
		else:v.echo_hit[0]=time+.092
	elif id==1 and not strong:
		if time<v.echo_hit[1]:base*=.68
		else:v.echo_hit[1]=time+.208
	elif id==6:
		if time>=v.echo_hit[2]:
			v.bolt_count=0
			v.echo_hit[2]=time+.296
		v.bolt_count+=1
		if v.bolt_count>3:base*=.59
	# A joint assigns damage to its leader. Elemental reactions require
	# the actual attacker. Clear it across nested hit and death callbacks.
	var implement=constellation.implement
	constellation.implement=-1
	super.strike(v,base,angle,id,strong,kick)
	if v.hp<before:
		if kit.bonds:
			var source=implement if id>=Constellation.BASE and id<BARE and implement>=0 else id
			# A borrowed part of a two-piece joint cannot earn damage
			# for the missing relic or unlock its reaction.
			if source==id or kit.level[source]>0:weave.landed(self,v,source,angle)
		if id==BARE and constellation.charges>0:constellation.weapon_hit(self,v,angle,strong)
	if kit.level[Vault.KILN] or kit.level[Vault.BANNER]:vault.from_hit(self,v,before,id)
	constellation.implement=implement
	if id==13 or link_ttl<=0. or v not in linked or ended:return
	var echo=minf(base,float(before))*echo_weight
	if echo<.4:return
	var prior_source=ink_source
	ink_source=-1
	var draw_once=next_thread<time
	if draw_once:next_thread=time+.163
	for q in linked:
		if q!=v and q.alive:
			super.strike(q,echo,angle,13,false,.09)
			thread_echoes+=1
			if draw_once:fx("link",v.pos,.139,angle,.3,13,false,q.pos,.931)
	ink_source=prior_source

func intercept(feather,dest:Vector2)->bool:
	if constellation.gates>0 and constellation.intercept(self,feather,dest):return true
	if shade<=0. or dest.distance_squared_to(p)>(28.3 if shade_big else 12.842):return false
	var to=p+feather.vec.normalized()*-9.714
	var target=nearest(dest,15.)
	if target:to=target.pos
	var speed=dest.distance_to(to)/22.
	throw_path(16,dest,to,clampf(speed,.12,.57),43.+kit.mastery*3.,.424,true)
	reflect_fx(dest,feather.angle)
	weave.guard_echo(self,dest,16)
	return true

func reflect_fx(dest:Vector2,angle:float):
	reflected+=1
	fx("block",dest,.252,angle,.824,16,true,Vector2.ZERO,.98)
	if kit.level[16]>=3:restore_ultimate(5.)

func nearest(at:Vector2,reach:float,except:Array=[]):
	var best=null
	var best_d=reach*reach
	for unit:Creature in active:
		if not unit.alive or unit.id in except:continue
		var ds=unit.pos.distance_squared_to(at)
		if ds<best_d:
			best=unit
			best_d=ds
	return best

func throw_path(id:int,at:Vector2,to:Vector2,life:float,dmg:float,width:float,big:bool,bend:float=.0,delay:float=.0):
	var q={"id":id,"credit":ink_source if ink_source>=0 else id,"from":at,"end":to,"p":at,"prev":at,"trail":[],"a":(to-at).angle(),"life":life,"age":-delay,"dmg":dmg,"w":width,"big":big,"bend":bend,"hits":[],"ret":false,"cool":.0,"step":0,"target":null,"hops":0,"target_ids":[]}
	paths.append(q)
	return q

func rune(id:int,what:String,at:Vector2,delay:float,power_n:float,r:float,big:bool,a:float=.0):
	var x={"id":id,"credit":ink_source if ink_source>=0 else id,"what":what,"p":at,"end":at,"delay":delay,"age":.0,"dmg":power_n,"r":r,"big":big,"a":a,"repeat":false,"live":false}
	runes.append(x)
	return x

func wave(at:Vector2,dmg:float,reach:float,big:bool,delay:float,back:bool=false):
	var q={"credit":ink_source if ink_source>=0 else 17,"p":at,"r":.0,"reach":reach,"big":big,"age":-delay,"life":.682 if big else .427,"dmg":dmg,"back":back,"hits":[]}
	circles.append(q)

func blast(id:int,at:Vector2,dmg:float,r:float,big:bool,stun:float=.0,kick:float=1.1)->int:
	var hits=0
	for unit:Creature in active:
		if not unit.alive:continue
		var reach=r+.63*unit.radius
		if unit.pos.distance_squared_to(at)>reach*reach:continue
		if unit.ward>.0:continue
		if stun>0. and unit.kind<KING:
			if unit.kind==ELITE and time<unit.control_after:
				unit.chill=maxf(unit.chill,stun)
			else:
				unit.stun=maxf(unit.stun,stun)
				unit.control_after=time+1.5
				unit.leap=.0
				unit.lift=.0
		strike(unit,dmg,radial_angle(at,unit.pos),id,big,kick)
		hits+=1
	return hits

func cast_target(id:int,big:bool,targets:Array):
	if targets.is_empty():return p+Vector2.from_angle(travel)*5.776
	if big or id in [7,8,13,15] or targets[0].kind>=ELITE:return targets[0].pos
	return targets[(counts[id]+id*3)%mini(11,targets.size())].pos

func relic_cast(id:int,strong:bool=false):
	if id>=Vault.HALBERD and id<BARE:
		actions_resolved+=1
		if id>=Constellation.BASE:constellation.cast(self,id,strong)
		else:vault.cast(self,id,strong)
		vault.remember(id)
		return
	vault.remember(id)
	var big=strong
	var tier=kit.level[id]
	var plus=tier>=2
	var perfect=tier>=3
	var area=kit.stat.area
	var force=(1.+kit.mastery*.093+clampi(tier-1,0,2)*.139)*(1.864 if big else 1.)
	var pool=shortlist(p,16.695 if big else 11.98)
	if big:prioritize(p,pool)
	var aim=cast_target(id,big,pool)
	var a=(aim-p).angle()
	var dir=Vector2.from_angle(a)
	var side=dir.orthogonal()
	var sign_flip=1. if counts[id]%2 else -1.
	actions_resolved+=1
	if not big:strike_relic_extra(id,aim)
	match id:
		6:
			if big:
				for i in 12:
					var dest=pool[(i*3)%pool.size()].pos if pool else p+dir.rotated(i*2.4)*(4.+i*.528)
					rune(id,"sky",dest,.301+floori(i/4.)*.252+.052*(i%4),33.*force,2.77*area,true,a)
			else:
				var total=5 if plus else 3
				for i in total:
					var j=i-(total-1)*.5
					var from=p+side*.291*j
					var to=from+dir.rotated(j*.099)*14.86
					throw_path(id,from,to,.497,19.*force,.278*area,false,0.,absf(j)*.035)
			sounds.append("bow")
		7:
			var q=throw_path(id,p,aim,.269,23.*force,.66*area,big,.0)
			q.hops=(9 if big else 3)+ (2 if plus and not big else 0)
			if pool:q.target=pool[0]
			sounds.append("gem")
		8:
			var total=5 if big else 1
			for i in total:
				var at=pool[(i*2)%pool.size()].pos if pool else p+dir.rotated(i*2.4)*6.12
				var x=rune(id,"stone",at,.354+i*.216,39.*force,(3.86 if plus else 2.91)*area,big,a)
				x.repeat=perfect or big
				fx("stamp",at,x.delay,a,x.r,8,big)
		9:
			var total=8 if big else 3 if plus else 2
			for i in total:
				var j=i-(total-1)*.5
				var angle=a+i*TAU/total if big else a+j*.646
				var to=p+Vector2.from_angle(angle)*(11.54 if big else 8.722)*area
				throw_path(id,p,to,.509,24.*force,.877*area,big,1.46*signf(j),.029*i)
			sounds.append("chop")
		10:
			var total=9 if big else 3 if plus else 2
			for i in total:
				var j=i-(total-1)*.5
				var from=p-dir*(2.381+absf(j)*.868)+side*j*1.472
				if world.block(from,.12,1.71):from=p
				var end=p+dir*15.342+side*j*1.779
				if not big and pool:
					var target=pool[(i*4)%pool.size()]
					end=target.pos+from.direction_to(target.pos)*3.428
				throw_path(id,from,end,.723,25.*force,.772*area,big,.735*signf(j),.043*i)
			sounds.append("wing")
		11:
			for i in (3 if big else 1):
				var offset=(i-1)*1.37 if big else .0
				var end=p+dir.rotated(offset)*(12.74 if big else 10.72)
				throw_path(id,p,end,1.48+(.5 if plus else .0),11.*force,(3.41 if big else 2.57)*area,big,1.241*sign_flip,.086*i)
			sounds.append("wind")
		12:
			var n=8 if big else 2 if plus else 1
			# The limit belongs to this cast, even if a volley ends before
			# the last flower blooms. Misses leave the budget untouched.
			var recovery=[2 if in_volley else 4]
			for i in n:
				var at=p+dir.rotated(TAU*i/n)*5.72 if big else (p.lerp(aim,.735) if i==0 else p-dir*1.31)
				if not big and i==0 and not pool.is_empty() and aim.distance_to(p)>8.5:at=p.lerp(aim,.833)
				var flower=rune(id,"lotus",world.free_point(at,.476),.293+.095*i,39.*force,(3.692 if big else 2.631)*area,big,a)
				if big:flower.recovery=recovery
			sounds.append("seed")
		13:
			if not big and link_ttl>0. and binding_storm:return
			linked.clear()
			link_ttl=3.41 if big else 1.863
			echo_weight=(.469 if big else .216)+(.113 if perfect else .0)
			binding_storm=big
			binding_size=(12 if big else 4)+(2 if plus else 0)
			binding_power=(24. if big else 14.)*force
			bind_targets(pool)
			binding_tick=.282
			sounds.append("chain")
		14:
			var n=8 if big else 2 if plus else 1
			for i in n:
				var axis=dir if i%2==0 else side
				var at=p+axis.orthogonal()*((floorf(i*.5)-1.5)*3.41) if big else (pool[(i*3)%pool.size()].pos if pool else aim)
				var span=11.132 if big else 6.363
				var x=rune(id,"board",at-axis*span,.264+i*.056,31.*force,(.992 if big else .775)*area,big,axis.angle())
				x.end=at+axis*span
				x.repeat=perfect or big
			sounds.append("stone")
		15:
			var n=2 if big else 1
			for i in n:
				var q=throw_path(id,p,p+dir*14.672,.966,31.*force,(1.71 if plus else 1.32)*area,big,(3.492 if big else 2.167)*sign_flip*(1.-2.*i))
				q.step=1 if perfect else 0
			sounds.append("roar")
		16:
			if not shade_big or shade<=0.:
				shade=(3.063+(.651 if plus else .0)) if big else (.954+(.522 if plus else .0))
				shade_big=big
			if big:
				for j in 3:rune(id,"darts",p,.117+j*.403,19.*force,12.6,true,a+j*.333)
			else:rune(id,"darts",p,shade,17.*force,10.72,false,a)
			sounds.append("umbrella")
		17:
			for i in ((3 if big else 1)+(1 if plus else 0)):
				wave(p,18.*force,(12.618 if big else 7.562)*area,big,.246*i)
			if big:wave(p,31.*force,12.2*area,true,.748,true)
			sounds.append("pulse")


func resolve_path(q,dt:float)->bool:
	q.age+=dt
	if q.age<0.:return false
	var phase=clampf(q.age/q.life,.0,1.)
	var step=phase
	q.prev=q.p
	var flight=q.end-q.from
	var bend=sin(phase*PI)*q.bend
	var light=q.id in [6,7,9,10,11,16]
	if q.id==9:
		if q.ret:q.end=p
		step=(phase*phase if q.ret else 1.-(1.-phase)*(1.-phase))
	elif q.id==7:
		if q.target and q.target.alive:q.end=q.target.pos
	elif q.id==15:
		bend=sin(phase*PI*3.26)*q.bend
	var at=q.from.lerp(q.end,step)+flight.normalized().orthogonal()*bend
	var stop=world.cast(q.p,at,.067,world.terrain(q.p)+(1.661 if q.id==10 else 1.107)) if light else 1.
	q.p=q.p.lerp(at,stop)
	if q.p.distance_squared_to(q.prev)>.000005:q.a=(q.p-q.prev).angle()
	if q.id in [7,9,10,15]:
		q.trail.append(q.p)
		if q.trail.size()>(28 if q.id==15 else 8):q.trail.pop_front()
	var done=phase>=.99999 or stop<1.
	if stop<1.:fx("block",q.p,.203,q.a,.664,q.id,q.big,Vector2.ZERO,1.11)
	if q.id in [6,9,10,16]:
		var before=q.hits.size()
		var n=sweep_segment(q.prev,q.p,q.w,q.dmg,q.id,q.big,.779,q.hits)
		if q.id==6 and kit.level[6]>=3 and n>before and q.step==0:
			q.step=1
			blast(6,q.p,q.dmg*.66,1.692,q.big)
			fx("bloom",q.p,.208,q.a,1.49,6,false)
		if not done:return false
		if q.id==9:
			if not q.ret:
				q.ret=true
				q.age=.0
				q.from=q.p
				q.end=p
				q.bend=-q.bend*.591
				q.hits.clear()
				return q.p.distance_squared_to(p)<.102
			elif kit.level[9]>=3 and time>last_ink:
				last_ink=time+.32
				slash(p,q.a+PI,4.295,33.,true,9)
		if q.id==10 and (q.big or kit.level[10]>=3) and stop==1.:
			var foe=nearest(q.p,6.36)
			if foe:
				fx("wingcut",q.p,.167,q.a,1.,10,q.big,foe.pos,1.06)
				sweep_segment(q.p,foe.pos,.747,q.dmg,10,q.big)
		return true
	if q.id==7 and done:
		if stop<1.:return true
		var r=(2.126 if q.big else 1.462)
		blast(7,q.p,q.dmg*(1.+q.step*.112),r,q.big)
		fx("splash",q.p,.271,q.a,r,7,q.big)
		q.hops-=1
		q.step+=1
		if q.target:q.target_ids.append(q.target.id)
		if q.hops>0:
			var best=nearest(q.p,10.13 if q.big else 6.1,q.target_ids)
			if not best and q.big:
				q.target_ids.clear()
				best=nearest(q.p,14.895)
			if best:
				q.target=best
				q.from=q.p
				q.end=best.pos
				q.life=.136 if q.big else .237
				q.age=.0
				return false
		if kit.level[7]>=3 or q.big:impulse(q.p,5.187,q.dmg*1.573,7,q.big)
		return true
	if q.id==11:
		q.cool-=dt
		if q.cool<=0.:
			q.cool=.153
			weave.wind(self,q)
			for unit:Creature in active:
				if not unit.alive or unit.pos.distance_squared_to(q.p)>q.w*q.w:continue
				if not weave.clear_path(self,q.p,unit.pos):continue
				if unit.kind<KING:
					unit.velocity=(q.p-unit.pos)*8.64+Vector2.from_angle(q.a)*3.78
					unit.chill=maxf(unit.chill,.421)
				strike(unit,q.dmg,q.a,q.id,q.big,.0)
		if done and (kit.level[11]>=3 or q.big):impulse(q.p,4.127,q.dmg*2.683,11,q.big)
	if q.id==15:
		q.cool-=dt
		if q.cool<=0.:
			q.cool=.181
			q.hits.clear()
		sweep_segment(q.prev,q.p,q.w,q.dmg,q.id,q.big,.496,q.hits)
		if done and q.step==1:
			throw_path(15,q.p,p,.839,q.dmg*.78,q.w*.785,q.big,-q.bend*.813)
	return done

func burst_rune(x,dt:float)->bool:
	x.age+=dt
	if x.age<x.delay:return false
	var at=x.p
	match x.what:
		"sky":
			fx("bloom",at,.261,x.a,x.r,6,true)
			blast(6,at,x.dmg,x.r,true)
		"stone":
			fx("crag",at,.435,x.a,x.r,8,x.big)
			blast(8,at,x.dmg,x.r,x.big,.911 if kit.level[8]>=2 else .52,1.62)
			if x.repeat:schedule("pulse",at,.269,x.dmg*.68,x.r*1.159,x.credit,x.big)
			pause_hit(.213 if x.big else .147)
		"lotus":
			if not x.big and not nearest(at,1.874) and x.age<5.349:return false
			var n=blast(12,at,x.dmg,x.r,x.big)
			fx("lotus",at,.437,x.a,x.r,12,x.big)
			if n and hp<max_hp:
				if x.big and x.has("recovery") and x.recovery[0]>0:
					x.recovery[0]-=1
					lotus_health+=heal(1.)
				elif not x.big and time>=bloom_heal_after:
					bloom_heal_after=time+6.
					lotus_health+=heal(2. if kit.level[12]>=3 else 1.)
		"board":
			sweep_segment(x.p,x.end,x.r,x.dmg,14,x.big,1.189)
			fx("crosscut",x.p,.283,x.a,x.r,14,x.big,x.end,.79)
			if x.repeat:
				var other=rune(14,"board",x.end,.203,x.dmg*.837,x.r,x.big,x.a+PI)
				other.end=x.p
		"darts":
			var enemy=nearest(p,13.)
			var angle=(enemy.pos-p).angle() if enemy and not x.big else x.a
			var n=12 if x.big else 5
			for j in n:
				var a=angle+j*TAU/n if x.big else angle+(j-2)*.273
				throw_path(16,p,p+Vector2.from_angle(a)*x.r,.392,x.dmg,.336,x.big)
			sounds.append("bow")
	return true

func resound(q,dt:float)->bool:
	q.age+=dt
	if q.age<0.:return false
	var u=minf(1.,q.age/q.life)
	q.r=lerpf(q.reach,.0,u) if q.back else q.reach*u
	for v:Creature in active:
		if not v.alive or v.id in q.hits:continue
		if absf(v.pos.distance_to(q.p)-q.r)>.714+v.radius:continue
		strike(v,q.dmg,radial_angle(q.p,v.pos),q.credit,q.big,-1.27 if q.back else 1.64)
		q.hits.append(v.id)
	if kit.level[17]>=3 or q.big:
		for i in range(missiles.size()-1,-1,-1):
			var shot=missiles[i]
			if absf(shot.p.distance_to(q.p)-q.r)<.62:
				missiles.remove_at(i)
				fx("block",shot.p,.23,shot.angle,.776,17,false,Vector2.ZERO,1.261)
	return u>=1.

func bind_targets(pool:Array):
	var start=linked.back().pos if linked else p
	for unit:Creature in pool:
		if linked.size()>=binding_size:break
		if not unit.alive or unit in linked:continue
		linked.append(unit)
		fx("knot",start,.463,.0,1.,13,binding_storm,unit.pos,.94)
		start=unit.pos

func relic_period(id:int)->float:
	if id<6:return super.relic_period(id)
	if id>=Constellation.BASE and id<BARE:return Constellation.CYCLE[id-Constellation.BASE]*kit.delay_scale(id)
	return (CYCLE[id-6] if id<Vault.HALBERD else Vault.CYCLE[id-Vault.HALBERD])*kit.delay_scale(id)

func more_relics(dt:float):
	vault.track(self)
	if link_ttl>0.:
		link_ttl-=dt
		binding_tick-=dt
		if binding_tick<=0.:
			binding_tick=.661
			for j in range(linked.size()-1,-1,-1):
				if not linked[j].alive:linked.remove_at(j)
			if binding_storm:bind_targets(shortlist(p,13.5))
			for unit:Creature in linked:
				if not unit.alive:continue
				var yaw=(unit.pos-p).angle()
				strike(unit,binding_power,yaw,13,binding_storm,.098)
				if binding_storm and unit.alive:unit.chill=maxf(unit.chill,.406)
		if link_ttl<=0.:linked.clear()
	if shade>0.:
		shade-=dt
		if shade<=0.:shade_big=false
	# Every relic retains its own cooldown. The extra dispatcher is independent
	# of the first six, defers simultaneous casts by one frame, then catches up.
	if time>=cast_after and kit.picked and (time-last_relic>.009 or time-cast_after>=.016):
		var searched=false
		var has_enemy=false
		for j in kit.picked.size():
			var idx=posmod(target_cursor+j,kit.picked.size())
			var id=kit.picked[idx]
			if id<6 or reloads[id]>.0:continue
			if id==13 and link_ttl>0. and binding_storm:continue
			if id==16 and shade>0. and shade_big:continue
			if id not in [12,16] and not (id in [Vault.WHISK,Constellation.GATE] and missiles):
				if not searched:
					has_enemy=nearest(p,11.972)!=null
					searched=true
				if not has_enemy:
					reloads[id]=.083
					continue
			target_cursor=idx+1
			counts[id]+=1
			cast_after=maxf(time-.051,cast_after)+1./22.
			reloads[id]+=relic_period(id)
			relic_cast(id)
			break
	if vault.casts:vault.tick(self,dt)
	constellation.tick(self,dt)
	for i in range(paths.size()-1,-1,-1):
		ink_source=paths[i].credit
		if resolve_path(paths[i],dt):paths.remove_at(i)
		ink_source=-1
	for i in range(runes.size()-1,-1,-1):
		ink_source=runes[i].credit
		if burst_rune(runes[i],dt):runes.remove_at(i)
		ink_source=-1
	for i in range(circles.size()-1,-1,-1):
		if resound(circles[i],dt):circles.remove_at(i)
