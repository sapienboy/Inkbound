extends RefCounted
## All gameplay simulation runs at 60Hz. No camera, frame-rate or audio RNG feeds into it.
const Road=preload("res://scripts/campaign.gd")
const Gear=preload("res://scripts/loadout.gd")
const Land=preload("res://scripts/valley.gd")
const FANG=0
const CROW=1
const ELITE=2
const KING=3
const BITE=0
const FEATHER=1
const CLAW=2
const RUSH=3
const SLAM=4
const CAP=145
const BARE=Gear.BARE
class Creature:
	const EYES=[.72,1.5,1.192,2.21]
	var id:int
	var kind:int
	var species=0
	var ridge=-1
	var hunt=-1
	var brace=.0
	var bite_damage=9
	var bite_reach=1.064
	var vigor_until=.0
	var cast_life=.0
	var action_time=-10.
	var touch_after=.0
	var control_after=.0
	var armor_until=.0
	var echo_hit=[-2.,-2.,-2.]
	var bolt_count=0
	var eye_level=.0
	var pos:Vector2
	var yaw:float
	var max_hp:int
	var hp:int
	var size:float
	var radius:float
	var speed:float
	var velocity=Vector2.ZERO
	var phase:float=.0
	var elite_mark=false
	var champion=false
	var armor=0.
	var plated=false
	var stun=.0
	var attack_count=0
	var ward=.0
	var aspect=2
	var cooldown:float=.0
	var dying:float=.0
	var recoil:float=.0
	var lift:float=.0
	var winding:float=.0
	var lock:float=.0
	var leap:float=.0
	var duration:float=.0
	var jump_speed:float=.0
	var chill:float=.0
	var ice_until=.0
	var venom_until=.0
	var heat_until=.0
	var cracked_until=.0
	var ice_tick:float=.0
	var fire_tick:float=.0
	var smash:float=.0
	var delta:float=.0
	var gone:bool=false
	var alive:bool:
		get:return not gone and hp>0
	var eye:float:
		get:return eye_level if eye_level>0. else EYES[kind]

var ridge=preload("res://scripts/ridge.gd").new()
var pack=preload("res://scripts/hunting_pack.gd").new()
var tide=preload("res://scripts/tide.gd").new()
var weave=preload("res://scripts/resonance.gd").new()
var rng=RandomNumberGenerator.new()
var world:Land
var kit:Gear
var seed_value:int
var p=Vector2.ZERO
var facing=.33
var travel=.04
var momentum=Vector2.ZERO
var push=Vector2.ZERO
var hp=100.
var max_hp:int:
	get:return Gear.life_at(kit.grade)
var defense:float:
	get:return clampf(kit.stat.guard+(kit.stat.still if kit.still_time>1. else .0),.0,.621)
const HERB_CHANCE=[.0075,.013,.09]
const HERB_LIFE=18.
const HERB_HEAL=12.
var drops=RandomNumberGenerator.new()
var energy=65.
var dash=0.
var dash_cd=0.
var dash_angle=.0
var shield=.0
var red=.0
var freeze=.0
var shake=.0
var time=.0
var chain=0
var max_chain=0
var chain_duration=.0
var kills=0
var got_hit=[0,0,0,0,0]
var loot_index=0
var mobs:Array[Creature]=[]
var active:Array[Creature]=[]
var warnings=[]
var missiles=[]
var chests=[]
var events=[]
var sounds=[]
var marks=[]
var texts=[]
var message=""
var message_left=.0
var next_pack=.0
var next_elite=13.
var next_fang=3.87
var next_bird=2.61
var seen_birds=0
var seen_fangs=0
var serial=0
var fx_serial=0
var tempest=false
var boss:Creature
var boss_enraged=false
var won=false
var dead=false
var ended:bool:
	get:return won or dead
var ultimate=.0
var ultimate_id=Gear.BARE
var protections=0
var reborn=false
var hurt_frame=0
var wounds_at=-60.
var ward_ready=.0
var shield_kills=0
var exposure=[0,0,0,0,0]
var hurt_sum=[0,0,0,0,0]
var blocks=[0,0,0]
var mushrooms=0
var foraged=0
var medicine_left=.0
var herb_spot=Vector2.ZERO
var herbs_next=.0
var shard_cd=.0
var attack_pause_until=.0
var in_volley=false
var furor:int:
	get:return Road.level(time)
