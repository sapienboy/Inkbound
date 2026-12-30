extends "res://scripts/vault_fx.gd"
## Resolved attacks. The direction and pierced end belong to the actual contact.
## Busy fights use a separate decorative budget for the active lead. An uncollected
## flower stays identifiable until the simulation itself retires it.
func vault_layer(lead:int,busy:bool):
	if b.vault.casts.is_empty() and b.kit.picked.size()<=0:return
	forged.clear()
	crowded=busy
	actor_chest=project(b.p,1.43+sin(b.ultimate/1.64*PI)*.472)
	var count_other=0
	var seen_casts=0
	var twins=0
	var seen_hits=0
	var pairs=0
	var trails=0
	var max_spells=3 if simple else (5 if small else 9 if lavish else 6 if packed_scene else 8) if busy else 22
	var max_marks=3 if simple else (6 if small else 13 if lavish else 7 if packed_scene else 10) if busy else 42
	amount=1.
	ink_room=0 if small else 2 if busy else 14
	lead_room=0 if small else 11 if busy else 28
	for e in cast_events:
		leading=e.id==lead
		amount=1. if leading else secondary*(.43 if busy else .68)
		rising(e,lead)
	# A formation of fish and a row of thrown petals should leave room for
	# the next weapon. All collectible blossoms and protective walls remain.
	for j in range(b.vault.casts.size()-1,-1,-1):
		var q:Relic.Cast=b.vault.casts[j]
		if q.age<.0 or q.life<=.0:continue
		var focus=q.id==lead
		var pickup=q.id==Relic.BASKET and q.phase>0
		var defend=q.id==Relic.SHIELD
		var space=busy and not focus and not pickup and not defend
		if space and count_other>=max_spells:continue
		if not visible_point(project(q.pos),107. if space else 212.):continue
		if space:
			var bit=1<<(q.id-Relic.HALBERD)
			if seen_casts&bit:
				if small or twins&bit or packed_scene and count_other>=3:continue
				twins|=bit
			seen_casts|=bit
			count_other+=1
		leading=focus
		spare=small or busy and not focus
		amount=.958 if focus or pickup else .767 if not busy else .443 if q.big or defend else .376
		if not focus and not pickup and not defend:amount*=secondary
		if busy and not focus and not pickup:
			amount*=lerpf(.413,1.,clear_actor(project(q.pos,.944),7.))
		if small:amount*=.865
		live_craft(q)
	# Consume each resolved hit at its real height. Hold the glint for two
	# ticks, then fragment outwards, without extending simulation hit-stop.
	var impacts=0
	var limit=0 if small else 2 if busy else 5
	for e in mark_events:
		if e.name=="hit" and e.id==lead and lead>=Relic.HALBERD and lead<=Relic.COMPASS and impacts<limit:
			leading=true
			spare=false
			amount=1. if e.big else .758
			if hit_ink(e):impacts+=1
		if e.name!="craft":continue
		var focus=e.id==lead
		if not focus and trails>=max_marks:continue
		if not visible_point(project(e.p),241.) and not visible_point(project(e.q),241.):continue
		leading=focus
		spare=small or busy and not focus
		amount=1. if focus else secondary*(.82 if not busy else .348 if e.big else .271)
		if busy and not focus:
			amount*=1.-smoothstep(.244,.882,e.age/e.life)
			if amount<.048:continue
			if e.id!=Relic.BRUSH:
				var bit=1<<(e.id-Relic.HALBERD)
				if seen_hits&bit:
					if small or pairs&bit or packed_scene and trails>=3:continue
					pairs|=bit
				seen_hits|=bit
		if not focus:trails+=1
		if small:amount*=.86
		after_craft(e,clampf((e.age-lag)/e.life,.0,1.))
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
	var center=from.lerp(to,.543)
	var axis=from.direction_to(to)
	var cross=axis.orthogonal()
	var z=Vector2.UP*(minf(1.,u*5.)*k*(17.+8.*randj(mode)))
	var root=to-cross*r*.279
	var foot=to+cross*r*.323
	splinter(from,to,5.77,fade(INK,.96*k))
	splinter(from,to,1.9,fade(GOLD,k))
	shard(root,to+z+cross*3.,foot,NIGHT,.934*k)
	shard(to,foot,to+z+cross*3.,SAFFRON,.848*k)
	splinter(root,to+z,1.38,fade(PALE,k))
	for f in [-1.,1.]:
		var chip=center+cross*f*r*.59
		draw_polyline(PackedVector2Array([from,center-cross*3.*f,chip]),fade(INK,.871*k),1.483)
		splinter(center,chip,1.,fade(PALE,k))

