extends RefCounted
## Chapter appearance is keyed by the route, independent of the guardian type.
## Simulation, intensity and combat RNG never depend on weather.
const BED=["snow","moss","ochre","shallows","rainstone","glacier"]
const SKY=[Color("cedcda"),Color("ccdbb5"),Color("efd4af"),Color("bcdcca"),Color("91aaba"),Color("8fb8d9")]
const SUN=[Color("ffecd1"),Color("fff1bb"),Color("ffd390"),Color("dff9e7"),Color("b6d8f5"),Color("b4e3ff")]
const LAMP=[Color("fea247"),Color("f9dd76"),Color("ffbc52"),Color("ff9961"),Color("ffa542"),Color("97e5ff")]
const AZIMUTH=[Vector3(-21.,32.,-24.),Vector3(19.,32.,-17.),Vector3(-31.,19.,-17.),
	Vector3(-14.,32.,-31.),Vector3(9.,28.,-14.),Vector3(24.,27.,-25.)]
const WIND=[.16,.75,.54,.36,1.23,.51]
const DUSK=[.123,.072,.117,.095,.61,.794]
var zone=-1
var previous=-1
var changed=0.
var stamp=-1.
var light=.0
var time=.0
var motion=true
var snow=[]
var fade=.0
var tint=Color.WHITE
var haze=Color.WHITE
var lamps=Color.WHITE
var wind=.0
var shade=.0

func setup():
	for tile in BED:
		var src="res://assets/pixels/" if tile=="snow" else "res://assets/seasons/"
		snow.append(load(src+tile+".png"))

func adjust(chapter:int,t:float,reduced:bool,menu:bool)->bool:
	var id=posmod(chapter,6)
	var switched=zone!=id
	if switched or t<stamp:
		previous=id if zone<0 or menu or reduced or t<stamp else zone
		changed=t
		zone=id
	stamp=t
	motion=not reduced
	time=.0 if reduced else t
	fade=1.-smoothstep(.0,1.06,t-changed) if previous!=zone and not reduced else .0
	# A short rolling storm behind the rooftops. Never flash the HUD or characters.
	var cycle=fposmod(time+6.93,17.43)
	light=.0
	if motion and zone==4:
		var wash=1.-smoothstep(.0,.62,absf(cycle-.711))
		light=wash*wash*.85
		light+=.39*(1.-smoothstep(.0,.24,absf(cycle-1.316)))
	wind=lerpf(WIND[zone],WIND[previous],fade) if motion else .0
	tint=SUN[zone].lerp(SUN[previous],fade)
	haze=SKY[zone].lerp(SKY[previous],fade)
	lamps=LAMP[zone].lerp(LAMP[previous],fade)
	shade=lerpf(DUSK[zone],DUSK[previous],fade)
	return switched