var ferocity:float:
	get:return Road.aggression(time)
var gait=.0
var pose="idle"
var pose_age=.0
var pose_end=.0
var stride=.0
var motion=.0
var hit_power=.0
var site=-1
var aim_site=-1
var remaining:float:
	get:return maxf(0.,kit.boss_at-time)
var power:float:
	get:return kit.power(boss!=null)+(kit.stat.risk if hp<max_hp*.4 else 0.)

func _init(the_land:Land,run_seed:int):
	world=the_land
	seed_value=run_seed
	drops.seed=run_seed^0x453a4e83
	kit=Gear.new(run_seed)
	rng.seed=run_seed
	for i in 37:
		var a=2.39996*i+rng.randf()*.3
		var d=3.399+i*.301+rng.randf()*1.17
		create(CROW if i%8==6 else FANG,Vector2.from_angle(a)*d)
	aim_site=world.closest(p)

func notify(text:String,hold:float=1.7):
	message=text
	message_left=hold

func fx(name:String,at:Vector2,life:float,a:float=0.,r:float=1.,id:int=Gear.BARE,big:bool=false,other:Vector2=Vector2.ZERO,z:float=0.):
	fx_serial+=1
	var item={"name":name,"p":at,"age":0.,"life":life,"a":a,"r":r,"id":id,"big":big,"q":other,"z":z,"n":fx_serial}
	if events.size()>216:events.pop_front()
	events.append(item)
	if not sounds.has(name):sounds.append(name)
	return item

func pause_hit(strength:float,length:float=0.):
	shake=maxf(strength,shake)
	if length>0. and time>=attack_pause_until:
		freeze=maxf(minf(length,.036),freeze)
		attack_pause_until=time+(.7 if in_volley else .312)

func create(kind:int,at:Vector2)->Creature:
	var unit=Creature.new()
	serial+=1
	unit.id=serial
	unit.kind=kind
	var q=ferocity
	unit.hp=[12+roundi(q*36.+q*q*12.65),10+roundi(q*26.+q*q*8.42),165+roundi(476.*q+214.*q*q),5500][kind]
	unit.max_hp=unit.hp
	unit.size=[rng.randf_range(.804,1.076),rng.randf_range(.682,.892),1.58,1.296][kind]
	unit.speed=[rng.randf_range(2.19,3.137),3.694,2.314,1.916][kind]
	unit.radius=[unit.size*.368,.292,.654,1.281][kind]
	unit.pos=world.free_point(at,unit.radius,1.27 if kind==CROW else 0.)
	unit.yaw=(p-unit.pos).angle()
	unit.phase=rng.randf()
	unit.cooldown=1.18 if kind==KING else .594+1.62*rng.randf()
	mobs.append(unit)
	return unit

func frost(v:Creature,seconds:float):
	if not v.alive or v.ward>0.:return
	v.chill=maxf(v.chill,seconds)
	v.ice_until=maxf(v.ice_until,time+seconds)

func restore_ultimate(gain:float):
	energy=minf(100.,energy+gain*kit.stat.gain*(.066 if in_volley else 1.))

func spend_spring()->bool:return false

