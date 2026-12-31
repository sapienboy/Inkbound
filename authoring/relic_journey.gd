extends SceneTree
## A replay uses visible choices only. Same map, trial route and starting state.
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const G=preload("res://scripts/loadout.gd")
## Arguments: route (0–3), seed (defaults to 4), optional time limit.
## First two entries are the preferred pair. The fourth completes the trio.
## Others are actual compatible partners. A search can only consume the
## normal once-per-chapter allowance. It does not grant a chest.
const RUNS=[
	[42,43,37,44,14,2],
	[46,45,21,47,26,10],
	[48,50,6,49,5,22],
	[52,53,8,51,18,39],
]
class Pick:
	extends "res://tests/pilgrim.gd"
	var priority=[]
	var marked=[]
	var first_own={}
	var miss=0
	var join_time=-1.
	var complete=-1.
	var purchases=0
	var first_weave={}
	var chapter=-1
	func choose(b):
		var k=b.kit
		if k.gate>=0:
			var strategy=[1,0,1,2,1]
			b.boon(strategy[k.gate])
		if b.ended:return
		if b.chapter!=chapter:
			chapter=b.chapter
			print("ENTER ",chapter," ",snappedf(b.time,.01)," held ",k.picked.size()," hp ",b.hp)
		if k.seek_id<0 and k.seek_chapter<chapter:
			for candidate in priority:
				if k.level[candidate] or candidate in k.reserve:continue
				if k.seek(candidate,chapter):
					marked.append([chapter,candidate,snappedf(b.time,.01),purchases])
					break
		if k.pending and b.ultimate<=.0 and k.draw_insight():b.study(0)
		if k.boxes and b.ultimate<=.0 and k.draw_items() and k.reserve:
			var slot=0
			var rank=400
			for i in k.reserve.size():
				var item=k.reserve[i]
				var j=priority.find(item)
				var score=j+13*k.level[item] if j>=0 else 100 if not k.level[item] else 120
				if k.seek_id==item:score=-1
				if score<rank:
					rank=score
					slot=i
			var before=k.seek_id
			var id=b.claim(slot)
			if id<0:
				push_error("Failed to claim "+str(slot))
				return
			purchases+=1
			if before==id:
				var latency=purchases-marked[-1][3]
				marked[-1].append(latency)
				if latency>2:miss+=1
		for id in priority:
			if k.level[id] and not first_own.has(id):first_own[id]=snappedf(b.time,.01)
		# Keep the same lead instead of cycling through the inventory.
		focus_timer=INF
		if k.level[priority[0]]:k.lead(priority[0])
		var found=k.level[priority[0]] and k.level[priority[1]]
		if found and join_time<.0:join_time=snappedf(b.time,.01)
		if found and k.level[priority[3]] and complete<.0:complete=snappedf(b.time,.01)
		for i in range(8,16):
			if b.weave.uses[i] and not first_weave.has(i):first_weave[i]=snappedf(b.time,.01)

func _initialize():
	var args=OS.get_cmdline_user_args()
	var route=int(args[0]) if args else 0
	var key=int(args[1]) if args.size()>1 else 4
	var duration=int(args[2]) if args.size()>2 else 2120
	if route<0 or route>=RUNS.size() or key<0 or duration<=0:
		push_error("Use a route 0 to 3, a non-negative seed and a positive duration")
		quit(2)
		return
	var world=Land.new()
	var b=Battle.new(world,key)
	var p=Pick.new(world,"trials")
	var group=G.Sets.of(RUNS[route][0])
	p.priority=RUNS[route]
	var freeze_frames=0
	var own=0
	var first_pair=-1.
	var seen=0
	var ten=-1
	var minutes=0
	var low=100.
	for i in range(duration*60):
		if b.ended:break
		p.move(b,1./60.)
		if b.freeze>0.:
			freeze_frames+=ceili(60.*b.freeze)
			b.freeze=0.
		low=minf(b.hp,low)
		if b.pair_casts!=seen:
			if b.pair_caption==G.Sets.NAMES[group]:
				own+=1
				if first_pair<0.:first_pair=snappedf(b.time,.01)
			seen=b.pair_casts
		if b.time>600. and ten<0:ten=b.kit.picked.size()
		if b.time>=60.*minutes:
			minutes+=1
			print("TIME ",snappedf(b.time,.1)," held ",b.kit.picked.size()," journey ",p.marked," hit ",own," links ",b.weave.uses)
	# Count only the observed last caption in each tick. Simultaneous
	# pair casts may have multiple causes. Report the engine total too.
	var data={
		"route":route,"seed":key,"won":b.won,"elapsed":snappedf(b.time,.01),
		"freeze":snappedf(freeze_frames/60.,.01),"low":low,"end":b.hp,"relics":b.kit.picked,
		"bag_600":ten,"opens":p.purchases,"marked":p.marked,"first_have":p.first_own,
		"duo":p.join_time,"trio":p.complete,"first_pair":first_pair,"pair_ticks":own,
		"all_pairs":b.pair_casts,"weave":b.weave.uses,"first_weave":p.first_weave,
		"weave_damage":b.weave.damage,"miss":p.miss,"kills":b.kills,
		"patrol":b.patrol.wins,"gates":b.victories
	}
	print("RESULT ",JSON.stringify(data))
	quit(int(p.miss>0 or (duration>1800 and (not b.ended or not b.won or b.victories!=6 or first_pair<0. or p.complete<0.))))
