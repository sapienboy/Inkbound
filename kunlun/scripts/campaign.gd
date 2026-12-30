extends RefCounted
## The clock counts active simulation only. Boss fights, hit stops and menus are separate.
## Six distinct chapters, each divided into short formations, with optional field trials.
const CHAPTERS=["听雪关","青篁海","栖霞岭","芙蓉渡","惊雷观","不夜峰"]
const LENGTHS=[225.,238.,246.,253.,261.,267.]
const LORDS=[0,3,1,4,5,2]
const NAMES=["夜啼鸦后","吞月狼王","镇山君","铁钳河伯","九尾明妃","衔烛苍龙"]
const TELLS=["留意交错飞羽","避开连扑","当心山崩","躲开双钳","看清狐影","避开龙息"]
const VITALS=[42500,89000,151000,223000,305000,392000]
const EVENTS=["守灯","追猎","破阵","拾萤","穿门","引雷","护送","斩幡","夺魄","定风","回锋","逐星"]
const HELP=[
 "留在灯火内，累计守满六秒","斩落金印标记的三只妖","踏破三处阵眼，顺序不限",
 "追上五只流萤，靠近便能收取","以瞬步冲过三道青门","将雷引向石印，落雷前闪开",
 "陪灵鹿前行，停步时等它跟上","靠近妖幡，斩掉金印旗手","站在圈内，累计斩妖十二只",
 "交替踏入两道风眼，各两次","闪避将至的红光，触发三次反斩","依次踏过四颗星，认准金光"]
const NEED=[6,3,3,5,3,3,10,3,12,4,3,4]
const LIMITS=[23.,30.,21.,25.,30.,32.,29.,36.,25.,24.,35.,26.]
const TRIALS=[[0,2,1],[3,4,7],[1,9,8],[6,3,11],[5,10,4],[7,8,5]]
# Uncommon packs always leave room for the flying tells of the original species.
const GROUPS=[
 [1,1,3,4,8,18,18,20],[1,3,5,6,16,22,22],[2,3,4,7,1,21,21,23],
 [2,4,5,6,7,17,19,17],[4,7,8,2,6,20,16,19],[2,3,6,7,8,18,21,23]]
const CHIEFS=[[9,10,27,9],[11,24,10,11],[9,25,12,10],[12,26,11,9],[10,24,25,12],[27,26,25,24,12]]
const BEATS=["碎步探路","两面夹击","千翎入阵","百兽奔袭","铁衣破阵","夜伏四野","群妖夺路","风卷残云","众将拦山","万妖过境"]
const ORDERS=[
 [0,1,2,3,0,4,2,5,8,9],[0,3,5,4,2,1,6,3,8,9],[1,4,6,2,7,8,5,3,6,9],
 [0,5,3,1,2,7,4,6,8,9],[2,7,8,5,1,4,6,3,7,9],[4,6,2,7,5,3,1,8,7,9]]
const STRENGTH=[.84,1.009,.943,1.113,.95,.908,1.094,1.032,1.014,1.157]
const BOON_ORDER=[0,2,1,3,4]
const CELL=110.
# The first item arrives after the player has had a few swings. Later
# choices should outlast a short formation and still matter in the last pass.
const FIRST_LOOT=[4.5,21.,43.,70.,100.,133.,168.,205.]
const LOOT_STEP=42.

static func chest_time(index:int)->float:
	if index<FIRST_LOOT.size():return FIRST_LOOT[index]
	return FIRST_LOOT.back()+(1+index-FIRST_LOOT.size())*LOOT_STEP

static func next_drop(seconds:float)->int:
	for i in FIRST_LOOT.size():
		if FIRST_LOOT[i]>seconds:return i
	return FIRST_LOOT.size()+floori((seconds-FIRST_LOOT.back())/LOOT_STEP)

static func aggression(seconds:float)->float:
	# Let two player-directed picks land before the curve steepens. The
	# clock continues through gates and never depends on a player's DPS.
	var t=maxf(.0,seconds)
	return t/405.+.472*(1.-exp(-t/127.))

static func damage_scale(seconds:float)->float:
	return 1.+.029*maxf(.0,seconds)/CELL+.039*aggression(seconds)

static func speed_scale(seconds:float)->float:
	return 1.+minf(1.86,aggression(seconds)*.154+.011*maxf(.0,seconds)/CELL)

static func flow(section:int,local:float)->float:
	# The formation can change at the beat. Its density crossfades across
	# 12 seconds. A new section builds up instead of entering at full pace.
	var u=clampf(local/duration(section)*10.,.0,9.99999)
	var step=floori(u)
	var styles=ORDERS[section%CHAPTERS.size()]
	var now=STRENGTH[styles[step]]
	var before=STRENGTH[styles[maxi(0,step-1)]]
	var after=STRENGTH[styles[mini(9,step+1)]]
	var a=u-step
	var width=60./duration(section)
	var value=lerpf(before,now,smoothstep(-width,width,a)) if a<.5 else lerpf(now,after,smoothstep(1.-width,1.+width,a))
	return lerpf(.63 if section==0 else .71,value,smoothstep(.0,19.,local))

static func spacing(seconds:float,density:float,crowd:int)->float:
	var q=aggression(seconds)
	var pump=lerpf(.844,1.,smoothstep(14.,52.,float(crowd)))
	return maxf(.305,.58-.076*q)*pump/density

static func wave_size(seconds:float)->int:
	var extra=sin(seconds*TAU/22.-PI*.7)
	return roundi(9.+minf(12.,aggression(seconds)*3.24)+1.18*(1.+extra)*smoothstep(15.,53.,seconds))

static func level(seconds:float)->int:
	return 1+floori(seconds/CELL)

static func wave(section:int,part:float)->int:
	var i=clampi(floori(part*10.),0,9)
	return ORDERS[section%CHAPTERS.size()][i]

static func next_event(section:int,step:int)->float:
	if section>=6:return 17. if step==0 else INF
	return LENGTHS[section]*[.139,.432,.742][step] if step>=0 and step<3 else INF

static func duration(section:int)->float:
	return LENGTHS[section] if section<6 else maxf(54.,85.-3.*(section-6))

static func max_health(section:int)->int:
	return VITALS[section] if section<6 else roundi(VITALS[5]*(1.21+.24*(section-6)))

static func drop_ready(index:int,slain:int,seconds:float)->bool:
	# No loot in an empty arena. Drops are attached to actual defeats.
	return (slain>=9 if index==0 else slain>=24) and seconds>=chest_time(index)
