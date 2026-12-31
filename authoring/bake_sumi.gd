extends SceneTree
## Bake the three pigments at authoring time. No per-frame noise or RGB tint.
## godot --headless --path kunlun --script ../authoring/bake_sumi.gd

const WIDTH=320
const BAND=48
const VARIANTS=4

func _initialize():
	var out=Image.create(WIDTH,BAND*VARIANTS*3,false,Image.FORMAT_RGBA8)
	out.fill(Color(1,1,1,0))
	var r=RandomNumberGenerator.new()
	r.seed=706151
	for row in VARIANTS*3:
		var mode=floori(row/float(VARIANTS))
		var phi=r.randf_range(.0,TAU)
		var tuft=[]
		# Bristles share pressure but split into shorter individual trails.
		for i in (23 if mode==2 else 46):
			var off=pow(r.randf(),.9)*(-1. if i%2==0 else 1.)
			var weight=r.randf_range(.035,.133) if mode!=1 else r.randf_range(.08,.22)
			tuft.append([off,r.randf_range(.0,.32)*(absf(off)+.31),
				1.-r.randf_range(.0,.25)*absf(off),weight,r.randf_range(.0,TAU),r.randf_range(.45,1.)])
		for x in range(2,WIDTH-2):
			var u=(x-1.)/(WIDTH-3.)
			var envelope=pow(sin(PI*pow(u,.805+.121*(row%4))),.72 if mode==1 else .56)
			var center=(.046*sin(phi+u*TAU)+.032*cos(u*13.-phi))*envelope
			var pressure=envelope*(.83-.29*u+.066*sin(u*8.+phi))
			var alpha=PackedFloat32Array()
			alpha.resize(BAND)
			for strand in tuft:
				if u<strand[1] or u>strand[2]:continue
				var wet=sin((u-strand[1])*PI/(strand[2]-strand[1]))
				var drift=sin(u*13.+strand[4])*.043+sin(u*51.+strand[4])*.012
				var at=(center+(strand[0]+drift)*pressure+1.)*(BAND*.5)
				var width=(.18+strand[3]*BAND*.5*pressure)*pow(wet,.28)
				for y in range(maxi(1,floori(at-width)),mini(BAND-1,ceili(at+width)+1)):
					var dist=absf(y+.5-at)
					var ink=clampf((width+.66-dist)*1.44,.0,1.)*strand[5]
					alpha[y]+=ink*(1.-alpha[y])
			for y in range(1,BAND-1):
				var v=absf((y+.5)*2./BAND-1.-center)
				var core=clampf((pressure*(.75 if mode==1 else .32)-v)*22.+.4,.0,1.)
				var value=alpha[y]
				var fleck=r.randf()
				if mode!=2:value=maxf(value,core*(1. if mode==1 else .87))
				if fleck<.035 and mode!=1:value*=.44
				if mode==2:value=clampf((value-.24)*1.61,.0,1.)
				var tone=roundf(value*7.)/7.
				if tone>0.:out.set_pixel(x,row*BAND+y,Color(1.,1.,1.,tone))
	var result=out.save_png("res://assets/swordplay/sumi_trails.png")
	if result==OK:print("Baked 12 ink strokes: ",out.get_size())
	quit(result)
