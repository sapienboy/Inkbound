extends "res://scripts/ember.gd"
## Draw threats above allied ink in final screen coordinates. The mask that
## clears the sword arm must never erase the last part of an incoming attack.
const Wash=preload("res://scripts/enemy_wash.gd")
const Wild=preload("res://scripts/wild_marks.gd")
var lanes=0
var shots=0
var grounded=0
var patrol=preload("res://scripts/patrol_ink.gd").new()

func _ready():
	prepare_strokes()
	var cover=ShaderMaterial.new()
	cover.shader=preload("res://shaders/threat_cover.gdshader")
	material=cover

func set_frame(hill,game,reduced:bool=false):
	super.set_frame(hill,game,reduced)
	if not b:
		patrol.reset()
		return
	var canvas=get_global_transform_with_canvas()
	var lift=sin(game.ultimate/1.64*PI)*.47
	material.set_shader_parameter("crown_px",canvas*project(game.p,2.44+lift))
	material.set_shader_parameter("feet_px",canvas*project(game.p))

func _draw():
	lanes=0
	shots=0
	grounded=0
	if not view or not b or b.ended:
		patrol.reset()
		return
	amount=1.
	patrol.underpaint(self)
	field.danger(self)
	Wild.draw(self)
	patrol.draw(self)
	RidgeArt.danger(self)
	for w in b.warnings:
		if not w.owner.alive or w.owner.stun>.0:continue
		var u=clampf((w.age-lag)/w.life,.0,1.)
		match w.kind:
			b.SLAM:slam(w,u)
			b.FEATHER:feathers(w,u)
			_:charge(w,u)
	for m in b.missiles:missile(m)
	for v in b.active:
		if not v.alive or v.leap<=.0:continue
		if v.hunt<0:
			patrol.rush(self,v)
			continue
		var at=project(v.pos)
		var dir=Vector2(cos(v.yaw),-sin(v.yaw)*d).normalized()
		Wash.cut(self,at-dir*24.,at+dir*4.,4.22,INK,RED,ORANGE,.91,v.id)
		ellipse(at,v.bite_reach*pp,d,PALE,1.3,.0,TAU,24)

func slam(w,u:float):
	var center=project(w.p)
	var r=(w.r+.181)*pp
	if not visible_point(center,r+6.):return
	grounded+=1
	var hot=w.life-w.age<=.21
	var seed=w.owner.id
	var tone=PALE if hot else HOT
	var n=clampi(ceili(r*.521),28,58)
	var outer=PackedVector2Array()
	var inner=PackedVector2Array()
	var clock=PackedVector2Array()
	for i in n+1:
		var ray=Vector2.from_angle(TAU*i/n)*(w.r+.181)
		outer.append(project(w.p+ray))
		inner.append(center)
		clock.append(project(w.p+ray*u))
	strip(inner,outer,fade(RED,.177 if hot else .106))
	Wash.hem(self,outer,inner,1.,tone,seed,hot)
	if u>.052:Wash.curl(self,clock,WHITE if hot else ORANGE,seed,.918,1.881)
	# A claw print runs into the drop. Its front moves with the same
	# clock as the warning, leaving the player's feet unobscured.
	var dir=Vector2(.537,-.84)
	var side=dir.orthogonal()
	var nib=minf(1.,r/49.)
	for i in [-1,0,1]:
		var root=center+side*(i*7.2*nib)
		var from=root-dir*(9.5-abs(i)*3.)*nib
		var tip=root+dir*(5.3+3.1*u)*nib
		Wash.cut(self,from,tip,2.512*nib,BERRY,RED,tone,.937,seed+i,1.27)
	if hot and not small:glint(center,4.931,HOT,.69,-.78)

func crest(v,u:float):
	# Only members of the coordinated pack carry this split red pennant.
	if v.hunt<0:return
	var x=project(v.pos,v.eye+.85)
	if not visible_point(x):return
	var left=x+Vector2(-5.6,-6.6)
	var right=x+Vector2(5.6,-6.6)
	var bottom=x+Vector2(0.,3.)
	var line=PackedVector2Array([left,bottom,right])
	draw_polyline(line,INK,4.1)
	draw_polyline(line,HOT,2.4)
	draw_line(left.lerp(bottom,u),right.lerp(bottom,u),PALE,1.28)

func chevron(at:Vector2,dir:Vector2,reach:float,c:Color):
	var side=dir.orthogonal()
	var points=PackedVector2Array([at-(dir+side)*reach,at,at-(dir-side)*reach])
	draw_polyline(points,INK,3.4)
	draw_polyline(points,c,1.66)

