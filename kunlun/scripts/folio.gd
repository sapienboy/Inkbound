extends "res://scripts/interface.gd"
## Book, inventory and fight report share the UI scale, independent of the 3D render resolution.
const Beasts=preload("res://scripts/bestiary.gd")
const Ridge=preload("res://scripts/ridge.gd")
const BEASTS_PER_PAGE=6
const BOOK=[28,29,1,3,4,8,18,2,5,6,7,16,17,19,20,21,22,23,30,9,10,11,12,24,25,26,27,34,35,36,31,13,32,14,15,33]
const OLD_NAMES=["魇狼","烬羽","赤角","夜啼鸦后","吞月狼王","镇山君"]
const OLD_TIPS=[
 "头顶红签的狼会夹扑。横移出线，或等红线变金时瞬步反斩。",
 "虚线一出就变向。带红签的飞鸦会齐射，等飞羽逼近再瞬步。",
 "冲起来便难改方向。侧身让过，再追着它停步的地方反击。",
 "一扇飞羽过后，会招来鸦群。贴近她的侧面，留意脚下的落印。",
 "先扑两次，再震地。第一次横移，用瞬步躲第二次。",
 "看清落石的先后。等外圈落定，再从正中撤出来。"]
const FAMILIES=["山野","凶兽","妖王"]
const COUNTER=["","长枪","破甲","控场","远攻","牵引","瞬步","眩晕","拂羽","侧闪","飞钩","绕侧","变向","近身","绕行","断招","绕背","离井","横闪","剪丝","避火","折返","近身","灭灯","绕侧","闪剑","离雾","避骑","横移","借石","诱撞","避羽","避扑","走位","缺口","折返","换线"]
var art={}
var relic_points=[]
var report_items=[]
var report_stamp=-1

func _ready():
	super._ready()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func name_of(id:int)->String:
	if id>=34:return Ridge.NAMES[id-34]
	return OLD_NAMES[id-28] if id>=28 else Beasts.BEAST_NAMES[id]

func creature_art(id:int):
	if id in art:return art[id]
	var path="res://assets/yao/icon_%02d.png"%id
	var texture=load(path)
	art[id]=texture
	return texture

func creature(id:int,at:Vector2,r:float):
	var image=creature_art(id)
	if not image:return
	var dims=Vector2(image.get_size())
	var size=dims*(r/maxf(dims.x,dims.y))
	draw_texture_rect(image,Rect2((at-size*.5).round(),size.round()),false)

func small_button(r:Rect2,id:String,s:String,value:int,lit:bool=false,pt:int=24):
	var hit_it=keybox(r,id,value)
	var c=VERMILION if hit_it else INK
	if lit or hit_it:
		ink_band(r,c)
		stamp(r.get_center().x,r.get_center().y,s,pt,SHELL,r.size.x-14.)
	else:stamp(r.get_center().x,r.get_center().y,s,pt,c,r.size.x-14.)

func tabs(at:Vector2,idx:int,span:float=363.,count:int=3):
	var u=span/float(count)
	for j in count:
		var box=Rect2(at.x+j*u,at.y,u-4.,58.)
		small_button(box,"turn","卷"+["一","二","三","四","五","六"][j],j-idx,idx==j,20 if count>=6 else 24)

func bound_note(x:float,y:float,w:float,caption:String):
	var tab=Rect2(x-12.,y-27.,w,54.)
	ink_band(tab,Color(INK,.971))
	stroke_line(x+6.,y+21.,x+w-34.,y+18.,GOLD,1.)
	stamp(tab.get_center().x,y-1.,caption,26,SHELL,w-27.)

func bonus(scale:float)->String:
	var n=(scale-1.)*100.
	return ("+" if n>=.0 else "")+"%.1f%%"%n