func hit_player(damage:int,angle:float,cause:int):
	if ended or kit.gate>=0:return
	exposure[cause]+=1
	if shield>0. or dash>0.:
		blocks[0 if dash>0. else 1]+=1
		return
	if ridge.parry(self):
		blocks[2]+=1
		return
	if spend_spring():
		blocks[2]+=1
		sounds.append("ward")
		shield=.842
		fx("gift",p,.439,.0,2.44,5)
		return
	if protections>0:
		blocks[2]+=1
		protections-=1
		sounds.append("ward")
		shield=.842
		fx("gift",p,.459,.0,2.415,3)
		return
	var amount=maxi(1,roundi(damage*Road.damage_scale(time)*(1.-defense)))
	hp=maxf(.0,hp-amount)
	got_hit[cause]+=1
	hurt_sum[cause]+=amount
	wounds_at=time
	chain=0
	chain_duration=.0
	hurt_frame+=1
	shield=.67
	red=.41
	push=Vector2.from_angle(angle)*2.67
	pause_hit(.28,.026)
	texts.append({"p":p,"num":amount,"age":0.,"hero":true,"z":2.74,"kind":cause,"big":true})
	fx("hurt",p,.314,angle,1.,2,true,Vector2.ZERO,1.17)
	if hp<=0 and 5 in kit.boons and not reborn:
		reborn=true
		hp=float(max_hp)
		shield=2.1
		energy=100.
		for enemy in active:
			if enemy.alive and enemy.kind<KING:
				enemy.velocity=(enemy.pos-p).normalized()*39.
		fx("gift",p,.914,.0,10.,4,true)
		notify("涅槃　·　浴火重生")
	elif hp<=0:
		dead=true
		pose="hurt"
		pose_age=.33
		pose_end=.47
		message_left=0.

# A direct hit often lands exactly at the victim's centre. In that case
# the blast continues away from the caster instead of defaulting to +X.
func radial_angle(center:Vector2,target:Vector2,fallback:float=INF)->float:
	var away=target-center
	if away.length_squared()<1e-8:
		away=target-p
		if away.length_squared()<1e-8:return fallback if is_finite(fallback) else facing
	return away.angle()

func strike(v:Creature,base:float,angle:float,id:int=Gear.BARE,strong:bool=false,kick:float=1.):
	if not v or not v.alive or ended:return
	if v.ward>0.:return
	var guard=v.armor
	# A braced wolf still takes damage. Heavy hand strikes, control or an
	# anti-armour weapon can break the stance before the red line fills.
	if v.brace>time:
		if (id==BARE and strong) or id in [18,19,24] or v.stun>.0:
			v.brace=.0
			fx("block",v.pos,.217,angle,1.12,id,true,Vector2.ZERO,v.eye)
		else:
			guard=maxf(guard,.42+.28*smoothstep(75.,990.,time))
			kick*=.12
	if v.plated:
		if id==BARE or v.delta<28.1:
			v.plated=false
			fx("block",v.pos,.322,angle,1.332,3,true,Vector2.ZERO,v.eye)
		else:guard=.781
	var factor=2. if 14 in kit.boons and v.kind>=ELITE and v.hp<v.max_hp*.30 else 1.
	var damage=maxi(1,roundi(base*power*(1.-guard)*factor))
	if v.kind==KING and not boss_enraged and v.hp-damage<=floori(v.max_hp*.5):
		damage=v.hp-floori(v.max_hp*.5)
		boss_enraged=true
		v.ward=.763
		v.cooldown=.0
		v.lock=.38
		v.leap=.0
		v.attack_count=0
		v.lift=.0
		v.stun=.0
		fx("quake",v.pos,.626,.0,5.92,2,true)
		sounds.append("rage")
		notify("妖王暴怒　·　留心脚下",1.37)
	v.hp-=damage
	if v.kind>=ELITE and not sounds.has("plate") and (strong or v.plated):sounds.append("plate")
	if v.hp<=0 and (v.kind>=ELITE or strong) and not sounds.has("finish"):sounds.append("finish")
	v.recoil=.118 if strong else .087
	var impact=kick*(.052 if v.kind==KING else .371 if v.kind==ELITE else 1.)
	v.velocity+=Vector2.from_angle(angle)*(2.12*impact)
	if v.kind>=ELITE or v.id%8==0 or (strong and v.id%6==1):
		var merge=false
		for num in texts:
			if not num.hero and num.kind==v.id and num.age<.154:
				num.num+=damage
				merge=true
				break
		if not merge:
			if texts.size()>=16:texts.pop_front()
			texts.append({"p":v.pos,"num":damage,"age":.0,"hero":false,"z":v.eye+(.9 if v.kind!=KING else 2.822),"kind":v.id,"big":strong or v.kind>=ELITE})
	if v.kind>=ELITE or events.size()<84 or v.id%4==0:fx("hit",v.pos,.193,angle,1. if strong else .68,id,strong,Vector2.ZERO,v.eye)
	if v.hp>0:return
	v.dying=.001
	v.velocity=Vector2.from_angle(angle)*minf(18.,4.4+impact*4.26)
	if v.kind==KING:
		v.velocity=Vector2.ZERO
		defeat_guardian(v)
		pause_hit(.746,.09)
		energy=100.
		if won:message_left=0.
		fx("vanish",v.pos,1.1,angle,7.,id,true)
	elif v.kind==ELITE:
		elite_drop(v)
		pause_hit(.39,.041)
	chain+=1
	if chain==100 or chain%500==0:sounds.append("sealburst")
	elif chain==30 or chain%100==0:sounds.append("rebound")
	max_chain=maxi(max_chain,chain)
	chain_duration=2.28
	kills+=1
	if 2 in kit.boons and protections<2:
		shield_kills=mini(360,shield_kills+1)
		if shield_kills>=360 and time>=ward_ready:
			protections+=1
			shield_kills=0
			ward_ready=time+21.
	restore_ultimate(6. if v.kind==ELITE else .082)
	if v.kind!=KING:
		var before=max_hp
		kit.add_xp([1,2,10][v.kind],remaining)
		if max_hp>before:
			# Gain only the new capacity. Wounds, including fractional ones, persist.
			hp+=max_hp-before
			if message_left<.24:notify("气血上限 +4　·　灵砂 +1",1.46)
		maybe_drop_herb(v)
	if v.id%3==1 or v.kind>=ELITE:
		marks.append({"p":v.pos,"a":angle,"age":.0,"k":v.phase,"radius":1.34 if v.kind>=ELITE else .49+v.phase*.256})
	if not won and Road.drop_ready(loot_index,kills,time) and kit.capacity()>kit.boxes+chests.size():
		chests.append({"p":world.free_point(v.pos,.52),"age":0.,"first":loot_index==0,"moving":false})
		loot_index+=1
		fx("find",v.pos,.673,angle,1.,id)
	if events.size()<136 or v.kind>=ELITE:fx("kill",v.pos,.386,angle,kick,id,strong,Vector2.ZERO,v.eye)

