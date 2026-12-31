extends RefCounted
## The field resolves reactions after ordinary hits. Never change an iterator's
## input list inside a damage callback. No gameplay RNG is used in this class.
const Book=preload("res://scripts/lineage.gd")
const NewPairs=preload("res://scripts/star_weave.gd")
const Guide=preload("res://scripts/resonance_guide.gd")
const Zones=preload("res://scripts/district_layout.gd")
const STINGS=["bind0","bind1","bind2","bind3","bind4","bind5","bind6","bind7",
	"bind8","bind9","bind10","bind11","bind12","bind13","bind14","bind15"]
const LIMIT=48
var uses=[]
var damage=[]
var frozen=0
var silenced=0
var peak=0
var traces=[]
var pending=[]
var ready=[]
var last=-1
var title_time=.0
var electric_until=.0
var frost_at=Vector2.ZERO
var sheet=PackedVector2Array()
var thaw=.0
var next_cold=.0
var resolving=false
var notices=0
var routes=NewPairs.new()

func _init():
	uses.resize(Book.COUNT)
	uses.fill(0)
	damage.resize(Book.COUNT)
	damage.fill(0)
	ready.resize(Book.COUNT)
	ready.fill(.0)

func reset_field():
	routes.clear()
	pending.clear()
	traces.clear()
	ready.fill(0.)
	last=-1
	title_time=.0
	electric_until=.0
	sheet.clear()
	thaw=.0
	next_cold=.0
	resolving=false

func guidance(b,i:int)->String:
	return Guide.line(self,b,i)

func snapshot():
	return {"counts":uses.duplicate(),"power":damage.duplicate(),"frozen":frozen,"silenced":silenced}

func restore(data)->bool:
	if data==null:return true
	if not data is Dictionary:return false
	for k in ["counts","power"]:
		if not data.get(k) is Array or data[k].size()!=Book.COUNT:return false
		for v in data[k]:
			if not v is int or v<0 or v>99999999999:return false
	for name_ in ["frozen","silenced"]:
		var count=data.get(name_,0)
		if not count is int or count<0 or count>99999999999:return false
	frozen=data.get("frozen",0)
	silenced=data.get("silenced",0)
	uses=data.counts.duplicate()
	damage=data.power.duplicate()
	return true

func eligible(b,i:int)->bool:
	return not resolving and (b.kit.bonds & (1<<i))!=0 and b.time>=ready[i] and not b.ended and b.kit.gate<0

func cue(b,i:int):
	ready[i]=b.time+Book.GAPS[i]
	uses[i]+=1
	if title_time<=.31 or uses[i]==1:
		last=i
		title_time=1.31
		notices+=1
	if not b.sounds.has(STINGS[i]):b.sounds.append(STINGS[i])
	if i in [Book.SHATTER,Book.CONDUIT,Book.MIASMA]:b.pause_hit(.215,.019)

func trace(i:int,p:Vector2,q:Vector2,width:float,life:float,step:int=0):
	if traces.size()>=LIMIT:traces.pop_front()
	traces.append({"kind":i,"p":p,"q":q,"r":width,"age":.0,"life":life,"step":step})
	peak=maxi(peak,traces.size())

func add(b,i:int,credit:int,p:Vector2,angle:float=.0):
	cue(b,i)
	var item={"kind":i,"id":credit,"p":p,"a":angle,"step":0,"due":b.time}
	pending.append(item)
	return item

func drop_star(b,point:Vector2):
	if resolving or b.ended or b.kit.gate>=0:return
	routes.mark(b,42,point)

func intercept(b,id:int,point:Vector2):
	# A shutter can close during the missile loop. Never damage its
	# owner or change that list until the end-of-step reaction pass.
	if id!=48 or not eligible(b,Book.SALVO):return
	var heading=(point-b.p).angle() if point.distance_squared_to(b.p)>.01 else b.travel
	var q=add(b,Book.SALVO,id,point,heading)
	q.seen=[]

func wind(b,q):
	if q.has("ablaze") or not eligible(b,Book.WIND):return
	for f in b.fire:
		if f.credit!=4 or f.life-f.age<=.12 or q.p.distance_squared_to(f.p)>pow(f.r+.53,2.):continue
		if not clear_path(b,q.p,f.p):continue
		# Only the original gourd fire can be gathered. A wheel cannot
		# feed another wheel with its own embers.
		f.life=maxf(f.age+.03,f.life-.81)
		q.ablaze=true
		add(b,Book.WIND,11,q.p,q.a)
		pending.back().vortex=q
		pending.back().targets=[]
		return

