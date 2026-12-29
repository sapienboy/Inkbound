extends "res://scripts/interface.gd"
## Book, inventory and fight report share the UI scale, independent of the 3D render resolution.
const Beasts=preload("res://scripts/bestiary.gd")
const BOOK=[28,29,1,3,4,8,18,2,5,6,7,16,17,19,20,21,22,23,30,9,10,11,12,24,25,26,27,31,13,32,14,15,33]
const OLD_NAMES=["魇狼","烬羽","赤角","夜啼鸦后","吞月狼王","镇山君"]
const OLD_TIPS=[
 "扑咬先压低身子。趁它伏地时横移，或把它领到石柱背后。",
 "飞羽会瞄准你的去路。虚线出现时变向，别顺着它走。",
 "冲起来便难改方向。侧身让过，再追着它停步的地方反击。",
 "一扇飞羽过后，会招来鸦群。贴近她的侧面，留意脚下的落印。",
 "先扑两次，再震地。第一次横移，用瞬步躲第二次。",
 "看清落石的先后。等外圈落定，再从正中撤出来。"]
const FAMILIES=["山野","凶兽","妖王"]
const COUNTER=["","长枪","破甲","控场","远攻","牵引","瞬步","眩晕","拂羽","侧闪","飞钩","绕侧","变向","近身","绕行","断招","绕背","离井","横闪","剪丝","避火","折返","近身","灭灯","绕侧","闪剑","离雾","避骑","横移","借石","诱撞","避羽","避扑","走位"]
var art={}
var atlas
var relic_points=[]
var report_items=[]
var report_stamp=-1

func _ready():
	super._ready()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/atlas.json"))

func name_of(id:int)->String:
	return OLD_NAMES[id-28] if id>=28 else Beasts.BEAST_NAMES[id]

func creature_art(id:int):
	if id in art:return art[id]
	var texture
	if id<28:
		var path="res://assets/yao/icon_%02d.png"%id
		if not ResourceLoader.exists(path):return null
		texture=load(path)
	else:
		var key=["hound","bird","hound","queen","moon","king"][id-28]
		var image=atlas[key]
		var spot=AtlasTexture.new()
		spot.atlas=load(image.sheets[0])
		spot.region=Rect2(image.w*15.,image.h*(1. if id==28 else 2.),image.w,image.h)
		spot.filter_clip=true
		texture=spot
	art[id]=texture
	return texture

func creature(id:int,at:Vector2,r:float):
	var image=creature_art(id)
	if not image:return
	var dims=Vector2(image.get_size())
	var size=dims*(r/maxf(dims.x,dims.y))
	var tone=Color(1.,.59,.36) if id==30 else Color.WHITE
	draw_texture_rect(image,Rect2((at-size*.5).round(),size.round()),false,tone)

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
		small_button(box,"turn","卷"+["一","二","三","四","五"][j],j-idx,idx==j)

