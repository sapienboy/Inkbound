extends "res://scripts/interface.gd"
## Book, inventory and fight report share the UI scale, independent of the 3D render resolution.
const Beasts=preload("res://scripts/bestiary.gd")
const Ridge=preload("res://scripts/ridge.gd")
const BEASTS_PER_PAGE=6
const Newcomers=preload("res://scripts/incursion.gd")
const BOOK=[
	28,29,1,3,4,8,18,2,5,6,7,16,17,19,20,21,22,23,
	37,38,39,40,41,42,43,44,45,46,47,48,
	30,9,10,11,12,24,25,26,27,34,35,36,49,50,51,52,53,54,
	31,13,32,14,15,33,55,56,57,58,59,60]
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
	if id>=Newcomers.FIRST:return Newcomers.NAMES[id-Newcomers.FIRST]
	if id>=34:return Ridge.NAMES[id-34]
	return OLD_NAMES[id-28] if id>=28 else Beasts.BEAST_NAMES[id]

func clue_of(id:int)->String:
	if id>=Newcomers.FIRST:return Newcomers.NOTES[id-Newcomers.FIRST]
	if id>=34:return Ridge.HINTS[id-34]+"掉落"+Ridge.TREASURES[id-34]+"。"
	return OLD_TIPS[id-28] if id>=28 else Beasts.BEAST_TIPS[id]

func answer_of(id:int)->String:
	return Newcomers.ANSWER[id-Newcomers.FIRST] if id>=Newcomers.FIRST else COUNTER[id]