func attributes():
	var k=b.kit
	board("人物属性",1388.,811.)
	stamp(800.,196.,"%s  ·  %d 级　　　修为 %d / %d　　　宝匣 %d　　　灵砂 %d"%[k.realm_title,k.grade,k.xp,k.need,k.boxes,k.dust],28,SLATE,1170.)
	stroke_line(169.,227.,1431.,227.,Color(DARK_GOLD,.44))
	ink_band(Rect2(156.,454.,1285.,296.),Color("fff5e0",.63))
	var hp_bonus=b.max_hp-100
	var groups=[
		[["气血","%d / %d"%[ceili(b.hp),b.max_hp]],["血上限成长","+%d"%hp_bonus],["受伤减免","%.1f%%"%(b.defense*100.)],["脱险回血","无" if k.stat.heal<=0. else "%.2f / 秒"%k.stat.heal]],
		[["全招增伤",bonus(b.power)],["招式范围",bonus(k.stat.area)],["出招速度",bonus(k.rate())],["绝式蓄气",bonus(k.stat.gain)]],
		[["移动速度","%.2f 丈 / 秒"%(5.861*k.stat.speed)],["瞬步冷却","%.2f 秒"%b.max_dash],["瞬步剩余","可用" if b.dash_cd<=0. else "%.2f 秒"%b.dash_cd],["单放消耗","%d 气"%k.cost]]]
	for j in 3:
		var left=190.+j*434.
		if j>0:stroke_line(left-42.,253.,left-42.,414.,Color(GRAY,.26))
		for row_id in 4:
			var data=groups[j][row_id]
			var y=266.+row_id*45.
			text(left,y,data[0],25,GRAY,183.)
			stamp(left+256.,y,data[1],28,VERMILION if row_id==0 else INK,194.)
	stroke_line(169.,443.,1431.,443.,Color(DARK_GOLD,.44))
	var cols=[261.,447.,627.,806.]
	for j in 4:
		stamp(cols[j],482.,["兵招","索敌范围","招式范围","冷却"][j],24,GRAY,178.)
	for kind in range(1,5):
		var y=528.+(kind-1)*47.
		var hot_move=b.actual_form==kind
		if hot_move:ink_band(Rect2(167.,y-19.,729.,41.),Color(GOLD,.244))
		stamp(cols[0],y,Gear.FORM_TITLES[kind],26,VERMILION if hot_move else INK,140.)
		stamp(cols[1],y,"%.1f 丈"%b.target_range(kind),24,INK,161.)
		stamp(cols[2],y,"%.1f / %.1f"%[b.technique_span(kind),b.technique_span(kind,true)],24,INK,173.)
		stamp(cols[3],y,"%.2f / %.2f"%[b.interval(kind),b.interval(kind,true)],24,INK,174.)
	stamp(537.,715.,"常招 / 重招　·　剑、掌、符记半径，枪记长度　·　丈 / 秒",21,GRAY,740.)
	stroke_line(925.,467.,925.,721.,Color(GRAY,.27))
	var x=1183.
	if k.picked:
		var id=k.highlighted
		badge(Vector2(1000.,506.),id,87.)
		stamp(1235.,483.,"领招　"+Gear.NAMES[id]+"　"+Gear.GRADES[k.level[id]],26,VERMILION,370.)
		stamp(1235.,529.,"常招冷却 %.2f 秒　余 %.2f 秒"%[b.relic_period(id),maxf(.0,b.reloads[id])],23,INK,370.)
		var n=k.links(id)
		stamp(x,577.,Gear.Sets.NAMES[Gear.Sets.of(id)]+"　%d / 3　同组增伤 %s"%[n,bonus(Gear.LINK_FORCE[n])],23,SLATE,457.)
		stamp(x,620.,"再收一件同组法宝可合招" if n<2 else "合招间隔 %.2f 秒　余 %.2f 秒"%[b.joint_period(n),maxf(.0,b.pair_charge)],23,INK,440.)
	else:
		stamp(x,510.,"尚未收取法宝",30,VERMILION,410.)
		stamp(x,572.,"收得首匣后，自选一件领招。",24,SLATE,424.)
	if b.ridge.relics:
		var names=[]
		for i in 3:
			if b.ridge.owns(i):names.append(Hunts.TREASURES[i])
		stamp(x,676.,"灵宝　"+"　".join(names),22,VERMILION,448.)
	else:stamp(x,676.,"外圈金印可寻灵宝",23,GRAY,438.)
	if hp_bonus<100:stamp(x,715.,"每四级气血上限 +4，灵砂 +1",22,SLATE,454.)
	row([["attributes_back","返回" if g.prev_attributes else "继续",true],["realms","境界与招式"],["lineage","相生谱" if touch else "相生谱 K"]],751.,252.,67.)