func bag():
	var k=b.kit
	var q=board("万宝录",1468.,834.)
	var id=g.selected
	if id<0 or id>=Gear.BARE:id=0
	var tier=k.level[id]
	var list=g.tab_order
	var idx=g.bag_page
	var start=idx*g.PAGESIZE
	var limit=mini(start+g.PAGESIZE,list.size())
	text(133.,110.,"参战  %d / %d"%[k.picked.size(),Gear.BARE],29,VERMILION)
	text(133.,165.,"三阶 %d 件"%k.level.count(3),23,GRAY,97.)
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
		var fill=SHELL if focus else Color("c7d9d1") if found else Color(INK,.048)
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
			for m in 3:solid(center.x-26.+m*18.,y+109.,15.,4.,VERMILION if m<k.level[no] else Color(INK,.173))
	stroke_line(854.,143.,854.,691.,Color(GRAY,.351))
	var center=1175.
	badge(Vector2(960.,178.),id,114.)
	stamp(1209,153.,Gear.NAMES[id],51,INK,357.,BRUSH)
	stamp(1209,205.,Gear.GRADES[tier]+("　·　领招" if k.highlighted==id else ""),25,VERMILION)
	stamp(center,258.,Gear.USE[id],26,INK,565.)
	stamp(center,300.,"二阶　"+Gear.SECOND[id],23,VERMILION if tier>=2 else GRAY,556.)
	stamp(center,335.,"三阶　"+Gear.LAST[id],23,VERMILION if tier>=3 else GRAY,556.)
	stroke_line(906.,362.,1448.,362.,Color(GRAY,.285))
	stamp(center,394.,"绝式　"+Gear.ACT[id],31,VERMILION,544.)
	wrap_text(center,437.,Gear.RELEASE[id],21,24,INK,32.)
	var group=Gear.Sets.of(id)
	if group>=0:
		var count=Gear.Sets.active_members(k.level,id).size()
		var desc="合招　%s　·　%d / 3"%[Gear.Sets.NAMES[group],count]
		stamp(center,520.,desc,27,VERMILION if count>=2 else INK,532.)
		stamp(center,557.,Gear.Sets.TIPS[group],23,GRAY,553.)
		for i in 3:
			var other=Gear.Sets.SETS[group][i]
			if other>=Gear.BARE:continue
			var r=Rect2(908.+i*183.,580.,175.,56.)
			var over=keybox(r,"select",other)
			style_box(r,Color(INK,.13 if over else .054),DARK_GOLD if id==other else Color(INK,.131),1)
			badge(r.position+Vector2(29.,28.),other,44.)
			stamp(r.position.x+106.,607.,Gear.SHORT[other]+(" · 已得" if k.level[other] else " · 缺"),21,INK if k.level[other] else GRAY,111.)
	stamp(center,666.,("伤害 %s　·　斩妖 %d　·　绝式 %d 次"%[compact(b.total_damage[id]),b.downed_by[id],b.bursts[id]]) if tier>0 else "点同组法宝可查看它的招式",23,GRAY,552.)
	stamp(472.,638.,"同组两件，领招每七秒合击　·　三件约四秒一次",23,GRAY,704.)
	for i in 5:
		option(Rect2(120+i*142.,668.,132.,61.),"form",Gear.FORM_TITLES[i],b.form==i,i,true,23)
	option(Rect2(905.,691.,261.,69.),"lead","设为领招" if k.highlighted!=id else "已领招",false,-1,tier>0 and k.highlighted!=id,27)
	var can=tier>0 and b.energy+.001>=k.cost and b.ultimate<=.0 and not k.pending
	option(Rect2(1184.,691.,269.,69.),"single","单放 · %d 气"%k.cost,can,-1,can,27)
	var buttons=[["close","继续",true],["statistics","战绩"],["codex","操作说明"]]
	if k.boxes:buttons.append(["box","开匣 ×%d"%k.boxes])
	if b.energy>=99.99 and b.ultimate<=.0 and not k.pending:buttons.append(["burst","万宝齐鸣"])
	row(buttons,764.,207.,68.)

func compact(n:int)->String:
	return ("%.1f 万"%(n/10000.)) if n>99999 else str(n)

func catalogue():
	var q=board("山海妖谱",1374.,788.)
	var idx=g.book_page
	var picked=g.pick_beast
	var left=177.
	text(left,139.,"已见 %d / %d"%[g.library.size(),BOOK.size()],26,VERMILION)
	tabs(Vector2(left,181.),idx,389.,ceili(BOOK.size()/7.))
	for ix in mini(7,BOOK.size()-idx*7):
		var id=BOOK[ix+idx*7]
		var found=id in g.library
		var active=id==picked
		var r=Rect2(left,246.+ix*65.,386.,59.)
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
		var kind=2 if picked in [13,14,15,31,32,33] else 1 if picked in [9,10,11,12,24,25,26,27,30] else 0
		var mid=Vector2(x,360.)
		draw_circle(mid,140.,Color(SLATE,.087))
		for ring in 3:
			draw_arc(mid,143.+ring*5.,-PI*.739+ring*.421,PI*(1.128-ring*.074),95,Color(DARK_GOLD,.51-.124*ring),2.38-ring*.5,true)
		creature(picked,mid,401. if picked>=28 else 339.)
		style_box(Rect2(716.,220.,58.,115.),VERMILION,PALE,1)
		for j in 2:stamp(745.,253.+j*42.,FAMILIES[kind][j],35,SHELL,0.,BRUSH)
		stamp(x,543.,name_of(picked),51,INK,.0,BRUSH)
		stamp(1302.,523.,"斩妖 %d"%g.library[picked],23,GRAY,179.)
		stamp(x,593.,"拆招　·　"+COUNTER[picked],25,VERMILION)
		var clue=OLD_TIPS[picked-28] if picked>=28 else Beasts.BEAST_TIPS[picked]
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
	stamp(x,668.,"合招伤害归入领招法宝",22,GRAY,486.)
	row([["summaryback","返回",true]],724.,249.)

func draw_page():
	if page=="bestiary":catalogue()
	elif page=="statistics":report()
	elif page=="restart":
		board("另起一局",913.,483.)
		stamp(800.,427.,"重新入山会覆盖上一关的存档。",31,INK,777.)
		row([["close","保留存档",true],["fresh","重新入山"]],536.,236.)
	else:super.draw_page()
