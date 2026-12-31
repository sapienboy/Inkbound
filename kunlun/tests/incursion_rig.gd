extends "res://tests/yao_rig.gd"
## Offline performance for 37…60. Blender parts are articulated in their
## own joint spaces. Root height is solved from the moving feet, never
## from an opening jaw, a cloak, a blade tip or the end of a banner.
const Cast=preload("res://scripts/incursion.gd")
var impact=.0
var follow=.0
var moving=.0
var exert=.0
var twist=.0
var beat=.0
var hit=.0
var is_run=false

func floor_points(id:String,verts:PackedVector3Array):
	if type==Cast.JELLY and not id.begins_with("arm"):return
	if type!=Cast.JELLY and not id.begins_with("foot") and not (type==Cast.APE and id.begins_with("hand")):return
	super.floor_points(id,verts)

func animate(a:float,clip:String,u:float)->Dictionary:
	pose={}
	angles.clear()
	variant=1 if clip.ends_with("2") else 2 if clip.ends_with("3") else 0
	if variant:clip=clip.left(-1)
	progress=u
	is_run=clip=="run"
	moving=1. if is_run else .0
	phase=u*TAU if is_run else .0
	stride=sin(phase)
	sway=cos(phase)*moving
	beat=(.5-.5*cos(2.*phase))*moving
	var release=smoothstep(.74,1.,u)
	wind=smoothstep(.0,.763,u)*(1.-.421*release) if clip=="wind" else .0
	impact=(.87+.13*sin(u*PI*2.))*(1.-smoothstep(.14,.993,u)) if clip=="act" else .0
	hit=sin(smoothstep(.0,.986,u)*PI) if clip=="act" else .0
	strike=impact+.187*hit
	follow=sin(clampf(.19+u*1.21,.0,1.)*PI) if clip=="act" else .0
	hurt=sin((.19+.767*u)*PI) if clip=="hurt" else .0
	rebirth=sin((.081+.892*u)*PI) if clip=="flare" else .0
	exert=wind-strike
	twist=.114*stride+.217*hurt
	leap=.0
	lo=INF
	root_shift=Vector3(-.111*hurt,.0,.0)
	match type:
		Cast.HEDGEHOG:ice_spines()
		Cast.RAM:horn_run()
		Cast.GLIDER:canopy()
		Cast.SHOOT:bamboo()
		Cast.KILN:crackle()
		Cast.DRAGONFLY:embers()
		Cast.LOTUS:leaf_turn()
		Cast.CARP:surge()
		Cast.SCORPION:sting()
		Cast.OWL:chime()
		Cast.PUPPET:sleeve_dance()
		Cast.TAPIR:dream()
		Cast.SABER:plum_cut()
		Cast.APE:wind_grip()
		Cast.BOAR:kiln_charge()
		Cast.JELLY:sea_curtain()
		Cast.YAKSHA:lightning_spear()
		Cast.MIRROR:glass()
		Cast.STAG:white_stag()
		Cast.PEACOCK:train()
		Cast.TAOTIE:furnace()
		Cast.TURTLE:barge()
		Cast.BULL:drumline()
		Cast.SUN:halo()
		_:assert(false,"Missing pose "+str(type))
	var spin=orient(a,.0,.0)
	for id in parts:joint(id)
	if is_inf(lo):
		assert(type in Cast.SKY or type==Cast.JELLY,"Missing contact "+str(type))
		lo=.0
	for id in pose:
		var xf:Transform3D=pose[id]
		xf.origin.y+=leap-lo
		pose[id]=Transform3D(spin*xf.basis,spin*xf.origin)
	return pose

func four_legs(length:float,crouch:float=.0,rear:float=.0):
	for f in SIDES:
		for side in SIDES:
			var step=phase+.21*f
			var foot=sin(step)*f*side*moving
			var up=maxf(.0,cos(step)*f*side)*moving
			var rake=foot*length+.189*exert*f
			if f==1:rake+=rear
			else:rake-=.123*rear
			var lift=length*.38*up+crouch+(.16*rear if f==1 else .0)
			control("foot%d_%d"%[f,side],.031*foot,rake,side*(.027*stride+.182*crouch),Vector3(.0,lift,.0))

