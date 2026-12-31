extends "res://scripts/vault_fx.gd"
## Resolved attacks. The direction and pierced end belong to the actual contact.
## Busy fights use a separate decorative budget for the active lead. An uncollected
## flower stays identifiable until the simulation itself retires it.
var lead_casts=[]
var lead_marks=[]
var lead_hits=[]
var showing_relic=-1

# The common combat event list can shed an old "ultimate" during a very
# dense ricochet. The authoritative volley clock still tells us exactly
# which cast is active. Never invent a target, impact or end-of-cast hit.
func current_release(id:int):
	if id<Relic.HALBERD or id>Relic.COMPASS:return null
	for i in range(cast_events.size()-1,-1,-1):
		if cast_events[i].id==id:return cast_events[i]
	if b.ultimate<=0. or b.ultimate_id!=id:return null
	var n=b.volley.size()
	var elapsed=b.time-b.last_cast_time
	if b.chain_index:
		var speed=clampf(1.17+.22*n,1.,5.26)
		elapsed=(1.64-b.ultimate)/speed
	return {"id":id,"p":b.origin,"age":maxf(.0,elapsed),"life":.482 if n>=3 else 1.674,"a":b.primary_angle}

func vault_layer(lead:int,busy:bool):
	forged.clear()
	lead_casts.clear()
	lead_marks.clear()
	lead_hits.clear()
	showing_relic=-1
	if b.vault.casts.is_empty() and b.kit.picked.size()<=0:return
	begin_tracks()
	crowded=busy or dense or ink_tense
	actor_chest=project(b.p,1.43+sin(b.ultimate/1.64*PI)*.472)
	actor_foot=project(b.p)
	var count_other=0
	var seen_casts=0
	var twins=0
	var seen_hits=0
	var pairs=0
	var trails=0
	var max_spells=2 if simple or ink_tense else (4 if small else 8 if lavish else 4 if packed_scene else 6) if crowded else 18
	var max_marks=3 if simple or ink_tense else (5 if small else 10 if lavish else 5 if packed_scene else 8) if crowded else 32
	var max_lead_marks=7 if simple or ink_tense else 13 if crowded and not lavish else 24
	var full=b.ultimate>.0
	amount=1.
	ink_room=0 if small else 1 if ink_tense or simple else 3 if crowded else 13
	lead_room=0 if small else 6 if ink_tense or simple else 15 if crowded else 27
	leading=false
	# Collect the principal cast separately. A support mark can never draw
	# across the active relic. A collectible and a shield keep their silhouettes.
	for j in range(b.vault.casts.size()-1,-1,-1):
		var q:Relic.Cast=b.vault.casts[j]
		if q.age<.0 or q.life<=.0:continue
		var focus=q.id==lead and (q.big or not full)
		var pickup=q.id==Relic.BASKET and q.phase>0
		var defend=q.id==Relic.SHIELD
		var space=crowded and not focus and not pickup and not defend
		if space and count_other>=max_spells:continue
		if not visible_point(project(q.pos),107. if space else 212.):continue
		if focus:
			lead_casts.append(q)
			continue
		if space:
			var bit=1<<(q.id-Relic.HALBERD)
			if seen_casts&bit:
				if small or ink_short or twins&bit or packed_scene and count_other>=3:continue
				twins|=bit
			seen_casts|=bit
			count_other+=1
		spare=small or crowded
		amount=.927 if pickup else .671 if not crowded else .526 if defend else .428 if q.big else .317
		if not pickup and not defend:
			amount*=secondary*(.62 if ink_tense else .873 if full else 1.)
		if crowded and not pickup:amount*=lerpf(.286,1.,clear_actor(project(q.pos,.944),7.))
		if small:amount*=.865
		if amount>.049:live_craft(q)
	for e in mark_events:
		if e.name=="hit":
			if e.id==lead and lead>=Relic.HALBERD and lead<=Relic.COMPASS and (e.big or not full):
				lead_hits.append(e)
			continue
		if e.name!="craft":continue
		var focus=e.id==lead and (e.big or not full)
		if not focus and trails>=max_marks:continue
		if not visible_point(project(e.p),241.) and not visible_point(project(e.q),241.):continue
		if focus:
			if lead_marks.size()<max_lead_marks:lead_marks.append(e)
			continue
		spare=small or crowded
		amount=secondary*(.724 if not crowded else .318 if e.big else .24)
		if crowded:
			amount*=1.-smoothstep(.217,.833,e.age/e.life)
			if ink_tense:amount*=.611
			if amount<.062:continue
			if e.id!=Relic.BRUSH:
				var bit=1<<(e.id-Relic.HALBERD)
				if seen_hits&bit:
					if small or ink_short or pairs&bit or packed_scene and trails>=3:continue
					pairs|=bit
				seen_hits|=bit
		trails+=1
		if small:amount*=.86
		after_craft(e,clampf((e.age-lag)/e.life,.0,1.))
	# A solitary cast has room for the heel, gilding and droplets. Under
	# pressure retain the leading pose, cutting edge and timing, then fade.
	leading=true
	spare=small or simple
	var lift=.843 if ink_tense else .967
	var key=current_release(lead)
	if key:
		amount=lift
		rising(key,lead)
		if forged.has(lead):showing_relic=lead
	var focal=.795 if ink_tense else .923 if simple else .987
	for q in lead_casts:
		if q.id==Relic.BRUSH:continue
		amount=focal
		if small:amount*=.878
		if ink_tense and q.id!=Relic.BASKET:amount*=lerpf(.421,1.,clear_actor(project(q.pos,.94),4.))
		live_craft(q)
	# Keep the previous beat as an afterimage. It must not spend the
	# entire stroke budget on the frame a fresh swing shares the screen.
	for i in range(lead_marks.size()-1,-1,-1):
		var e=lead_marks[i]
		var u=clampf((e.age-lag)/e.life,.0,1.)
		spare=small or simple or ink_tense and i>2 or crowded and i>7 and not lavish
		amount=focal*(.736 if small else 1.)*(.711 if i>4 and e.style!="stroke" else 1.)
		if i and e.age>lead_marks[0].age+.064 and e.style in ["glaive","beat","whisk","tai","phase","wine"]:
			spare=true
			amount*=.492
		if ink_tense:amount*=lerpf(.513,1.,clear_actor(project(e.p,.847),3.))
		after_craft(e,u)
	# The nib sits on top of the writing, including when the second
	# pass goes back along a still-wet path.
	if lead==Relic.BRUSH:
		spare=small or simple
		amount=focal*(.862 if small else 1.)
		for q in lead_casts:live_craft(q)
	var impacts=0
	var limit=0 if small or simple else 1 if ink_tense else 2 if crowded else 4
	for e in lead_hits:
		if impacts>=limit:break
		spare=false
		amount=focal if e.big else .765
		if hit_ink(e):impacts+=1
	amount=1.
	spare=false
	leading=false

