extends SceneTree
## Repeatable damage/utility probes. These are supplied fixed dummies, not campaign
## performance. Disable movement AI and incoming attacks. No hero hits, kills,
## cooldown buffs, boons, stage bonuses or extra relics in the solo probes.
const Gear=preload("res://scripts/loadout.gd")
const Battle=preload("res://scripts/combat.gd")
const Land=preload("res://scripts/valley.gd")
const DT=1./60.
const FRAMES=1440
const WINDOW=264
const FORMATIONS=["near","far","pack","row"]
var world=Land.new()
var issues=[]
# --moving holds numeric cultivation strength constant at band four.
var moving="--moving" in OS.get_cmdline_user_args()
func bench(id:int,level:int,shape:int,mode:int,seed_value:int):
	var b=Battle.new(world,seed_value)
	b.mobs.clear()
	b.known=1
	for i in level:b.kit.learn_item(id)
	b.kit.rank=5 if moving or level==3 else 1
	b.hp=50.
	b.energy=100.
	var n=[1,1,22,12][shape]
	for i in n:
		var at=Vector2(3.611,.0)
		match shape:
			1:at=Vector2(8.161,.0)
			2:at=Vector2.from_angle(i*2.39996+.03)*(2.228+(i%7)*.994)
			3:at=Vector2(2.+.622*i,-.518 if i%2 else .518)
		var v=b.create(b.FANG if n>1 else b.KING,at)
		v.pos=at
		v.hp=10000000
		v.max_hp=v.hp
		v.radius=.411 if n>1 else 1.211
		v.delta=v.pos.distance_squared_to(b.p)
		b.active.append(v)
		if n==1:b.boss=v
	if mode>0:b.reloads[id]=999.
	if mode==1 and not b.burst(true):issues.append(id)
	var stun=0.
	var chill=0.
	var shield=0.
	var frames=WINDOW if mode>0 else (720 if moving else FRAMES)
	for f in frames:
		b.time+=DT
		if moving:
			for v in b.active:v.pos=v.pos.rotated(-.007 if shape==2 else .004)
		b.fade_ink(DT)
		b.sounds.clear()
		b.ranged(DT)
		b.more_relics(DT)
		b.special(DT)
		b.advance_blades(DT)
		b.deliver(DT)
		if b.shade>0.:shield+=DT
		for v in b.active:
			if v.stun>0.:
				stun+=DT
				v.stun-=DT
			if v.chill>0.:
				chill+=DT
				v.chill-=DT
			v.velocity=Vector2.ZERO
			if v.hp<=0:issues.append("dummy lost")
	return [b.total_damage[id],b.counts[id],stun,chill,shield,b.hp-50.,b.energy-(60. if mode==1 else 100.)]
func _initialize():
	var out=ProjectSettings.globalize_path("res://../review/relic-moving.csv" if moving else "res://../review/relic-range.csv")
	# The skill runs simultaneous comparisons with a private player profile.
	if OS.get_environment("INKBOUND_PRIVATE_RANGE")=="1" and moving:
		out=ProjectSettings.globalize_path("user://relic-moving.csv")
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var file=FileAccess.open(out,FileAccess.WRITE)
	file.store_line("id,name,level,fixture,dps,casts,stun_target_s,chill_target_s,cover_s,heal,ult_damage,ult_stun_s,ult_chill_s,ult_cover_s,ult_heal,ult_qi")
	for id in Gear.BARE:
		for tier in ([1,3,5] if moving else [1,3]):
			for fixture in 4:
				var normal=bench(id,tier,fixture,0,964)
				var ult=bench(id,tier,fixture,1,964)
				# The ice orbit is always on. Subtract its baseline during the ult window.
				var blank=bench(id,tier,fixture,2,964) if id==5 else [0,0,0.,0.,0.,0.,0.]
				var line=[id,Gear.NAMES[id],tier,FORMATIONS[fixture],snappedf(normal[0]/(DT*(720 if moving else FRAMES)),.01),normal[1]]
				for k in range(2,6):line.append(snappedf(normal[k],.01))
				line.append(ult[0]-blank[0])
				for k in range(2,7):line.append(snappedf(ult[k]-blank[k],.01))
				file.store_csv_line(PackedStringArray(line))
				if not normal[1]:issues.append("inactive %d %s"%[id,FORMATIONS[fixture]])
		file.flush()
		print("Measured ",id," ",Gear.NAMES[id])
	file.close()
	print("Range errors ",issues)
	quit(0 if issues.is_empty() else 1)
