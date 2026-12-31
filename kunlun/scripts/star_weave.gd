extends RefCounted
## The second leaf of the book is attached to the same field as the first.
## Pending attacks retain positions, never an enemy, a projectile or a level.
## All damage is dispatched from Resonance.tick, after the triggering hit.
const Book=preload("res://scripts/lineage.gd")
const STAR_AGE=5.
const STAR_NEAR=2.08
const WINDOW=3.
const FLARE_LIMIT=4
const VENOM_AGE=1.8
const EAGLE_DIVE=.137
const CRACK_AGE=2.18
var stars=[]
var pairs={}
var stepping=false
var step_time=-1.
var last_pos=Vector2.ZERO

func clear():
	stars.clear()
	pairs.clear()
	stepping=false
	step_time=-1.
	last_pos=Vector2.ZERO

# Ink traces on the floor are independent from ammunition on the lamp.
# Do not remove a lamp charge or turn the player's ordinary dash for them.
func mark(b,id:int,point:Vector2):
	if (b.kit.bonds&(1<<Book.STAR))==0 or not b.kit.level[id]:return
	for j in range(stars.size()-1,-1,-1):
		if stars[j].p.distance_squared_to(point)>=.94:continue
		# A second needle in the same footprint must not invalidate a
		# visible mark just as the player dashes across it.
		if (b.dash>.0 or stepping) and stars[j].born<=b.last_step and b.time-stars[j].born<STAR_AGE:return
		stars.remove_at(j)
	if stars.size()>=FLARE_LIMIT:stars.pop_front()
	stars.append({"p":point,"id":id,"born":b.time})

func walk(w,b):
	if not stars and not stepping:return
	for j in range(stars.size()-1,-1,-1):
		if b.time-stars[j].born>=STAR_AGE:stars.remove_at(j)
	if b.dash>.0 and (not stepping or b.last_step!=step_time):
		stepping=true
		step_time=b.last_step
		last_pos=b.evade_from
	if not stepping:return
	stepping=b.dash>.0
	var from=last_pos
	last_pos=b.p
	if from.distance_squared_to(b.p)<.001 or not stars or not w.eligible(b,Book.STAR):return
	# Sample the section actually travelled, including the final short
	# section on touching a wall. A later needle cannot mark a past step.
	for j in range(stars.size()-1,-1,-1):
		var star=stars[j]
		if star.born>step_time:continue
		var here=Geometry2D.get_closest_point_to_segment(star.p,from,b.p)
		if here.distance_squared_to(star.p)>STAR_NEAR*STAR_NEAR or not w.clear_path(b,here,star.p):continue
		stars.remove_at(j)
		w.add(b,Book.STAR,star.id,star.p,b.dash_angle)
		return

# The board and drum accept either order. The eagle waits for a paper
# crane, even if the player found the eagle first. Hits on opposite sides
# of a wall cannot complete a phrase through it.
func pair(w,b,kind:int,id:int,at:Vector2,angle:float):
	if (b.kit.bonds&(1<<kind))==0:return
	var prior=pairs.get(kind)
	var eagle=kind==Book.EAGLE
	var second=not eagle or id==45
	if second and prior and prior.id!=id and prior.until>b.time and w.eligible(b,kind):
		if w.clear_path(b,prior.p,at):
			var credit=44 if kind==Book.BOARD else 45 if eagle else 46
			var center=prior.p if kind==Book.HOWL and id==21 else at
			var q=w.add(b,kind,credit,center,angle)
			q.start=at if kind==Book.HOWL and id==21 else prior.p
			pairs.erase(kind)
			return
	if eagle and id!=10:return
	if prior:
		prior.id=id
		prior.p=at
		prior.until=b.time+WINDOW
	else:pairs[kind]={"id":id,"p":at,"until":b.time+WINDOW}

