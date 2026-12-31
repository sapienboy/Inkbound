extends SceneTree
## Isolate chest order. No quest, map, level rewards or other item pickups.
const Gear=preload("res://scripts/loadout.gd")
func _initialize():
	var seen={}
	var first={}
	var accepted={}
	var totals={}
	var visits=[]
	var pick=[]
	var hand=[]
	var distinct={}
	for n in [1,2,4,8,16,24,36,48]:
		seen[n]=0
		first[n]=0
		accepted[n]=0
		totals[n]=0
		distinct[n]=0
	for j in 54:
		visits.append(0)
		pick.append(0)
	for run in range(1,769):
		var k=Gear.new(run)
		var appeared=false
		var received=false
		var sight={}
		var amount=0
		for i in range(1,49):
			k.found()
			if not k.draw_items():quit(1);return
			if k.reserve.size()!=3 or k.reserve[0]==k.reserve[1] or k.reserve[0]==k.reserve[2] or k.reserve[1]==k.reserve[2]:
				push_error("Expected three distinct choices in this early pool")
				quit(1)
				return
			for id in k.reserve:
				sight[id]=true
				visits[id]+=1
				if id>=42:appeared=true
			if k.reserve[0]>=42:received=true
			var fresh=k.level[k.reserve[0]]==0
			var id=k.take(0)
			if id<0:quit(1);return
			if fresh and id>=42:amount+=1
			pick[id]+=1
			if seen.has(i):
				seen[i]+=int(appeared)
				first[i]+=int(received)
				accepted[i]+=amount
				totals[i]+=k.picked.size()
				distinct[i]+=sight.size()
		if not received:hand.append(run)
	for n in seen:
		print("BOX ",n," visible ",seen[n]," chosen ",first[n]," average unique ",snappedf(totals[n]/768.,.01)," avg new ",snappedf(accepted[n]/768.,.01)," distinct offers ",snappedf(distinct[n]/768.,.01))
	print("SIGHT ",visits)
	print("PICK ",pick)
	print("NOT_FIRST ",hand)
	if visits.min()<=0 or pick.min()<=0:quit(1);return
	if not targeted_draws():quit(1);return
	print("PASS 768 x 48 x 3 offered, 768 x 48 first picks")
	quit()

# Same first eight boxes, this time choose missing partners before taking a new relic.
const L=preload("res://scripts/lineage.gd")
const Sets=preload("res://scripts/accord.gd")
const N=96
func choose(k,ids:Array,pair:int):
	if k.seek_ready():return k.reserve.find(k.seek_id)
	for id in k.reserve:
		if k.level[id]:continue
		if pair>=0:
			if L.enabled(k.level,pair,id):return k.reserve.find(id)
			if id in L.FIRST[pair] and not L.has_one(k.level,L.FIRST[pair]):return k.reserve.find(id)
			if id in L.OTHER[pair] and not L.has_one(k.level,L.OTHER[pair]):return k.reserve.find(id)
		elif id in ids:return k.reserve.find(id)
	for id in k.reserve:
		if not k.level[id]:return k.reserve.find(id)
	return 0
func line(ids:Array,search:bool,pair:int=-1)->bool:
	var ready=0
	var full=0
	var first=0
	var bins=[0,0,0,0,0,0,0,0]
	for seed_id in N:
		var k=Gear.new(seed_id)
		if search and not k.seek(ids[0],0):
			push_error('Search refused')
			return false
		var open=false
		for step in 8:
			k.found()
			if not k.draw_items():return false
			var sel=choose(k,ids,pair)
			var id=k.take(sel)
			if id<0:return false
			if pair==-1 and id in ids and k.focus not in ids:k.lead(id)
			if step==1 and k.level[ids[0]]:first+=1
			var done=L.enabled(k.level,pair) if pair>=0 else k.links(ids[0])>=2
			if not open and done:
				ready+=1
				bins[step]+=1
				open=true
			if pair>=0 and done or pair==-1 and k.links(ids[0])==3:
				full+=1
				break
	print("Supply pair, search, lead, ready, full, first2, bins ",[pair,search,ids[0],ready,full,first,bins])
	return not search or pair>=0 or first==N

func targeted_draws()->bool:
	for idx in range(14,18):
		for search in [false,true]:
			if not line(Sets.SETS[idx],search):return false
	for pair in L.COUNT:
		if not line(L.FIRST[pair],true,pair):return false
	print("SUPPLY END n ",N)
	return true