func charge(w,u:float):
	var v=w.owner
	var radius=b.rush_radius(v,w.r)
	var start=project(v.pos)
	var dest=project(w.p)
	var axis=dest-start
	if axis.length_squared()<1.:return
	var near=w.life-w.age<=(.29 if v.hunt>=0 else .21)
	var hand=v.hunt>=0
	var dir=axis.normalized()
	var tip=PALE if near else ORANGE
	# The projected ellipse caps are part of the damage volume.
	var offset=v.pos.direction_to(w.p).orthogonal()*radius
	var width=absf(dir.cross(project(v.pos+offset)-start))
	Wash.lane(self,v.pos,w.p,radius,u,1.,near,v.id,hand)
	Wash.write(self,start,dest,width,u,1.,near,v.id)
	var span=clampf(axis.length()*.08,2.39,5.15)
	var nib=dest-dir*1.36
	for sign_side in [-1.,1.]:
		var shoulder=nib-dir*span*1.419+dir.orthogonal()*sign_side*span
		splinter(shoulder,nib,span*.492,BERRY,.612)
		splinter(shoulder+(nib-shoulder)*.084,nib,span*.243,tip,.477)
	crest(v,u)
	patrol.charge(self,w,u)
	lanes+=1

func feathers(w,u:float):
	if patrol.spray(self,w,u):
		lanes+=1
		return
	var v=w.owner
	var pos=view.beasts.anchors.get(v.id,project(v.pos,1.56))
	var spread=w.number
	var delta=w.p-v.pos
	if delta.length_squared()<.01:return
	var tint=PALE if w.life-w.age<=.21 else ORANGE
	var raised=1.56+view.world.terrain(v.pos)
	for i in spread:
		var dir=delta.normalized().rotated((i-(spread-1)*.5)*.195)
		var length=minf(17.,delta.length()+1.13)
		var target=v.pos+dir*length
		var z=raised-.837*length/(10.986+minf(3.,b.ferocity*.893))
		var end=project(target,maxf(.784,z-view.world.terrain(target)))
		if pos.distance_squared_to(end)<1.:continue
		Wash.flight(self,pos,end,tint,v.id+i,patrol.narrow)
		if i==floori(spread*.5):chevron(pos.lerp(end,.23+.51*u),pos.direction_to(end),3.2,tint)
	var size=.78 if v.species>0 else 1.
	ellipse(pos,(7.+3.*(1.-u))*size,1.,BERRY,2.25,.0,TAU,18)
	ellipse(pos,(7.+3.*(1.-u))*size,1.,tint,1.06,-PI*.5,-PI*.5+TAU*u,18)
	if not small:glint(pos,(7.+u*4.)*size,HOT,.86,0.)
	crest(v,u)
	lanes+=1

func missile(m):
	var end=project(m.p,m.z-view.world.terrain(m.p))
	if not visible_point(end,38.):return
	shots+=1
	var dir=Vector2(cos(m.angle),-sin(m.angle)*d).normalized()
	var imminent=b.p.distance_squared_to(m.p)<16. and (b.p-m.p).dot(m.vec)>0.
	var foot=project(m.p)
	# The rings indicate the actual ground collision while the barb is in flight.
	if imminent:
		ellipse(foot,.568*pp,d,INK,2.53,.0,TAU,18)
		ellipse(foot,.568*pp,d,HOT,1.24,.0,TAU,18)
	if patrol.missile(self,m,end,dir) or Wild.missile(self,m,end,dir):return
	if not small:glow(end,12.,11.,HOT,.48)
	var tail=end-dir*24.
	var normal=dir.orthogonal()
	# Cinnabar feather with split vanes. The ivory point, not the fading
	# tail, sits on the same projected position used by collision.
	splinter(tail-dir*4.,end+dir*4.,5.42,INK,.67)
	splinter(tail-dir*3.,end+dir*3.,4.25,RED,.68)
	for side in [-1.,1.]:
		for index in 3:
			var root=end-dir*(8.7+4.51*index)
			var vane=root-dir*(7.61-index*.74)+normal*(side*(4.55-.71*index))
			splinter(vane,root+2.*dir,2.21,BERRY,.54)
			splinter(vane,root+1.5*dir,1.11,ORANGE if index==0 else HOT,.63)
	splinter(tail,end+dir*3.,1.25,WHITE,.82)
	splinter(end-dir*8.5,end+dir*3.7,3.72,INK,.61)
	splinter(end-dir*8.,end+dir*3.1,2.91,HOT,.61)
	splinter(end-dir*5.,end+dir*2.8,1.84,WHITE,.58)