func contact(w,b,v,id:int,angle:float):
	match id:
		43:mark(b,id,v.pos)
		14,44:pair(w,b,Book.BOARD,id,v.pos,angle)
		10,45:pair(w,b,Book.EAGLE,id,v.pos,angle)
		21,46:pair(w,b,Book.HOWL,id,v.pos,angle)
		47:
			if v.venom_until<=b.time or not w.eligible(b,Book.VENOM):return
			# No unpoisoned neighbour means no use, no sound and no cost.
			if clean(w,b,v.pos):
				w.add(b,Book.VENOM,id,v.pos,angle)
		49,50:
			if v.ice_until>b.time and w.eligible(b,Book.SLEET):
				# The spring rises straight through its primary target.
				# Its radial knockback can have zero direction, so derive
				# the transverse ice from the player-to-contact line.
				var heading=(v.pos-b.p).angle() if id==49 and b.p!=v.pos else angle
				w.add(b,Book.SLEET,id,v.pos,heading)
		51,52,53:
			# A crack is spent by the first arrow or heavy follow-up.
			if v.cracked_until>b.time and w.eligible(b,Book.FORGE):
				v.cracked_until=.0
				w.add(b,Book.FORGE,id,v.pos,angle)

func clean(w,b,origin:Vector2):
	var best
	var best_d=7.46*7.46
	for v in b.active:
		if not v.alive or v.ward>.0 or v.venom_until>b.time:continue
		var d=v.pos.distance_squared_to(origin)
		if d>best_d or not w.clear_path(b,origin,v.pos):continue
		best=v
		best_d=d
	return best

func later(w,b,q,delay:float):
	if b.ended or b.kit.gate>=0:return
	q.step+=1
	q.due=b.time+delay
	w.pending.append(q)

func across(w,b,q,point:Vector2,axis:Vector2,r:float,width:float,power:float):
	var start=b.stop_at(point,point-axis*r)
	var end=b.stop_at(point,point+axis*r)
	w.cut(b,q,start,end,width,power,[],.368)

func return_blade(w,b,q,force:float):
	var axis=Vector2.from_angle(q.a)
	if q.step==0:
		var from=b.stop_at(q.p,q.p+axis*2.94)
		w.cut(b,q,from,q.p-axis*6.18,1.06,67.*force,[],.354)
		later(w,b,q,.128)
	else:
		var target=w.closest(b,q.p,7.3,[])
		if target:
			var dir=q.p.direction_to(target.pos)
			w.cut(b,q,q.p,target.pos+dir*.96,.689,49.*force,[],.306)

func constellation(w,b,q,force:float):
	var span:Vector2=q.p-q.start
	var axis=span.normalized() if span.length_squared()>.0625 else Vector2.from_angle(q.a)
	var center:Vector2=q.start.lerp(q.p,.5)
	if q.step==0:
		# Intersecting the same target is a cross. Separated targets
		# define the exact first line and the midpoint of the second.
		if span.length_squared()<8.41:
			across(w,b,q,center,axis,4.18,.779,53.*force)
		else:
			w.cut(b,q,q.start,q.p,.779,53.*force,[],.432)
		later(w,b,q,.225)
	else:across(w,b,q,center,axis.orthogonal(),5.1,.962,76.*force)

func swoop(w,b,q,force:float):
	var r=3.31
	if q.step==0:
		w.trace(q.kind,q.start,q.p,r,.232)
		later(w,b,q,EAGLE_DIVE)
		return
	w.trace(q.kind,q.p,q.p,r,.327,1)
	for v in b.active:
		if not v.alive or v.ward>0.:continue
		if q.p.distance_squared_to(v.pos)>r*r or not w.clear_path(b,q.p,v.pos):continue
		var flying=v.kind==b.CROW or v.leap>.0
		b.strike(v,(136. if flying else 68.)*force,b.radial_angle(q.p,v.pos,q.a),q.id,true,1.42)
		if b.ended or b.kit.gate>=0:return
		if flying and v.alive:b.vault.interrupt(b,v,.39)

func roar(w,b,q,force:float):
	var r=4.87
	w.trace(q.kind,q.p,q.start,r,.541)
	for v in b.active:
		if not v.alive or v.ward>0.:continue
		var offset:Vector2=v.pos-q.p
		if offset.length_squared()>r*r or not w.clear_path(b,q.p,v.pos):continue
		var axis=offset.normalized() if offset.length_squared()>.001 else Vector2.from_angle(q.a)
		b.strike(v,51.*force,axis.angle(),q.id,true,.686)
		if b.ended or b.kit.gate>=0:return
		if v.alive and b.vault.interrupt(b,v,.33):
			v.velocity=(v.velocity+axis*17.83).limit_length(24.)

