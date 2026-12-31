extends SceneTree
## Measure the real inventory/card faces. A gold chest can display two rows
## of benefits. Keep both rows clear of the cooldown in the narrowest card.
const UI=preload("res://scripts/folio.gd")
const Kit=preload("res://scripts/loadout.gd")
var ui=UI.new()
var checked=0
var problems=[]
var distinct={}

func fits(text:String,n:int,size:int,rows:int,label:String):
	var ls=ui.lines_for(text,n,size)
	if ls.size()>rows:problems.append([label,"rows",ls.size(),text])
	phrasing(text)
	checked+=1

func single(text:String,width:float,size:int,label:String):
	var span=UI.FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if span>width:problems.append([label,"pixels",roundi(span),text])
	phrasing(text)
	checked+=1

func phrasing(text:String):
	if distinct.has(text):return
	for bad in ["合击","绝技","换批","尚未收取","见印换向","余力","时辰已过","脚程","未染者","转火","分摊","耗气发动","先到先用"]:
		if bad in text:problems.append(["word",bad,text])
	distinct[text]=true

func _initialize():
	for id in Kit.BARE:
		for tier in range(1,6):
			var label=Kit.NAMES[id]+str(tier)
			fits(Kit.benefit(id,tier),11,25,2,label)
			var short=Kit.benefit(id,tier,true)
			single(short,319.,18,label)
		fits(Kit.RELEASE[id],21,24,2,Kit.NAMES[id]+" absolute")
		single(Kit.USE[id],562.,22,Kit.NAMES[id]+" standard")
		single(Kit.ROLES[id]+"　·　冷却 12.34 秒",289.,19,"timer")
	for row in Kit.INSIGHTS:fits(row[1],11,26,3,row[0])
	for row in Kit.BOONS:fits(row[1],12,25,4,row[0])
	for i in Kit.Sets.SETS.size():single(Kit.Sets.TIPS[i],553.,21,Kit.Sets.NAMES[i])
	for i in Kit.Links.COUNT:single(Kit.Links.HINT[i],519.,20,Kit.Links.TITLES[i])
	print("Player text checks ",checked," distinct ",distinct.size()," overflows ",problems.size())
	for issue in problems.slice(0,60):print("CHECK ",issue)
	ui.free()
	if problems.is_empty():print("PASS choice text, shelf, tiers and combination guides")
	quit(int(not problems.is_empty()))