func defeat_guardian(_v:Creature):
	won=true

func heal(amount:float)->float:
	if hp<=0. or amount<=.0:return .0
	var old=hp
	hp=minf(float(max_hp),hp+amount)
	return hp-old

func maybe_drop_herb(v:Creature):
	# No periodic or low-health spawning. A dedicated stream keeps rewards
	# independent of formation RNG, box contents, and player decisions.
	if v.kind>=KING or v.ridge>=0 or medicine_left>0. or time<herbs_next:return
	if drops.randf()>=HERB_CHANCE[v.kind]:return
	var edge=world.LIMIT-1.2
	herb_spot=world.free_point(v.pos.clampf(-edge,edge),.461)
	medicine_left=HERB_LIFE
	herbs_next=time+23.
	mushrooms+=1
	if hp<max_hp and message_left<.12:notify("妖落灵芝　·　靠近拾取",1.26)

func elite_drop(_v:Creature):
	pass

func tick_loot(dt:float):
	for i in range(chests.size()-1,-1,-1):
		var chest=chests[i]
		chest.age+=dt
		var dist=chest.p.distance_to(p)
		if chest.age<.227:continue
		if chest.moving or dist<2.5 or chest.age>(.82 if chest.first else 3.72):
			chest.moving=true
			chest.p=chest.p.move_toward(p,dt*maxf(13.,dist*5.5))
			if dist<.49:
				chests.remove_at(i)
				if kit.found()==-1:
					notify("收得宝匣　·　可选法宝",1.31)
					fx("find",p,.367)

func form_pack(_dt:float):
	pass

func intercept(_feather,_dest:Vector2)->bool:
	return false

func guardian_attack(_v:Creature,_d:float):
	pass

func rush_radius(v:Creature,span:float)->float:
	if v.kind==KING:return 1.817
	if v.kind==ELITE:return 1.16
	return span+.36

