extends "res://scripts/ember.gd"
## Calligraphic tracks live on the same high-resolution transparent canvas
## as the relic poses. Budget by visible strokes, not by number of items.
## All variation is a function of the cast, never of the draw frequency.
var ink_tense=false
var ink_left=0
var ink_sides=0
var ink_curves=0
var ink_ends=0
var ink_short=false

func begin_tracks():
	ink_curves=0
	ink_ends=0
	ink_tense=urgent or b.breach_live or (b.blockade.wait>0. and b.blockade.wait<.44)
	if not ink_tense:
		for w in b.warnings:
			if w.life-w.age<.362 and w.owner.alive and w.owner.stun<=.0:
				ink_tense=true
				break
	if not ink_tense:
		for a in b.wild_casts:
			if a.damage and not a.cancelled() and a.live() and a.delay-a.age<.442 and a.touches(b.p):
				ink_tense=true
				break
	ink_short=simple or small or ink_tense or (dense and not lavish)
	ink_left=0 if small else 2 if simple else 5 if ink_tense else 13 if lavish else 7 if dense else 10
	ink_sides=0 if small or simple or ink_tense else 2 if dense else 5
	ink_ends=0 if small else 1 if simple else 4 if ink_tense else 18 if lavish else 8 if dense else 12

# Tail to tip. A torn, dry edge catches the light on one side of the mark.
# Switching between a bowed path and an arc uses the same pressure envelope.
func trail_edge(left:PackedVector2Array,right:PackedVector2Array,dark:Color,body:Color,light:Color,gain:float,width:float,tag:int):
	var n:int=left.size()-1
	if n<3:return
	if width<1.78 or ink_short:
		ribbon(left,right,fade(body,.982*gain),tag,1)
		draw_polyline(right,fade(dark,.783*gain),clampf(width*.212,.66,1.376))
		draw_polyline(left,fade(light,.958*gain),clampf(width*.161,.54,1.061))
		return
	# Curved dry pigment uses exactly the same UV banks as the sword.
	# Outside the loaded core the paper shows through the split tips.
	var edge:=PackedVector2Array()
	var fringe:=PackedVector2Array()
	var front:=PackedVector2Array()
	edge.resize(n+1)
	fringe.resize(n+1)
	front.resize(n+1)
	for i:int in range(n+1):
		var gap:Vector2=right[i]-left[i]
		edge[i]=left[i]-gap*.243
		fringe[i]=right[i]+gap*.449
		front[i]=left[i]+gap*(.364+.073*sin(i*.819+tag))
	ribbon(edge,fringe,fade(dark,.926*gain),tag+1,2)
	ribbon(left,right,fade(body,.987*gain),tag)
	ribbon(edge,front,fade(light,.941*gain),tag+2,1)
	var end=mini(n,n-posmod(tag,2))
	draw_polyline(left.slice(1,end+1),fade(light,.828*gain),clampf(width*.128,.55,1.126))
	if width>3.1 and n>6:
		var cut:float=n-3-posmod(tag,2)
		var spine=left[cut].lerp(right[cut],.874)
		var nib=left[n-1].lerp(right[n-1],.617)
		splinter(spine,nib,.786,fade(dark,.764*gain))

func track_room(primary:bool,gain:float)->bool:
	if small or amount*gain<.099:return false
	if primary:
		if ink_left<1:return false
		ink_left-=1
	else:
		if ink_sides<1:return false
		ink_sides-=1
	ink_curves+=1
	return true

func ink_track(a:Vector2,m:Vector2,z:Vector2,w:float,dark:Color,body:Color,light:Color,gain:float,tag:int,primary:bool=true):
	var chord:Vector2=z-a
	var len2:float=chord.length_squared()
	if len2<20. or w<.54 or not track_room(primary,gain):return
	var span:float=chord.length()
	var n:int=5 if ink_short or not primary else clampi(6+floori(span/21.),8,16)
	var left:=PackedVector2Array()
	var right:=PackedVector2Array()
	left.resize(n+1)
	right.resize(n+1)
	var advance:float=1./n
	var pressure:float=.487+.111*randj(tag)
	var normal:Vector2=chord.orthogonal().normalized()
	var ab:=m-a
	var bc:=z-m
	for i:int in range(n+1):
		var u:float=i*advance
		var axis:Vector2=ab.lerp(bc,u)
		if axis.length_squared()>.123:normal=axis.orthogonal().normalized()
		var p:Vector2=a.lerp(m,u).lerp(m.lerp(z,u),u)
		var cut:float=sin(PI*u)
		var nib=w*cut*(pressure+u*.858)
		var drag:float=.123*sin(tag*1.39+u*13.4)
		left[i]=p+normal*(nib*(1.+drag))
		right[i]=p-normal*(nib*(.876+.152*sin(tag+i*1.87)))
	trail_edge(left,right,dark,body,light,gain,w,tag)

func ink_sweep(center:Vector2,r:float,tilt:float,start:float,span:float,w:float,dark:Color,body:Color,light:Color,gain:float,tag:int,primary:bool=true):
	if r<3.44 or w<.51 or absf(span)*r<6.33 or not track_room(primary,gain):return
	# Use the arena's slope for a ground trail and one for an upright object.
	var n:int=clampi(ceili(absf(span)*sqrt(r)*.84),7,15 if ink_short else 28)
	var left:=PackedVector2Array()
	var right:=PackedVector2Array()
	left.resize(n+1)
	right.resize(n+1)
	var aspect:Vector2=Vector2(1.,tilt)
	var weight:float=minf(w,r*.27)
	for i:int in range(n+1):
		var u:float=float(i)/n
		var axis:Vector2=Vector2.from_angle(start+span*u)*aspect
		var nib=weight*sin(u*PI)*(.48+.96*u)
		left[i]=center+axis*(r+nib*(.373+.108*sin(i+tag)))
		right[i]=center+axis*(r-nib*(1.18+.139*sin(i*1.73+tag)))
	trail_edge(left,right,dark,body,light,gain,weight,tag)

func ink_flick(a:Vector2,z:Vector2,w:float,c:Color,gain:float,tag:int,style:int=0):
	if ink_ends<=0 or amount*gain<.085 or a.distance_squared_to(z)<12. or w<.363:return
	ink_ends-=1
	brush(a,z,w,fade(c,gain),tag,style)

# Directional splashes break in two. Keep their shoulder away from the source.
# No random positions during freeze, no extra particles on the reduced path.
func divided_ink(p:Vector2,axis:Vector2,reach:float,c:Color,lit:Color,u:float,gain:float,tag:int):
	if small or ink_ends<1 or u>.91:return
	var stem=axis.orthogonal()
	var energy=1.-(1.-u)*(1.-u)
	for j in [-1.,1.]:
		var lean=axis*(.27+randj(tag+j)*.43)+stem*(j*.681)
		var loc=p+lean*reach*(.138+.981*energy)+Vector2.DOWN*reach*u*u*.224
		var wet=gain*(1.-smoothstep(.371,.917,u))
		ink_flick(p.lerp(loc,.36),loc,1.1+2.6*wet,c,.86*wet,tag+int(j),2)
		if ink_short:continue
		var nib=loc+lean*2.76
		splinter(loc-axis*2.8,nib,1.24,fade(lit,.99*wet))
		splinter(nib+lean*4.,nib+lean*7.,.847,fade(c,.87*wet),.65)
