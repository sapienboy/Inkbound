extends "res://tests/resonance.gd"
## Saturated equipment and durable foes for simultaneous reactions.
## This scene intentionally suppresses normal progression and item picks.
func _initialize():
	land.grid.clear()
	var b=scene([])
	b.events.clear()
	b.active.clear()
	b.mobs.clear()
	b.chapter=3
	b.p=Vector2(.611956,-9.037304)
	assert(b.weave.wet(b,b.p))
	b.terrain_cut.under=b.terrain_cut.map.zone_at(b.chapter,b.p)
	b.shield=360.
	b.next_wave=119.
	b.next_pack=119.
	b.clearing=119.
	b.next_elite=119.
	for j in b.kit.BARE:assert(b.kit.learn_item(j))
	for i in 24:
		var at=b.p+Vector2.from_angle(i*2.399)*(3.+(i%5)*1.21)
		var foe=enemy(b,at,b.CROW if i%3==0 else 0)
		foe.hp=2000000
		foe.max_hp=foe.hp
	var peak=0
	var traces=0
	for i in 1620:
		var dir=Vector2.from_angle(PI*.5*floori((i+29)/60.))
		if i%130==17 and b.dash_cd<=.0:b.step(dir)
		if i==206:
			b.energy=100.
			b.burst(true)
		if not b.constellation.deflections:
			for gate in b.constellation.casts:
				if gate.id==48 and gate.age>.073 and gate.phase==0:
					var heading=gate.a+PI
					# One controlled projectile enters a real gate. Deliver it in
					# the ordinary projectile loop, never through a direct callback.
					b.missiles.append({"owner_id":0,"skin":0,"p":gate.center,"vec":Vector2.from_angle(heading)*11.,"z":1.56+b.world.terrain(gate.center),"angle":heading,"age":0.,"damage":10.,"hunt":false})
					break
		b.tick(DT,dir if i>7 else Vector2.ZERO)
		assert(not b.weave.resolving and b.constellation.implement==-1)
		assert(not b.ended and b.kit.gate<0)
		assert(b.weave.routes.stars.size()<=4 and b.weave.routes.pairs.size()<=3)
		peak=maxi(peak,b.weave.pending.size())
		traces=maxi(traces,b.weave.traces.size())
	print("Art casts ",b.counts.slice(42,54))
	print("Uses ",b.weave.uses, " power ",b.weave.damage)
	print("Peak pending ",peak," traces ",traces," t ",b.time," gates ",b.constellation.deflections)
	assert(b.weave.uses.min()>0)
	print("PASS all sixteen under controlled simultaneous combat")
	quit()
