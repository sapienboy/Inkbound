extends RefCounted
## Sixteen Blender poses for each of the first eighteen heirlooms. The release
## ornaments are drawn in the world pass. No part of the HUD is sampled or lit.
const FILM=preload("res://assets/gear/ancestral.png")
const SIZE=[78.,75.,71.,75.,74.,78.,73.,67.,71.,87.,67.,76.,69.,76.,74.,77.,73.,82.]
const FLOAT=[-44.,-65.,-47.,-58.,-43.,-51.,-48.,-59.,-58.,-45.,-37.,-44.,-43.,-52.,-56.,-56.,-57.,-44.]

func prop(f,id:int,at:Vector2,diameter:float,view:int,roll:float,k:float):
	if diameter<3. or k<.033 or not f.visible_point(at,diameter*.5):return
	f.draw_set_transform(at.round(),roll)
	f.draw_texture_rect_region(FILM,Rect2(Vector2.ONE*(-diameter*.5),Vector2.ONE*diameter),Rect2(posmod(view,16)*112,id*112,112,112),Color(Color.WHITE,k))
	f.draw_set_transform(Vector2.ZERO)

func fork(f,tip:Vector2,tail:Vector2,id:int,g:float,seed:int):
	var c=f.SPARKS[id]
	var v=tail-tip
	var z=v.orthogonal().normalized()
	var points=PackedVector2Array([tip])
	for j in range(1,7):points.append(tip.lerp(tail,j/7.)+z*(f.randj(seed+2.417*j)-.5)*v.length()*.29)
	points.append(tail)
	f.draw_polyline(points,f.fade(c[0],g),3.4)
	f.draw_polyline(points,f.fade(c[2],g),1.4)
	var q=points[4]
	f.splinter(q,q+z*13.+v*.25,1.44,f.fade(c[1],g))