func telegraph(v:Creature,target:Vector2,r:float,duration:float,n:int,source:int):
	var w={"owner":v,"p":target,"start":v.pos,"r":r,"life":duration,"age":.0,"damage":n,"kind":source,"number":1}
	if source==FEATHER and time>9. and seen_birds%2==0:w.number=3
	if source==FEATHER and (v.champion or v.kind==KING):w.number=5 if v.kind==KING else 3
	if source!=SLAM:
		if source==BITE or source==RUSH:
			target=v.pos+(target-v.pos).limit_length(33.*(.36 if source==RUSH else .436))
		var q=world.cast(v.pos,target,.093 if source==FEATHER else v.radius,1.1 if source==FEATHER else 0.)
		w.p=v.pos.lerp(target,q)
	warnings.append(w)
	if source==SLAM or source==RUSH:
		fx("alarm",target,duration,.0,r,2,false)
	v.lock=duration+.018
	v.winding=duration
	if v.armor_until>time:v.armor_until=minf(v.armor_until,time+duration)

func warn_attacks(v:Creature,d:float):
	if v.cooldown>0.:return
	match v.kind:
		KING:guardian_attack(v,d)
		ELITE:
			if v.champion and d<14.87 and v.attack_count%2==0:
				v.attack_count+=1
				v.cooldown=2.3
				telegraph(v,p+momentum*.28,2.37,.797,11,SLAM)
			elif d<11.98 and d>2.1 and world.cast(v.pos,p,.323)>.999:
				v.attack_count+=1
				v.cooldown=maxf(1.67,2.83-ferocity*.312)
				telegraph(v,p+(p-v.pos).normalized()*1.53,.865,.611,14,RUSH)
		CROW:
			if d>3.78 and d<13.47 and (time>=next_bird or v.champion):
				if world.cast(v.pos,p,.108,1.22)>.99:
					next_bird=time+(1.487 if boss else maxf(.804,1.24-ferocity*.145)+.73*(1.-smoothstep(12.,66.,time)))
					seen_birds+=1
					v.cooldown=maxf(1.69,3.09-ferocity*.372)
					var lead=minf(1.41,.396+d/11.9) if seen_birds%3!=0 and time>16. else .0
					telegraph(v,p+momentum*lead,.25,.43,6,FEATHER)
				else:v.cooldown=.367
		FANG:
			if d>2.68 and d<10.49 and (time>=next_fang or v.champion):
				if world.cast(v.pos,p,v.radius)>.999:
					next_fang=time+(1.17 if boss else maxf(.531,1.086-ferocity*.164)+.81*(1.-smoothstep(12.,66.,time)))
					seen_fangs+=1
					v.cooldown=maxf(1.42,3.08-ferocity*.51)
					var aim=p+momentum*(.737 if seen_fangs%3!=0 else .0)
					telegraph(v,aim+(aim-v.pos).normalized()*.891,.556,.41,9,BITE)
				else:v.cooldown=.312

func resolve_threats(dt:float):
	for i in range(warnings.size()-1,-1,-1):
		var w=warnings[i]
		w.age+=dt
		var v:Creature=w.owner
		if v.alive and v.stun<=.0 and w.age<w.life:continue
		warnings.remove_at(i)
		if not v.alive or v.stun>0.:continue
		var aim=(w.p-v.pos).angle()
		if w.has("volley"):
			pack.sent+=1
			v.brace=.0
		if w.kind==FEATHER:
			for a in w.number:
				var angle=aim+(a-(w.number-1)*.5)*.195
				missiles.append({"owner_id":v.id,"skin":(55+v.aspect-6 if v.kind==KING and v.aspect>=6 else 10+v.aspect if v.kind==KING and v.aspect>=3 else v.species),"p":v.pos,"vec":Vector2.from_angle(angle)*(10.986+minf(3.,ferocity*.893)),"z":1.56+world.terrain(v.pos),"angle":angle,"age":0.,"damage":w.damage,"hunt":v.hunt})
			v.lock=.235
			sounds.append("feather")
		elif w.kind==RUSH or w.kind==BITE:
			v.bite_damage=w.damage
			v.bite_reach=rush_radius(v,w.r)
			v.duration=.36 if w.kind==RUSH else .436
			v.leap=v.duration
			v.jump_speed=minf(33.,v.pos.distance_to(w.p)/v.duration)
			v.yaw=aim
			v.lock=.31
		else:
			if p.distance_to(w.p)<=w.r+.181:hit_player(w.damage,(p-w.p).angle(),SLAM)
			fx("quake",w.p,.51,0.,w.r,2,true)
			pause_hit(.48,.027)
	for i in range(missiles.size()-1,-1,-1):
		var feather=missiles[i]
		var dest=feather.p+dt*feather.vec
		feather.age+=dt
		feather.z=maxf(.784+world.terrain(dest),feather.z-.837*dt)
		var blocked=world.cast(feather.p,dest,.1,feather.z)
		if blocked<1.:
			var at=feather.p.lerp(dest,blocked)
			fx("block",at,.254,feather.angle,.54,BARE,false,Vector2.ZERO,feather.z-world.terrain(at))
			missiles.remove_at(i)
		elif intercept(feather,dest):
			missiles.remove_at(i)
		elif feather.age>=1.618:
			missiles.remove_at(i)
		elif p.distance_squared_to(dest)<.323 and dash<=0.:
			hit_player(feather.damage,feather.angle,FEATHER)
			missiles.remove_at(i)
		else:feather.p=dest