func sigil(at:Vector2,n:int,u:float,k:float,r:float):
	var ink=[PALE,ICE,REED,ORANGE,GOLD][n]
	var phase=n*TAU/5.
	var size=10.13+k*3.
	if not spare:
		var row=[MaterialMark.METAL,MaterialMark.CREST,MaterialMark.LEAVES,MaterialMark.FIRE,MaterialMark.STONE][n]
		var span=clampf(r*1.36,38.,69.)
		var lift=Vector2.UP*(span*.184 if n!=0 else .0)
		dab(row,at+lift,Vector2.ONE*span,u,k*.91)
	var points=PackedVector2Array()
	for i in 6:
		var dir=Vector2.from_angle((i%5)*TAU/5.)
		var jewel=at+dir*size
		if i!=5:draw_circle(jewel,2.61 if i==n else 1.557,fade(ink if i==n else PALE,k))
		points.append(jewel)
	draw_polyline(points,fade(GOLD,.636*k),1.1)
	burnish(at,at+Vector2.from_angle(phase)*size,1.878,ink,WHITE,k)
	match n:
		1:
			for j in (1 if spare else 3):
				ellipse(at,r*1.632*clampf(1.-k*k-.126*j,.0,1.),d,fade(ICE,k),1.716,0.,TAU,24)
		2:
			for j in (3 if spare else 6):
				var shoot=Vector2.from_angle(j*2.41)*Vector2(r,r*d)
				burnish(at+shoot*.686,at+shoot+Vector2.UP*26.*(1.-k*k),3.28,REED,MINT,k)
		3:
			if spare:splinter(at,at+Vector2.UP*r,4.,fade(HOT,k))
			else:flame_tip(at,Vector2.UP*r,12.,k,u)
		4:debris(at,r,8,[NIGHT,GOLD,PALE],k,u,phase)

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
			burnish(start.lerp(edge,u*.39),tip,s*2.462,SAFFRON,PALE,dry)
			burnish(edge-dir*5.,tip,s*4.418,MARINE,WHITE,dry)
			for j in [-1.,1.]:
				var arm=side*j*12.*s
				var spur=edge+arm+dir*7.
				var barb=spur+dir*13.+arm*.3
				shard(edge,barb,spur,SAFFRON,dry)
				splinter(spur,barb,2.118,fade(WHITE,dry))
			splinter(edge,edge-dir*21.-side*tilt*9.,2.068,fade(MULBERRY,dry))
			if e.id==Relic.HALBERD and (heavy and (not spare or leading) or leading and not small and not crowded):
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
			debris(base,radius,12,ink,dry,u,e.n)
			ellipse(base,radius*reach,d,fade(ink[2],k),1.84,.0,TAU,24)
		"kiln":
			ellipse(base,radius*reach,d,fade(BERRY,k),4.13,.0,TAU,22)
			ellipse(base,radius*reach,d,fade(GOLD,k),1.92,.0,TAU,22)
			if not spare:
				glow(base,radius*.74,radius*.423,ORANGE,.611*k)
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
				var grip=drum+Vector2(-24.,8.)
				var mallet=drum+Vector2(-3.-u*12.,-5.-reach*22.)
				relic_pose(e.id,drum,47.+5.*k,.136*k,e.age,dry)
				burnish(grip,mallet,1.88,SAFFRON,PALE,dry)
				draw_circle(mallet,3.77,fade(BERRY,dry))
				draw_circle(mallet-Vector2.ONE,2.421,fade(GOLD,dry))
			ellipse(base,rim,d,fade(NIGHT,k*.873),2.88,.0,TAU,34)
			ellipse(base,rim,d,fade(SAFFRON,dry*.841),1.496,.0,TAU,34)
			if not spare:
				beads(base,rim,8,PALE,dry,e.mode*.377)
				for i in 3:
					var a=TAU*i/3.+e.mode*.642
					ellipse(base,rim-7.,d,fade(GOLD,k),1.39,a,a+.928,9)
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
			burnish(start.lerp(arrow,u*.61),arrow,s*clampf(radius*.297,1.2,3.286),ink[1],ink[2],dry)
			if not spare:
				var head=arrow-dir*minf(16.,arrow.distance_to(start)*.31)
				if e.id==Relic.LUNES:
					dab(MaterialMark.WIND,head,Vector2(38.,52.),u,dry,angle)
				else:prop(SmallProp.BOLT,head,39.*s,dry,angle)
			elif small and leading and e.id==Relic.BALLISTA:
				still_prop(SmallProp.BOLT,arrow-dir*14.,34.*s,dry,angle)
			else:shard(arrow+dir*6.,arrow-dir*6.+side*4.,arrow-dir*6.-side*4.,ink[2],dry)
			if not spare:glint(arrow,7.,WHITE,k,angle)
		"stroke":
			# A wash at ground level, dry parallel stroke fragment on the far edge.
			var w=clampf(radius*(.356 if heavy else .213),3.,13.)
			var length=base.distance_to(to)
			if not spare and length>8.:
				var span=Vector2(minf(128.,length+7.),w*3.927)
				dab(MaterialMark.INK,base.lerp(to,.5),span,u,dry,angle)
			if length>41. and not spare:
				splinter(base-dir*5.,to,w*.719,fade(INK,.846*dry),.251)
				for j in 4:
					var shift=side*w*(randj(e.n*3.+j)-.5)
					var first=base+shift
					var end=to+shift*1.47-dir*randj(j+e.n)*17.
					splinter(first,end,1.17+randj(j)*1.58,fade(INK,dry),.319)
			else:draw_line(base,to,fade(INK,(.542 if not spare else .791)*dry),w)
			splinter(base-side*w*.341,to-side*w*.429,w*.237,fade(MINT,k))
			if not spare:
				var drop=base.lerp(to,.317)+side*w*1.112
				draw_circle(drop,2.164,fade(INK,dry))
				if heavy and length>15.:
					for j in 2:
						var spritz=to+Vector2.from_angle(float(j)+e.n)*w*reach*(.884+randj(e.n+j))
						splinter(to,spritz,randj(j+e.n)*3.+1.,fade(INK,dry),.744)
						draw_circle(spritz,1.+randj(j+e.n)*2.,fade(INK,dry))
				draw_line(base+side*w*.74,to+side*w*.42,fade(JADE,.726*k),1.226)
		"execution":
			var pt=base+Vector2(0.,-pp*(1.83-.279*reach))
			if not spare and heavy and forged.has(e.id):
				var root=forged[e.id]
				var pivot=root.lerp(pt,.463)-Vector2(0.,16.)
				burnish(root,pivot,1.6,SAFFRON,PALE,k*.924)
				burnish(pivot,pt,2.881,ORANGE,PALE,k*.936)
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
			burnish(pt+Vector2(-12.,-9.),base+Vector2(15.,4.),2.436,RED,WHITE,dry)
			if not spare:glint(base,11.,GOLD,k,-.438)
		"venom":
			if not spare:dab(MaterialMark.VENOM,base,Vector2(83.,72.),u,dry*.9)
			for i in (3 if spare else 6):
				var pos=base+Vector2.from_angle(i*2.47)*Vector2(1.,d)*radius*randj(i+.319)*reach-Vector2(0.,u*12.)
				var w=3.+5.*randj(i+3.)
				draw_circle(pos,w,fade(LAGOON,.541*k))
				ellipse(pos,w,.887,fade(CITRINE,.92*k),1.331,0.,TAU,10)
				draw_circle(pos-Vector2(2.,2.),1.,fade(MINT,dry))
		"hop","rewind","thread","sprout":
			var from=project(e.p,.839)
			var end=project(e.q,.839)
			if e.style=="hop":
				var loc=from.lerp(end,u)-Vector2(0.,sin(u*PI)*12.)
				burnish(loc-dir*8.,loc,2.386,REED,CITRINE,1.)
				draw_circle(loc,2.628,fade(CITRINE,1.))
			elif e.style=="rewind":
				draw_line(from,end,fade(LILAC,dry),1.917)
				if not spare:dab(MaterialMark.SAND,from.lerp(end,reach),Vector2(36.,51.),1.-u,dry)
				for j in 3:
					var point=from.lerp(end,.278*j+.21)
					draw_polyline(PackedVector2Array([point-dir*3.+side*4.,point,point-dir*3.-side*4.]),fade(PALE,k),1.12)
			elif e.style=="sprout":
				burnish(from.lerp(end,.609*u),end,2.124,REED if e.id==36 else MARINE,ink[2],dry)
				if not spare:
					if e.id==Relic.BAMBOO:dab(MaterialMark.LEAVES,end-dir*14.,Vector2(51.,36.),u,dry,angle)
					else:dab(MaterialMark.SILK,from,Vector2(45.,16.),u,dry,angle)
			else:
				for j in ([-1.,1.] if not spare else [0.]):
					splinter(from+side*j*4.,end,1.278,fade(ink[2],dry))
				if not spare:
					if e.id==Relic.WHISK:prop(SmallProp.LANCET,end-dir*13.,36.,dry,angle)
					elif e.id==Relic.FOX:prop(SmallProp.FLAME,from.lerp(end,reach),42.,dry,angle)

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
				if not spare:dab(MaterialMark.CREST,base-Vector2(0.,13.),Vector2(92.,72.),u,dry)
				for j in [-1.,1.]:
					var start=angle+j*1.471
					hollow_arc(base,radius*reach,start,2.14,radius*.297,LAGOON,ICE,dry,d)
					var curl=base+Vector2(cos(start),sin(start)*d)*radius*reach
					hollow_arc(curl-Vector2(0.,9.),9.,1.,4.676,4.74,JADE,WHITE,dry)
				debris(base,radius,8,[LAGOON,JADE,MINT],dry,u,e.n)
			else:
				if not spare:
					var row=MaterialMark.SOUL if e.id in [Relic.BANNER,Relic.FOX] else MaterialMark.METAL
					dab(row,base+Vector2.UP*14.,Vector2.ONE*clampf(1.56*radius,39.,79.),u,dry*.948)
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
				splinter(from,end,1.856,fade(ICE,dry*.838))
		"hourglass":
			var rim=radius*k*k
			ellipse(base,rim,d,fade(LILAC,k),2.121,.0,TAU,23)
			if not spare:
				beads(base,rim,8,PALE,k)
				dab(MaterialMark.SAND,base+Vector2.UP*14.,Vector2(56.,84.),1.-u,dry)
			splinter(base-Vector2(0.,u*21.),base+Vector2(0.,u*21.),2.115,fade(GOLD,k))
		"tai":
			var c=ORANGE if e.mode else ICE
			if not spare:
				# The solver widens only a harmonised fire strike.
				var steam=e.mode and e.r>2.725*b.kit.stat.area
				var row=MaterialMark.STEAM if steam else MaterialMark.FIRE if e.mode else MaterialMark.FROST
				dab(row,base+Vector2.UP*(13.+u*7.),Vector2.ONE*(86. if steam else 53.),u,dry)
				if steam:dab(MaterialMark.CREST,base,Vector2(71.,49.),u,dry)
			for j in [-1.,1.]:
				var arc=angle+j*PI*.5+u*1.87
				hollow_arc(base,radius*reach,arc,2.47,4.811,c,WHITE,dry,d)
			if not spare:
				glint(base,13.,c,k,angle)
				debris(base,radius,7,[MARINE,c,WHITE],dry,u,e.n)
		"wine":
			var begin=project(e.p,1.114)
			var end=project(e.q,.969)
			var signum=-1. if e.mode else 1.
			if not spare and forged.has(e.id):
				var spout=forged[e.id]
				var last=spout
				for j in range(1,8):
					var f=j/7.
					var pos=spout.lerp(end,f)-Vector2(0.,sin(f*PI)*(13.+u*14.))
					burnish(last,pos,2.457,SAFFRON,PALE,k)
					last=pos
			burnish(begin+side*8.*signum,end,4.377,SAFFRON,PALE,dry*.721)
			var fore=end-dir*7.13
			facet(fore-dir*6.+side*6.,end+side*9.,end-side*8.,fore-dir*7.-side*5.,BERRY,dry)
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
			var count_threads=2 if spare else 5
			for i in count_threads:
				var gap=float(i)/(count_threads-1)
				var rad=(.381+.619*gap)*radius
				var offset=.434*gap
				var end=phi+moving*reach-.391*(1.-gap)*k
				var from=maxf(phi,end-.723-offset-.55*gap)
				if end<=from:continue
				ellipse(start,rad,d,fade(MARINE,k*.696),3.1,from,end,25)
				ellipse(start,rad,d,fade(ICE if i%2 else PAPER,k*.962),1.039,from,end,25)
			var front=phi+reach*moving
			var up=Vector2(cos(front),sin(front)*d)
			burnish(start+up*radius*.126,start+up*radius*.691,2.94,SAFFRON,WHITE,dry)
			if not spare and (heavy or leading and not crowded):
				relic_pose(e.id,start+up*radius*.554,94. if heavy else 67.,up.angle()+.839,e.age,dry)
			if not spare:
				var tangent=Vector2(-sin(front),cos(front)*d)
				dab(MaterialMark.SILK,start+up*radius*.712,Vector2(91.,46.),u,dry,tangent.angle())
		"fissure":
			fissure(base,to,radius,dry,u,e.n)
			if not spare and u<.831:
				var size=clampf(radius*1.01,34.,51.)
				var width=size*(.536+.316*randj(e.n))
				var height=size*(.762+.384*randj(e.n+72.))
				var tilt=randj(e.n+54.)*.343-.171
				dab(MaterialMark.STONE,to+Vector2.UP*height*.186,Vector2(width,height),u*1.2,k*.923,tilt)
		"phase":
			var at=project(e.q,.389)
			sigil(at,e.mode,u,dry,radius)
			if heavy and forged.has(e.id):
				var emitter=forged[e.id]
				var axis=Vector2.from_angle(e.mode*TAU/5.)
				burnish(emitter+axis*9.,at,2.22,[PALE,ICE,REED,ORANGE,GOLD][e.mode],WHITE,.874*k)
			if e.mode==0:
				var tip=project(e.get("tip",e.q),.389)
				burnish(project(e.p,.398),tip,3.14,SAFFRON,WHITE,dry)