func two_legs(strength:float,lower:float=.0,press:float=.0):
	for side in SIDES:
		var gait=stride*side
		var lift=maxf(.0,sway*side)
		var advance=strength*gait+press*side
		control("foot"+str(side),.063*side*exert,advance,side*lower*.38,Vector3(.058*gait,lower+lift*strength*.41,.0))

func ice_spines():
	leap=.063*beat
	control("core",.073*stride,-.186*wind+.113*strike+.267*hurt,twist*.63)
	four_legs(.39,.071*wind)
	control("head",-.13*stride,.112*sway-.163*wind+.171*strike-.196*hurt)
	control("crown",.0,-.364*wind-.726*strike+.053*beat+.129*hurt,.078*stride)
	for s in SIDES:control("quill"+str(s),s*(.121*wind-.312*strike),-.238*wind-.518*strike,s*(.213*wind+.433*strike-.137*hurt))

func plum_cut():
	two_legs(.48,.184*wind+.081*impact,.285*exert)
	root_shift.x+=.273*strike-.172*wind
	control("core",-.143*stride+.461*wind-.526*strike,.053*beat+.074*wind-.173*strike+.263*hurt,.137*twist)
	control("head",.196*stride-.37*wind+.421*strike,-.081*wind+.103*strike-.137*hurt)
	control("tail",-.241*stride-.593*wind+.661*follow,-.19*beat-.341*wind-.168*strike,twist)
	for s in SIDES:
		var side=str(s)
		var cut=impact if s==1 else follow
		control("arm"+side,-s*.194*wind-s*.851*cut+.137*stride,s*(.179*stride-.213*wind)+.577*wind-.2*cut,.246*s*exert)
		control("blade"+side,s*(.684*wind-.892*cut),.095*s*sway+.372*wind-.42*cut,.382*s*exert)

func white_stag():
	var toss=1. if variant==0 else .35 if variant==1 else .68
	var rise=.373*wind if variant==2 else .112*wind
	var turn=.463*exert if variant==1 else .0
	leap=.134*beat+.136*rebirth
	root_shift.x+=.245*strike-.219*wind
	control("core",.058*stride+turn,rise+.213*rebirth-.181*strike+.182*hurt,.1*stride-.244*turn)
	four_legs(.352,.176*wind+.149*strike,rise+.494*rebirth)
	control("head",-.098*stride+.48*turn,.066*beat+.229*wind*toss-.394*strike*toss+.339*rebirth-.197*hurt,.061*stride+turn*.59)
	control("jaw",.0,-.166*wind-.26*strike-.437*rebirth)
	control("tail",.29*stride-.322*wind+.546*follow,.133*sway-.244*exert-.396*rebirth)
	control("tip",.51*sway-.442*wind+.53*hit,.241*stride-.17*wind+.261*follow)
	for s in SIDES:
		control("mane"+str(s),s*(-.162*wind+.349*strike+.417*rebirth),.125*beat-.22*follow,s*(.16*exert+.127*rebirth))

func horn_run():
	four_legs(.487,.094*wind,.126*strike)
	leap=.092*beat
	control("core",.052*stride,.103*stride+.118*wind-.149*strike+.223*hurt,.672*twist)
	control("head",.081*sway,-.083*sway+.172*wind-.318*strike-.119*hurt,.094*follow)
	control("tail",.122*stride,-.336*beat-.44*strike+.146*wind)

func canopy():
	leap=.128*beat+.153*wind-.247*impact
	control("core",.094*stride,.063*stride+.251*wind-.411*impact+.271*hurt,.217*sway+.336*exert)
	control("head",-.084*stride,.095*sway-.186*wind+.266*impact)
	control("tail",.324*stride-.411*exert,-.316*sway+.548*wind-.651*impact)
	for s in SIDES:control("wing"+str(s),.189*exert*s,.0,s*(.261*stride-.386*wind+.371*impact+.523*hurt))