func hit_ink(e)->bool:
	var at=project(e.p,e.z)
	var gain=clear_actor(at,4.)
	if gain<.21 or e.age>.166 or not visible_point(at,32.):return false
	var u=smoothstep(.032,.166,e.age)
	var hold=1.-u
	var axis=raised(Vector2.from_angle(e.a))
	var size=18. if e.big else 12.
	var tint=SPARKS[e.id]
	# Settle on the contact for one beat, with shorter coloured splinters
	# staggered behind the first cut. No screen shake or full-screen flash.
	if e.big and not ink_short:
		divided_ink(at,axis,size*1.693,tint[0],tint[2],u,gain,31+e.id)
	var tip=at+axis*(2.+u*size*.649)
	var side=axis.orthogonal()
	var rise=size*(.436+u*.714)
	if e.id in [Relic.HALBERD,Relic.BALLISTA,Relic.LUNES,Relic.SHIELD,Relic.WINE,Relic.RIDGE]:
		dab(MaterialMark.METAL,tip,Vector2.ONE*(37.+17.*u),u,.967*hold*gain,axis.angle())
		splinter(tip-side*rise,tip+side*rise,2.42*hold,fade(tint[0],gain*.962*hold),.5)
		splinter(tip-side*rise,tip+side*rise,1.14*hold,fade(WHITE,gain*hold),.5)
	elif e.id in [Relic.DRUM,Relic.DEER,Relic.BOOTS,Relic.WHISK]:
		var row=MaterialMark.FROST if e.id==Relic.DEER else MaterialMark.DUST if e.id==Relic.DRUM else MaterialMark.STEAM
		dab(row,at+axis*rise*.43,Vector2(44.,37.),u,.88*hold*gain)
	elif e.id==Relic.SPIKE:
		dab(MaterialMark.FROST,at,Vector2.ONE*41.,u,.76*hold*gain)
	elif e.id==Relic.FISH:
		# The tai mark distinguishes hot, cold, and steam.
		return false
	else:
		var row=MaterialMark.SOUL if e.id==Relic.FOX else MaterialMark.SPARK if e.id==Relic.COMPASS else BREATH[e.id-18]
		dab(row,tip,Vector2.ONE*(31.+13.*u),u,.727*hold*gain,axis.angle() if e.id==Relic.BRUSH else .0)
	return true

func debris(at:Vector2,r:float,n:int,ink:Array,k:float,u:float,angle:float):
	for i in (mini(4,n) if spare else n):
		var yaw=angle+i*2.397
		var axis=Vector2(cos(yaw),d*sin(yaw))
		var span=r*(.486+.571*randj(i))*(1.-k*k)
		var pt=at+axis*span-Vector2(0.,sin(u*PI)*randj(i+.171)*r*.643)
		var back=pt-axis*(4.+17.*randj(i+12.)*k)
		splinter(back,pt,1.442+randj(i+6.)*3.4,fade(ink[0],k*.876))
		splinter(back+Vector2(0.,1.),pt,1.693,fade(ink[2],k*.969))

