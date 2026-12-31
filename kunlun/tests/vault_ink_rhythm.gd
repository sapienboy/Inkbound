extends SceneTree
## Rendering regression. Supplied relics, static targets with high life and
## an artificial pair of hostile warnings isolate the composition. Nothing
## here is a difficulty, frame-rate or player progression sample.
const Battle=preload("res://scripts/combat.gd")
const World=preload("res://scripts/valley.gd")
const Book=preload("res://scripts/vault.gd")
const TweenPose=preload("res://scripts/render_motion.gd")
const DT=1./60.
var world=World.new()
var layers=[]
var paintings=0
var details={}
var inspected={}

class View:
	var motion=TweenPose.new()
	var zoom=32.
	var eye=Vector2.ZERO
	var focus=.0
	var slope=.478
	var root=.878
	var now=.0

class Study extends "res://scripts/vault_marks.gd":
	var visits=0
	var forms={}
	func _ready():
		prepare_strokes()
	func _draw():
		if not b:return
		index_events()
		var lead=b.ultimate_id if b.ultimate>0. else b.kit.highlighted
		vault_layer(lead,simple or b.kit.picked.size()>=8)
		visits+=1
	func after_craft(e,u:float):
		forms[e.style]=true
		super.after_craft(e,u)

func arena(id:int,mixed:bool):
	var battle=Battle.new(world,23)
	battle.mobs.clear()
	battle.next_wave=800.
	battle.next_pack=800.
	battle.next_elite=800.
	battle.arc_cd=800.
	battle.shield=500.
	battle.energy=100.
	battle.event_seen=true
	for j in (40 if mixed else 13):
		var at=Vector2.from_angle(j*2.4)*(5.18+j%6)
		var v=battle.create(battle.ELITE if not j else battle.CROW if j%5==2 else battle.FANG,at)
		v.max_hp=340000
		v.hp=v.max_hp if id!=Book.LOT or j%3 else 24000
		v.lock=100.
		v.plated=id==Book.HALBERD and j==0
	for i in battle.BARE:
		if mixed or i==id:
			for t in 3:battle.kit.learn_item(i)
	battle.kit.lead(id)
	if not mixed:
		battle.known=1
		battle.reloads[id]=500.
	battle.advance_hostiles(DT)
	battle.vault.furnace=84.
	battle.vault.tracking=true
	battle.vault.footsteps=15.
	for j in 10:battle.vault.line.append(Vector2(-7.+j*.664,sin(j*.62)*3.58))
	if id==Book.WHISK:
		for j in 5:
			battle.missiles.append({"p":Vector2(7.48,-5.4+j*2.33),"vec":Vector2(-7.45,.0),"angle":PI,"age":.0,"z":1.,"damage":7})
	assert(battle.burst(not mixed))
	return battle

func digest(b)->int:
	var units=[]
	var path=[]
	for v in b.mobs:units.append([v.id,v.pos,v.hp,v.stun,v.velocity])
	for q in b.vault.casts:path.append([q.id,q.age,q.phase,q.base,q.direction,q.pos,q.end,q.ticks,q.points])
	return hash([b.time,b.p,b.hp,b.energy,b.rng.state,b.kit.roll.state,b.drops.state,b.total_damage,b.chain_index,b.fx_serial,b.events,b.warnings,b.wild_casts,b.missiles,units,path])

func expose(b,v,head:bool=false,urgent:bool=false):
	var before=digest(b)
	var seen=[]
	v.now=b.time
	v.eye=b.p
	v.motion.sample(b,.617)
	for layer in layers:
		seen.append(layer.visits)
		layer.set_frame(v,b,layer==layers[-1])
	await process_frame
	await process_frame
	for i in layers.size():
		var e=layers[i]
		assert(e.visits>seen[i] and e.amount==1. and not e.leading and not e.spare)
		assert(e.ink_room>=0 and e.lead_room>=0 and e.ink_left>=0 and e.ink_sides>=0 and e.ink_ends>=0)
		if e.small:assert(e.ink_curves==0 and not e.ink_room and not e.lead_room and not e.ink_ends)
		if urgent:assert(e.ink_tense and e.ink_curves<=5)
		if head:assert(e.showing_relic==b.ultimate_id,"missing pose "+str([b.ultimate_id,i,e.showing_relic]))
		if e.ink_curves>0:details[b.ultimate_id]=true
		inspected.merge(e.forms)
		paintings+=1
	assert(before==digest(b),"visual pass changed the battle")

func _initialize():call_deferred("run")

func run():
	world.grid.clear()
	for i in 4:
		var e=Study.new()
		e.effect_mode=i if i<3 else 0
		e.precision=3. if i==3 else 4.
		layers.append(e)
		root.add_child(e)
	for id in range(Book.HALBERD,Book.COMPASS+1):
		var v=View.new()
		var game=arena(id,false)
		for frame in range(1,136):
			v.motion.capture(game)
			if id==Book.VENOM and frame==39:
				for q in game.vault.casts:
					if q.id==id and q.target and q.target.alive:
						game.strike(q.target,2000000.,.0,game.BARE)
						break
			if id==Book.GLASS and frame==53:
				for q in game.vault.casts:
					if q.id==id:
						for unit in q.nearby:unit.pos+=Vector2(1.1,-1.74)
			game.tick(DT)
			if frame in [6,14,19,24,31,38,46,56,72,87,91,113,128]:await expose(game,v,frame==6)
		assert(game.total_damage[id]>0)
	assert(details.size()==24)
	for style in ["glaive","shatter","kiln","beat","bolt","stroke","impact","execution","venom","hop","moon","soul","plum","rampart","petal","hourglass","rewind","tai","wine","whisk","sprout","thread","fissure","phase"]:
		assert(inspected.has(style),style)
	# Discard old visual events as a full hit queue does. Even if the
	# initial marker is lost, the current volley still identifies its owner.
	var group=arena(Book.FISH,true)
	var view=View.new()
	var checked={}
	for frame in 900:
		view.motion.capture(group)
		group.tick(DT,Vector2.from_angle(.053*frame))
		if group.ultimate<=.0:break
		# Only this set uses the revolving relief atlas. The constellation
		# suite covers the twelve articulated releases in the same volley.
		if group.ultimate_id<Book.HALBERD or group.ultimate_id>Book.COMPASS or group.ultimate_id in checked:continue
		if 1.64-group.ultimate<.582:continue
		for j in range(group.events.size()-1,-1,-1):
			if group.events[j].name=="ultimate":group.events.remove_at(j)
		group.telegraph(group.mobs.front(),group.p,2.27,.287,10,group.SLAM)
		group._place(group.mobs.front(),59,group.p,2.044,.34,8).committed=true
		await expose(group,view,true,true)
		checked[group.ultimate_id]=true
	assert(checked.size()==24)
	for layer in layers:layer.queue_free()
	await process_frame
	print("PASS inked relics ",details.size()," forms ",inspected.size()," full-volley poses ",checked.size()," canvases ",paintings)
	quit()
