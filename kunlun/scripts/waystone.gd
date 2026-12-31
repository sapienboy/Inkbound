extends RefCounted
## A checkpoint is only captured at the first instant of a chapter.
## Serializable leaves are copied explicitly. No live enemies, scene objects or scripts are loaded.
const Battle=preload("res://scripts/combat.gd")
const FORMAT=2
const PRIOR_RELICS=42
const PRIOR_REACTIONS=8
const CAMP="user://inkbound_gate_011.sav"
const FIGHT=[
 "chapter","victories","p","travel","facing","hp","energy","max_chain","chain","chain_duration",
 "time","origin_time","boss_began","fastest","optional","attempted","completed","segment_times","king_times",
 "next_elite","next_wave","next_pack","next_bird","next_fang","serial","fx_serial","seen_birds","seen_fangs",
 "kills","got_hit","elite_kills","chapter_slain","chapter_hits","chapter_rewards","wave_id","loot_index",
 "site","aim_site","form","actual_form","counts","attacks","downed_by","total_damage","bursts","ripostes",
 "wave_count","last_swing","last_cast_time","protections","reborn","pair_casts","pursuits","previous_boon","first_seen",
 "studied_mobs","in_volley","volley","chain_index","ultimate","ultimate_id","ultimate_tick","origin","primary_angle","echo_marks",
 "exposure","hurt_sum","blocks","wounds_at","ward_ready","shield_kills","foraged","terrain_hits","itineraries","mushrooms","herbs_next",
 "breach_count","openings","break_by","last_relic","next_step","target_cursor","hurt_frame","last_pain","attack_pause_until","shard_cd","gait"]
const GEAR=[
 "level","picked","focus","reserve","insight","learned","boons","pending","boxes","discovered",
 "active","loop_length","move_time","still_time","slain","xp","need","grade","rank","visits","taken",
 "boss_at","stat"]

static func snapshot(b)->Dictionary:
	if not b or b.ended or b.kit.gate>=0 or b.chapter<=0 or b.chapter>=6 or b.chap_time>.0001:return {}
	var data={"schema":FORMAT,"seed":b.seed_value,"rng_state":b.rng.state,"roll_state":b.kit.roll.state,
		"study_state":b.kit.study.state,"battle":{},"kit":{}}
	data["ridge"]=b.ridge.encode()
	data["patrol"]=[b.patrol.count,b.patrol.wins]
	data["tempest"]=b.tempest
	data["hunt_counters"]=b.pack.counters
	data["relic_slots"]=b.kit.BARE
	data["seeking"]=[b.kit.seek_id,b.kit.seek_left,b.kit.seek_chapter]
	data["resonance"]=b.weave.snapshot()
	data["tide"]=b.tide.snapshot()
	data["gold"]=b.kit.gold_count
	data["forge"]={"dust":b.kit.dust,"drops":b.drops.state}
	for key in FIGHT:data.battle[key]=b.get(key)
	for key in GEAR:data.kit[key]=b.kit.get(key)
	# Retain the old six-band field. Techniques are derived from grade.
	data.kit.rank=b.kit.mastery
	data["cultivation"]=1
	return data.duplicate(true)

static func ids(values:Array,maximum:int)->bool:
	for id in values:
		if typeof(id)!=TYPE_INT or id<0 or id>=maximum:return false
	return true

static func same(fields,template,keys)->bool:
	for key in keys:
		if not fields.has(key):return false
		var actual=fields[key]
		var required=template.get(key)
		var value_type=typeof(actual)
		if value_type!=typeof(required):
			if value_type not in [TYPE_INT,TYPE_FLOAT] or typeof(required) not in [TYPE_INT,TYPE_FLOAT]:return false
		if value_type==TYPE_FLOAT and not is_finite(actual):return false
	return true