func family(id:int)->int:
	if id>=Newcomers.ROYAL or id in [13,14,15,31,32,33]:return 2
	return 1 if id>=Newcomers.CAPTAIN or id in [9,10,11,12,24,25,26,27,30,34,35,36] else 0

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
	if count>6:
		var w=span*.311
		small_button(Rect2(at,Vector2(w,58.)),"turn","上卷",-1)
		small_button(Rect2(at+Vector2(span-w,.0),Vector2(w,58.)),"turn","下卷",1)
		stamp(at.x+span*.5,at.y+29.,"%d / %d"%[idx+1,count],25,VERMILION,w)
		return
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
	manual_link(183.,86.)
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
			notes.area(Rect2(left-9.,y-20.,378.,40.),Manual.ALIASES.get(data[0],data[0]))
			text(left,y,data[0],25,GRAY,183.)
			stamp(left+256.,y,data[1],28,VERMILION if row_id==0 else INK,194.)
	stroke_line(169.,443.,1431.,443.,Color(DARK_GOLD,.44))
	var cols=[261.,447.,627.,806.]
	notes.area(Rect2(716.,462.,187.,40.),"兵招冷却",-1,12)
	for j in 4:
		stamp(cols[j],482.,["兵招","索敌范围","招式范围","冷却"][j],24,GRAY,178.)
	for kind in range(1,5):
		var y=528.+(kind-1)*47.
		var hot_move=b.actual_form==kind
		notes.area(Rect2(163.,y-22.,197.,44.),"兵招",kind,12)
		notes.area(Rect2(360.,y-22.,178.,44.),"索敌范围",kind,12)
		notes.area(Rect2(538.,y-22.,178.,44.),"招式范围",kind,12)
		notes.area(Rect2(716.,y-22.,187.,44.),"兵招冷却",kind,12)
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
		notes.area(Rect2(948.,458.,460.,48.),"领招")
		notes.area(Rect2(948.,506.,460.,45.),"冷却",id)
		notes.area(Rect2(948.,552.,460.,94.),"合招",id)
		stamp(1235.,483.,"领招　"+Gear.NAMES[id]+"　"+Gear.GRADES[k.level[id]],26,VERMILION,370.,FONT,"领招")
		stamp(1235.,529.,"常招冷却 %.2f 秒　余 %.2f 秒"%[b.relic_period(id),maxf(.0,b.reloads[id])],23,INK,370.)
		var n=k.links(id)
		stamp(x,577.,Gear.Sets.NAMES[Gear.Sets.of(id)]+"　%d / 3　同组增伤 %s"%[n,bonus(Gear.LINK_FORCE[n])],23,SLATE,457.)
		stamp(x,620.,"再收一件同组法宝可合招" if n<2 else "合招间隔 %.2f 秒　余 %.2f 秒"%[b.joint_period(n),maxf(.0,b.pair_charge)],23,INK,440.,FONT,"合招")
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
	manual_link(182.,86.)
	stamp(800.,182.,k.realm_title+"　·　"+k.advance_text(),27,VERMILION,1242.)
	for i in Gear.REALMS.size():
		var col=floori(i/5.)
		var line=i%5
		var x=150.+col*444.
		var y=242.+line*99.
		var current=i==k.rank-1
		var learned=i<k.rank
		notes.area(Rect2(x-12.,y-24.,415.,88.),"境界",i)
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
	board("指定升阶" if g.forging else "万宝录",1468.,834.)
	manual_link(1241.,58.)
	if not touch:stamp(1116.,87.,"悬停词条看用法",22,GRAY,196.)
	var id=g.selected
	if id<0 or id>=Gear.BARE:id=0
	var tier=k.level[id]
	var list=g.tab_order
	var idx=g.bag_page
	var start=idx*g.PAGESIZE
	var limit=mini(start+g.PAGESIZE,list.size())
	bound_note(133.,110.,193.,"参战  %d / %d"%[k.picked.size(),Gear.BARE])
	if k.seek_id>=0 and not g.forging:
		var tag=Rect2(326.,76.,239.,55.)
		var title=("在匣 · " if k.seek_ready() else "寻宝 · ")+Gear.NAMES[k.seek_id]
		small_button(tag,"find_mark",title,-1,k.seek_id==id,23)
	text(133.,165.,"五阶 %d 件"%k.level.count(Gear.MAX_TIER),23,GRAY,97.)
	tabs(Vector2(461.,144.),idx,351.,ceili(list.size()/float(g.PAGESIZE)))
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
			notes.area(Rect2(rect.position,Vector2(37.,37.)),"领招",-1,12)
			draw_circle(rect.position+Vector2(18,18),15.,VERMILION)
			stamp(x+18,y+18,"领",18,SHELL)
		elif seal:
			notes.area(Rect2(rect.position,Vector2(34.,37.)),"合招",id,12)
			gems(rect.position+Vector2(17.,18.),1)
		if no==k.seek_id:
			var seek_pos=Vector2(x+113.,y+20.)
			disc(seek_pos,16.,VERMILION,GOLD)
			stamp(seek_pos.x,seek_pos.y,"寻",21,SHELL,33.,BRUSH)
			notes.area(Rect2(seek_pos-Vector2(18.,18.),Vector2(36.,36.)),"寻宝",no,13)
		var caption=Gear.SHORT[no]
		if found and g.view_sort==1:caption=compact(b.total_damage[no])
		stamp(center.x,y+91,caption,24,INK if found else GRAY,107.)
		if found:
			for m in Gear.MAX_TIER:solid(center.x-40.+m*17.,y+109.,13.,4.,VERMILION if m<k.level[no] else Color(INK,.173))
	stroke_line(854.,143.,854.,691.,Color(GRAY,.351))
	var center=1175.
	notes.area(Rect2(887.,121.,547.,117.),"宝图",id)
	notes.area(Rect2(1034.,184.,389.,45.),"领招" if k.highlighted==id else "升阶",id)
	notes.area(Rect2(895.,235.,563.,36.),"常招",id)
	notes.area(Rect2(895.,274.,563.,99.),"升阶",id)
	notes.area(Rect2(895.,378.,563.,114.),"绝式",id)
	notes.area(Rect2(895.,495.,563.,82.),"合招",id)
	badge(Vector2(960.,178.),id,114.)
	stamp(1209,153.,Gear.NAMES[id],51,INK,357.,BRUSH)
	stamp(1209,205.,Gear.GRADES[tier]+("　·　领招" if k.highlighted==id else ""),25,VERMILION,.0,FONT,"领招")
	stamp(center,253.,Gear.USE[id],25,INK,562.)
	stamp(center,291.,"二阶　"+Gear.SECOND[id],23,VERMILION if tier>=2 else GRAY,556.)
	stamp(center,324.,"三阶　"+Gear.LAST[id],23,VERMILION if tier>=3 else GRAY,556.)
	stamp(center,359.,"四阶减两成冷却　·　五阶增伤三成，四招合击，同组三秒一次",21,VERMILION if tier>=4 else GRAY,583.)
	stamp(center,403.,"绝式　"+Gear.ACT[id],31,VERMILION,544.,FONT,"绝式")
	wrap_text(center,443.,Gear.RELEASE[id],21,24,INK,31.)
	var group=Gear.Sets.of(id)
	if group>=0:
		var count=Gear.Sets.active_members(k.level,id).size()
		var desc="合招　%s　·　%d / 3"%[Gear.Sets.NAMES[group],count]
		if count>=2:desc+="　同组增伤 %d%%"%roundi(100.*(Gear.LINK_FORCE[count]-1.))
		stamp(center,520.,desc,27,VERMILION if count>=2 else INK,532.,FONT,"合招")
		stamp(center,557.,Gear.Sets.TIPS[group],23,GRAY,553.)
		for i in 3:
			var other=Gear.Sets.SETS[group][i]
			if other>=Gear.BARE:continue
			var r=Rect2(908.+i*183.,580.,175.,56.)
			var over=keybox(r,"select",other)
			notes.area(r,"合招",id,11)
			style_box(r,Color("e7d8b8") if over else Color("f4e9d6eb"),DARK_GOLD if id==other else Color(INK,.191),1)
			badge(r.position+Vector2(29.,28.),other,44.)
			stamp(r.position.x+106.,607.,Gear.SHORT[other]+(" · 已得" if k.level[other] else " · 缺"),21,INK if k.level[other] else GRAY,111.)
	ink_band(Rect2(856.,643.,635.,110.),Color("fff5e0",.695))
	var info="点同组法宝可查看它的招式"
	if tier>0:info="常招冷却 %.2f 秒　·　伤害 %s　·　绝式 %d 次"%[b.relic_period(id),compact(b.total_damage[id]),b.bursts[id]]
	elif not g.forging:
		info=Manual.search_line(b,id)
		notes.area(Rect2(898.,645.,555.,41.),"寻宝",id,11)
	stamp(center,666.,info,23,GRAY,552.)
	if g.forging:
		ink_band(Rect2(133.,617.,647.,112.),Color("fff5e0",.714))
		stamp(472.,647.,"点选已有法宝　·　消耗当前宝匣与 2 粒灵砂",26,VERMILION,697.)
		if k.seek_ready():
			stamp(472.,703.,"确认升阶会放弃本匣寻得的"+Gear.NAMES[k.seek_id],25,VERMILION,664.)
		else:stamp(472.,703.,"宝匣 × %d　　灵砂 × %d"%[k.boxes,k.dust],25,SLATE,664.)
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
	notes.area(Rect2(126.,621.,695.,34.),"合招",id)
	stamp(472.,638.,"领招两件合击 %.2f 秒　·　三件 %.2f 秒　·　同组均获增伤"%[b.joint_period(2),b.joint_period(3)],23,GRAY,697.)
	for i in 5:
		option(Rect2(120+i*142.,668.,132.,61.),"form",Gear.FORM_TITLES[i],b.form==i,i,true,23)
	if tier:
		option(Rect2(905.,691.,261.,69.),"lead","设为领招" if k.highlighted!=id else "已领招",false,-1,k.highlighted!=id,27)
		var can=b.energy+.001>=k.cost and b.ultimate<=.0
		option(Rect2(1184.,691.,269.,69.),"single","单放 · %d 气"%k.cost,can,-1,can,27)
	else:
		var active=k.can_seek(id,b.chapter) and not b.ended
		var seek_title="寻宝 · "+Gear.NAMES[id] if k.seek_id<0 else "改寻 · "+Gear.NAMES[id]
		if active and not touch:seek_title+="  F"
		if not active:
			seek_title="本关已寻宝" if k.seek_id<0 else "已寻得 · 换批保留" if k.seek_ready() else "正在寻宝"
		if id in k.reserve:
			option(Rect2(905.,691.,548.,69.),"box","查看宝匣 · "+Gear.NAMES[id],true,id,k.boxes>0,27)
		elif k.seek_id>=0 and k.seek_id!=id:
			option(Rect2(905.,691.,261.,69.),"seek",seek_title,active,-1,active,25)
			option(Rect2(1184.,691.,269.,69.),"select","查看 · "+Gear.NAMES[k.seek_id],false,k.seek_id,true,25)
		else:option(Rect2(905.,691.,548.,69.),"seek",seek_title,active,-1,active,27)
	var back="返回暂停" if g.prev_bag=="pause" else "返回开匣" if g.prev_bag=="treasure" else "返回" if g.prev_bag else "继续"
	var buttons=[["close",back,true],["attributes","属性"],["lineage","相生谱" if touch else "相生谱 K"],["statistics","战绩"],["codex","操作说明"]]
	if k.boxes:buttons.append(["box",("金匣" if k.golden() else "开匣")+" ×%d"%k.boxes])
	if b.energy>=99.99 and b.ultimate<=.0:buttons.append(["burst","万宝齐鸣"])
	row(buttons,764.,176. if buttons.size()>6 else 203.,68.)