func fissure(from:Vector2,to:Vector2,r:float,k:float,u:float,mode:int):
	# A fissure opens along the directed ground segment, never beyond its
	# endpoint. One small offset fault replaces the old crossed spearheads.
	var axis=from.direction_to(to)
	var len=from.distance_to(to)
	var grain=randj(mode+13)
	var side=axis.orthogonal()*Vector2(1.,d)
	var shear=(-1. if mode%2 else 1.)*minf(r*.136,len*.168)
	var erode=1.-smoothstep(.409,.979,u)
	var heat=1.-smoothstep(.087,.741,u)
	var gain=k*(.683 if ink_tense else .96)
	if len>1.6:
		var near=from.lerp(to,.29+.106*grain)+side*shear
		var far=from.lerp(to,.611+.119*grain)-side*shear*.614
		var line=PackedVector2Array([from,near,far,to])
		draw_polyline(line,fade(INK,.84*gain*erode),1.918 if spare else 2.417)
		if spare:
			splinter(near,to,1.123,fade(GOLD,gain*heat),.436)
			return
		# Use broken dry edges and a narrow amber seam on newly exposed rock.
		brush(from,far,4.251,fade(NIGHT,.84*gain*erode),mode,2)
		brush(near,to,5.687,fade(INK,.927*gain*erode),mode+2,2)
		draw_polyline(line,fade(SAFFRON,.96*heat*gain),.978)
		ink_flick(near,far,1.313,PALE,heat*gain,mode)
		if not ink_short and len>22.:
			var split=near+side*shear*1.94+axis*3.77
			ink_flick(near,split,2.711,NIGHT,gain*erode,mode+2,2)
	if spare or u>.859:return
	# Cel feet lie 17px below the centre of a 64px tile. Keep them on the
	# ground as the rock tips. The dark foot and dust share this same anchor.
	var size=clampf(r,28.,49.)
	var width=size*(.563+.438*grain)
	var height=size*(.648+.491*randj(mode+72))
	var tilt=randj(mode+54)*.537-.268
	var strength=gain*erode*lerpf(.338,1.,clear_actor(to,4.))
	var nest=Vector2(.42*width,.0)
	ink_flick(to-nest,to+nest,5.488,INK,.757*strength,mode,2)
	var center=to-Vector2.DOWN.rotated(tilt)*(17./64.*height)
	var pose=clampf(u*1.177,.0,1.)
	dab(MaterialMark.STONE,center,Vector2(width,height),pose,.931*strength,tilt)
	if not ink_short and u<.536:
		dab(MaterialMark.DUST,to+Vector2.UP*3.,Vector2(width*1.428,height*.589),.18+u*1.423,.694*strength)
		var fleck=Vector2((grain-.5)*width,-height*.643*sin(PI*pose))
		ink_flick(to+fleck*.454,to+fleck,1.776,PALE,gain*heat,mode+1)

func sigil(at:Vector2,n:int,u:float,k:float,r:float):
	var ink=[PALE,ICE,REED,ORANGE,GOLD][n]
	var phase=n*TAU/5.
	var size=10.13+k*3.
	if not spare:
		var row=[MaterialMark.METAL,MaterialMark.CREST,MaterialMark.LEAVES,MaterialMark.FIRE,MaterialMark.STONE][n]
		var span=clampf(r*1.36,38.,69.)
		var lift=Vector2.UP*(span*.184 if n!=0 else .0)
		dab(row,at+lift,Vector2.ONE*span,u,k*.91)
	# Five interrupted sectors rotate about one needle. The active material
	# has a heavier downstroke and the only fully luminous jewel.
	for i in 5:
		var angle=i*TAU/5.
		var dir=Vector2.from_angle(angle)
		var jewel=at+dir*size
		if i==n:
			burnish(at-dir*2.,jewel+dir*5.,2.173,ink,WHITE,k)
			if not spare:
				var tangent=dir.orthogonal()
				ink_flick(jewel-tangent*4.,jewel+tangent*4.,1.31,ink,k,i)
		else:splinter(jewel-dir*1.751,jewel+dir*1.129,1.036,fade(PALE,k))
	if not spare:
		ink_sweep(at,size,1.,phase-.61,1.266,2.614,INK,ink,WHITE,.952*k,77,leading)
	match n:
		0:
			if not spare:divided_ink(at,Vector2.from_angle(phase),r*.882,MARINE,PALE,u,k,4)
		1:
			for j in (1 if spare else 3):
				var rim=r*1.632*clampf(1.-k*k-.126*j,.0,1.)
				if spare:ellipse(at,rim,d,fade(ICE,k),1.426,phase,phase+3.9,18)
				else:ink_sweep(at,rim,d,phase+j*2.27,2.854,4.177,LAGOON,JADE,ICE,k,23+j,leading)
		2:
			for j in (3 if spare else 6):
				var shoot=Vector2.from_angle(j*2.41)*Vector2(r,r*d)
				burnish(at+shoot*.686,at+shoot+Vector2.UP*26.*(1.-k*k),3.28,REED,MINT,k)
		3:
			if spare:splinter(at,at+Vector2.UP*r,4.,fade(HOT,k))
			else:flame_tip(at,Vector2.UP*r,12.,k,u)
		4:debris(at,r,8,[NIGHT,GOLD,PALE],k,u,phase)

# A whisk bends at the ferrule. Near it the hairs share the same tangent;
# farther behind, the free ends unwind in a broad irregular fan. They stay
# within the actual sector and cannot be mistaken for a second attack.
func swept_silk(at:Vector2,r:float,first:float,last:float,layer:int,age:float,gain:float,tag:int):
	if last-first<.038 or not track_room(leading,gain):return
	var count=15 if ink_short else 28
	var left=PackedVector2Array()
	var right=PackedVector2Array()
	left.resize(count+1)
	right.resize(count+1)
	var step=1./count
	var gap=[.932,.811,.674,.992][layer]
	var heft=[16.718,6.24,2.831,2.514][layer]
	var curve=[.121,.07,-.039,.078][layer]
	var hot=layer==0
	for j in range(count+1):
		var u=j*step
		var amp=sin(PI*u)
		var time=first+(last-first)*u
		var bearing=Vector2(cos(time),sin(time)*d)
		var drift=sin(u*10.33+layer+age*1.78)
		var root=lerpf(gap,.687+.011*layer,u*u)
		root+=amp*(curve+.019*drift)
		var p=at+bearing*r*minf(.983,root)
		var pressure=heft*amp*(.272+1.2*u)
		left[j]=p+bearing*pressure*(.537+.112*drift)
		right[j]=p-bearing*pressure*(.934+.081*drift)
	var tint=[LAGOON,JADE,MARINE,LILAC][layer]
	trail_edge(left,right,NIGHT,tint,PALE if hot else ICE,gain,heft,tag+layer)
	if not hot or ink_short:return
	# Little flecks at the dry end, aligned with the tangent of the sweep.
	for j in [3,6,8,12,17]:
		var p=left[j]
		var tip=p-at
		var direction=left[j].direction_to(left[j+1])
		var scale=1.+randj(tag+j)*.96
		var point=p+tip.normalized()*scale*3.81
		ink_flick(point-direction*10.,point+direction*(9.*scale),1.621*scale,LAGOON,gain*.824,tag+j,2)

