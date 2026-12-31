extends RefCounted
## Read the last completed step only. A second rendering pass, a menu
## redraw and a frozen frame must not replay a kill or extend a pause.
var ink=preload("res://scripts/cinnabar.gd").new()
var owner_id=0
var chapter=-1
var clock=-1.
var tally=0
var chain=0
var hurt=0
var leader=-1
var health=0.
var trailing=0.
var wounded=-10.
var step_loss=.0
var boss_blow=-10.
var hits:Array[Vector2]=[]
var wave_count=0
var wave_at=-10.
var next_wave=.0
var next_group=.0
var next_voice=.0
var callout=-10.
var peak=0
var chorus=false
var chorus_start=0
var last_cast=-10.
var finish=-10.
var score=0
var focus=Vector2.ZERO
var facing=.0
var ripostes=0
var follow=0
var answer=-10.
var down=-10.
var realm=.0
var rise=-10.
var treasure=0
var claimed=-10.
var first_boxes=0
var boxes_at=-10.

func forget():
	owner_id=0
	ink.reset()
	hits.clear()

func remember(b):
	ink.reset()
	hits.clear()
	owner_id=b.get_instance_id()
	chapter=b.chapter
	clock=b.time
	tally=b.kills
	chain=b.chain
	hurt=b.hurt_frame
	leader=-1
	health=.0
	trailing=.0
	wounded=-10.
	step_loss=.0
	boss_blow=-10.
	wave_count=0
	wave_at=-10.
	next_wave=.0
	next_group=.0
	next_voice=.0
	callout=-10.
	peak=0
	chorus=b.in_volley
	chorus_start=tally
	last_cast=b.last_cast_time
	finish=-10.
	score=0
	ripostes=b.ripostes
	follow=b.pursuits
	answer=-10.
	down=-10.
	realm=b.realm_flash
	rise=-10.
	treasure=b.kit.taken
	claimed=-10.
	first_boxes=b.kit.boxes
	boxes_at=-10.
	track_lord(b,.0)

func track_lord(b,dt:float):
	if not b.boss or not b.boss.alive:
		leader=-1
		return
	var hp=clampf(b.boss.hp/float(maxi(1,b.boss.max_hp)),.0,1.)
	if leader!=b.boss.id or hp>health:
		leader=b.boss.id
		health=hp
		trailing=hp
		wounded=-10.
		boss_blow=-10.
		step_loss=.0
		return
	if hp<health:
		if clock-wounded>.147:step_loss=.0
		step_loss=minf(.14,step_loss+health-hp)
		wounded=clock
		if clock-boss_blow>.146 or health-hp>=.033:boss_blow=clock
	health=hp
	# Rolling loss band drains even if attacks never stop. The actual
	# leading edge always shows settled HP, including the half-HP gate.
	var hold=clock-wounded<.098
	trailing=lerpf(trailing,health,1.-exp(-dt*(4.5 if hold else 9.4)))
	if trailing-health<.00021:trailing=health

func read(stage,b)->String:
	var now:float=b.time
	var delta=now-clock
	if b.get_instance_id()!=owner_id or b.chapter!=chapter or delta<-.0001 or delta>.58 or b.kills<tally:
		remember(b)
		return ""
	var slain=b.kills-tally
	var reward=b.kit.taken>treasure
	if reward:claimed=now
	if b.kit.boxes>first_boxes:boxes_at=now
	first_boxes=b.kit.boxes
	treasure=b.kit.taken
	if delta<=.0 and slain==0 and ripostes==b.ripostes and follow==b.pursuits:
		track_lord(b,.0)
		return ""
	clock=now
	track_lord(b,maxf(.0,delta))
	if hurt!=b.hurt_frame or b.chain<chain:
		hits.clear()
		hurt=b.hurt_frame
		wave_count=0
		wave_at=-10.
		callout=-10.
		peak=0
		chain=0
	var accent=""
	if b.ripostes>ripostes or b.pursuits>follow:
		answer=now
		var step=b.evade_from-b.p
		facing=step.angle() if step.length_squared()>.0001 else b.dash_angle+PI
		focus=b.p
		if b.ripostes>ripostes:accent="cleave_return"
		if b.pursuits>follow and b.boss:
			down=now
			focus=b.boss.pos
			facing=(focus-b.p).angle()
			accent="cleave_return"
	ripostes=b.ripostes
	follow=b.pursuits
	if b.in_volley and (not chorus or last_cast!=b.last_cast_time):
		chorus_start=tally
		last_cast=b.last_cast_time
	if chorus and not b.in_volley and b.volley.size()>1 and b.ultimate<=.0 and not b.dead:
		finish=now
		score=maxi(0,b.kills-chorus_start)
		if not accent:accent="cleave_sheathe"
	chorus=b.in_volley
	if b.realm_flash>realm+.1:
		rise=now
		accent="cleave_rise"
	realm=b.realm_flash
	if slain>0:
		tally=b.kills
		ink.remember(stage,b,maxf(delta,.0))
		# One impulse per short bunch, even when a hundred bodies collapse
		# on the same simulation step. Do not relabel a lost chain.
		while hits and now-hits[0].x>.135:hits.pop_front()
		hits.append(Vector2(now,slain))
		var count=0
		for sample:Vector2 in hits:count+=int(sample.y)
		if now>=next_wave and count>=5:
			wave_at=now
			wave_count=count
			next_wave=now+.64
		elif now-wave_at<=.115:wave_count=maxi(wave_count,count)
		# Only the rarer big sweeps call for a long, lower accent.
		if not accent and now>=next_group and count>=13:
			next_group=now+1.91
			next_voice=now+.314
			accent="cleave_many"
		elif not accent and now>=next_voice:
			if count>=5 and now-wave_at<.127:
				accent="cleave_fan"
				next_voice=now+.324
			elif slain>=2 or b.sounds.has("finish"):
				accent="cleave_edge"
				next_voice=now+.236
		if floori(b.chain/100.)>floori(chain/100.):
			peak=100*floori(b.chain/100.)
			callout=now
			if peak%1000==0:accent="cleave_thousand"
		if b.chain>=100 and chain<100 and b.chain<1000 and accent in ["","cleave_edge","cleave_fan"]:accent="cleave_hundred"
	elif b.sounds.has("hit") and not b.sounds.has("block") and not b.sounds.has("plate"):
		ink.nick(b)
	ink.footprint(stage,b)
	chain=b.chain
	return accent