func bamboo():
	two_legs(.376,.137*wind)
	var spring=sin(progress*PI*3.)*strike
	leap=.087*beat+.141*impact
	control("core",twist,-.163*stride-.269*wind+.273*strike,.193*sway-.317*hurt)
	control("head",-.224*stride,.166*wind-.261*strike)
	control("sprout",.307*stride,.255*beat-.528*exert-.193*spring,.22*twist)
	for s in SIDES:
		control("arm"+str(s),s*.12*stride,.388*s*stride-.471*wind+.964*strike+.321*s*spring,s*(.226*exert-.124*beat))

func crackle():
	two_legs(.463,.115*wind)
	leap=.126*beat+.227*strike
	control("core",twist,.143*stride-.136*wind+.277*impact+.393*hurt,.17*stride+.33*hurt)
	var pressure=wind*sin(5.*PI*progress)
	control("lid",.113*stride-.45*impact,.074*beat+.137*pressure-.374*strike,.342*follow,Vector3(.0,.03*beat+.036*wind+.249*impact,.0))
	control("fuse",.163*sway,-.353*stride+.484*pressure+.638*strike,.421*wind-.278*follow)
	for s in SIDES:control("arm"+str(s),-.18*s,.523*stride*s+.243*wind+.631*impact,s*.63*strike)

func embers():
	control("core",.183*stride,.116*sway+.183*wind-.226*strike+.36*hurt,.17*stride-.29*follow)
	control("head",-.159*stride,-.11*wind+.197*strike)
	control("tail",.169*stride,-.182*stride-.374*wind+.572*impact)
	control("tip",.154*sway,-.176*cos(phase-.611)*moving-.369*wind+.369*follow)
	for f in SIDES:
		for s in SIDES:
			var flutter=.527*sin(2.*phase-.518*f)*moving+.553*wind-.428*impact
			control("wing%d_%d"%[f,s],s*.08*flutter,f*.113*flutter,s*(flutter-.196*hurt))

func leaf_turn():
	two_legs(.358,.104*wind)
	leap=.074*beat+.113*strike
	control("core",.173*stride-.362*wind+.419*strike,-.072*beat-.103*strike+.262*hurt,.103*stride)
	control("head",-.107*stride+.146*exert,.114*wind)
	control("leaf",.267*sway-.794*wind+1.043*strike,.168*sway+.224*wind-.271*strike,.189*stride+.216*follow)
	for s in SIDES:control("arm"+str(s),s*(.371*wind-.398*strike),.43*stride*s+.264*wind+.244*strike,-s*.592*impact)

func surge():
	var sweep=sin(TAU*progress+.67)*impact
	control("core",.201*stride-.451*wind+.391*sweep,.172*sway+.269*exert+.297*hurt,.39*stride+.805*wind-.857*impact)
	control("head",-.232*stride+.227*exert,-.221*wind+.136*hit)
	control("tail",-.578*stride-.432*wind+.821*sweep,.126*sway-.193*wind)
	control("tip",-.618*sin(phase-1.21)*moving+.823*follow,.258*sway+.28*exert)
	for s in SIDES:control("wing"+str(s),s*.176*exert,.147*stride,-s*(.452*sway+.41*strike))

func sting():
	control("core",.071*stride,-.062*beat-.144*wind+.083*impact+.25*hurt,.051*stride)
	for s in SIDES:
		for h in 4:
			var phase_diff=phase+PI*h
			var scuttle=sin(phase_diff)*s*moving
			var lift=maxf(.0,cos(phase_diff)*s)*moving
			control("foot%d_%d"%[h,s],s*.266*scuttle,.065*exert,-s*.114*lift,Vector3(.026*scuttle,.074*lift+.047*wind,.0))
		control("arm"+str(s),s*(.283*wind-.341*strike),.213*wind-.132*strike+.096*s*stride)
	control("tail",.127*stride,.283*wind-.569*impact,.119*sway)
	control("tip",-.156*stride,.399*wind-.697*impact,.174*follow)

