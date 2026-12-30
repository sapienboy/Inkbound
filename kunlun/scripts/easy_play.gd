extends RefCounted
## Only sends normal game commands. Movement, timing a dodge and choosing a
## reward remain with the player. All costs and damage use Battle's rules.
const Gear=preload("res://scripts/loadout.gd")
const FOLLOW_DELAY=.18
var leader_fixed=false
var seen=-1
var follow_at=-1.
var next_target_check=.0
var last_pick=-10.

func reset(keep_lead:bool=false):
	leader_fixed=keep_lead
	seen=-1
	follow_at=-1.
	next_target_check=.0
	last_pick=-10.

func align(kit):
	if leader_fixed or kit.picked.size()==seen:return
	seen=kit.picked.size()
	if seen<2:return
	# Complete the first available joint attack. Never switch away from
	# a working pair or a weapon the player deliberately selected.
	if Gear.Sets.active_members(kit.level,kit.highlighted).size()>=2:return
	for id in kit.picked:
		if Gear.Sets.active_members(kit.level,id).size()>1:
			kit.lead(id)
			return

func can_open(b)->bool:
	var k=b.kit
	return k.boxes>0 and k.reserve.is_empty() and not b.boss and b.ridge.choice<0 and b.dash<=.0 and b.time-last_pick>=2.5 and not b.terrain_cut.pending and not b.terrain_cut.ready and not b.byway.active and b.blockade.mode<0 and b.trial<0 and b.remaining>3.

func target_near(b)->bool:
	if b.time<next_target_check:return false
	next_target_check=b.time+.12
	for enemy in b.active:
		if not enemy.alive or enemy.pos.distance_squared_to(b.p)>169.:continue
		if b.stop_at(b.p,enemy.pos).distance_squared_to(enemy.pos)<.001:return true
	return false

func next_action(b)->String:
	var k=b.kit
	if b.ended or k.gate>=0:return ""
	align(k)
	# Return cuts are free even during a volley. Calling E here would also
	# spend Qi on the leader whenever the player crossed an icy patch.
	var cut=b.terrain_cut
	if cut.ready and not cut.pending and b.dash<=.0:cut.offer(b)
	if b.pursuit_ready:
		if follow_at<.0:follow_at=b.time+FOLLOW_DELAY
		if b.time>=follow_at or b.stagger_until-b.time<.08:return "burst"
		return ""
	follow_at=-1.
	if b.ultimate>.0 or k.pending or b.dash>.0:return ""
	if b.breach_live:
		# Save a real single cast for a visible, reachable opening.
		if not b.break_invoked and b.energy>=k.cost and b.breach_window>.11 and b.p.distance_squared_to(b.boss.pos)<=144.:
			if b.stop_at(b.p,b.boss.pos).distance_squared_to(b.boss.pos)<.001:return "single"
		return ""
	if b.energy<100.:return ""
	if b.boss:
		# Let the first interrupt window open before committing to a long volley.
		if not b.boss.alive or b.boss.ward>.0 or b.time-b.boss_began<1.5:return ""
	elif b.remaining<1.8:return ""
	return "burst" if target_near(b) else ""
