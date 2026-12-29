extends SceneTree
## Art proof only. High-life targets and supplied relics isolate the 24 ultimates.
## Pressures and chapter duration are measured in natural full runs instead.
const Composition=preload("res://scripts/ink_view.gd")
const Land=preload("res://scripts/valley.gd")
const Battle=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/loadout.gd")
const Vault=preload("res://scripts/vault.gd")
const DT=1./60.
const HITS=[24,19,28,31,34,26,21,17,29,34,25,31,28,19,37,46,31,24,34,19,23,21,21,33]
var world=Land.new()
var view
var out=ProjectSettings.globalize_path("res://../review/")
var failed=[]
const MARKS=["glaive","shatter","kiln","beat","bolt","stroke","impact","execution","venom","hop","moon","soul","plum","rampart","petal","hourglass","rewind","tai","wine","whisk","sprout","thread","fissure","phase"]
var seen={}
func _initialize():call_deferred("proof")
func arena(id:int,all_relics:bool=false):
	var b=Battle.new(world,23)
	b.mobs.clear()
	b.next_elite=500.
	b.next_wave=500.
	b.next_pack=500.
	b.kit.boss_at=500.
	b.event_seen=true
	b.hp=76.
	b.shield=99.
	b.energy=100.
	b.arc_cd=500.
	for j in range(64 if all_relics else 13):
		var type=b.ELITE if j==0 else b.CROW if j%5==2 else b.FANG
		var at=Vector2(5.37,.168) if j==0 else Vector2.from_angle(j*2.4)*(6.076+j%7)
		var unit=b.create(type,at)
		unit.lock=100.
		unit.hp=36000
		unit.max_hp=unit.hp if id!=25 or j%3 else unit.hp*5
		unit.plated=id==18 and j==0
	if all_relics:
		for i in Gear.BARE:
			for t in 3:b.kit.learn_item(i)
		b.kit.stat.rate=1.7
	else:
		for t in 3:b.kit.learn_item(id)
		b.known=1
		b.reloads[id]=500.
	b.kit.lead(id)
	b.advance_hostiles(DT)
	for i in 11:
		var pt=Vector2(-7.+i*.664,sin(float(i)*.62)*3.583)
		b.vault.line.append(pt)
	b.vault.tracking=true
	b.vault.footsteps=15.
	b.vault.furnace=84.
	if id==38:
		for j in 5:
			b.missiles.append({"p":Vector2(7.48,-5.4+j*2.33),"vec":Vector2(-7.45,.0),"angle":PI,"age":.0,"z":1.,"damage":7})
	if not b.burst(not all_relics):failed.append(id)
	return b

func snapshot(b,low:bool,key:String,sheet:Image,slot:int):
	var before=hash([b.total_damage,b.rng.state,b.vault.casts.size(),b.events.size(),b.hp,b.time])
	for n in 2:
		view.show_frame(b,.0,low)
		await RenderingServer.frame_post_draw
	if before!=hash([b.total_damage,b.rng.state,b.vault.casts.size(),b.events.size(),b.hp,b.time]):failed.append("view mutated "+key)
	var frame=root.get_texture().get_image()
	frame.save_png(out+key+".png")
	frame.convert(Image.FORMAT_RGBA8)
	frame.resize(384,216,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(frame,Rect2i(0,0,384,216),Vector2i(slot%4*384,floori(slot/4.)*216))
func proof():
	DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1280,720)
	view=Composition.new()
	root.add_child(view)
	view.scale=Vector2(.8,.8)
	view.setup(world)
	var samples=[Image.create(1536,1296,false,Image.FORMAT_RGBA8),Image.create(1536,1296,false,Image.FORMAT_RGBA8)]
	for i in range(Vault.HALBERD,Gear.BARE):
		var b=arena(i)
		for f in range(1,115):
			# Force a late death and displacement to cover the conditional smoke
			# and rewind traces without altering their main comparison frames.
			if f==49 and i==Vault.VENOM:
				for q in b.vault.casts:
					if q.id==i and q.target and q.target.alive:
						b.strike(q.target,90000.,.0,b.BARE)
						break
			if f==52 and i==Vault.GLASS:
				for q in b.vault.casts:
					if q.id==i:
						for enemy in q.nearby:enemy.pos+=Vector2(.981,-1.201)
			b.tick(DT)
			for e in b.events:
				if e.name=="craft":seen[e.style]=true
			if f in [10,17,22,28,34,40,49,54,68,76,83,92,108]:
				view.show_frame(b,.0,f%3==0)
				await RenderingServer.frame_post_draw
			if f==HITS[i-18]:
				for low in [false,true]:
					await snapshot(b,low,"vault-%d-%s"%[i,"low" if low else "full"],samples[int(low)],i-18)
		if b.bursts[i]!=1 or b.total_damage[i]==0:failed.append("absent %d"%i)
		print("Photo ",i," ",b.total_damage[i])
	for i in 2:samples[i].save_png(out+"vault-sheet-%d.png"%i)
	var all=arena(28,true)
	var mix=Image.create(1536,432,false,Image.FORMAT_RGBA8)
	for f in range(1,302):
		if f%40==2:all.telegraph(all.mobs[0],all.p,2.271,.897,10,all.SLAM)
		all.tick(DT,Vector2.from_angle(f*.053))
		if f%75==25:
			var slot=floori(f/75.)
			for low in [false,true]:
				await snapshot(all,low,"vault-dense-%d-%s"%[slot,"low" if low else "full"],mix,slot+int(low)*4)
	mix.save_png(out+"vault-dense.png")
	for key in MARKS:
		if key not in seen:failed.append(key)
	print("Seen marks ",seen.keys())
	print("Proof errors ",failed)
	quit(0 if failed.is_empty() else 1)