func chime():
	var toll=sin(progress*TAU+.42)*strike
	control("core",.067*sway,.114*stride-.143*wind+.142*strike,.081*sway-.281*hurt)
	control("head",.428*stride-.154*wind,.261*wind-.273*strike,.132*exert)
	control("bell",.0,.21*stride-.379*wind+.657*toll,.207*sway+.154*follow)
	control("tail",.166*stride,.224*beat-.12*wind+.296*strike)
	for s in SIDES:control("wing"+str(s),-.092*stride*s,.081*stride,s*(.721*stride-.879*wind+.701*impact+.317*hurt))

func sleeve_dance():
	two_legs(.41,.118*wind,.241*exert)
	var cut=sin(PI*(progress+.233))*strike
	control("core",.198*stride-.592*wind+.89*cut,-.122*strike+.181*hurt,.16*stride+.27*exert)
	control("head",-.233*stride+.356*wind-.389*cut,.136*sway-.139*wind)
	control("tail",.517*stride-.337*exert,.196*beat-.341*follow)
	for s in SIDES:
		var forward=impact if s==1 else follow
		control("arm"+str(s),s*(.387*wind-.957*forward),s*(.369*stride+.486*exert)+.24*wind,.159*stride+.314*s*wind)
		control("sleeve"+str(s),s*(.419*wind-.49*follow),.229*sway+.431*impact-.434*follow,s*(.272*stride-.611*cut))

func dream():
	four_legs(.384,.087*wind)
	control("core",.074*stride,.114*sway+.124*wind-.144*strike,.081*stride+.311*hurt)
	control("head",-.131*stride,.142*sway+.306*wind-.242*strike)
	control("nose",.189*sway,.132*stride+.472*wind-.441*impact,.131*follow)
	control("tail",.377*stride,.107*sway-.33*wind+.17*hit)

func wind_grip():
	# Long knuckles take the load opposite the planted foot.
	two_legs(.481,.101*wind+.064*impact,-.178*wind)
	root_shift.x+=.13*strike-.117*wind
	control("core",.119*stride,.047*beat+.269*wind-.189*impact+.226*hurt,.089*stride+.183*hurt)
	control("head",-.113*stride,.114*beat-.229*exert-.111*hurt)
	control("tail",.381*stride-.173*impact,.127*sway-.384*wind+.129*strike)
	for s in SIDES:
		var key=str(s)
		var drag=-.339*stride*s
		var reach=.914*wind+.141*impact-.132*follow
		var lift=maxf(.0,-s*sway)*.266+.111*follow
		control("arm"+key,s*(.16*wind-.522*strike),drag+reach,s*(-.191*wind+.121*strike),Vector3(.0,lift,.0))
		control("hand"+key,s*(-.134*exert),-.51*drag+.169*wind-.262*impact,.23*s*exert)

func kiln_charge():
	leap=.146*beat
	control("core",.051*stride,.097*stride+.132*wind-.151*impact+.222*hurt,.081*stride+.153*hurt)
	four_legs(.452,.149*wind,.114*impact)
	control("head",-.087*stride,.036*sway+.111*wind-.176*strike+.18*follow)
	control("kiln",.115*stride,-.071*stride-.064*wind+.143*follow,-.093*stride-.152*hurt)
	control("tail",.377*stride,.198*sway-.341*exert)

func sea_curtain():
	var swell=Vector3(1.+.103*wind-.14*impact,1.-.187*wind+.21*impact,1.+.103*wind-.14*impact)
	control("core",.112*stride-.32*wind+.298*strike,.033*stride-.071*strike,.107*sway+.18*hurt)
	control("hood",.0,.036*beat,.0,Vector3(.0,.148*beat+.116*wind-.093*impact,.0),swell)
	control("bell",.265*wind,.17*sway-.317*strike,.178*stride+.26*follow)
	for s in SIDES:
		var wave=sin(phase-.641)*moving
		control("arm"+str(s),.184*stride*s,.141*wave*s+.222*exert,-s*(.156*sway+.423*wind+.108*strike))
		control("veil"+str(s),s*(.117*wave+.136*wind),.197*stride*s-.424*follow,s*(.329*sway-.171*impact))