func compact(n:int)->String:
	return ("%.1f 万"%(n/10000.)) if n>99999 else str(n)

func catalogue():
	board("山海妖谱",1374.,788.)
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
		var kind=family(picked)
		notes.area(Rect2(688.,197.,665.,412.),"妖物",picked)
		var mid=Vector2(x,360.)
		draw_circle(mid,140.,Color(SLATE,.087))
		for ring in 3:
			draw_arc(mid,143.+ring*5.,-PI*.739+ring*.421,PI*(1.128-ring*.074),95,Color(DARK_GOLD,.51-.124*ring),2.38-ring*.5,true)
		creature(picked,mid,339.)
		style_box(Rect2(716.,220.,58.,115.),VERMILION,PALE,1)
		for j in 2:stamp(745.,253.+j*42.,FAMILIES[kind][j],35,SHELL,0.,BRUSH)
		stamp(x,543.,name_of(picked),51,INK,.0,BRUSH)
		stamp(1302.,523.,"斩妖 %d"%g.library[picked],23,GRAY,179.)
		stamp(x,593.,"拆招　·　"+answer_of(picked),25,VERMILION)
		var clue=clue_of(picked)
		wrap_text(x,645.,clue,23,27,SLATE,41.)
	row([["bookback","收起妖谱",true]],731.,235.)