func landed(b,v,id:int,angle:float):
	if resolving or b.ended or b.kit.gate>=0:return
	match id:
		1:
			if b.kit.bonds&(1<<Book.CONDUIT):electric_until=b.time+3.
			if v.ice_until>b.time and eligible(b,Book.SHATTER):
				v.ice_until=.0
				add(b,Book.SHATTER,1,v.pos,angle)
		4,26,27:
			if id==26 and b.kit.bonds&((1<<Book.MIASMA)|(1<<Book.VENOM)):
				v.venom_until=b.time+NewPairs.VENOM_AGE
			if (b.kit.bonds&(1<<Book.MIASMA))==0:return
			if id!=26:v.heat_until=b.time+.96
			if v.venom_until>b.time and v.heat_until>b.time and eligible(b,Book.MIASMA):
				v.venom_until=.0
				add(b,Book.MIASMA,26,v.pos,angle)
				pending.back().seen=[v.id]
		8,18,39:
			if b.kit.bonds&((1<<Book.SPLIT)|(1<<Book.FORGE)):
				v.cracked_until=b.time+NewPairs.CRACK_AGE
		6,22:
			if v.cracked_until>b.time and eligible(b,Book.SPLIT):
				v.cracked_until=.0
				add(b,Book.SPLIT,id,v.pos,angle)
		31:
			guard_echo(b,v.pos,31)
		10,14,21,43,44,45,46,47,49,50,51,52,53:
			if b.kit.bonds>>Book.STAR:routes.contact(self,b,v,id,angle)

func sword(b,at:Vector2,angle:float):
	if electric_until>b.time and eligible(b,Book.CONDUIT):
		electric_until=.0
		add(b,Book.CONDUIT,0,at,angle)

func flower(b):
	if eligible(b,Book.PETALS):add(b,Book.PETALS,32,b.p,b.travel)

func guard_echo(b,at:Vector2,id:int):
	if eligible(b,Book.CHIME):add(b,Book.CHIME,id,at)

func wet(b,p:Vector2)->bool:
	return b.terrain_cut.map.zone_at(b.chapter,p) in [Zones.SHALLOW,Zones.RIVER]

func clear_path(b,a:Vector2,z:Vector2)->bool:
	return b.world.cast(a,z,.062,b.world.terrain(a)+.99)>=.999

func ice_field(b):
	# Follow connected wet cells and stop before bridge piers or a bank.
	# Both the rendered polygon and the collision query use these vertices.
	frost_at=b.p
	sheet.clear()
	var useful=0
	for j in 22:
		var dir=Vector2.from_angle(TAU*j/22.)
		var edge=frost_at
		for k in range(1,12):
			var pos=frost_at+dir*(.308*k)
			if not wet(b,pos):break
			edge=pos
		var stop=b.world.cast(frost_at,edge,.075,.0)
		edge=frost_at.lerp(edge,stop)
		if edge.distance_squared_to(frost_at)>1.:useful+=1
		sheet.append(edge)
	if useful<4:
		sheet.clear()
		ready[Book.FROST]=b.time+.31
		return
	cue(b,Book.FROST)
	thaw=b.time+3.72
	next_cold=b.time
	trace(Book.FROST,b.p,b.p,3.16,.497)

func freeze_water(b):
	if not sheet.is_empty() and b.time>=thaw:sheet.clear()
	if b.terrain_cut.under in [Zones.SHALLOW,Zones.RIVER] and eligible(b,Book.FROST) and wet(b,b.p):
		ice_field(b)
	if sheet.is_empty() or b.time<next_cold:return
	next_cold=b.time+.195
	for v in b.active:
		if not v.alive or v.ward>0. or v.kind in [b.KING,b.CROW] or v.leap>0.:continue
		if v.pos.distance_squared_to(frost_at)>11.81:continue
		if not Geometry2D.is_point_in_polygon(v.pos,sheet) or not wet(b,v.pos):continue
		if v.ice_until<=b.time:
			frozen+=1
			trace(Book.FROST,v.pos,v.pos,.88,.255,1)
		b.frost(v,.92)

func closest(b,from:Vector2,reach:float,seen:Array):
	var best
	var best_d=reach*reach
	for v in b.active:
		if not v.alive or v.ward>0. or v.id in seen:continue
		var d=v.pos.distance_squared_to(from)
		if d>best_d or d<.24 or not clear_path(b,from,v.pos):continue
		best=v
		best_d=d
	return best

func pulse(b,q,at:Vector2,r:float,power:float):
	trace(q.kind,at,at,r,.417,q.step)
	for v in b.active:
		if not v.alive or v.ward>0.:continue
		if v.pos.distance_squared_to(at)>pow(r+v.radius*.51,2.) or not clear_path(b,at,v.pos):continue
		b.strike(v,power,b.radial_angle(at,v.pos,q.a),q.id,true,1.41)