func realms():
	var k=b.kit
	board("修行境界",1412.,822.)
	stamp(800.,182.,k.realm_title+"　·　"+k.advance_text(),27,VERMILION,1242.)
	for i in Gear.REALMS.size():
		var col=floori(i/5.)
		var line=i%5
		var x=150.+col*444.
		var y=242.+line*99.
		var current=i==k.rank-1
		var learned=i<k.rank
		if current:ink_band(Rect2(x-12.,y-24.,415.,88.),Color(GOLD,.319))
		if line<4:stroke_line(x,y+71.,x+388.,y+71.,Color(DARK_GOLD,.259))
		var c=VERMILION if learned else GRAY
		inlay(Vector2(x+10.,y),7.2 if current else 4.4,c if learned else Color(GRAY,.41))
		text(x+32.,y,Gear.REALMS[i],32,c,127.)
		text(x+146.,y,"当前" if current else "已成" if learned else "%d 级"%Gear.THRESHOLDS[i],22,c,180.)
		text(x+4.,y+40.,Gear.GIFTS[i],22,INK if learned else GRAY,385.)
	stamp(800.,739.,"境界招式自动生效　·　每次破境补满气，护身一秒　·　混元后每六级再破一重",22,SLATE,1172.)
	row([["realm_back","返回属性",true]],773.,232.,60.)

