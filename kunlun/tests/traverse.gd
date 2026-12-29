extends SceneTree
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Pilot=preload("res://tests/pilgrim.gd")
const DT=1./60.
var world=Land.new()
func _initialize():
	var opt=OS.get_cmdline_user_args()
	var seed_value=int(opt[0]) if opt else 4
	var style=opt[1] if opt.size()>1 else "route"
	var limit=float(opt[2]) if opt.size()>2 else 2300.
	var b=Battle.new(world,seed_value)
	var nav=Pilot.new(world,style)
	var clock=Time.get_ticks_msec()
	var low=100.
	var high=0
	var next=0
	var freezes=0
	var rhythm=0
	var k=b.kit
	var hp=0
	var full=-1.
	var clear=0
	var best=1000.
	var max_objects=0
	var boss_total=0.
	var wall=0.
	var step=0
	var alive=0
	while b.time<limit and not b.ended and step<ceili((limit+5.)*60.):
		nav.move(b,DT)
		if b.freeze>0.:
			freezes+=ceili(b.freeze*60.)
			b.freeze=0.
		if b.boss!=null:boss_total+=DT
		if b.hp<low:low=b.hp
		if k.picked.size()==k.BARE and full<0.:full=b.time
		high=maxi(high,b.mobs.size())
		max_objects=maxi(max_objects,b.events.size()+b.paths.size()+b.queued.size()+b.runes.size()+b.swords.size())
		if b.time>next or k.gate>=0 or b.ended or b.boss!=null and hp==0:
			print("t %.1f  C%d  hp %.1f  min %.1f  items %d/%d  L%d  K %d  live %d  hits "%[b.time,b.chapter+1,b.hp,low,k.picked.size(),k.taken,k.grade,b.kills,b.active.size()],b.got_hit," boss ",b.boss.hp if b.boss else 0," trials ",b.completed," cpu %.2f"%((Time.get_ticks_msec()-clock)/1000.))
			next=60+floori(b.time/60.)*60
		if b.boss:hp=b.boss.hp
		else:hp=0
		if not b.p.is_finite() or world.block(b.p,.341):
			print("OUTSIDE ",b.p," t ",b.time)
			quit(1)
			return
		step+=1
		alive+=b.active.size()
		if k.gate>=0:
			best=minf(low,best)
			low=100.
			clear+=1
	best=minf(low,best)
	wall=b.time+freezes/60.
	print("END ",seed_value," ",style," won=",b.won," fight=%.2f freeze=%.2f active=%.2f placeholderUI=%.2f minHp=%.1f peak=%d avg=%.1f full=%.1f K=%d decisions=%d+%d pairs=%d perfect=%d trials=%d/%d"%[b.time,freezes/60.,wall,nav.busy,best,high,alive/float(maxi(1,step)),full,b.kills,nav.choices,nav.loot_count,b.pair_casts,b.ripostes,b.optional,b.attempted])
	print("TIMES ",b.segment_times," kings ",b.king_times," visits ",k.visits," seen ",b.first_seen," peak_fx ",max_objects," Q ",b.attacks)
	print("Defense hits ",b.got_hit," dmg ",b.hurt_sum," defended ", b.blocks," breaks ",b.break_by," windows ",b.openings," herbs ",b.foraged," zones ",b.blockade.hurt,"/",b.blockade.triggered)
	print("KIT ",k.picked," lv ",k.level," learned ",k.learned," boons ",k.boons)
	print("DMG ",b.total_damage," activations ",b.counts," ults ",b.bursts)
	quit()