func ceremony(f,id:int,b,at:Vector2,root:Vector2,front:Vector2,c:Array,t:float,u:float,k:float):
	var plane=Vector2(1.,f.d)
	var side=front.orthogonal()
	var spin=TAU*u
	var reach=35.+37.*sin(PI*u)
	var knot=sin(t*9.)*.5+.5
	match id:
		0:
			# Draw three narrow grooves from the open sword case.
			for i in range(-1,2):
				var z=at+Vector2(i*16.,-28.-12.*knot)
				f.burnish(at+Vector2(i*6.,-11.),z,1.779,c[1],f.WHITE,k)
				f.splinter(z,z+Vector2(i*9.,-22.),1.21,f.fade(c[2],k))
		1:
			var pulse=fmod(maxf(.0,t-.113),.207)/.207
			for j in 2:
				var orbit=(j*PI+spin*1.11)
				var dest=at+Vector2.from_angle(orbit)*Vector2(41.,18.)
				fork(f,at,dest,1,k*(1.-pulse*.648),j+floori(t*17.))
			if pulse<.429:
				fork(f,at,at-Vector2(12.,84.),1,(1.-pulse*2.17)*k,3+floori(t*22.))
				f.glint(at,23.*(1.-pulse),f.LILAC,k)
		2:
			for s in [-1.,1.]:
				var q=front.rotated(1.18*s)*reach
				var a=root-q
				var z=root+q
				f.splinter(a,z,3.5,f.fade(c[0],k))
				f.splinter(a.lerp(z,.09),z,1.39,f.fade(c[2],k))
				f.hollow_arc(root,reach,front.angle()+s*PI*.5+spin,1.72,5.9,c[1],f.WHITE,k,.83)
		3:
			var age=fposmod(maxf(.0,t-.104),.342)/.342
			for j in 3:
				var angle=j*TAU/3.+spin*.42
				var r=21.+76.*age
				f.hollow_arc(at+Vector2(0.,age*52.),r,angle,1.478,2.74*(1.-age),f.GOLD,f.PALE,k*(1.-age),.303)
				var end=at+Vector2.from_angle(angle)*plane*(26.+age*17.)+Vector2(0.,33.*age)
				f.glint(end,4.6,c[2],k)
		4:
			var mouth=at+front*11.-Vector2(0.,6.)
			for j in 5:
				var shift=fmod(t*2.94+j*.2,1.)
				var vec=front.rotated((j-2)*.142)+Vector2(0.,-.262*sin(PI*shift))
				var tongue=mouth+vec*shift*76.
				f.flame_tip(tongue,-vec*28.,7.*(1.-shift)+1.,k,j*.517+t)
				f.glint(tongue,4.,c[2],k*(1.-shift))
		5:
			for j in 8:
				var a=PI*j*.25+spin*.217
				var q=Vector2.from_angle(a)
				f.splinter(at+q*24.,at+q*(33.+sin(3.*spin+j)*6.),2.039,f.fade(f.ICE,k))
				if j%2==0:f.burnish(root+q*47.*plane,root+q*68.*plane-Vector2(0.,26.+8.*knot),3.29,c[1],c[2],k)
		6:
			for j in range(-2,3):
				var q=fposmod(t*2.65+j*.13,1.)
				var nose=at+Vector2(j*16.-19.,-104.)*q
				f.burnish(nose+Vector2(-j*4.+5.,29.),nose,1.92,f.GOLD,f.WHITE,k*(1.-q*.78))
				f.splinter(nose+Vector2(-2.,7.),nose-Vector2(0.,5.),2.77,f.fade(f.WHITE,k))
		7:
			for j in 3:
				var theta=spin*2.54+TAU*j/3.
				var q=Vector2.from_angle(theta)
				var pos=at+q*Vector2(42.,19.)
				f.ellipse(at,42.,.452,f.fade(f.MINT,k),1.5,theta-1.23,theta,10)
				f.draw_circle(pos,4.27,f.fade(f.LAGOON,k))
				f.draw_circle(pos-Vector2(1.,1.),3.31,f.fade(f.ICE,k))
				f.glint(pos-Vector2(1.,2.),4.,f.WHITE,k)
		8:
			for j in 4:
				var offset=Vector2.from_angle(spin*.219+j*TAU*.25)*plane
				var p=root+offset*reach
				var amt=fposmod(t*1.5+j*.232,1.)
				f.splinter(p-Vector2(0.,77.*amt),p,5.34,f.fade(f.NIGHT,k*(1.-amt)))
				f.splinter(p-Vector2(-2.,58.*amt),p,1.38,f.fade(f.GOLD,k*(1.-amt)))
				f.ellipse(p,14.*amt,.44,f.fade(f.GOLD,k*(1.-amt)),1.)
		9:
			var a=front.angle()+spin*1.213
			for j in 2:f.hollow_arc(root,reach+17.*j,a+j*PI,2.348,11.44-5.*j,f.RED,f.PALE,k,.779)
		10:
			for j in 3:
				var dir=front.rotated((j-1)*.738)
				var angle=dir.angle()
				var space=fposmod(t*.787+j*.233,1.)
				var pt=at+dir*(33.+84.*space)+Vector2(0.,-sin(PI*space)*21.)
				f.feather(pt,dir,.853+.51*space,.347+sin(15.*t+j))
				f.splinter(at,pt,1.41,f.fade(f.GOLD,k*.65))
		11:
			for i in 4:
				var a=front.angle()-1.016
				var r=42.+i*13.+knot*7.
				f.hollow_arc(root,r,a,2.029,6.-i,c[1],c[2],k*(1.-i*.109),.81)
				var leaf=Vector2.from_angle(a+1.02*sin(i*3.+spin)+1.046)
				var pt=root+leaf*Vector2(1.,.81)*r
				f.splinter(pt,pt+leaf.orthogonal()*13.,2.,f.fade(f.WHITE,k))
		12:
			for j in 8:
				var v=Vector2.from_angle(j*TAU/8.+spin*.549)*plane
				var pt=root+v*reach
				var tail=v*17.-Vector2(0.,6.)
				f.splinter(pt-tail,pt+tail,5.6,f.fade(f.BERRY,k),.58)
				f.splinter(pt,pt+tail,3.77,f.fade(f.HOT,k),.44)
				f.splinter(pt-tail,pt+tail*.5,1.33,f.fade(f.PALE,k),.69)
		13:
			for j in 2:
				var a=spin*.917+PI*j
				var end=root+Vector2.from_angle(a)*plane*reach
				f.chain_link(at,end,k,true)
				f.glint(end,8.,f.GOLD,k)
		14:
			for j in range(-2,3):
				var span=Vector2(reach,0.)
				var q=root+Vector2(.0,j*reach*.213)
				f.draw_line(q-span,q+span,f.fade(f.INK,k*.55),1.)
				q=root+Vector2(j*reach*.48,.0)
				f.draw_line(q-Vector2(0.,reach*.426),q+Vector2(0.,reach*.426),f.fade(f.INK,k*.62),1.)
				var mid=q+Vector2(.0,(1 if j%2 else -1)*reach*.213)
				f.draw_circle(mid,5.55,f.fade(f.INK,k))
				f.draw_circle(mid-Vector2(.8,.8),4.54,f.fade(f.PAPER if j%2 else f.NIGHT,k))
				f.glint(mid-Vector2(2.1,2.6),2.4,f.WHITE,k)
		15:
			for j in 14:
				var v=f.randj(j*2.+83.)
				var s=fposmod(t*.74+j*.272,1.)
				var point=at.lerp(root,s)+front*reach*1.4*s+side*18.*sin(6.*s+j*.47)
				f.splinter(point,point+side*12.*(v-.5)-front*14.*s,1.67+v*1.96,f.fade(f.INK,k*(1.-s)))
		16:
			for i in 8:
				var theta=i*PI*.25+spin*1.817
				var v=Vector2.from_angle(theta)*plane
				var end=at+v*49.
				f.splinter(at+v*21.,end,1.361,f.fade(f.GOLD,k))
				f.splinter(end,end+Vector2(.0,9.+6.*knot),1.461,f.fade(f.ORANGE,k))
		17:
			for i in range(-2,3):
				var q=at+side*i*4.321
				var pluck=5.7*sin(t*38.1+i*2.83)
				f.draw_polyline(PackedVector2Array([q-front*48.,q+side*pluck,q+front*57.]),f.fade(f.MINT if i%2 else f.PALE,k),1.15)
				f.glint(q+side*pluck,2.54,c[2],k)