# In older files 42 was the unarmed slot. It now names the first lamp.
# Upgrade copies only. Never change an archived offer, the input or RNG state.
static func expand_kit(k,s,c,echo)->bool:
	if s.level.size()!=PRIOR_RELICS or not ids(s.picked,PRIOR_RELICS) or not ids(s.reserve,PRIOR_RELICS):return false
	if not ids(c.volley,PRIOR_RELICS+1) or not ids([c.ultimate_id],PRIOR_RELICS+1):return false
	if typeof(s.boxes)!=TYPE_INT or typeof(s.taken)!=TYPE_INT or s.boxes+s.taken>k.MAX_TIER*PRIOR_RELICS:return false
	var empty=[]
	empty.resize(k.BARE-PRIOR_RELICS)
	empty.fill(0)
	s.level+=empty
	for key in ["counts","downed_by","total_damage","bursts"]:
		if c[key].size()!=PRIOR_RELICS+1:return false
		c[key]=c[key].slice(0,PRIOR_RELICS)+empty+[c[key][PRIOR_RELICS]]
	for i in c.volley.size():
		if c.volley[i]==PRIOR_RELICS:c.volley[i]=k.BARE
	if c.ultimate_id==PRIOR_RELICS:c.ultimate_id=k.BARE
	if echo!=null:
		if not echo is Dictionary:return false
		for key in ["counts","power"]:
			if not echo.get(key) is Array or echo[key].size()!=PRIOR_REACTIONS:return false
			for i in range(PRIOR_REACTIONS,k.Links.COUNT):echo[key].append(0)
	return true

static func restore_seek(k,mark,s,chapter:int)->bool:
	if not mark is Array or mark.size()!=3:return false
	for value in mark:
		if typeof(value)!=TYPE_INT:return false
	var id=mark[0]
	var left=mark[1]
	var origin=mark[2]
	if origin< -1 or origin>chapter or left<0 or left>k.SEEK_SPAN:return false
	if id==-1:
		if left!=0:return false
	elif id<0 or id>=k.BARE or origin<0 or s.level[id] or ((id in s.reserve)!=(left==0)):return false
	k.seek_id=id
	k.seek_left=left
	k.seek_chapter=origin
	return true