func sting(w,b,q,force:float):
	for j in 3:
		var v=clean(w,b,q.p)
		if not v:return
		var before=v.hp
		var angle=b.radial_angle(q.p,v.pos,q.a)
		w.trace(q.kind,q.p,v.pos,.516,.381,j)
		b.strike(v,57.*force,angle,q.id,true,.671)
		if b.ended or b.kit.gate>=0 or v.hp>=before:return
		# A new hit from another art may ignite this venom. The act
		# of spreading it cannot recursively start another reaction.
		v.venom_until=b.time+VENOM_AGE

func salvo(w,b,q,force:float):
	var target=w.closest(b,q.p,13.23,q.seen)
	if not target and q.seen:target=w.closest(b,q.p,13.23,[])
	var axis=Vector2.from_angle(q.a+[.0,.33,-.33][q.step])
	if target:
		q.seen.append(target.id)
		axis=q.p.direction_to(target.pos)
	w.cut(b,q,q.p,q.p+axis*13.93,.614,53.*force,[],.247)
	if q.step<2:later(w,b,q,.122)

func wave(w,b,q,force:float):
	# Ice starts at the real point of contact. Both banks stop at the
	# nearest obstacle. A flyer is never frozen by the resulting ice.
	var axis=Vector2.from_angle(q.a).orthogonal()
	var start=b.stop_at(q.p,q.p-axis*6.36)
	var end=b.stop_at(q.p,q.p+axis*6.36)
	var r=1.242
	w.trace(q.kind,start,end,r,.609)
	for v in b.active:
		if not v.alive or v.ward>.0 or v.kind==b.CROW or v.leap>.0:continue
		var near=Geometry2D.get_closest_point_to_segment(v.pos,start,end)
		if v.pos.distance_squared_to(near)>r*r or not w.clear_path(b,near,v.pos):continue
		b.strike(v,47.*force,b.radial_angle(q.p,v.pos,q.a),q.id,true,.431)
		if b.ended or b.kit.gate>=0:return
		if v.alive and v.kind!=b.KING:
			b.frost(v,1.57)
			b.vault.interrupt(b,v,.288)

func hammer(w,b,q,force:float):
	if q.step==0:
		w.trace(q.kind,q.p,q.p,1.87,.34)
		later(w,b,q,.284)
		return
	# Choose on the downswing, so a foe slain during the wind-up
	# cannot attract a hit. Wounded foes precede unhurt ones.
	var at:Vector2=q.p
	var score=INF
	for v in b.active:
		if not v.alive or v.ward>.0:continue
		var d=v.pos.distance_squared_to(q.p)
		if d>34.:continue
		var cost=100.*float(v.hp)/v.max_hp+.012*d
		if cost<score and w.clear_path(b,q.p,v.pos):
			at=v.pos
			score=cost
	var r=2.861
	w.trace(q.kind,q.p,at,r,.438,1)
	for v in b.active:
		if not v.alive or v.ward>.0 or v.pos.distance_squared_to(at)>r*r or not w.clear_path(b,at,v.pos):continue
		b.strike(v,(158. if v.hp*3<v.max_hp else 79.)*force,b.radial_angle(at,v.pos,q.a),q.id,true,1.573)
		if b.ended or b.kit.gate>=0:return

func resolve(w,b,q,force:float):
	match q.kind:
		Book.STAR:return_blade(w,b,q,force)
		Book.BOARD:constellation(w,b,q,force)
		Book.EAGLE:swoop(w,b,q,force)
		Book.HOWL:roar(w,b,q,force)
		Book.VENOM:sting(w,b,q,force)
		Book.SALVO:salvo(w,b,q,force)
		Book.SLEET:wave(w,b,q,force)
		Book.FORGE:hammer(w,b,q,force)