func species_steering(_v:Creature,_distance:float)->float:
	return 1.

func opening(start:Vector2,distance:float,angle:float,clearance:float)->Vector2:
	for i in 24:
		var u=angle+i*2.4
		var dest=start+Vector2.from_angle(u)*(distance if i<12 else distance*.728)
		if absf(dest.x)>world.LIMIT-2.:continue
		if absf(dest.y)>world.LIMIT-2. or world.block(dest,clearance):continue
		if world.cast(start,dest,minf(clearance,.384))>.999:return dest
	return world.free_point((start+start.direction_to(Vector2.ZERO)*distance).clampf(-world.LIMIT+3.,world.LIMIT-3.),clearance)

func can_regroup(v:Creature)->bool:
	if v.winding>0. or v.lock>0. or v.leap>0. or v.stun>0. or v.ward>0.:return false
	for w in warnings:
		if w.owner==v:return false
	return true

func move_one(v:Creature,dt:float):
	if v.gone:return
	if v.ridge>=0 and v.alive:
		ridge.move(self,v,dt)
		return
	v.recoil=maxf(.0,v.recoil-dt)
	v.chill=maxf(.0,v.chill-dt)
	v.winding=maxf(.0,v.winding-dt)
	v.smash=maxf(.0,v.smash-dt*1.384)
	v.phase=fposmod(v.phase+dt*(.861 if v.kind==KING else 1.842 if v.kind==CROW else 1.98)*(.562 if v.chill>0. else 1.),1.)
	if v.dying>0.:
		v.pos+=v.velocity*dt
		v.velocity*=exp(-dt*5.36)
		v.dying+=dt
		var u=clampf(v.dying/.3,.0,1.)
		v.lift=u*(1.-u)*2.45
		v.gone=u>=1.
		return
	var diff=p-v.pos
	var d=diff.length()
	if d>24. and v.kind<ELITE:
		v.gone=true
		return
	if d>18. and v.kind>=ELITE and can_regroup(v):
		# Never flip a displayed charge across the player by moving its
		# start point while a far-off elite is preparing or following through.
		var at=world.free_point(p+Vector2.from_angle(travel+.66)*13.,v.radius)
		if maxf(absf(at.x),absf(at.y))+v.radius>world.LIMIT:
			# Looking out across the boundary must not strand an elite in
			# the fog. Reuse the entry search rather than clamping onto a hero.
			at=opening(p,13.,travel+.66,v.radius)
			if at.distance_squared_to(p)<49. or maxf(absf(at.x),absf(at.y))+v.radius>world.LIMIT or world.block(at,v.radius):return
		v.pos=at
		v.cooldown=1.628
		v.velocity=Vector2.ZERO
		v.touch_after=maxf(v.touch_after,time+.621)
		fx("summon",v.pos,.53,.0,2.13 if v.kind==ELITE else 3.76,BARE,true)
		return
	v.cooldown-=dt
	v.stun=maxf(0.,v.stun-dt)
	v.ward=maxf(0.,v.ward-dt)
	var speed=v.speed*Road.speed_scale(time)
	var rush=v.leap>0.
	if v.stun>0.:
		speed=0.
		rush=false
		v.leap=.0
		v.lift=.0
	elif rush:
		speed=v.jump_speed*minf(1.,v.leap/dt) if dt>0. else .0
		v.leap=maxf(.0,v.leap-dt)
		v.lift=.491*sin(PI*v.leap/v.duration)
	elif v.lock>0.:
		v.lock=maxf(0.,v.lock-dt)
		speed=0.
	else:
		v.yaw=diff.angle()+.159*sin(time*1.553+v.id*73.43)*minf(1.,d/5.)
		if v.kind==CROW and v.champion and d<8.6:
			v.yaw+=1.721*(1. if v.id%2 else -1.)
			speed*=.713
		if v.species>0 or (v.kind==KING and v.aspect>=3):speed*=species_steering(v,d)
		if v.vigor_until>time:speed*=1.394
		warn_attacks(v,d)
		if v.winding>0. or (v.kind==KING and d<1.87):speed=.0
		if v.kind==KING and d>7.4:speed*=2.73
		if v.chill>0. and v.kind<KING:speed*=.69 if v.plated else .351
		if v.recoil>.037 and v.kind<KING:speed*=.29
	var heading=Vector2.from_angle(v.yaw)
	if v.brace>time and v.winding>0.:
		speed=.0
		v.velocity=Vector2.ZERO
	var delta=(heading*speed+v.velocity)*dt
	v.velocity*=exp(-5.34*dt)
	var altitude=1.31+world.terrain(v.pos) if v.kind==CROW else .0
	var start=v.pos
	v.pos=world.walk(v.pos,delta,v.radius,altitude)
	if v.pos.distance_squared_to(start+delta)>.0000001 and speed>0.5:
		if rush:
			v.leap=0.
			v.lift=0.
			v.lock=.318
			fx("block",v.pos,.291,v.yaw,.54,BARE,false,Vector2.ZERO,.5)
		else:
			var side=heading.orthogonal()
			if side.dot(v.pos-start)<0.:side=-side
			v.pos=world.walk(v.pos,side*speed*dt*.712,v.radius,altitude)
	var reach=[v.bite_reach if rush else .79,.691,1.16,1.817 if rush else 1.357][v.kind]
	var contact=rush or (time>=v.touch_after and (v.kind!=KING or v.winding<=0. and v.lock<=0. and v.ward<=0.))
	if contact and v.stun<=0. and v.pos.distance_squared_to(p)<reach*reach and world.cast(v.pos,p,.037,.608)>.99:
		if not rush:v.touch_after=time+(1.466 if v.kind==KING else .733)
		var cause=(BITE if v.kind==FANG else RUSH) if rush else CLAW
		hit_player(v.bite_damage if rush and v.kind==FANG else [6,7,14,17 if rush else 11][v.kind],diff.angle(),cause)
		if rush and dash<=0.:
			v.leap=.0
			v.lift=.0
			v.lock=.481