func bag():
	var k=b.kit
	var q=board("指定升阶" if g.forging else "万宝录",1468.,834.)
	var id=g.selected
	if id<0 or id>=Gear.BARE:id=0
	var tier=k.level[id]
	var list=g.tab_order
	var idx=g.bag_page
	var start=idx*g.PAGESIZE
	var limit=mini(start+g.PAGESIZE,list.size())
	bound_note(133.,110.,193.,"参战  %d / %d"%[k.picked.size(),Gear.BARE])
	text(133.,165.,"五阶 %d 件"%k.level.count(Gear.MAX_TIER),23,GRAY,97.)
	tabs(Vector2(461.,144.),idx,351.)
	option(Rect2(249.,140.,202.,61.),"sort",["拾取顺序","伤害排序","合招分组"][g.view_sort]+" · 切换",false,-1,true,23)
	for j in range(start,limit):
		var i=j-start
		var no=list[j]
		var found=k.level[no]>0
		var x=119.+(i%5)*142.
		var y=211.+floori(i/5.)*133.
		var rect=Rect2(x,y,133.,126.)
		var focus=keybox(rect,"select",no) or no==id
		var leader=k.highlighted==no
		var seal=Gear.Sets.of(id)==Gear.Sets.of(no)
		var fill=SHELL if focus else Color("cad9d0") if found else Color("eadfcecf")
		var edge=VERMILION if focus else DARK_GOLD if leader or seal else Color(INK,.127)
		style_box(rect,fill,edge,3 if focus else 1)
		var center=rect.get_center()
		var height=77.
		draw_texture_rect(items[no],Rect2(center-Vector2(height*.5,57.),Vector2.ONE*height),false,Color.WHITE if found else Color(.306,.492,.501,.499))
		if leader:
			draw_circle(rect.position+Vector2(18,18),15.,VERMILION)
			stamp(x+18,y+18,"领",18,SHELL)
		elif seal:
			gems(rect.position+Vector2(17.,18.),1)
		var caption=Gear.SHORT[no]
		if found and g.view_sort==1:caption=compact(b.total_damage[no])
		stamp(center.x,y+91,caption,24,INK if found else GRAY,107.)
		if found:
			for m in Gear.MAX_TIER:solid(center.x-40.+m*17.,y+109.,13.,4.,VERMILION if m<k.level[no] else Color(INK,.173))
	stroke_line(854.,143.,854.,691.,Color(GRAY,.351))
	var center=1175.
	badge(Vector2(960.,178.),id,114.)
	stamp(1209,153.,Gear.NAMES[id],51,INK,357.,BRUSH)
	stamp(1209,205.,Gear.GRADES[tier]+("　·　领招" if k.highlighted==id else ""),25,VERMILION)
	stamp(center,253.,Gear.USE[id],25,INK,562.)
	stamp(center,291.,"二阶　"+Gear.SECOND[id],23,VERMILION if tier>=2 else GRAY,556.)
	stamp(center,324.,"三阶　"+Gear.LAST[id],23,VERMILION if tier>=3 else GRAY,556.)
	stamp(center,359.,"四阶减两成冷却　·　五阶增伤三成，四招合击，同组三秒一次",21,VERMILION if tier>=4 else GRAY,583.)
	stamp(center,403.,"绝式　"+Gear.ACT[id],31,VERMILION,544.)
	wrap_text(center,443.,Gear.RELEASE[id],21,24,INK,31.)
	var group=Gear.Sets.of(id)
	if group>=0:
		var count=Gear.Sets.active_members(k.level,id).size()
		var desc="合招　%s　·　%d / 3"%[Gear.Sets.NAMES[group],count]
		if count>=2:desc+="　同组增伤 %d%%"%roundi(100.*(Gear.LINK_FORCE[count]-1.))
		stamp(center,520.,desc,27,VERMILION if count>=2 else INK,532.)
		stamp(center,557.,Gear.Sets.TIPS[group],23,GRAY,553.)
		for i in 3:
			var other=Gear.Sets.SETS[group][i]
			if other>=Gear.BARE:continue
			var r=Rect2(908.+i*183.,580.,175.,56.)
			var over=keybox(r,"select",other)
			style_box(r,Color("e7d8b8") if over else Color("f4e9d6eb"),DARK_GOLD if id==other else Color(INK,.191),1)
			badge(r.position+Vector2(29.,28.),other,44.)
			stamp(r.position.x+106.,607.,Gear.SHORT[other]+(" · 已得" if k.level[other] else " · 缺"),21,INK if k.level[other] else GRAY,111.)
	ink_band(Rect2(856.,643.,635.,110.),Color("fff5e0",.695))
	stamp(center,666.,("常招冷却 %.2f 秒　·　伤害 %s　·　绝式 %d 次"%[b.relic_period(id),compact(b.total_damage[id]),b.bursts[id]]) if tier>0 else "点同组法宝可查看它的招式",23,GRAY,552.)
	if g.forging:
		ink_band(Rect2(133.,617.,647.,112.),Color("fff5e0",.714))
		stamp(472.,647.,"点选已有法宝　·　消耗当前宝匣与 2 粒灵砂",26,VERMILION,697.)
		stamp(472.,703.,"宝匣 × %d　　灵砂 × %d"%[k.boxes,k.dust],25,SLATE,664.)
		var can=k.can_refine(id)
		var end=k.next_tier(id) if can else 0
		var extra="　灵砂 +1" if k.golden() and can and end==tier+1 else ""
		var benefit=Gear.benefit(id,end)
		var change=("金匣 " if k.golden() else "")+"升至"+Gear.GRADES[end]+"　·　"+benefit+extra if can else "已达五阶" if tier==Gear.MAX_TIER else "尚未收取"
		if can and end==tier+2:
			stamp(center,699.,"金匣 "+Gear.GRADES[tier+1]+"　·　"+Gear.benefit(id,tier+1,true),22,VERMILION,570.)
			stamp(center,731.,"再到 "+Gear.GRADES[end]+"　·　"+Gear.benefit(id,end,true),22,VERMILION,570.)
		else:stamp(center,718.,change,24,VERMILION if can else GRAY,556.)
		option(Rect2(503.,765.,223.,68.),"close","返回宝匣",false,-1,true,26)
		option(Rect2(749.,765.,389.,68.),"refine","确认升阶" if touch else "确认升阶  ·  回车",true,-1,can,26)
		return
	stamp(472.,638.,"领招两件合击 %.2f 秒　·　三件 %.2f 秒　·　同组均获增伤"%[b.joint_period(2),b.joint_period(3)],23,GRAY,697.)
	for i in 5:
		option(Rect2(120+i*142.,668.,132.,61.),"form",Gear.FORM_TITLES[i],b.form==i,i,true,23)
	option(Rect2(905.,691.,261.,69.),"lead","尚未收取" if tier==0 else "设为领招" if k.highlighted!=id else "已领招",false,-1,tier>0 and k.highlighted!=id,27)
	var can=tier>0 and b.energy+.001>=k.cost and b.ultimate<=.0
	option(Rect2(1184.,691.,269.,69.),"single","单放 · %d 气"%k.cost,can,-1,can,27)
	var back="返回暂停" if g.prev_bag=="pause" else "返回开匣" if g.prev_bag=="treasure" else "继续"
	var buttons=[["close",back,true],["attributes","属性"],["lineage","相生谱" if touch else "相生谱 K"],["statistics","战绩"],["codex","操作说明"]]
	if k.boxes:buttons.append(["box",("金匣" if k.golden() else "开匣")+" ×%d"%k.boxes])
	if b.energy>=99.99 and b.ultimate<=.0:buttons.append(["burst","万宝齐鸣"])
	row(buttons,764.,176. if buttons.size()>6 else 203.,68.)