func cut(b,q,at:Vector2,to:Vector2,width:float,power:float,seen:Array,life:float=.291):
	var end=b.stop_at(at,to)
	if end.distance_squared_to(at)<.04:return
	trace(q.kind,at,end,width,life,q.step)
	b.sweep_segment(at,end,width,power,q.id,true,.771,seen)

func throw_ember(b,q,origin:Vector2,force:float):
	# Throw two distinct embers from the moving vortex. A fan crossing the
	# empty centre of the screen can still throw fire back into the crowd.
	var v=closest(b,origin,7.68,q.targets)
	var dest=origin
	if v:
		q.targets.append(v.id)
		dest=b.stop_at(origin,v.pos)
		if origin.distance_squared_to(dest)>.05:
			trace(Book.WIND,origin,dest,.75,.306,q.step)
			b.sweep_segment(origin,dest,.75,31.*force,11,true,.92,[])
			if b.ended or b.kit.gate>=0:return
	pulse(b,q,dest,2.46,37.*force)
	b.ignite(dest,1.96,1.62,1.17,11)

func resolve(b,q):
	var force=1.+.151*b.kit.mastery
	if q.kind>=Book.STAR:
		routes.resolve(self,b,q,force)
		return
	var at:Vector2=q.p
	var seen=[]
	match q.kind:
		Book.WIND:
			var pos:Vector2=q.vortex.p
			if q.step==0:
				pulse(b,q,pos,2.42,32.*force)
				traces.back().vortex=q.vortex
				traces.back().life=.792
			else:throw_ember(b,q,pos,force)
			if q.step<2:
				q.step+=1
				q.due=b.time+.248
				pending.append(q)
		Book.SHATTER,Book.SPLIT:
			var lightning=q.kind==Book.SHATTER
			var n=6 if lightning else 3
			for j in n:
				var a=q.a+(j*TAU/n if lightning else (j-1)*.527)
				q.step=j
				cut(b,q,at,at+Vector2.from_angle(a)*(4.61 if lightning else 6.28),.79 if lightning else .67,(46. if lightning else 59.)*force,seen)
		Book.CONDUIT:
			var picked=[]
			for j in 3:
				var v=closest(b,at,7.78,picked)
				if not v:break
				q.step=j
				picked.append(v.id)
				var to:Vector2=v.pos
				cut(b,q,at,to+at.direction_to(to)*1.16,.89,52.*force,seen,.273+.035*j)
				at=to
			if not picked:pulse(b,q,q.p,1.74,42.*force)
		Book.MIASMA:
			var next=closest(b,at,6.55,q.seen) if q.step<2 else null
			pulse(b,q,at,3.04-.3*q.step,(46.-7.*q.step)*force)
			if next:
				q.seen.append(next.id)
				trace(q.kind,at,next.pos,.32,.19,q.step)
				q.p=next.pos
				q.step+=1
				q.due=b.time+.147
				pending.append(q)
		Book.PETALS:
			for j in 3:
				var v=closest(b,at,12.24,seen)
				if not v:break
				q.step=j
				var to:Vector2=v.pos
				var start=at+Vector2.from_angle(q.a+TAU*j/3.)*.31
				cut(b,q,start,to+start.direction_to(to)*.65,.493,67.*force,seen,.365)
		Book.CHIME:
			pulse(b,q,at,4.26,34.*force)
			for i in range(b.missiles.size()-1,-1,-1):
				var m=b.missiles[i]
				if m.p.distance_squared_to(at)<=18.15 and clear_path(b,at,m.p):
					trace(q.kind,m.p,m.p,.59,.193,1)
					silenced+=1
					b.missiles.remove_at(i)

func tick(b,dt:float):
	title_time=maxf(.0,title_time-dt)
	for j in range(traces.size()-1,-1,-1):
		var e=traces[j]
		e.age+=dt
		if e.age>=e.life:traces.remove_at(j)
		elif e.has("vortex"):e.p=e.vortex.p;e.q=e.p
	if b.ended or b.kit.gate>=0:
		pending.clear()
		return
	if b.kit.bonds&(1<<Book.FROST):freeze_water(b)
	if b.kit.bonds&(1<<Book.STAR):routes.walk(self,b)
	if not pending:return
	resolving=true
	var source=b.ink_source
	b.ink_source=-1
	for j in range(pending.size()-1,-1,-1):
		var q=pending[j]
		if q.due>b.time:continue
		pending.remove_at(j)
		var before=b.total_damage[q.id]
		resolve(b,q)
		damage[q.kind]+=b.total_damage[q.id]-before
		if b.ended or b.kit.gate>=0:
			pending.clear()
			break
	b.ink_source=source
	resolving=false