static func restore(world,data):
	if typeof(data)!=TYPE_DICTIONARY or data.get("schema")!=FORMAT:return null
	for key in ["seed","rng_state","roll_state","study_state"]:
		if typeof(data.get(key))!=TYPE_INT:return null
	if typeof(data.get("battle"))!=TYPE_DICTIONARY or typeof(data.get("kit"))!=TYPE_DICTIONARY:return null
	var b=Battle.new(world,data.seed)
	var k=b.kit
	var c=data.battle.duplicate(true)
	var s=data.kit.duplicate(true)
	if not same(c,b,FIGHT) or not same(s,k,GEAR):return null
	if typeof(c.chapter)!=TYPE_INT or c.chapter<1 or c.chapter>5 or c.chapter!=c.victories or c.time!=c.origin_time:return null
	if c.hp<=0 or c.energy<0 or c.energy>100:return null
	if not c.p.is_finite() or c.p.abs().x>world.LIMIT+.1 or c.p.abs().y>world.LIMIT+.1:return null
	if world.block(c.p,.341):
		# A 0.1.2 save can sit on a recalibrated foot or new post.
		var free=world.free_point(c.p,.343)
		if free.distance_squared_to(c.p)>.49 or world.block(free,.342):return null
		c.p=free
	var echo=data.get("resonance")
	if echo is Dictionary:echo=echo.duplicate(true)
	var old=not data.has("relic_slots")
	if old:
		if data.has("seeking") or not expand_kit(k,s,c,echo):return null
	elif typeof(data.relic_slots)!=TYPE_INT or data.relic_slots!=k.BARE:return null
	if s.level.size()!=k.BARE or typeof(s.rank)!=TYPE_INT or s.rank<1 or s.rank>k.REALMS.size() or s.grade<1 or s.need<1:return null
	if typeof(s.grade)!=TYPE_INT or c.hp>k.life_at(s.grade):return null
	if not ids(s.level,k.MAX_TIER+1) or not ids(s.picked,k.BARE) or not ids(s.reserve,k.BARE):return null
	if not old and not restore_seek(k,data.get("seeking"),s,c.chapter):return null
	if s.focus!=-1 and s.focus not in s.picked:return null
	if not ids(s.learned,k.INSIGHTS.size()) or not ids(s.insight,k.INSIGHTS.size()):return null
	if not ids(s.boons,k.BOONS.size()) or s.boons.size()!=c.chapter:return null
	if not ids(c.first_seen,b.Incursion.LAST+1) or not ids(c.itineraries,12) or not ids(s.visits,world.sites.size()):return null
	if s.level.reduce(func(a,q):return a+q,0)!=s.taken:return null
	if typeof(s.boxes)!=TYPE_INT or s.boxes<0 or s.boxes+s.taken>k.MAX_TIER*k.BARE:return null
	if s.reserve.size()>3 or (s.reserve and not s.boxes):return null
	if typeof(s.pending)!=TYPE_INT or s.pending<0 or s.pending>32:return null
	if s.insight.size()>3 or (s.insight and not s.pending):return null
	for id in s.insight:
		if s.insight.count(id)>1 or s.learned.count(id)>=k.INSIGHTS[id][4]:return null
	for id in s.reserve:
		if s.reserve.count(id)!=1 or s.level[id]>=k.MAX_TIER:return null
	if data.has("forge"):
		var record=data.forge
		if typeof(record)!=TYPE_DICTIONARY or typeof(record.get("dust"))!=TYPE_INT or typeof(record.get("drops"))!=TYPE_INT:return null
		if record.dust<0:return null
		k.dust=record.dust
		b.drops.state=record.drops
	else:
		# Prior checkpoints used three tiers and a fixed 100 hp ceiling.
		if c.hp>100.:return null
		c.hp+=k.life_at(s.grade)-100
		k.dust+=floori(s.grade/4.)
		if typeof(s.stat.get("heal")) in [TYPE_INT,TYPE_FLOAT]:
			s.stat.heal=.25*(float(3 in s.visits)+float(7 in s.learned))
	for i in k.BARE:
		if (s.level[i]>0)!=(i in s.picked) or s.picked.count(i)>1:return null
	for kname in k.stat:
		if typeof(s.stat.get(kname)) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(s.stat[kname]):return null
	if not ids(c.volley,k.BARE+1) or not ids([c.ultimate_id],k.BARE+1):return null
	if c.ultimate>0 and (c.chain_index<0 or c.chain_index>=c.volley.size()):return null
	for key in ["counts","downed_by","total_damage","bursts","attacks","got_hit","exposure","hurt_sum","blocks","break_by"]:
		if c[key].size()!=b.get(key).size():return null
	b.transition()
	if not b.ridge.restore(data.get("ridge")):return null
	if not data.get("tempest",false) is bool:return null
	b.tempest=data.get("tempest",false)
	var hunts=data.get("patrol",[0,0])
	if not hunts is Array or hunts.size()!=2 or not ids(hunts,c.chapter+1) or hunts[1]>hunts[0]:return null
	b.patrol.count=hunts[0]
	b.patrol.wins=hunts[1]
	b.patrol.expired=hunts[0]-hunts[1]
	# The former 19-second chest schedule would strand a late saved run
	# without another chest for the remaining chapters. Keep earned items.
	if not data.has("cultivation"):c.loot_index=b.Road.next_drop(c.time)
	var counters=data.get("hunt_counters",0)
	if typeof(counters)!=TYPE_INT or counters<0 or counters>c.wave_id:return null
	b.pack.counters=counters
	if not b.weave.restore(echo):return null
	if not b.tide.restore(data.get("tide")):return null
	var gold=data.get("gold",0)
	if typeof(gold)!=TYPE_INT or gold<0 or gold>s.taken:return null
	k.gold_count=gold
	for key in FIGHT:b.set(key,c[key])
	for key in GEAR:k.set(key,s[key])
	# An old checkpoint may have topped out at 渡劫. Keep the actual level,
	# fraction of the next level, claimed rewards and both unclaimed drafts.
	k.rank=k.rank_at(k.grade)
	k.bonds=k.Links.mask(k.level)
	var need=k.xp_for(k.grade)
	if k.need!=need:
		k.xp=clampi(floori(float(k.xp)*need/maxi(1,k.need)),0,need-1)
		k.need=need
	b.rng.state=data.rng_state
	k.roll.state=data.roll_state
	k.study.state=data.study_state
	b.begin_flanks()
	b.blockade.restart(b)
	b.byway.reset(b)
	b.clearing=.471
	b.shield=2.
	b.notify(b.chapter_text+"　·　重整行装",1.8)
	return b

static func read_file(file_name:String):
	if not FileAccess.file_exists(file_name):return {}
	var source=FileAccess.open(file_name,FileAccess.READ)
	if not source or source.get_length()<48 or source.get_length()>262144:return {}
	var size=source.get_32()
	if size+4!=source.get_length():return {}
	var decoded=bytes_to_var(source.get_buffer(size))
	return decoded if typeof(decoded)==TYPE_DICTIONARY else {}

static func write_file(file_name:String,data:Dictionary)->bool:
	var output=FileAccess.open(file_name+".new",FileAccess.WRITE)
	if not output:return false
	var payload=var_to_bytes(data)
	output.store_32(payload.size())
	output.store_buffer(payload)
	output.flush()
	var ok=output.get_error()==OK
	output.close()
	if not ok:return false
	return DirAccess.rename_absolute(file_name+".new",file_name)==OK

static func discard(file_name:String):
	if FileAccess.file_exists(file_name):DirAccess.remove_absolute(file_name)