func show(f):
	var b=f.b
	var id=b.ultimate_id
	if b.ultimate<=.0 or id<0 or id>=18:return
	var elapsed=1.64-b.ultimate
	var u=elapsed/1.64
	var cascade=b.volley.size()>2
	var ready=smoothstep(.0,.126,u)
	var k=ready*(1.-smoothstep(.67,.993,u))
	if k<.062:return
	var front=Vector2(cos(b.primary_angle),-sin(b.primary_angle)*f.d).normalized()
	var side=1. if front.x<.0 else -1.
	var root=f.project(b.p if id in [5,9,11,16] else b.origin,.43)
	var c=f.SPARKS[id]
	var size=SIZE[id]*(.657 if cascade else .793 if f.small else 1.)
	var hover=0. if f.small else sin(PI*u)
	var at=root+Vector2(side*(34.+4.*hover),FLOAT[id]-7.*hover)
	if id in [1,5,16]:at.x=root.x-side*12.
	if id==9:at=root+front.rotated(-.947+2.712*u)*57.-Vector2(0.,24.)
	if id==12:at.y+=21.
	var tilt=.0 if f.small else (-.177*side*hover)
	at=at.lerp(root-Vector2(0.,17.),(1.-ready)*.66)
	var view=0 if f.small else roundi(u*15.)
	f.glow(at,size*.756,size*.678,c[1],k*.562)
	if not f.small:
		# A fast cascade has less than a quarter second for a gesture.
		if not cascade or id in [0,1,3,5,7,11,14,17]:
			ceremony(f,id,b,at,root,front,c,elapsed,u,k*(.69 if cascade else .94))
	prop(f,id,at,size*(.82+.18*ready),view,tilt,k)
	if not f.small and u<.43:f.glint(at-Vector2(size*.197,size*.19),7.8,c[2],k)