func report():
	var k=b.kit
	var q=board("此行战绩",1420.,793.)
	var ordered=k.picked.duplicate()
	ordered.append(Gear.BARE)
	ordered.sort_custom(func(a,c):return b.total_damage[a]>b.total_damage[c])
	var total=b.total_damage.reduce(func(a,v):return a+v,0)
	stamp(800.,202.,"斩妖 %d　·　最高连斩 %d　·　试炼 %d / %d　·　降伏妖王 %d"%[b.kills,b.max_chain,b.optional,b.attempted,b.kings_slain],29,INK,1180.)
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
		notes.area(Rect2(548.,y-26.,120.,52.),"绝式",id)
		stamp(608.,y,str(b.bursts[id]),24,SLATE)
		stamp(749.,y,compact(b.total_damage[id]),23,INK,130.)
	stroke_line(851.,244.,851.,699.,Color(GRAY,.338))
	var x=1156.
	stamp(x,277.,"兵 招",29,VERMILION)
	var names=["剑","枪","掌","符"]
	for i in 4:
		var px=x-189+i*126.
		notes.area(Rect2(px-48.,296.,96.,132.),"兵招",i+1)
		draw_circle(Vector2(px,344.),34.,INK)
		stamp(px,344.,names[i],35,SHELL,0.,BRUSH)
		stamp(px,406.,str(b.attacks[i]),24,INK)
	stamp(x,461.,"反斩 %d 次　·　断招 %d 次　·　合击 %d 次"%[b.ripostes,b.breach_count,b.pair_casts],25,INK,518.)
	stamp(x,508.,"护体挡伤 %d 次　·　采得灵芝 %d 株"%[b.blocks[2],b.foraged],23,GRAY,512.)
	stamp(x,570.,"战斗 "+time_text(b.time)+"　·　破关 "+str(b.victories),26,VERMILION)
	var words=PackedStringArray()
	for id in k.boons:words.append(Gear.BOONS[id][0])
	notes.listing=true
	stamp(x,622.,"神通　"+("　".join(words) if words else "尚未破境"),24,INK,522.)
	notes.listing=false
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