func lightning_spear():
	two_legs(.422,.11*wind+.17*strike,.213*exert)
	root_shift.x+=.283*impact-.073*wind
	control("core",-.092*stride-.268*wind+.307*strike,.048*beat+.107*wind-.246*strike+.196*hurt,.087*stride-.054*wind)
	control("head",.162*stride+.205*wind-.276*strike,-.052*beat-.108*wind+.171*strike)
	control("tail",.322*stride+.347*exert,.152*sway-.084*wind+.293*follow,.096*stride)
	for s in SIDES:
		var key=str(s)
		var stab=(.834*impact+.166*follow) if s==1 else (.524*impact+.476*follow)
		control("arm"+key,s*(.217*wind-.146*stab),s*(.278*stride-.157*wind)+.409*wind+.241*stab,-s*.166*exert)
		control("blade"+key,s*(.114*stride-.179*stab),.158*wind-.881*stab-.117*s*stride,.161*s*exert)

func glass():
	two_legs(.325,.112*wind,.098*exert)
	root_shift.x+=.151*impact-.084*wind
	control("core",.092*stride+.437*wind-.342*impact,.056*beat+.131*wind-.194*impact+.255*hurt,.11*stride-.111*follow)
	control("head",-.201*stride-.351*wind+.218*strike,.136*wind-.167*impact,.092*follow)
	# Keep both palms on the brass frame as the inner mirror turns.
	control("wheel",.0,.0,.114*sway+.957*wind-2.167*strike,Vector3(.177*strike,.034*wind,.0))
	for s in SIDES:control("arm"+str(s),-.083*s*impact,.077*wind,.0,Vector3(.12*strike,.0,.0))

func train():
	var bank=.429*exert if variant==2 else .0
	var lunge=.367*exert if variant==1 else .163*exert
	two_legs(.343,.128*wind,.062*strike)
	control("core",.098*stride-.431*bank,-.041*beat+lunge*.278+.123*hurt,.067*stride+.317*bank)
	control("head",-.128*stride-1.041*bank,lunge-.072*beat+.167*rebirth,.062*sway)
	control("crest",.191*stride-.478*exert,.317*sway-.359*wind+.628*follow)
	for s in SIDES:
		control("wing"+str(s),s*(.028*stride+.202*wind-.322*impact),.21*wind-.12*follow,s*(.214*sway+.941*wind-.336*impact+.978*rebirth))
		for i in 3:
			var open=.067+.058*beat+.049*stride*s
			var fold=.331*wind-.228*strike-.165*rebirth+.117*hurt
			if variant==1:fold*=.626
			if variant==2:fold+=s*bank*.323
			# Innermost eyes rise only slightly, outer feathers spread first.
			var lift=(open+fold)*[.221,.683,1.109][i]
			control("fan%d_%d"%[i,s],.057*stride-.128*bank,-.062*beat-.123*wind+.209*impact,s*lift)

func furnace():
	var gulp=variant==0
	var tilt=.198*wind if variant==1 else .065*wind
	var drop=.06*impact if variant!=2 else .197*impact
	root_shift.x+=.261*strike-.14*wind
	leap=.05*beat+.172*rebirth
	four_legs(.345,.095*wind+drop,.142*wind)
	control("core",.042*stride,.037*sway+tilt-.057*strike+.081*hurt,.043*stride+.103*hurt)
	control("head",-.083*stride,-.035*beat+.147*wind-.061*impact+.187*rebirth)
	var open=.203*wind+.287*strike+.421*rebirth
	if gulp:open+=.27*wind
	control("jaw",.0,-open-.061*beat)
	for s in SIDES:
		control("arm"+str(s),.126*s*stride,.322*stride+.364*exert+.102*hurt,.069*beat*s)
	var heat=wind+.627*strike+rebirth
	control("lid",.052*stride+.066*hit,.032*beat-.108*wind+.134*follow,.069*stride+.096*rebirth,Vector3(.0,.167*heat+.082*hit,.0))