func advance_hostiles(dt:float):
	form_pack(dt)
	active.clear()
	var bins={}
	for v:Creature in mobs:
		move_one(v,dt)
		if not v.alive:continue
		var cell=Vector2i((v.pos*.5).floor())
		if v.kind==CROW:cell.x+=1024
		var pressure=Vector2.ZERO
		for x in range(cell.x-1,cell.x+2):
			for y in range(cell.y-1,cell.y+2):
				for q:Creature in bins.get(Vector2i(x,y),Land.EMPTY):
					var r=(v.radius+q.radius)*1.269
					var vec=v.pos-q.pos
					var d2=vec.length_squared()
					if d2>r*r or d2<.000001:continue
					pressure+=vec*(r/sqrt(d2)-1.)
		if v.kind!=KING and v.ridge<0 and v.brace<=time and pressure.length_squared()>.000005:
			v.pos=world.walk(v.pos,pressure.limit_length(1.84)*(dt*7.1),v.radius,1.33 if v.kind==CROW else .0)
		if not bins.has(cell):bins[cell]=[]
		bins[cell].append(v)
		v.delta=v.pos.distance_squared_to(p)
		active.append(v)
	for i in range(mobs.size()-1,-1,-1):
		if mobs[i].gone:mobs.remove_at(i)
	resolve_threats(dt)