func after_craft(e,u:float):
	var base=project(e.p,.136)
	var to=project(e.q,.136)
	var dir=base.direction_to(to)
	if dir==Vector2.ZERO:dir=Vector2(cos(e.a),-sin(e.a)*d).normalized()
	var side=dir.orthogonal()
	var k=1.-u
	var dry=minf(1.,k*1.817)
	var radius=e.r*pp
	var reach=1.-k*k*k
	var angle=dir.angle()
	var ink=SPARKS[e.id]
	var heavy=e.big
	var s=1.166 if heavy else .945
	match e.style:
		"glaive":
			var start=project(e.p,.771)
			var tip=project(e.q,1.036)
			var edge=tip-dir*27.*s
			var tilt=1. if e.mode%2==0 else -1.
			if not spare and leading:
				var end=tip-dir*3.
				var base_nib=start.lerp(edge,u*.439)
				var arc=base_nib.lerp(end,.617)-side*tilt*(6.+9.*k)
				ink_track(base_nib,arc,end,s*5.34,BERRY,SAFFRON,PALE,dry*.813,19+e.mode)
				ink_flick(base_nib+side*(5.*tilt),end,3.72,INK,.872*dry,e.mode,2)
			burnish(start.lerp(edge,u*.39),tip,s*2.123,SAFFRON,PALE,dry)
			burnish(edge-dir*5.,tip,s*4.418,MARINE,WHITE,dry)
			if spare or e.id!=Relic.HALBERD or not leading and not heavy:
				for j in [-1.,1.]:
					var arm=side*j*10.*s
					var spur=edge+arm+dir*7.
					var barb=spur+dir*13.+arm*.3
					splinter(edge,barb,2.411,fade(SAFFRON,dry))
					splinter(spur,barb,1.129,fade(WHITE,dry))
			splinter(edge,edge-dir*21.-side*tilt*9.,2.068,fade(MULBERRY,dry))
			if e.id==Relic.HALBERD and (heavy and (not spare or small and leading) or leading and not spare and not crowded):
				var size=clampf(start.distance_to(tip)*1.09,62.,78. if not heavy else 122. if crowded else 139.)
				var pull=smoothstep(.037,.227,e.age) if not small else .0
				var center=tip-dir*(size*.352+pull*26.)+side*tilt*pull*9.
				var gain=1.-smoothstep(.063,.196,e.age)
				relic_pose(18,center,size,angle+.914-tilt*pull*.189,maxf(.0,e.age-.032),gain)
				hollow_arc(tip-dir*19.,32.*reach,angle-1.174,2.36,6.227,SAFFRON,PALE,k,.85)
				if not spare:dab(MaterialMark.METAL,tip-dir*9.,Vector2(47.,37.),u,k*.918,angle)
			if not spare:glint(tip,17.,PALE,dry,angle)
		"shatter":
			if not spare:
				var row=MaterialMark.FROST if e.id==Relic.SPIKE else MaterialMark.CHIPS
				dab(row,base-Vector2(0.,11.),Vector2.ONE*clampf(radius*1.54,38.,96.),u,dry)
			debris(base,radius,9,ink,k,u,e.n)
			if not spare:
				var count=5 if e.id==Relic.SPIKE else 3
				for j in count:
					var axis=Vector2.from_angle(angle+(j-.5*(count-1))*.774)*Vector2(1.,d)
					var toe=base+axis*radius*.713*reach
					var crest=toe+Vector2.UP*radius*(.212+.211*randj(e.n+j))*sin(u*PI)
					ink_flick(base.lerp(toe,.312),crest,5.961,ink[0],dry*.943,e.n+j,2)
					splinter(toe,crest+axis*4.,1.953,fade(ink[2],k))
				ink_sweep(base,radius*reach,d,angle-1.475,2.973,4.717,ink[0],ink[1],ink[2],k,e.n,leading)
		"kiln":
			if not spare:
				for j in [0,1]:
					ink_sweep(base,radius*reach,d,angle+PI*j+u,2.849,7.74,BERRY,HOT,GOLD,k,e.n+j,leading)
				glow(base,radius*.627,radius*.387,ORANGE,.477*k)
				dab(MaterialMark.FIRE,base+Vector2.UP*13.,Vector2(1.,.938)*minf(103.,radius*1.221),u,dry*.918)
				if heavy and u>.263:
					dab(MaterialMark.DUST,base+Vector2.UP*(14.+u*16.),Vector2(75.,59.),u-.239,k*.81)
			for i in (3 if spare else 5):
				var arc=e.a+TAU*i/(3. if spare else 5.)+.258*randj(i+e.n)
				var v=Vector2(cos(arc),d*sin(arc))
				var foot=base+v*radius*.619*reach
				var lance=v*11.-Vector2(0.,(.48+randj(i+e.n)*.81)*k*radius*.494)
				if spare:splinter(foot,foot+lance,3.57,fade(ORANGE,dry))
				else:
					dab(MaterialMark.FIRE,foot+lance*.477,Vector2(39.,55.),u,.942*k)
					flame_tip(foot,lance,6.129*k,dry,u+.483*float(i))
		"beat":
			# Rolling studs on the sound front recall the rim of the war drum.
			var rim=radius*reach
			if leading and not crowded and not heavy and not small:
				var shoulder=project(e.p,1.81)+Vector2(-42.,-11.)
				var drum=shoulder+Vector2.DOWN*4.*(1.-reach)
				draw_drum(drum,47.+5.*k,.136*k,e.age,dry,e)
			if spare:
				for i in 2:
					var a=PI*i+e.mode*.75
					ellipse(base,rim,d,fade(SAFFRON,.973*k),1.32,a,a+2.741,18)
			else:
				beads(base,rim,8,PALE,dry,e.mode*.377)
				for i in 3:
					var a=TAU*i/3.+e.mode*.642
					var width=(4.648 if not heavy else 8.714)*(.932+.1*e.mode)
					ink_sweep(base,rim,d,a,1.882,width,NIGHT,BERRY,PALE,k*.986,e.mode*3+i,leading)
					ellipse(base,rim-4.,d,fade(GOLD,k*.751),1.12,a+.412,a+1.402,9)
					var point=base+Vector2.from_angle(a+.4)*Vector2(rim,rim*d)
					dab(MaterialMark.DUST,point,Vector2(57.,33.),u,.82*dry)
		"bolt":
			var arrow=project(e.q,.838)
			var start=project(e.p,.837)
			if e.id==Relic.BALLISTA:
				# The fixed mount stays grounded. The bolt leaves its raised bow.
				start+=Vector2.UP*7.+dir*14.
				dir=start.direction_to(arrow)
				side=dir.orthogonal()
				angle=dir.angle()
			if not spare and leading:
				var shoulder=start.lerp(arrow,u*.512)
				ink_flick(shoulder,arrow,4.882*s,NIGHT,.92*k,22+e.mode,2)
				ink_flick(shoulder+side*s*2.,arrow,2.89*s,PALE,.991*k,25+e.mode,1)
			burnish(start.lerp(arrow,u*.61),arrow,s*clampf(radius*.238,1.2,2.586),ink[1],ink[2],dry)
			if not spare:
				var head=arrow-dir*minf(16.,arrow.distance_to(start)*.31)
				if e.id==Relic.LUNES:
					dab(MaterialMark.WIND,head,Vector2(38.,52.),u,dry,angle)
				else:prop(SmallProp.BOLT,head,39.*s,dry,angle)
			elif small and leading and e.id==Relic.BALLISTA:
				still_prop(SmallProp.BOLT,arrow-dir*14.,34.*s,dry,angle)
			else:splinter(arrow-dir*9.,arrow,1.913,fade(ink[2],dry),.697)
			if not spare:glint(arrow,7.,WHITE,k,angle)
		"stroke":
			# A wash at ground level, dry parallel stroke fragment on the far edge.
			var w=clampf(radius*(.246 if heavy else .179),2.6,10.482)
			var length=base.distance_to(to)
			var loaded=1 if e.mode==1 else 0
			# The brush follows the solver's actual walk, including reverse
			# strokes. Short segments share wet ends. The long closing stroke
			# pulls a strip of pale paper out of the darkest part of the mark.
			var lower=base-dir*minf(3.68,length*.286)
			var nib=to+dir*minf(2.84,length*.251)
			if spare:
				splinter(lower,nib,w*.533,fade(INK,dry*.894),.43)
				splinter(base,nib,w*.189,fade(MINT,dry*.91),.648)
			else:
				var vein=side*w*(.193 if loaded else -.171)
				if length>38.:
					var arc=side*w*(.743 if not loaded else -.512)
					var bend=base.lerp(to,.468)+arc
					# Two passes often write back over the same ground. Their
					# ink pools at opposite ends; the lifted nib leaves a gap.
					# Along an out-and-back trace, keep the silk line only on
					# one bank. The paper should remain visible between passes.
					ink_track(lower,bend,nib,w*.368,INK,NIGHT,JADE,.677*k,e.n,leading)
					var heel=lower+arc*.611
					brush(heel,nib-arc*.22,w*.812,fade(INK,.873*k),e.n,2)
					ink_flick(base-arc*.347,to-arc*.23,w*.372,INK,.72*k,e.n+1,2)
					var tail=base.lerp(to,.661)+arc*.562
					ink_flick(heel,tail,w*.234,JADE,.56*k,e.n+1,2)
					splinter(tail-dir*4.,to-dir*7.,1.093,fade(MINT,.733*k),.761)
					divided_ink(to,dir,w*2.376,INK,JADE,u,dry,e.n)
					if not ink_short:
						for j in 4:
							var tilt=randj(e.n+j)-.5
							var shift=side*w*(tilt+.341)
							var neck=to+shift
							var sprig=neck+dir*(13.+13.*tilt)*reach+shift*.44
							splinter(neck-dir*9.,sprig,.893+absf(tilt)*2.917,fade(INK,.812*k),.54)
				else:
					brush(lower,nib,w*1.136,fade(INK,.95*dry),e.n,2)
					brush(lower+vein,nib+vein*.83,w*.49,fade(LAGOON,.826*dry),e.n+1)
					splinter(base+vein,to+vein*.72,w*.083,fade(MINT,.696*k),.61)
					if u<.593:
						var bead=to+side*w*(randj(e.n)*1.432-.72)
						splinter(bead-dir*3.,bead+dir*3.,w*.228,fade(INK,k))
		"execution":
			var pt=base+Vector2(0.,-pp*(1.83-.279*reach))
			if not spare and heavy and forged.has(e.id):
				var root=forged[e.id]
				var pivot=root.lerp(pt,.463)-Vector2(0.,16.)
				ink_track(root,pivot,pt,3.46,BERRY,SAFFRON,PALE,k*.941,e.n,leading)
				ink_flick(pt+Vector2(7.,-21.),base,3.41,BERRY,dry,e.n,2)
			var up=Vector2(.28,-1.)*16.815*s
			var edge=up.orthogonal()*.319
			if not spare:
				prop(SmallProp.LOT,pt,49.*s,dry,.274+(1.-reach)*.187)
				dab(MaterialMark.CHIPS,base,Vector2.ONE*43.,u,dry)
			elif small and leading:
				still_prop(SmallProp.LOT,pt,43.*s,dry,.274)
			else:
				facet(pt-up-edge,pt-up+edge,pt+up+edge,pt+up-edge,INK,dry)
				facet(pt-up-edge*.717,pt-up+edge*.717,pt+up+edge*.717,pt+up-edge*.717,PAPER,dry)
				draw_line(pt-up*.69,pt+up*.178,fade(BERRY,dry),1.77)
				draw_line(pt+up*.812-edge*.732,pt+up*.812+edge*.732,fade(MULBERRY,dry),4.)
			burnish(pt+Vector2(-12.,-9.),base+Vector2(15.,4.),2.436,SAFFRON,WHITE,dry)
			if not spare:glint(base,11.,GOLD,k,-.438)
		"venom":
			if not spare:dab(MaterialMark.VENOM,base,Vector2(83.,72.),u,dry*.9)
			for i in (3 if spare else 6):
				var pos=base+Vector2.from_angle(i*2.47)*Vector2(1.,d)*radius*randj(i+.319)*reach-Vector2(0.,u*12.)
				var w=3.+5.*randj(i+3.)
				var tip=pos+Vector2(sin(i*2.399)*8.,-7.-w)
				splinter(pos+Vector2.DOWN*3.,tip,w*.631,fade(LAGOON,.841*k),.262)
				splinter(pos,tip,w*.359,fade(CITRINE,.938*k),.537)
				if not spare and i%2==0:
					ink_track(base,base.lerp(pos,.5)+Vector2.UP*12.,tip,2.947,LAGOON,REED,CITRINE,k*.898,e.n+i,leading)
		"hop","rewind","thread","sprout":
			var from=project(e.p,.839)
			var end=project(e.q,.839)
			if e.style=="hop":
				var loc=from.lerp(end,u)-Vector2(0.,sin(u*PI)*12.)
				burnish(loc-dir*8.,loc,2.386,REED,CITRINE,1.)
				draw_circle(loc,2.628,fade(CITRINE,1.))
			elif e.style=="rewind":
				var spot=from.lerp(end,reach)
				if not spare:
					dab(MaterialMark.SAND,spot,Vector2(36.,51.),1.-u,dry)
					ink_track(from,from.lerp(end,.5)-side*9.74,end,3.02,NIGHT,LILAC,PALE,dry,e.n,leading)
					ink_flick(from,spot,2.891,LILAC,.873*k,e.n,2)
				splinter(from,end,1.143,fade(PALE,.862*dry),.704)
				glint(spot,6.41,PALE,k,angle)
			elif e.style=="sprout":
				burnish(from.lerp(end,.609*u),end,2.124,REED if e.id==36 else MARINE,ink[2],dry)
				if not spare:
					if e.id==Relic.BAMBOO:
						ink_flick(from,end,3.311,NIGHT,k,e.n,2)
						dab(MaterialMark.LEAVES,end-dir*14.,Vector2(51.,36.),u,dry,angle)
					else:dab(MaterialMark.SILK,from,Vector2(45.,16.),u,dry,angle)
			else:
				for j in ([-1.,1.] if not spare else [0.]):
					splinter(from+side*j*4.,end,1.278,fade(ink[2],dry))
				if not spare:
					if e.id==Relic.WHISK:
						prop(SmallProp.LANCET,end-dir*13.,36.,dry,angle)
						ink_flick(from,end,2.888,ICE,dry,e.n,1)
					elif e.id==Relic.FOX:
						var tip=from.lerp(end,reach)
						ink_track(from,from.lerp(tip,.651)+side*21.,tip,4.932,NIGHT,LILAC,PALE,dry,e.n,leading)
						prop(SmallProp.FLAME,tip,42.,dry,angle)

		"moon":
			var pt=project(e.p,.964)
			for j in [-1.,1.]:
				hollow_arc(pt,radius*.749*(.363+reach*.729),angle+PI*j*.5-.8,1.87,4.967,LILAC,ICE,dry)
			if not spare:
				glint(pt,26.,WHITE,dry,angle)
				burnish(pt-dir*61.*reach,pt+dir*61.*reach,3.224,LILAC,WHITE,dry)
				debris(pt,radius,7,ink,k,u,e.n)
		"soul","impact":
			if e.id==Relic.HOOK:
				var r=radius*reach
				if not spare:
					dab(MaterialMark.CREST,base-Vector2(0.,8.),Vector2(64.,43.),u,.813*dry)
				for j in [-1.,1.]:
					var start=angle+PI+.129*j
					var tail=start+j*2.147
					var rim=base+Vector2(cos(tail),d*sin(tail))*r
					# Fold the water in the direction of the pull, with a
					# short curl left behind each broken front.
					if spare:
						ellipse(base,r,d,fade(ICE,.752*k),1.34,minf(start,tail),maxf(start,tail),14)
					else:
						ink_sweep(base,r,d,start,j*2.147,5.94,LAGOON,JADE,MINT,.921*dry,e.n+int(j),leading)
						var back=rim.lerp(base,.223)-Vector2(0.,9.*k)
						var crest=rim+side*j*9.*k-Vector2(0.,17.*sin(u*PI))
						ink_track(rim,crest,back,3.183,LAGOON,ICE,WHITE,.937*dry,e.n+int(j),leading)
						ink_flick(rim,crest,1.442,ICE,.844*k,e.n+int(j),2)
			else:
				if not spare:
					var row=MaterialMark.SOUL if e.id in [Relic.BANNER,Relic.FOX] else MaterialMark.METAL
					dab(row,base+Vector2.UP*14.,Vector2.ONE*clampf(1.56*radius,39.,79.),u,dry*.948)
					if e.id in [Relic.FOX,Relic.BANNER]:
						var tail=base+Vector2.UP*radius*(.65+.87*reach)
						var bend=base+side*radius*.863
						ink_track(tail,bend,base,radius*.168,NIGHT,LILAC,ICE,k,e.n,leading)
				debris(base,radius,7,ink,k,u,e.n)
			if not spare:glint(base,11.,ink[2],dry,angle)
		"plum","petal":
			var on_snow=e.style=="plum"
			if spare or not on_snow or not dab(MaterialMark.BLOSSOM,base,Vector2.ONE*clampf(radius*.863,16.,29.),u,.858*dry,.618*e.n):
				plum(base,minf(12.,radius*.439)*reach,dry,ICE if on_snow else PLUM,.618*e.n)
			if not spare:
				if not on_snow:dab(MaterialMark.PETALS,base,Vector2.ONE*clampf(radius*1.81,25.,59.),u,dry,.618*e.n)
				for j in (2 if on_snow else 4):
					var loc=base+Vector2.from_angle(j*TAU/5.+.628)*Vector2(1.,d)*radius*reach
					var petal=loc+Vector2(2.-j,-11.*sin(u*PI))
					var arc=Vector2((7.-j*2.6),-19.)*sin(u*PI)
					if not on_snow and j%2==0:
						ink_track(base,base.lerp(petal,.43)+arc,petal,3.461,BERRY,MULBERRY,PLUM,dry*.838,e.n+j,leading)
					splinter(loc,petal,2.611,fade(PAPER if on_snow else MULBERRY,dry),.62)
		"rampart":
			var cross=Vector2.from_angle(e.a).orthogonal()*e.r
			var mid=e.p.lerp(e.q,reach)
			var low=project(mid-cross*.717,.08)
			var high=project(mid+cross*.717,.08)
			burnish(low,high,4.319*s,JADE,PALE,dry)
			if not spare:
				for j in [-1.,1.]:
					var shoulder=project(mid+cross*.498*j,.821)
					prop(SmallProp.STUD,shoulder,33.,dry,-.157*j*u)
					dab(MaterialMark.DUST,shoulder+Vector2.DOWN*14.,Vector2(49.,31.),u,dry)
			for i in (3 if spare else 7):
				var from=project(e.p+cross*(.7-i*(.7 if spare else .233)))
				var end=project(mid+cross*(.7-i*(.7 if spare else .233)))
				if not spare and i%2==0:
					ink_flick(from,end,4.293,LAGOON,.867*k,e.n+i,2)
					ink_flick(from+side*2.,end,1.413,MINT,.918*k,e.n+i)
				else:splinter(from,end,1.372,fade(ICE,dry*.814))
		"hourglass":
			var rim=radius*k*k
			if spare:ellipse(base,rim,d,fade(LILAC,k),1.573,angle,angle+4.131,18)
			else:
				for j in [-1.,1.]:
					var turn=angle-u*5.373+PI*.5*j
					ink_sweep(base,rim,d,turn,-2.783,6.717,NIGHT,MARINE,LILAC,k,e.n+int(j),leading)
				beads(base,rim,8,PALE,k)
				dab(MaterialMark.SAND,base+Vector2.UP*14.,Vector2(56.,84.),1.-u,dry)
			splinter(base-Vector2(0.,u*21.),base+Vector2(0.,u*21.),2.115,fade(GOLD,k))
		"tai":
			var c=ORANGE if e.mode else ICE
			# Only a fire strike that actually found frost or a flame field
			# draws the two opposed currents and the upright plume of steam.
			var steam=e.mode and e.r>2.725*b.kit.stat.area
			if not spare:
				var row=MaterialMark.STEAM if steam else MaterialMark.FIRE if e.mode else MaterialMark.FROST
				dab(row,base+Vector2.UP*(13.+u*7.),Vector2.ONE*(78. if steam else 49.),u,dry)
				if steam:dab(MaterialMark.CREST,base,Vector2(74.,51.),u,dry*.897)
			for j in [-1.,1.]:
				var arc=angle+j*PI*.5+u*(3.04 if steam else 1.871)
				var cool=not e.mode or (steam and j<.0)
				var tint=ICE if cool else PALE
				var shadow=LAGOON if cool else BERRY
				var middle=JADE if cool else ORANGE
				var r=radius*reach
				if spare:
					hollow_arc(base,r,arc,2.017,3.611,c,WHITE,dry,d)
					continue
				ink_sweep(base,r,d,arc,2.781,11.415 if steam else 5.78,shadow,middle,tint,dry,e.n+int(j),leading)
				var face=Vector2.from_angle(arc+2.24)*Vector2(1.,d)
				var curl=base+face*r*.596
				var front=base+face*r*.96
				ink_track(base,front+face.orthogonal()*r*.516,curl,3.803,shadow,middle,tint,dry,e.n+int(j)+5,leading)
				var spout=curl+Vector2(j*6.,-r*.692)*sin(u*PI)
				ink_flick(curl,spout,5.24,shadow,k*.904,e.n+int(j),2)
				ink_flick(curl+Vector2(1.,.0),spout,2.36,tint,k*.96,e.n+int(j))
				glint(curl,7.126 if steam else 4.211,tint,dry,arc)
			if not spare:
				glint(base,13.,c,k,angle)
				debris(base,radius,5,[MARINE,c,WHITE],k,u,e.n)
		"wine":
			var begin=project(e.p,1.114)
			var end=project(e.q,.969)
			var signum=-1. if e.mode else 1.
			if not spare and forged.has(e.id):
				var spout=forged[e.id]
				var arch=spout.lerp(end,.531)+Vector2(0.,-26.-u*28.)
				ink_track(spout,arch,end,3.873,BERRY,SAFFRON,PALE,k,e.n,leading)
				ink_track(spout,arch+side*9.,end,1.497,SAFFRON,GOLD,WHITE,k*.946,e.n+2,leading)
			burnish(begin+side*8.*signum,end,4.377,SAFFRON,PALE,dry*.721)
			var fore=end-dir*7.13
			burnish(fore-dir*11.,end+dir*6.,6.46,BERRY,SAFFRON,dry)
			if not spare:divided_ink(end,dir,radius*.884,SAFFRON,PALE,u,dry,e.n)
			draw_line(fore-dir*4.+side*5.,fore-dir*4.-side*5.,fade(GOLD,dry),3.5)
			for n in 4:
				var knuckle=end+side*(n-1.5)*4.24
				draw_circle(knuckle,2.84,fade(INK,dry))
				draw_circle(knuckle,1.89,fade(PALE if n<2 else ORANGE,dry))
			if not spare:
				dab(MaterialMark.WINE,end,Vector2.ONE*61.,u,dry)
				debris(end,radius*.587,4,ink,dry,u,e.n)
		"whisk":
			var width=e.width
			var phi=-e.a-width
			var moving=2.*width
			var start=project(e.p,.831)
			# Bend the hairs through the same sector the solver swept. Their
			# tips lag the ferrule, then gather and return with the follow-through.
			var swing=1.-pow(1.-u,2.19)
			var front=phi+moving*swing
			var up=Vector2(cos(front),sin(front)*d)
			var tangent=Vector2(-sin(front),cos(front)*d)
			var n=2 if spare or ink_short else 4
			for i in n:
				var gap=float(i)/(n-1)
				var rad=(.479+.521*gap)*radius
				var bend=.112+gap*.33
				var end=front-bend*k
				var head=maxf(phi,end-(1.112+.992*gap)-.35*sin(PI*u))
				if end<=head:continue
				if spare:
					ellipse(start,rad,d,fade(MARINE,k*.762),2.18,head,end,18)
					ellipse(start,rad,d,fade(ICE,k*.885),.923,head,end,18)
					continue
				var fall=[.02,.034,-.046,.081][i]
				var turn=front-(.13+fall)*(1.-swing)
				var trail=maxf(phi,turn-(2.617-.391*i)-.51*sin(PI*u))
				swept_silk(start,radius,trail,turn,i,u,dry*(1. if not i else .824),e.n)
			burnish(start+up*radius*.219,start+up*radius*.638,2.911,SAFFRON,WHITE,dry)
			if not spare and (heavy or leading and not crowded):
				var wrist=start+up*radius*.548
				var tail=start+up*radius*.93-tangent*(23.+25.*k)
				var bend=start+up*radius*.966+tangent*36.
				ink_track(tail,bend,wrist,6.3,NIGHT,LILAC,PAPER,dry,e.n+73,leading)
				relic_pose(e.id,wrist,102. if heavy else 72.,up.angle()+.839,e.age-lag,dry)
				dab(MaterialMark.SILK,start+up*radius*.784,Vector2(88.,39.),u,dry,tangent.angle())
				if not ink_short:divided_ink(tail,tangent,24.,JADE,WHITE,u,dry,e.n)
		"fissure":
			fissure(base,to,radius,dry,u,e.n)
		"phase":
			var at=project(e.q,.389)
			sigil(at,e.mode,u,dry,radius)
			if heavy and forged.has(e.id):
				var emitter=forged[e.id]
				var axis=Vector2.from_angle(e.mode*TAU/5.)
				var facet_ink=[PALE,ICE,REED,ORANGE,GOLD][e.mode]
				var bend=emitter.lerp(at,.628)+axis.orthogonal()*17.44
				if not spare:ink_track(emitter+axis*9.,bend,at,3.322,NIGHT,facet_ink,WHITE,.931*k,e.mode+6,leading)
				else:splinter(emitter+axis*9.,at,1.222,fade(facet_ink,.76*k))
			if e.mode==0:
				var tip=project(e.get("tip",e.q),.389)
				burnish(project(e.p,.398),tip,3.14,SAFFRON,WHITE,dry)
