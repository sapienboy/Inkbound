extends RefCounted
## Queried only while reading the book. Never add a gameplay timer or
## consume a mark for a preview. All deadlines come from the live field.
const Book=preload("res://scripts/lineage.gd")

static func seconds(left:float)->String:
	return "%.1f秒"%(maxi(1,ceili(left*10.-.000001))*.1)

static func missing(k,i:int)->String:
	var text=""
	if not Book.has_one(k.level,Book.FIRST[i]):
		text=Book.labels(k,Book.FIRST[i]).replace(" / ","/")
	if i!=Book.FROST and not Book.has_one(k.level,Book.OTHER[i]):
		if text:text+="＋"
		text+=Book.labels(k,Book.OTHER[i]).replace(" / ","/")
	return "缺"+text

static func paired(w,b,i:int)->String:
	var first=w.routes.pairs.get(i)
	if first and first.until>b.time:
		var left=seconds(first.until-b.time)
		match i:
			Book.BOARD:
				return "棋痕 "+left+" · 等星轨命中" if first.id==14 else "星轨 "+left+" · 等棋子命中"
			Book.EAGLE:return "鹤印 "+left+" · 等鹰击命中"
			Book.HOWL:
				return "鼓声 "+left+" · 等虎扑命中" if first.id==21 else "虎威 "+left+" · 等鼓声击中"
	match i:
		Book.BOARD:return "等天仪或棋盘先击中敌人"
		Book.EAGLE:return "先让纸鹤击中敌人"
		_:return "等虎符或战鼓先击中敌人"

static func marked(b,i:int)->String:
	# Show the longest remaining opening among living targets. Replacing
	# this with the last cast time would report dead or cleansed enemies.
	var ice=.0
	var venom=.0
	var heat=.0
	var cracked=.0
	var clean=false
	for v in b.active:
		if not v.alive:continue
		ice=maxf(ice,v.ice_until)
		venom=maxf(venom,v.venom_until)
		heat=maxf(heat,v.heat_until)
		cracked=maxf(cracked,v.cracked_until)
		if i==Book.VENOM and v.venom_until<=b.time and v.ward<=.0:clean=true
	match i:
		Book.SHATTER,Book.SLEET:
			if ice>b.time:
				return "寒气 "+seconds(ice-b.time)+(" · 等雷击" if i==Book.SHATTER else " · 等潮水击中")
			return "先用冰系法宝留下寒气"
		Book.MIASMA:
			if venom>b.time:return "蛊毒 "+seconds(venom-b.time)+" · 等火或日光"
			if heat>b.time:return "余热 "+seconds(heat-b.time)+" · 等蛊毒"
			return "让火或日光与蛊毒击中同一只妖"
		Book.VENOM:
			if venom>b.time:
				return "蛊毒 "+seconds(venom-b.time)+(" · 等蜂刺传毒" if clean else " · 等没中毒的敌人靠近")
			return "先用毒鼎下蛊，附近要有没中毒的敌人"
		Book.SPLIT,Book.FORGE:
			var prefix="裂痕 "+seconds(cracked-b.time)+" · " if cracked>b.time else "先打出裂痕 · "
			var other=Book.FORGE if i==Book.SPLIT else Book.SPLIT
			if b.weave.eligible(b,other):
				var window="裂痕"+seconds(cracked-b.time)+"，" if cracked>b.time else "先打出裂痕，"
				return window+"两招共用，先命中先触发"
			return prefix+("等弩箭命中" if i==Book.SPLIT else "等铡、筒或砧命中")
	return ""

static func line(w,b,i:int)->String:
	if i<0 or i>=Book.COUNT:return ""
	var k=b.kit
	if not Book.enabled(k.level,i):return missing(k,i)
	if i==Book.FROST and w.thaw>b.time and w.sheet:
		return "冰面还剩 "+seconds(w.thaw-b.time)+" · 冻敌 %d次"%w.frozen
	for q in w.pending:
		if q.kind==i and q.due>b.time:
			return seconds(q.due-b.time)+"后"+("重剑落下" if i==Book.FORGE else "鹰击落地" if i==Book.EAGLE else "再出一招")
	if w.ready[i]>b.time:
		return "冷却 "+seconds(w.ready[i]-b.time)+" · 触发 %d 次"%w.uses[i]
	match i:
		Book.WIND:
			var life=.0
			for f in b.fire:
				if f.credit==4:life=maxf(life,f.life-f.age)
			if life>.12:return "地火 "+seconds(life-.12)+" · 等风扇卷入"
			return "等离火葫芦留下地火"
		Book.CONDUIT:
			if w.electric_until>b.time:return "余电 "+seconds(w.electric_until-b.time)+" · 等飞剑命中"
			return "先让惊雷印击中敌人"
		Book.FROST:return "走进浅水或河道就能结冰"
		Book.PETALS:
			for q in b.vault.casts:
				if q.id==32 and q.phase>0 and q.age<q.life:return "走近地上的花"
			return "等花落地后，走近拾取"
		Book.CHIME:
			if b.shade>.0:return "张伞 "+seconds(b.shade)+" · 迎向飞羽"
			if k.level[16] and k.level[31]:return "用伞挡飞羽，或用盾撞敌人"
			return "用天罡伞挡飞羽" if k.level[16] else "用玄武盾撞敌人"
		Book.STAR:
			if w.routes.stars:
				var life=w.routes.stars.back().born+w.routes.STAR_AGE-b.time
				if life>.0:return "星痕 "+seconds(life)+" · 在星点旁瞬步"
			if k.level[42] and k.level[43]:return "走动或星针留星，再在星点旁瞬步"
			return "走动留星，再在星点旁瞬步" if k.level[42] else "等星针命中，再在星点旁瞬步"
		Book.BOARD,Book.EAGLE,Book.HOWL:return paired(w,b,i)
		Book.SALVO:return "用玄潮闸挡飞羽"
		_:return marked(b,i)