func compact(n:int)->String:
	return ("%.1f 万"%(n/10000.)) if n>99999 else str(n)

func catalogue():
	var q=board("山海妖谱",1374.,788.)
	var idx=g.book_page
	var picked=g.pick_beast
	var left=177.
	bound_note(left,139.,182.,"已见 %d / %d"%[g.library.size(),BOOK.size()])
	tabs(Vector2(left,181.),idx,389.,ceili(BOOK.size()/float(BEASTS_PER_PAGE)))
	solid(left-5.,245.,395.,456.,Color(SHELL,.381))
	for ix in mini(BEASTS_PER_PAGE,BOOK.size()-idx*BEASTS_PER_PAGE):
		var id=BOOK[ix+idx*BEASTS_PER_PAGE]
		var found=id in g.library
		var active=id==picked
		var r=Rect2(left,246.+ix*76.,386.,72.)
		var hit=found and keybox(r,"beast",id)
		var pt=r.get_center()
		if active or hit:ink_band(r,INK)
		elif found:style_box(r,Color(SLATE,.082),Color.TRANSPARENT,1)
		else:stroke_line(left+11.,r.end.y,left+375.,r.end.y,Color(SLATE,.134))
		var tone=PALE if active or hit else SLATE if found else Color(GRAY,.6)
		if found:creature(id,Vector2(left+53.,pt.y),79.)
		else:stamp(left+53.,pt.y,"·",31,tone)
		text(left+114.,pt.y,name_of(id) if found else "未遇见",26,tone,206.)
		if found:stamp(left+328.,pt.y,"%d"%g.library[id],20,tone,85.)
	stroke_line(599.,195.,599.,698.,Color(SLATE,.47))
	var x=1021.
	if picked<1 or not g.library.has(picked):
		stamp(x,347.,"此卷尚无墨迹",54,INK,654.,BRUSH)
		stamp(x,442.,"入山见过的妖物，才会留在谱上。",29,SLATE,604.)
	else:
		var kind=2 if picked in [13,14,15,31,32,33] else 1 if picked in [9,10,11,12,24,25,26,27,30,34,35,36] else 0
		var mid=Vector2(x,360.)
		draw_circle(mid,140.,Color(SLATE,.087))
		for ring in 3:
			draw_arc(mid,143.+ring*5.,-PI*.739+ring*.421,PI*(1.128-ring*.074),95,Color(DARK_GOLD,.51-.124*ring),2.38-ring*.5,true)
		creature(picked,mid,339.)
		style_box(Rect2(716.,220.,58.,115.),VERMILION,PALE,1)
		for j in 2:stamp(745.,253.+j*42.,FAMILIES[kind][j],35,SHELL,0.,BRUSH)
		stamp(x,543.,name_of(picked),51,INK,.0,BRUSH)
		stamp(1302.,523.,"斩妖 %d"%g.library[picked],23,GRAY,179.)
		stamp(x,593.,"拆招　·　"+COUNTER[picked],25,VERMILION)
		var clue=Ridge.HINTS[picked-34]+"掉落"+Ridge.TREASURES[picked-34]+"。" if picked>=34 else OLD_TIPS[picked-28] if picked>=28 else Beasts.BEAST_TIPS[picked]
		wrap_text(x,645.,clue,23,27,SLATE,41.)
	row([["bookback","收起妖谱",true]],731.,235.)