func ingredient_links(k,book,index:int,x:float,y:float):
	var parts=[]
	for side in [book.FIRST[index],book.OTHER[index]]:
		if parts:parts.append([" ＋ ",-1])
		if not side:parts.append(["水面",-1])
		for j in side.size():
			if j:parts.append([" / ",-1])
			parts.append([k.SHORT[side[j]],side[j]])
	var size=23
	var width=0.
	while size>16:
		width=.0
		for item in parts:width+=FONT.get_string_size(item[0],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		if width<=391.:break
		size-=1
	for part in parts:
		var item_id=part[1]
		var span=FONT.get_string_size(part[0],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var color=SLATE
		if item_id>=0:
			var hover=not b.ended and keybox(Rect2(x-4.,y-16.,span+8.,32.),"ingredient",item_id)
			if hover or k.seek_id==item_id:
				color=VERMILION
				stroke_line(x,y+14.,x+span,y+14.,Color(VERMILION,.715),1.5)
			elif k.level[item_id]:color=INK
		text(x,y,part[0],size,color)
		x+=span

func lineage():
	var k=b.kit
	var book=Gear.Links
	board("相生谱",1476.,840.)
	manual_link(163.,77.)
	var discovered=0
	for i in book.COUNT:
		if book.enabled(k.level,i):discovered+=1
	tabs(Vector2(1173.,77.),g.lineage_page,251.,ceili(book.COUNT/float(g.PAIRS_PER_PAGE)))
	var preview=g.reaction_context()
	var hint="两侧各取一件　·　点名字查法宝，点条目查缺件" if not b.ended else "两侧各有一件即可相生，按下列条件自动出招。"
	if preview>=0 and preview<k.BARE:
		var extra=book.gains(k,preview)
		if extra:hint="收下"+k.NAMES[preview]+"，可再添 %d 种相生。"%extra.size()
	stamp(800.,166.,hint+"　已具备 %d / %d"%[discovered,book.COUNT],26,SLATE,1182.)
	var offset=g.lineage_page*g.PAIRS_PER_PAGE
	for i in range(offset,mini(offset+g.PAIRS_PER_PAGE,book.COUNT)):
		var col=i%2
		var x=115.+col*699.
		var y=199.+floori((i-offset)*.5)*131.
		var known=book.enabled(k.level,i)
		var would=not known and preview>=0 and book.enabled(k.level,i,preview)
		var uses=b.weave.uses[i]
		var c=VERMILION if known else Color("19675f") if would else GRAY
		var area=Rect2(x,y,671.,121.)
		var over=not b.ended and keybox(area,"recipe",i)
		notes.area(area,"相生",i,12)
		bevel(area,Color("fff1cecf") if known else Color("e4eeddd6") if would else Color("fff8e3b8"),Color(c,.41 if known or would else .21),8.,1.2)
		if over:bevel(area.grow(-1.),Color.TRANSPARENT,VERMILION,8.,1.9)
		seal_pair(k,i,x+51.,y+43.)
		text(x+125.,y+28.,book.TITLES[i],33,c,228.,BRUSH)
		var state=("已发 %d 次"%uses if uses else "已齐") if known else "收取可成" if would else "待凑齐"
		if known and b.weave.damage[i]>0:state+="　·　伤害 "+compact(b.weave.damage[i])
		if i==book.FROST and b.weave.frozen:state+="　·　冻敌 %s 次"%compact(b.weave.frozen)
		stamp(x+487.,y+27.,state,21,c,331.)
		ingredient_links(k,book,i,x+125.,y+63.)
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
	if page=="manual":manual_page()
	elif page=="lineage":lineage()
	elif page=="bestiary":catalogue()
	elif page=="statistics":report()
	elif page=="attributes":attributes()
	elif page=="realms":realms()
	elif page=="restart":
		board("另起一局",913.,483.)
		stamp(800.,427.,"重新入山会覆盖上一关的存档。",31,INK,777.)
		row([["close","保留存档",true],["fresh","重新入山"]],536.,236.)
	else:super.draw_page()

func manual_samples(key:String):
	# Use the embossed emblems already seen on the field and in the bag.
	# Examples with no run are marked as such and never grant equipment.
	var id=Manual.relic_id(g,-1)
	var k=b.kit if b else null
	var names=[]
	var ids=[]
	var mode=""
	var title="示例"
	match key:
		"合招":
			var index=Gear.Sets.of(id)
			ids=Gear.Sets.SETS[maxi(index,0)]
			title="同组" if index>=0 else "示例"
			mode="item"
		"领招","齐鸣":
			ids=k.order().slice(0,3) if k and k.picked else [0,2,4]
			mode="order"
			title="起手" if k and k.picked else "示例"
		"相生":
			ids=[11,4]
			mode="item"
			title="焚风卷"
		"绝式","常招","单放","冷却","法宝":
			var held=id if id<Gear.BARE else 0
			ids=[held]
			mode="art"
			if k and k.level[held]>0:title="已得"
		"灵宝","精英":
			ids=[0,1,2]
			mode="charm"
			title="灵宝"
		"神通","心法":
			var earned=[]
			if k:earned=k.boons if key=="神通" else k.learned
			if earned:
				ids=earned.slice(maxi(0,earned.size()-3))
				title="已学"
			else:ids=[0,1,2]
			mode="talent"
		"兵招","重招","招式范围","索敌范围":
			title="兵招"
			names=["剑","枪","掌","符"]
			mode="seal"
		_:return
	var count=maxi(1,maxi(ids.size(),names.size()))
	var middle=1084.
	var span=175. if count<=3 else 129.
	var y=554.
	ink_band(Rect2(696.,y-20.,99.,43.),SLATE)
	stamp(745.,y,title,23,SHELL,78.,BRUSH)
	for j in count:
		var x=middle+(j-(count-1)*.5)*span
		var n=ids[j] if ids else 0
		if mode=="seal":
			disc(Vector2(x,y),26.,INK if not b or b.actual_form!=j+1 else VERMILION,GOLD)
			stamp(x,y-2.,names[j],30,SHELL,46.,BRUSH)
			continue
		if mode=="art":
			badge(Vector2(x-191.,y),n,87.)
			text(x-128.,y,Gear.NAMES[n]+"　·　"+Gear.ACT[n],29,VERMILION,367.)
			continue
		var origin=Vector2(x-42.,y)
		var name=Gear.SHORT[n]
		if mode=="charm":
			Charm.charm(self,origin,31.,n)
			name=Hunts.TREASURES[n]
		elif mode=="talent":
			talent(origin,n,key=="神通",60.)
			name=(Gear.BOONS if key=="神通" else Gear.INSIGHTS)[n][0]
		else:
			var found=not k or k.level[n]>0 or title=="示例"
			disc(origin,32.,Color("eee6d1") if found else Color("e4e6dc"),DARK_GOLD if found else GRAY)
			badge(origin,n,54.)
			if title=="同组" and not found:name+=" · 缺"
		stamp(x+44.,y,name,23,INK,89.)
		if mode=="order" and j+1<count:
			var tip=Vector2(x+94.,y)
			flourish(tip-Vector2(13.,6.),tip,VERMILION,2.31)
			flourish(tip-Vector2(13.,-6.),tip,VERMILION,2.31)

func manual_page():
	board("招式释义",1412.,787.)
	var section=g.manual_group
	for i in Manual.TITLES.size():
		var r=Rect2(146.+i*188.,188.,180.,69.)
		var hot_tab=keybox(r,"topic",i)
		var x=r.get_center().x
		if section==i:ink_band(r,INK)
		elif hot_tab:ink_band(r,Color(GOLD,.338))
		if i!=0 and section!=i-1 and section!=i:inlay(Vector2(r.position.x-5.,222.),4.,DARK_GOLD)
		stamp(x,222.,Manual.TITLES[i],30,SHELL if section==i else VERMILION if hot_tab else INK,165.,BRUSH)
	stroke_line(149.,266.,1450.,266.,Color(DARK_GOLD,.511))
	var idx=g.manual_slot
	var list=Manual.PAGES[section]
	var pitch=360./ceilf(list.size()*.5)
	var height=pitch-9.
	for i in list.size():
		var r=Rect2(147.+(i%2)*236.,301.+floori(i*.5)*pitch,218.,height)
		if keybox(r,"term",i):idx=i
	for i in list.size():
		var at=Vector2(256.+(i%2)*236.,301.+height*.5+floori(i*.5)*pitch)
		var caption=list[i]
		if caption=="绝式":caption="绝式 · 绝技"
		if caption=="借势":caption="借势 · 回锋"
		if i==idx:
			var mark_height=minf(66.,height-4.)
			ink_band(Rect2(at-Vector2(107.,mark_height*.5),Vector2(214.,mark_height)),VERMILION)
			for side in [-1.,1.]:inlay(at+Vector2(side*86.,.0),4.,GOLD)
		elif g.manual_slot==i:inlay(at-Vector2(88.,.0),4.,VERMILION)
		stamp(at.x,at.y,caption,29,SHELL if i==idx else INK,158.)
		if i+2<list.size():stroke_line(at.x-86.,at.y+pitch*.5,at.x+86.,at.y+pitch*.5,Color(GRAY,.334))
	stroke_line(374.,321.,374.,638.,Color(GRAY,.248))
	ink_band(Rect2(158.,664.,434.,55.),Color("fff8e9f5"))
	stamp(375.,691.,"点上方换卷，点词条看用法" if touch else "鼠标停在词上查看　·　方向键选词",23,SLATE,411.)
	var key=list[idx]
	var entry=Manual.read(g,key)
	var rect=Rect2(634.,286.,819.,421.)
	bevel(rect,Color("fff7e7e8"),Color(DARK_GOLD,.541),14.,1.4)
	bevel(rect.grow(-7.),Color.TRANSPARENT,Color(DARK_GOLD,.25),10.,1.)
	var x=rect.get_center().x
	stamp(x,348.,entry[0],47,VERMILION,746.,BRUSH)
	var illustrated=key in ["合招","领招","齐鸣","相生","绝式","常招","单放","冷却","法宝","灵宝","精英","心法","神通","兵招","重招","招式范围","索敌范围"]
	var lines=lines_for(entry[1],24,29)
	for side in [-1.,1.]:
		flourish(Vector2(x,388.),Vector2(x+side*317.,388.),DARK_GOLD,1.12)
		inlay(Vector2(x+side*322.,388.),3.,DARK_GOLD)
	var first=431. if illustrated else 458.
	if lines.size()>1:first-=17.
	for phrase in lines:
		stamp(x,first,phrase,29,INK,725.)
		first+=35.
	stamp(x,first+(11. if illustrated else 29.),entry[2],27,SLATE,725.)
	if illustrated:manual_samples(key)
	ink_band(Rect2(x-366.,608.,732.,65.),INK)
	stamp(x,639.,entry[3],27,PALE,684.)
	row([["manual_back","返回",true]],739.,238.,66.)