func barge():
	var heel=.274*exert if variant==2 else .0
	var bite=.238*strike if variant==1 else .112*strike
	four_legs(.329,.144*wind+.091*strike,.136*wind)
	control("core",.053*stride+heel*.732,.049*sway+.073*wind-.048*strike,.049*stride-.209*heel+.127*hurt)
	control("head",-.147*stride-.291*exert,.096*beat+.158*wind-.197*strike+.217*rebirth)
	control("jaw",.0,-bite-.154*wind-.22*rebirth)
	control("tail",.314*stride+.336*exert,.036*beat-.144*follow)
	control("ship",-.027*stride,-.037*sway-.048*exert,.036*stride-.167*heel)
	control("sail",.19*sway+.244*exert-.214*follow,.034*stride-.084*exert)
	for s in SIDES:
		# The oar pivots in its socket. Port and starboard row against
		# one another on a turn, together on the concentric surge.
		var drive=impact if s==1 or variant==1 else follow
		var rise=.102*beat+.221*wind+.151*rebirth+.065*drive
		control("oar"+str(s),s*(.183*stride*s+.378*wind-.591*drive),-.013*beat,s*rise)

func drumline():
	var charge=variant==2
	var bow=strike*(.249 if charge else .158)
	var roll=.12*stride+.1*exert if variant==1 else .049*stride
	leap=beat*.063+.186*rebirth
	four_legs(.364,.089*wind+.157*strike,.348*wind+.306*rebirth)
	control("core",.067*stride,.044*beat+.151*wind-.068*strike+.14*hurt,roll)
	control("head",-.121*stride,.081*sway+.13*wind-bow+.115*rebirth,.13*exert)
	control("tail",.417*stride+.231*exert,-.216*wind-.274*follow)
	for s in SIDES:
		var impact_now=1. if impact>.8 else impact
		if variant==1 and s<0:impact_now=follow
		var stroke=.287*wind-.28*impact_now+.169*rebirth
		control("stick"+str(s),.0,stroke+.074*s*stride)
		control("drum"+str(s),.0,.0,.0,Vector3(.0,-.028*impact_now,.0))

func halo():
	var wheel=sin(.75*PI*progress)*strike
	var swirl=.544*exert if variant==0 else .211*exert
	two_legs(.371,.112*wind+.109*impact,.247*exert)
	root_shift.x+=.249*impact-.067*wind
	control("core",.056*stride+swirl,.062*sway+.113*wind-.184*impact+.111*hurt,.039*stride+.108*swirl)
	control("head",-.149*stride-.761*swirl,.122*exert-.056*beat+.215*rebirth)
	control("wheel",.0,-.047*wind+.024*follow,.182*sway-.738*wind+2.39*wheel+1.239*rebirth)
	for s in SIDES:
		control("veil"+str(s),s*(.162*sway-.231*wind+.389*follow),.129*stride-.143*exert,s*(.063*sway+.316*exert))
		for h in 3:
			var key="%d_%d"%[h,s]
			var lag=(2-h)*.126 if variant==1 else h*.116
			var chop=lerpf(impact,follow,lag*2.96)
			var spread=[.127,.343,.463][h]
			var wave=sin(phase+.683*h+s*.424)*moving
			var swipe=chop*(.714 if variant==0 else .417 if variant==1 else .193)
			var down=chop*(.222 if variant==0 else .546 if variant==1 else .331)
			if h==0 and variant==1:down=chop*.345
			control("arm"+key,s*(.293*wind-swipe),wave*.179+.199*wind-down+spread*rebirth,s*(.153*wind-.111*chop))
			control("blade"+key,s*(.387*wind-.318*chop),.141*wave+.172*wind-down*.67,.221*s*exert)