func report():
	var k=b.kit
	var q=board("此行战绩",1420.,793.)
	var ordered=k.picked.duplicate()
	ordered.append(Gear.BARE)
	ordered.sort_custom(func(a,c):return b.total_damage[a]>b.total_damage[c])
	var total=b.total_damage.reduce(func(a,v):return a+v,0)
	stamp(800.,202.,"斩妖 %d　·　最高连斩 %d　·　试炼 %d / %d　·　降伏妖王 %d"%[b.kills,b.max_chain,b.optional,b.attempted,b.victories],29,INK,1180.)
	var left=146.
	var top=273.
	text(left,top,"伤害占比",27,VERMILION)
	stamp(487.,top,"斩妖",23,GRAY)
	stamp(608.,top,"绝式",23,GRAY)
	stamp(749.,top,"伤害",23,GRAY)
	for i in mini(6,ordered.size()):
		var id=ordered[i]
		var y=top+57.+i*66.
		var f=b.total_damage[id]/float(maxi(1,total))
		if id==Gear.BARE:stamp(176.,y,"武",31,INK,0.,BRUSH)
		else:badge(Vector2(176.,y),id,58.)
		text(220.,y-5.,Gear.SHORT[id] if id!=Gear.BARE else "兵招",23,INK)
		text(341.,y-5.,"%.1f%%"%(f*100.),22,GRAY)
		solid(221.,y+16.,176.,5.,Color(INK,.18))
		solid(221.,y+16.,176.*f,5.,VERMILION)
		stamp(487.,y,str(b.downed_by[id]),24,INK)
		stamp(608.,y,str(b.bursts[id]),24,SLATE)
		stamp(749.,y,compact(b.total_damage[id]),23,INK,130.)
	stroke_line(851.,244.,851.,699.,Color(GRAY,.338))
	var x=1156.
	stamp(x,277.,"兵 招",29,VERMILION)
	var names=["剑","枪","掌","符"]
	for i in 4:
		var px=x-189+i*126.
		draw_circle(Vector2(px,344.),34.,INK)
		stamp(px,344.,names[i],35,SHELL,0.,BRUSH)
		stamp(px,406.,str(b.attacks[i]),24,INK)
	stamp(x,461.,"反斩 %d 次　·　断招 %d 次　·　合击 %d 次"%[b.ripostes,b.breach_count,b.pair_casts],25,INK,518.)
	stamp(x,508.,"金身挡伤 %d 次　·　采得灵芝 %d 株"%[b.blocks[2],b.foraged],23,GRAY,512.)
	stamp(x,570.,"战斗 "+time_text(b.time)+"　·　破关 "+str(b.victories),26,VERMILION)
	var words=PackedStringArray()
	for id in k.boons:words.append(Gear.BOONS[id][0])
	stamp(x,622.,"神通　"+("　".join(words) if words else "尚未破境"),24,INK,522.)
	stamp(x,668.,"合招伤害归入发动合招的法宝",22,GRAY,486.)
	row([["summaryback","返回",true],["lineage","相生谱" if touch else "相生谱 K"]],724.,249.)

