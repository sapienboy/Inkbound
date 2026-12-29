extends SceneTree
## An E response at the same point of a 1.134 s boss telegraph. No ally damage
## or ordinary weapon activations. Read the actual first contact, heavy hit,
## interruption, and eligibility for a single follow-up. Synthetic fixtures only.
const DT=1./60.
const Battle=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/loadout.gd")
const Land=preload("res://scripts/valley.gd")
var world=Land.new()
var issues=[]
var hits=[0,0,0]
var miss=[[],[],[]]
var empty=[[],[],[]]

class Probe:
	extends Battle
	var impact=-1.
	var heavy_at=-1.
	var answered_at=-1.
	var reactive_id=-1
	var second_id=-1
	var secondary=-1.
	func guard_impact(id:int,heavy:bool):
		if id==second_id and heavy and secondary<0.:secondary=time
		if id==reactive_id:
			if impact<0.:impact=time
			if heavy and heavy_at<0.:heavy_at=time
		super.guard_impact(id,heavy)
		if break_by[1] and answered_at<0.:answered_at=time

func target(b,kind:int,at:Vector2):
	var v=b.create(kind,at)
	v.hp=1000000
	v.max_hp=v.hp
	v.pos=at
	v.lock=300.
	v.radius=1.24 if kind==b.KING else .413
	v.delta=b.p.distance_squared_to(v.pos)
	b.active.append(v)
	return v

func ask(id:int,scenario:int,delay:float,friend:int=-1):
	var b=Probe.new(world,4)
	b.mobs.clear()
	b.active.clear()
	b.known=1
	b.energy=100.
	b.kit.rank=6
	b.reactive_id=id
	for j in 3:b.kit.learn_item(id)
	if friend>=0:
		b.second_id=friend
		b.known=2
		b.kit.boons.append(11)
		for j in 3:b.kit.learn_item(friend)
		b.reloads[friend]=900.
	b.kit.lead(id)
	b.reloads[id]=900.
	b.boss=target(b,b.KING,Vector2(3.672 if scenario==0 else 8.174,.0))
	if scenario==2:
		for j in 18:target(b,b.FANG,Vector2.from_angle(j*2.39996)*(2.278+(j%7)*.892))
	b.breach_until=b.OPEN_TIME
	b.time=delay
	if not b.burst(true):issues.append("input "+str(id))
	var reacted=false
	for f in (189 if friend>=0 else 146):
		b.time+=DT
		b.ranged(DT)
		b.more_relics(DT)
		b.special(DT)
		b.advance_blades(DT)
		b.deliver(DT)
		if b.answered_at>=0. and b.time>=b.answered_at+.196 and not reacted:
			reacted=true
			if b.has_method("pursue"):
				if not b.pursue() or b.pursue():issues.append("follow up "+str(id))
	if friend>=0:
		return [snappedf(b.heavy_at,.001),snappedf(b.secondary,.001),b.break_by[1],int(b.secondary>0. and b.secondary<b.OPEN_TIME)]
	if b.answered_at>0.:hits[scenario]+=1
	else:
		miss[scenario].append(id)
		if b.impact<0.:empty[scenario].append(id)
	return [snappedf(b.impact-delay,.01) if b.impact>=0. else -1.,snappedf(b.heavy_at-delay,.01) if b.heavy_at>=0. else -1.,b.break_by[1]]

func pairs():
	# The shield first touches a stationary, distant target only on expiry.
	# Put an immediate whisk in the second slot. Is there still time to answer?
	for delay in [.0,.1,.2,.35]:
		var result=ask(31,1,delay,38)
		print("Pair 31 + 38 lag=",delay," [lead heavy, second heavy, broken, second in time] ",result)
		if result[1]<=0. or result[1]>=result[0]:issues.append("order")
	for equip in [[11,7],[25,35],[8,1],[7,30],[34,5]]:
		print("Pair ",equip," dense ",ask(equip[0],2,.2,equip[1]))

func all_pairs(delay:float):
	var sets=preload("res://scripts/accord.gd")
	var resolved=[0,0,0]
	var secondary=[0,0,0]
	var absent=[[],[],[]]
	var lost=[[],[],[]]
	for group in sets.SETS:
		for i in group.size():
			var id=group[i]
			var friend=group[(i+1)%group.size()]
			for scenario in 3:
				var pair=ask(id,scenario,delay,friend)
				if pair[2]:
					resolved[scenario]+=1
					if pair[1]>.0 and (pair[0]<.0 or pair[1]<pair[0]):secondary[scenario]+=1
				else:
					absent[scenario].append(id)
					if id not in miss[scenario]:lost[scenario].append(id)
	print("Paired delay=",delay," broken=",resolved," partner first=",secondary," missed=",absent," newly lost=",lost)

func obstruction():
	if not Battle.Vault.new().has_method("answer_target"):return
	var w=Land.new()
	var b=Probe.new(w,4)
	b.boss=target(b,b.KING,Vector2(8.,.0))
	b.breach_until=1.134
	b.ready_single(29)
	if b.vault.answer_target(b,29,b.p,7.9):issues.append("reach")
	if b.vault.answer_target(b,30,b.p,11.):issues.append("wrong leader")
	if not b.vault.answer_target(b,29,b.p,11.):issues.append("lost aim")
	b.in_volley=true
	if b.vault.answer_target(b,29,b.p,11.):issues.append("volley stole aim")
	b.in_volley=false
	w.add_block(Land.Pillar.new("gate",Vector2(4.,0.),Vector2(.337,1.7),.0,3.,false))
	if b.vault.answer_target(b,29,b.p,11.):issues.append("covered boss")

func _initialize():
	var args=OS.get_cmdline_user_args()
	var lag=float(args[0]) if args else .2
	for id in Gear.BARE:
		var results=[]
		for i in 3:results.append(ask(id,i,lag))
		print(id," ",Gear.NAMES[id]," ",results)
	pairs()
	all_pairs(lag)
	obstruction()
	print("Reaction=",lag," counts=",hits," miss=",miss," no contact=",empty," issues=",issues)
	quit(0 if issues.is_empty() else 1)