func seal_pair(k,family:int,x:float,y:float):
	var first=Gear.Links.FIRST[family]
	var other=Gear.Links.OTHER[family]
	for n in 2:
		var ids=first if n==0 else other
		var pos=Vector2(x+29.*n,y+33.*n)
		if ids.is_empty():
			disc(pos,26.,Color("195760"),GOLD)
			stamp(pos.x,pos.y,"水",30,SHELL,41.,BRUSH)
			continue
		var focus=ids[0]
		for id in ids:
			if k.level[id]>k.level[focus]:focus=id
		var owned=k.level[focus]>0
		disc(pos,33.,Color("faf0d5") if owned else Color("dedccc"),DARK_GOLD if owned else GRAY)
		draw_texture_rect(items[focus],Rect2(pos-Vector2(27.,27.),Vector2(54.,54.)),false,Color.WHITE if owned else Color(.51,.62,.61,.61))

func lineage():
	var k=b.kit
	var book=Gear.Links
	board("相生谱",1476.,840.)
	var discovered=0
	for i in book.COUNT:
		if book.enabled(k.level,i):discovered+=1
	var preview=-1
	if g.lineage_return=="treasure" and g.lineage_choice<k.reserve.size():preview=k.reserve[g.lineage_choice]
	elif g.lineage_return=="inventory":preview=g.selected
	var hint="两侧各有一件即可相生，按下列条件自动出招。"
	if preview>=0 and preview<k.BARE:
		var extra=book.gains(k,preview)
		if extra:hint="收下"+k.NAMES[preview]+"，可再添 %d 种相生。"%extra.size()
	stamp(800.,166.,hint+"　已具备 %d / 8"%discovered,26,SLATE,1182.)
	for i in book.COUNT:
		var col=i%2
		var x=115.+col*699.
		var y=199.+floori(i*.5)*131.
		var known=book.enabled(k.level,i)
		var would=not known and preview>=0 and book.enabled(k.level,i,preview)
		var uses=b.weave.uses[i]
		var c=VERMILION if known else Color("19675f") if would else GRAY
		var area=Rect2(x,y,671.,121.)
		bevel(area,Color("fff1cecf") if known else Color("e4eeddd6") if would else Color("fff8e3b8"),Color(c,.41 if known or would else .21),8.,1.2)
		seal_pair(k,i,x+51.,y+43.)
		text(x+125.,y+28.,book.TITLES[i],33,c,228.,BRUSH)
		var state=("已发 %d 次"%uses if uses else "已齐") if known else "收取可成" if would else "待凑齐"
		if known and b.weave.damage[i]>0:state+="　·　伤害 "+compact(b.weave.damage[i])
		if i==book.FROST and b.weave.frozen:state+="　·　冻敌 %s 次"%compact(b.weave.frozen)
		stamp(x+487.,y+27.,state,21,c,331.)
		text(x+125.,y+63.,book.ingredients(k,i),23,SLATE,396.)
		stamp(x+588.,y+63.,"间隔 %.1f 秒"%book.GAPS[i],20,GRAY,128.)
		var hint_line=book.HINT[i]
		if i==book.CHIME and b.weave.silenced:hint_line="伞挡或盾撞触发，已震落 %d 支飞羽"%b.weave.silenced
		text(x+125.,y+96.,hint_line,22,INK,519.)
	var t=b.tide
	var meta="剑潮 %d / %d　·　反斩拔剑 %d 次　·　剑潮斩妖 %d　·　金匣 %d 个"%[t.taken,t.offered,t.answered,t.kills,k.gold_count]
	ink_band(Rect2(224.,722.,1152.,44.),Color(SHELL,.82))
	stamp(800.,744.,meta,23,SLATE,1071.)
	row([["lineage_back","返回" if g.lineage_return else "继续",true]],779.,244.,62.)

func draw_page():
	if page=="lineage":lineage()
	elif page=="bestiary":catalogue()
	elif page=="statistics":report()
	elif page=="attributes":attributes()
	elif page=="realms":realms()
	elif page=="restart":
		board("另起一局",913.,483.)
		stamp(800.,427.,"重新入山会覆盖上一关的存档。",31,INK,777.)
		row([["close","保留存档",true],["fresh","重新入山"]],536.,236.)
	else:super.draw_page()
